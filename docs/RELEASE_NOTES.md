## 0.4.0 (2026-12-28)

### Added
- **Explorer's Diary.** The herbs and ore you gather now earn you medals: bronze, silver and gold, for each trade and for each zone. Chests, quests, vendors, trainers and loot count too. Open it from the minimap button.
- **Ranks,** from Explorer to Legend of Azeroth. Others in your guild and group who have the diary see yours when they point at you.
- **Zones of the week.** Every Wednesday, two zones we know little about are worth double.
- **Share it and seal your medals.** Copy the link, look at the data in your browser, press Send, and paste the code you get back into the diary. On the website you will find your ranking, and which nodes you were the first to find.
- A dot on the minimap button when there is a newer version of VeinAndBloom.

Nothing leaves your computer until you send it. Only places, quests, prices and loot are noted, never your account, realm, guild, chat or other players. Turn it off in Options > AddOns > VeinAndBloom.

## 0.4.0 (2026-12-28) · Español

### Añadido
- **Diario del explorador.** Las hierbas y los minerales que recoges ahora te dan medallas: de bronce, plata y oro, por oficio y por zona. También cuentan cofres, misiones, vendedores, instructores y botín. Se abre desde el botón del minimapa.
- **Rangos,** de Explorador a Leyenda de Azeroth. Los de tu hermandad y tu grupo que tengan el diario ven el tuyo al señalarte.
- **Zonas de la semana.** Cada miércoles, dos zonas de las que sabemos poco valen el doble.
- **Compártelo y sella tus medallas.** Copia el enlace, mira los datos en tu navegador, pulsa Enviar y pega en el diario el código que te da. En la web tienes tu puesto en el ranking y las vetas y hierbas que encontraste antes que nadie.
- Un punto en el botón del minimapa cuando hay una versión más nueva de VeinAndBloom.

Nada sale de tu ordenador hasta que tú lo envías. Solo se apuntan sitios, misiones, precios y botín, nunca tu cuenta, reino, hermandad, chat ni otros jugadores. Se apaga en Opciones > AddOns > VeinAndBloom.

## 0.3.0 (2026-12-27)

### Added
- **Minimap button** with a menu: pause, hide the widget, options and what's coming.
- **Your spells stay ready:** it waits with an enemy nearby, while you stand still, and in cities and inns.
- **What's coming:** first button in the options, with the illustrated guide.

### Changed
- **New widget:** herbs on the left, ore on the right, and a ring that empties until the next switch.
- **Options with the game's own look,** in Options > AddOns.
- **Quiet switches:** no click, and the action bars no longer flash.
- It now switches every 5 seconds by default instead of 2.5. Your own setting is kept.
- New icon.

## 0.3.0 (2026-12-27) · Español

### Añadido
- **Botón en el minimapa** con un menú: pausar, ocultar el indicador, opciones y lo que viene.
- **Tus hechizos, siempre listos:** espera con un enemigo cerca, mientras estás quieto y en ciudades y posadas.
- **Lo que viene:** el primer botón de las opciones, con la guía con imágenes.

### Cambiado
- **Indicador nuevo:** hierbas a la izquierda, minerales a la derecha y un aro que se vacía hasta el siguiente cambio.
- **Opciones con el aspecto del juego,** en Opciones > AddOns.
- **Cambios sin ruido:** ya no suena el clic ni parpadean las barras de acción.
- De fábrica cambia cada 5 segundos en vez de cada 2,5. Si lo tenías ajustado, se queda como estaba.
- Icono nuevo.

## 0.2.1 (2026-12-02)

### Changed
- Internal maintenance of the code checks. Nothing changes in game.

## 0.2.1 (2026-12-02)

### Cambiado
- Mantenimiento interno de las comprobaciones del código. Nada cambia en el juego.

## 0.2.0 (2026-12-02)

### Added
- Status line under the widget: seconds to the next switch, why it is paused, or "Paused".
- `/vb status` prints the state, the active tracking and the next one in the chat.

### Changed
- The widget now starts in the centre of the screen: below the minimap it was hidden by quest trackers.

### Fixed
- The check boxes in the options panel looked distorted.

## 0.2.0 (2026-12-02)

### Añadido
- Línea de estado bajo el widget: segundos hasta el siguiente cambio, motivo de la pausa o «En pausa».
- `/vb status` escribe en el chat el estado, el rastreo activo y el siguiente.

### Cambiado
- El widget aparece por defecto en el centro de la pantalla: bajo el minimapa quedaba tapado por los rastreadores de misiones.

### Corregido
- Las casillas del panel de opciones se veían deformadas.

## 0.1.0 (2026-12-02)

### Added

- Automatically alternates **Find Herbs** and **Find Minerals** on the minimap, identifying each tracking by spell ID (2383, 2580 and 2481) through `C_Minimap.SetTracking`. It never uses `CastSpellByName` or macros, so it does not cut game sounds or trigger `ADDON_ACTION_BLOCKED`.
- Switch interval from 1.5 to 30 seconds (2.5 by default). If you only know one gathering profession, that tracking stays fixed.
- Optional **Find Treasure** in the rotation (dwarves only).
- Pauses itself in combat, dead or ghost, on a flight path, with the loot window open and while casting or channelling (including gathering). Optional pauses while stealthed and while the mouse is over the minimap.
- Floating widget with the active tracking icon, the next one in a small icon, a progress bar and a tooltip. Left-click pauses or resumes (the icon turns grey), right-click opens the options, the mouse wheel switches immediately, and it can be dragged or locked.
- Options panel in **Options > AddOns > VeinAndBloom**, with tooltips for every setting.
- `/vb` and `/veinandbloom` commands: `toggle`, `reset`, `show`, `lock`, `help` and a number of seconds for the interval.
- Settings saved in the `VeinAndBloomDB` SavedVariables.
- 10 languages: enUS, esES, esMX, frFR, deDE, ptBR, ruRU, koKR, zhCN and zhTW.

## 0.1.0 (2026-12-02)

### Añadido

- Alterna automáticamente **Buscar hierbas** y **Buscar minerales** en el minimapa, identificando cada rastreo por su Spell ID (2383, 2580 y 2481) con `C_Minimap.SetTracking`. Nunca usa `CastSpellByName` ni macros, así que no corta los sonidos del juego ni provoca `ADDON_ACTION_BLOCKED`.
- Intervalo de cambio de 1,5 a 30 segundos (2,5 por defecto). Si solo conoces una profesión de recolección, ese rastreo se queda fijo.
- **Buscar tesoros** opcional dentro de la rotación (solo enanos).
- Se pausa sola en combate, muerto o fantasma, en ruta de vuelo, con la ventana de botín abierta y al lanzar o canalizar un hechizo (incluye recolectar). Pausa opcional en sigilo y con el ratón sobre el minimapa.
- Widget flotante con el icono del rastreo activo, el siguiente en un icono pequeño, barra de progreso y tooltip. El clic izquierdo pausa o reanuda (el icono se pone en gris), el clic derecho abre las opciones, la rueda cambia al momento, y se puede arrastrar o bloquear.
- Panel de opciones en **Opciones > AddOns > VeinAndBloom**, con tooltips para todos los ajustes.
- Comandos `/vb` y `/veinandbloom`: `toggle`, `reset`, `show`, `lock`, `help` y un número de segundos para el intervalo.
- Ajustes guardados en las SavedVariables `VeinAndBloomDB`.
- 10 idiomas: enUS, esES, esMX, frFR, deDE, ptBR, ruRU, koKR, zhCN y zhTW.
