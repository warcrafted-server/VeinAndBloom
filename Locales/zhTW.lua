local _, ns = ...
if GetLocale() ~= "zhTW" then
    return
end
local L = ns.L

L.ADDON_NAME = "VeinAndBloom"

-- Tracking names, used only when the client does not report its own name.
L.KIND_HERB = "尋找草藥"
L.KIND_ORE = "尋找礦物"
L.KIND_TREASURE = "尋找寶藏"

-- Widget states.
L.STATE_ROTATING = "輪替中"
L.STATE_PAUSED = "已暫停"
L.STATE_FIXED = "固定追蹤"
L.STATE_IDLE = "沒有採集專業"

-- Why the rotation is waiting.
L.REASON_MANUAL = "手動暫停"
L.REASON_COMBAT = "戰鬥中"
L.REASON_DEAD = "已死亡"
L.REASON_CASTING = "施法中"
L.REASON_STEALTH = "潛行中"
L.REASON_HOSTILE = "敵對目標"
L.REASON_RESTING = "休息中"
L.REASON_LOOTING = "拾取中"
L.REASON_TAXI = "飛行路線上"
L.REASON_MINIMAP = "滑鼠位於小地圖上"

-- Widget tooltip.
L.TOOLTIP_ACTIVE = "目前：%s"
L.TOOLTIP_NEXT = "下一個：%s（%.1f 秒後）"
L.TOOLTIP_STATUS = "狀態：%s"
L.TOOLTIP_NONE = "無"
L.TOOLTIP_LEFT = "左鍵：暫停或繼續"
L.TOOLTIP_RIGHT = "右鍵：選項"
L.TOOLTIP_WHEEL = "滾輪：立即切換"
L.TOOLTIP_DRAG = "拖曳以移動"
L.TOOLTIP_LOCKED = "位置已鎖定"

-- Chat messages.
L.MSG_PAUSED = "輪替已暫停。"
L.MSG_RESUMED = "輪替已繼續。"
L.MSG_INTERVAL = "間隔已設為 %.1f 秒。"
L.MSG_INTERVAL_RANGE = "間隔必須介於 %.1f 到 %.1f 秒之間。"
L.MSG_POSITION_RESET = "小工具位置已重設。"
L.MSG_COMBAT = "戰鬥中無法使用。"
L.MSG_NO_PROFESSION = "你既沒有學習草藥學也沒有學習採礦：沒有可追蹤的內容。"
L.MSG_SINGLE = "只有 %s 可用：它會保持啟用，不再輪替。"
L.MSG_API_MISSING = "此用戶端沒有小地圖追蹤 API：VeinAndBloom 將保持停用。"
L.MSG_UNKNOWN_COMMAND = "未知的指令：%s"
L.MSG_SHOWN = "小工具已顯示。"
L.MSG_HIDDEN = "小工具已隱藏。"
L.MSG_LOCKED = "小工具已鎖定。"
L.MSG_UNLOCKED = "小工具已解鎖。"

-- Slash command help.
L.HELP_HEADER = "指令："
L.HELP_OPTIONS = "/vb - 開啟選項"
L.HELP_TOGGLE = "/vb toggle - 暫停或繼續輪替"
L.HELP_STATUS = "/vb status - 顯示輪換目前狀態"
L.HELP_SECONDS = "/vb <秒數> - 設定間隔（1.5 到 30）"
L.HELP_RESET = "/vb reset - 重設小工具位置"
L.HELP_SHOW = "/vb show - 顯示或隱藏小工具"
L.HELP_LOCK = "/vb lock - 鎖定或解鎖小工具"
L.HELP_HELP = "/vb help - 顯示此說明"

-- Options panel.
L.OPT_SECTION_ROTATION = "輪替"
L.OPT_PAUSED = "暫停輪替"
L.OPT_PAUSED_TIP = "在你繼續之前停止自動切換。與左鍵點擊小工具相同。"
L.OPT_INTERVAL = "切換間隔"
L.OPT_INTERVAL_TIP = "一次追蹤與下一次之間的秒數（1.5 到 30）。間隔越短，小地圖重新整理越頻繁。"
L.OPT_SECONDS_FMT = "%.1f 秒"
L.OPT_TREASURE = "包含尋找寶藏"
L.OPT_TREASURE_TIP = "僅限矮人：將尋找寶藏加入輪替。"
L.OPT_STEALTH = "潛行時暫停"
L.OPT_STEALTH_TIP = "在你潛行時不會切換追蹤。"
L.OPT_MINIMAP = "滑鼠位於小地圖上時暫停"
L.OPT_MINIMAP_TIP = "在你查看小地圖提示時保持目前的追蹤。"
L.OPT_HOSTILE = "有敵對目標時暫停"
L.OPT_HOSTILE_TIP = "選取存活的敵人時不切換：每次切換都會觸發共用冷卻。"
L.OPT_RESTING = "在城市和旅店中暫停"
L.OPT_RESTING_TIP = "在沒有資源點的休息區域不切換。"
L.OPT_SECTION_WIDGET = "小工具"
L.OPT_SHOW = "顯示小工具"
L.OPT_SHOW_TIP = "顯示浮動小工具，呈現目前和下一個追蹤。"
L.OPT_LOCK = "鎖定位置"
L.OPT_LOCK_TIP = "防止意外拖曳小工具。"
L.OPT_PROGRESS = "顯示進度條"
L.OPT_PROGRESS_TIP = "顯示距離下次切換還剩多少時間。"
L.OPT_MINIMAP_BUTTON = "顯示小地圖按鈕"
L.OPT_MINIMAP_BUTTON_TIP = "在小地圖邊緣顯示一個按鈕，選單中可以暫停、隱藏小工具或開啟設定。"
L.OPT_SCALE = "縮放"
L.OPT_SCALE_TIP = "小工具大小（0.5 到 2）。"
L.OPT_SCALE_FMT = "%.2f"
L.OPT_RESET_POS = "重設位置"
L.OPT_RESET_POS_TIP = "將小工具移回螢幕中央的預設位置。"
L.OPT_CHAT = "聊天訊息"
L.OPT_CHAT_TIP = "當輪替暫停、繼續或重新設定時，在聊天視窗輸出一行。錯誤一律會顯示。"

-- About window and minimap menu.
L.OPT_ABOUT = "關於 VeinAndBloom"
L.OPT_COMING = "即將推出"
L.OPT_ABOUT_TIP = "你的版本、圖文指南以及我們正在準備的內容。"
L.MENU_PAUSE = "暫停"
L.MENU_RESUME = "繼續"
L.MENU_HIDE = "隱藏小工具"
L.MENU_OPTIONS = "設定"
L.TOOLTIP_MENU = "點擊：暫停、設定等"
L.OPT_POSITION = "小工具位置"
