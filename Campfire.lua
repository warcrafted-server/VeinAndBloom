local ADDON, NS = ...
-- luacheck: read globals C_Map C_Item UnitIsDead UnitGUID C_QuestLog GetQuestID UnitFactionGroup UnitReaction C_MerchantFrame C_TooltipInfo
-- luacheck: read globals date IsResting time GetTime GetBuildInfo UnitName C_AddOns C_Timer CreateFrame Enum InCombatLockdown IsInInstance

-- Lo que se descubre jugando, las medallas y el enlace para compartirlo. Un addon no puede enviar nada: se enseña un enlace
-- con los datos dentro, el jugador lo pega en su navegador, la web los muestra antes de recibirlos y le da un código para sellar
-- las medallas. Nunca se apunta nada de otros jugadores, ni la cuenta, el reino, la hermandad o el chat.
-- Cada personaje tiene lo suyo, y un solo enlace lleva lo de todos. El GUID solo los distingue en este ordenador: no se envía.
-- El mismo archivo vale para todos los addons. Si hay varios, solo trabaja la copia más nueva y guarda lo mismo en todos
-- (<Addon>DB.campfire): apagar o quitar uno no pierde nada. La ventana está en CampfireDiary.lua.
local Campfire = { VERSION = 2, addon = ADDON, name = (ADDON:gsub("Dev$", "")), ns = NS }
NS.Campfire = Campfire

_G.CampfireData = _G.CampfireData or { copies = {} }
local shared = _G.CampfireData
shared.copies[#shared.copies + 1] = Campfire

Campfire.URL = "https://campfire.techmarc.es/"
local DAY = 86400
local FIRST, EVERY, MONTH = DAY, 5 * DAY, 30 * DAY  -- el primer aviso, los siguientes, y tras un «ahora no»
local ENOUGH = 20           -- con menos cosas nuevas no se avisa
local MAX, MAX_SENT, MAX_LOOT = 6000, 8000, 3000
local BATCH, LONGEST = 1000, 45000  -- datos y letras por enlace; si hay más, van en el siguiente
local SETTLE = 10           -- al entrar, los contadores llegan de cero a su valor: eso no es avanzar
local LOOT = 5              -- segundos en que un avance de misión se atribuye al último botín
-- Más cerca es el mismo sitio, en milésimas de mapa, y cuántos sitios se guardan de cada cosa.
local NEAR = { q = 15, n = 8, p = 15 }
local PLACES = { q = 5, n = 400, p = 5 }

-- Medallas: cuántos descubrimientos pide cada metal. Los mismos números que la web (medallas.mjs).
-- De una misión cuenta la misión, no cada paso; de un vendedor o un instructor, conocerlo.
Campfire.CRAFTS = {
    { key = "herb", 50, 300, 1000 }, { key = "ore", 50, 300, 1000 }, { key = "quest", 40, 250, 750 },
    { key = "vendor", 20, 80, 200 }, { key = "trainer", 8, 20, 50 }, { key = "chest", 15, 60, 200 },
}
Campfire.ZONE = { 25, 120, 300 }
Campfire.RANKS = { 1, 5, 12, 25, 45, 70 }           -- medallas que pide cada rango: el oro vale tres y la plata dos
-- Dos zonas por semana, una de niveles bajos y otra de altos, entre las que menos datos tienen. La misma lista que la web.
Campfire.WEEK = {
    { 1411, 1438, 1421, 1442, 1420, 1426, 1413, 1416, 1412, 1424, 1417, 1441 },
    { 1418, 1443, 1449, 1448, 1435, 2521, 1444, 1425, 2652, 1451, 1427, 1452, 2482, 1445, 1447, 1422, 1446, 1419, 1423, 1428 },
}

local state, me, near, listeners = nil, nil, {}, {}    -- «me» es el personaje con el que se juega
local waiting = 0           -- cuántos datos hay sin enviar, entre todos los personajes

local function clean(value)
    if value ~= nil and not (_G.issecretvalue and _G.issecretvalue(value)) then return value end
    return nil
end
Campfire.Clean = clean

local function try(fn, ...)
    if type(fn) ~= "function" then return end
    local result = { pcall(fn, ...) }
    if result[1] then return unpack(result, 2, 9) end
end

function Campfire.Listen(fn) listeners[#listeners + 1] = fn end
local function fire(...) for _, fn in ipairs(listeners) do fn(...) end end

-- Una suma para notar un código mal copiado. Se puede imitar mirando este archivo: por eso solo decide adornos.
function Campfire.Check(text)
    local sum = 7
    text = "campfire:" .. text
    for i = 1, #text do sum = (sum * 31 + text:byte(i)) % 2147483647 end
    return tostring(sum)
end

----------------------------------------------------------------------------------------------------------------- lo guardado

local function size(list)
    local count = 0
    for _ in pairs(list) do count = count + 1 end
    return count
end

local function newId()
    local digits = {}
    for i = 1, 8 do digits[i] = string.format("%x", math.random(0, 15)) end
    return table.concat(digits)
end

local function fresh()
    return { format = 2, id = newId(), born = time(), turn = 1, loot = {}, who = {} }
end

local function newcomer()
    return { id = newId(), born = time(), found = {}, sent = {}, count = { zones = {} }, sealed = { zones = {} }, snaps = {} }
end

local function most(into, from)
    for key, value in pairs(from or {}) do
        if type(value) == "number" then into[key] = math.max(into[key] or 0, value) end
    end
    into.zones = into.zones or {}
    if from and from.zones then most(into.zones, from.zones) into.zones.zones = nil end
end

-- Lo que otro addon sabía del mismo personaje.
local function join(into, from)
    if from == into then return end
    if (from.born or 0) < into.born then into.id, into.born = from.id or into.id, from.born or 0 end
    into.name, into.faction = into.name or from.name, into.faction or from.faction
    for line in pairs(from.sent or {}) do into.sent[line], into.found[line] = true, nil end
    for line in pairs(from.found or {}) do if not into.sent[line] then into.found[line] = true end end
    most(into.count, from.count)
    most(into.sealed, from.sealed)
    for turn, snap in pairs(from.snaps or {}) do into.snaps[turn] = into.snaps[turn] or snap end
    if (from.score and from.score.turn or 0) > (into.score and into.score.turn or 0) then into.score = from.score end
end

-- Junta lo que guardaba otro addon: los dos pueden haber apuntado cosas distintas cuando el otro no estaba.
local function merge(into, from)
    if from == into then return end
    if (from.born or 0) < into.born then into.id, into.born, into.heir = from.id, from.born or 0, from.heir or into.heir end
    into.heir = into.heir or from.heir
    into.turn = math.max(into.turn, from.turn or 1)
    for key, one in pairs(from.who or {}) do
        if not into.who[key] then
            into.who[key] = newcomer()
            into.who[key].born = math.huge
        end
        join(into.who[key], one)
    end
    -- El botín son cantidades: cada sesión se cuenta una vez, y la ya enviada, ninguna.
    into.lootSent = math.max(into.lootSent or 0, from.lootSent or 0)
    for when, list in pairs(from.loot or {}) do into.loot[when] = into.loot[when] or list end
    for when in pairs(into.loot) do if when <= into.lootSent then into.loot[when] = nil end end
    if (from.decided or 0) > (into.decided or 0) then into.decided, into.off, into.quiet = from.decided, from.off, from.quiet end
    if (from.asked or 0) > (into.asked or 0) then into.asked, into.wait = from.asked, from.wait end
    if (from.lastAt or 0) > (into.lastAt or 0) then into.last, into.lastAt = from.last, from.lastAt end
    if (from.news and from.news.date or 0) > (into.news and into.news.date or 0) then into.news = from.news end
end

-- Lo que Trailwise apuntaba antes de este archivo, y lo que se eligió allí.
local function legacy(db)
    if db ~= _G.TrailwiseDB or type(db.world) ~= "table" and db.share == nil and db.shareNotice == nil then return end
    local world, old = type(db.world) == "table" and db.world or {}, { id = newId(), born = time(), found = {}, sent = {} }
    old.id, old.born = world.id or old.id, world.id and 1 or old.born
    old.asked = world.asked
    old.off, old.quiet = db.share == false or nil, db.shareNotice == false or nil
    old.decided = (old.off or old.quiet) and 1 or nil
    for name, list in pairs({ found = world.found, sent = world.sent }) do
        for key, places in pairs(list or {}) do
            for _, place in ipairs(places) do old[name]["q." .. key .. "." .. table.concat(place, ".")] = true end
        end
    end
    return old
end

local function databases()
    local list = {}
    for _, copy in ipairs(shared.copies) do
        local name = copy.name .. "DB"
        if type(_G[name]) ~= "table" then _G[name] = {} end
        list[#list + 1] = _G[name]
    end
    return list
end

local function parse(line)
    local kind, rest = line:match("^(%a)%.(.+)$")
    if kind == "q" then
        local quest, step, map, x, y = rest:match("^(%d+)%.(%w+)%.(%d+)%.(%d+)%.(%d+)")
        return kind, quest and "q." .. quest .. "." .. step, tonumber(map), tonumber(x), tonumber(y)
    elseif kind == "n" then
        local id, map, x, y, class = rest:match("^(%d+)%.(%d+)%.(%d+)%.(%d+)%.(%a)$")
        return kind, id and "n." .. id, tonumber(map), tonumber(x), tonumber(y), class
    elseif kind == "p" then
        local id, map, x, y, role = rest:match("^(%d+)%.(%d+)%.(%d+)%.(%d+)%.(%a)")
        return kind, id and "p." .. id .. "." .. role, tonumber(map), tonumber(x), tonumber(y), role
    end
    -- Lo que vende o enseña alguien: vale mientras no cambie el precio.
    local key, price = line:match("^(%a%.%d+%.%d+%.%d+)%.(%d+)")
    return kind, key, tonumber(price)
end

local function zoneOf(map)
    for _ = 1, 5 do
        local info = map and try(C_Map.GetMapInfo, map)
        if not info then return end
        if info.mapType == 3 then return map end
        map = info.parentMapID
    end
end
Campfire.ZoneOf = zoneOf

local CLASS = { h = "herb", m = "ore", c = "chest", v = "vendor", t = "trainer" }

-- Apunta de qué es un descubrimiento, para las medallas.
local function tally(count, kind, class, map, firstTime)
    local craft = kind == "q" and "quest" or CLASS[class]
    if craft and (kind == "n" or firstTime) then count[craft] = (count[craft] or 0) + 1 else craft = nil end
    local zone = zoneOf(map)
    if zone then count.zones[zone] = (count.zones[zone] or 0) + 1 end
    return craft, zone
end

local function remember(line)
    local kind, key, a, x, y, class = parse(line)
    if not key then return end
    if kind == "v" or kind == "t" then near[key] = a return end
    near[key] = near[key] or {}
    local whole = kind == "q" and key:match("^q%.%d+") or key
    local firstTime = whole == key and #near[key] == 0 or whole ~= key and not near[whole]
    near[whole] = near[whole] or {}
    table.insert(near[key], { a, x, y })
    return kind, class, a, firstTime
end

local function playerKey()
    local key = clean(try(UnitGUID, "player")) or clean(try(UnitName, "player"))
    return type(key) == "string" and key or "?"
end

local function recount()
    waiting = 0
    for _, one in pairs(state.who) do waiting = waiting + size(one.found) end
end

local function load()
    local old = {}
    state = nil
    for _, db in ipairs(databases()) do
        local one, before = type(db.campfire) == "table" and db.campfire, legacy(db)
        if one and one.who then
            if not state then
                state = fresh()
                state.born = math.huge
            end
            merge(state, one)
        elseif one and one.found then old[#old + 1] = one end
        if before then old[#old + 1] = before end
    end
    local key = playerKey()
    -- Lo apuntado antes de separar los personajes no dice de quién es: se lo queda el primero que entra, y siempre el mismo.
    if old[1] then
        if not state then
            state = fresh()
            state.born = math.huge
        end
        for _, one in ipairs(old) do
            merge(state, { id = one.id, born = one.born, turn = one.turn, loot = one.loot, lootSent = one.lootSent, off = one.off, quiet = one.quiet, decided = one.decided,
                asked = one.asked, wait = one.wait, news = one.news })
        end
        state.heir = state.heir or key
        local heir = state.who[state.heir] or newcomer()
        state.who[state.heir] = heir
        for _, one in ipairs(old) do
            -- Entonces contaba cada paso de una misión: se cuentan otra vez.
            for _, list in ipairs({ one.count or {}, one.sealed or {} }) do list.quest = nil end
            join(heir, { born = heir.born, found = one.found, sent = one.sent, count = one.count, sealed = one.sealed })
        end
    end
    state = state or fresh()
    me = state.who[key] or newcomer()
    state.who[key] = me
    me.name = clean(try(UnitName, "player")) or me.name
    local faction = clean(try(UnitFactionGroup, "player"))
    me.faction = faction == "Alliance" and "A" or faction == "Horde" and "H" or "N"
    near = {}
    local count = { zones = {} }
    for _, list in ipairs({ me.sent, me.found }) do
        for line in pairs(list) do
            local kind, class, map, firstTime = remember(line)
            if kind then tally(count, kind, class, map, firstTime) end
        end
    end
    most(me.count, count)
    -- Los precios son los mismos para todos: los que vio otro personaje no se repiten.
    for _, one in pairs(state.who) do
        for _, list in ipairs(one ~= me and { one.sent, one.found } or {}) do
            for line in pairs(list) do if line:find("^[vt]") then remember(line) end end
        end
    end
    recount()
    Campfire.state, Campfire.me = state, me
    for _, db in ipairs(databases()) do
        db.campfire = state
    end
    local trail = _G.TrailwiseDB
    if type(trail) == "table" then trail.world, trail.share, trail.shareNotice = nil, nil, nil end
end

-- Los personajes de este ordenador: primero con el que se juega y luego por antigüedad.
function Campfire.Everyone()
    local list = {}
    for _, one in pairs(state.who) do list[#list + 1] = one end
    table.sort(list, function(a, b)
        if (a == me) ~= (b == me) then return a == me end
        if a.born ~= b.born then return a.born < b.born end
        return a.id < b.id
    end)
    return list
end

------------------------------------------------------------------------------------------------------------------- medallas

function Campfire.Tier(count, steps)
    local tier = 0
    for i, need in ipairs(steps) do if (count or 0) >= need then tier = i end end
    return tier
end

-- Sin personaje, el que juega.
local function counted(sealed, who) who = who or me return sealed and who.sealed or who.count end
function Campfire.CraftTier(craft, sealed, who) return Campfire.Tier(counted(sealed, who)[craft.key], craft) end
function Campfire.ZoneTier(zone, sealed, who) return Campfire.Tier(counted(sealed, who).zones[zone], Campfire.ZONE) end

-- Cuántas medallas hay y cuánto valen para el rango.
function Campfire.Medals(sealed, who)
    local medals, score = 0, 0
    local function add(tier) if tier > 0 then medals, score = medals + 1, score + tier end end
    for _, craft in ipairs(Campfire.CRAFTS) do add(Campfire.CraftTier(craft, sealed, who)) end
    for zone in pairs(counted(sealed, who).zones) do add(Campfire.ZoneTier(zone, sealed, who)) end
    return medals, score
end

-- Medallas ganadas o mejoradas desde la última vez que se sellaron: las de un personaje o, sin él, las de todos.
function Campfire.Unsealed(who)
    local count = 0
    for _, one in pairs(who and { who } or state.who) do
        for _, craft in ipairs(Campfire.CRAFTS) do if Campfire.CraftTier(craft, false, one) > Campfire.CraftTier(craft, true, one) then count = count + 1 end end
        for zone in pairs(one.count.zones) do if Campfire.ZoneTier(zone, false, one) > Campfire.ZoneTier(zone, true, one) then count = count + 1 end end
    end
    return count
end

function Campfire.Rank(score) return Campfire.Tier(score, Campfire.RANKS) end

-- Las dos zonas de esta semana. La semana empieza el miércoles, igual para todos.
function Campfire.WeekZones(at)
    local week = math.floor(((at or try(_G.GetServerTime) or time()) + DAY) / (7 * DAY))
    local zones = {}
    for i, list in ipairs(Campfire.WEEK) do zones[i] = list[week % #list + 1] end
    return zones, week
end

------------------------------------------------------------------------------------------------------------------- apuntar

function Campfire.Count(who) return who and size(who.found) or waiting end

local function add(line)
    if me.found[line] or me.sent[line] then return end
    local kind, key, a, x, y = parse(line)
    if not key then return end
    local known = near[key]
    if kind == "v" or kind == "t" then
        if known == a then return end
    elseif known then
        if #known >= PLACES[kind] then return end
        for _, place in ipairs(known) do
            if place[1] == a and (place[2] - x) ^ 2 + (place[3] - y) ^ 2 < NEAR[kind] ^ 2 then return end
        end
    end
    if waiting >= MAX then return end
    me.found[line] = true
    waiting = waiting + 1
    local before = {}
    local class, map, firstTime
    kind, class, map, firstTime = remember(line)
    if kind then
        for _, craft in ipairs(Campfire.CRAFTS) do before[craft.key] = Campfire.CraftTier(craft) end
        local zone = zoneOf(map)
        local zoneBefore = zone and Campfire.ZoneTier(zone)
        local grown = tally(me.count, kind, class, map, firstTime)
        for _, craft in ipairs(Campfire.CRAFTS) do
            local tier = Campfire.CraftTier(craft)
            if craft.key == grown and tier > before[craft.key] then fire("MEDAL", craft.key, tier) end
        end
        if zone and Campfire.ZoneTier(zone) > zoneBefore then fire("MEDAL", zone, Campfire.ZoneTier(zone)) end
    end
    fire("CHANGED")
    return true
end
Campfire.Add = function(line) return state and not state.off and add(line) end

-- Clase e identificador de un PNJ («n») o de un objeto («o»). De un jugador, nada.
local function source(guid)
    guid = clean(guid)
    if type(guid) ~= "string" then return end
    local kind, id = guid:match("^(%a+)%-.-%-(%d+)%-%x+$")
    if kind == "Creature" or kind == "Vehicle" then return "n", id end
    if kind == "GameObject" then return "o", id end
end

local function here()
    local map = clean(try(C_Map.GetBestMapForUnit, "player"))
    local position = map and try(C_Map.GetPlayerMapPosition, map, "player")
    if not position then return end
    local x, y = position:GetXY()
    x, y = clean(x), clean(y)
    if not x or not y or (x == 0 and y == 0) then return end
    return string.format("%d.%d.%d", map, math.floor(x * 1000 + 0.5), math.floor(y * 1000 + 0.5))
end

local function whole(value) value = tonumber(clean(value)) return value and math.max(0, math.floor(value)) or 0 end

local function itemID(link) return type(clean(link)) == "string" and tonumber(link:match("item:(%d+)")) or nil end

local function itemClass(item)
    local _, _, _, _, _, class, subclass = try(C_Item and C_Item.GetItemInfoInstant or _G.GetItemInfoInstant, item)
    return clean(class), clean(subclass)
end

----- Misiones: quién las da, quién las recoge y dónde sube cada objetivo.
local counts, quiet, pending = {}, 0, false
local loot, looted

local function shown(name) return _G[name] and _G[name]:IsShown() end

local function quest(id, step, who, whoID)
    local place = here()
    if place then add("q." .. id .. "." .. step .. "." .. place .. "." .. (who and who .. whoID or "")) end
end

local function advanced(id, index, kind)
    -- Sacar objetos del banco o del correo también sube el contador, y ahí no se consiguen.
    if shown("BankFrame") or shown("MailFrame") then return end
    local who, whoID
    if kind ~= "monster" and loot and GetTime() - looted <= LOOT then
        who, whoID = loot[1], loot[2]
    elseif kind ~= "object" and clean(UnitIsDead("target")) then
        who, whoID = source(UnitGUID("target"))
    end
    quest(id, index, who, whoID)
end

local function readQuests()
    local now = {}
    for index = 1, C_QuestLog.GetNumQuestLogEntries() do
        local info = C_QuestLog.GetInfo(index)
        local id = info and not info.isHeader and clean(info.questID)
        if id and id > 0 then
            now[id] = {}
            for n, objective in ipairs(C_QuestLog.GetQuestObjectives(id) or {}) do
                local before = counts[id] and counts[id][n]
                local count = objective.numFulfilled or 0
                -- Oculto por el juego: se sigue con el último conocido, que tomarlo por cero daría un avance falso.
                if clean(count) == nil then count = before end
                if count == 0 and clean(objective.finished) then count = 1 end
                now[id][n] = count
                if before and count and count > before and GetTime() >= quiet then advanced(id, n, clean(objective.type)) end
            end
        end
    end
    counts = now
end

local function talk(step)
    local id = clean(GetQuestID())
    local who, whoID = source(UnitGUID("npc"))
    -- Sin PNJ ni objeto delante, la ofrece otro jugador o sale sola: ese sitio no vale.
    if id and id > 0 and who then quest(id, step, who, whoID) end
end

----- Vendedores e instructores.
local function npc(role)
    local who, id = source(UnitGUID("npc"))
    if who ~= "n" then return end
    local place = here()
    local faction = clean(try(UnitFactionGroup, "npc"))
    if place then add("p." .. id .. "." .. place .. "." .. role .. "." .. (faction == "Alliance" and "A" or faction == "Horde" and "H" or "N")) end
    -- El precio depende de la reputación.
    return id, whole(try(UnitReaction, "npc", "player"))
end

local function readMerchant()
    local id, reaction = npc("v")
    if not id then return end
    for i = 1, whole(try(_G.GetMerchantNumItems)) do
        local item = itemID(try(_G.GetMerchantItemLink, i))
        local info = item and C_MerchantFrame and try(C_MerchantFrame.GetItemInfo, i)
        local price, stack, stock, extended
        if type(info) == "table" then price, stack, stock, extended = info.price, info.stackCount, info.numAvailable, info.hasExtendedCost
        elseif item then
            local _
            _, _, price, stack, stock, _, _, extended = try(_G.GetMerchantItemInfo, i)
        end
        if item and clean(price) then
            stock = tonumber(clean(stock)) or -1
            add(string.format("v.%s.%d.%d.%d.%d.%s%s", id, reaction, item, whole(price), whole(stack), stock < 0 and "" or stock, clean(extended) and ".e" or ""))
        end
    end
end

local function readTrainer()
    local id, reaction = npc("t")
    if not id then return end
    for i = 1, whole(try(_G.GetNumTrainerServices)) do
        local _, _, category = try(_G.GetTrainerServiceInfo, i)
        if clean(category) ~= "header" then
            local link = clean(try(_G.GetTrainerServiceItemLink, i))
            local spell = type(link) == "string" and link:match("spell:(%d+)")
            local tip = not spell and C_TooltipInfo and try(C_TooltipInfo.GetTrainerService, i)
            spell = spell or type(tip) == "table" and clean(tip.id)
            if spell then
                local _, rank = try(_G.GetTrainerServiceSkillReq, i)
                add(string.format("t.%s.%d.%d.%d.%d.%d", id, reaction, spell, whole(try(_G.GetTrainerServiceCost, i)), whole(try(_G.GetTrainerServiceLevelReq, i)), whole(rank)))
            end
        end
    end
end

----- Botín: hierbas, minerales, cofres y lo que lleva cada enemigo.
local opened, session, entries = {}, nil, 0

local function gain(key, amount)
    local list = state.loot[session]
    if not list[key] then
        if entries >= MAX_LOOT then return end
        entries = entries + 1
    end
    list[key] = (list[key] or 0) + amount
end

local function readLoot()
    loot, looted = nil, GetTime()
    if clean(try(_G.IsFishingLoot)) then return end
    local slots, bodies = whole(try(_G.GetNumLootItems)), {}
    local kinds, first, firstID = {}, nil, nil
    for slot = 1, slots do
        local item = itemID(try(_G.GetLootSlotLink, slot))
        local sources = { try(_G.GetLootSourceInfo, slot) }
        for i = 1, #sources, 2 do
            local guid = clean(sources[i])
            local who, id = source(guid)
            if who then
                if not first then first, firstID = who, id end
                bodies[guid] = bodies[guid] or { who .. id }
                if item then table.insert(bodies[guid], { item, math.max(1, whole(sources[i + 1])) }) end
            end
        end
        if item then
            local class, subclass = itemClass(item)
            kinds[class == 7 and (subclass == 9 and "h" or subclass == 7 and "m" or subclass == 6 and "leather") or class == 12 and "q" or "c"] = true
        end
    end
    loot = first and { first, firstID }
    if first == "o" and next(kinds) then
        local place = here()
        local class = kinds.h and "h" or kinds.m and "m" or kinds.c and "c" or kinds.leather and "c" or "q"
        if place then add("n." .. firstID .. "." .. place .. "." .. class) end
    end
    -- Desollar y robar bolsillos no son el botín de ese enemigo.
    if kinds.leather and not (kinds.c or kinds.h or kinds.m or kinds.q) or clean(try(_G.IsStealthed)) then return end
    session = session or time()
    state.loot[session] = state.loot[session] or {}
    for guid, body in pairs(bodies) do
        if not opened[guid] then
            opened[guid] = true
            gain(body[1], 1)
            local once = {}
            for i = 2, #body do
                local key = body[1] .. "." .. body[i][1]
                if not once[key] then gain(key .. ".t", 1) end
                once[key] = true
                gain(key .. ".q", body[i][2])
            end
        end
    end
end

----------------------------------------------------------------------------------------------------------------- compartir

-- Comprimido y apto para una dirección, o tal cual si el cliente no sabe comprimir.
local function pack(text)
    local util, method = _G.C_EncodingUtil, Enum.CompressionMethod
    if util and util.CompressString and util.EncodeBase64 and method then
        local ok, packed = pcall(function() return util.EncodeBase64(util.CompressString(text, method.Deflate)) end)
        if ok and type(packed) == "string" then
            return "campfire.2z." .. packed:gsub("[+/=]", { ["+"] = "-", ["/"] = "_", ["="] = "" })
        end
    end
    return "campfire.2." .. text
end

-- Los nombres van detrás de los datos y aparte: la web los quita si el jugador no quiere salir en el ranking.
local function signed(code, people)
    local names = {}
    for _, one in ipairs(people) do
        if type(one.name) == "string" then names[#names + 1] = one.id .. "." .. one.name:gsub(".", function(c) return string.format("%02x", c:byte()) end) end
    end
    return names[1] and code .. "!" .. table.concat(names, "-") or code
end

local function lootLines()
    local total, lines = {}, {}
    for _, list in pairs(state.loot) do
        for key, amount in pairs(list) do total[key] = (total[key] or 0) + amount end
    end
    for key, amount in pairs(total) do
        local who, item = key:match("^(%w+)%.(%d+)%.t$")
        if item then
            lines[#lines + 1] = string.format("l.%s.%s.%d.%d", who, item, amount, total[who .. "." .. item .. ".q"] or amount)
        elseif not key:find(".", 1, true) then
            lines[#lines + 1] = string.format("l.%s.%d", key, amount)
        end
    end
    return lines
end

-- «campfire.2.addon-versión~compilación~instalación~tanda~@personaje.facción~línea~…~@otro.facción~línea~…» (2z: comprimido).
-- «Instalación» y «personaje» son números al azar para no contar dos veces lo mismo; no dicen quién es. El botín («l») es de todos.
function Campfire.Code()
    local lines, batch, people, count, length, all = {}, {}, {}, 0, 0, true
    local function put(line)
        if count >= BATCH or length + #line >= LONGEST then return false end
        lines[#lines + 1], count, length = line, count + 1, length + #line + 1
        return true
    end
    for _, one in ipairs(Campfire.Everyone()) do
        local found, taken = {}, {}
        for line in pairs(one.found) do found[#found + 1] = line end
        table.sort(found)
        if found[1] and all then
            local mark = "@" .. one.id .. "." .. (one.faction or "N")
            lines[#lines + 1], length = mark, length + #mark + 1
            for _, line in ipairs(found) do
                if not put(line) then all = false break end
                taken[#taken + 1] = line
            end
            if taken[1] then
                people[#people + 1] = one
                batch[#batch + 1] = { who = one, lines = taken }
            else
                lines[#lines] = nil
            end
        end
    end
    -- El botín va entero en el último enlace: a medias no se sabría qué parte falta. Si no cabe, sus líneas más vistas.
    local places = count
    if all then
        local list = lootLines()
        table.sort(list, function(a, b)
            local na, nb = select(2, a:gsub("%.", "")), select(2, b:gsub("%.", ""))
            if na ~= nb then return na < nb end
            return a < b
        end)
        for _, line in ipairs(list) do if not put(line) then break end end
    end
    if count == 0 then return nil, 0 end
    local version = try(C_AddOns.GetAddOnMetadata, ADDON, "Version") or "0"
    local head = { Campfire.name .. "-" .. version:gsub("[^%w.-]", ""), (select(2, GetBuildInfo())), state.id, state.turn }
    return signed(pack(table.concat(head, "~") .. "~" .. table.concat(lines, "~")), people), count, { parts = batch, loot = count > places, turn = state.turn }
end

-- Enlace listo para copiar. Sin nada nuevo, el último que se copió, por si no llegó a pegarse.
function Campfire.Link()
    local code, count, batch = Campfire.Code()
    if not code then return state.last and Campfire.URL .. "#" .. state.last, 0 end
    return Campfire.URL .. "#" .. code, count, function() Campfire.Taken(code, batch) end
end

local function copy(count)
    local result = { zones = {} }
    most(result, count)
    return result
end

-- El jugador ha copiado ese envío: no se le vuelve a pedir. Se conserva el texto por si no llegó a pegarlo.
function Campfire.Taken(code, batch)
    if batch.turn ~= state.turn then return end
    for _, part in ipairs(batch.parts) do
        local one = part.who
        if size(one.sent) + #part.lines > MAX_SENT then one.sent = {} end
        for _, line in ipairs(part.lines) do one.found[line], one.sent[line] = nil, true end
        part.who.snaps[state.turn] = copy(one.count)
    end
    recount()
    if batch.loot then
        state.loot, session, entries = {}, nil, 0
        state.lootSent = time()
    end
    for _, one in pairs(state.who) do
        -- Quien no tenía nada pendiente también puede sellar lo que ya envió.
        if not next(one.found) and Campfire.Unsealed(one) > 0 then one.snaps[state.turn] = copy(one.count) end
        one.snaps[state.turn - 10] = nil
    end
    state.turn = state.turn + 1
    state.last, state.lastAt = code, time()
    state.asked, state.wait = time(), EVERY
    fire("CHANGED")
end

-- El boletín de la web: fecha (aammdd), datos, exploradores y los primeros del ranking.
function Campfire.ReadNews(text)
    if type(text) ~= "string" or #text > 230 then return end
    local body, date, data, people, top, check = text:match("^((%d%d%d%d%d%d)%.(%d+)%.(%d+)%.([^%.]*))%.(%d+)$")
    if not body or Campfire.Check(body) ~= check then return end
    local news = { date = tonumber(date), data = tonumber(data), people = tonumber(people), top = {}, text = text }
    for name, points in top:gmatch("([^_%-]+)%-(%d+)") do
        if #news.top < 3 and #name <= 48 and not name:find("[%c|%s%d]") then news.top[#news.top + 1] = { name, tonumber(points) } end
    end
    return news
end

function Campfire.TakeNews(news)
    if not news or news.date > tonumber(date("%y%m%d", time() + DAY)) then return end
    if state.news and state.news.date >= news.date then return end
    state.news = news
    fire("CHANGED")
    return true
end

-- El código que da la web al recibir un envío: «cf2.instalación.tanda.personaje-puntos-puesto-hallazgos_….suma.boletín».
-- Devuelve cuántas medallas sella, o nada y por qué.
function Campfire.Seal(text)
    text = tostring(text or ""):gsub("%s", "")
    local body, id, turn, people, check, rest = text:match("^cf2%.((%x+)%.(%d+)%.([%x%-_]+))%.(%d+)%.(.+)$")
    if not body or Campfire.Check(body) ~= check then return nil, "wrong" end
    if id ~= state.id then return nil, "other" end
    turn = tonumber(turn)
    local scores = {}
    for one, points, place, finds in people:gmatch("(%x+)%-(%d+)%-(%d+)%-(%d+)") do
        scores[one] = { turn = turn, points = tonumber(points), place = tonumber(place), finds = tonumber(finds) }
    end
    local before = Campfire.Unsealed()
    for _, one in pairs(state.who) do
        for old, snap in pairs(one.snaps) do
            if old <= turn then
                most(one.sealed, snap)
                one.snaps[old] = nil
            end
        end
        local score = scores[one.id]
        if score and (not one.score or turn >= one.score.turn) then one.score = score end
    end
    Campfire.TakeNews(Campfire.ReadNews(rest))
    fire("CHANGED")
    fire("SEALED")
    return before - Campfire.Unsealed()
end

----- El aviso.
function Campfire.IsOn() return not (state and state.off) end
function Campfire.HasNotices() return not (state and state.quiet) end

-- Apagarlo borra lo apuntado y sin enviar. Las medallas se quedan.
function Campfire.SetOn(value)
    state.off, state.decided = not value or nil, time()
    if state.off then
        for _, one in pairs(state.who) do one.found = {} end
        state.loot, session, entries, waiting = {}, nil, 0, 0
    end
    fire("CHANGED")
end
function Campfire.SetNotices(value) state.quiet, state.decided = not value or nil, time() end

function Campfire.Due()
    if not state or state.off or state.quiet or _G.CampfireAsked then return false end
    if not state.asked then state.asked, state.wait = time(), FIRST end
    return time() - state.asked >= (state.wait or EVERY) and (Campfire.Count() >= ENOUGH or Campfire.Unsealed() > 0 and Campfire.Count() > 0)
        and IsResting() and not InCombatLockdown() and not IsInInstance()
end

-- Se le pregunta ahora. Si dice que ahora no, hasta dentro de un mes.
function Campfire.Asked() _G.CampfireAsked, state.asked, state.wait = true, time(), MONTH end

------------------------------------------------------------------------------------------------------------------- arranque

local handlers = {
    PLAYER_ENTERING_WORLD = function() counts, quiet = {}, GetTime() + SETTLE end,
    QUEST_DETAIL = function() talk("a") end,
    QUEST_COMPLETE = function() talk("t") end,
    LOOT_OPENED = readLoot,
    -- Los objetos llegan sin nombre al abrir por primera vez: se mira otra vez al poco.
    MERCHANT_SHOW = function()
        readMerchant()
        C_Timer.After(1.5, function() if shown("MerchantFrame") and state and not state.off then readMerchant() end end)
    end,
    TRAINER_SHOW = readTrainer,
    -- El registro avisa muchas veces seguidas: se mira una sola vez.
    QUEST_LOG_UPDATE = function()
        if pending then return end
        pending = true
        C_Timer.After(0.3, function()
            pending = false
            if not state.off then readQuests() end
        end)
    end,
}

function Campfire.OnEvent(event)
    if state and (not state.off or event == "PLAYER_ENTERING_WORLD") then handlers[event]() end
end

local function leader()
    local best = shared.copies[1]
    for _, one in ipairs(shared.copies) do if one.VERSION > best.VERSION then best = one end end
    return best
end

-- Lo que puede pedir el resto del addon: contesta siempre la copia que trabaja.
NS.CampfireDo = setmetatable({}, { __index = function(_, name)
    return function(...)
        local boss = shared.leader
        if boss and boss.state and boss[name] then return boss[name](...) end
    end
end })

function Campfire.Start()
    load()
    for _, one in ipairs(shared.copies) do
        local extra = one.ns.CampfireNews
        if extra then Campfire.TakeNews(Campfire.ReadNews(extra.bulletin)) end
    end
    counts, quiet = {}, GetTime() + SETTLE
    local events = CreateFrame("Frame")
    for event in pairs(handlers) do pcall(events.RegisterEvent, events, event) end
    events:RegisterEvent("PLAYER_LOGOUT")
    events:SetScript("OnEvent", function(_, event)
        if event ~= "PLAYER_LOGOUT" then return Campfire.OnEvent(event) end
        -- Un addon puede haber estrenado su tabla durante la partida.
        for _, db in ipairs(databases()) do db.campfire = state end
    end)
    fire("READY")
end

local starter = CreateFrame("Frame")
starter:RegisterEvent("PLAYER_LOGIN")
starter:SetScript("OnEvent", function(self)
    self:UnregisterEvent("PLAYER_LOGIN")
    -- Las demás copias ya se han apuntado al cargar: la primera que llega aquí decide por todas.
    if not shared.leader then
        shared.leader = leader()
        shared.leader.Start()
    end
end)
