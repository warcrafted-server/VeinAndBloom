# VeinAndBloom

Addon para **World of Warcraft: Forever** que cambia solo entre **Buscar hierbas** y **Buscar minerales** en el minimapa, para que no se te escape ningún nodo. Con una sola profesión, deja ese rastreo siempre puesto.

[Guía con imágenes](https://campfire.techmarc.es/veinandbloom) · [CurseForge](https://www.curseforge.com/wow/addons/veinandbloom)

## Requisitos

- World of Warcraft: Forever (Interface 16001).
- Herboristería, Minería o las dos. No necesita ningún otro addon.

## Instalación

Desde la app de CurseForge, buscando «VeinAndBloom». A mano: copia la carpeta `VeinAndBloom` en `World of Warcraft\_forever_\Interface\AddOns\` y reinicia el juego.

## Uso

Al entrar aparece el **indicador**, un poco por debajo del personaje: en el centro, el rastreo activo; a los lados, hierbas y minerales; alrededor, un aro que se vacía hasta el siguiente cambio.

| En el indicador | Qué hace |
| --- | --- |
| Clic | Pausar o reanudar |
| Clic derecho | Opciones |
| Rueda del ratón | Cambiar ahora |
| Arrastrar | Moverlo |

El **botón del minimapa** abre un menú con lo mismo y con el diario del explorador.

## Diario del explorador

Lo que descubres mientras juegas se apunta solo y te da medallas y un rango. Si quieres, lo compartes desde el navegador y sellas tus medallas en la [web](https://campfire.techmarc.es/es/ranking). Se guarda en tu ordenador, en los ajustes del addon:

- Dónde están las hierbas, las vetas, los cofres y los objetos que abres; quién da y recoge cada misión y dónde se hace; los vendedores y los instructores, con lo que venden o enseñan y su precio; y qué botín lleva cada enemigo.
- Un número al azar para no contar dos veces lo tuyo.

Nunca se apunta tu cuenta, el reino, la hermandad, el chat ni nada de otros jugadores. Nada sale del ordenador hasta que copias el enlace y pulsas «Enviar» en la web, donde antes ves los datos y eliges si aparece el nombre de tu personaje. A los de tu hermandad y tu grupo que lleven el diario les llegan tu rango y el último resumen de la web, con los mensajes ocultos del juego.

Se apaga en las opciones, «Apuntar lo que descubro». Vale para todos los addons de Campfire que tengan el diario: comparten lo apuntado y solo trabaja uno.

Se para solo en combate, muerto, en ruta de vuelo, al despojar y al lanzar hechizos o recolectar. También en sigilo, con el ratón sobre el minimapa, con un enemigo cerca, mientras estás quieto y en ciudades y posadas; estas cinco se pueden quitar.

Cada cambio de rastreo bloquea los hechizos 1,5 segundos (el tiempo de reutilización global). El juego no deja evitarlo, así que VeinAndBloom cambia solo cuando no estorba.

**Conviene saber:** en este juego los dos rastreos son hechizos y no pueden estar activos a la vez, así que cada cambio gasta el tiempo de reutilización global (1,5 s). Por eso espera cuando puedes necesitar tus habilidades.

## Configuración

En **Esc > Opciones > AddOns > VeinAndBloom**: cada cuántos segundos cambia (de 1,5 a 30; 5 de fábrica), cuándo se para, Buscar tesoros (solo enanos), y el tamaño, el aro y el sitio del indicador. Se guarda en `VeinAndBloomDB`.

Como atajo, `/vb` abre las opciones y `/vb help` enseña los demás comandos.

## Idiomas

El diario está en español e inglés. Lo demás, en 10 idiomas: inglés (enUS), español de España (esES), español de Latinoamérica (esMX), francés (frFR), alemán (deDE), portugués de Brasil (ptBR), ruso (ruRU), coreano (koKR), chino simplificado (zhCN) y chino tradicional (zhTW). Si falta una traducción, se muestra el texto en inglés.

## Desarrollo

- `python tests/run.py` pasa las pruebas (necesita `pip install lupa`) y `luacheck .` revisa el código.
- `python tools/toc_dev.py` genera `VeinAndBloomDev.toc`, para enlazar este repositorio como `AddOns\VeinAndBloomDev`. Hay que repetirlo si cambia la lista de archivos. No actives a la vez esa copia y la publicada.
- `Campfire.lua`, `CampfireDiary.lua` y `Media/CampfireMedals.blp` son iguales en todos los addons que llevan el diario: el original y sus pruebas están en `addon-kit`. `CampfireNews.lua` lo genera `tools/diario.py` de Uniframe al preparar cada versión.
- Al subir un tag `vX.Y.Z`, GitHub empaqueta el addon con [BigWigsMods/packager](https://github.com/BigWigsMods/packager) y lo publica.

## Créditos y licencia

**VeinAndBloom** está desarrollado y mantenido por **WarCrafted**.
Copyright (C) 2026 WarCrafted.

Licencia [WNCL-1.0](LICENSE): puedes usarlo, estudiarlo, modificarlo y compartirlo gratis con fines no comerciales. Venderlo o cualquier uso comercial requiere permiso por escrito.

Las copias y los forks deben conservar esta atribución y enlazar a https://github.com/warcrafted-server/VeinAndBloom.

### Material de terceros

Este proyecto no contiene material de terceros.
