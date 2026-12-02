local _, ns = ...
local L = ns.L

local WIDTH, HEIGHT = 48, 54
local ICON_SIZE = 36
local NEXT_SIZE = 16
local BAR_HEIGHT = 3
local FALLBACK_ICON = 134400
local TICK = 1 / 30
local TOOLTIP_TICK = 0.25

local UI = {}
ns.UI = UI

local frame, icon, nextFrame, nextIcon, bar, status
local iconTexture, nextTexture
local elapsed, tooltipElapsed = 0, 0
local dragStoppedAt = 0

local function applyPoint(point)
    local p = point or ns.DEFAULT_POINT
    local relative = _G[p[2]] or UIParent
    frame:ClearAllPoints()
    frame:SetPoint(p[1], relative, p[3], p[4], p[5])
end

local function statusText(state)
    local text = state.reason and ns.Core:GetReasonText(state.reason)
    if text then
        return text
    end
    if state.mode == "rotating" then
        return L.STATE_ROTATING
    end
    if state.mode == "fixed" then
        return L.STATE_FIXED
    end
    return L.STATE_IDLE
end

local function setIcon(texture)
    if texture ~= iconTexture then
        iconTexture = texture
        icon:SetTexture(texture)
        icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    end
end

-- The label is rewritten only when its tenth of a second or its state changes,
-- so the 30 Hz refresh does not build a new string every frame.
local lastStatusKey
local function updateStatus(state)
    local key, text
    if state.reason then
        key = state.reason
        text = statusText(state)
        status:SetTextColor(state.paused and 0.6 or 1, state.paused and 0.6 or 0.65, state.paused and 0.6 or 0.3)
    elseif state.mode == "rotating" then
        key = math.floor(state.remaining * 10 + 0.5)
        text = L.OPT_SECONDS_FMT:format(key / 10)
        status:SetTextColor(0.5, 0.85, 0.65)
    else
        key = state.mode
        text = statusText(state)
        status:SetTextColor(0.8, 0.8, 0.8)
    end
    if key ~= lastStatusKey then
        lastStatusKey = key
        status:SetText(text)
    end
end

local function Update()
    if not ns.db then
        return nil
    end
    local state = ns.Core:GetState()

    local kind = state.current or state.next
    setIcon(kind and ns.Core:GetIcon(kind) or FALLBACK_ICON)

    if state.paused then
        icon:SetDesaturated(true)
        icon:SetAlpha(0.6)
    elseif state.reason then
        icon:SetDesaturated(false)
        icon:SetAlpha(0.75)
    else
        icon:SetDesaturated(false)
        icon:SetAlpha(1)
    end

    local rotating = state.mode == "rotating"
    if rotating and state.next then
        local texture = ns.Core:GetIcon(state.next)
        if texture ~= nextTexture then
            nextTexture = texture
            nextIcon:SetTexture(texture)
            nextIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        end
        nextFrame:Show()
    else
        nextFrame:Hide()
    end

    if rotating and ns.db.showProgress then
        bar:SetValue(state.progress)
        if state.reason then
            bar:SetStatusBarColor(0.55, 0.57, 0.6)
        else
            bar:SetStatusBarColor(0.5, 0.85, 0.65)
        end
        bar:Show()
    else
        bar:Hide()
    end

    updateStatus(state)
    return state
end

local function UpdateTooltip(state)
    GameTooltip:SetOwner(frame, "ANCHOR_LEFT")
    GameTooltip:SetText(L.ADDON_NAME)
    GameTooltip:AddLine(L.TOOLTIP_ACTIVE:format(state.current and ns.Core:GetName(state.current) or L.TOOLTIP_NONE))
    if state.mode == "rotating" and state.next then
        GameTooltip:AddLine(L.TOOLTIP_NEXT:format(ns.Core:GetName(state.next), state.remaining))
    end
    GameTooltip:AddLine(L.TOOLTIP_STATUS:format(statusText(state)))
    GameTooltip:AddLine(" ")
    GameTooltip:AddLine(L.TOOLTIP_LEFT)
    GameTooltip:AddLine(L.TOOLTIP_RIGHT)
    if state.mode == "rotating" then
        GameTooltip:AddLine(L.TOOLTIP_WHEEL)
    end
    GameTooltip:AddLine(ns.db.locked and L.TOOLTIP_LOCKED or L.TOOLTIP_DRAG)
    GameTooltip:Show()
end

local function Build()
    frame = CreateFrame("Button", nil, UIParent, "BackdropTemplate")
    frame:SetSize(WIDTH, HEIGHT)
    frame:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Buttons\\WHITE8X8",
        edgeSize = 1,
    })
    frame:SetBackdropColor(0.05, 0.06, 0.08, 0.8)
    frame:SetBackdropBorderColor(0.3, 0.34, 0.4, 1)
    frame:SetMovable(true)
    frame:SetClampedToScreen(true)
    frame:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    frame:RegisterForDrag("LeftButton")
    frame:EnableMouseWheel(true)

    icon = frame:CreateTexture(nil, "ARTWORK")
    icon:SetSize(ICON_SIZE, ICON_SIZE)
    icon:SetPoint("TOP", 0, -2)

    status = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    status:SetPoint("TOP", frame, "BOTTOM", 0, -3)
    status:SetShadowOffset(1, -1)

    -- Kept above the progress bar so the bar stays readable.
    nextFrame = CreateFrame("Frame", nil, frame, "BackdropTemplate")
    nextFrame:SetSize(NEXT_SIZE + 2, NEXT_SIZE + 2)
    nextFrame:SetPoint("BOTTOMRIGHT", -2, 6)
    nextFrame:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Buttons\\WHITE8X8",
        edgeSize = 1,
    })
    nextFrame:SetBackdropColor(0.05, 0.06, 0.08, 1)
    nextFrame:SetBackdropBorderColor(0.3, 0.34, 0.4, 1)

    nextIcon = nextFrame:CreateTexture(nil, "ARTWORK")
    nextIcon:SetPoint("TOPLEFT", 1, -1)
    nextIcon:SetPoint("BOTTOMRIGHT", -1, 1)
    nextIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

    bar = CreateFrame("StatusBar", nil, frame)
    bar:SetSize(WIDTH - 2, BAR_HEIGHT)
    bar:SetPoint("BOTTOM", 0, 1)
    bar:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
    bar:SetStatusBarColor(0.5, 0.85, 0.65)
    bar:SetMinMaxValues(0, 1)
    bar:SetValue(0)

    frame:SetScript("OnClick", function(_, button)
        -- Releasing a drag also fires a click; it must not toggle the pause.
        if GetTime() - dragStoppedAt < 0.2 then
            return
        end
        if button == "LeftButton" then
            ns.Core:TogglePause()
        elseif button == "RightButton" and ns.OpenOptions then
            ns.OpenOptions()
        end
    end)

    frame:SetScript("OnMouseWheel", function(_, delta)
        if delta > 0 then
            ns.Core:SwitchNow(false)
        elseif delta < 0 then
            ns.Core:SwitchNow(true)
        end
    end)

    frame:SetScript("OnDragStart", function(self)
        if not ns.db.locked then
            self:StartMoving()
        end
    end)

    frame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        dragStoppedAt = GetTime()
        local point, _, relativePoint, x, y = self:GetPoint()
        if point then
            ns.db.point = { point, "UIParent", relativePoint, x, y }
        end
    end)

    frame:SetScript("OnEnter", function()
        UpdateTooltip(ns.Core:GetState())
    end)

    frame:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    frame:SetScript("OnUpdate", function(self, delta)
        elapsed = elapsed + delta
        if elapsed < TICK then
            return
        end
        tooltipElapsed = tooltipElapsed + elapsed
        elapsed = 0
        local state = Update()
        if state and tooltipElapsed >= TOOLTIP_TICK and self:IsMouseOver() then
            tooltipElapsed = 0
            UpdateTooltip(state)
        end
    end)

    applyPoint(ns.db.point)
    UI:ApplySettings()
    ns.OnChange(Update)
end

function UI:Update()
    if frame then
        Update()
    end
end

function UI:ApplySettings()
    if not frame or not ns.db then
        return
    end
    frame:SetShown(ns.db.showHUD and true or false)
    frame:SetScale(ns.db.scale or 1)
    Update()
end

function UI:ResetPosition()
    if not ns.db then
        return
    end
    ns.db.point = nil
    if frame then
        applyPoint(nil)
    end
end

ns.OnReady(Build)
