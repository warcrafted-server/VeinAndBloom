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

El **botón del minimapa** abre un menú con lo mismo.

Se para solo en combate, muerto, en ruta de vuelo, al despojar y al lanzar hechizos o recolectar. También en sigilo, con el ratón sobre el minimapa, con un enemigo cerca, mientras estás quieto y en ciudades y posadas; estas cinco se pueden quitar.

Cada cambio de rastreo bloquea los hechizos 1,5 segundos (el tiempo de reutilización global). El juego no deja evitarlo, así que VeinAndBloom cambia solo cuando no estorba.

**Conviene saber:** en este juego los dos rastreos son hechizos y no pueden estar activos a la vez, así que cada cambio gasta el tiempo de reutilización global (1,5 s). Por eso espera cuando puedes necesitar tus habilidades.

## Configuración

En **Esc > Opciones > AddOns > VeinAndBloom**: cada cuántos segundos cambia (de 1,5 a 30; 5 de fábrica), cuándo se para, Buscar tesoros (solo enanos), y el tamaño, el aro y el sitio del indicador. Se guarda en `VeinAndBloomDB`.

Como atajo, `/vb` abre las opciones y `/vb help` enseña los demás comandos.

## Idiomas

Incluye 10 idiomas: inglés (enUS), español de España (esES), español de Latinoamérica (esMX), francés (frFR), alemán (deDE), portugués de Brasil (ptBR), ruso (ruRU), coreano (koKR), chino simplificado (zhCN) y chino tradicional (zhTW). Si falta una traducción, se muestra el texto en inglés.

## Desarrollo

- `python tests/run.py` pasa las pruebas (necesita `pip install lupa`) y `luacheck .` revisa el código.
- `python tools/toc_dev.py` genera `VeinAndBloomDev.toc`, para enlazar este repositorio como `AddOns\VeinAndBloomDev`. Hay que repetirlo si cambia la lista de archivos. No actives a la vez esa copia y la publicada.
- Al subir un tag `vX.Y.Z`, GitHub empaqueta el addon con [BigWigsMods/packager](https://github.com/BigWigsMods/packager) y lo publica.

## Créditos y licencia

**VeinAndBloom** está desarrollado y mantenido por **WarCrafted**.
Copyright (C) 2026 WarCrafted.

Licencia [WNCL-1.0](LICENSE): puedes usarlo, estudiarlo, modificarlo y compartirlo gratis con fines no comerciales. Venderlo o cualquier uso comercial requiere permiso por escrito.

Las copias y los forks deben conservar esta atribución y enlazar a https://github.com/warcrafted-server/VeinAndBloom.

### Material de terceros

Este proyecto no contiene material de terceros.
