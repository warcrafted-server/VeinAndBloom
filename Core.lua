local addonName, ns = ...
local L = ns.L

local Core = {}
ns.Core = Core

-- Spell IDs are the same in every client language, so tracking is matched by
-- ID and never by name.
ns.SPELLS = {
    herb = 2383,
    ore = 2580,
    treasure = 2481,
}
-- Fixing one material (0.4.0) is finished but not released yet: while false, nothing in the interface offers it.
ns.CAN_PIN = false

ns.KIND_ORDER = { "herb", "ore", "treasure" }

ns.INTERVAL_MIN = 1.5
ns.INTERVAL_MAX = 30
ns.SCALE_MIN = 0.5
ns.SCALE_MAX = 2

-- Centre of the screen, above the action bars: below the minimap it was
-- easily covered by quest trackers.
ns.DEFAULT_POINT = { "CENTER", "UIParent", "CENTER", 0, -160 }

ns.defaults = {
    interval = 5,
    paused = false,
    includeTreasure = false,
    pauseStealth = true,
    pauseMinimap = true,
    pauseHostile = true,
    pauseStill = true,
    pauseResting = true,
    showHUD = true,
    locked = false,
    showProgress = true,
    scale = 1,
    chat = true,
    point = nil,
    showMinimapButton = true,
    minimapAngle = 225,
}

local TICK = 0.1
-- Retry delay when a switch did not take (global cooldown, server lag).
local RETRY = 1

local tracking = {} -- kind -> { index, active, name, texture }
local rotation = {} -- kinds in rotation order
local apiMissing = false
local looting = false
local nextAt = 0
local frozen -- remaining seconds kept while the rotation waits
local lastReason
local listeners = {}
local readyCallbacks = {}

local function clean(value)
    if issecretvalue and issecretvalue(value) then
        return nil
    end
    return value
end

function ns.Print(message, isError)
    if not isError and ns.db and not ns.db.chat then
        return
    end
    DEFAULT_CHAT_FRAME:AddMessage("|cff7fd8a6" .. L.ADDON_NAME .. "|r: " .. message)
end

function ns.OnChange(callback)
    listeners[#listeners + 1] = callback
end

function ns.OnReady(callback)
    readyCallbacks[#readyCallbacks + 1] = callback
end

local function notify()
    for i = 1, #listeners do
        listeners[i]()
    end
end

-- Tracking API -----------------------------------------------------------

local api = {}

local function resolveApi()
    if C_Minimap and C_Minimap.GetNumTrackingTypes and C_Minimap.GetTrackingInfo and C_Minimap.SetTracking then
        api.count, api.info, api.set = C_Minimap.GetNumTrackingTypes, C_Minimap.GetTrackingInfo, C_Minimap.SetTracking
    elseif GetNumTrackingTypes and GetTrackingInfo and SetTracking then
        api.count, api.info, api.set = GetNumTrackingTypes, GetTrackingInfo, SetTracking
    end
    return api.count ~= nil
end

-- Some builds return a table, others the classic list
-- (name, texture, active, category, nested, spellID).
local function readInfo(index)
    local ok, a, b, c, _, _, f = pcall(api.info, index)
    if not ok then
        return nil
    end
    if type(a) == "table" then
        return clean(a.name), clean(a.texture), clean(a.active), clean(a.spellID)
    end
    return clean(a), clean(b), clean(c), clean(f)
end

local function kindOf(spellID)
    for kind, id in pairs(ns.SPELLS) do
        if id == spellID then
            return kind
        end
    end
end

function Core:Scan()
    wipe(tracking)
    if apiMissing then
        return
    end
    local ok, count = pcall(api.count)
    count = ok and clean(count) or 0
    for index = 1, count do
        local name, texture, active, spellID = readInfo(index)
        local kind = spellID and kindOf(spellID)
        if kind then
            tracking[kind] = { index = index, active = active and true or false, name = name, texture = texture }
        end
    end

    wipe(rotation)
    for _, kind in ipairs(ns.KIND_ORDER) do
        if tracking[kind] and (kind ~= "treasure" or ns.db.includeTreasure) then
            rotation[#rotation + 1] = kind
        end
    end
end

local function setActive(kind, on)
    local info = tracking[kind]
    if not info then
        return false
    end
    return pcall(api.set, info.index, on)
end

-- Rotation state ---------------------------------------------------------

local function currentKind()
    for _, kind in ipairs(rotation) do
        if tracking[kind].active then
            return kind
        end
    end
end

local function nextKind()
    local count = #rotation
    if count < 2 then
        return rotation[1]
    end
    local current = currentKind()
    for i, kind in ipairs(rotation) do
        if kind == current then
            return rotation[i % count + 1]
        end
    end
    return rotation[1]
end

-- The blocks that also stop an explicit switch (the ones the client enforces).
local function hardBlockedReason()
    if InCombatLockdown() or UnitAffectingCombat("player") then
        return "combat"
    end
    if UnitIsDeadOrGhost("player") then
        return "dead"
    end
    if UnitOnTaxi("player") then
        return "taxi"
    end
    if looting then
        return "looting"
    end
    if clean(UnitCastingInfo("player")) or clean(UnitChannelInfo("player")) then
        return "casting"
    end
end

local function isEnemy(unit)
    return clean(UnitCanAttack("player", unit)) and not clean(UnitIsDeadOrGhost(unit))
end

-- An enemy the player may be about to attack. Neutral creatures only count
-- when aimed at, and riding past aggressive ones does not count either:
-- otherwise the rotation would hardly ever run in the wild.
local function enemyNear()
    if isEnemy("target") or isEnemy("mouseover") or isEnemy("softenemy") then
        return true
    end
    if IsMounted() or not (C_NamePlate and C_NamePlate.GetNamePlates) then
        return false
    end
    for _, plate in ipairs(C_NamePlate.GetNamePlates()) do
        local unit = plate.namePlateUnitToken
        if unit and (clean(UnitReaction(unit, "player")) or 5) <= 3 and isEnemy(unit) then
            return true
        end
    end
    return false
end

-- First reason found wins; nil means the rotation may run.
local function blockedReason()
    if ns.db.paused then
        return "manual"
    end
    local hard = hardBlockedReason()
    if hard then
        return hard
    end
    if ns.db.pauseStealth and IsStealthed() then
        return "stealth"
    end
    -- Every switch triggers the global cooldown, so it waits while a fight is
    -- likely or where there are no nodes.
    if ns.db.pauseHostile and enemyNear() then
        return "hostile"
    end
    if ns.db.pauseResting and IsResting() then
        return "resting"
    end
    if ns.db.pauseMinimap and Minimap and Minimap:IsMouseOver() then
        return "minimap"
    end
    if ns.db.pauseStill and (clean(GetUnitSpeed("player")) or 1) <= 0 then
        return "still"
    end
end

-- Side effects of a switch -------------------------------------------------

-- Every switch plays this click (the one other tracking switchers mute) and
-- starts the global cooldown. Only this file is muted, and only briefly.
local SWITCH_SOUND = 567407
local MUTE_TIME = 1.5
-- The global cooldown the switch triggers may arrive late from the server.
local GCD_MAX = 1.5
local GCD_WINDOW = 1

local lastSwitch = 0
local muteGeneration = 0

local function unmute(generation)
    if generation == muteGeneration and UnmuteSoundFile then
        UnmuteSoundFile(SWITCH_SOUND)
    end
end

local function quietSwitch()
    lastSwitch = GetTime()
    if not (MuteSoundFile and C_Timer) then
        return
    end
    muteGeneration = muteGeneration + 1
    local generation = muteGeneration
    MuteSoundFile(SWITCH_SOUND)
    C_Timer.After(MUTE_TIME, function()
        unmute(generation)
    end)
end

-- The global cooldown of a switch is real, but drawing it on every action
-- button looks like the bars reload. Its swipe is cleared right after it is
-- set; the widget's own ring is marked with veinAndBloomOwn and left alone.
local function hideSwitchCooldown(self, start, duration)
    if GetTime() - lastSwitch > GCD_WINDOW + GCD_MAX or self:IsForbidden() then
        return
    end
    -- In combat the client hands secret values to SetCooldown; comparing them
    -- raises an error, and the switch never happens in combat anyway.
    if InCombatLockdown() or not start or not duration then
        return
    end
    if issecretvalue and (issecretvalue(start) or issecretvalue(duration)) then
        return
    end
    if self.veinAndBloomOwn then
        return
    end
    if duration <= 0 or duration > GCD_MAX then
        return
    end
    if start < lastSwitch - 0.1 or start > lastSwitch + GCD_WINDOW then
        return
    end
    if self.Clear then
        self:Clear()
    end
end

local function hookCooldowns()
    local probe = CreateFrame("Cooldown")
    local methods = probe and getmetatable(probe)
    methods = methods and methods.__index
    if type(methods) == "table" and methods.SetCooldown and hooksecurefunc then
        hooksecurefunc(methods, "SetCooldown", hideSwitchCooldown)
    end
end

-- Turns on one tracking and turns off the other gathering ones, for clients
-- that allow several active at once.
local function activate(kind)
    quietSwitch()
    if not setActive(kind, true) then
        return false
    end
    for _, other in ipairs(rotation) do
        if other ~= kind and tracking[other].active then
            setActive(other, false)
        end
    end
    return true
end

local function step()
    local now = GetTime()
    local reason = blockedReason()
    if reason ~= lastReason then
        lastReason = reason
        notify()
    end

    if reason then
        if not frozen then
            frozen = math.max(nextAt - now, 0)
        end
        return
    end

    -- A pinned material has no timer: it just has to stay on.
    local pin = ns.db.pinned
    if pin then
        frozen = nil
        local info = tracking[pin]
        if info and not info.active and now >= nextAt then
            if not activate(pin) then
                nextAt = now + RETRY
            end
        end
        return
    end

    if frozen then
        nextAt = now + frozen
        frozen = nil
    end
    if now < nextAt then
        return
    end

    local target
    if #rotation == 1 then
        if not tracking[rotation[1]].active then
            target = rotation[1]
        end
    else
        target = nextKind()
    end

    if target and not activate(target) then
        nextAt = now + RETRY
        return
    end
    nextAt = now + ns.db.interval
end

local ticker = CreateFrame("Frame")
ticker:Hide()
local elapsed = 0
ticker:SetScript("OnUpdate", function(_, delta)
    elapsed = elapsed + delta
    if elapsed < TICK then
        return
    end
    elapsed = 0
    step()
end)

-- The frame only runs while there is something to track.
local function updateTicker()
    if #rotation > 0 then
        if not ticker:IsShown() then
            -- A pin has to be applied as soon as possible, not after a full interval.
            nextAt = ns.db.pinned and 0 or GetTime() + ns.db.interval
            frozen = nil
            ticker:Show()
        end
    else
        ticker:Hide()
    end
end

local announced
local function announce()
    local key = #rotation .. ":" .. (rotation[1] or "")
    if key == announced then
        return
    end
    announced = key
    if #rotation == 0 then
        ns.Print(L.MSG_NO_PROFESSION)
    elseif #rotation == 1 then
        ns.Print(L.MSG_SINGLE:format(Core:GetName(rotation[1])))
    end
end

-- A tracking switch made by hand while a material is pinned: follow it to the
-- other material, or let go and pause if the player chose something else.
-- Our own switches happen within the guard window and are skipped, and so is
-- an update that leaves the active tracking as it was (a pending pin waits for
-- the end of a fight with the other material still on).
local function checkPinned(before)
    if not ns.db.pinned or GetTime() - lastSwitch <= 1 then
        return
    end
    local current = currentKind()
    if current == ns.db.pinned or current == before then
        return
    end
    if (current == "herb" or current == "ore") and tracking.herb and tracking.ore then
        ns.db.pinned = current
        ns.Print(L.MSG_PINNED:format(Core:GetName(current)))
    else
        ns.db.pinned = nil
        ns.db.paused = true
        ns.Print(L.MSG_PIN_RELEASED)
    end
    notify()
end

function Core:Refresh(trackingChanged)
    if apiMissing then
        return
    end
    local before = currentKind()
    self:Scan()
    -- The pinned material can disappear when a profession is unlearned.
    if ns.db.pinned and not (tracking.herb and tracking.ore) then
        ns.db.pinned = nil
    end
    if trackingChanged then
        checkPinned(before)
    end
    updateTicker()
    announce()
    notify()
end

-- Public API for UI.lua and Config.lua -----------------------------------

function Core:GetName(kind)
    local info = tracking[kind]
    if info and info.name then
        return info.name
    end
    return L["KIND_" .. kind:upper()]
end

function Core:GetIcon(kind)
    local info = tracking[kind]
    if info and info.texture then
        return info.texture
    end
    -- Forever has no global GetSpellTexture; the satellites ask for their icon
    -- before the first scan, so the fallback has to work without tracking data.
    local getTexture = (C_Spell and C_Spell.GetSpellTexture) or GetSpellTexture
    local texture = getTexture and getTexture(ns.SPELLS[kind])
    return clean(texture) or 134400
end

--[[ Snapshot for the widget:
  mode      "idle" | "fixed" | "rotating" | "pinned" | "unavailable"
  current   kind or nil      next      kind or nil (rotating only)
  pinned    kind or nil      pending   the pinned material is not active yet
  canPin    both herb and ore tracking are known
  paused    manual pause     reason    nil or "manual", "combat", "dead",
                                       "taxi", "looting", "casting",
                                       "stealth", "hostile", "resting",
                                       "minimap", "still"
  remaining seconds to the next switch     progress 0..1 (1 = just switched)
  interval  configured seconds
  In "pinned" mode there is no next switch: remaining and progress are 0 and
  reason is only filled while the pinned material still waits to be activated.
  The same table is reused on every call (the widget reads it each frame):
  read it at once and never keep a reference. ]]
local state = {}
function Core:GetState()
    state.current = currentKind()
    state.pinned = ns.db.pinned
    state.canPin = (tracking.herb and tracking.ore) and true or false
    state.pending = (state.pinned and not (tracking[state.pinned] and tracking[state.pinned].active)) or false
    state.next = nil
    state.paused = ns.db.paused
    state.reason = lastReason
    state.interval = ns.db.interval
    state.remaining = 0
    state.progress = 0
    if apiMissing then
        state.mode = "unavailable"
    elseif #rotation == 0 then
        state.mode = "idle"
    elseif state.pinned and state.canPin then
        state.mode = "pinned"
        if not state.pending then
            state.reason = nil
        end
    elseif #rotation == 1 then
        state.mode = "fixed"
    else
        state.mode = "rotating"
        state.next = nextKind()
        local remaining = frozen or math.max(nextAt - GetTime(), 0)
        state.remaining = remaining
        state.progress = math.min(remaining / ns.db.interval, 1)
    end
    return state
end

function Core:GetReasonText(reason)
    return reason and L["REASON_" .. reason:upper()] or nil
end

function Core:SetPaused(paused)
    paused = paused and true or false
    if ns.db.paused == paused then
        return
    end
    ns.db.paused = paused
    ns.Print(paused and L.MSG_PAUSED or L.MSG_RESUMED)
    notify()
end

function Core:TogglePause()
    self:SetPaused(not ns.db.paused)
end

-- Pins one material: the rotation stops and only that tracking stays on. The
-- explicit call ignores the soft pauses; a hard block leaves it for step().
function Core:SetPinned(kind)
    if not kind then
        ns.db.pinned = nil
        ns.db.paused = false
        nextAt = GetTime() + ns.db.interval
        frozen = nil
        ns.Print(L.MSG_UNPINNED)
        notify()
        return
    end
    if not ns.CAN_PIN or (kind ~= "herb" and kind ~= "ore") or not (tracking.herb and tracking.ore) then
        ns.Print(L.MSG_PIN_INVALID, true)
        return
    end
    ns.db.paused = false
    ns.db.pinned = kind
    nextAt = 0
    frozen = nil
    ns.Print(L.MSG_PINNED:format(self:GetName(kind)))
    if not tracking[kind].active and not hardBlockedReason() then
        activate(kind)
    end
    notify()
end

function Core:TogglePin(kind)
    if kind == ns.db.pinned then
        self:SetPinned(nil)
    else
        self:SetPinned(kind)
    end
end

-- Left-click on the widget: releasing the pinned material comes first, so the
-- rotation resumes instead of pausing.
function Core:MainClick()
    if ns.db.pinned then
        self:SetPinned(nil)
    else
        self:TogglePause()
    end
end

-- Manual switch from the mouse wheel. Ignores the timer and the manual
-- pause, but never acts in combat.
function Core:SwitchNow(backwards)
    if InCombatLockdown() then
        ns.Print(L.MSG_COMBAT, true)
        return
    end
    local pin = ns.db.pinned
    if pin then
        self:SetPinned(pin == "herb" and "ore" or "herb")
        return
    end
    if #rotation < 2 then
        return
    end
    local target
    if backwards then
        local current = currentKind()
        for i, kind in ipairs(rotation) do
            if kind == current then
                target = rotation[(i - 2) % #rotation + 1]
            end
        end
    end
    if activate(target or nextKind()) then
        nextAt = GetTime() + ns.db.interval
        if frozen then
            frozen = ns.db.interval
        end
    end
end

-- Returns the clamped interval, or nil when the value is not a number.
function Core:SetInterval(seconds)
    seconds = tonumber(seconds)
    if not seconds then
        return nil
    end
    seconds = math.min(math.max(seconds, ns.INTERVAL_MIN), ns.INTERVAL_MAX)
    seconds = math.floor(seconds * 10 + 0.5) / 10
    ns.db.interval = seconds
    if nextAt > GetTime() + seconds then
        nextAt = GetTime() + seconds
    end
    notify()
    return seconds
end

-- Events -----------------------------------------------------------------

local function initDB()
    VeinAndBloomDB = VeinAndBloomDB or {}
    for key, value in pairs(ns.defaults) do
        if VeinAndBloomDB[key] == nil then
            VeinAndBloomDB[key] = value
        end
    end
    ns.db = VeinAndBloomDB
    ns.db.interval = math.min(math.max(tonumber(ns.db.interval) or ns.defaults.interval, ns.INTERVAL_MIN), ns.INTERVAL_MAX)
    if not ns.CAN_PIN or (ns.db.pinned ~= "herb" and ns.db.pinned ~= "ore") then
        ns.db.pinned = nil
    end
end

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_LOGIN")
events:SetScript("OnEvent", function(self, event, arg1)
    if event == "ADDON_LOADED" then
        if arg1 == addonName then
            initDB()
            self:UnregisterEvent("ADDON_LOADED")
        end
    elseif event == "PLAYER_LOGIN" then
        apiMissing = not resolveApi()
        -- A /reload in the middle of a switch could leave the click muted.
        if UnmuteSoundFile then
            UnmuteSoundFile(SWITCH_SOUND)
        end
        hookCooldowns()
        for i = 1, #readyCallbacks do
            readyCallbacks[i]()
        end
        if apiMissing then
            ns.Print(L.MSG_API_MISSING, true)
            notify()
            return
        end
        self:RegisterEvent("MINIMAP_UPDATE_TRACKING")
        self:RegisterEvent("SPELLS_CHANGED")
        self:RegisterEvent("SKILL_LINES_CHANGED")
        self:RegisterEvent("LOOT_OPENED")
        self:RegisterEvent("LOOT_CLOSED")
        Core:Refresh()
    elseif event == "LOOT_OPENED" then
        looting = true
    elseif event == "LOOT_CLOSED" then
        looting = false
    else
        Core:Refresh(event == "MINIMAP_UPDATE_TRACKING")
    end
end)
