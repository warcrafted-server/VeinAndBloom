local _, ns = ...
if GetLocale() ~= "deDE" then
    return
end
local L = ns.L

L.ADDON_NAME = "VeinAndBloom"

-- Tracking names, used only when the client does not report its own name.
L.KIND_HERB = "Kräuter finden"
L.KIND_ORE = "Mineralien finden"
L.KIND_TREASURE = "Schätze finden"

-- Widget states.
L.STATE_ROTATING = "Wechselt"
L.STATE_PAUSED = "Pausiert"
L.STATE_FIXED = "Feste Anzeige"
L.STATE_IDLE = "Kein Sammelberuf"

-- Why the rotation is waiting.
L.REASON_MANUAL = "Manuell pausiert"
L.REASON_COMBAT = "Im Kampf"
L.REASON_DEAD = "Tot"
L.REASON_CASTING = "Wirkt einen Zauber"
L.REASON_STEALTH = "Getarnt"
L.REASON_HOSTILE = "Feindliches Ziel"
L.REASON_RESTING = "Erholt"
L.REASON_LOOTING = "Plündert"
L.REASON_TAXI = "Auf einem Flugpfad"
L.REASON_MINIMAP = "Maus über der Minikarte"

-- Widget tooltip.
L.TOOLTIP_ACTIVE = "Aktiv: %s"
L.TOOLTIP_NEXT = "Nächste: %s in %.1f s"
L.TOOLTIP_STATUS = "Status: %s"
L.TOOLTIP_NONE = "keine"
L.TOOLTIP_LEFT = "Linksklick: pausieren oder fortsetzen"
L.TOOLTIP_RIGHT = "Rechtsklick: Optionen"
L.TOOLTIP_WHEEL = "Mausrad: sofort wechseln"
L.TOOLTIP_DRAG = "Zum Verschieben ziehen"
L.TOOLTIP_LOCKED = "Position gesperrt"

-- Chat messages.
L.MSG_PAUSED = "Wechsel pausiert."
L.MSG_RESUMED = "Wechsel fortgesetzt."
L.MSG_INTERVAL = "Intervall auf %.1f s gesetzt."
L.MSG_INTERVAL_RANGE = "Das Intervall muss zwischen %.1f und %.1f Sekunden liegen."
L.MSG_POSITION_RESET = "Widget-Position zurückgesetzt."
L.MSG_COMBAT = "Im Kampf nicht verfügbar."
L.MSG_NO_PROFESSION = "Du beherrschst weder Kräuterkunde noch Bergbau: Es gibt nichts zu verfolgen."
L.MSG_SINGLE = "Nur %s ist verfügbar: Es bleibt aktiv, ohne zu wechseln."
L.MSG_API_MISSING = "Dieser Client hat keine API zur Minikarten-Verfolgung: VeinAndBloom bleibt deaktiviert."
L.MSG_UNKNOWN_COMMAND = "Unbekannter Befehl: %s"
L.MSG_SHOWN = "Widget eingeblendet."
L.MSG_HIDDEN = "Widget ausgeblendet."
L.MSG_LOCKED = "Widget gesperrt."
L.MSG_UNLOCKED = "Widget entsperrt."

-- Slash command help.
L.HELP_HEADER = "Befehle:"
L.HELP_OPTIONS = "/vb - die Optionen öffnen"
L.HELP_TOGGLE = "/vb toggle - den Wechsel pausieren oder fortsetzen"
L.HELP_STATUS = "/vb status - zeigt, was die Rotation gerade macht"
L.HELP_SECONDS = "/vb <Sekunden> - das Intervall festlegen (1,5 bis 30)"
L.HELP_RESET = "/vb reset - die Widget-Position zurücksetzen"
L.HELP_SHOW = "/vb show - das Widget ein- oder ausblenden"
L.HELP_LOCK = "/vb lock - das Widget sperren oder entsperren"
L.HELP_HELP = "/vb help - diese Hilfe anzeigen"

-- Options panel.
L.OPT_SECTION_ROTATION = "Wechsel"
L.OPT_PAUSED = "Wechsel pausiert"
L.OPT_PAUSED_TIP = "Stoppt den automatischen Wechsel, bis du ihn fortsetzt. Entspricht einem Linksklick auf das Widget."
L.OPT_INTERVAL = "Wechselintervall"
L.OPT_INTERVAL_TIP = "Sekunden zwischen einer Verfolgung und der nächsten (1,5 bis 30). Kurze Intervalle aktualisieren die Minikarte häufiger."
L.OPT_SECONDS_FMT = "%.1f s"
L.OPT_TREASURE = "Schätze finden einschließen"
L.OPT_TREASURE_TIP = "Nur Zwerge: fügt Schätze finden zum Wechsel hinzu."
L.OPT_STEALTH = "Pause beim Tarnen"
L.OPT_STEALTH_TIP = "Wechselt die Verfolgung nicht, während du getarnt bist oder dich im Anschleichen befindest."
L.OPT_MINIMAP = "Pause, wenn die Maus über der Minikarte ist"
L.OPT_MINIMAP_TIP = "Behält die aktuelle Verfolgung bei, während du die Tooltips der Minikarte liest."
L.OPT_HOSTILE = "Pause bei feindlichem Ziel"
L.OPT_HOSTILE_TIP = "Wechselt nicht, solange ein lebender Feind im Ziel ist: Jeder Wechsel löst die globale Abklingzeit aus."
L.OPT_RESTING = "Pause in Städten und Gasthäusern"
L.OPT_RESTING_TIP = "Wechselt nicht in Erholungsgebieten, wo es keine Vorkommen gibt."
L.OPT_SECTION_WIDGET = "Widget"
L.OPT_SHOW = "Widget anzeigen"
L.OPT_SHOW_TIP = "Zeigt das schwebende Widget mit der aktiven und der nächsten Verfolgung."
L.OPT_LOCK = "Position sperren"
L.OPT_LOCK_TIP = "Verhindert versehentliches Verschieben des Widgets."
L.OPT_PROGRESS = "Fortschrittsbalken anzeigen"
L.OPT_PROGRESS_TIP = "Zeigt, wie viel Zeit bis zum nächsten Wechsel bleibt."
L.OPT_MINIMAP_BUTTON = "Minikartenknopf anzeigen"
L.OPT_MINIMAP_BUTTON_TIP = "Zeigt einen Knopf am Rand der Minikarte mit einem Menü zum Pausieren, zum Ausblenden des Widgets und für die Optionen."
L.OPT_SCALE = "Skalierung"
L.OPT_SCALE_TIP = "Größe des Widgets (0,5 bis 2)."
L.OPT_SCALE_FMT = "%.2f"
L.OPT_RESET_POS = "Position zurücksetzen"
L.OPT_RESET_POS_TIP = "Setzt das Widget an seine Standardposition in der Bildschirmmitte zurück."
L.OPT_CHAT = "Chat-Nachrichten"
L.OPT_CHAT_TIP = "Gibt eine Zeile im Chat aus, wenn der Wechsel pausiert, fortgesetzt oder neu konfiguriert wird. Fehler werden immer angezeigt."

-- About window and minimap menu.
L.OPT_ABOUT = "Über VeinAndBloom"
L.OPT_COMING = "Was kommt"
L.OPT_ABOUT_TIP = "Deine Version, die bebilderte Anleitung und woran wir arbeiten."
L.MENU_PAUSE = "Pausieren"
L.MENU_RESUME = "Fortsetzen"
L.MENU_HIDE = "Widget ausblenden"
L.MENU_OPTIONS = "Optionen"
L.TOOLTIP_MENU = "Klick: Pause, Optionen und mehr"
L.OPT_POSITION = "Position des Widgets"
