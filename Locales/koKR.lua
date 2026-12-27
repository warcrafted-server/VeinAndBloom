local _, ns = ...
if GetLocale() ~= "koKR" then
    return
end
local L = ns.L

L.ADDON_NAME = "VeinAndBloom"

-- Tracking names, used only when the client does not report its own name.
L.KIND_HERB = "약초 찾기"
L.KIND_ORE = "광물 찾기"
L.KIND_TREASURE = "보물 찾기"

-- Widget states.
L.STATE_ROTATING = "순환 중"
L.STATE_PAUSED = "일시 정지"
L.STATE_FIXED = "고정 추적"
L.STATE_IDLE = "채집 전문 기술 없음"

-- Why the rotation is waiting.
L.REASON_MANUAL = "수동으로 일시 정지됨"
L.REASON_COMBAT = "전투 중"
L.REASON_DEAD = "죽음"
L.REASON_CASTING = "시전 중"
L.REASON_STEALTH = "은신 중"
L.REASON_HOSTILE = "적대적 대상"
L.REASON_RESTING = "휴식 중"
L.REASON_LOOTING = "전리품 획득 중"
L.REASON_TAXI = "비행 경로 이동 중"
L.REASON_MINIMAP = "미니맵 위에 마우스"

-- Widget tooltip.
L.TOOLTIP_ACTIVE = "활성: %s"
L.TOOLTIP_NEXT = "다음: %s (%.1f초 후)"
L.TOOLTIP_STATUS = "상태: %s"
L.TOOLTIP_NONE = "없음"
L.TOOLTIP_LEFT = "왼쪽 클릭: 일시 정지 또는 재개"
L.TOOLTIP_RIGHT = "오른쪽 클릭: 설정"
L.TOOLTIP_WHEEL = "마우스 휠: 즉시 전환"
L.TOOLTIP_DRAG = "끌어서 이동"
L.TOOLTIP_LOCKED = "위치 고정됨"

-- Chat messages.
L.MSG_PAUSED = "순환을 일시 정지했습니다."
L.MSG_RESUMED = "순환을 재개했습니다."
L.MSG_INTERVAL = "간격을 %.1f초로 설정했습니다."
L.MSG_INTERVAL_RANGE = "간격은 %.1f초에서 %.1f초 사이여야 합니다."
L.MSG_POSITION_RESET = "위젯 위치를 초기화했습니다."
L.MSG_COMBAT = "전투 중에는 사용할 수 없습니다."
L.MSG_NO_PROFESSION = "약초학도 채광도 배우지 않았습니다: 추적할 것이 없습니다."
L.MSG_SINGLE = "사용할 수 있는 것은 %s뿐입니다: 순환하지 않고 계속 활성 상태로 유지됩니다."
L.MSG_API_MISSING = "이 클라이언트에는 미니맵 추적 API가 없습니다: VeinAndBloom은 비활성 상태로 유지됩니다."
L.MSG_UNKNOWN_COMMAND = "알 수 없는 명령어: %s"
L.MSG_SHOWN = "위젯을 표시했습니다."
L.MSG_HIDDEN = "위젯을 숨겼습니다."
L.MSG_LOCKED = "위젯을 잠갔습니다."
L.MSG_UNLOCKED = "위젯 잠금을 해제했습니다."

-- Slash command help.
L.HELP_HEADER = "명령어:"
L.HELP_OPTIONS = "/vb - 설정 열기"
L.HELP_TOGGLE = "/vb toggle - 순환 일시 정지 또는 재개"
L.HELP_STATUS = "/vb status - 순환 상태 표시"
L.HELP_SECONDS = "/vb <초> - 간격 설정 (1.5~30)"
L.HELP_RESET = "/vb reset - 위젯 위치 초기화"
L.HELP_SHOW = "/vb show - 위젯 표시 또는 숨기기"
L.HELP_LOCK = "/vb lock - 위젯 잠금 또는 잠금 해제"
L.HELP_HELP = "/vb help - 이 도움말 표시"

-- Options panel.
L.OPT_SECTION_ROTATION = "순환"
L.OPT_PAUSED = "순환 일시 정지"
L.OPT_PAUSED_TIP = "재개할 때까지 자동 전환을 멈춥니다. 위젯을 왼쪽 클릭하는 것과 같습니다."
L.OPT_INTERVAL = "전환 간격"
L.OPT_INTERVAL_TIP = "한 추적에서 다음 추적까지의 시간(초)입니다(1.5~30). 간격이 짧으면 미니맵이 더 자주 갱신됩니다."
L.OPT_SECONDS_FMT = "%.1f초"
L.OPT_TREASURE = "보물 찾기 포함"
L.OPT_TREASURE_TIP = "드워프 전용: 순환에 보물 찾기를 추가합니다."
L.OPT_STEALTH = "은신 중 일시 정지"
L.OPT_STEALTH_TIP = "은신 상태일 때는 추적을 전환하지 않습니다."
L.OPT_MINIMAP = "마우스가 미니맵 위에 있을 때 일시 정지"
L.OPT_MINIMAP_TIP = "미니맵 툴팁을 읽는 동안 현재 추적을 유지합니다."
L.OPT_HOSTILE = "적대적 대상일 때 일시 정지"
L.OPT_HOSTILE_TIP = "살아 있는 적을 대상으로 지정한 동안에는 전환하지 않습니다: 전환할 때마다 전역 재사용 대기시간이 발생합니다."
L.OPT_RESTING = "도시와 여관에서 일시 정지"
L.OPT_RESTING_TIP = "채집물이 없는 휴식 지역에서는 전환하지 않습니다."
L.OPT_SECTION_WIDGET = "위젯"
L.OPT_SHOW = "위젯 표시"
L.OPT_SHOW_TIP = "활성 추적과 다음 추적을 보여주는 떠 있는 위젯을 표시합니다."
L.OPT_LOCK = "위치 잠금"
L.OPT_LOCK_TIP = "실수로 위젯을 끄는 것을 방지합니다."
L.OPT_PROGRESS = "진행 표시줄 표시"
L.OPT_PROGRESS_TIP = "다음 전환까지 남은 시간을 표시합니다."
L.OPT_MINIMAP_BUTTON = "미니맵 버튼 표시"
L.OPT_MINIMAP_BUTTON_TIP = "미니맵 가장자리에 버튼을 표시합니다. 메뉴에서 일시 정지, 위젯 숨기기, 설정 열기를 할 수 있습니다."
L.OPT_SCALE = "크기"
L.OPT_SCALE_TIP = "위젯 크기(0.5~2)입니다."
L.OPT_SCALE_FMT = "%.2f"
L.OPT_RESET_POS = "위치 초기화"
L.OPT_RESET_POS_TIP = "위젯을 화면 중앙의 기본 위치로 되돌립니다."
L.OPT_CHAT = "채팅 메시지"
L.OPT_CHAT_TIP = "순환이 일시 정지, 재개 또는 재설정될 때 채팅에 한 줄을 출력합니다. 오류는 항상 표시됩니다."

-- About window and minimap menu.
L.OPT_ABOUT = "VeinAndBloom 정보"
L.OPT_COMING = "예정된 기능"
L.OPT_ABOUT_TIP = "현재 버전, 그림 안내서, 준비 중인 기능입니다."
L.MENU_PAUSE = "일시 정지"
L.MENU_RESUME = "재개"
L.MENU_HIDE = "위젯 숨기기"
L.MENU_OPTIONS = "설정"
L.TOOLTIP_MENU = "클릭: 일시 정지, 설정 등"
L.OPT_POSITION = "위젯 위치"
