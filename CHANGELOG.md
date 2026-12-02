# Changelog

Todos los cambios importantes de este proyecto se documentan en este archivo.

El formato está basado en [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/) y este proyecto se adhiere al [Versionado Semántico](https://semver.org/lang/es/).

## [Sin publicar]

### Cambiado

- Lint: luacheck ya no avisa de argumentos sin usar ni del `self` implícito (habituales en los callbacks de WoW).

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
