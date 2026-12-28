local _, NS = ...
-- luacheck: read globals SettingsPanel C_Map C_Texture C_Timer C_ChatInfo BreakUpLargeNumbers IsControlKeyDown IsMetaKeyDown PlaySound SOUNDKIT Ambiguate
-- luacheck: read globals StaticPopup_Show StaticPopup_Hide UnitIsPlayer UnitIsUnit GetUnitName UnitGUID TooltipDataProcessor Enum GameTooltip
-- luacheck: read globals CreateFrame UIParent ScrollUtil GetLocale GetTime InCombatLockdown IsInInstance IsInGroup IsInRaid IsInGuild GetNumGroupMembers
-- luacheck: globals StaticPopupDialogs UISpecialFrames, ignore 432/self

-- La cara de Campfire.lua: el diario del explorador, los avisos y lo que ven los demás. Como allí, el mismo archivo vale para
-- todos los addons y solo trabaja una copia.
local Campfire = NS.Campfire
local clean = Campfire.Clean
local MESSAGES = "CampfireExp"          -- mensajes ocultos entre jugadores: el rango y el boletín de la web
local ROUND, GAP = 900, 60              -- segundos entre dos anuncios, y como mínimo entre dos mensajes por el mismo canal
local ICONS = { zone = "INV_Misc_Map_01", diary = "INV_Misc_Book_11", share = "INV_Scroll_03" }
-- La hoja de medallas: una fila por metal (bronce, plata y oro) y la cuarta con los rangos.
local ART = "Interface\\AddOns\\" .. Campfire.addon .. "\\Media\\CampfireMedals"
local COLUMN = { herb = 0, ore = 1, quest = 2, vendor = 3, trainer = 4, chest = 5, zone = 6 }

local TEXTS = {
    es = {
        title = "Diario del explorador", tabDiary = "Diario", tabZones = "Zonas", tabShare = "Compartir",
        ranks = { [0] = "Caminante", "Explorador", "Rastreador", "Cartógrafo", "Maestro cartógrafo", "Gran explorador", "Leyenda de Azeroth" },
        metals = { "bronce", "plata", "oro" },
        herb = "Herborista", ore = "Minero", quest = "Mensajero", vendor = "Tasador", trainer = "Buscador de maestros", chest = "Cazador de tesoros",
        herbTip = "Hierbas en sitios distintos.", oreTip = "Vetas en sitios distintos.", questTip = "Quién da y recoge misiones, y dónde se hacen.",
        vendorTip = "Vendedores distintos con los que has hablado.", trainerTip = "Instructores distintos con los que has hablado.", chestTip = "Cofres y objetos que has abierto en sitios distintos.",
        zoneTip = "Sitios distintos que has descubierto en esta zona.", next = "Para la medalla de %s: %d.", all = "Todas las medallas conseguidas.",
        medals = "%d medallas, %d selladas", medal = "1 medalla, %d selladas", none = "Juega y se irán apuntando solas.",
        sealed = "Sellada: ya está en la web.", unsealed = "Sin sellar: compártela para que la vean los demás.",
        nextRank = "Siguiente rango: %s", web = "%d puntos en la web, puesto %d", finds = "Descubridor de %d sitios que no conocía nadie.",
        week = "Zonas de la semana: puntos dobles", weekHere = "Esta semana, aquí los descubrimientos valen el doble.",
        news = "Entre todos: %d exploradores y %d datos.", first = "Primero, %s.",
        toast = "Medalla de %s", newRank = "Nuevo rango", here = "Estás aquí",
        share = "Compartir", sharePlain = "Compartir lo descubierto", shareNone = "Todavía no hay nada nuevo que compartir. Sigue jugando: se apunta solo.",
        step1 = "Has descubierto |cffffd100%d|r cosas nuevas. Compártelas y sella tus medallas.",
        steps = "1. Pulsa |cffffd100Ctrl+C|r para copiar este enlace.\n2. Pégalo en tu navegador y pulsa Enviar.",
        again = "No hay nada nuevo. Este es el último enlace que copiaste, por si no llegaste a enviarlo:",
        copied = "¡Copiado, gracias! Pégalo en tu navegador y pulsa Enviar.", more = "Quedan %d cosas más, en otro enlace.", nextLink = "Siguiente enlace",
        step3 = "3. Pega aquí el código que te da la web:", seal = "Sellar",
        sealedNow = "¡Listo! Medallas selladas: %d.", sealedNone = "¡Listo! Tus puntos están al día.", wrong = "Ese código está incompleto. Cópialo otra vez de la web.",
        other = "Ese código es de otra instalación del addon.",
        privacy = "Solo van sitios, misiones, precios y botín, y tu nombre si quieres salir en el ranking. Verás los datos antes de enviarlos.",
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
        herbTip = "Herbs in different places.", oreTip = "Veins in different places.", questTip = "Who gives and takes quests, and where they are done.",
        vendorTip = "Different vendors you have talked to.", trainerTip = "Different trainers you have talked to.", chestTip = "Chests and objects opened in different places.",
        zoneTip = "Different places you have discovered in this zone.", next = "For the %s medal: %d.", all = "Every medal earned.",
        medals = "%d medals, %d sealed", medal = "1 medal, %d sealed", none = "Just play: they are noted on their own.",
        sealed = "Sealed: it is on the website.", unsealed = "Not sealed: share it so that others can see it.",
        nextRank = "Next rank: %s", web = "%d points on the website, place %d", finds = "Discoverer of %d places nobody knew.",
        week = "Zones of the week: double points", weekHere = "This week, discoveries here are worth double.",
        news = "All together: %d explorers and %d facts.", first = "In the lead, %s.",
        toast = "%s medal", newRank = "New rank", here = "You are here",
        share = "Share", sharePlain = "Share what you found", shareNone = "Nothing new to share yet. Keep playing: it is noted on its own.",
        step1 = "You have discovered |cffffd100%d|r new things. Share them and seal your medals.",
        steps = "1. Press |cffffd100Ctrl+C|r to copy this link.\n2. Paste it in your browser and press Send.",
        again = "Nothing new. This is the last link you copied, in case you did not send it:",
        copied = "Copied, thank you! Paste it in your browser and press Send.", more = "%d more things left, in another link.", nextLink = "Next link",
        step3 = "3. Paste here the code the website gives you:", seal = "Seal",
        sealedNow = "Done! Medals sealed: %d.", sealedNone = "Done! Your points are up to date.", wrong = "That code is incomplete. Copy it again from the website.",
        other = "That code belongs to another installation of the addon.",
        privacy = "Only places, quests, prices and loot, and your name if you want to be on the ranking. You will see the data before sending it.",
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

local function bar(parent)
    local one = CreateFrame("StatusBar", nil, parent)
    one:SetStatusBarTexture("Interface\\PaperDollInfoFrame\\UI-Character-Skills-Bar")
    one:SetStatusBarColor(0.72, 0.5, 0.12)
    one:SetHeight(13)
    local back = one:CreateTexture(nil, "BACKGROUND")
    back:SetAllPoints()
    back:SetColorTexture(0, 0, 0, 0.45)
    one.text = text(one, "GameFontHighlightSmall", "CENTER")
    one.text:SetPoint("CENTER", 0, 1)
    -- Lo que falta para la siguiente; con el oro, llena.
    function one:SetCount(count, steps)
        local tier = Campfire.Tier(count, steps)
        local goal = steps[math.min(3, tier + 1)]
        self:SetMinMaxValues(0, goal)
        self:SetValue(math.min(count, goal))
        self.text:SetText(tier == 3 and number(count) or number(count) .. " / " .. number(goal))
        return tier, goal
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

------------------------------------------------------------------------------------------------------------------ la ventana

local WIDTH, HEIGHT = 420, 524
local frame, current
local pages

local diary = { icon = "diary", label = "tabDiary" }
local zones = { icon = "zone", label = "tabZones" }
local share = { icon = "share", label = "tabShare" }

function diary:Build(page)
    self.emblem = medalIcon(page, 58)
    self.emblem:SetPoint("TOPLEFT", 66, -24)
    self.rank = text(page, "GameFontNormalLarge")
    self.rank:SetPoint("TOPLEFT", 132, -32)
    self.sub = text(page, "GameFontHighlightSmall")
    self.sub:SetPoint("TOPLEFT", self.rank, "BOTTOMLEFT", 0, -4)
    self.sub:SetSpacing(2)
    self.rows = {}
    for i, craft in ipairs(Campfire.CRAFTS) do
        local row = CreateFrame("Frame", nil, page)
        row:SetPoint("TOPLEFT", 20, -86 - (i - 1) * 49)
        row:SetSize(WIDTH - 40, 48)
        row:EnableMouse(true)
        row.icon = medalIcon(row, 46)
        row.icon:SetPoint("LEFT", 0, 0)
        row.name = text(row, "GameFontNormal")
        row.name:SetPoint("TOPLEFT", 56, -7)
        row.bar = bar(row)
        row.bar:SetPoint("BOTTOMLEFT", 56, 7)
        row.bar:SetPoint("BOTTOMRIGHT", -8, 7)
        tooltip(row, function()
            local L = texts()
            explain(L[craft.key], L[craft.key .. "Tip"], craft, Campfire.CraftTier(craft), Campfire.CraftTier(craft, true))
        end)
        self.rows[i] = row
    end
    self.week = text(page, "GameFontNormal", "CENTER")
    self.week:SetPoint("TOP", 0, -386)
    self.weekZones = text(page, "GameFontHighlight", "CENTER")
    self.weekZones:SetPoint("TOP", self.week, "BOTTOM", 0, -4)
    self.news = text(page, "GameFontHighlightSmall", "CENTER")
    self.news:SetPoint("BOTTOM", 0, 18)
    self.news:SetWidth(WIDTH - 60)
    self.news:SetSpacing(3)
end

function diary:Refresh()
    local L, state = texts(), Campfire.state
    local medals, score = Campfire.Medals()
    local sealed = Campfire.Medals(true)
    local rank = Campfire.Rank(score)
    self.emblem:SetRank(rank)
    self.rank:SetText(L.ranks[rank])
    self.sub:SetText(medals == 0 and L.none or (medals == 1 and L.medal:format(sealed) or L.medals:format(medals, sealed))
        .. (L.ranks[rank + 1] and "\n|cff9d9d9d" .. L.nextRank:format(L.ranks[rank + 1]) .. "|r" or ""))
    for i, craft in ipairs(Campfire.CRAFTS) do
        local row = self.rows[i]
        row.name:SetText(L[craft.key])
        row.icon:SetMedal(craft.key, row.bar:SetCount(state.count[craft.key] or 0, craft), Campfire.CraftTier(craft, true))
    end
    local week = Campfire.WeekZones()
    self.week:SetText(L.week)
    self.weekZones:SetText(zoneName(week[1]) .. "  -  " .. zoneName(week[2]))
    local lines = {}
    if state.score then
        lines[1] = "|cffffd100" .. L.web:format(number(state.score.points), state.score.place) .. "|r"
        if state.score.finds > 0 then lines[2] = L.finds:format(state.score.finds) end
    end
    if state.news then
        lines[#lines + 1] = L.news:format(number(state.news.people), number(state.news.data))
            .. (state.news.top[1] and " " .. L.first:format(state.news.top[1][1]) or "")
    end
    self.news:SetText(table.concat(lines, "\n"))
end

local ROW = 30
function zones:Build(page)
    local scroll = CreateFrame("ScrollFrame", nil, page)
    scroll:SetPoint("TOPLEFT", 16, -68)
    scroll:SetPoint("BOTTOMRIGHT", -30, 12)
    -- MinimalScrollBar es una plantilla de EventFrame; creada como Slider se dibuja rota.
    local slider = CreateFrame("EventFrame", nil, page, "MinimalScrollBar")
    slider:SetPoint("TOPLEFT", scroll, "TOPRIGHT", 6, -2)
    slider:SetPoint("BOTTOMLEFT", scroll, "BOTTOMRIGHT", 6, 2)
    ScrollUtil.InitScrollFrameWithScrollBar(scroll, slider)
    slider:SetHideIfUnscrollable(true)
    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(1, 1)
    scroll:SetScrollChild(content)
    scroll:EnableMouseWheel(true)
    scroll:SetScript("OnMouseWheel", function(self, delta)
        self:SetVerticalScroll(math.max(0, math.min(self:GetVerticalScroll() - delta * ROW * 3, self:GetVerticalScrollRange())))
    end)
    self.scroll, self.content, self.rows = scroll, content, {}
end

-- Todas las zonas del juego: primero esta, luego las de la semana y después las más avanzadas.
local function zoneList()
    local list, seen, state = {}, {}, Campfire.state
    local here = Campfire.ZoneOf(clean(C_Map.GetBestMapForUnit("player")))
    local week = {}
    for _, zone in ipairs(Campfire.WeekZones()) do week[zone] = true end
    local function put(zone)
        if zone and not seen[zone] and C_Map.GetMapInfo(zone) then
            seen[zone] = true
            list[#list + 1] = { zone = zone, name = zoneName(zone), count = state.count.zones[zone] or 0, here = zone == here, week = week[zone] }
        end
    end
    put(here)
    for zone in pairs(state.count.zones) do put(zone) end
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

function zones:Row(i)
    local row = CreateFrame("Frame", nil, self.content)
    row:SetPoint("TOPLEFT", 0, -(i - 1) * ROW)
    row:SetSize(WIDTH - 50, ROW)
    row:EnableMouse(true)
    row.medal = medalIcon(row, 28)
    row.medal:SetPoint("LEFT", 0, 0)
    row.name = text(row, "GameFontNormal")
    row.name:SetPoint("LEFT", 34, 0)
    row.name:SetWidth(164)
    row.name:SetWordWrap(false)
    row.bar = bar(row)
    row.bar:SetWidth(158)
    row.bar:SetPoint("RIGHT", -8, 0)
    tooltip(row, function(self)
        local L, one = texts(), self.data
        explain(one.name, L.zoneTip, Campfire.ZONE, Campfire.ZoneTier(one.zone), Campfire.ZoneTier(one.zone, true))
        if one.week then GameTooltip:AddLine(L.weekHere, 0.25, 1, 0.25, true) end
    end)
    return row
end

function zones:Refresh()
    local list = zoneList()
    self.content:SetSize(WIDTH - 50, #list * ROW)
    for i, one in ipairs(list) do
        local row = self.rows[i] or self:Row(i)
        self.rows[i], row.data = row, one
        row.medal:SetMedal("zone", row.bar:SetCount(one.count, Campfire.ZONE), Campfire.ZoneTier(one.zone, true))
        row.name:SetText((one.week and "|cff40ff40" or one.here and "|cffffffff" or "") .. one.name .. ((one.week or one.here) and "|r" or ""))
        row:Show()
    end
    for i = #list + 1, #self.rows do self.rows[i]:Hide() end
    self.scroll:UpdateScrollChildRect()
end

local function box(page, y)
    local one = CreateFrame("EditBox", nil, page, "InputBoxTemplate")
    one:SetPoint("TOPLEFT", 32, y)
    one:SetHeight(22)
    one:SetAutoFocus(false)
    one:SetMaxLetters(0)
    one:SetScript("OnEscapePressed", one.ClearFocus)
    return one
end

function share:Build(page)
    self.text = text(page)
    self.text:SetPoint("TOPLEFT", 26, -80)
    self.text:SetPoint("TOPRIGHT", -26, -80)
    self.text:SetSpacing(4)

    local link = box(page, -176)
    link:SetPoint("TOPRIGHT", -26, -176)
    link:SetScript("OnTextChanged", function(self, user) if user then self:SetText(share.link or "") self:HighlightText() end end)
    link:SetScript("OnMouseUp", function(self) self:SetFocus() self:HighlightText() end)
    link:SetScript("OnKeyDown", function(_, key) if key == "C" and (IsControlKeyDown() or IsMetaKeyDown()) then share:Copied() end end)
    self.box = link

    self.next = CreateFrame("Button", nil, page, "UIPanelButtonTemplate")
    self.next:SetSize(150, 22)
    self.next:SetPoint("TOPRIGHT", -26, -206)
    self.next:SetScript("OnClick", function() share:Refresh(true) end)

    self.ask = text(page)
    self.ask:SetPoint("TOPLEFT", 26, -252)
    local code = box(page, -272)
    code:SetPoint("TOPRIGHT", -126, -272)
    code:SetScript("OnEnterPressed", function() share:Seal() end)
    self.code = code
    self.seal = CreateFrame("Button", nil, page, "UIPanelButtonTemplate")
    self.seal:SetSize(94, 22)
    self.seal:SetPoint("TOPRIGHT", -24, -272)
    self.seal:SetScript("OnClick", function() share:Seal() end)
    self.result = text(page, "GameFontGreen")
    self.result:SetPoint("TOPLEFT", 26, -304)
    self.result:SetPoint("TOPRIGHT", -26, -304)

    self.privacy = text(page, "GameFontDisable")
    self.privacy:SetPoint("BOTTOMLEFT", 26, 24)
    self.privacy:SetPoint("BOTTOMRIGHT", -26, 24)
    self.privacy:SetSpacing(3)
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
    self.text:SetText(self.done or not self.link and L.shareNone or self.count == 0 and L.again .. "\n\n" .. L.steps or L.step1:format(self.count) .. "\n\n" .. L.steps)
    self.box:SetShown(self.link ~= nil)
    self.next:SetText(L.nextLink)
    self.next:SetShown(self.done ~= nil and Campfire.Count() > 0)
    self.ask:SetText(L.step3)
    self.seal:SetText(L.seal)
    local waiting = self.link ~= nil
    self.ask:SetShown(waiting)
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
    self.result:SetFontObject(count and "GameFontGreen" or "GameFontRed")
    self.result:SetText(count and (count > 0 and L.sealedNow:format(count) or L.sealedNone) or L[why])
    if count then
        self.code:SetText("")
        PlaySound(SOUNDKIT.IG_QUEST_LIST_COMPLETE or SOUNDKIT.IG_CHARACTER_INFO_TAB)
    end
end

pages = { diary, zones, share }

local function sideTab(index, page)
    local tab = CreateFrame("Button", nil, frame)
    tab:SetSize(55, 60)
    tab:SetPoint("TOPLEFT", frame, "TOPRIGHT", 0, -60 - (index - 1) * 62)
    local back = tab:CreateTexture(nil, "BACKGROUND")
    back:SetPoint("CENTER")
    atlas(back, "common-sidetab", true)
    local icon = tab:CreateTexture(nil, "ARTWORK")
    icon:SetSize(35, 35)
    icon:SetPoint("CENTER", -2, 0)
    icon:SetTexture("Interface\\Icons\\" .. ICONS[page.icon])
    icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    local mask = tab:CreateMaskTexture()
    mask:SetPoint("CENTER")
    if atlas(mask, "common-sidetab-mask", true) then icon:AddMaskTexture(mask) end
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
    frame:SetSize(WIDTH, HEIGHT)
    frame:SetPoint("CENTER", 0, 40)
    frame:SetToplevel(true)
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
    if _G.ButtonFrameTemplate_HideButtonBar then _G.ButtonFrameTemplate_HideButtonBar(frame) end
    table.insert(UISpecialFrames, "CampfireDiaryFrame")
    for index, page in ipairs(pages) do
        page.tab = sideTab(index, page)
        page.frame = CreateFrame("Frame", nil, frame)
        page.frame:SetAllPoints()
        page.frame:SetFrameLevel(frame:GetFrameLevel() + 10)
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
    local page = pages[current]
    frame:SetTitle(texts().title)
    if frame.SetPortraitToAsset then frame:SetPortraitToAsset("Interface\\Icons\\" .. ICONS[page.icon]) end
    for i, other in ipairs(pages) do
        other.tab.selected:SetShown(i == current)
        other.frame:SetShown(i == current)
    end
    frame:Show()
    page:Refresh(true)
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
            if frame:IsShown() then pages[current]:Refresh() end
        end)
    end
end)
