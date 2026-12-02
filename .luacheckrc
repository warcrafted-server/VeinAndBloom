std = "lua51"
max_line_length = false
-- WoW callbacks and methods often ignore arguments or the implicit self.
self = false
unused_args = false

globals = {
    "VeinAndBloomDB",
    "SLASH_VEINANDBLOOM1",
    "SLASH_VEINANDBLOOM2",
    "SlashCmdList",
}

read_globals = {
    "C_Minimap", "C_Timer", "GetNumTrackingTypes", "GetTrackingInfo", "SetTracking",
    "CreateFrame", "UIParent", "Minimap", "GameTooltip", "DEFAULT_CHAT_FRAME",
    "GetTime", "GetLocale", "GetSpellTexture", "InCombatLockdown", "UnitAffectingCombat",
    "UnitIsDeadOrGhost", "UnitOnTaxi", "UnitCastingInfo", "UnitChannelInfo", "IsStealthed",
    "issecretvalue", "wipe", "strtrim", "strsplit", "strlower",
    "Settings", "SettingsPanel", "InterfaceOptions_AddCategory", "InterfaceOptionsFrame_OpenToCategory",
    "GameFontNormalLarge", "GameFontHighlight", "GameFontHighlightSmall", "GameFontNormal",
    "BackdropTemplateMixin", "PlaySound", "SOUNDKIT",
}

exclude_files = {
    ".agentrelay/",
    ".agents/",
}
