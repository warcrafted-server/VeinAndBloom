local _, ns = ...
if GetLocale() ~= "ptBR" then
    return
end
local L = ns.L

L.ADDON_NAME = "VeinAndBloom"

-- Tracking names, used only when the client does not report its own name.
L.KIND_HERB = "Localizar Plantas"
L.KIND_ORE = "Localizar Minérios"
L.KIND_TREASURE = "Localizar Tesouros"

-- Widget states.
L.STATE_ROTATING = "Alternando"
L.STATE_PAUSED = "Pausado"
L.STATE_FIXED = "Rastreamento fixo"
L.STATE_IDLE = "Sem profissão de coleta"

-- Why the rotation is waiting.
L.REASON_MANUAL = "Pausado manualmente"
L.REASON_COMBAT = "Em combate"
L.REASON_DEAD = "Morto"
L.REASON_CASTING = "Conjurando"
L.REASON_STEALTH = "Em furtividade"
L.REASON_HOSTILE = "Alvo hostil"
L.REASON_RESTING = "Descansando"
L.REASON_LOOTING = "Saqueando"
L.REASON_TAXI = "Em rota de voo"
L.REASON_MINIMAP = "Mouse sobre o minimapa"

-- Widget tooltip.
L.TOOLTIP_ACTIVE = "Ativo: %s"
L.TOOLTIP_NEXT = "Próximo: %s em %.1f s"
L.TOOLTIP_STATUS = "Status: %s"
L.TOOLTIP_NONE = "nenhum"
L.TOOLTIP_LEFT = "Clique esquerdo: pausar ou retomar"
L.TOOLTIP_RIGHT = "Clique direito: opções"
L.TOOLTIP_WHEEL = "Roda do mouse: trocar agora"
L.TOOLTIP_DRAG = "Arraste para mover"
L.TOOLTIP_LOCKED = "Posição bloqueada"

-- Chat messages.
L.MSG_PAUSED = "Rotação pausada."
L.MSG_RESUMED = "Rotação retomada."
L.MSG_INTERVAL = "Intervalo definido para %.1f s."
L.MSG_INTERVAL_RANGE = "O intervalo deve ficar entre %.1f e %.1f segundos."
L.MSG_POSITION_RESET = "Posição do widget redefinida."
L.MSG_COMBAT = "Não disponível em combate."
L.MSG_NO_PROFESSION = "Você não conhece Herborismo nem Mineração: não há nada para rastrear."
L.MSG_SINGLE = "Apenas %s está disponível: ele fica ativo sem alternar."
L.MSG_API_MISSING = "Este cliente não tem a API de rastreamento do minimapa: o VeinAndBloom permanece desativado."
L.MSG_UNKNOWN_COMMAND = "Comando desconhecido: %s"
L.MSG_SHOWN = "Widget exibido."
L.MSG_HIDDEN = "Widget oculto."
L.MSG_LOCKED = "Widget bloqueado."
L.MSG_UNLOCKED = "Widget desbloqueado."

-- Slash command help.
L.HELP_HEADER = "Comandos:"
L.HELP_OPTIONS = "/vb - abrir as opções"
L.HELP_TOGGLE = "/vb toggle - pausar ou retomar a rotação"
L.HELP_STATUS = "/vb status - mostra o que a rotação está fazendo"
L.HELP_SECONDS = "/vb <segundos> - definir o intervalo (1.5 a 30)"
L.HELP_RESET = "/vb reset - redefinir a posição do widget"
L.HELP_SHOW = "/vb show - mostrar ou ocultar o widget"
L.HELP_LOCK = "/vb lock - bloquear ou desbloquear o widget"
L.HELP_HELP = "/vb help - mostrar esta ajuda"

-- Options panel.
L.OPT_SECTION_ROTATION = "Rotação"
L.OPT_PAUSED = "Rotação pausada"
L.OPT_PAUSED_TIP = "Interrompe a troca automática até você retomá-la. O mesmo que clicar com o botão esquerdo no widget."
L.OPT_INTERVAL = "Intervalo de troca"
L.OPT_INTERVAL_TIP = "Segundos entre um rastreamento e o próximo (1.5 a 30). Intervalos curtos atualizam o minimapa com mais frequência."
L.OPT_SECONDS_FMT = "%.1f s"
L.OPT_TREASURE = "Incluir Localizar Tesouros"
L.OPT_TREASURE_TIP = "Apenas anões: adiciona Localizar Tesouros à rotação."
L.OPT_STEALTH = "Pausar em furtividade"
L.OPT_STEALTH_TIP = "Não troca o rastreamento enquanto você está em furtividade ou em Espreitar."
L.OPT_MINIMAP = "Pausar com o mouse sobre o minimapa"
L.OPT_MINIMAP_TIP = "Mantém o rastreamento atual enquanto você lê as dicas do minimapa."
L.OPT_HOSTILE = "Pausar com alvo hostil"
L.OPT_HOSTILE_TIP = "Não troca enquanto houver um inimigo vivo como alvo: cada troca ativa a recarga global."
L.OPT_RESTING = "Pausar em cidades e estalagens"
L.OPT_RESTING_TIP = "Não troca em áreas de descanso, onde não há nós."
L.OPT_SECTION_WIDGET = "Widget"
L.OPT_SHOW = "Mostrar widget"
L.OPT_SHOW_TIP = "Mostra o widget flutuante com o rastreamento ativo e o próximo."
L.OPT_LOCK = "Bloquear posição"
L.OPT_LOCK_TIP = "Evita arrastar o widget sem querer."
L.OPT_PROGRESS = "Mostrar barra de progresso"
L.OPT_PROGRESS_TIP = "Mostra quanto tempo falta para a próxima troca."
L.OPT_MINIMAP_BUTTON = "Mostrar botão no minimapa"
L.OPT_MINIMAP_BUTTON_TIP = "Mostra um botão na borda do minimapa, com um menu para pausar, ocultar o widget ou abrir as opções."
L.OPT_SCALE = "Escala"
L.OPT_SCALE_TIP = "Tamanho do widget (0.5 a 2)."
L.OPT_SCALE_FMT = "%.2f"
L.OPT_RESET_POS = "Redefinir posição"
L.OPT_RESET_POS_TIP = "Devolve o widget à posição padrão, no centro da tela."
L.OPT_CHAT = "Mensagens no chat"
L.OPT_CHAT_TIP = "Imprime uma linha no chat quando a rotação é pausada, retomada ou reconfigurada. Os erros são sempre exibidos."

-- About window and minimap menu.
L.OPT_ABOUT = "Sobre o VeinAndBloom"
L.OPT_COMING = "O que vem por aí"
L.OPT_ABOUT_TIP = "A sua versão, o guia ilustrado e o que estamos preparando."
L.MENU_PAUSE = "Pausar"
L.MENU_RESUME = "Retomar"
L.MENU_HIDE = "Ocultar widget"
L.MENU_OPTIONS = "Opções"
L.TOOLTIP_MENU = "Clique: pausar, opções e mais"
L.OPT_POSITION = "Posição do widget"
