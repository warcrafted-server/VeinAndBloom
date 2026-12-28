# Changelog

Todos los cambios importantes de este proyecto se documentan en este archivo.

El formato está basado en [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/) y este proyecto se adhiere al [Versionado Semántico](https://semver.org/lang/es/).

## [Sin publicar]

### Añadido

- Fijar hierbas o minerales: deja de alternar y el material fijado se mantiene entre sesiones. Está terminado y apagado (`ns.CAN_PIN` en `Core.lua`); sale con la 0.5.0.

## [0.4.0] - 2026-12-28

Menor: diario del explorador.

### Añadido

- Diario del explorador: hierbas, vetas, cofres, misiones, vendedores, instructores y botín se apuntan solos y dan medallas de bronce, plata y oro y un rango. Se abre desde el botón del minimapa. Si el jugador quiere, lo comparte desde el navegador y sella sus medallas en la web. Es el mismo módulo que llevan otros addons de Campfire (`Campfire.lua`, `CampfireDiary.lua`, `Media/CampfireMedals.blp` y `Media/CampfireHeader.blp`; el original, en `addon-kit`): si hay varios, trabaja uno y todos guardan lo mismo.
- Aviso de versión nueva: si alguien de tu hermandad o de tu grupo lleva una más nueva, sale un punto en el botón del minimapa y se dice cuál al pasar el ratón. Solo viaja el número de versión, entre jugadores, y se apaga en las opciones.
- En la ventana de la guía, segunda dirección para copiar: la de las sugerencias de la web, con el addon ya elegido.

### Cambiado
- En la lista de addons del juego, todos los de Campfire Addons salen juntos, y al pasar el ratón por encima se ve la dirección de la web.

## [0.3.0] - 2026-12-27

Menor: indicador nuevo, menú en el minimapa y pausas más listas.

### Añadido

- Botón en el borde del minimapa (en gris durante la pausa), con un menú para pausar, ocultar el indicador, ver lo que viene y abrir las opciones. Se puede arrastrar y quitar. Si Uniframe guarda los iconos del minimapa, su opción y esta son la misma.
- Se para solo cuando puedes necesitar tus hechizos, porque cada cambio los bloquea 1,5 segundos (tiempo de reutilización global): con un enemigo vivo seleccionado, bajo el ratón o delante; yendo a pie, con enemigos agresivos a la vista (placas de nombre activadas); y mientras estás quieto. También en ciudades y posadas. Cada pausa se puede quitar.
- «Lo que viene»: lo primero de las opciones abre una ventana con la versión que tienes, la guía de la web y una lista corta de lo que estamos preparando.
- VeinAndBloom también está en el menú de addons del minimapa del juego.
- Pruebas automáticas (`tests/run.py`), que se pasan en cada subida.

### Cambiado

- Indicador nuevo: hierbas a la izquierda, minerales a la derecha y el activo iluminado, con un aro de su color que se vacía hasta el siguiente cambio. El texto de debajo solo sale cuando está esperando, con el motivo.
- Las opciones usan las filas del juego, en Opciones > AddOns, como las de cualquier otra página.
- Al cambiar de rastreo ya no suena el clic, y las barras de acción no enseñan el destello del tiempo de reutilización global (el tiempo sigue existiendo).
- El intervalo de fábrica pasa de 2,5 a 5 segundos, para no gastar tanto tiempo de reutilización. Quien ya lo tenía conserva el suyo.
- Icono nuevo, flor y pico cruzados.

### Corregido

- El botón del minimapa sigue al ratón aunque el minimapa tenga otra escala.
- Los nombres de las opciones caben enteros en su fila, en todos los idiomas.

## [0.2.1] - 2026-12-02

### Cambiado

- Lint: luacheck ya no avisa del `self` implícito sin usar en los métodos.

## [0.2.0] - 2026-12-02

### Añadido

- Línea de estado bajo el widget: segundos hasta el siguiente cambio, motivo de la pausa o «En pausa».
- Comando `/vb status`, que escribe en el chat el estado, el rastreo activo y el siguiente.

### Cambiado

- El widget aparece por defecto en el centro de la pantalla: bajo el minimapa quedaba tapado por los rastreadores de misiones.

### Corregido

- Las casillas del panel de opciones se veían deformadas.

## [0.1.0] - 2026-12-02

### Añadido

- Alternancia automática de **Buscar hierbas** y **Buscar minerales** usando la API de rastreo del minimapa (`C_Minimap.SetTracking`), con los rastreos identificados por Spell ID (2383, 2580 y 2481) y sin `CastSpellByName` ni macros: no corta los sonidos del juego ni provoca `ADDON_ACTION_BLOCKED`.
- Intervalo de cambio configurable de 1,5 a 30 segundos (2,5 por defecto).
- Rastreo fijo cuando solo se conoce una de las dos profesiones.
- **Buscar tesoros** opcional dentro de la rotación (solo enanos).
- Pausas automáticas en combate, muerto o fantasma, ruta de vuelo, botín abierto y al lanzar o canalizar un hechizo (incluye recolectar).
- Pausa opcional en sigilo y con el ratón sobre el minimapa.
- Widget flotante con el icono del rastreo activo, el icono pequeño del siguiente, barra de progreso y tooltip: clic izquierdo para pausar (el icono se pone en gris), clic derecho para las opciones, rueda para cambiar al momento, arrastrable y bloqueable.
- Panel de opciones en **Opciones > AddOns > VeinAndBloom** con tooltips para todos los ajustes.
- Comandos `/vb` y `/veinandbloom`: `toggle`, `reset`, `show`, `lock`, `help` y un número de segundos para el intervalo.
- Ajustes guardados en las SavedVariables `VeinAndBloomDB`.
- 10 idiomas: enUS, esES, esMX, frFR, deDE, ptBR, ruRU, koKR, zhCN y zhTW.
