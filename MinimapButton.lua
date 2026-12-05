local addonName, ns = ...
local L = ns.L

-- Classic minimap button art, the same layout LibDBIcon uses.
local BORDER = "Interface\\Minimap\\MiniMap-TrackingBorder"
local BACKGROUND = "Interface\\Minimap\\UI-Minimap-Background"
local HIGHLIGHT = "Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight"
local LOGO = "Interface\\AddOns\\" .. addonName .. "\\Media\\Logo.tga"
local CIRCLE = "Interface\\CharacterFrame\\TempPortraitAlphaMask"
-- The logo is a rounded square; this keeps only its round emblem.
local LOGO_CROP = 0.1

local REFRESH = 0.5
local RADIUS = 5
local DRAG_GRACE = 0.2

local button, icon
local dragStoppedAt = 0
local angle = 225
local elapsed = 0

local function position()
    if not button then
        return
    end
    local radians = math.rad(angle)
    local radius = Minimap:GetWidth() / 2 + RADIUS
    button:ClearAllPoints()
    button:SetPoint("CENTER", Minimap, "CENTER", math.cos(radians) * radius, math.sin(radians) * radius)
end

local function updateIcon()
    if not icon or not ns.db then
        return
    end
    icon:SetDesaturated(ns.db.paused and true or false)
end

-- Direction from the minimap centre to the cursor, so the button stays on the
-- ring while it is dragged.
local function cursorAngle()
    local scale = UIParent:GetEffectiveScale()
    local cursorX, cursorY = GetCursorPosition()
    cursorX, cursorY = cursorX / scale, cursorY / scale
    local centerX, centerY = Minimap:GetCenter()
    local degrees = math.deg(math.atan2(cursorY - centerY, cursorX - centerX))
    angle = degrees < 0 and degrees + 360 or degrees
end

local function refreshIcon(_, delta)
    elapsed = elapsed + delta
    if elapsed < REFRESH then
        return
    end
    elapsed = 0
    updateIcon()
end

local function dragUpdate()
    cursorAngle()
    position()
end

local function statusText(state)
    local text = state.reason and ns.Core:GetReasonText(state.reason)
    if text then
        return text
    end
    if state.mode == "rotating" then
        return L.STATE_ROTATING
    end
    if state.mode == "pinned" then
        return L.STATE_PINNED
    end
    if state.mode == "fixed" then
        return L.STATE_FIXED
    end
    return L.STATE_IDLE
end

local function showTooltip()
    local state = ns.Core:GetState()
    GameTooltip:SetOwner(button, "ANCHOR_LEFT")
    GameTooltip:SetText(L.ADDON_NAME)
    GameTooltip:AddLine(
        L.TOOLTIP_ACTIVE:format(state.current and ns.Core:GetName(state.current) or L.TOOLTIP_NONE),
        1, 1, 1, true
    )
    if state.pinned then
        GameTooltip:AddLine(L.TOOLTIP_PINNED:format(ns.Core:GetName(state.pinned)), 1, 1, 1, true)
    end
    GameTooltip:AddLine(L.TOOLTIP_STATUS:format(statusText(state)), 1, 1, 1, true)
    GameTooltip:AddLine(" ")
    GameTooltip:AddLine(L.TOOLTIP_LEFT, 1, 1, 1, true)
    GameTooltip:AddLine(L.TOOLTIP_RIGHT, 1, 1, 1, true)
    GameTooltip:AddLine(L.TOOLTIP_DRAG, 1, 1, 1, true)
    GameTooltip:Show()
end

local function setScripts()
    button:SetScript("OnClick", function(_, mouseButton)
        -- Releasing a drag also fires a click; it must not toggle the pause.
        if GetTime() - dragStoppedAt < DRAG_GRACE then
            return
        end
        if mouseButton == "LeftButton" then
            ns.Core:MainClick()
        elseif mouseButton == "RightButton" and ns.OpenOptions then
            ns.OpenOptions()
        end
    end)

    button:SetScript("OnEnter", showTooltip)
    button:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    button:SetScript("OnDragStart", function()
        button:SetScript("OnUpdate", dragUpdate)
    end)

    button:SetScript("OnDragStop", function()
        dragStoppedAt = GetTime()
        cursorAngle()
        position()
        ns.db.minimapAngle = angle
        button:SetScript("OnUpdate", refreshIcon)
    end)

    button:SetScript("OnUpdate", refreshIcon)
end

local function build()
    button = CreateFrame("Button", nil, Minimap)
    button:SetSize(31, 31)
    button:SetFrameStrata("MEDIUM")
    button:SetFrameLevel(8)
    button:SetMovable(true)
    button:SetClampedToScreen(true)
    button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    button:RegisterForDrag("LeftButton")

    local border = button:CreateTexture(nil, "OVERLAY")
    border:SetTexture(BORDER)
    border:SetSize(53, 53)
    border:SetPoint("TOPLEFT")

    local background = button:CreateTexture(nil, "BACKGROUND")
    background:SetTexture(BACKGROUND)
    background:SetSize(20, 20)
    background:SetPoint("CENTER")

    icon = button:CreateTexture(nil, "ARTWORK")
    icon:SetTexture(LOGO)
    icon:SetSize(20, 20)
    icon:SetPoint("CENTER", 0, 1)
    icon:SetTexCoord(LOGO_CROP, 1 - LOGO_CROP, LOGO_CROP, 1 - LOGO_CROP)
    if button.CreateMaskTexture then
        local mask = button:CreateMaskTexture()
        mask:SetTexture(CIRCLE, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        mask:SetAllPoints(icon)
        icon:AddMaskTexture(mask)
    end

    button:SetHighlightTexture(HIGHLIGHT)

    angle = tonumber(ns.db.minimapAngle) or angle
    setScripts()
    ns.MinimapButton.Apply()
end

ns.MinimapButton = {
    Apply = function()
        if not button or not ns.db then
            return
        end
        angle = tonumber(ns.db.minimapAngle) or angle
        button:SetShown(ns.db.showMinimapButton and true or false)
        position()
        updateIcon()
    end,
}

ns.OnChange(updateIcon)
ns.OnReady(build)
