local addonName, ns = ...
local L = ns.L

local MEDIA = "Interface\\AddOns\\" .. addonName .. "\\Media\\"
local TEX_SHADOW = MEDIA .. "Shadow.tga"
local TEX_CIRCLE = MEDIA .. "CircleMask.tga"
local TEX_DIAL = MEDIA .. "DialBase.tga"
local TEX_RING = MEDIA .. "RingSwipe.tga"
local TEX_BEZEL = MEDIA .. "Bezel.tga"
local TEX_ASTRO1 = MEDIA .. "AstrolabeRing.tga"
local TEX_ASTRO2 = MEDIA .. "AstrolabeRing2.tga"
local TEX_POINTER = MEDIA .. "PointerTip.tga"
local TEX_OVERLAY = MEDIA .. "IconOverlay.tga"
local TEX_GLOW = MEDIA .. "Glow.tga"
local TEX_WING = MEDIA .. "ChassisWing.tga"
local TEX_BRIDGE_GLOW = MEDIA .. "BridgeGlow.tga"
local TEX_SPARK = MEDIA .. "Spark.tga"
local TEX_NEXT_BEZEL = MEDIA .. "NextBezel.tga"
local TEX_PAUSE = MEDIA .. "PauseGlyph.tga"
local TEX_PILL = MEDIA .. "Pill.tga"

local SIZE = 60
local SHADOW_SIZE = 78
local GLOW_SIZE = 80
local ASTRO1_SIZE = 72
local ASTRO2_SIZE = 70
local POINTER_SIZE = 74
local INNER_SIZE = 40
local ICON_SIZE = 40

local WING_W = 64
local WING_H = 32
local NEXT_OFFSET_X = 50
local NEXT_HOLDER_SIZE = 28
local NEXT_ICON_SIZE = 20
local LOCK_SIZE = 14
local SPARK_SIZE = 16
local SPARK_START_X = 46
local SPARK_END_X = 16

local PAUSE_SIZE = 22
local PILL_HEIGHT = 20
local PILL_CAP = 10
local PILL_PADDING = 20
local PILL_MIN_WIDTH = 44

local FALLBACK_ICON = 134400
local TICK = 1 / 30
local TOOLTIP_TICK = 0.25
local FADE = 0.38
local SPARK_DURATION = 0.24
local PULSE_DURATION = 0.48
local PULSE_RING_GROW = 28
local TWO_PI = math.pi * 2
-- Blizzard icons carry a bevelled square frame; cropping it keeps it out of
-- the round mask.
local CROP = 0.09

-- One colour per material, so the astrolabe tells at a glance what is tracked.
local COLORS = {
    herb = { 0.36, 0.86, 0.45 },
    ore = { 0.96, 0.62, 0.24 },
    treasure = { 1.00, 0.84, 0.28 },
}
local NEUTRAL = { 0.78, 0.72, 0.56 }
local WAITING = { 0.52, 0.56, 0.62 }
local COMBAT_ACCENT = { 0.88, 0.32, 0.28 }

local BEZEL_ACTIVE = { 0.96, 0.92, 0.84 }
local BEZEL_WAITING = { 0.66, 0.69, 0.75 }

-- Horizontal direction of each material's satellite: herbs sit on the left,
-- minerals on the right.
local SIDES = { herb = -1, ore = 1 }

local DRAG_GRACE = 0.2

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
local astro1, astro2, pointerTip
local wingHolder, bridgeGlow, bridgeSpark
local satellites
local pinLock
local statusHolder, status

local shownTexture
local iconAlpha = 1
local fadeStart, sparkStart, pulseStart
local fadeSlide = false
local fadeSign = 0
local sparkSign = 1
local ringEnd
local currentInterval = 2.5
local isRotatingActive = false
local frozenProgress = 1
local showPointer = false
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
local curNextR, curNextG, curNextB = NEUTRAL[1], NEUTRAL[2], NEUTRAL[3]
local tgtNextR, tgtNextG, tgtNextB = NEUTRAL[1], NEUTRAL[2], NEUTRAL[3]
local curBezelR, curBezelG, curBezelB = BEZEL_ACTIVE[1], BEZEL_ACTIVE[2], BEZEL_ACTIVE[3]
local tgtBezelR, tgtBezelG, tgtBezelB = BEZEL_ACTIVE[1], BEZEL_ACTIVE[2], BEZEL_ACTIVE[3]
local glowBaseAlpha = 0
local glowBreathing = false
local bridgeAlphaTarget = 0
local bridgeAlpha = 0
local bridgeSide = 0
local pulseR, pulseG, pulseB = NEUTRAL[1], NEUTRAL[2], NEUTRAL[3]
local sparkR, sparkG, sparkB = NEUTRAL[1], NEUTRAL[2], NEUTRAL[3]
local astroAngle1, astroAngle2 = 0, 0
local astroSpeed, astroTargetSpeed, astroBoost = 0, 0, 0

local function applyPoint(point)
    local p = point or ns.DEFAULT_POINT
    local relative = _G[p[2]] or UIParent
    frame:ClearAllPoints()
    frame:SetPoint(p[1], relative, p[3], p[4], p[5])
end

local function createTex(parent, layer, sublevel, path, w, h, r, g, b, a)
    local texture = parent:CreateTexture(nil, layer)
    if sublevel then
        texture:SetDrawLayer(layer, sublevel)
    end
    texture:SetTexture(path)
    texture:SetSize(w, h or w)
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
    if state.mode == "pinned" then
        return L.STATE_PINNED
    end
    if state.mode == "fixed" then
        return L.STATE_FIXED
    end
    return L.STATE_IDLE
end

-- Incoming icon glides from the satellite of its material into the main lens
-- while a spark crosses the relay and triggers a radial pulse.
local function setIcon(texture, color, sign, sparkDir)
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
    front:ClearAllPoints()
    front:SetPoint("CENTER", holder, "CENTER", 0, 0)
    front:SetSize(ICON_SIZE, ICON_SIZE)
    front:SetAlpha(iconAlpha)

    back:SetTexture(texture)
    back:ClearAllPoints()
    back:SetPoint("CENTER", holder, "CENTER", sign * 14, 0)
    back:SetSize(sign ~= 0 and (ICON_SIZE * 0.56) or ICON_SIZE, sign ~= 0 and (ICON_SIZE * 0.56) or ICON_SIZE)
    back:SetAlpha(0)
    front, back = back, front

    local now = GetTime()
    fadeStart = now
    fadeSlide = sign ~= 0
    fadeSign = sign
    astroBoost = 2.4

    pulseStart = now
    pulseR, pulseG, pulseB = color[1], color[2], color[3]
    pulseRing:SetVertexColor(pulseR, pulseG, pulseB, 0.68)
    pulseRing:SetSize(SIZE, SIZE)
    pulseRing:Show()

    if sparkDir ~= 0 and wingHolder:IsShown() then
        sparkSign = sparkDir
        sparkStart = now
        sparkR, sparkG, sparkB = color[1], color[2], color[3]
        bridgeSpark:SetVertexColor(sparkR, sparkG, sparkB, 1)
        bridgeSpark:ClearAllPoints()
        bridgeSpark:SetPoint("CENTER", frame, "CENTER", sparkDir * SPARK_START_X, 0)
        bridgeSpark:Show()
    end
end

local function stepFade(now)
    local t = (now - fadeStart) / FADE
    if t >= 1 then
        fadeStart = nil
        fadeSlide = false
        front:ClearAllPoints()
        front:SetPoint("CENTER", holder, "CENTER", 0, 0)
        front:SetAlpha(iconAlpha)
        front:SetSize(ICON_SIZE, ICON_SIZE)
        back:ClearAllPoints()
        back:SetPoint("CENTER", holder, "CENTER", 0, 0)
        back:SetSize(ICON_SIZE, ICON_SIZE)
        back:SetAlpha(0)
        return
    end
    local inv = 1 - t
    local eased = 1 - inv * inv * inv
    front:SetAlpha(iconAlpha * eased)
    back:SetAlpha(iconAlpha * (1 - eased))

    if fadeSlide then
        local inX = fadeSign * 14 * (1 - eased)
        local outX = -fadeSign * 7 * eased
        local inScale = 0.56 + 0.44 * eased + 0.06 * math.sin(math.pi * t)
        local outScale = 1 - 0.22 * eased
        front:SetPoint("CENTER", holder, "CENTER", inX, 0)
        front:SetSize(ICON_SIZE * inScale, ICON_SIZE * inScale)
        back:SetPoint("CENTER", holder, "CENTER", outX, 0)
        back:SetSize(ICON_SIZE * outScale, ICON_SIZE * outScale)
    else
        local size = ICON_SIZE * (1 + 0.08 * math.sin(math.pi * t))
        front:SetSize(size, size)
    end
end

local function stepSpark(now)
    local t = (now - sparkStart) / SPARK_DURATION
    if t >= 1 then
        sparkStart = nil
        bridgeSpark:Hide()
        return
    end
    local eased = 1 - (1 - t) * (1 - t)
    local x = sparkSign * (SPARK_START_X + (SPARK_END_X - SPARK_START_X) * eased)
    local alpha = math.sin(math.pi * t)
    bridgeSpark:SetPoint("CENTER", frame, "CENTER", x, 0)
    bridgeSpark:SetVertexColor(sparkR, sparkG, sparkB, alpha)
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
    local alpha = 0.68 * (1 - eased) * (1 - eased)
    pulseRing:SetSize(size, size)
    pulseRing:SetVertexColor(pulseR, pulseG, pulseB, alpha)
end

local function stepVisuals(delta, now)
    local rate = math.min(delta * 10, 1)

    if math.abs(curR - tgtR) > 0.003 or math.abs(curG - tgtG) > 0.003 or math.abs(curB - tgtB) > 0.003 then
        curR = curR + (tgtR - curR) * rate
        curG = curG + (tgtG - curG) * rate
        curB = curB + (tgtB - curB) * rate
    else
        curR, curG, curB = tgtR, tgtG, tgtB
    end

    if math.abs(curNextR - tgtNextR) > 0.003 or math.abs(curNextG - tgtNextG) > 0.003 or math.abs(curNextB - tgtNextB) > 0.003 then
        curNextR = curNextR + (tgtNextR - curNextR) * rate
        curNextG = curNextG + (tgtNextG - curNextG) * rate
        curNextB = curNextB + (tgtNextB - curNextB) * rate
    else
        curNextR, curNextG, curNextB = tgtNextR, tgtNextG, tgtNextB
    end

    if math.abs(curBezelR - tgtBezelR) > 0.003 or math.abs(curBezelG - tgtBezelG) > 0.003 or math.abs(curBezelB - tgtBezelB) > 0.003 then
        curBezelR = curBezelR + (tgtBezelR - curBezelR) * rate
        curBezelG = curBezelG + (tgtBezelG - curBezelG) * rate
        curBezelB = curBezelB + (tgtBezelB - curBezelB) * rate
    else
        curBezelR, curBezelG, curBezelB = tgtBezelR, tgtBezelG, tgtBezelB
    end
    bezel:SetVertexColor(curBezelR, curBezelG, curBezelB, 1)

    -- Astrolabe rings rotate softly while active and coast to a stop when paused.
    astroSpeed = astroSpeed + (astroTargetSpeed - astroSpeed) * math.min(delta * 6, 1)
    if astroBoost > 0.01 then
        astroBoost = astroBoost * math.max(0, 1 - delta * 6)
    else
        astroBoost = 0
    end
    local totalSpeed = astroSpeed + astroBoost
    if totalSpeed > 0.002 then
        astroAngle1 = (astroAngle1 + delta * 0.28 * totalSpeed) % TWO_PI
        astroAngle2 = (astroAngle2 - delta * 0.16 * (astroSpeed + astroBoost * 0.5)) % TWO_PI
        if astro1.SetRotation then
            astro1:SetRotation(astroAngle1)
            astro2:SetRotation(astroAngle2)
        end
    end
    astro1:SetVertexColor(curR, curG, curB, 0.35 + 0.35 * math.min(astroSpeed, 1))
    astro2:SetVertexColor(curBezelR, curBezelG, curBezelB, 0.28 + 0.22 * math.min(astroSpeed, 1))

    -- Comet pointer tracks the exact leading edge of the progress ring.
    if showPointer and pointerTip.SetRotation then
        local prog = frozenProgress
        if isRotatingActive and ringEnd and currentInterval > 0 then
            local rem = ringEnd - now
            if rem < 0 then
                rem = 0
            elseif rem > currentInterval then
                rem = currentInterval
            end
            prog = rem / currentInterval
        end
        pointerTip:SetRotation(-(1 - prog) * TWO_PI)
        pointerTip:SetVertexColor(curR * 0.55 + 0.45, curG * 0.55 + 0.45, curB * 0.55 + 0.45, isRotatingActive and 0.95 or 0.45)
        pointerTip:Show()
    else
        pointerTip:Hide()
    end

    -- Conduit glow and outer aura.
    local breath = glowBreathing and (0.06 * math.sin(now * 2.4)) or 0
    local gAlpha = math.max(0, glowBaseAlpha + breath)
    if gAlpha > 0.005 then
        glow:SetVertexColor(curR, curG, curB, gAlpha)
        glow:Show()
    else
        glow:Hide()
    end

    if math.abs(bridgeAlpha - bridgeAlphaTarget) > 0.005 then
        bridgeAlpha = bridgeAlpha + (bridgeAlphaTarget - bridgeAlpha) * rate
    else
        bridgeAlpha = bridgeAlphaTarget
    end
    if bridgeAlpha > 0.005 and wingHolder:IsShown() then
        local pulse = glowBreathing and (0.08 * math.sin(now * 3.0)) or 0
        bridgeGlow:SetVertexColor(curNextR * 0.6 + curR * 0.4, curNextG * 0.6 + curG * 0.4, curNextB * 0.6 + curB * 0.4, math.max(0, bridgeAlpha + pulse))
        bridgeGlow:Show()
    else
        bridgeGlow:Hide()
    end

    local hoverTarget = isHovered and 1 or 0
    if math.abs(hoverAlpha - hoverTarget) > 0.005 then
        hoverAlpha = hoverAlpha + (hoverTarget - hoverAlpha) * rate
    else
        hoverAlpha = hoverTarget
    end
    if hoverAlpha > 0.005 then
        hoverRim:SetVertexColor(curR * 0.55 + 0.45, curG * 0.55 + 0.45, curB * 0.55 + 0.45, hoverAlpha * 0.45)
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
        pauseGlyph:SetAlpha(pauseAlpha * 0.94)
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
    currentInterval = state.interval or 2.5
    frozenProgress = state.progress or 0
    isRotatingActive = (state.mode == "rotating" and not state.reason)

    if state.mode ~= "rotating" or not ns.db.showProgress then
        cooldown:Hide()
        showPointer = false
        ringEnd = nil
        if state.mode == "fixed" or state.mode == "pinned" then
            staticRing:SetVertexColor(color[1], color[2], color[3], state.reason and 0.52 or 0.90)
            staticRing:Show()
        else
            staticRing:Hide()
        end
        return
    end
    staticRing:Hide()
    cooldown:Show()
    showPointer = true
    cooldown:SetSwipeColor(color[1], color[2], color[3], state.reason and 0.68 or 0.94)

    local finish = GetTime() + state.remaining
    if state.reason or not ringEnd or math.abs(finish - ringEnd) > 0.05 then
        cooldown:SetCooldown(finish - state.interval, state.interval)
        ringEnd = not state.reason and finish or nil
    end
end

-- Only shows the integrated status plate when the rotation is not actively running.
local function updateStatus(state)
    local key = state.reason or (state.mode ~= "rotating" and state.mode ~= "fixed" and state.mode ~= "pinned" and state.mode) or false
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

local function satelliteVisible(state)
    return state.canPin and (state.mode == "rotating" or state.mode == "pinned") and true or false
end

-- The conduit is a single texture; mirroring it keeps the same art on both
-- sides without adding files to Media/.
local function placeBridge(sign)
    if sign == bridgeSide then
        return
    end
    bridgeSide = sign
    bridgeGlow:ClearAllPoints()
    if sign < 0 then
        bridgeGlow:SetPoint("RIGHT", frame, "CENTER", -8, 0)
        bridgeGlow:SetTexCoord(1, 0, 0, 1)
    else
        bridgeGlow:SetPoint("LEFT", frame, "CENTER", 8, 0)
        bridgeGlow:SetTexCoord(0, 1, 0, 1)
    end
end

-- Each satellite always shows its own material: lit as the active tracking,
-- grey otherwise, gold when pinned. A pending pin beats softly.
local function updateSatellites(state, shown, now)
    if not shown then
        satellites.herb.button:Hide()
        satellites.ore.button:Hide()
        return
    end
    local baseAlpha = state.paused and 0.78 or 1
    for kind, sat in pairs(satellites) do
        local icon = ns.Core:GetIcon(kind)
        if icon ~= sat.texture then
            sat.texture = icon
            sat.icon:SetTexture(icon)
        end
        local active = state.current == kind
        local pinned = state.pinned == kind
        sat.icon:SetDesaturated(not active)
        sat.icon:SetAlpha(active and 1 or 0.6)
        local color = BEZEL_WAITING
        if pinned then
            color = TIP_TITLE
        elseif active then
            color = COLORS[kind] or BEZEL_ACTIVE
        end
        sat.bezel:SetVertexColor(color[1], color[2], color[3], 1)
        local alpha = baseAlpha
        if pinned and state.pending then
            sat.icon:SetAlpha(1)
            alpha = baseAlpha * (0.8 + 0.2 * math.sin(now * TWO_PI))
        end
        sat.button:SetAlpha(alpha)
        sat.button:Show()
    end
end

local function Update()
    if not ns.db then
        return nil
    end
    local now = GetTime()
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

    local shown = satelliteVisible(state)
    local bridgeSign = (shown and state.mode == "rotating" and state.next and SIDES[state.next]) or 0
    if bridgeSign ~= 0 then
        placeBridge(bridgeSign)
    end
    local nextColor = (bridgeSign ~= 0 and COLORS[state.next]) or materialColor
    tgtNextR, tgtNextG, tgtNextB = nextColor[1], nextColor[2], nextColor[3]

    if shown then
        wingHolder:SetAlpha(state.paused and 0.78 or 1)
        wingHolder:Show()
        if state.mode ~= "rotating" then
            sparkStart = nil
            bridgeSpark:Hide()
        end
    else
        sparkStart = nil
        bridgeSpark:Hide()
        wingHolder:Hide()
    end
    updateSatellites(state, shown, now)

    if state.paused then
        iconAlpha = 0.56
    elseif state.reason then
        iconAlpha = 0.78
    else
        iconAlpha = 1
    end
    front:SetDesaturated(state.paused and true or false)
    back:SetDesaturated(state.paused and true or false)
    pauseTargetAlpha = state.paused and 1 or 0

    local kind = state.current or state.next
    local slideSign = (shown and state.mode == "rotating" and SIDES[kind]) or 0
    setIcon(kind and ns.Core:GetIcon(kind) or FALLBACK_ICON, materialColor, slideSign, slideSign)
    if not fadeStart then
        front:SetAlpha(iconAlpha)
    end

    tgtR, tgtG, tgtB = accentColor[1], accentColor[2], accentColor[3]
    local bezelTarget = state.reason and BEZEL_WAITING or BEZEL_ACTIVE
    tgtBezelR, tgtBezelG, tgtBezelB = bezelTarget[1], bezelTarget[2], bezelTarget[3]

    if state.reason == "combat" then
        glowBaseAlpha = 0.25
        glowBreathing = false
        bridgeAlphaTarget = bridgeSign ~= 0 and 0.35 or 0
        astroTargetSpeed = 0
    elseif state.reason or state.mode == "idle" or state.mode == "unavailable" then
        glowBaseAlpha = 0
        glowBreathing = false
        bridgeAlphaTarget = 0
        astroTargetSpeed = 0
    elseif state.mode == "fixed" or state.mode == "pinned" then
        glowBaseAlpha = 0.18
        glowBreathing = false
        bridgeAlphaTarget = 0
        astroTargetSpeed = 0.45
    else
        glowBaseAlpha = 0.24
        glowBreathing = true
        bridgeAlphaTarget = bridgeSign ~= 0 and 0.42 or 0
        astroTargetSpeed = 1.0
    end

    if state.mode == "pinned" then
        pinLock:SetAlpha(state.pending and 0.6 or 1)
        pinLock:Show()
    else
        pinLock:Hide()
    end

    updateRing(state, accentColor)
    updateStatus(state)

    if not initialized then
        initialized = true
        curR, curG, curB = tgtR, tgtG, tgtB
        curNextR, curNextG, curNextB = tgtNextR, tgtNextG, tgtNextB
        curBezelR, curBezelG, curBezelB = tgtBezelR, tgtBezelG, tgtBezelB
        pauseAlpha = pauseTargetAlpha
        statusAlpha = statusTargetAlpha
        bridgeAlpha = bridgeAlphaTarget
        astroSpeed = astroTargetSpeed
        stepVisuals(1, now)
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

    if state.pinned then
        local pinColor = COLORS[state.pinned] or TIP_TITLE
        GameTooltip:AddLine(
            L.TOOLTIP_PINNED:format(ns.Core:GetName(state.pinned)),
            pinColor[1], pinColor[2], pinColor[3]
        )
    end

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
    elseif state.mode == "rotating" or state.mode == "fixed" or state.mode == "pinned" then
        statusColor = TIP_ACTIVE_OK
    else
        statusColor = TIP_MUTED
    end
    GameTooltip:AddLine(L.TOOLTIP_STATUS:format(statusText(state)), statusColor[1], statusColor[2], statusColor[3])

    GameTooltip:AddLine(" ")
    GameTooltip:AddLine(state.pinned and L.TOOLTIP_SATELLITE_PINNED or L.TOOLTIP_LEFT, TIP_MUTED[1], TIP_MUTED[2], TIP_MUTED[3])
    if ns.CAN_PIN and satelliteVisible(state) then
        GameTooltip:AddLine(L.TOOLTIP_SATELLITE, TIP_MUTED[1], TIP_MUTED[2], TIP_MUTED[3])
    end
    GameTooltip:AddLine(L.TOOLTIP_RIGHT, TIP_MUTED[1], TIP_MUTED[2], TIP_MUTED[3])
    if state.mode == "rotating" then
        GameTooltip:AddLine(L.TOOLTIP_WHEEL, TIP_MUTED[1], TIP_MUTED[2], TIP_MUTED[3])
    end
    local lockColor = ns.db.locked and TIP_LOCKED or TIP_DRAG
    GameTooltip:AddLine(ns.db.locked and L.TOOLTIP_LOCKED or L.TOOLTIP_DRAG, lockColor[1], lockColor[2], lockColor[3])
    GameTooltip:Show()
end

-- Built in parts: Lua 5.1 allows at most 60 upvalues per function.

-- Both satellites share the drag and wheel behaviour of the main lens.
local function startDrag()
    if not ns.db.locked then
        frame:StartMoving()
    end
end

local function stopDrag()
    frame:StopMovingOrSizing()
    dragStoppedAt = GetTime()
    local point, _, relativePoint, x, y = frame:GetPoint()
    if point then
        ns.db.point = { point, "UIParent", relativePoint, x, y }
    end
end

local function wheelSwitch(_, delta)
    if delta > 0 then
        ns.Core:SwitchNow(false)
    elseif delta < 0 then
        ns.Core:SwitchNow(true)
    end
end

-- One clickable material satellite. Its button is a child of the main frame so
-- that clicks, drags and the wheel behave like the big lens.
local function buildSatellite(kind, sign)
    local sat = { kind = kind }

    local button = CreateFrame("Button", nil, frame)
    button:SetSize(NEXT_HOLDER_SIZE, NEXT_HOLDER_SIZE)
    button:SetPoint("CENTER", frame, "CENTER", sign * NEXT_OFFSET_X, 0)
    button:SetFrameLevel(frame:GetFrameLevel() + 1)
    button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    button:RegisterForDrag("LeftButton")
    button:EnableMouse(ns.CAN_PIN)
    button:EnableMouseWheel(ns.CAN_PIN)
    sat.button = button

    createTex(button, "BACKGROUND", 3, TEX_CIRCLE, NEXT_HOLDER_SIZE - 4, NEXT_HOLDER_SIZE - 4, 0.04, 0.05, 0.06, 0.98)

    sat.texture = ns.Core:GetIcon(kind)
    sat.icon = createRoundIcon(button, NEXT_ICON_SIZE)
    sat.icon:SetTexture(sat.texture)
    createTex(button, "ARTWORK", 2, TEX_OVERLAY, NEXT_ICON_SIZE, NEXT_ICON_SIZE)
    sat.bezel = createTex(button, "OVERLAY", 1, TEX_NEXT_BEZEL, NEXT_HOLDER_SIZE, NEXT_HOLDER_SIZE, BEZEL_WAITING[1], BEZEL_WAITING[2], BEZEL_WAITING[3], 1)

    button:SetHighlightTexture(TEX_GLOW)
    local highlight = button:GetHighlightTexture()
    highlight:SetAllPoints()
    highlight:SetAlpha(0.3)

    button:SetScript("OnClick", function(_, mouseButton)
        -- Releasing a drag also fires a click; it must not pin or unpin.
        if GetTime() - dragStoppedAt < DRAG_GRACE then
            return
        end
        if mouseButton == "LeftButton" then
            ns.Core:TogglePin(kind)
        elseif mouseButton == "RightButton" and ns.OpenOptions then
            ns.OpenOptions()
        end
    end)
    button:SetScript("OnDragStart", startDrag)
    button:SetScript("OnDragStop", stopDrag)
    button:SetScript("OnMouseWheel", wheelSwitch)

    button:SetScript("OnEnter", function()
        local name = ns.Core:GetName(kind)
        local color = COLORS[kind] or TIP_MUTED
        GameTooltip:SetOwner(button, sign < 0 and "ANCHOR_RIGHT" or "ANCHOR_LEFT")
        GameTooltip:SetText(name, color[1], color[2], color[3])
        if ns.Core:GetState().pinned == kind then
            GameTooltip:AddLine(L.TOOLTIP_SATELLITE_PINNED, 1, 1, 1)
        else
            GameTooltip:AddLine(L.TOOLTIP_SATELLITE_FIX:format(name), 1, 1, 1)
        end
        GameTooltip:Show()
    end)
    button:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    return sat
end

-- Symmetric relay wings: herbs on the left, minerals on the right.
local function buildWing()
    wingHolder = CreateFrame("Frame", nil, frame)
    wingHolder:SetAllPoints()
    wingHolder:SetFrameLevel(frame:GetFrameLevel())
    wingHolder:Hide()

    for i = 1, 2 do
        local sign = i == 1 and -1 or 1

        local wingShadow = createTex(wingHolder, "BACKGROUND", 0, TEX_SHADOW, NEXT_HOLDER_SIZE + 10, NEXT_HOLDER_SIZE + 10, 0, 0, 0, 0.58)
        wingShadow:ClearAllPoints()
        wingShadow:SetPoint("CENTER", frame, "CENTER", sign * NEXT_OFFSET_X, -2)

        local wingChassis = createTex(wingHolder, "BACKGROUND", 2, TEX_WING, WING_W, WING_H)
        wingChassis:ClearAllPoints()
        if sign < 0 then
            wingChassis:SetPoint("RIGHT", frame, "CENTER", -8, 0)
            wingChassis:SetTexCoord(1, 0, 0, 1)
        else
            wingChassis:SetPoint("LEFT", frame, "CENTER", 8, 0)
        end
    end

    bridgeGlow = createTex(wingHolder, "BORDER", 0, TEX_BRIDGE_GLOW, WING_W, WING_H, NEUTRAL[1], NEUTRAL[2], NEUTRAL[3], 0)
    bridgeGlow:ClearAllPoints()
    bridgeGlow:SetPoint("LEFT", frame, "CENTER", 8, 0)
    bridgeGlow:SetBlendMode("ADD")
    bridgeGlow:Hide()

    bridgeSpark = createTex(wingHolder, "OVERLAY", 2, TEX_SPARK, SPARK_SIZE, SPARK_SIZE, 1, 1, 1, 0)
    bridgeSpark:SetBlendMode("ADD")
    bridgeSpark:Hide()

    satellites = {
        herb = buildSatellite("herb", -1),
        ore = buildSatellite("ore", 1),
    }
end

-- Main astrolabe layers.
local function buildMain()
    createTex(frame, "BACKGROUND", 3, TEX_DIAL, SIZE, SIZE)
    staticRing = createTex(frame, "BORDER", 1, TEX_RING, SIZE, SIZE, NEUTRAL[1], NEUTRAL[2], NEUTRAL[3], 0.9)
    staticRing:Hide()

    cooldown = CreateFrame("Cooldown", nil, frame, "CooldownFrameTemplate")
    cooldown.veinAndBloomOwn = true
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
    createTex(holder, "BACKGROUND", 0, TEX_CIRCLE, INNER_SIZE, INNER_SIZE, 0.04, 0.05, 0.06, 1)
    front = createRoundIcon(holder, ICON_SIZE)
    back = createRoundIcon(holder, ICON_SIZE)
    back:SetAlpha(0)
    createTex(holder, "ARTWORK", 2, TEX_OVERLAY, ICON_SIZE, ICON_SIZE)

    astro1 = createTex(holder, "OVERLAY", 0, TEX_ASTRO1, ASTRO1_SIZE, ASTRO1_SIZE, NEUTRAL[1], NEUTRAL[2], NEUTRAL[3], 0.65)
    astro2 = createTex(holder, "OVERLAY", 0, TEX_ASTRO2, ASTRO2_SIZE, ASTRO2_SIZE, BEZEL_ACTIVE[1], BEZEL_ACTIVE[2], BEZEL_ACTIVE[3], 0.45)
    bezel = createTex(holder, "OVERLAY", 1, TEX_BEZEL, SIZE, SIZE, BEZEL_ACTIVE[1], BEZEL_ACTIVE[2], BEZEL_ACTIVE[3], 1)

    pointerTip = createTex(holder, "OVERLAY", 2, TEX_POINTER, POINTER_SIZE, POINTER_SIZE, 1, 1, 1, 0.95)
    pointerTip:SetBlendMode("ADD")
    pointerTip:Hide()

    hoverRim = createTex(holder, "OVERLAY", 2, TEX_GLOW, SIZE + 6, SIZE + 6, 1, 1, 1, 0)
    hoverRim:SetBlendMode("ADD")
    hoverRim:Hide()

    pauseGlyph = createTex(holder, "OVERLAY", 3, TEX_PAUSE, PAUSE_SIZE, PAUSE_SIZE)
    pauseGlyph:Hide()

    pinLock = createTex(holder, "OVERLAY", 3, "Interface\\Buttons\\LockButton-Locked-Up", LOCK_SIZE, LOCK_SIZE)
    pinLock:ClearAllPoints()
    pinLock:SetPoint("BOTTOMRIGHT", holder, "BOTTOMRIGHT", -2, 2)
    pinLock:Hide()
end

-- Integrated status plate below the instrument.
local function buildStatus()
    statusHolder = CreateFrame("Frame", nil, frame)
    statusHolder:SetHeight(PILL_HEIGHT)
    statusHolder:SetWidth(PILL_MIN_WIDTH)
    statusHolder:SetPoint("TOP", frame, "BOTTOM", 0, -7)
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
end

local function setScripts()
    frame:SetScript("OnClick", function(_, button)
        -- Releasing a drag also fires a click; it must not toggle the pause.
        if GetTime() - dragStoppedAt < DRAG_GRACE then
            return
        end
        if button == "LeftButton" then
            ns.Core:MainClick()
        elseif button == "RightButton" and ns.OpenOptions then
            ns.OpenOptions()
        end
    end)

    frame:SetScript("OnMouseWheel", wheelSwitch)
    frame:SetScript("OnDragStart", startDrag)
    frame:SetScript("OnDragStop", stopDrag)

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
        if sparkStart then
            stepSpark(now)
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
end

local function Build()
    frame = CreateFrame("Button", nil, UIParent)
    frame:SetSize(SIZE, SIZE)
    frame:SetMovable(true)
    frame:SetClampedToScreen(true)
    frame:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    frame:RegisterForDrag("LeftButton")
    frame:EnableMouseWheel(true)
    frame:SetHitRectInsets(0, 0, 0, 0)

    local shadow = createTex(frame, "BACKGROUND", 0, TEX_SHADOW, SHADOW_SIZE, SHADOW_SIZE, 0, 0, 0, 0.72)
    shadow:ClearAllPoints()
    shadow:SetPoint("CENTER", 0, -3)

    glow = createTex(frame, "BACKGROUND", 1, TEX_GLOW, GLOW_SIZE, GLOW_SIZE, NEUTRAL[1], NEUTRAL[2], NEUTRAL[3], 0)
    glow:SetBlendMode("ADD")
    glow:Hide()

    pulseRing = createTex(frame, "BACKGROUND", 2, TEX_RING, SIZE, SIZE, NEUTRAL[1], NEUTRAL[2], NEUTRAL[3], 0)
    pulseRing:SetBlendMode("ADD")
    pulseRing:Hide()

    buildWing()
    buildMain()
    buildStatus()
    setScripts()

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
