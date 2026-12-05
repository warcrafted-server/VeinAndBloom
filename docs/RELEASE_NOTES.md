## 0.3.0 (2026-12-05)

### Added
- Minimap button with the addon logo (grey while paused): left-click pauses or resumes, right-click opens the options, drag it around the minimap; it can be hidden in the options.
- Pause while a living hostile target is selected and in cities and inns (resting areas), both on by default: every switch triggers the global cooldown.
- Error log for VeinAndBloom's own Lua errors: `/vb errors` shows them, `/vb errors clear` empties it.

### Changed
- New widget look: round astrolabe with a ring in the colour of the active material that empties until the next switch, the next tracking on a side gem, and a smooth cross-fade between icons.
- Switching no longer plays the tracking click, and the action bars no longer flash the global cooldown it causes.
- The text under the widget only appears when the rotation is waiting, with the reason.

## 0.3.0 (2026-12-05)

### Añadido
- Botón en el minimapa con el logo del addon (gris en pausa): clic izquierdo pausa o reanuda, clic derecho abre las opciones, se arrastra alrededor del minimapa y se puede ocultar en las opciones.
- Pausa con un objetivo hostil vivo seleccionado y en ciudades y posadas (zonas de descanso), activadas por defecto: cada cambio activa el tiempo de reutilización global.
- Registro de los errores de Lua propios: `/vb errors` los muestra y `/vb errors clear` lo vacía.

### Cambiado
- Nuevo aspecto del widget: astrolabio redondo con un aro del color del material activo que se vacía hasta el siguiente cambio, el siguiente rastreo en una gema lateral y fundido suave entre iconos.
- Al cambiar ya no suena el clic del rastreo y las barras de acción no muestran el destello del tiempo de reutilización global.
- El texto bajo el widget solo aparece cuando la rotación espera, con el motivo.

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
