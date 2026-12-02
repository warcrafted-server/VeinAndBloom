# VeinAndBloom — descripción de CurseForge / CurseForge description

Texto para pegar en la descripción del proyecto: primero inglés y después español. Se actualiza en cada versión publicada.
Paste into the project description: English first, then Spanish. Updated on every release.

---

<!-- ===== COPIAR DESDE AQUÍ / COPY FROM HERE ===== -->

**Herbs and veins, one after the other.** VeinAndBloom alternates Find Herbs and Find Minerals on the minimap automatically, so you stop missing nodes while you gather in World of Warcraft: Forever.

> **Early release.** Tested in game, but young. Please report anything odd.
>
> **Good to know:** in Classic, Find Herbs and Find Minerals are spells, so every switch triggers the global cooldown (1.5 s). The rotation pauses itself in combat, and you can pause it with a left click whenever you need your abilities.

## What it does

- **Alternates Find Herbs and Find Minerals** on the minimap, every 1.5 to 30 seconds (2.5 by default). It switches through the minimap tracking API, matching each tracking by spell ID, and never casts spells from scripts or macros: no cut sounds, no `ADDON_ACTION_BLOCKED`.
- **One profession?** If you only know Herbalism or Mining, that tracking stays fixed.
- **Pauses on its own** in combat, dead or ghost, on a flight path, with the loot window open and while casting or channelling (including gathering). Optional pauses while stealthed and while the mouse is over the minimap.
- **Optional Find Treasure** in the rotation (dwarves only).
- **Floating widget:** the active tracking icon, the next one in a small icon a progress bar and a status line with the seconds left or why it is paused. Left-click to pause or resume (the icon turns grey), right-click for the options, mouse wheel to switch immediately. Drag it where you like and lock it there.
- **Options panel** in Options > AddOns > VeinAndBloom, with tooltips for every setting.
- **Commands:** `/vb` or `/veinandbloom` opens the options; `toggle`, `status`, `reset`, `show`, `lock`, `help`, and a number of seconds (for example `/vb 5`) to set the interval.
- **10 languages:** English, Spanish (Spain and Latin America), French, German, Brazilian Portuguese, Russian, Korean, Simplified Chinese and Traditional Chinese.

### License

Free for non-commercial use under WNCL-1.0. Source: https://github.com/warcrafted-server/VeinAndBloom

---

**Hierbas y vetas, una detrás de otra.** VeinAndBloom alterna Buscar hierbas y Buscar minerales en el minimapa automáticamente, para que no se te escapen los nodos mientras recoges en World of Warcraft: Forever.

> **Versión temprana.** Probada en el juego, pero joven. Cuéntanos cualquier cosa rara.
>
> **Conviene saber:** en Classic, Buscar hierbas y Buscar minerales son hechizos, así que cada cambio activa el tiempo de reutilización global (1,5 s). La rotación se pausa sola en combate, y puedes pausarla con un clic izquierdo cuando necesites tus habilidades.

## Qué hace

- **Alterna Buscar hierbas y Buscar minerales** en el minimapa, cada 1,5 a 30 segundos (2,5 por defecto). Cambia con la API de rastreo del minimapa, identificando cada rastreo por su Spell ID, y nunca lanza hechizos desde scripts ni macros: no corta sonidos ni provoca `ADDON_ACTION_BLOCKED`.
- **¿Solo una profesión?** Si solo sabes Herboristería o Minería, ese rastreo se queda fijo.
- **Se pausa sola** en combate, muerto o fantasma, en ruta de vuelo, con la ventana de botín abierta y al lanzar o canalizar un hechizo (incluye recolectar). Pausa opcional en sigilo y con el ratón sobre el minimapa.
- **Buscar tesoros opcional** en la rotación (solo enanos).
- **Widget flotante:** el icono del rastreo activo, el siguiente en un icono pequeño una barra de progreso y una línea de estado con los segundos que faltan o el motivo de la pausa. Clic izquierdo para pausar o reanudar (el icono se pone en gris), clic derecho para las opciones, rueda del ratón para cambiar al momento. Arrástralo donde quieras y bloquéalo ahí.
- **Panel de opciones** en Opciones > AddOns > VeinAndBloom, con tooltips para todos los ajustes.
- **Comandos:** `/vb` o `/veinandbloom` abre las opciones; `toggle`, `status`, `reset`, `show`, `lock`, `help` y un número de segundos (por ejemplo `/vb 5`) para el intervalo.
- **10 idiomas:** inglés, español (España y Latinoamérica), francés, alemán, portugués de Brasil, ruso, coreano, chino simplificado y chino tradicional.

### Licencia

Gratis para uso no comercial bajo WNCL-1.0. Código: https://github.com/warcrafted-server/VeinAndBloom

<!-- ===== HASTA AQUÍ / TO HERE ===== -->

## Ficha del proyecto

Datos para crear el proyecto en CurseForge, con el mismo criterio que FishForever (comprobado en su ficha publicada).

| Campo | Valor |
| --- | --- |
| Nombre | `VeinAndBloom` (la URL quedará `curseforge.com/wow/addons/veinandbloom`) |
| Clase | Addons |
| Categoría principal | Professions |
| Categorías adicionales | Map & Minimap, HUDs (comprobar que aparecen con ese nombre en el desplegable) |
| Sabor (flavor) | Forever |
| Versión de juego | 1.60.1 (la misma que usa FishForever) |
| Licencia | Custom License: pegar el texto completo de `LICENSE` |
| Logo | `docs/img/logo.png` (400x400) |
| Descripción | El bloque entre «COPIAR DESDE AQUÍ» y «HASTA AQUÍ» de este archivo |
| Enlace al código | https://github.com/warcrafted-server/VeinAndBloom |

Resumen (summary), una línea en inglés:

```
Auto-switches Find Herbs and Find Minerals for WoW Forever, with a small widget that shows the active tracking and the time to the next switch.
```

Después de crearlo: copiar el **Project ID** (columna derecha de la página del proyecto) para `## X-Curse-Project-ID` del `.toc`, y crear un token en tu cuenta de CurseForge (apartado «API tokens»; si ya tienes el de FishForever, sirve el mismo) para el secreto `CF_API_KEY` del repo de GitHub.
