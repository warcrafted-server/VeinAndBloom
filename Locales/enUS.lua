local _, ns = ...

-- Base locale and fallback: a missing key in another locale shows the English
-- text, and a key missing everywhere shows the key itself instead of erroring.
local L = setmetatable({}, {
    __index = function(_, key)
        return key
    end,
})
ns.L = L

L.ADDON_NAME = "VeinAndBloom"

-- Tracking names, used only when the client does not report its own name.
L.KIND_HERB = "Find Herbs"
L.KIND_ORE = "Find Minerals"
L.KIND_TREASURE = "Find Treasure"

-- Widget states.
L.STATE_ROTATING = "Rotating"
L.STATE_PAUSED = "Paused"
L.STATE_FIXED = "Fixed tracking"
L.STATE_PINNED = "Fixed material"
L.STATE_IDLE = "No gathering profession"

-- Why the rotation is waiting.
L.REASON_MANUAL = "Paused manually"
L.REASON_COMBAT = "In combat"
L.REASON_DEAD = "Dead"
L.REASON_CASTING = "Casting"
L.REASON_STEALTH = "Stealthed"
L.REASON_HOSTILE = "Enemy nearby"
L.REASON_STILL = "Standing still"
L.REASON_RESTING = "Resting"
L.REASON_LOOTING = "Looting"
L.REASON_TAXI = "On a flight path"
L.REASON_MINIMAP = "Mouse over the minimap"

-- Widget tooltip.
L.TOOLTIP_ACTIVE = "Active: %s"
L.TOOLTIP_NEXT = "Next: %s in %.1f s"
L.TOOLTIP_STATUS = "Status: %s"
L.TOOLTIP_NONE = "none"
L.TOOLTIP_LEFT = "Left-click: pause or resume"
L.TOOLTIP_RIGHT = "Right-click: options"
L.TOOLTIP_WHEEL = "Mouse wheel: switch now"
L.TOOLTIP_DRAG = "Drag to move"
L.TOOLTIP_LOCKED = "Position locked"
L.TOOLTIP_PINNED = "Fixed: %s"
L.TOOLTIP_SATELLITE = "Click a side icon: fix that material"
L.TOOLTIP_SATELLITE_PINNED = "Click: release"
L.TOOLTIP_SATELLITE_FIX = "Click: fix %s"

-- Chat messages.
L.MSG_PAUSED = "Rotation paused."
L.MSG_RESUMED = "Rotation resumed."
L.MSG_INTERVAL = "Interval set to %.1f s."
L.MSG_INTERVAL_RANGE = "The interval must be between %.1f and %.1f seconds."
L.MSG_POSITION_RESET = "Widget position reset."
L.MSG_COMBAT = "Not available in combat."
L.MSG_NO_PROFESSION = "You know neither Herbalism nor Mining: there is nothing to track."
L.MSG_SINGLE = "Only %s is available: it stays active without rotating."
L.MSG_API_MISSING = "This client has no minimap tracking API: VeinAndBloom stays disabled."
L.MSG_UNKNOWN_COMMAND = "Unknown command: %s"
L.MSG_SHOWN = "Widget shown."
L.MSG_HIDDEN = "Widget hidden."
L.MSG_LOCKED = "Widget locked."
L.MSG_UNLOCKED = "Widget unlocked."
L.MSG_PINNED = "%s fixed: the rotation stops."
L.MSG_UNPINNED = "Material released: rotation resumed."
L.MSG_PIN_RELEASED = "Tracking changed by hand: material released and rotation paused."
L.MSG_PIN_INVALID = "Usage: /vb pin herb | ore | off (you need both Herbalism and Mining)."

-- Slash command help.
L.HELP_HEADER = "Commands:"
L.HELP_OPTIONS = "/vb - open the options"
L.HELP_TOGGLE = "/vb toggle - pause or resume the rotation"
L.HELP_PIN = "/vb pin herb|ore|off - fix one material and stop the rotation (off releases it)"
L.HELP_STATUS = "/vb status - show what the rotation is doing"
L.HELP_SECONDS = "/vb <seconds> - set the interval (1.5 to 30)"
L.HELP_RESET = "/vb reset - reset the widget position"
L.HELP_SHOW = "/vb show - show or hide the widget"
L.HELP_LOCK = "/vb lock - lock or unlock the widget"
L.HELP_HELP = "/vb help - show this help"

-- Options panel.
L.OPT_SECTION_ROTATION = "Rotation"
L.OPT_PAUSED = "Rotation paused"
L.OPT_PAUSED_TIP = "Stops the automatic switching until you resume it. Same as left-clicking the widget."
L.OPT_INTERVAL = "Switch interval"
L.OPT_INTERVAL_TIP = "Seconds between one tracking and the next (1.5 to 30). Short intervals refresh the minimap more often."
L.OPT_SECONDS_FMT = "%.1f s"
L.OPT_TREASURE = "Include Find Treasure"
L.OPT_TREASURE_TIP = "Dwarves only: adds Find Treasure to the rotation."
L.OPT_STEALTH = "Pause while stealthed"
L.OPT_STEALTH_TIP = "Does not switch tracking while you are stealthed or in Prowl."
L.OPT_MINIMAP = "Pause while the mouse is over the minimap"
L.OPT_MINIMAP_TIP = "Keeps the current tracking while you read the minimap tooltips."
L.OPT_HOSTILE = "Pause with an enemy nearby"
L.OPT_HOSTILE_TIP = "Does not switch with a living enemy targeted, under the mouse or in front of you, nor with aggressive enemies in view when you are on foot (enemy nameplates must be on). Every switch blocks your spells for 1.5 seconds."
L.OPT_STILL = "Only while moving"
L.OPT_STILL_TIP = "Does not switch while you stand still, so your spells are ready when you stop to fight."
L.OPT_RESTING = "Pause in cities and inns"
L.OPT_RESTING_TIP = "Does not switch in rest areas, where there are no nodes."
L.OPT_SECTION_WIDGET = "Widget"
L.OPT_SHOW = "Show widget"
L.OPT_SHOW_TIP = "Shows the floating widget with the active and next tracking."
L.OPT_LOCK = "Lock position"
L.OPT_LOCK_TIP = "Prevents dragging the widget by accident."
L.OPT_PROGRESS = "Show time ring"
L.OPT_PROGRESS_TIP = "A ring that empties until the next switch."
L.OPT_MINIMAP_BUTTON = "Show minimap button"
L.OPT_MINIMAP_BUTTON_TIP = "Shows a button on the edge of the minimap, with a menu to pause, hide the widget or open the options."
L.OPT_SCALE = "Scale"
L.OPT_SCALE_TIP = "Size of the widget (0.5 to 2)."
L.OPT_SCALE_FMT = "%.2f"
L.OPT_RESET_POS = "Reset position"
L.OPT_RESET_POS_TIP = "Moves the widget back to its default place in the centre of the screen."
L.OPT_CHAT = "Chat messages"
L.OPT_CHAT_TIP = "Prints a line in the chat when the rotation is paused, resumed or reconfigured. Errors are always shown."

-- About window and minimap menu.
L.OPT_ABOUT = "About VeinAndBloom"
L.OPT_COMING = "What's coming"
L.OPT_ABOUT_TIP = "The version you have, the illustrated guide and what we are working on."
L.MENU_PAUSE = "Pause"
L.MENU_RESUME = "Resume"
L.MENU_HIDE = "Hide widget"
L.MENU_OPTIONS = "Options"
L.TOOLTIP_MENU = "Click: pause, options and more"
L.OPT_POSITION = "Widget position"
