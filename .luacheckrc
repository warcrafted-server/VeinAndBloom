std = "lua51"
max_line_length = false
-- Methods declared with ":" do not always use the implicit self.
self = false

globals = {
    "VeinAndBloomDB",
    "VeinAndBloom_OnCompartmentClick",
    "SLASH_VEINANDBLOOM1",
    "SLASH_VEINANDBLOOM2",
    "SlashCmdList",
}

read_globals = {
    "C_ChatInfo", "Enum", "GetNumGroupMembers", "IsInGroup", "IsInGuild", "IsInInstance", "IsInRaid", "time", -- Updates.lua
    "C_Minimap", "C_Timer", "GetNumTrackingTypes", "GetTrackingInfo", "SetTracking",
    "CreateFrame", "UIParent", "Minimap", "GameTooltip", "DEFAULT_CHAT_FRAME",
    "GetTime", "GetCursorPosition", "GetLocale", "GetSpellTexture", "InCombatLockdown", "UnitAffectingCombat",
    "UnitIsDeadOrGhost", "UnitOnTaxi", "UnitCanAttack", "UnitReaction", "GetUnitSpeed", "IsMounted", "C_NamePlate", "IsResting", "UnitCastingInfo", "UnitChannelInfo", "IsStealthed",
    "issecretvalue", "MuteSoundFile", "UnmuteSoundFile", "hooksecurefunc", "wipe", "strtrim", "strsplit", "strlower",
    "Settings", "CreateSettingsListSectionHeaderInitializer", "CreateSettingsButtonInitializer", "MinimalSliderWithSteppersMixin",
    "MenuUtil", "Uniframe", "C_AddOns", "C_Spell", "IsControlKeyDown", "IsMetaKeyDown",
    "GameFontNormalLarge", "GameFontHighlight", "GameFontHighlightSmall", "GameFontNormal",
    "BackdropTemplateMixin", "PlaySound", "SOUNDKIT",
}

exclude_files = {
    ".agentrelay/",
    ".agents/",
}
