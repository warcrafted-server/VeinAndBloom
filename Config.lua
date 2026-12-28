local _, ns = ...
local L = ns.L

-- Page in the game options (Options > AddOns > VeinAndBloom), with the game's own rows.
ns.Coming = {
    es = { "Fijar un material", "Contador de recolección", "Nivel que necesitas" },
    en = { "Lock one material", "Gathering counter", "Skill you need" },
}

local category

function ns.OpenAbout()
    ns.OpenWeb(L.ADDON_NAME, "veinandbloom")
end

local function register(key, label, get, set)
    return Settings.RegisterProxySetting(category, "VeinAndBloom_" .. key, type(ns.defaults[key]), label,
        ns.defaults[key], get or function() return ns.db[key] end, set)
end

local function buildPage()
    local layout
    category, layout = Settings.RegisterVerticalLayoutCategory(L.ADDON_NAME)

    local function header(text)
        layout:AddInitializer(CreateSettingsListSectionHeaderInitializer(text))
    end
    local function button(label, text, click, tip)
        layout:AddInitializer(CreateSettingsButtonInitializer(label, text, click, tip, true))
    end
    -- after: what has to notice the change.
    local function check(key, label, tip, after)
        Settings.CreateCheckbox(category, register(key, label, nil, function(value)
            ns.db[key] = value
            if after then
                after()
            end
        end), tip)
    end
    local function slider(key, label, tip, low, high, step, text, set)
        local options = Settings.CreateSliderOptions(low, high, step)
        options:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right, function(value)
            return text:format(value)
        end)
        Settings.CreateSlider(category, register(key, label, nil, set), options, tip)
    end
    local function redraw()
        ns.UI:ApplySettings()
    end

    button(L.OPT_ABOUT, L.OPT_COMING, ns.OpenAbout, L.OPT_ABOUT_TIP)

    header(L.OPT_SECTION_ROTATION)
    Settings.CreateCheckbox(category, register("paused", L.OPT_PAUSED, nil, function(value)
        ns.Core:SetPaused(value)
    end), L.OPT_PAUSED_TIP)
    slider("interval", L.OPT_INTERVAL, L.OPT_INTERVAL_TIP, ns.INTERVAL_MIN, ns.INTERVAL_MAX, 0.5, L.OPT_SECONDS_FMT, function(value)
        ns.Core:SetInterval(value)
    end)
    check("includeTreasure", L.OPT_TREASURE, L.OPT_TREASURE_TIP, function()
        ns.Core:Refresh()
    end)
    check("pauseStealth", L.OPT_STEALTH, L.OPT_STEALTH_TIP)
    check("pauseMinimap", L.OPT_MINIMAP, L.OPT_MINIMAP_TIP)
    check("pauseHostile", L.OPT_HOSTILE, L.OPT_HOSTILE_TIP)
    check("pauseStill", L.OPT_STILL, L.OPT_STILL_TIP)
    check("pauseResting", L.OPT_RESTING, L.OPT_RESTING_TIP)
    check("chat", L.OPT_CHAT, L.OPT_CHAT_TIP)

    header(L.OPT_SECTION_WIDGET)
    check("showHUD", L.OPT_SHOW, L.OPT_SHOW_TIP, redraw)
    check("showProgress", L.OPT_PROGRESS, L.OPT_PROGRESS_TIP, redraw)
    check("locked", L.OPT_LOCK, L.OPT_LOCK_TIP, redraw)
    slider("scale", L.OPT_SCALE, L.OPT_SCALE_TIP, ns.SCALE_MIN, ns.SCALE_MAX, 0.05, L.OPT_SCALE_FMT, function(value)
        ns.db.scale = value
        redraw()
    end)
    button(L.OPT_POSITION, L.OPT_RESET_POS, function()
        ns.UI:ResetPosition()
        ns.Print(L.MSG_POSITION_RESET)
    end, L.OPT_RESET_POS_TIP)
    Settings.CreateCheckbox(category, register("showMinimapButton", L.OPT_MINIMAP_BUTTON, ns.MinimapButton.IsShown,
        ns.MinimapButton.SetShown), L.OPT_MINIMAP_BUTTON_TIP)
    if ns.Updates then
        local label, tip = ns.Updates.Option()
        Settings.CreateCheckbox(category, Settings.RegisterProxySetting(category, "VeinAndBloom_updates", "boolean", label, true,
            ns.Updates.IsEnabled, ns.Updates.SetEnabled), tip)
    end

    local diary = ns.Campfire.Texts()
    header(diary.title)
    button(diary.openRow, diary.openButton, function()
        ns.CampfireDo.Open(1)
    end, diary.openTip)
    for _, option in ipairs(ns.Campfire.Options()) do
        Settings.CreateCheckbox(category, Settings.RegisterProxySetting(category, "VeinAndBloom_" .. option[1], "boolean", option[2], true,
            option[4], option[5]), option[3])
    end

    Settings.RegisterAddOnCategory(category)
end

function ns.OpenOptions()
    if InCombatLockdown() then
        ns.Print(L.MSG_COMBAT, true)
        return
    end
    if category then
        Settings.OpenToCategory(category:GetID())
    end
end

-- Entry of the game's own addon menu, next to the minimap.
function VeinAndBloom_OnCompartmentClick()
    ns.OpenOptions()
end

ns.OnReady(function()
    if type(Settings) == "table" and Settings.RegisterVerticalLayoutCategory then
        buildPage()
    end
end)

local function printHelp()
    ns.Print(L.HELP_HEADER, true)
    ns.Print(L.HELP_OPTIONS, true)
    ns.Print(L.HELP_TOGGLE, true)
    if ns.CAN_PIN then
        ns.Print(L.HELP_PIN, true)
    end
    ns.Print(L.HELP_STATUS, true)
    ns.Print(L.HELP_SECONDS, true)
    ns.Print(L.HELP_RESET, true)
    ns.Print(L.HELP_SHOW, true)
    ns.Print(L.HELP_LOCK, true)
    ns.Print(L.HELP_HELP, true)
end

local function handleSlash(input)
    local arg = strtrim(input or ""):lower()

    if arg == "" then
        ns.OpenOptions()
    elseif arg == "toggle" then
        ns.Core:MainClick()
    elseif ns.CAN_PIN and arg == "pin" then
        ns.Print(ns.db.pinned and L.TOOLTIP_PINNED:format(ns.Core:GetName(ns.db.pinned)) or L.TOOLTIP_NONE, true)
    elseif ns.CAN_PIN and arg == "pin herb" then
        ns.Core:SetPinned("herb")
    elseif ns.CAN_PIN and arg == "pin ore" then
        ns.Core:SetPinned("ore")
    elseif ns.CAN_PIN and arg == "pin off" then
        ns.Core:SetPinned(nil)
    elseif ns.CAN_PIN and arg:sub(1, 4) == "pin " then
        ns.Print(L.MSG_PIN_INVALID, true)
    elseif arg == "reset" then
        ns.UI:ResetPosition()
        ns.Print(L.MSG_POSITION_RESET, true)
    elseif arg == "show" then
        ns.db.showHUD = not ns.db.showHUD
        ns.UI:ApplySettings()
        ns.Print(ns.db.showHUD and L.MSG_SHOWN or L.MSG_HIDDEN, true)
    elseif arg == "lock" then
        ns.db.locked = not ns.db.locked
        ns.UI:ApplySettings()
        ns.Print(ns.db.locked and L.MSG_LOCKED or L.MSG_UNLOCKED, true)
    elseif arg == "help" then
        printHelp()
    elseif arg == "status" then
        local state = ns.Core:GetState()
        local status = ns.Core:GetReasonText(state.reason)
            or (state.mode == "rotating" and L.STATE_ROTATING)
            or (state.mode == "fixed" and L.STATE_FIXED)
            or (state.mode == "pinned" and L.STATE_PINNED)
            or L.STATE_IDLE
        ns.Print(L.TOOLTIP_STATUS:format(status), true)
        ns.Print(L.TOOLTIP_ACTIVE:format(state.current and ns.Core:GetName(state.current) or L.TOOLTIP_NONE), true)
        if state.pinned then
            ns.Print(L.TOOLTIP_PINNED:format(ns.Core:GetName(state.pinned)), true)
        end
        if state.next then
            ns.Print(L.TOOLTIP_NEXT:format(ns.Core:GetName(state.next), state.remaining), true)
        end
    else
        local seconds = tonumber((arg:gsub(",", ".", 1)))
        if seconds then
            if seconds < ns.INTERVAL_MIN or seconds > ns.INTERVAL_MAX then
                ns.Print(L.MSG_INTERVAL_RANGE:format(ns.INTERVAL_MIN, ns.INTERVAL_MAX), true)
            else
                local applied = ns.Core:SetInterval(seconds) or seconds
                ns.Print(L.MSG_INTERVAL:format(applied), true)
            end
        else
            ns.Print(L.MSG_UNKNOWN_COMMAND:format(arg), true)
            printHelp()
        end
    end
end

SLASH_VEINANDBLOOM1 = "/vb"
SLASH_VEINANDBLOOM2 = "/veinandbloom"
SlashCmdList.VEINANDBLOOM = handleSlash
