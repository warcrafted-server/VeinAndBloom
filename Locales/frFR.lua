local _, ns = ...
if GetLocale() ~= "frFR" then
    return
end
local L = ns.L

L.ADDON_NAME = "VeinAndBloom"

-- Tracking names, used only when the client does not report its own name.
L.KIND_HERB = "Trouver des herbes"
L.KIND_ORE = "Trouver des minerais"
L.KIND_TREASURE = "Trouver un trésor"

-- Widget states.
L.STATE_ROTATING = "Rotation"
L.STATE_PAUSED = "En pause"
L.STATE_FIXED = "Suivi fixe"
L.STATE_IDLE = "Aucune profession de récolte"

-- Why the rotation is waiting.
L.REASON_MANUAL = "Mis en pause manuellement"
L.REASON_COMBAT = "En combat"
L.REASON_DEAD = "Mort"
L.REASON_CASTING = "Incantation"
L.REASON_STEALTH = "Camouflé"
L.REASON_HOSTILE = "Cible hostile"
L.REASON_RESTING = "Repos"
L.REASON_LOOTING = "Fouille"
L.REASON_TAXI = "En vol"
L.REASON_MINIMAP = "Souris sur la minicarte"

-- Widget tooltip.
L.TOOLTIP_ACTIVE = "Actif : %s"
L.TOOLTIP_NEXT = "Suivant : %s dans %.1f s"
L.TOOLTIP_STATUS = "État : %s"
L.TOOLTIP_NONE = "aucun"
L.TOOLTIP_LEFT = "Clic gauche : mettre en pause ou reprendre"
L.TOOLTIP_RIGHT = "Clic droit : options"
L.TOOLTIP_WHEEL = "Molette : changer maintenant"
L.TOOLTIP_DRAG = "Glisser pour déplacer"
L.TOOLTIP_LOCKED = "Position verrouillée"

-- Chat messages.
L.MSG_PAUSED = "Rotation mise en pause."
L.MSG_RESUMED = "Rotation reprise."
L.MSG_INTERVAL = "Intervalle réglé sur %.1f s."
L.MSG_INTERVAL_RANGE = "L'intervalle doit être compris entre %.1f et %.1f secondes."
L.MSG_POSITION_RESET = "Position du widget réinitialisée."
L.MSG_COMBAT = "Indisponible en combat."
L.MSG_NO_PROFESSION = "Tu ne connais ni Herboristerie ni Minage : il n'y a rien à suivre."
L.MSG_SINGLE = "Seul %s est disponible : il reste actif sans rotation."
L.MSG_API_MISSING = "Ce client n'a pas d'API de suivi de la minicarte : VeinAndBloom reste désactivé."
L.MSG_UNKNOWN_COMMAND = "Commande inconnue : %s"
L.MSG_SHOWN = "Widget affiché."
L.MSG_HIDDEN = "Widget masqué."
L.MSG_LOCKED = "Widget verrouillé."
L.MSG_UNLOCKED = "Widget déverrouillé."

-- Slash command help.
L.HELP_HEADER = "Commandes :"
L.HELP_OPTIONS = "/vb - ouvrir les options"
L.HELP_TOGGLE = "/vb toggle - mettre en pause ou reprendre la rotation"
L.HELP_STATUS = "/vb status - affiche ce que fait la rotation"
L.HELP_SECONDS = "/vb <secondes> - régler l'intervalle (1,5 à 30)"
L.HELP_RESET = "/vb reset - réinitialiser la position du widget"
L.HELP_SHOW = "/vb show - afficher ou masquer le widget"
L.HELP_LOCK = "/vb lock - verrouiller ou déverrouiller le widget"
L.HELP_HELP = "/vb help - afficher cette aide"

-- Options panel.
L.OPT_SECTION_ROTATION = "Rotation"
L.OPT_PAUSED = "Rotation en pause"
L.OPT_PAUSED_TIP = "Arrête le changement automatique jusqu'à ce que tu le reprennes. Identique à un clic gauche sur le widget."
L.OPT_INTERVAL = "Intervalle de changement"
L.OPT_INTERVAL_TIP = "Secondes entre un suivi et le suivant (1,5 à 30). Des intervalles courts rafraîchissent la minicarte plus souvent."
L.OPT_SECONDS_FMT = "%.1f s"
L.OPT_TREASURE = "Inclure Trouver un trésor"
L.OPT_TREASURE_TIP = "Nains uniquement : ajoute Trouver un trésor à la rotation."
L.OPT_STEALTH = "Pause en camouflage"
L.OPT_STEALTH_TIP = "Ne change pas le suivi pendant que tu es camouflé ou en Rôder."
L.OPT_MINIMAP = "Pause quand la souris est sur la minicarte"
L.OPT_MINIMAP_TIP = "Conserve le suivi actuel pendant que tu lis les infobulles de la minicarte."
L.OPT_HOSTILE = "Pause avec une cible hostile"
L.OPT_HOSTILE_TIP = "Ne change pas tant qu'un ennemi vivant est ciblé : chaque changement déclenche le temps de recharge global."
L.OPT_RESTING = "Pause dans les villes et auberges"
L.OPT_RESTING_TIP = "Ne change pas dans les zones de repos, où il n'y a pas de ressources."
L.OPT_SECTION_WIDGET = "Widget"
L.OPT_SHOW = "Afficher le widget"
L.OPT_SHOW_TIP = "Affiche le widget flottant avec le suivi actif et le suivant."
L.OPT_LOCK = "Verrouiller la position"
L.OPT_LOCK_TIP = "Empêche de déplacer le widget par accident."
L.OPT_PROGRESS = "Afficher la barre de progression"
L.OPT_PROGRESS_TIP = "Affiche le temps restant avant le prochain changement."
L.OPT_MINIMAP_BUTTON = "Afficher le bouton de la minicarte"
L.OPT_MINIMAP_BUTTON_TIP = "Affiche un bouton au bord de la minicarte, avec un menu pour mettre en pause, masquer le widget ou ouvrir les options."
L.OPT_SCALE = "Échelle"
L.OPT_SCALE_TIP = "Taille du widget (0,5 à 2)."
L.OPT_SCALE_FMT = "%.2f"
L.OPT_RESET_POS = "Réinitialiser la position"
L.OPT_RESET_POS_TIP = "Replace le widget à sa position par défaut, au centre de l'écran."
L.OPT_CHAT = "Messages de chat"
L.OPT_CHAT_TIP = "Affiche une ligne dans le chat quand la rotation est mise en pause, reprise ou reconfigurée. Les erreurs sont toujours affichées."

-- About window and minimap menu.
L.OPT_ABOUT = "À propos de VeinAndBloom"
L.OPT_COMING = "À venir"
L.OPT_ABOUT_TIP = "Ta version, le guide illustré et ce que nous préparons."
L.MENU_PAUSE = "Mettre en pause"
L.MENU_RESUME = "Reprendre"
L.MENU_HIDE = "Masquer le widget"
L.MENU_OPTIONS = "Options"
L.TOOLTIP_MENU = "Clic : pause, options et plus"
L.OPT_POSITION = "Position du widget"
