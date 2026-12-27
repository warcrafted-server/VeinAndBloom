# Changelog

Todos los cambios importantes de este proyecto se documentan en este archivo.

El formato está basado en [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/) y este proyecto se adhiere al [Versionado Semántico](https://semver.org/lang/es/).

## [Sin publicar]

### Añadido

- Fijar hierbas o minerales con `/vb pin herb|ore|off`: deja de alternar y el material fijado se mantiene entre sesiones. Clic izquierdo en el widget (o `/vb toggle`) lo suelta y vuelve a alternar.

### Cambiado

- Icono nuevo, flor y pico cruzados, en el minimapa y en la lista de addons.
- El botón del minimapa tiene nombre, para que lo reconozcan los addons que recogen los iconos.
- El deslizador de las opciones usa las piezas del juego en lugar del recuadro gris plano.
- El widget muestra hierbas a la izquierda y minerales a la derecha: el activo iluminado y el otro en gris. Clic en uno para fijarlo (candado en el centro) y otra vez para soltarlo; clic en el centro para volver a alternar o pausar.

## [0.3.0] - 2026-12-05

### Añadido

- Registro de errores propios: los errores de Lua de VeinAndBloom se guardan agrupados en `VeinAndBloomErrors` (SavedVariables), se avisa una vez por sesión y se consultan con `/vb errors` (`/vb errors clear` para vaciarlo).
- Botón en el borde del minimapa con el logo del addon (en gris durante la pausa): clic izquierdo pausa o reanuda, clic derecho abre las opciones, se puede arrastrar alrededor del minimapa y ocultar desde las opciones.
- Pausa con un objetivo hostil vivo seleccionado y pausa en ciudades y posadas (zonas de descanso), activadas por defecto: cada cambio activa el tiempo de reutilización global.

### Cambiado

- Al cambiar de rastreo ya no suena el clic: se silencia solo ese sonido durante el cambio.
- Las barras de acción ya no muestran el destello del tiempo de reutilización global que provoca cada cambio de rastreo (el tiempo sigue existiendo; solo se oculta su dibujo).
- Nuevo aspecto del widget: disco oscuro con sombra y el icono redondo sin el bisel cuadrado, un aro fino del color del material activo (verde hierbas, cobre minerales, dorado tesoros) que se vacía hasta el siguiente cambio y queda quieto en gris mientras espera, y fundido con un leve pulso al cambiar de icono.
- El texto bajo el widget ya no muestra los segundos: solo aparece cuando la rotación espera, con el motivo.
- Rediseño visual del widget como astrolabio dual de relevo con texturas originales en `Media/`: dial principal con doble anillo giratorio con inercia, cometa luminoso siguiendo el arco de progreso, puente lateral metálico con conducto de luz que conecta con la gema del siguiente rastreo, chispa viajera y deslizamiento del icono al alternar, glifo de pausa centrado, placa inferior integrada para el estado y tooltip coloreado por material y estado.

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
