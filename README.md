# VeinAndBloom

VeinAndBloom es un addon para **World of Warcraft: Forever** que alterna automáticamente **Buscar hierbas** y **Buscar minerales** en el minimapa. Si tienes las dos profesiones activas, va cambiando de un rastreo al otro cada pocos segundos para que no se te escapen ni las plantas ni las vetas; si solo tienes una, deja ese rastreo fijo.

El cambio se hace con la API de rastreo del minimapa (`C_Minimap.SetTracking`), identificando cada rastreo por su **Spell ID** (2383, 2580 y 2481), nunca con `CastSpellByName` ni con macros. Por eso no corta los sonidos del juego ni provoca `ADDON_ACTION_BLOCKED`.

> **Versión 0.1.0, todavía sin probar en el juego.** Está pensada para el cliente 1.16 de Forever (Interface 16001). Si algo falla, el panel de opciones es el primer sitio donde mirar.

## Requisitos

- **World of Warcraft: Forever** (cliente 1.16, Interface 16001).
- **Herboristería** y/o **Minería**. Con una sola profesión el rastreo se queda fijo; con ninguna, el addon no tiene nada que hacer.
- Opcional: **Buscar tesoros** (solo enanos), que se puede añadir a la rotación desde las opciones.

## Instalación

**CurseForge:** pendiente de publicar.

**Manual:**

1. Descarga o copia la carpeta `VeinAndBloom` en `World of Warcraft\_forever_\Interface\AddOns\`.
2. Reinicia el juego para que el addon aparezca en la lista (un addon nuevo no se carga con `/reload`).

## Uso

### El widget flotante

Al entrar al juego aparece un pequeño widget en el centro de la pantalla, un poco por debajo del personaje, con:

- El **icono redondo del rastreo activo**, que se funde suavemente con el nuevo en cada cambio. Si está en pausa, se ve en gris.
- El **icono pequeño del siguiente rastreo**, cuando la rotación está en marcha.
- Un **aro** alrededor del icono, del color del material activo (verde hierbas, cobre minerales, dorado tesoros), que se vacía hasta el siguiente cambio; se queda quieto y en gris mientras la rotación espera.
- Una **línea de estado** debajo que solo aparece cuando la rotación espera, con el motivo (En combate, Objetivo hostil, Descansando…) o «Pausado manualmente».
- Un **tooltip** al pasar el ratón con el rastreo activo, el siguiente, el estado y los controles disponibles.

Controles con el ratón:

| Acción | Efecto |
| --- | --- |
| Clic izquierdo | Pausa o reanuda la rotación (el icono se pone en gris al pausar). |
| Clic derecho | Abre las opciones del addon. |
| Rueda del ratón | Cambia de rastreo al momento (hacia arriba el siguiente, hacia abajo el anterior). No funciona en combate. |
| Arrastrar con el botón izquierdo | Mueve el widget. |

Con la posición bloqueada (opción o `/vb lock`) el widget no se puede arrastrar.

La rotación se pausa sola mientras estás **en combate**, **muerto o fantasma**, **en una ruta de vuelo**, con la **ventana de botín abierta** o **lanzando o canalizando** un hechizo (incluye recolectar). Opcionalmente también se pausa si estás **en sigilo**, si tienes el **ratón sobre el minimapa**, si tienes seleccionado un **enemigo vivo** o si estás en una **ciudad o posada**; todas vienen activadas.

Cada cambio de rastreo activa el **tiempo de reutilización global** (1,5 s), porque en Classic Buscar hierbas y Buscar minerales son hechizos y no pueden estar activos a la vez. Por eso el addon evita cambiar cuando es probable que necesites tus habilidades.

El addon también coloca un **botón en el borde del minimapa**: con el clic izquierdo pausa o reanuda la rotación y con el derecho abre las opciones; se puede arrastrar alrededor del minimapa y ocultar desde las opciones.

### Comandos

Los comandos son `/vb` y `/veinandbloom` (equivalentes).

| Comando | Efecto |
| --- | --- |
| `/vb` | Abre las opciones. |
| `/vb toggle` | Pausa o reanuda la rotación. |
| `/vb status` | Escribe en el chat el estado, el rastreo activo y el siguiente. |
| `/vb 5` | Cambia el intervalo a 5 segundos (admite de 1,5 a 30). |
| `/vb reset` | Devuelve el widget a su posición por defecto. |
| `/vb show` | Muestra u oculta el widget. |
| `/vb lock` | Bloquea o desbloquea la posición del widget. |
| `/vb errors` | Muestra los últimos errores de Lua del addon (`/vb errors clear` los borra). |
| `/vb help` | Muestra la ayuda en el chat. |

## Configuración

Las opciones están en **Opciones > AddOns > VeinAndBloom** (o con clic derecho en el widget, o `/vb`). Todas las casillas y deslizadores tienen tooltip.

### Rotación

- **Rotación pausada:** detiene el cambio automático hasta que la reanudes. Es lo mismo que el clic izquierdo en el widget.
- **Intervalo de cambio:** segundos entre un rastreo y el siguiente, de 1,5 a 30 (2,5 por defecto). Los intervalos cortos refrescan el minimapa más a menudo.
- **Incluir Buscar tesoros:** solo enanos; añade Buscar tesoros a la rotación.
- **Pausar en sigilo:** no cambia el rastreo mientras estás en sigilo o en acecho.
- **Pausar con el ratón sobre el minimapa:** mantiene el rastreo actual mientras lees los tooltips del minimapa.
- **Pausar con un objetivo hostil:** no cambia mientras tengas seleccionado un enemigo vivo.
- **Pausar en ciudades y posadas:** no cambia en zonas de descanso, donde no hay nodos.

### Widget

- **Mostrar widget:** muestra u oculta el widget flotante.
- **Bloquear posición:** evita moverlo sin querer al arrastrarlo.
- **Mostrar barra de progreso:** muestra el anillo con lo que queda para el siguiente cambio.
- **Escala:** tamaño del widget, de 0,5 a 2.
- **Restablecer posición:** lo devuelve a su sitio, en el centro de la pantalla.

### Chat

- **Mensajes en el chat:** avisa cuando la rotación se pausa, se reanuda o se reconfigura. Los errores se muestran siempre.

Los ajustes se guardan en las SavedVariables `VeinAndBloomDB`.

## Idiomas

Incluye 10 idiomas: inglés (enUS), español de España (esES), español de Latinoamérica (esMX), francés (frFR), alemán (deDE), portugués de Brasil (ptBR), ruso (ruRU), coreano (koKR), chino simplificado (zhCN) y chino tradicional (zhTW). Si falta una traducción, se muestra el texto en inglés.

## Desarrollo

La carpeta `AddOns\VeinAndBloomDev` es un **junction** a la raíz de este repositorio, para probar los cambios sin el empaquetado de por medio.

- Ejecuta `python tools/toc_dev.py` para generar `VeinAndBloomDev.toc` a partir de `VeinAndBloom.toc`. Ese archivo está ignorado por git.
- Vuelve a ejecutarlo si cambia la lista de archivos del `.toc`.
- No tengas activas a la vez la copia de desarrollo y la publicada: comparten las SavedVariables `VeinAndBloomDB`.

Para publicar, sube un tag `vX.Y.Z`; el workflow de GitHub empaqueta el addon con [BigWigsMods/packager](https://github.com/BigWigsMods/packager).

## Créditos y licencia

**VeinAndBloom** está desarrollado y mantenido por **WarCrafted**.
Copyright (C) 2026 WarCrafted.

Licencia [WNCL-1.0](LICENSE): puedes usarlo, estudiarlo, modificarlo y compartirlo gratis con fines no comerciales. Venderlo o cualquier uso comercial requiere permiso por escrito.

Las copias y los forks deben conservar esta atribución y enlazar a https://github.com/warcrafted-server/VeinAndBloom.

### Material de terceros

Este proyecto no contiene material de terceros.
