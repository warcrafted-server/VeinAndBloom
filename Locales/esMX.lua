local _, ns = ...
if GetLocale() ~= "esMX" then
    return
end
local L = ns.L

L.ADDON_NAME = "VeinAndBloom"

-- Tracking names, used only when the client does not report its own name.
L.KIND_HERB = "Buscar hierbas"
L.KIND_ORE = "Buscar minerales"
L.KIND_TREASURE = "Encontrar tesoro"

-- Widget states.
L.STATE_ROTATING = "Rotando"
L.STATE_PAUSED = "En pausa"
L.STATE_FIXED = "Seguimiento fijo"
L.STATE_IDLE = "Sin profesión de recolección"

-- Why the rotation is waiting.
L.REASON_MANUAL = "Pausado manualmente"
L.REASON_COMBAT = "En combate"
L.REASON_DEAD = "Muerto"
L.REASON_CASTING = "Lanzando un hechizo"
L.REASON_STEALTH = "En sigilo"
L.REASON_HOSTILE = "Objetivo hostil"
L.REASON_RESTING = "Descansando"
L.REASON_LOOTING = "Saqueando"
L.REASON_TAXI = "En una ruta de vuelo"
L.REASON_MINIMAP = "Mouse sobre el minimapa"

-- Widget tooltip.
L.TOOLTIP_ACTIVE = "Activo: %s"
L.TOOLTIP_NEXT = "Siguiente: %s en %.1f s"
L.TOOLTIP_STATUS = "Estado: %s"
L.TOOLTIP_NONE = "ninguno"
L.TOOLTIP_LEFT = "Clic izquierdo: pausar o reanudar"
L.TOOLTIP_RIGHT = "Clic derecho: opciones"
L.TOOLTIP_WHEEL = "Rueda del mouse: cambiar ahora"
L.TOOLTIP_DRAG = "Arrastra para mover"
L.TOOLTIP_LOCKED = "Posición bloqueada"

-- Chat messages.
L.MSG_PAUSED = "Rotación pausada."
L.MSG_RESUMED = "Rotación reanudada."
L.MSG_INTERVAL = "Intervalo establecido en %.1f s."
L.MSG_INTERVAL_RANGE = "El intervalo debe estar entre %.1f y %.1f segundos."
L.MSG_POSITION_RESET = "Posición del indicador restablecida."
L.MSG_COMBAT = "No disponible en combate."
L.MSG_NO_PROFESSION = "No conoces ni Herboristería ni Minería: no hay nada que rastrear."
L.MSG_SINGLE = "Solo está disponible %s: se queda activo sin rotar."
L.MSG_API_MISSING = "Este cliente no tiene la API de rastreo del minimapa: VeinAndBloom permanece desactivado."
L.MSG_UNKNOWN_COMMAND = "Comando desconocido: %s"
L.MSG_SHOWN = "Indicador mostrado."
L.MSG_HIDDEN = "Indicador oculto."
L.MSG_LOCKED = "Indicador bloqueado."
L.MSG_UNLOCKED = "Indicador desbloqueado."

-- Slash command help.
L.HELP_HEADER = "Comandos:"
L.HELP_OPTIONS = "/vb - abrir las opciones"
L.HELP_TOGGLE = "/vb toggle - pausar o reanudar la rotación"
L.HELP_STATUS = "/vb status - muestra qué está haciendo la rotación"
L.HELP_SECONDS = "/vb <segundos> - establecer el intervalo (1.5 a 30)"
L.HELP_RESET = "/vb reset - restablecer la posición del indicador"
L.HELP_SHOW = "/vb show - mostrar u ocultar el indicador"
L.HELP_LOCK = "/vb lock - bloquear o desbloquear el indicador"
L.HELP_HELP = "/vb help - mostrar esta ayuda"

-- Options panel.
L.OPT_SECTION_ROTATION = "Rotación"
L.OPT_PAUSED = "Rotación en pausa"
L.OPT_PAUSED_TIP = "Detiene el cambio automático hasta que la reanudes. Igual que hacer clic izquierdo en el indicador."
L.OPT_INTERVAL = "Intervalo de cambio"
L.OPT_INTERVAL_TIP = "Segundos entre un rastreo y el siguiente (1.5 a 30). Los intervalos cortos actualizan el minimapa más seguido."
L.OPT_SECONDS_FMT = "%.1f s"
L.OPT_TREASURE = "Incluir Encontrar tesoro"
L.OPT_TREASURE_TIP = "Solo enanos: agrega Encontrar tesoro a la rotación."
L.OPT_STEALTH = "Pausar en sigilo"
L.OPT_STEALTH_TIP = "No cambia el rastreo mientras estás en sigilo o en Acechar."
L.OPT_MINIMAP = "Pausar con el mouse sobre el minimapa"
L.OPT_MINIMAP_TIP = "Mantiene el rastreo actual mientras lees la información del minimapa."
L.OPT_HOSTILE = "Pausar con un objetivo hostil"
L.OPT_HOSTILE_TIP = "No cambia mientras tengas seleccionado un enemigo vivo: cada cambio activa el tiempo de reutilización global."
L.OPT_RESTING = "Pausar en ciudades y posadas"
L.OPT_RESTING_TIP = "No cambia en zonas de descanso, donde no hay nodos."
L.OPT_SECTION_WIDGET = "Indicador en pantalla"
L.OPT_SHOW = "Mostrar indicador"
L.OPT_SHOW_TIP = "Muestra el indicador con el rastreo activo y el siguiente."
L.OPT_LOCK = "Bloquear posición"
L.OPT_LOCK_TIP = "Evita arrastrar el indicador por accidente."
L.OPT_PROGRESS = "Mostrar aro de tiempo"
L.OPT_PROGRESS_TIP = "Muestra cuánto falta para el siguiente cambio."
L.OPT_MINIMAP_BUTTON = "Mostrar botón en el minimapa"
L.OPT_MINIMAP_BUTTON_TIP = "Muestra un botón en el borde del minimapa, con un menú para pausar, ocultar el indicador o abrir las opciones."
L.OPT_SCALE = "Escala"
L.OPT_SCALE_TIP = "Tamaño del indicador (0.5 a 2)."
L.OPT_SCALE_FMT = "%.2f"
L.OPT_RESET_POS = "Restablecer posición"
L.OPT_RESET_POS_TIP = "Devuelve el indicador a su lugar predeterminado, en el centro de la pantalla."
L.OPT_CHAT = "Mensajes de chat"
L.OPT_CHAT_TIP = "Muestra una línea en el chat cuando la rotación se pausa, se reanuda o se reconfigura. Los errores siempre se muestran."

-- About window and minimap menu.
L.OPT_ABOUT = "Acerca de VeinAndBloom"
L.OPT_COMING = "Lo que viene"
L.OPT_ABOUT_TIP = "La versión que tienes, la guía con imágenes y lo que estamos preparando."
L.MENU_PAUSE = "Pausar"
L.MENU_RESUME = "Reanudar"
L.MENU_HIDE = "Ocultar indicador"
L.MENU_OPTIONS = "Opciones"
L.TOOLTIP_MENU = "Clic: pausar, opciones y más"
L.OPT_POSITION = "Posición del indicador"
