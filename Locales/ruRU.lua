local _, ns = ...
if GetLocale() ~= "ruRU" then
    return
end
local L = ns.L

L.ADDON_NAME = "VeinAndBloom"

-- Tracking names, used only when the client does not report its own name.
L.KIND_HERB = "Поиск трав"
L.KIND_ORE = "Поиск минералов"
L.KIND_TREASURE = "Поиск сокровищ"

-- Widget states.
L.STATE_ROTATING = "Чередование"
L.STATE_PAUSED = "Пауза"
L.STATE_FIXED = "Фиксированный поиск"
L.STATE_IDLE = "Нет профессии собирательства"

-- Why the rotation is waiting.
L.REASON_MANUAL = "Приостановлено вручную"
L.REASON_COMBAT = "В бою"
L.REASON_DEAD = "Мёртв"
L.REASON_CASTING = "Читает заклинание"
L.REASON_STEALTH = "В незаметности"
L.REASON_HOSTILE = "Враждебная цель"
L.REASON_RESTING = "Отдых"
L.REASON_LOOTING = "Обыскивает"
L.REASON_TAXI = "В полёте"
L.REASON_MINIMAP = "Курсор над миникартой"

-- Widget tooltip.
L.TOOLTIP_ACTIVE = "Активно: %s"
L.TOOLTIP_NEXT = "Далее: %s через %.1f с"
L.TOOLTIP_STATUS = "Статус: %s"
L.TOOLTIP_NONE = "нет"
L.TOOLTIP_LEFT = "Левый клик: пауза или продолжение"
L.TOOLTIP_RIGHT = "Правый клик: параметры"
L.TOOLTIP_WHEEL = "Колесо мыши: сменить сейчас"
L.TOOLTIP_DRAG = "Перетащи, чтобы переместить"
L.TOOLTIP_LOCKED = "Положение закреплено"

-- Chat messages.
L.MSG_PAUSED = "Чередование приостановлено."
L.MSG_RESUMED = "Чередование возобновлено."
L.MSG_INTERVAL = "Интервал: %.1f с."
L.MSG_INTERVAL_RANGE = "Интервал должен быть от %.1f до %.1f секунд."
L.MSG_POSITION_RESET = "Положение виджета сброшено."
L.MSG_COMBAT = "Недоступно в бою."
L.MSG_NO_PROFESSION = "У тебя нет ни травничества, ни горного дела: искать нечего."
L.MSG_SINGLE = "Доступно только %s: оно остаётся активным без чередования."
L.MSG_API_MISSING = "В этом клиенте нет API отслеживания на миникарте: VeinAndBloom остаётся отключённым."
L.MSG_UNKNOWN_COMMAND = "Неизвестная команда: %s"
L.MSG_SHOWN = "Виджет показан."
L.MSG_HIDDEN = "Виджет скрыт."
L.MSG_LOCKED = "Виджет закреплён."
L.MSG_UNLOCKED = "Виджет откреплён."

-- Slash command help.
L.HELP_HEADER = "Команды:"
L.HELP_OPTIONS = "/vb - открыть параметры"
L.HELP_TOGGLE = "/vb toggle - приостановить или возобновить чередование"
L.HELP_STATUS = "/vb status - показать, что сейчас делает ротация"
L.HELP_SECONDS = "/vb <секунды> - задать интервал (от 1.5 до 30)"
L.HELP_RESET = "/vb reset - сбросить положение виджета"
L.HELP_SHOW = "/vb show - показать или скрыть виджет"
L.HELP_LOCK = "/vb lock - закрепить или открепить виджет"
L.HELP_HELP = "/vb help - показать эту справку"

-- Options panel.
L.OPT_SECTION_ROTATION = "Чередование"
L.OPT_PAUSED = "Чередование на паузе"
L.OPT_PAUSED_TIP = "Останавливает автоматическую смену до возобновления. То же, что левый клик по виджету."
L.OPT_INTERVAL = "Интервал смены"
L.OPT_INTERVAL_TIP = "Секунды между одним поиском и следующим (от 1.5 до 30). Короткие интервалы чаще обновляют миникарту."
L.OPT_SECONDS_FMT = "%.1f с"
L.OPT_TREASURE = "Включить «Поиск сокровищ»"
L.OPT_TREASURE_TIP = "Только для дворфов: добавляет «Поиск сокровищ» в чередование."
L.OPT_STEALTH = "Пауза в незаметности"
L.OPT_STEALTH_TIP = "Не меняет поиск, пока ты в незаметности или в «Крадущемся звере»."
L.OPT_MINIMAP = "Пауза, когда курсор над миникартой"
L.OPT_MINIMAP_TIP = "Сохраняет текущий поиск, пока ты читаешь подсказки на миникарте."
L.OPT_HOSTILE = "Пауза при враждебной цели"
L.OPT_HOSTILE_TIP = "Не переключает, пока в цели живой враг: каждое переключение запускает общее время восстановления."
L.OPT_RESTING = "Пауза в городах и тавернах"
L.OPT_RESTING_TIP = "Не переключает в зонах отдыха, где нет ресурсов."
L.OPT_SECTION_WIDGET = "Виджет"
L.OPT_SHOW = "Показывать виджет"
L.OPT_SHOW_TIP = "Показывает плавающий виджет с активным и следующим поиском."
L.OPT_LOCK = "Закрепить положение"
L.OPT_LOCK_TIP = "Защищает виджет от случайного перетаскивания."
L.OPT_PROGRESS = "Показывать полосу прогресса"
L.OPT_PROGRESS_TIP = "Показывает, сколько осталось до следующей смены."
L.OPT_MINIMAP_BUTTON = "Кнопка у миникарты"
L.OPT_MINIMAP_BUTTON_TIP = "Показывает кнопку на краю миникарты с меню: пауза, скрыть виджет, открыть настройки."
L.OPT_SCALE = "Масштаб"
L.OPT_SCALE_TIP = "Размер виджета (от 0.5 до 2)."
L.OPT_SCALE_FMT = "%.2f"
L.OPT_RESET_POS = "Сбросить положение"
L.OPT_RESET_POS_TIP = "Возвращает виджет на место по умолчанию, в центр экрана."
L.OPT_CHAT = "Сообщения в чате"
L.OPT_CHAT_TIP = "Выводит строку в чат, когда чередование приостанавливается, возобновляется или перенастраивается. Ошибки показываются всегда."

-- About window and minimap menu.
L.OPT_ABOUT = "О VeinAndBloom"
L.OPT_COMING = "Что впереди"
L.OPT_ABOUT_TIP = "Ваша версия, руководство с картинками и то, над чем мы работаем."
L.MENU_PAUSE = "Пауза"
L.MENU_RESUME = "Продолжить"
L.MENU_HIDE = "Скрыть виджет"
L.MENU_OPTIONS = "Настройки"
L.TOOLTIP_MENU = "Клик: пауза, настройки и другое"
L.OPT_POSITION = "Положение виджета"
