local addonName, ns = ...
local L = ns.L

local MEDIA = "Interface\\AddOns\\" .. addonName .. "\\Media\\"
local TEX_SHADOW = MEDIA .. "Shadow.tga"
local TEX_CIRCLE = MEDIA .. "CircleMask.tga"
local TEX_DIAL = MEDIA .. "DialBase.tga"
local TEX_RING = MEDIA .. "RingSwipe.tga"
local TEX_BEZEL = MEDIA .. "Bezel.tga"
local TEX_OVERLAY = MEDIA .. "IconOverlay.tga"
local TEX_GLOW = MEDIA .. "Glow.tga"
local TEX_NEXT_BEZEL = MEDIA .. "NextBezel.tga"
local TEX_PAUSE = MEDIA .. "PauseGlyph.tga"
local TEX_PILL = MEDIA .. "Pill.tga"

local SIZE = 60
local SHADOW_SIZE = 76
local GLOW_SIZE = 78
local INNER_SIZE = 40
local ICON_SIZE = 40
local NEXT_HOLDER_SIZE = 24
local NEXT_ICON_SIZE = 18
local PAUSE_SIZE = 22
local PILL_HEIGHT = 20
local PILL_CAP = 10
local PILL_PADDING = 20
local PILL_MIN_WIDTH = 44

local FALLBACK_ICON = 134400
local TICK = 1 / 30
local TOOLTIP_TICK = 0.25
local FADE = 0.35
local NEXT_FADE = 0.25
local PULSE_DURATION = 0.45
local PULSE_ICON = 0.08
local PULSE_RING_GROW = 26
-- Blizzard icons carry a bevelled square frame; cropping it keeps it out of
-- the round mask.
local CROP = 0.09

-- One colour per material, so the dial tells at a glance what is tracked.
local COLORS = {
    herb = { 0.38, 0.84, 0.44 },
    ore = { 0.96, 0.62, 0.24 },
    treasure = { 1.00, 0.84, 0.28 },
}
local NEUTRAL = { 0.78, 0.72, 0.56 }
local WAITING = { 0.52, 0.56, 0.62 }
local COMBAT_ACCENT = { 0.88, 0.32, 0.28 }

local BEZEL_ACTIVE = { 0.96, 0.92, 0.84 }
local BEZEL_WAITING = { 0.66, 0.69, 0.75 }

local TIP_TITLE = { 1.00, 0.85, 0.45 }
local TIP_ACTIVE_OK = { 0.62, 0.92, 0.66 }
local TIP_COMBAT = { 0.95, 0.45, 0.40 }
local TIP_MUTED = { 0.72, 0.75, 0.80 }
local TIP_LOCKED = { 0.86, 0.72, 0.46 }
local TIP_DRAG = { 0.58, 0.82, 0.72 }

local UI = {}
ns.UI = UI

local frame, holder, front, back, pauseGlyph
local glow, staticRing, pulseRing, bezel, hoverRim, cooldown
local nextHolder, nextFront, nextBack, nextBezel
local statusHolder, status

local shownTexture, nextShownTexture
local iconAlpha = 1
local fadeStart, nextFadeStart, pulseStart
local ringEnd
local elapsed, tooltipElapsed = 0, 0
local dragStoppedAt = 0
local lastStatusKey
local initialized = false

-- Smoothed visual state (no tables allocated per frame).
local isHovered = false
local hoverAlpha = 0
local pauseAlpha, pauseTargetAlpha = 0, 0
local statusAlpha, statusTargetAlpha = 0, 0
local curR, curG, curB = NEUTRAL[1], NEUTRAL[2], NEUTRAL[3]
local tgtR, tgtG, tgtB = NEUTRAL[1], NEUTRAL[2], NEUTRAL[3]
local curBezelR, curBezelG, curBezelB = BEZEL_ACTIVE[1], BEZEL_ACTIVE[2], BEZEL_ACTIVE[3]
local tgtBezelR, tgtBezelG, tgtBezelB = BEZEL_ACTIVE[1], BEZEL_ACTIVE[2], BEZEL_ACTIVE[3]
local glowBaseAlpha = 0
local glowBreathing = false
local pulseR, pulseG, pulseB = NEUTRAL[1], NEUTRAL[2], NEUTRAL[3]

local function applyPoint(point)
    local p = point or ns.DEFAULT_POINT
    local relative = _G[p[2]] or UIParent
    frame:ClearAllPoints()
    frame:SetPoint(p[1], relative, p[3], p[4], p[5])
end

local function createTex(parent, layer, sublevel, path, size, r, g, b, a)
    local texture = parent:CreateTexture(nil, layer)
    if sublevel then
        texture:SetDrawLayer(layer, sublevel)
    end
    texture:SetTexture(path)
    texture:SetSize(size, size)
    texture:SetPoint("CENTER")
    if r then
        texture:SetVertexColor(r, g, b, a or 1)
    end
    return texture
end

local function createRoundIcon(parent, size)
    local texture = parent:CreateTexture(nil, "ARTWORK")
    texture:SetDrawLayer("ARTWORK", 0)
    texture:SetSize(size, size)
    texture:SetPoint("CENTER")
    texture:SetTexCoord(CROP, 1 - CROP, CROP, 1 - CROP)
    if parent.CreateMaskTexture then
        local mask = parent:CreateMaskTexture()
        mask:SetTexture(TEX_CIRCLE, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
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
local function setIcon(texture, color)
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
    front:SetSize(ICON_SIZE, ICON_SIZE)
    front:SetAlpha(iconAlpha)
    back:SetTexture(texture)
    back:SetSize(ICON_SIZE, ICON_SIZE)
    back:SetAlpha(0)
    front, back = back, front
    local now = GetTime()
    fadeStart = now
    pulseStart = now
    pulseR, pulseG, pulseB = color[1], color[2], color[3]
    pulseRing:SetVertexColor(pulseR, pulseG, pulseB, 0.65)
    pulseRing:SetSize(SIZE, SIZE)
    pulseRing:Show()
end

local function setNextIcon(texture)
    if texture == nextShownTexture then
        return
    end
    if not nextShownTexture then
        nextFront:SetTexture(texture)
        nextFront:SetAlpha(1)
        nextShownTexture = texture
        return
    end
    nextShownTexture = texture
    nextFront:SetAlpha(1)
    nextBack:SetTexture(texture)
    nextBack:SetAlpha(0)
    nextFront, nextBack = nextBack, nextFront
    nextFadeStart = GetTime()
end

local function stepFade(now)
    local t = (now - fadeStart) / FADE
    if t >= 1 then
        fadeStart = nil
        front:SetAlpha(iconAlpha)
        front:SetSize(ICON_SIZE, ICON_SIZE)
        back:SetAlpha(0)
        return
    end
    local eased = 1 - (1 - t) * (1 - t)
    front:SetAlpha(iconAlpha * eased)
    back:SetAlpha(iconAlpha * (1 - eased))
    local size = ICON_SIZE * (1 + PULSE_ICON * math.sin(math.pi * t))
    front:SetSize(size, size)
end

local function stepNextFade(now)
    local t = (now - nextFadeStart) / NEXT_FADE
    if t >= 1 then
        nextFadeStart = nil
        nextFront:SetAlpha(1)
        nextBack:SetAlpha(0)
        return
    end
    local eased = 1 - (1 - t) * (1 - t)
    nextFront:SetAlpha(eased)
    nextBack:SetAlpha(1 - eased)
end

local function stepPulse(now)
    local t = (now - pulseStart) / PULSE_DURATION
    if t >= 1 then
        pulseStart = nil
        pulseRing:Hide()
        return
    end
    local eased = 1 - (1 - t) * (1 - t)
    local size = SIZE + PULSE_RING_GROW * eased
    local alpha = 0.65 * (1 - eased) * (1 - eased)
    pulseRing:SetSize(size, size)
    pulseRing:SetVertexColor(pulseR, pulseG, pulseB, alpha)
end

local function stepVisuals(delta, now)
    local rate = math.min(delta * 10, 1)

    -- Smooth color transition for glow and bezel.
    if math.abs(curR - tgtR) > 0.003 or math.abs(curG - tgtG) > 0.003 or math.abs(curB - tgtB) > 0.003 then
        curR = curR + (tgtR - curR) * rate
        curG = curG + (tgtG - curG) * rate
        curB = curB + (tgtB - curB) * rate
    else
        curR, curG, curB = tgtR, tgtG, tgtB
    end

    if math.abs(curBezelR - tgtBezelR) > 0.003 or math.abs(curBezelG - tgtBezelG) > 0.003 or math.abs(curBezelB - tgtBezelB) > 0.003 then
        curBezelR = curBezelR + (tgtBezelR - curBezelR) * rate
        curBezelG = curBezelG + (tgtBezelG - curBezelG) * rate
        curBezelB = curBezelB + (tgtBezelB - curBezelB) * rate
    else
        curBezelR, curBezelG, curBezelB = tgtBezelR, tgtBezelG, tgtBezelB
    end
    bezel:SetVertexColor(curBezelR, curBezelG, curBezelB, 1)

    local breath = glowBreathing and (0.06 * math.sin(now * 2.4)) or 0
    local gAlpha = math.max(0, glowBaseAlpha + breath)
    if gAlpha > 0.005 then
        glow:SetVertexColor(curR, curG, curB, gAlpha)
        glow:Show()
    else
        glow:Hide()
    end

    local hoverTarget = isHovered and 1 or 0
    if math.abs(hoverAlpha - hoverTarget) > 0.005 then
        hoverAlpha = hoverAlpha + (hoverTarget - hoverAlpha) * rate
    else
        hoverAlpha = hoverTarget
    end
    if hoverAlpha > 0.005 then
        hoverRim:SetVertexColor(curR * 0.6 + 0.4, curG * 0.6 + 0.4, curB * 0.6 + 0.4, hoverAlpha * 0.42)
        hoverRim:Show()
    else
        hoverRim:Hide()
    end

    if math.abs(pauseAlpha - pauseTargetAlpha) > 0.005 then
        pauseAlpha = pauseAlpha + (pauseTargetAlpha - pauseAlpha) * rate
    else
        pauseAlpha = pauseTargetAlpha
    end
    if pauseAlpha > 0.005 then
        pauseGlyph:SetAlpha(pauseAlpha * 0.92)
        pauseGlyph:Show()
    else
        pauseGlyph:Hide()
    end

    if math.abs(statusAlpha - statusTargetAlpha) > 0.005 then
        statusAlpha = statusAlpha + (statusTargetAlpha - statusAlpha) * rate
    else
        statusAlpha = statusTargetAlpha
    end
    if statusAlpha > 0.005 then
        statusHolder:SetAlpha(statusAlpha)
        statusHolder:Show()
    else
        statusHolder:Hide()
    end
end

-- The cooldown swipe draws the ring natively and smoothly; it is only
-- re-anchored when the expected end moves. While waiting it is re-anchored on
-- every refresh, which keeps it still.
local function updateRing(state, color)
    if state.mode ~= "rotating" or not ns.db.showProgress then
        cooldown:Hide()
        ringEnd = nil
        if state.mode == "fixed" then
            staticRing:SetVertexColor(color[1], color[2], color[3], state.reason and 0.55 or 0.90)
            staticRing:Show()
        else
            staticRing:Hide()
        end
        return
    end
    staticRing:Hide()
    cooldown:Show()
    cooldown:SetSwipeColor(color[1], color[2], color[3], state.reason and 0.72 or 0.96)

    local finish = GetTime() + state.remaining
    if state.reason or not ringEnd or math.abs(finish - ringEnd) > 0.05 then
        cooldown:SetCooldown(finish - state.interval, state.interval)
        ringEnd = not state.reason and finish or nil
    end
end

-- Only shows the status capsule when the rotation is not actively running.
local function updateStatus(state)
    local key = state.reason or (state.mode ~= "rotating" and state.mode ~= "fixed" and state.mode) or false
    if key == lastStatusKey then
        return
    end
    lastStatusKey = key
    if key then
        statusHolder:SetAlpha(statusAlpha)
        statusHolder:Show()
        status:SetText(statusText(state))
        local width = math.max(PILL_MIN_WIDTH, math.ceil(status:GetStringWidth() + PILL_PADDING))
        statusHolder:SetWidth(width)
        if state.reason == "combat" then
            status:SetTextColor(0.98, 0.65, 0.62)
        elseif state.paused then
            status:SetTextColor(0.94, 0.88, 0.74)
        else
            status:SetTextColor(0.84, 0.87, 0.92)
        end
        statusTargetAlpha = 1
    else
        statusTargetAlpha = 0
    end
end

local function Update()
    if not ns.db then
        return nil
    end
    local state = ns.Core:GetState()
    local materialColor = COLORS[state.current] or NEUTRAL
    local accentColor
    if state.reason == "combat" then
        accentColor = COMBAT_ACCENT
    elseif state.reason then
        accentColor = WAITING
    else
        accentColor = materialColor
    end

    if state.paused then
        iconAlpha = 0.58
    elseif state.reason then
        iconAlpha = 0.78
    else
        iconAlpha = 1
    end
    front:SetDesaturated(state.paused and true or false)
    back:SetDesaturated(state.paused and true or false)
    pauseTargetAlpha = state.paused and 1 or 0

    local kind = state.current or state.next
    setIcon(kind and ns.Core:GetIcon(kind) or FALLBACK_ICON, materialColor)
    if not fadeStart then
        front:SetAlpha(iconAlpha)
    end

    if state.mode == "rotating" and state.next then
        setNextIcon(ns.Core:GetIcon(state.next))
        nextFront:SetDesaturated(state.paused and true or false)
        nextBack:SetDesaturated(state.paused and true or false)
        local nextColor = state.reason and WAITING or COLORS[state.next] or NEUTRAL
        nextBezel:SetVertexColor(nextColor[1], nextColor[2], nextColor[3], 1)
        nextHolder:SetAlpha(state.paused and 0.75 or 1)
        nextHolder:Show()
    else
        nextFadeStart = nil
        nextHolder:Hide()
    end

    tgtR, tgtG, tgtB = accentColor[1], accentColor[2], accentColor[3]
    local bezelTarget = state.reason and BEZEL_WAITING or BEZEL_ACTIVE
    tgtBezelR, tgtBezelG, tgtBezelB = bezelTarget[1], bezelTarget[2], bezelTarget[3]

    if state.reason == "combat" then
        glowBaseAlpha = 0.24
        glowBreathing = false
    elseif state.reason or state.mode == "idle" or state.mode == "unavailable" then
        glowBaseAlpha = 0
        glowBreathing = false
    elseif state.mode == "fixed" then
        glowBaseAlpha = 0.18
        glowBreathing = false
    else
        glowBaseAlpha = 0.22
        glowBreathing = true
    end

    updateRing(state, accentColor)
    updateStatus(state)

    if not initialized then
        initialized = true
        curR, curG, curB = tgtR, tgtG, tgtB
        curBezelR, curBezelG, curBezelB = tgtBezelR, tgtBezelG, tgtBezelB
        pauseAlpha = pauseTargetAlpha
        statusAlpha = statusTargetAlpha
        stepVisuals(1, GetTime())
    end

    return state
end

local function UpdateTooltip(state)
    GameTooltip:SetOwner(frame, "ANCHOR_LEFT")
    GameTooltip:SetText(L.ADDON_NAME, TIP_TITLE[1], TIP_TITLE[2], TIP_TITLE[3])

    local activeColor = (state.current and COLORS[state.current]) or TIP_MUTED
    GameTooltip:AddLine(
        L.TOOLTIP_ACTIVE:format(state.current and ns.Core:GetName(state.current) or L.TOOLTIP_NONE),
        activeColor[1], activeColor[2], activeColor[3]
    )

    if state.mode == "rotating" and state.next then
        local nextColor = COLORS[state.next] or NEUTRAL
        GameTooltip:AddLine(
            L.TOOLTIP_NEXT:format(ns.Core:GetName(state.next), state.remaining),
            nextColor[1], nextColor[2], nextColor[3]
        )
    end

    local statusColor
    if state.reason == "combat" then
        statusColor = TIP_COMBAT
    elseif state.reason then
        statusColor = NEUTRAL
    elseif state.mode == "rotating" or state.mode == "fixed" then
        statusColor = TIP_ACTIVE_OK
    else
        statusColor = TIP_MUTED
    end
    GameTooltip:AddLine(L.TOOLTIP_STATUS:format(statusText(state)), statusColor[1], statusColor[2], statusColor[3])

    GameTooltip:AddLine(" ")
    GameTooltip:AddLine(L.TOOLTIP_LEFT, TIP_MUTED[1], TIP_MUTED[2], TIP_MUTED[3])
    GameTooltip:AddLine(L.TOOLTIP_RIGHT, TIP_MUTED[1], TIP_MUTED[2], TIP_MUTED[3])
    if state.mode == "rotating" then
        GameTooltip:AddLine(L.TOOLTIP_WHEEL, TIP_MUTED[1], TIP_MUTED[2], TIP_MUTED[3])
    end
    local lockColor = ns.db.locked and TIP_LOCKED or TIP_DRAG
    GameTooltip:AddLine(ns.db.locked and L.TOOLTIP_LOCKED or L.TOOLTIP_DRAG, lockColor[1], lockColor[2], lockColor[3])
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

    local shadow = createTex(frame, "BACKGROUND", 0, TEX_SHADOW, SHADOW_SIZE, 0, 0, 0, 0.72)
    shadow:ClearAllPoints()
    shadow:SetPoint("CENTER", 0, -3)

    glow = createTex(frame, "BACKGROUND", 1, TEX_GLOW, GLOW_SIZE, NEUTRAL[1], NEUTRAL[2], NEUTRAL[3], 0)
    glow:SetBlendMode("ADD")
    glow:Hide()

    pulseRing = createTex(frame, "BACKGROUND", 2, TEX_RING, SIZE, NEUTRAL[1], NEUTRAL[2], NEUTRAL[3], 0)
    pulseRing:SetBlendMode("ADD")
    pulseRing:Hide()

    createTex(frame, "BACKGROUND", 3, TEX_DIAL, SIZE)
    staticRing = createTex(frame, "BORDER", 1, TEX_RING, SIZE, NEUTRAL[1], NEUTRAL[2], NEUTRAL[3], 0.9)
    staticRing:Hide()

    cooldown = CreateFrame("Cooldown", nil, frame, "CooldownFrameTemplate")
    cooldown:SetSize(SIZE, SIZE)
    cooldown:SetPoint("CENTER")
    cooldown:SetSwipeTexture(TEX_RING)
    cooldown:SetDrawEdge(false)
    cooldown:SetDrawBling(false)
    cooldown:SetHideCountdownNumbers(true)
    if cooldown.SetUseCircularEdge then
        cooldown:SetUseCircularEdge(true)
    end

    holder = CreateFrame("Frame", nil, frame)
    holder:SetAllPoints()
    holder:SetFrameLevel(cooldown:GetFrameLevel() + 2)
    createTex(holder, "BACKGROUND", 0, TEX_CIRCLE, INNER_SIZE, 0.04, 0.05, 0.06, 1)
    front = createRoundIcon(holder, ICON_SIZE)
    back = createRoundIcon(holder, ICON_SIZE)
    back:SetAlpha(0)
    createTex(holder, "ARTWORK", 2, TEX_OVERLAY, ICON_SIZE)
    bezel = createTex(holder, "OVERLAY", 1, TEX_BEZEL, SIZE, BEZEL_ACTIVE[1], BEZEL_ACTIVE[2], BEZEL_ACTIVE[3], 1)

    hoverRim = createTex(holder, "OVERLAY", 2, TEX_GLOW, SIZE + 4, 1, 1, 1, 0)
    hoverRim:SetBlendMode("ADD")
    hoverRim:Hide()

    pauseGlyph = createTex(holder, "OVERLAY", 3, TEX_PAUSE, PAUSE_SIZE)
    pauseGlyph:Hide()

    nextHolder = CreateFrame("Frame", nil, frame)
    nextHolder:SetSize(NEXT_HOLDER_SIZE, NEXT_HOLDER_SIZE)
    nextHolder:SetPoint("CENTER", frame, "BOTTOMRIGHT", -6, 6)
    nextHolder:SetFrameLevel(holder:GetFrameLevel() + 2)
    local nextShadow = createTex(nextHolder, "BACKGROUND", 0, TEX_SHADOW, NEXT_HOLDER_SIZE + 6, 0, 0, 0, 0.65)
    nextShadow:ClearAllPoints()
    nextShadow:SetPoint("CENTER", 0, -1)
    createTex(nextHolder, "BACKGROUND", 1, TEX_CIRCLE, NEXT_HOLDER_SIZE - 2, 0.04, 0.05, 0.06, 0.98)
    nextFront = createRoundIcon(nextHolder, NEXT_ICON_SIZE)
    nextBack = createRoundIcon(nextHolder, NEXT_ICON_SIZE)
    nextBack:SetAlpha(0)
    nextBezel = createTex(nextHolder, "OVERLAY", 1, TEX_NEXT_BEZEL, NEXT_HOLDER_SIZE, 1, 1, 1, 1)

    statusHolder = CreateFrame("Frame", nil, frame)
    statusHolder:SetHeight(PILL_HEIGHT)
    statusHolder:SetWidth(PILL_MIN_WIDTH)
    statusHolder:SetPoint("TOP", frame, "BOTTOM", 0, -6)
    statusHolder:SetFrameLevel(holder:GetFrameLevel() + 1)
    statusHolder:Hide()

    local pillLeft = statusHolder:CreateTexture(nil, "BACKGROUND")
    pillLeft:SetTexture(TEX_PILL)
    pillLeft:SetTexCoord(0, 0.25, 0, 1)
    pillLeft:SetSize(PILL_CAP, PILL_HEIGHT)
    pillLeft:SetPoint("LEFT")

    local pillRight = statusHolder:CreateTexture(nil, "BACKGROUND")
    pillRight:SetTexture(TEX_PILL)
    pillRight:SetTexCoord(0.75, 1, 0, 1)
    pillRight:SetSize(PILL_CAP, PILL_HEIGHT)
    pillRight:SetPoint("RIGHT")

    local pillMid = statusHolder:CreateTexture(nil, "BACKGROUND")
    pillMid:SetTexture(TEX_PILL)
    pillMid:SetTexCoord(0.26, 0.74, 0, 1)
    pillMid:SetPoint("TOPLEFT", pillLeft, "TOPRIGHT")
    pillMid:SetPoint("BOTTOMRIGHT", pillRight, "BOTTOMLEFT")

    status = statusHolder:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    status:SetPoint("CENTER", statusHolder, "CENTER", 0, 0.5)
    status:SetShadowOffset(1, -1)
    status:SetTextColor(0.84, 0.87, 0.92)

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
        isHovered = true
        UpdateTooltip(ns.Core:GetState())
    end)

    frame:SetScript("OnLeave", function()
        isHovered = false
        GameTooltip:Hide()
    end)

    frame:SetScript("OnUpdate", function(self, delta)
        local now = GetTime()
        -- Active transitions run every frame; steady updates are throttled to 30 Hz.
        if fadeStart then
            stepFade(now)
        end
        if nextFadeStart then
            stepNextFade(now)
        end
        if pulseStart then
            stepPulse(now)
        end
        elapsed = elapsed + delta
        if elapsed < TICK then
            return
        end
        local stepDelta = elapsed
        tooltipElapsed = tooltipElapsed + elapsed
        elapsed = 0
        local state = Update()
        stepVisuals(stepDelta, now)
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
