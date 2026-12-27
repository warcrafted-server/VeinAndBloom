local _, ns = ...
if GetLocale() ~= "zhCN" then
    return
end
local L = ns.L

L.ADDON_NAME = "VeinAndBloom"

-- Tracking names, used only when the client does not report its own name.
L.KIND_HERB = "寻找草药"
L.KIND_ORE = "寻找矿物"
L.KIND_TREASURE = "寻找财宝"

-- Widget states.
L.STATE_ROTATING = "轮换中"
L.STATE_PAUSED = "已暂停"
L.STATE_FIXED = "固定追踪"
L.STATE_IDLE = "没有采集专业"

-- Why the rotation is waiting.
L.REASON_MANUAL = "手动暂停"
L.REASON_COMBAT = "战斗中"
L.REASON_DEAD = "已死亡"
L.REASON_CASTING = "施法中"
L.REASON_STEALTH = "潜行中"
L.REASON_HOSTILE = "敌对目标"
L.REASON_RESTING = "休息中"
L.REASON_LOOTING = "拾取中"
L.REASON_TAXI = "飞行路线上"
L.REASON_MINIMAP = "鼠标位于小地图上"

-- Widget tooltip.
L.TOOLTIP_ACTIVE = "当前：%s"
L.TOOLTIP_NEXT = "下一个：%s（%.1f 秒后）"
L.TOOLTIP_STATUS = "状态：%s"
L.TOOLTIP_NONE = "无"
L.TOOLTIP_LEFT = "左键：暂停或继续"
L.TOOLTIP_RIGHT = "右键：选项"
L.TOOLTIP_WHEEL = "滚轮：立即切换"
L.TOOLTIP_DRAG = "拖动以移动"
L.TOOLTIP_LOCKED = "位置已锁定"

-- Chat messages.
L.MSG_PAUSED = "轮换已暂停。"
L.MSG_RESUMED = "轮换已继续。"
L.MSG_INTERVAL = "间隔已设为 %.1f 秒。"
L.MSG_INTERVAL_RANGE = "间隔必须在 %.1f 到 %.1f 秒之间。"
L.MSG_POSITION_RESET = "小部件位置已重置。"
L.MSG_COMBAT = "战斗中不可用。"
L.MSG_NO_PROFESSION = "你既没有学习草药学也没有学习采矿：没有可追踪的内容。"
L.MSG_SINGLE = "只有 %s 可用：它将保持激活，不再轮换。"
L.MSG_API_MISSING = "此客户端没有小地图追踪 API：VeinAndBloom 将保持禁用。"
L.MSG_UNKNOWN_COMMAND = "未知命令：%s"
L.MSG_SHOWN = "小部件已显示。"
L.MSG_HIDDEN = "小部件已隐藏。"
L.MSG_LOCKED = "小部件已锁定。"
L.MSG_UNLOCKED = "小部件已解锁。"

-- Slash command help.
L.HELP_HEADER = "命令："
L.HELP_OPTIONS = "/vb - 打开选项"
L.HELP_TOGGLE = "/vb toggle - 暂停或继续轮换"
L.HELP_STATUS = "/vb status - 显示轮换当前状态"
L.HELP_SECONDS = "/vb <秒数> - 设置间隔（1.5 到 30）"
L.HELP_RESET = "/vb reset - 重置小部件位置"
L.HELP_SHOW = "/vb show - 显示或隐藏小部件"
L.HELP_LOCK = "/vb lock - 锁定或解锁小部件"
L.HELP_HELP = "/vb help - 显示此帮助"

-- Options panel.
L.OPT_SECTION_ROTATION = "轮换"
L.OPT_PAUSED = "暂停轮换"
L.OPT_PAUSED_TIP = "在你继续之前停止自动切换。与左键点击小部件相同。"
L.OPT_INTERVAL = "切换间隔"
L.OPT_INTERVAL_TIP = "一次追踪与下一次之间的秒数（1.5 到 30）。间隔越短，小地图刷新越频繁。"
L.OPT_SECONDS_FMT = "%.1f 秒"
L.OPT_TREASURE = "包含寻找财宝"
L.OPT_TREASURE_TIP = "仅限矮人：将寻找财宝加入轮换。"
L.OPT_STEALTH = "潜行时暂停"
L.OPT_STEALTH_TIP = "在你潜行时不会切换追踪。"
L.OPT_MINIMAP = "鼠标位于小地图上时暂停"
L.OPT_MINIMAP_TIP = "在你查看小地图提示时保持当前追踪。"
L.OPT_HOSTILE = "有敌对目标时暂停"
L.OPT_HOSTILE_TIP = "选中存活的敌人时不切换：每次切换都会触发公共冷却。"
L.OPT_RESTING = "在城市和旅店中暂停"
L.OPT_RESTING_TIP = "在没有资源点的休息区域不切换。"
L.OPT_SECTION_WIDGET = "小部件"
L.OPT_SHOW = "显示小部件"
L.OPT_SHOW_TIP = "显示一个浮动小部件，展示当前和下一个追踪。"
L.OPT_LOCK = "锁定位置"
L.OPT_LOCK_TIP = "防止意外拖动小部件。"
L.OPT_PROGRESS = "显示进度条"
L.OPT_PROGRESS_TIP = "显示距下次切换还剩多少时间。"
L.OPT_MINIMAP_BUTTON = "显示小地图按钮"
L.OPT_MINIMAP_BUTTON_TIP = "在小地图边缘显示一个按钮，菜单中可以暂停、隐藏小部件或打开设置。"
L.OPT_SCALE = "缩放"
L.OPT_SCALE_TIP = "小部件大小（0.5 到 2）。"
L.OPT_SCALE_FMT = "%.2f"
L.OPT_RESET_POS = "重置位置"
L.OPT_RESET_POS_TIP = "将小部件移回屏幕中央的默认位置。"
L.OPT_CHAT = "聊天消息"
L.OPT_CHAT_TIP = "当轮换暂停、继续或重新配置时在聊天中输出一行。错误始终会显示。"

-- About window and minimap menu.
L.OPT_ABOUT = "关于 VeinAndBloom"
L.OPT_COMING = "即将推出"
L.OPT_ABOUT_TIP = "你的版本、图文指南以及我们正在准备的内容。"
L.MENU_PAUSE = "暂停"
L.MENU_RESUME = "继续"
L.MENU_HIDE = "隐藏小部件"
L.MENU_OPTIONS = "设置"
L.TOOLTIP_MENU = "点击：暂停、设置等"
L.OPT_POSITION = "小部件位置"
