local _, ns = ...
local L = ns.L

local PANEL_WIDTH = 600
local MARGIN = 18
local ROW_HEIGHT = 24
local SLIDER_WIDTH = 220

local panel, category
local intervalSlider, intervalValue, scaleSlider, scaleValue
local pausedCheck, treasureCheck, stealthCheck, minimapCheck, hostileCheck, restingCheck
local showCheck, lockCheck, progressCheck, chatCheck, minimapButtonCheck

-- Values are written back into the controls while refreshing; the flag stops
-- their change handlers from applying the same settings again.
local refreshing = false

local function addTooltip(frame, title, tip)
    frame:HookScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(title)
        GameTooltip:AddLine(tip, 1, 1, 1, true)
        GameTooltip:Show()
    end)
    frame:HookScript("OnLeave", function()
        GameTooltip:Hide()
    end)
end

local function createCheck(text, tip, onClick)
    -- Resizing the frame scales the template art as a whole; resizing its
    -- textures one by one distorts the tick.
    local check = CreateFrame("CheckButton", nil, panel, "UICheckButtonTemplate")
    check:SetSize(ROW_HEIGHT, ROW_HEIGHT)

    local label = check:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    label:SetPoint("LEFT", check, "RIGHT", 4, 1)
    label:SetText(text)
    -- Clicking the label also toggles the box.
    check:SetHitRectInsets(0, -(label:GetStringWidth() + 4), 0, 0)

    addTooltip(check, text, tip)
    check:SetScript("OnClick", function(self)
        if not refreshing then
            onClick(self:GetChecked() and true or false)
        end
    end)
    return check
end

local function createSlider(text, tip, minValue, maxValue, step, valueFormat, onChange)
    local label = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    label:SetText(text)

    local slider = CreateFrame("Slider", nil, panel, "BackdropTemplate")
    slider:SetOrientation("HORIZONTAL")
    slider:SetSize(SLIDER_WIDTH, 17)
    slider:SetThumbTexture("Interface\\Buttons\\UI-SliderBar-Button-Horizontal")
    -- Mismas piezas que el deslizador de las opciones del juego (OptionsSliderTemplate).
    slider:SetBackdrop({
        bgFile = "Interface\\Buttons\\UI-SliderBar-Background",
        edgeFile = "Interface\\Buttons\\UI-SliderBar-Border",
        tile = true, tileSize = 8, edgeSize = 8,
        insets = { left = 3, right = 3, top = 6, bottom = 6 },
    })
    slider:SetMinMaxValues(minValue, maxValue)
    slider:SetValueStep(step)
    slider:SetObeyStepOnDrag(true)

    local value = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    value:SetPoint("LEFT", slider, "RIGHT", 10, 0)

    addTooltip(slider, text, tip)
    slider:SetScript("OnValueChanged", function(_, raw)
        local snapped = math.floor(raw / step + 0.5) * step
        value:SetFormattedText(valueFormat, snapped)
        if not refreshing then
            onChange(snapped)
        end
    end)
    return label, slider, value
end

local function refresh()
    if not ns.db then
        return
    end
    refreshing = true
    pausedCheck:SetChecked(ns.db.paused and true or false)
    intervalSlider:SetValue(ns.db.interval)
    intervalValue:SetFormattedText(L.OPT_SECONDS_FMT, ns.db.interval)
    treasureCheck:SetChecked(ns.db.includeTreasure and true or false)
    stealthCheck:SetChecked(ns.db.pauseStealth and true or false)
    minimapCheck:SetChecked(ns.db.pauseMinimap and true or false)
    hostileCheck:SetChecked(ns.db.pauseHostile and true or false)
    restingCheck:SetChecked(ns.db.pauseResting and true or false)
    showCheck:SetChecked(ns.db.showHUD and true or false)
    lockCheck:SetChecked(ns.db.locked and true or false)
    progressCheck:SetChecked(ns.db.showProgress and true or false)
    minimapButtonCheck:SetChecked(ns.db.showMinimapButton and true or false)
    scaleSlider:SetValue(ns.db.scale)
    scaleValue:SetFormattedText(L.OPT_SCALE_FMT, ns.db.scale)
    chatCheck:SetChecked(ns.db.chat and true or false)
    refreshing = false
end

local function buildPanel()
    panel:SetWidth(PANEL_WIDTH)

    local y = -14

    local title = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", panel, "TOPLEFT", MARGIN, y)
    title:SetText(L.ADDON_NAME)
    y = y - 22

    local subtitle = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    subtitle:SetPoint("TOPLEFT", panel, "TOPLEFT", MARGIN, y)
    subtitle:SetWidth(PANEL_WIDTH - MARGIN * 2)
    subtitle:SetJustifyH("LEFT")
    subtitle:SetText(L.OPT_SUBTITLE)
    y = y - 28

    local function section(text)
        y = y - 8
        local header = panel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        header:SetPoint("TOPLEFT", panel, "TOPLEFT", MARGIN, y)
        header:SetText(text)
        y = y - 18
    end

    local function row(frame, height, gap)
        frame:SetPoint("TOPLEFT", panel, "TOPLEFT", MARGIN, y)
        y = y - height - (gap or 0)
    end

    local function sliderRow(label, slider)
        label:SetPoint("TOPLEFT", panel, "TOPLEFT", MARGIN, y)
        y = y - 14
        slider:SetPoint("TOPLEFT", panel, "TOPLEFT", MARGIN, y)
        y = y - 16 - 4
    end

    section(L.OPT_SECTION_ROTATION)

    pausedCheck = createCheck(L.OPT_PAUSED, L.OPT_PAUSED_TIP, function(checked)
        ns.Core:SetPaused(checked)
    end)
    row(pausedCheck, ROW_HEIGHT, 2)

    local intervalLabel
    intervalLabel, intervalSlider, intervalValue = createSlider(
        L.OPT_INTERVAL, L.OPT_INTERVAL_TIP, ns.INTERVAL_MIN, ns.INTERVAL_MAX, 0.5, L.OPT_SECONDS_FMT,
        function(value)
            ns.Core:SetInterval(value)
        end
    )
    sliderRow(intervalLabel, intervalSlider)

    treasureCheck = createCheck(L.OPT_TREASURE, L.OPT_TREASURE_TIP, function(checked)
        ns.db.includeTreasure = checked
        ns.Core:Refresh()
    end)
    row(treasureCheck, ROW_HEIGHT)

    stealthCheck = createCheck(L.OPT_STEALTH, L.OPT_STEALTH_TIP, function(checked)
        ns.db.pauseStealth = checked
    end)
    row(stealthCheck, ROW_HEIGHT)

    minimapCheck = createCheck(L.OPT_MINIMAP, L.OPT_MINIMAP_TIP, function(checked)
        ns.db.pauseMinimap = checked
    end)
    row(minimapCheck, ROW_HEIGHT)

    hostileCheck = createCheck(L.OPT_HOSTILE, L.OPT_HOSTILE_TIP, function(checked)
        ns.db.pauseHostile = checked
    end)
    row(hostileCheck, ROW_HEIGHT)

    restingCheck = createCheck(L.OPT_RESTING, L.OPT_RESTING_TIP, function(checked)
        ns.db.pauseResting = checked
    end)
    row(restingCheck, ROW_HEIGHT, 2)

    section(L.OPT_SECTION_WIDGET)

    showCheck = createCheck(L.OPT_SHOW, L.OPT_SHOW_TIP, function(checked)
        ns.db.showHUD = checked
        ns.UI:ApplySettings()
    end)
    row(showCheck, ROW_HEIGHT)

    lockCheck = createCheck(L.OPT_LOCK, L.OPT_LOCK_TIP, function(checked)
        ns.db.locked = checked
        ns.UI:ApplySettings()
    end)
    row(lockCheck, ROW_HEIGHT)

    progressCheck = createCheck(L.OPT_PROGRESS, L.OPT_PROGRESS_TIP, function(checked)
        ns.db.showProgress = checked
        ns.UI:ApplySettings()
    end)
    row(progressCheck, ROW_HEIGHT)

    minimapButtonCheck = createCheck(L.OPT_MINIMAP_BUTTON, L.OPT_MINIMAP_BUTTON_TIP, function(checked)
        ns.db.showMinimapButton = checked
        if ns.MinimapButton then
            ns.MinimapButton.Apply()
        end
    end)
    row(minimapButtonCheck, ROW_HEIGHT)

    local scaleLabel
    scaleLabel, scaleSlider, scaleValue = createSlider(
        L.OPT_SCALE, L.OPT_SCALE_TIP, ns.SCALE_MIN, ns.SCALE_MAX, 0.05, L.OPT_SCALE_FMT,
        function(value)
            ns.db.scale = value
            ns.UI:ApplySettings()
        end
    )
    sliderRow(scaleLabel, scaleSlider)

    local resetButton = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    resetButton:SetSize(150, 22)
    resetButton:SetText(L.OPT_RESET_POS)
    addTooltip(resetButton, L.OPT_RESET_POS, L.OPT_RESET_POS_TIP)
    resetButton:SetScript("OnClick", function()
        ns.UI:ResetPosition()
        ns.Print(L.MSG_POSITION_RESET)
    end)
    row(resetButton, 22, 2)

    section(L.OPT_SECTION_CHAT)

    chatCheck = createCheck(L.OPT_CHAT, L.OPT_CHAT_TIP, function(checked)
        ns.db.chat = checked
    end)
    row(chatCheck, ROW_HEIGHT)

    panel:SetHeight(-y + 14)
end

function ns.OpenOptions()
    if InCombatLockdown() then
        ns.Print(L.MSG_COMBAT, true)
        return
    end
    if not panel then
        return
    end

    if Settings and type(Settings.OpenToCategory) == "function" and category then
        local ok, result = pcall(Settings.OpenToCategory, category:GetID())
        if not ok or result == false then
            pcall(Settings.OpenToCategory, category)
        end
    elseif type(InterfaceOptionsFrame_OpenToCategory) == "function" then
        -- The first call only builds the options frame on some clients.
        InterfaceOptionsFrame_OpenToCategory(panel)
        InterfaceOptionsFrame_OpenToCategory(panel)
    end
end

ns.OnReady(function()
    panel = CreateFrame("Frame")
    panel.name = L.ADDON_NAME
    buildPanel()

    if Settings and type(Settings.RegisterCanvasLayoutCategory) == "function" then
        category = Settings.RegisterCanvasLayoutCategory(panel, L.ADDON_NAME)
        if type(Settings.RegisterAddOnCategory) == "function" then
            Settings.RegisterAddOnCategory(category)
        end
    elseif type(InterfaceOptions_AddCategory) == "function" then
        InterfaceOptions_AddCategory(panel)
    end

    panel:SetScript("OnShow", refresh)
    ns.OnChange(function()
        if panel:IsShown() then
            refresh()
        end
    end)
    refresh()
end)

local function printHelp()
    ns.Print(L.HELP_HEADER, true)
    ns.Print(L.HELP_OPTIONS, true)
    ns.Print(L.HELP_TOGGLE, true)
    ns.Print(L.HELP_PIN, true)
    ns.Print(L.HELP_STATUS, true)
    ns.Print(L.HELP_SECONDS, true)
    ns.Print(L.HELP_RESET, true)
    ns.Print(L.HELP_SHOW, true)
    ns.Print(L.HELP_LOCK, true)
    ns.Print(L.HELP_ERRORS, true)
    ns.Print(L.HELP_HELP, true)
end

local function handleSlash(input)
    local arg = strtrim(input or ""):lower()

    if arg == "" then
        ns.OpenOptions()
    elseif arg == "toggle" then
        ns.Core:MainClick()
    elseif arg == "pin" then
        ns.Print(ns.db.pinned and L.TOOLTIP_PINNED:format(ns.Core:GetName(ns.db.pinned)) or L.TOOLTIP_NONE, true)
    elseif arg == "pin herb" then
        ns.Core:SetPinned("herb")
    elseif arg == "pin ore" then
        ns.Core:SetPinned("ore")
    elseif arg == "pin off" then
        ns.Core:SetPinned(nil)
    elseif arg:sub(1, 4) == "pin " then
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
    elseif arg == "errors" then
        ns.Errors.Show()
    elseif arg == "errors clear" then
        ns.Errors.Clear()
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
