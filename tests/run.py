#!/usr/bin/env python3
"""Pruebas de VeinAndBloom fuera del juego: python tests/run.py (necesita `pip install lupa`)."""
import re
import sys
from pathlib import Path

from lupa import lua51

sys.stdout.reconfigure(encoding="utf-8")
ROOT = Path(__file__).resolve().parent.parent
TOC = (ROOT / "VeinAndBloom.toc").read_text(encoding="utf-8")
FILES = [line.strip().replace("\\", "/") for line in TOC.splitlines() if line.strip().endswith(".lua")]

GAME = r"""
CLOCK, LOCALE, CHAT, ALL, TIMERS = 100, LOCALE or "enUS", {}, {}, {}
KNOWN = KNOWN or { 2383, 2580 }          -- rastreos que conoce el personaje
SWITCHES, TARGET, REST, COMBAT, OVER = 0, false, false, false, false
local function widget(kind)
    local w = { scripts = {}, shown = true, kind = kind, events = {} }
    ALL[#ALL + 1] = w
    local special = {
        SetScript = function(s, e, f) s.scripts[e] = f end,
        RegisterEvent = function(s, e) s.events[e] = true end, UnregisterEvent = function(s, e) s.events[e] = nil end,
        RegisterUnitEvent = function(s, e) s.events[e] = true end,
        HookScript = function(s, e, f) s.scripts[e] = f end,
        Show = function(s) s.shown = true end, Hide = function(s) s.shown = false end,
        SetShown = function(s, v) assert(type(v) == "boolean") s.shown = v end,
        IsShown = function(s) return s.shown end,
        IsForbidden = function() return false end,
        EnableMouse = function(s, v) assert(type(v) == "boolean") s.mouse = v end,
        EnableMouseWheel = function(s, v) assert(type(v) == "boolean") end,
        GetFrameLevel = function() return 1 end, GetWidth = function() return 140 end,
        GetStringWidth = function() return 50 end, GetCenter = function() return 10, 10 end,
        GetEffectiveScale = function() return 1 end, IsMouseOver = function() return false end,
        GetPoint = function() return "CENTER", nil, "CENTER", 1, 2 end,
        SetText = function(s, t) s.text = t end, GetText = function(s) return s.text end,
        CreateTexture = function() return widget("Texture") end, CreateMaskTexture = function() return widget("Mask") end,
        CreateFontString = function() return widget("FontString") end, GetHighlightTexture = function() return widget("Texture") end,
    }
    return setmetatable(w, { __index = function(_, key)
        if special[key] then return special[key] end
        if type(key) == "string" and key:match("^%u") and key ~= "Inset" then return function() end end
    end })
end
UIParent, GameTooltip, Minimap = widget(), widget(), widget()
Minimap.IsMouseOver = function() return OVER end
TIP = {}
GameTooltip.SetText = function(_, t) TIP = { t } end
GameTooltip.AddLine = function(_, t) TIP[#TIP + 1] = t end
CreateFrame = function(kind, name) local w = widget(kind) if name then w.name = name _G[name] = w end return w end
DEFAULT_CHAT_FRAME = { AddMessage = function(_, t) CHAT[#CHAT + 1] = t end }
GetTime = function() return CLOCK end
time = function() return 1766900000 end date = function() return "261228" end
IsInInstance = function() return false end UnitGUID = function() end UISpecialFrames, StaticPopupDialogs = {}, {}
C_Map = { GetBestMapForUnit = function() return 1429 end, GetMapInfo = function(id) return { name = "Z" .. id, mapType = 3 } end }
GetLocale = function() return LOCALE end
GetCursorPosition = function() return 0, 0 end
strtrim = function(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end
wipe = function(t) for k in pairs(t) do t[k] = nil end return t end
InCombatLockdown = function() return COMBAT end UnitAffectingCombat = function() return COMBAT end
UnitIsDeadOrGhost = function() return false end UnitOnTaxi = function() return false end
UnitCastingInfo = function() end UnitChannelInfo = function() end
IsStealthed = function() return false end IsResting = function() return REST end
UnitCanAttack = function(_, unit) return ENEMY == unit or TARGET and unit == "target" end
SPEED, REACTION, MOUNTED = 7, 2, false
GetUnitSpeed = function() return SPEED end IsMounted = function() return MOUNTED end UnitReaction = function() return REACTION end
C_NamePlate = { GetNamePlates = function() return { { namePlateUnitToken = "nameplate1" }, {} } end }
C_Timer = { After = function(_, f) TIMERS[#TIMERS + 1] = f end }
MuteSoundFile = function() MUTED = true end UnmuteSoundFile = function() MUTED = false end
C_AddOns = { GetAddOnMetadata = function() return "0.0.0" end }
SlashCmdList = {}
ACTIVE = KNOWN[1]
C_Minimap = {
    GetNumTrackingTypes = function() return #KNOWN end,
    GetTrackingInfo = function(i) return { name = "S" .. KNOWN[i], texture = i, active = KNOWN[i] == ACTIVE, spellID = KNOWN[i] } end,
    SetTracking = function(i, on)
        if on then ACTIVE = KNOWN[i] SWITCHES = SWITCHES + 1 elseif ACTIVE == KNOWN[i] then ACTIVE = nil end
        FIRE("MINIMAP_UPDATE_TRACKING")
    end,
}
-- Opciones y menú del juego.
ROWS, MENU = {}, nil
local function row(kind) return function(_, setting, extra, tip)
    ROWS[#ROWS + 1] = { kind = kind, name = setting.name, setting = setting, tip = kind == "slider" and tip or extra } end end
Settings = {
    RegisterVerticalLayoutCategory = function(name)
        return { GetID = function() return name end }, { AddInitializer = function(_, r) ROWS[#ROWS + 1] = r end } end,
    RegisterProxySetting = function(_, variable, kind, name, default, get, set)
        assert(type(default) == kind and type(get()) == kind, variable) assert(type(name) == "string" and set, variable)
        return { name = name, get = get, set = set, variable = variable } end,
    CreateCheckbox = row("check"), CreateSlider = row("slider"),
    CreateSliderOptions = function() return { SetLabelFormatter = function(_, _, f) assert(type(f(2)) == "string") end } end,
    RegisterAddOnCategory = function() REGISTERED = true end, OpenToCategory = function(id) OPENED = id end,
}
MinimalSliderWithSteppersMixin = { Label = { Right = 1 } }
CreateSettingsListSectionHeaderInitializer = function(name) return { kind = "header", name = name } end
CreateSettingsButtonInitializer = function(name, text, click, tip) return { kind = "button", name = name, text = text, click = click, tip = tip } end
MenuUtil = { CreateContextMenu = function(owner, build) MENU = {} build(owner, {
    CreateTitle = function() end, CreateButton = function(_, text, f) MENU[#MENU + 1] = { text = text, click = f } end }) end }

local function dispatch(event, arg)
    for i = 1, #ALL do local f = ALL[i].kind == "Frame" and ALL[i].events[event] and ALL[i].scripts.OnEvent if f then f(ALL[i], event, arg) end end
end
function FIRE(event, arg) dispatch(event, arg) end
function RUN(seconds)
    for _ = 1, seconds * 10 do
        CLOCK = CLOCK + 0.1
        for i = 1, #ALL do local w = ALL[i] if w.shown and w.scripts.OnUpdate then w.scripts.OnUpdate(w, 0.11) end end
    end
end
function ROW(name) for _, r in ipairs(ROWS) do if r.name == name then return r end end error("sin fila: " .. name) end
"""


def game(before=""):
    lua = lua51.LuaRuntime(unpack_returned_tuples=True, encoding="utf-8")
    lua.execute(before + GAME)
    lua.execute("NS = {}")
    load = lua.eval("function(code, name) local f, e = loadstring(code, name) assert(f, e) f('VeinAndBloom', NS) end")
    for name in FILES:
        load((ROOT / name).read_text(encoding="utf-8"), "@" + name)
    lua.execute("FIRE('ADDON_LOADED', 'VeinAndBloom') FIRE('PLAYER_LOGIN')")
    return lua


def switching():
    game().execute("""
        assert(NS.Core:GetState().mode == "rotating") RUN(5.5) assert(SWITCHES == 1 and ACTIVE == 2580, SWITCHES)
        RUN(5.2) assert(SWITCHES == 2 and ACTIVE == 2383) assert(MUTED) for _, f in ipairs(TIMERS) do f() end assert(not MUTED)
        for _, w in ipairs({ "COMBAT", "TARGET", "REST", "OVER" }) do
            _G[w] = true local n = SWITCHES RUN(12) assert(SWITCHES == n, w) assert(NS.Core:GetState().reason, w) _G[w] = false
            RUN(6) assert(SWITCHES > n, w .. " no vuelve")
        end
        local function stops(why) local n = SWITCHES RUN(12) assert(SWITCHES == n and NS.Core:GetState().reason == why, why) end
        local function goes(what) local n = SWITCHES RUN(6) assert(SWITCHES > n, what) end
        SPEED = 0 stops("still") NS.db.pauseStill = false goes("parado sin la pausa") NS.db.pauseStill = true SPEED = 7 goes("andando")
        for _, unit in ipairs({ "mouseover", "softenemy", "nameplate1" }) do ENEMY = unit stops("hostile") end
        REACTION = 4 goes("neutral a la vista") REACTION = 2 MOUNTED = true goes("montado") ENEMY = "target" stops("hostile") ENEMY = nil MOUNTED = false goes("sin enemigos")
        FIRE("LOOT_OPENED") local n = SWITCHES RUN(8) assert(SWITCHES == n) FIRE("LOOT_CLOSED") RUN(6) assert(SWITCHES > n)
        COMBAT = true n = SWITCHES NS.Core:SwitchNow() assert(SWITCHES == n)
    """)


def professions():
    game("KNOWN = { 2580 }").execute("""
        ACTIVE = nil NS.Core:Refresh() RUN(6) assert(ACTIVE == 2580 and NS.Core:GetState().mode == "fixed") local n = SWITCHES RUN(20) assert(SWITCHES == n)""")
    game("KNOWN = {}").execute("RUN(20) assert(SWITCHES == 0 and NS.Core:GetState().mode == 'idle')")
    game("KNOWN = { 2383, 2580, 2481 }").execute("""
        RUN(5.5) RUN(5.2) assert(ACTIVE == 2383) ROW(NS.L.OPT_TREASURE).setting.set(true) RUN(5.2) RUN(5.2) assert(ACTIVE == 2481, ACTIVE)""")


def options():
    game().execute("""
        local L = NS.L
        assert(REGISTERED and ROWS[1].text == L.OPT_COMING)
        ROWS[1].click() assert(VeinAndBloomDB.paused == false)
        for _, r in ipairs(ROWS) do assert(r.kind == "header" or type(r.tip) == "string", r.name) end
        ROW(L.OPT_PAUSED).setting.set(true) assert(NS.db.paused and ROW(L.OPT_PAUSED).setting.get() == true) RUN(12) assert(SWITCHES == 0)
        ROW(L.OPT_INTERVAL).setting.set(99) assert(NS.db.interval == 30) ROW(L.OPT_SCALE).setting.set(1.5) assert(NS.db.scale == 1.5)
        for _, r in ipairs(ROWS) do if r.kind == "check" then local v = r.setting.get() r.setting.set(not v) assert(r.setting.get() == not v, r.name) r.setting.set(v) end end
        ROW(L.OPT_POSITION).click()
    """)


def minimap():
    game().execute("""
        local L, b = NS.L, VeinAndBloomMinimapButton
        b.scripts.OnClick(b, "LeftButton") assert(#MENU == 6 and MENU[1].text == L.MENU_PAUSE and MENU[3].text == "Explorer's Diary" and MENU[4].text == "Share what you found" and MENU[5].text == L.OPT_COMING)
        MENU[1].click() assert(NS.db.paused) MENU[2].click() assert(not NS.db.showHUD) MENU[5].click()
        b.scripts.OnClick(b, "LeftButton") assert(MENU[1].text == L.MENU_RESUME and MENU[2].text == L.OPT_SHOW) MENU[6].click() assert(OPENED)
        OPENED = nil b.scripts.OnClick(b, "RightButton") assert(OPENED) b.scripts.OnEnter(b)
        OPENED = nil COMBAT = true VeinAndBloom_OnCompartmentClick() assert(not OPENED) COMBAT = false
        -- Sola, manda su opción; con Uniframe guardando el icono, la de Uniframe.
        local o = ROW(L.OPT_MINIMAP_BUTTON).setting o.set(false) assert(not b.shown and not o.get()) o.set(true) assert(b.shown)
        local kept = false
        Uniframe = { MinimapButton = function(button, show) assert(button == b) if show ~= nil then kept = show end return kept end }
        assert(o.get() == false) o.set(true) assert(kept and o.get() and NS.db.showMinimapButton)
        Uniframe = { MinimapButton = function() end } assert(o.get() == true) o.set(false) assert(not NS.db.showMinimapButton)
    """)


def diary():
    """El módulo es igual en todos los addons y sus pruebas están en addon-kit; aquí, que esté bien enchufado."""
    game().execute("""
        local L, b = NS.L, VeinAndBloomMinimapButton
        assert(ROW("Explorer's Diary").kind == "header" and ROW("Medals and discoveries").text == "Open the diary")
        assert(VeinAndBloomDB.campfire and VeinAndBloomDB.interval, "guarda lo suyo junto a los ajustes")
        assert(NS.Campfire.Add("n.1617.1429.100.200.h")) b.scripts.OnClick(b, "LeftButton") assert(MENU[4].text == "Share what you found (1)")
        ROW("Note down what I discover").setting.set(false) assert(NS.CampfireDo.Count() == 0 and not NS.Campfire.Add("n.1617.1429.300.200.h"))
    """)


def reserved():
    """Fijar un material está hecho pero no sale todavía: ni un clic ni un texto lo enseñan."""
    game("VeinAndBloomDB = { pinned = 'ore' }").execute("""
        assert(NS.CAN_PIN == false and NS.db.pinned == nil) NS.Core:SetPinned("herb") NS.Core:TogglePin("ore") assert(NS.db.pinned == nil)
        CHAT = {} SlashCmdList.VEINANDBLOOM("help") for _, t in ipairs(CHAT) do assert(not t:find("pin"), t) end
        SlashCmdList.VEINANDBLOOM("pin herb") assert(NS.db.pinned == nil)
        local off = 0 for _, w in ipairs(ALL) do if w.mouse == false then off = off + 1 end if w.kind == "Button" and w.scripts.OnEnter then w.scripts.OnEnter(w)
            for _, t in ipairs(TIP) do assert(t ~= NS.L.TOOLTIP_SATELLITE, t) end end end assert(off == 2)
        NS.CAN_PIN = true NS.Core:SetPinned("ore") assert(NS.db.pinned == "ore" and ACTIVE == 2580) RUN(20) assert(ACTIVE == 2580)
    """)


def texts():
    used = set()
    for name in FILES:
        if not name.startswith("Locales/"):
            used |= set(re.findall(r"\bL\.([A-Z_]+)\b", (ROOT / name).read_text(encoding="utf-8")))
    keys = {}
    for name in FILES:
        if name.startswith("Locales/"):
            code = (ROOT / name).read_text(encoding="utf-8")
            keys[name] = dict(re.findall(r'^L\.([A-Z_]+) = "(.*)"$', code, re.M))
    base = keys["Locales/enUS.lua"]
    assert used <= set(base), used - set(base)
    computed = {k for k in base if k.startswith(("KIND_", "REASON_"))}
    extra = set(base) - used - computed
    assert extra <= {"STATE_PAUSED"}, extra
    pin = {k for k in base if "PIN" in k or "SATELLITE" in k}
    for name, own in keys.items():
        missing = set(base) - set(own) - pin
        assert not missing, (name, missing)
        for key, value in own.items():
            assert re.findall(r"%[\d.]*\w", value) == re.findall(r"%[\d.]*\w", base[key]), (name, key)
    for language in ("esES", "ruRU", "zhTW"):
        game(f"LOCALE = '{language}'").execute("ROWS[1].click() RUN(6) assert(SWITCHES == 1)")
    coming = game().eval("NS.Coming")
    assert len(coming.es) == len(coming.en) <= 5
    for line in list(coming.es.values()) + list(coming.en.values()):
        assert len(line.split()) <= 4 and not re.search(r"\d", line), line


def package():
    for name in FILES + ["Media/Icon.tga", "Media/MinimapIcon.tga", "Media/Campfire.tga", "Media/CampfireMedals.blp"]:
        assert (ROOT / name).is_file(), name
    version = (ROOT / "VERSION").read_text().strip()
    assert re.search(rf"^## \[{re.escape(version)}\] - \d{{4}}-\d\d-\d\d$", (ROOT / "CHANGELOG.md").read_text(encoding="utf-8"), re.M), version
    assert (ROOT / "docs/RELEASE_NOTES.md").read_text(encoding="utf-8").startswith(f"## {version} (")
    assert "seterrorhandler" not in "".join((ROOT / n).read_text(encoding="utf-8") for n in FILES)


failed = 0
for test in (switching, professions, options, minimap, diary, reserved, texts, package):
    try:
        test()
        print("ok   ", test.__name__)
    except Exception as error:  # noqa: BLE001
        failed += 1
        print("FALLO", test.__name__, "·", type(error).__name__, error)
sys.exit(failed)
