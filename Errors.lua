local addonName, ns = ...
local L = ns.L

-- Keeps the Lua errors raised by this addon so they can be read later, in
-- game with /vb errors or in the SavedVariables file. Errors from other
-- addons pass through untouched.

local MAX_ENTRIES = 30
local MAX_STACK = 1200
local SHOWN = 5

local pending = {} -- errors raised before the SavedVariables are loaded
local warned = false

local function store()
    return VeinAndBloomErrors or pending
end

local function record(message)
    local stack = debugstack and debugstack(3) or ""
    if not (message:find("VeinAndBloom", 1, true) or stack:find("VeinAndBloom", 1, true)) then
        return
    end
    local list = store()
    local now = date and date("%Y-%m-%d %H:%M:%S") or ""
    for i = 1, #list do
        local entry = list[i]
        if entry.message == message then
            entry.count = entry.count + 1
            entry.last = now
            return
        end
    end
    if #list >= MAX_ENTRIES then
        table.remove(list, 1)
    end
    list[#list + 1] = {
        message = message,
        stack = stack:sub(1, MAX_STACK),
        count = 1,
        first = now,
        last = now,
    }
    if not warned and ns.Print then
        warned = true
        ns.Print(L.ERRORS_CAUGHT, true)
    end
end

local previous = geterrorhandler()
seterrorhandler(function(message, ...)
    -- The recorder must never break the error chain of the game or of other
    -- addons, so its own failures are swallowed.
    pcall(record, tostring(message))
    return previous(message, ...)
end)

local loader = CreateFrame("Frame")
loader:RegisterEvent("ADDON_LOADED")
loader:SetScript("OnEvent", function(self, _, name)
    if name ~= addonName then
        return
    end
    self:UnregisterEvent("ADDON_LOADED")
    VeinAndBloomErrors = VeinAndBloomErrors or {}
    for i = 1, #pending do
        VeinAndBloomErrors[#VeinAndBloomErrors + 1] = pending[i]
    end
    pending = nil
end)

ns.Errors = {}

function ns.Errors.Show()
    local list = store()
    if #list == 0 then
        ns.Print(L.ERRORS_NONE, true)
        return
    end
    ns.Print(L.ERRORS_COUNT:format(#list), true)
    for i = math.max(1, #list - SHOWN + 1), #list do
        local entry = list[i]
        ns.Print(("|cffff6060x%d|r %s %s"):format(entry.count, entry.last, entry.message), true)
    end
end

function ns.Errors.Clear()
    if VeinAndBloomErrors then
        wipe(VeinAndBloomErrors)
    else
        wipe(pending)
    end
    warned = false
    ns.Print(L.ERRORS_CLEARED, true)
end
