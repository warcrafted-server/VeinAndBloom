local _, NS = ...
-- luacheck: read globals SettingsPanel C_Map C_Texture C_Timer C_ChatInfo BreakUpLargeNumbers IsControlKeyDown IsMetaKeyDown PlaySound SOUNDKIT Ambiguate
-- luacheck: read globals StaticPopup_Show StaticPopup_Hide UnitIsPlayer UnitIsUnit GetUnitName UnitGUID TooltipDataProcessor Enum GameTooltip
-- luacheck: read globals CreateColor CreateFrame UIParent ScrollUtil GetLocale GetTime InCombatLockdown IsInInstance IsInGroup IsInRaid IsInGuild GetNumGroupMembers
-- luacheck: globals StaticPopupDialogs UISpecialFrames, ignore 432/self

-- La cara de Campfire.lua: el diario del explorador, los avisos y lo que ven los demás. Como allí, el mismo archivo vale para
-- todos los addons y solo trabaja una copia.
local Campfire = NS.Campfire
local clean = Campfire.Clean
local MESSAGES = "CampfireExp"          -- mensajes ocultos entre jugadores: el rango y el boletín de la web
local ROUND, GAP = 900, 60              -- segundos entre dos anuncios, y como mínimo entre dos mensajes por el mismo canal
-- La hoja de medallas: una fila por metal (bronce, plata y oro) y la cuarta con los rangos.
local ART = "Interface\\AddOns\\" .. Campfire.addon .. "\\Media\\CampfireMedals"
local COLUMN = { herb = 0, ore = 1, quest = 2, vendor = 3, trainer = 4, chest = 5, zone = 6 }

local TEXTS = {
    es = {
        title = "Diario del explorador", tabDiary = "Diario", tabZones = "Zonas", tabShare = "Compartir",
        ranks = { [0] = "Caminante", "Explorador", "Rastreador", "Cartógrafo", "Maestro cartógrafo", "Gran explorador", "Leyenda de Azeroth" },
        metals = { "bronce", "plata", "oro" },
        herb = "Herborista", ore = "Minero", quest = "Mensajero", vendor = "Tasador", trainer = "Buscador de maestros", chest = "Cazador de tesoros",
        herbTip = "Hierbas en sitios distintos.", oreTip = "Vetas en sitios distintos.", questTip = "Misiones distintas en las que has apuntado algo.",
        vendorTip = "Vendedores distintos con los que has hablado.", trainerTip = "Instructores distintos con los que has hablado.", chestTip = "Cofres y objetos que has abierto en sitios distintos.",
        zoneTip = "Sitios distintos que has descubierto en esta zona.", next = "Para la medalla de %s: %d.", all = "Todas las medallas conseguidas.",
        medals = "%d medallas, %d selladas", medal = "1 medalla, %d selladas", none = "Juega y se irán apuntando solas.",
        sealed = "Sellada: ya está en la web.", unsealed = "Sin sellar: compártela para que la vean los demás.",
        nextRank = "Siguiente rango: %s", web = "%d puntos en la web, puesto %d", finds = "Descubridor de %d sitios que no conocía nadie.",
        week = "Zonas de la semana: puntos dobles", weekHere = "Esta semana, aquí los descubrimientos valen el doble.",
        news = "Entre todos: %d exploradores y %d datos.", first = "Primero, %s.",
        toast = "Medalla de %s", newRank = "Nuevo rango", here = "Estás aquí",
        share = "Compartir", sharePlain = "Compartir lo descubierto", shareNone = "Todavía no hay nada nuevo que compartir. Sigue jugando: se apunta solo.",
        points = "%s puntos", topRank = "Rango máximo", double = "Doble", hereDouble = "Estás aquí · doble",
        yours = "Tus personajes", pending = "%d sin compartir", shared = "Todo compartido",
        found = "%d descubrimientos nuevos", foundOne = "1 descubrimiento nuevo", nothing = "Nada nuevo", thanks = "¡Gracias!",
        shareThem = "Compártelos: ayudan a todos.", sealOne = "Compártelos y sella tu medalla nueva.", sealThem = "Compártelos y sella tus %d medallas nuevas.",
        step1 = "Pulsa |cffffd100Ctrl+C|r para copiar el enlace", step2 = "Pégalo en tu navegador y pulsa Enviar",
        again = "Este es el último enlace que copiaste, por si no llegaste a enviarlo.",
        copied = "¡Copiado, gracias! Pégalo en tu navegador y pulsa Enviar.", more = "Quedan %d cosas más, en otro enlace.", nextLink = "Siguiente enlace",
        step3 = "Pega aquí el código que te da la web", seal = "Sellar",
        sealedNow = "¡Listo! Medallas selladas: %d.", sealedNone = "¡Listo! Tus puntos están al día.", wrong = "Ese código está incompleto. Cópialo otra vez de la web.",
        other = "Ese código es de otra instalación del addon.",
        privacy = "Solo van sitios, misiones, precios y botín, de todos tus personajes, y sus nombres si quieres que salgan en el ranking. Verás los datos antes de enviarlos.",
        ask = "Jugando has descubierto |cffffd100%d|r cosas de Azeroth que nos ayudan a mejorar los addons.\n\n%s", askMedals = "Compártelas y sella tus %d medallas nuevas.",
        askPlain = "¿Las compartes? Se tarda un momento.", later = "Ahora no",
        foundBy = "Descubierto por %s", option = "Apuntar lo que descubro", optionTip = "Hierbas, minerales, cofres, misiones, vendedores, instructores y botín. Se queda en tu ordenador hasta que tú lo compartas. Vale para todos los addons de Campfire. Al desactivarlo se borra lo que no hayas compartido; las medallas se quedan.",
        openRow = "Medallas y descubrimientos", openButton = "Abrir el diario", openTip = "Compártelos desde ahí y sella tus medallas en la web.",
        notices = "Avisos del diario", noticesTip = "Medallas nuevas, zonas de la semana y, de vez en cuando, un recordatorio para compartir. Vale para todos los addons de Campfire.",
    },
    en = {
        title = "Explorer's Diary", tabDiary = "Diary", tabZones = "Zones", tabShare = "Share",
        ranks = { [0] = "Wanderer", "Explorer", "Pathfinder", "Cartographer", "Master Cartographer", "Great Explorer", "Legend of Azeroth" },
        metals = { "Bronze", "Silver", "Gold" },
        herb = "Herbalist", ore = "Miner", quest = "Messenger", vendor = "Appraiser", trainer = "Master Seeker", chest = "Treasure Hunter",
        herbTip = "Herbs in different places.", oreTip = "Veins in different places.", questTip = "Different quests you have noted something about.",
        vendorTip = "Different vendors you have talked to.", trainerTip = "Different trainers you have talked to.", chestTip = "Chests and objects opened in different places.",
        zoneTip = "Different places you have discovered in this zone.", next = "For the %s medal: %d.", all = "Every medal earned.",
        medals = "%d medals, %d sealed", medal = "1 medal, %d sealed", none = "Just play: they are noted on their own.",
        sealed = "Sealed: it is on the website.", unsealed = "Not sealed: share it so that others can see it.",
        nextRank = "Next rank: %s", web = "%d points on the website, place %d", finds = "Discoverer of %d places nobody knew.",
        week = "Zones of the week: double points", weekHere = "This week, discoveries here are worth double.",
        news = "All together: %d explorers and %d facts.", first = "In the lead, %s.",
        toast = "%s medal", newRank = "New rank", here = "You are here",
        share = "Share", sharePlain = "Share what you found", shareNone = "Nothing new to share yet. Keep playing: it is noted on its own.",
        points = "%s points", topRank = "Highest rank", double = "Double", hereDouble = "You are here · double",
        yours = "Your characters", pending = "%d not shared", shared = "All shared",
        found = "%d new discoveries", foundOne = "1 new discovery", nothing = "Nothing new", thanks = "Thank you!",
        shareThem = "Share them: they help everyone.", sealOne = "Share them and seal your new medal.", sealThem = "Share them and seal your %d new medals.",
        step1 = "Press |cffffd100Ctrl+C|r to copy the link", step2 = "Paste it in your browser and press Send",
        again = "This is the last link you copied, in case you did not send it.",
        copied = "Copied, thank you! Paste it in your browser and press Send.", more = "%d more things left, in another link.", nextLink = "Next link",
        step3 = "Paste here the code the website gives you", seal = "Seal",
        sealedNow = "Done! Medals sealed: %d.", sealedNone = "Done! Your points are up to date.", wrong = "That code is incomplete. Copy it again from the website.",
        other = "That code belongs to another installation of the addon.",
        privacy = "Only places, quests, prices and loot, from all your characters, and their names if you want them on the ranking. You will see the data before sending it.",
        ask = "While playing you discovered |cffffd100%d|r things about Azeroth that help us improve the addons.\n\n%s", askMedals = "Share them and seal your %d new medals.",
        askPlain = "Will you share them? It only takes a moment.", later = "Not now",
        foundBy = "Discovered by %s", option = "Note down what I discover", optionTip = "Herbs, ores, chests, quests, vendors, trainers and loot. It stays on your computer until you share it. Applies to every Campfire addon. Turning it off deletes what you have not shared; medals stay.",
        openRow = "Medals and discoveries", openButton = "Open the diary", openTip = "Share them from there and seal your medals on the website.",
        notices = "Diary notices", noticesTip = "New medals, zones of the week and, now and then, a reminder to share. Applies to every Campfire addon.",
    },
}

-- El idioma elegido en el addon, si lo tiene; si no, el del juego.
local function texts()
    local locale = type(NS.locale) == "string" and NS.locale or GetLocale and GetLocale() or "enUS"
    return TEXTS[locale:sub(1, 2)] or TEXTS.en
end
Campfire.Texts = texts           -- título del diario y su fila en las opciones: openRow, openButton, openTip

local function blocked() return InCombatLockdown() or IsInInstance() end
local function number(value) return (BreakUpLargeNumbers and BreakUpLargeNumbers(value) or tostring(value)) end
local function zoneName(zone) local info = C_Map.GetMapInfo(zone) return info and clean(info.name) or tostring(zone) end

local function atlas(texture, name, useSize)
    for _, one in ipairs({ name, name .. "-c60", name .. "_c60" }) do
        if C_Texture.GetAtlasInfo(one) then
            texture:SetAtlas(one, useSize)
            return true
        end
    end
    return false
end

local function text(parent, font, justify)
    local one = parent:CreateFontString(nil, "OVERLAY", font or "GameFontHighlight")
    one:SetJustifyH(justify or "LEFT")
    return one
end

local function tooltip(owner, fill)
    owner:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        fill(self)
        GameTooltip:Show()
    end)
    owner:SetScript("OnLeave", function() GameTooltip:Hide() end)
end

---------------------------------------------------------------------------------------------------------------- las medallas

local function draw(texture, column, row)
    texture:SetTexture(ART)
    texture:SetTexCoord(column / 8, (column + 1) / 8, row / 4, (row + 1) / 4)
end

-- La medalla en su metal; sin ganar, solo su sombra. La marca dice que ya está sellada.
local function medalIcon(parent, side)
    local icon = parent:CreateTexture(nil, "ARTWORK")
    icon:SetSize(side, side)
    local mark = parent:CreateTexture(nil, "OVERLAY", nil, 2)
    mark:SetTexture("Interface\\RaidFrame\\ReadyCheck-Ready")
    mark:SetSize(side * 0.4, side * 0.4)
    mark:SetPoint("BOTTOMRIGHT", icon, 3, -1)
    function icon:SetMedal(name, tier, sealed)
        local shade = tier == 0 and 0.4 or 1
        draw(self, COLUMN[name], tier == 0 and 1 or tier - 1)
        self:SetVertexColor(shade, shade, shade)
        self:SetAlpha(tier == 0 and 0.7 or 1)
        mark:SetShown(tier > 0 and sealed >= tier)
    end
    function icon:SetRank(rank)
        draw(self, rank, 3)
        self:SetVertexColor(1, 1, 1)
        self:SetAlpha(1)
        mark:Hide()
    end
    return icon
end

------------------------------------------------------------------------------------------------------------------ la ventana

local WIDTH, HEIGHT = 640, 560
local MEDIA = "Interface\\AddOns\\" .. Campfire.addon .. "\\Media\\"
local frame, head, current
local pages

local diary = { art = { 7, 2 }, label = "tabDiary" }
local zones = { art = { 6, 2 }, label = "tabZones" }
local share = { art = { 2, 2 }, label = "tabShare" }

local GOLD, FADED = { 1, 0.82, 0 }, { 0.73, 0.68, 0.59 }
local METAL = { { 0.88, 0.6, 0.38 }, { 0.87, 0.9, 0.93 }, { 1, 0.85, 0.29 } }

-- Un trozo de arte del juego en su sitio. Si el atlas falta, queda el color.
local function art(parent, layer, sub, x, y, w, h, name, r, g, b, a)
    local one = parent:CreateTexture(nil, layer, nil, sub)
    one:SetPoint("TOPLEFT", x, -y)
    one:SetSize(w, h)
    if not (name and atlas(one, name)) and r then one:SetColorTexture(r, g, b, a) end
    return one
end

local function gradient(one, way, from, to)
    one:SetColorTexture(1, 1, 1, 1)
    one:SetGradient(way, CreateColor(unpack(from)), CreateColor(unpack(to)))
end

local function slice(one, margin)
    if one.SetTextureSliceMargins then one:SetTextureSliceMargins(margin, margin, margin, margin) end
end

local function label(parent, font, x, y, width, justify)
    local one = text(parent, font, justify)
    one:SetPoint("TOPLEFT", x, -y)
    if width then one:SetWidth(width) end
    return one
end

local function bar(parent, x, y, width, height)
    local one = CreateFrame("StatusBar", nil, parent)
    one:SetPoint("TOPLEFT", x, -y)
    one:SetSize(width, height)
    one:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
    gradient(one:GetStatusBarTexture(), "VERTICAL", { 0.54, 0.33, 0.07, 1 }, { 0.88, 0.63, 0.17, 1 })
    local back = one:CreateTexture(nil, "BACKGROUND")
    back:SetAllPoints()
    back:SetColorTexture(0, 0, 0, 0.73)
    local rim = one:CreateTexture(nil, "ARTWORK", nil, 7)
    rim:SetPoint("TOPLEFT", -7, 7)
    rim:SetPoint("BOTTOMRIGHT", 7, -7)
    if atlas(rim, "legacy-progressbar-frame") then slice(rim, 9) end
    one.text = text(one, "GameFontHighlightSmall", "CENTER")
    one.text:SetPoint("CENTER", 0, 0)
    function one:SetProgress(value, goal, caption)
        self:SetMinMaxValues(0, goal)
        self:SetValue(math.min(value, goal))
        self.text:SetText(caption)
    end
    -- Lo que falta para la siguiente medalla; con el oro, llena.
    function one:SetCount(count, steps)
        local tier = Campfire.Tier(count, steps)
        local goal = steps[math.min(3, tier + 1)]
        self:SetProgress(count, goal, tier == 3 and number(count) or number(count) .. " / " .. number(goal))
        return tier
    end
    return one
end

local function explain(name, tip, steps, tier, sealed)
    local L = texts()
    GameTooltip:SetText(name, 1, 1, 1)
    GameTooltip:AddLine(tip, 1, 0.82, 0, true)
    GameTooltip:AddLine(tier == 3 and L.all or L.next:format(L.metals[tier + 1]:lower(), steps[tier + 1]), 1, 1, 1, true)
    if tier > 0 then
        local done = sealed >= tier
        GameTooltip:AddLine(done and L.sealed or L.unsealed, done and 0.25 or 1, done and 1 or 0.5, 0.25, true)
    end
end

-- La tarjeta de una medalla. La apagada se llama distinto según el tamaño del arte.
local function card(parent, width, height)
    local one = CreateFrame("Frame", nil, parent)
    one:SetSize(width, height)
    one:EnableMouse(true)
    local back = one:CreateTexture(nil, "BACKGROUND")
    back:SetAllPoints()
    function one:SetLit(lit)
        local found
        if lit then
            found = atlas(back, "legacy-challenge-cards")
        else
            found = atlas(back, "legacy-challenge-cards-diasble") or atlas(back, "legacy-challenge-cards-disable")
        end
        if not found then back:SetColorTexture(lit and 0.28 or 0.12, lit and 0.17 or 0.09, lit and 0.1 or 0.07, 1) end
        self.name:SetTextColor(unpack(lit and GOLD or FADED))
    end
    return one
end

local function scroller(page, x, y, right, bottom, step)
    local scroll = CreateFrame("ScrollFrame", nil, page)
    scroll:SetPoint("TOPLEFT", x, -y)
    scroll:SetPoint("BOTTOMRIGHT", page, "TOPLEFT", right, -bottom)
    -- MinimalScrollBar es una plantilla de EventFrame; creada como Slider se dibuja rota.
    local slider = CreateFrame("EventFrame", nil, page, "MinimalScrollBar")
    slider:SetPoint("TOPLEFT", scroll, "TOPRIGHT", 4, -2)
    slider:SetPoint("BOTTOMLEFT", scroll, "BOTTOMRIGHT", 4, 2)
    ScrollUtil.InitScrollFrameWithScrollBar(scroll, slider)
    slider:SetHideIfUnscrollable(true)
    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(1, 1)
    scroll:SetScrollChild(content)
    scroll:EnableMouseWheel(true)
    scroll:SetScript("OnMouseWheel", function(self, delta)
        self:SetVerticalScroll(math.max(0, math.min(self:GetVerticalScroll() - delta * step, self:GetVerticalScrollRange())))
    end)
    return scroll, content
end

---- La cabecera, igual en las tres páginas.
local top = {}

function top:Build(page)
    art(page, "BACKGROUND", -8, 2, 20, WIDTH - 3, HEIGHT - 23, "legacy-rewards-tracker-background", 0.07, 0.04, 0.03, 1)
    local paint = art(page, "BACKGROUND", -7, 3, 21, WIDTH - 5, 158)
    paint:SetTexture(MEDIA .. "CampfireHeader")
    local wide = WIDTH - 5
    gradient(art(page, "BORDER", 0, 3, 21, wide * 0.45, 158), "HORIZONTAL", { 0, 0, 0, 0.85 }, { 0, 0, 0, 0.67 })
    gradient(art(page, "BORDER", 0, 3 + wide * 0.45, 21, wide * 0.27, 158), "HORIZONTAL", { 0, 0, 0, 0.67 }, { 0, 0, 0, 0 })
    gradient(art(page, "BORDER", 1, 3, 124, wide, 55), "VERTICAL", { 0.05, 0.03, 0.02, 1 }, { 0.05, 0.03, 0.02, 0 })
    art(page, "ARTWORK", 0, 8, 172, WIDTH - 16, 14, "bank-divider")
    self.emblem = medalIcon(page, 122)
    self.emblem:SetPoint("TOPLEFT", 18, -46)
    local hover = CreateFrame("Frame", nil, page)
    hover:SetPoint("TOPLEFT", 18, -46)
    hover:SetSize(122, 122)
    hover:EnableMouse(true)
    tooltip(hover, function()
        local L = texts()
        local medals = Campfire.Medals()
        local sealed = Campfire.Medals(true)
        GameTooltip:SetText(top.rank:GetText(), 1, 1, 1)
        GameTooltip:AddLine(medals == 0 and L.none or (medals == 1 and L.medal:format(sealed) or L.medals:format(medals, sealed)), 1, 0.82, 0, true)
    end)
    self.name = label(page, "GameFontHighlightHuge", 152, 50)
    self.rank = label(page, "GameFontNormalLarge", 152, 82)
    self.bar = bar(page, 154, 113, 262, 14)
    self.next = label(page, "GameFontHighlightSmall", 152, 137)
    self.next:SetTextColor(0.85, 0.8, 0.72)
end

function top:Refresh()
    local L = texts()
    local medals, score = Campfire.Medals()
    local rank = Campfire.Rank(score)
    local goal = Campfire.RANKS[rank + 1]
    self.emblem:SetRank(rank)
    self.name:SetText(Campfire.me.name or "")
    self.rank:SetText(L.ranks[rank])
    self.bar:SetProgress(score, goal or math.max(1, score), L.points:format(goal and number(score) .. " / " .. number(goal) or number(score)))
    self.next:SetText(medals == 0 and L.none or goal and L.nextRank:format(L.ranks[rank + 1]) or L.topRank)
end

---- El diario: las seis profesiones, las zonas de la semana y lo que dice la web.
function diary:Build(page)
    self.cards = {}
    for i, craft in ipairs(Campfire.CRAFTS) do
        local one = card(page, 304, 82)
        one:SetPoint("TOPLEFT", 12 + (i - 1) % 2 * 312, -190 - math.floor((i - 1) / 2) * 86)
        one.icon = medalIcon(one, 68)
        one.icon:SetPoint("TOPLEFT", 10, -7)
        one.name = label(one, "GameFontNormalMed3", 88, 13)
        one.metal = text(one, "GameFontHighlightSmall", "RIGHT")
        one.metal:SetPoint("TOPRIGHT", -16, -15)
        one.bar = bar(one, 92, 47, 192, 13)
        tooltip(one, function()
            local L = texts()
            explain(L[craft.key], L[craft.key .. "Tip"], craft, Campfire.CraftTier(craft), Campfire.CraftTier(craft, true))
        end)
        self.cards[i] = one
    end
    art(page, "ARTWORK", 0, 12, 452, 616, 40, "ui-questtracker-primary-objective-header")
    self.week = label(page, "GameFontNormalMed3", 0, 463, WIDTH, "CENTER")
    self.zones = {}
    for i, x in ipairs({ 92, 352 }) do
        local medal = medalIcon(page, 34)
        medal:SetPoint("TOPLEFT", x, -494)
        self.zones[i] = { medal = medal, name = label(page, "GameFontHighlightMedium", x + 42, 503, 210) }
        self.zones[i].name:SetWordWrap(false)
    end
    self.news = label(page, "GameFontHighlightSmall", 12, 530, WIDTH - 24, "CENTER")
    self.news:SetTextColor(0.8, 0.75, 0.66)
    self.news:SetSpacing(1)
end

function diary:Refresh()
    local L, state, me = texts(), Campfire.state, Campfire.me
    for i, craft in ipairs(Campfire.CRAFTS) do
        local one = self.cards[i]
        local tier = one.bar:SetCount(me.count[craft.key] or 0, craft)
        one.icon:SetMedal(craft.key, tier, Campfire.CraftTier(craft, true))
        one.name:SetText(L[craft.key])
        one:SetLit(tier > 0)
        local metal = L.metals[tier] or ""
        one.metal:SetText(metal:sub(1, 1):upper() .. metal:sub(2))
        if METAL[tier] then one.metal:SetTextColor(unpack(METAL[tier])) end
    end
    self.week:SetText(L.week)
    for i, zone in ipairs(Campfire.WeekZones()) do
        local one = self.zones[i]
        one.medal:SetMedal("zone", 3, 0)
        one.name:SetText(zoneName(zone))
    end
    local lines, web = {}, {}
    if me.score then web[1] = L.web:format(number(me.score.points), me.score.place) end
    if state.news then
        web[#web + 1] = L.news:format(number(state.news.people), number(state.news.data))
        if state.news.top[1] then lines[1] = L.first:format(state.news.top[1][1]) end
    end
    if me.score and me.score.finds > 0 then lines[#lines + 1] = L.finds:format(me.score.finds) end
    if #web > 0 then table.insert(lines, 1, table.concat(web, "  ·  ")) end
    local second = table.concat(lines, "  ·  ", 2)
    self.news:SetText((lines[1] or "") .. (second ~= "" and "\n" .. second or ""))
end

---- Las zonas, en dos columnas.
-- Todas las zonas del juego: primero esta, luego las de la semana y después las más avanzadas.
local function zoneList()
    local list, seen, count = {}, {}, Campfire.me.count
    local here = Campfire.ZoneOf(clean(C_Map.GetBestMapForUnit("player")))
    local week = {}
    for _, zone in ipairs(Campfire.WeekZones()) do week[zone] = true end
    local function put(zone)
        if zone and not seen[zone] and C_Map.GetMapInfo(zone) then
            seen[zone] = true
            list[#list + 1] = { zone = zone, name = zoneName(zone), count = count.zones[zone] or 0, here = zone == here, week = week[zone] }
        end
    end
    put(here)
    for zone in pairs(count.zones) do put(zone) end
    for _, group in ipairs(Campfire.WEEK) do for _, zone in ipairs(group) do put(zone) end end
    for _, continent in ipairs({ 1414, 1415 }) do
        for _, info in ipairs(C_Map.GetMapChildrenInfo and C_Map.GetMapChildrenInfo(continent, 3) or {}) do put(info.mapID) end
    end
    table.sort(list, function(a, b)
        if a.here ~= b.here then return a.here end
        if a.week ~= b.week then return a.week or false end
        if a.count ~= b.count then return a.count > b.count end
        return a.name < b.name
    end)
    return list
end

function zones:Build(page)
    self.scroll, self.content = scroller(page, 12, 190, 616, 542, 59 * 2)
    self.cards = {}
end

function zones:Card(i)
    local one = card(self.content, 300, 56)
    one:SetPoint("TOPLEFT", (i - 1) % 2 * 304, -math.floor((i - 1) / 2) * 59)
    one.medal = medalIcon(one, 46)
    one.medal:SetPoint("TOPLEFT", 8, -5)
    one.name = label(one, "GameFontNormal", 62, 9)
    one.name:SetWordWrap(false)
    one.mark = text(one, "GameFontGreenSmall", "RIGHT")
    one.mark:SetPoint("TOPRIGHT", -10, -9)
    one.bar = bar(one, 66, 33, 218, 9)
    tooltip(one, function(self)
        local L, data = texts(), self.data
        explain(data.name, L.zoneTip, Campfire.ZONE, Campfire.ZoneTier(data.zone), Campfire.ZoneTier(data.zone, true))
        if data.week then GameTooltip:AddLine(L.weekHere, 0.25, 1, 0.25, true) end
    end)
    return one
end

function zones:Refresh()
    local L, list = texts(), zoneList()
    self.content:SetSize(604, math.ceil(#list / 2) * 59)
    for i, data in ipairs(list) do
        local one = self.cards[i] or self:Card(i)
        self.cards[i], one.data = one, data
        local tier = one.bar:SetCount(data.count, Campfire.ZONE)
        one.medal:SetMedal("zone", tier, Campfire.ZoneTier(data.zone, true))
        one.mark:SetText(data.here and (data.week and L.hereDouble or L.here) or data.week and L.double or "")
        one.name:SetWidth((data.here or data.week) and 222 - one.mark:GetStringWidth() or 228)
        one.name:SetText(data.name)
        one:SetLit(tier > 0)
        one:Show()
    end
    for i = #list + 1, #self.cards do self.cards[i]:Hide() end
    self.scroll:UpdateScrollChildRect()
end

---- Compartir: tus personajes a la izquierda y los tres pasos a la derecha.
local PANEL, ROOM = 280, 352

local function box(page, x, y, width)
    local one = CreateFrame("EditBox", nil, page, "InputBoxTemplate")
    one:SetPoint("TOPLEFT", x, -y)
    one:SetSize(width, 24)
    one:SetAutoFocus(false)
    one:SetMaxLetters(0)
    one:SetScript("OnEscapePressed", one.ClearFocus)
    return one
end

local function step(page, index, y)
    local parts = { art(page, "ARTWORK", 0, PANEL + 14, y - 7, 36, 36, "legacy-tree-frame-level-circle", 0, 0, 0, 0.6) }
    parts[2] = label(page, "GameFontNormalMed3", PANEL + 14, y + 4, 36, "CENTER")
    parts[2]:SetText(tostring(index))
    parts[3] = label(page, "GameFontHighlight", PANEL + 56, y + 5, ROOM - 62)
    return parts
end

function share:Build(page)
    self.yours = label(page, "GameFontNormalMed3", 14, 190)
    self.scroll, self.content = scroller(page, 0, 205, 272, 546, 80)
    self.who = {}

    local panel = art(page, "BORDER", 2, PANEL, 188, ROOM, 358, "glues-characterselect-card-singles", 0.1, 0.07, 0.05, 1)
    slice(panel, 16)
    self.title = label(page, "GameFontNormalLarge", PANEL + 12, 206, ROOM - 24, "CENTER")
    self.text = label(page, "GameFontHighlightSmall", PANEL + 16, 230, ROOM - 32, "CENTER")
    self.medals = {}
    for i = 1, 5 do self.medals[i] = medalIcon(page, 54) end

    self.next = CreateFrame("Button", nil, page, "UIPanelButtonTemplate")
    self.next:SetSize(170, 24)
    self.next:SetPoint("TOPLEFT", PANEL + (ROOM - 170) / 2, -272)
    self.next:SetScript("OnClick", function() share:Refresh(true) end)

    self.steps = { step(page, 1, 320), step(page, 2, 388), step(page, 3, 424) }

    local link = box(page, PANEL + 30, 352, ROOM - 46)
    link:SetScript("OnTextChanged", function(self, user) if user then self:SetText(share.link or "") self:HighlightText() end end)
    link:SetScript("OnMouseUp", function(self) self:SetFocus() self:HighlightText() end)
    link:SetScript("OnKeyDown", function(_, key) if key == "C" and (IsControlKeyDown() or IsMetaKeyDown()) then share:Copied() end end)
    self.box = link

    local code = box(page, PANEL + 30, 454, ROOM - 134)
    code:SetScript("OnEnterPressed", function() share:Seal() end)
    self.code = code
    self.seal = CreateFrame("Button", nil, page, "UIPanelButtonTemplate")
    self.seal:SetSize(88, 24)
    self.seal:SetPoint("TOPLEFT", PANEL + ROOM - 98, -454)
    self.seal:SetScript("OnClick", function() share:Seal() end)
    self.result = label(page, "GameFontGreenSmall", PANEL + 12, 482, ROOM - 24, "CENTER")

    self.privacy = label(page, "GameFontDisableSmall", PANEL + 16, 500, ROOM - 32, "CENTER")
end

function share:Who(i)
    local row = CreateFrame("Frame", nil, self.content)
    row:SetPoint("TOPLEFT", 0, -(i - 1) * 80)
    row:SetSize(272, 80)
    row.back = row:CreateTexture(nil, "BACKGROUND")
    row.medal = medalIcon(row, 56)
    row.medal:SetPoint("TOPLEFT", 18, -16)
    row.name = label(row, "GameFontNormalMed3", 82, 22, 180)
    row.name:SetWordWrap(false)
    row.rank = label(row, "GameFontHighlightSmall", 82, 42, 180)
    row.rank:SetTextColor(0.85, 0.8, 0.72)
    row.count = label(row, "GameFontHighlightSmall", 82, 57, 180)
    return row
end

-- El personaje que juega va primero y con la tarjeta iluminada.
function share:Characters()
    local L, list = texts(), Campfire.Everyone()
    self.yours:SetText(L.yours)
    self.content:SetSize(272, #list * 80)
    for i, one in ipairs(list) do
        local row = self.who[i] or self:Who(i)
        self.who[i] = row
        local mine = one == Campfire.me
        row.back:ClearAllPoints()
        row.back:SetPoint("TOPLEFT", mine and 0 or 8, mine and 0 or -7)
        row.back:SetSize(mine and 272 or 256, mine and 90 or 76)
        if not atlas(row.back, mine and "glues-characterselect-card-selected" or "glues-characterselect-card-singles") then
            row.back:SetColorTexture(mine and 0.3 or 0.12, mine and 0.2 or 0.09, mine and 0.1 or 0.07, 1)
        end
        local _, score = Campfire.Medals(false, one)
        local rank, count = Campfire.Rank(score), Campfire.Count(one)
        row.medal:SetRank(rank)
        row.name:SetText(one.name or "?")
        row.rank:SetText(L.ranks[rank])
        row.count:SetText(count > 0 and L.pending:format(count) or L.shared)
        row.count:SetTextColor(count > 0 and 1 or 0.44, count > 0 and 1 or 0.86, count > 0 and 1 or 0.44)
        row:Show()
    end
    for i = #list + 1, #self.who do self.who[i]:Hide() end
    self.scroll:UpdateScrollChildRect()
end

-- Las medallas sin sellar de todos los personajes, las que caben.
local function fresh()
    local list = {}
    for _, who in ipairs(Campfire.Everyone()) do
        for _, craft in ipairs(Campfire.CRAFTS) do
            local tier = Campfire.CraftTier(craft, false, who)
            if tier > Campfire.CraftTier(craft, true, who) then list[#list + 1] = { craft.key, tier } end
        end
        for zone in pairs(who.count.zones) do
            local tier = Campfire.ZoneTier(zone, false, who)
            if tier > Campfire.ZoneTier(zone, true, who) then list[#list + 1] = { "zone", tier } end
        end
    end
    return list
end

-- El enlace no cambia mientras se copia, aunque se descubra algo a la vez.
function share:Refresh(new)
    local L = texts()
    if new then
        self.link, self.count, self.taken = Campfire.Link()
        self.done = nil
        self.result:SetText("")
        self.code:SetText("")
    end
    self:Characters()
    local waiting = self.link ~= nil
    local medals = fresh()
    if not waiting then
        self.title:SetText(L.nothing)
        self.text:SetText(L.shareNone)
    elseif self.done then
        self.title:SetText(L.thanks)
        self.text:SetText(self.done)
    elseif self.count == 0 then
        self.title:SetText(L.nothing)
        self.text:SetText(L.again)
    else
        self.title:SetText(self.count == 1 and L.foundOne or L.found:format(self.count))
        self.text:SetText(#medals == 0 and L.shareThem or #medals == 1 and L.sealOne or L.sealThem:format(#medals))
    end
    local shown = not self.done and math.min(#medals, #self.medals) or 0
    for i, icon in ipairs(self.medals) do
        if i <= shown then
            icon:ClearAllPoints()
            icon:SetPoint("TOPLEFT", PANEL + (ROOM - shown * 62 + 8) / 2 + (i - 1) * 62, -252)
            icon:SetMedal(medals[i][1], medals[i][2], 0)
            icon:Show()
        else
            icon:Hide()
        end
    end
    self.next:SetText(L.nextLink)
    self.next:SetShown(self.done ~= nil and Campfire.Count() > 0)
    for i, parts in ipairs(self.steps) do
        parts[3]:SetText(L["step" .. i])
        for _, part in ipairs(parts) do part:SetShown(waiting) end
    end
    self.seal:SetText(L.seal)
    self.box:SetShown(waiting)
    self.code:SetShown(waiting)
    self.seal:SetShown(waiting)
    self.privacy:SetText(L.privacy)
    if new and self.link then
        self.box:SetText(self.link)
        self.box:SetCursorPosition(0)
        self.box:SetFocus()
        self.box:HighlightText()
    end
end

function share:Copied()
    if not self.taken then return end
    local taken = self.taken
    self.taken = nil
    local L = texts()
    taken()
    self.done = L.copied .. (Campfire.Count() > 0 and "\n" .. L.more:format(Campfire.Count()) or "")
    self:Refresh()
end

function share:Seal()
    local L = texts()
    local count, why = Campfire.Seal(self.code:GetText())
    self.code:ClearFocus()
    self.result:SetFontObject(count and "GameFontGreenSmall" or "GameFontRedSmall")
    self.result:SetText(count and (count > 0 and L.sealedNow:format(count) or L.sealedNone) or L[why])
    if count then
        self.code:SetText("")
        PlaySound(SOUNDKIT.IG_QUEST_LIST_COMPLETE or SOUNDKIT.IG_CHARACTER_INFO_TAB)
        self:Refresh()
    end
end

pages = { diary, zones, share }

local function paint(new)
    top:Refresh()
    pages[current]:Refresh(new)
end

local function sideTab(index, page)
    local tab = CreateFrame("Button", nil, frame)
    tab:SetSize(55, 60)
    tab:SetPoint("TOPLEFT", frame, "TOPRIGHT", 1, -60 - (index - 1) * 62)
    local back = tab:CreateTexture(nil, "BACKGROUND")
    back:SetPoint("CENTER")
    atlas(back, "common-sidetab", true)
    local icon = tab:CreateTexture(nil, "ARTWORK")
    icon:SetSize(40, 40)
    icon:SetPoint("CENTER", -3, 0)
    draw(icon, page.art[1], page.art[2])
    tab.selected = tab:CreateTexture(nil, "OVERLAY")
    tab.selected:SetPoint("CENTER")
    atlas(tab.selected, "common-sidetab-selected", true)
    local hover = tab:CreateTexture(nil, "HIGHLIGHT")
    hover:SetPoint("CENTER")
    atlas(hover, "common-sidetab-hover", true)
    tooltip(tab, function() GameTooltip:SetText(texts()[page.label], 1, 1, 1) end)
    tab:SetScript("OnClick", function()
        PlaySound(SOUNDKIT.IG_CHARACTER_INFO_TAB)
        Campfire.Open(index)
    end)
    return tab
end

local function build()
    frame = CreateFrame("Frame", "CampfireDiaryFrame", UIParent, "ButtonFrameTemplate")
    frame:Hide()
    -- La ventana de algún addon está en la capa HIGH, y el diario se abre desde ella.
    frame:SetFrameStrata("DIALOG")
    frame:SetSize(WIDTH, HEIGHT)
    frame:SetPoint("CENTER", 0, 20)
    frame:SetToplevel(true)
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
    if _G.ButtonFrameTemplate_HidePortrait then _G.ButtonFrameTemplate_HidePortrait(frame) end
    if _G.ButtonFrameTemplate_HideButtonBar then _G.ButtonFrameTemplate_HideButtonBar(frame) end
    if frame.Inset then frame.Inset:Hide() end
    table.insert(UISpecialFrames, "CampfireDiaryFrame")
    local function layer(level)
        local one = CreateFrame("Frame", nil, frame)
        one:SetAllPoints()
        one:SetFrameLevel(frame:GetFrameLevel() + level)
        return one
    end
    head = layer(5)
    top:Build(head)
    for index, page in ipairs(pages) do
        page.tab = sideTab(index, page)
        page.frame = layer(10)
        page.frame:Hide()
        page:Build(page.frame)
    end
    -- La caja se queda el teclado: en combate estorba.
    frame:RegisterEvent("PLAYER_REGEN_DISABLED")
    frame:SetScript("OnEvent", frame.Hide)
    frame:SetScript("OnShow", function() PlaySound(SOUNDKIT.IG_SPELLBOOK_OPEN) end)
    frame:SetScript("OnHide", function() PlaySound(SOUNDKIT.IG_SPELLBOOK_CLOSE) end)
end

-- 1: el diario; 2: las zonas; 3: compartir.
function Campfire.Open(index)
    -- Con las opciones del juego abiertas, quedaría detrás de ellas.
    if SettingsPanel and SettingsPanel:IsShown() then SettingsPanel:Close(true) end
    if not frame then build() end
    current = index or 1
    frame:SetTitle(texts().title)
    for i, other in ipairs(pages) do
        other.tab.selected:SetShown(i == current)
        other.frame:SetShown(i == current)
    end
    frame:Show()
    paint(true)
    return frame
end

-- Para el menú de cada addon: «Diario del explorador» y «Compartir lo descubierto (12)».
function Campfire.Menu()
    local L, count = texts(), Campfire.Count()
    return { { L.title, function() Campfire.Open(1) end }, { L.sharePlain .. (count > 0 and " (" .. count .. ")" or ""), function() Campfire.Open(3) end } }
end

-- Nombre y ayuda de sus dos casillas en las opciones. Se puede pedir antes de entrar al mundo, cuando aún no trabaja ninguna copia.
function Campfire.Options()
    local L, act = texts(), NS.CampfireDo
    return {
        { "campfire", L.option, L.optionTip, function() return act.IsOn() ~= false end, function(value) act.SetOn(value) end },
        { "campfireNotices", L.notices, L.noticesTip, function() return act.HasNotices() ~= false end, function(value) act.SetNotices(value) end },
    }
end

------------------------------------------------------------------------------------------------------------------ los avisos

local toast, queue = nil, {}

local function buildToast()
    toast = CreateFrame("Button", nil, UIParent, "BackdropTemplate")
    toast:SetSize(270, 74)
    toast:SetPoint("TOP", 0, -170)
    toast:SetFrameStrata("HIGH")
    toast:SetBackdrop({ bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background-Dark", edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Gold-Border",
        edgeSize = 20, insets = { left = 5, right = 5, top = 5, bottom = 5 } })
    toast.icon = medalIcon(toast, 56)
    toast.icon:SetPoint("LEFT", 12, 0)
    toast.title = text(toast, "GameFontNormal")
    toast.title:SetPoint("TOPLEFT", 78, -21)
    toast.sub = text(toast, "GameFontHighlightSmall")
    toast.sub:SetPoint("TOPLEFT", 78, -39)
    toast:SetScript("OnClick", function(self)
        self:Hide()
        if not blocked() then Campfire.Open(self.page) end
    end)
    toast:Hide()
end

local function nextToast()
    if toast and toast:IsShown() or not queue[1] or InCombatLockdown() then return end
    if not toast then buildToast() end
    local one = table.remove(queue, 1)
    toast.page = one.page
    if one.rank then toast.icon:SetRank(one.rank) else toast.icon:SetMedal(one.icon, one.tier, 0) end
    toast.title:SetText(one.title)
    toast.sub:SetText(one.sub)
    toast:SetWidth(math.max(230, 100 + math.max(toast.title:GetStringWidth(), toast.sub:GetStringWidth())))
    toast:Show()
    if not one.week then PlaySound(SOUNDKIT.UI_EPICLOOT_TOAST or SOUNDKIT.IG_QUEST_LIST_COMPLETE or 618) end
    C_Timer.After(5, function()
        toast:Hide()
        C_Timer.After(0.5, nextToast)
    end)
end

local function notify(one)
    if not Campfire.HasNotices() then return end
    queue[#queue + 1] = one
    if #queue > 4 then table.remove(queue, 1) end
    nextToast()
end

local reached
local function medal(what, tier)
    local L = texts()
    local zone = type(what) == "number"
    notify({ icon = zone and "zone" or what, tier = tier, title = L.toast:format(L.metals[tier]), sub = zone and zoneName(what) or L[what], page = zone and 2 or 1 })
    local rank = Campfire.Rank(select(2, Campfire.Medals()))
    if reached and rank > reached then notify({ rank = rank, title = L.newRank, sub = L.ranks[rank], page = 1 }) end
    reached = math.max(reached or 0, rank)
end

-- Al entrar en una zona de la semana, una vez por semana.
local function weekNotice()
    if blocked() or not Campfire.IsOn() then return end
    local here = Campfire.ZoneOf(clean(C_Map.GetBestMapForUnit("player")))
    local week, turn = Campfire.WeekZones()
    local state = Campfire.state
    for _, zone in ipairs(week) do
        state.weekSeen = state.weekSeen or {}
        if zone == here and state.weekSeen[zone] ~= turn then
            state.weekSeen[zone] = turn
            notify({ icon = "zone", tier = 3, week = true, title = zoneName(zone), sub = texts().weekHere, page = 2 })
        end
    end
end

local function ask()
    if not Campfire.Due() then return end
    Campfire.Asked()
    local L, medals = texts(), Campfire.Unsealed()
    StaticPopupDialogs.CAMPFIRE_SHARE = {
        text = L.ask:format(Campfire.Count(), medals > 0 and L.askMedals:format(medals) or L.askPlain),
        button1 = L.share, button2 = L.later, OnAccept = function() Campfire.Open(3) end,
        timeout = 0, whileDead = false, hideOnEscape = true, preferredIndex = 3,
    }
    StaticPopup_Show("CAMPFIRE_SHARE")
end

----------------------------------------------------------------------------------------------------- lo que ven los demás

local ranks, sent, refused = {}, {}, {}

local function group() return IsInGroup() and (IsInRaid() and "RAID" or "PARTY") or nil end

local function send(message, channel)
    if not channel or refused[channel] or blocked() or not Campfire.IsOn() then return end
    if channel == "GUILD" and not IsInGuild() then return end
    if C_ChatInfo.InChatMessagingLockdown and C_ChatInfo.InChatMessagingLockdown() then return end
    local key = channel .. message:sub(1, 1)
    if sent[key] and GetTime() - sent[key] < GAP then return end
    sent[key] = GetTime()
    local ok, result = pcall(C_ChatInfo.SendAddonMessage, MESSAGES, message, channel)
    local results = Enum.SendAddonMessageResult
    if not ok or results and result == results.InvalidChatType then refused[channel] = true end
end

-- Solo cuentan las medallas selladas.
local function announce(channel)
    local _, score = Campfire.Medals(true)
    if Campfire.Rank(score) > 0 then send("R" .. score, channel) end
end

local heardNews = 0
local function spread()
    local news = Campfire.state.news
    if news and news.date > heardNews then send("B" .. news.text, "GUILD") end
end

local function onMessage(prefix, message, _, sender)
    prefix, message, sender = clean(prefix), clean(message), clean(sender)
    if prefix ~= MESSAGES or type(message) ~= "string" or type(sender) ~= "string" then return end
    if message:sub(1, 1) == "R" then
        local score = tonumber(message:match("^R(%d%d?%d?)$"))
        if score then ranks[Ambiguate and Ambiguate(sender, "none") or sender] = Campfire.Rank(math.min(score, 200)) end
    elseif message:sub(1, 1) == "B" then
        local news = Campfire.ReadNews(message:sub(2))
        if not news then return end
        heardNews = math.max(heardNews, news.date)
        Campfire.TakeNews(news)
    end
end

-- Quién descubrió a un PNJ, si vino con esta versión de algún addon.
local function finder(guid)
    local id = type(guid) == "string" and guid:match("^Creature%-.-%-(%d+)%-%x+$")
    if not id then return end
    for _, copy in ipairs(_G.CampfireData.copies) do
        local found = copy.ns.CampfireNews and copy.ns.CampfireNews.found
        if found and found["p" .. id] then return found["p" .. id] end
    end
end

local function unitLines(tip)
    if tip ~= GameTooltip or not tip.GetUnit then return end
    local _, unit = tip:GetUnit()
    unit = clean(unit)
    if not unit then return end
    if clean(UnitIsPlayer(unit)) then
        local rank
        if clean(UnitIsUnit(unit, "player")) then
            rank = Campfire.Rank(select(2, Campfire.Medals(true)))
        else
            local name = clean(GetUnitName(unit, true))
            rank = name and ranks[name]
        end
        if rank and rank > 0 then tip:AddLine(("|T%s:22:22:0:0:1024:512:%d:%d:384:512|t %s"):format(ART, rank * 128, rank * 128 + 128, texts().ranks[rank]), 1, 0.6, 0.2) end
    else
        local name = finder(clean(UnitGUID(unit)))
        if name then tip:AddLine(texts().foundBy:format(name), 1, 0.6, 0.2) end
    end
end

local function hookTooltip()
    if TooltipDataProcessor and Enum.TooltipDataType and Enum.TooltipDataType.Unit then
        TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, unitLines)
    else
        pcall(GameTooltip.HookScript, GameTooltip, "OnTooltipSetUnit", unitLines)
    end
end

------------------------------------------------------------------------------------------------------------------- arranque

local groupSize, refreshing = 0, false

local function onEvent(_, event, ...)
    if event == "CHAT_MSG_ADDON" then
        onMessage(...)
    elseif event == "GROUP_ROSTER_UPDATE" then
        local size = GetNumGroupMembers() or 0
        if size > groupSize then C_Timer.After(math.random(3, 10), function() announce(group()) end) end
        groupSize = size
    elseif event == "PLAYER_REGEN_ENABLED" then
        C_Timer.After(1, nextToast)
    elseif event == "PLAYER_REGEN_DISABLED" then
        if StaticPopup_Hide then StaticPopup_Hide("CAMPFIRE_SHARE") end
    else
        C_Timer.After(8, function()
            weekNotice()
            ask()
        end)
    end
end

local function start()
    hookTooltip()
    local events = CreateFrame("Frame")
    for _, event in ipairs({ "PLAYER_ENTERING_WORLD", "PLAYER_UPDATE_RESTING", "ZONE_CHANGED_NEW_AREA", "PLAYER_REGEN_ENABLED", "PLAYER_REGEN_DISABLED" }) do
        events:RegisterEvent(event)
    end
    events:SetScript("OnEvent", onEvent)
    if not (C_ChatInfo and C_ChatInfo.SendAddonMessage and C_ChatInfo.RegisterAddonMessagePrefix) then return end
    C_ChatInfo.RegisterAddonMessagePrefix(MESSAGES)
    events:RegisterEvent("CHAT_MSG_ADDON")
    events:RegisterEvent("GROUP_ROSTER_UPDATE")
    groupSize = GetNumGroupMembers() or 0
    local function round()
        announce("GUILD")
        announce(group())
        C_Timer.After(math.random(5, 25), spread)
    end
    -- Al azar, para que no hablen todos a la vez.
    C_Timer.After(math.random(20, 60), function()
        round()
        C_Timer.NewTicker(ROUND, round)
    end)
end

Campfire.Listen(function(what, ...)
    if what == "READY" then
        reached = Campfire.Rank(select(2, Campfire.Medals()))
        start()
    elseif what == "MEDAL" then
        medal(...)
    elseif what == "SEALED" then
        announce("GUILD")
        announce(group())
        C_Timer.After(5, spread)
    elseif frame and frame:IsShown() and not refreshing then
        -- Los descubrimientos llegan a puñados: se repinta una vez.
        refreshing = true
        C_Timer.After(0.3, function()
            refreshing = false
            if frame:IsShown() then paint() end
        end)
    end
end)
