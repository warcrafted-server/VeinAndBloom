local _, ns = ...
local L = ns.L

local SIZE = 56
local SHADOW_SIZE = 66
local TRACK_SIZE = 52
local INNER_SIZE = 45
local ICON_SIZE = 43
local NEXT_SIZE = 17
local FALLBACK_ICON = 134400
local CIRCLE = "Interface\\CharacterFrame\\TempPortraitAlphaMask"
local TICK = 1 / 30
local TOOLTIP_TICK = 0.25
local FADE = 0.35
local PULSE = 0.08
-- Blizzard icons carry a bevelled square frame; cropping it keeps it out of
-- the round mask.
local CROP = 0.09

-- One colour per material, so the ring tells at a glance what is tracked.
local COLORS = {
    herb = { 0.42, 0.78, 0.34 },
    ore = { 0.93, 0.6, 0.27 },
    treasure = { 1, 0.82, 0.25 },
}
local NEUTRAL = { 0.85, 0.72, 0.45 }
local WAITING = { 0.5, 0.52, 0.55 }

local UI = {}
ns.UI = UI

local frame, holder, front, back, nextIcon, nextHolder, nextRing, cooldown, track, status
local shownTexture, nextTexture
local iconAlpha, fadeStart = 1, nil
local ringEnd
local elapsed, tooltipElapsed = 0, 0
local dragStoppedAt = 0

local function applyPoint(point)
    local p = point or ns.DEFAULT_POINT
    local relative = _G[p[2]] or UIParent
    frame:ClearAllPoints()
    frame:SetPoint(p[1], relative, p[3], p[4], p[5])
end

local function circle(parent, layer, size, r, g, b, a)
    local texture = parent:CreateTexture(nil, layer)
    texture:SetTexture(CIRCLE)
    texture:SetSize(size, size)
    texture:SetPoint("CENTER")
    texture:SetVertexColor(r, g, b, a)
    return texture
end

local function roundIcon(parent, size)
    local texture = parent:CreateTexture(nil, "ARTWORK")
    texture:SetSize(size, size)
    texture:SetPoint("CENTER")
    texture:SetTexCoord(CROP, 1 - CROP, CROP, 1 - CROP)
    if parent.CreateMaskTexture then
        local mask = parent:CreateMaskTexture()
        mask:SetTexture(CIRCLE, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        mask:SetAllPoints(texture)
        texture:AddMaskTexture(mask)
    end
    return texture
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

-- The new icon fades in over the old one instead of replacing it at once.
local function setIcon(texture)
    if texture == shownTexture then
        return
    end
    if not shownTexture then
        front:SetTexture(texture)
        front:SetAlpha(iconAlpha)
        shownTexture = texture
        return
    end
    shownTexture = texture
    back:SetTexture(texture)
    back:SetAlpha(0)
    front, back = back, front
    fadeStart = GetTime()
end

local function stepFade()
    local t = (GetTime() - fadeStart) / FADE
    if t >= 1 then
        fadeStart = nil
        front:SetAlpha(iconAlpha)
        front:SetSize(ICON_SIZE, ICON_SIZE)
        back:SetAlpha(0)
        return
    end
    -- Ease out so the change settles softly; the new icon swells a little and
    -- settles back.
    local eased = 1 - (1 - t) * (1 - t)
    front:SetAlpha(iconAlpha * eased)
    back:SetAlpha(iconAlpha * (1 - eased))
    local size = ICON_SIZE * (1 + PULSE * math.sin(math.pi * t))
    front:SetSize(size, size)
end

-- The cooldown swipe draws the ring natively and smoothly; it is only
-- re-anchored when the expected end moves. While waiting it is re-anchored on
-- every refresh, which keeps it still.
local function updateRing(state)
    local color = state.reason and WAITING or COLORS[state.current] or NEUTRAL
    if state.mode ~= "rotating" or not ns.db.showProgress then
        cooldown:Hide()
        ringEnd = nil
        if state.mode == "fixed" then
            track:SetVertexColor(color[1], color[2], color[3], 0.9)
        else
            track:SetVertexColor(0.16, 0.17, 0.19, 1)
        end
        return
    end
    track:SetVertexColor(0.16, 0.17, 0.19, 1)
    cooldown:Show()
    cooldown:SetSwipeColor(color[1], color[2], color[3], 1)

    local finish = GetTime() + state.remaining
    if state.reason or not ringEnd or math.abs(finish - ringEnd) > 0.05 then
        cooldown:SetCooldown(finish - state.interval, state.interval)
        ringEnd = not state.reason and finish or nil
    end
end

-- Only says something when the rotation is not running: the ring already
-- shows the time. Rewritten only when the reason changes.
local lastStatusKey
local function updateStatus(state)
    local key = state.reason or (state.mode ~= "rotating" and state.mode ~= "fixed" and state.mode) or false
    if key == lastStatusKey then
        return
    end
    lastStatusKey = key
    status:SetText(key and statusText(state) or "")
end

local function Update()
    if not ns.db then
        return nil
    end
    local state = ns.Core:GetState()

    if state.paused then
        iconAlpha = 0.6
    elseif state.reason then
        iconAlpha = 0.8
    else
        iconAlpha = 1
    end
    front:SetDesaturated(state.paused and true or false)
    back:SetDesaturated(state.paused and true or false)

    local kind = state.current or state.next
    setIcon(kind and ns.Core:GetIcon(kind) or FALLBACK_ICON)
    if not fadeStart then
        front:SetAlpha(iconAlpha)
    end

    if state.mode == "rotating" and state.next then
        local texture = ns.Core:GetIcon(state.next)
        if texture ~= nextTexture then
            nextTexture = texture
            nextIcon:SetTexture(texture)
        end
        nextIcon:SetDesaturated(state.paused and true or false)
        local nextColor = state.reason and WAITING or COLORS[state.next] or NEUTRAL
        nextRing:SetVertexColor(nextColor[1], nextColor[2], nextColor[3], 1)
        nextHolder:Show()
    else
        nextHolder:Hide()
    end

    updateRing(state)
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
    frame = CreateFrame("Button", nil, UIParent)
    frame:SetSize(SIZE, SIZE)
    frame:SetMovable(true)
    frame:SetClampedToScreen(true)
    frame:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    frame:RegisterForDrag("LeftButton")
    frame:EnableMouseWheel(true)

    -- Layers, back to front: dark disc, ring track, ring swipe, inner disc
    -- that turns the swipe into a ring, and the round icon.
    local shadow = circle(frame, "BACKGROUND", SHADOW_SIZE, 0, 0, 0, 0.45)
    shadow:SetPoint("CENTER", 0, -2)
    circle(frame, "BACKGROUND", SIZE, 0.03, 0.03, 0.04, 0.95)
    track = circle(frame, "BORDER", TRACK_SIZE, 0.16, 0.17, 0.19, 1)

    cooldown = CreateFrame("Cooldown", nil, frame, "CooldownFrameTemplate")
    cooldown:SetSize(TRACK_SIZE, TRACK_SIZE)
    cooldown:SetPoint("CENTER")
    cooldown:SetSwipeTexture(CIRCLE)
    cooldown:SetDrawEdge(false)
    cooldown:SetDrawBling(false)
    cooldown:SetHideCountdownNumbers(true)
    if cooldown.SetUseCircularEdge then
        cooldown:SetUseCircularEdge(true)
    end

    holder = CreateFrame("Frame", nil, frame)
    holder:SetAllPoints()
    holder:SetFrameLevel(cooldown:GetFrameLevel() + 2)
    circle(holder, "BACKGROUND", INNER_SIZE, 0.03, 0.03, 0.04, 1)
    front = roundIcon(holder, ICON_SIZE)
    back = roundIcon(holder, ICON_SIZE)
    back:SetAlpha(0)

    nextHolder = CreateFrame("Frame", nil, frame)
    nextHolder:SetSize(NEXT_SIZE + 6, NEXT_SIZE + 6)
    nextHolder:SetPoint("CENTER", frame, "BOTTOMRIGHT", -7, 7)
    nextHolder:SetFrameLevel(holder:GetFrameLevel() + 2)
    circle(nextHolder, "BACKGROUND", NEXT_SIZE + 6, 0.03, 0.03, 0.04, 1)
    nextRing = circle(nextHolder, "BORDER", NEXT_SIZE + 3, 1, 1, 1, 1)
    nextIcon = roundIcon(nextHolder, NEXT_SIZE)

    status = holder:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    status:SetPoint("TOP", frame, "BOTTOM", 0, -4)
    status:SetShadowOffset(1, -1)
    status:SetTextColor(0.78, 0.74, 0.66)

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
        -- The fade runs every frame; everything else is throttled.
        if fadeStart then
            stepFade()
        end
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
