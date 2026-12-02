# TODO

## Alta

- [x] Crear el proyecto en CurseForge (ID 1846283).
- [x] Añadir `## X-Curse-Project-ID` al `.toc` y el secreto `CF_API_KEY` en GitHub.
- [ ] Añadir el remoto git y hacer el primer push (con aprobación).
- [ ] Publicar la 0.2.0 como primera versión (remoto, push y tag `v0.2.0`, con aprobación) cuando estén el ID de CurseForge y `CF_API_KEY`.

## Media (0.3.0)

Probado en el juego el 2026-12-02: funciona, pero cada cambio activa el GCD de 1,5 s (Buscar hierbas/minerales son hechizos) y las barras de acción quedan bloqueadas. En Forever los dos rastreos **no** pueden estar activos a la vez (al activar uno se apaga el otro), así que el GCD no se puede evitar: solo elegir cuándo cambiar.

- [ ] Opción «No cambiar con un objetivo hostil» (`UnitCanAttack("player", "target")`), activada por defecto.
- [ ] Opción «No cambiar en ciudades / descansando» (`IsResting()`), activada por defecto.
- [ ] Rediseño del widget: icono redondo con un aro que se vacía suavemente y fundido cruzado al cambiar de icono (el aspecto actual y el salto brusco al cambiar no gustan).
- [ ] Mantener las nuevas claves de texto en los 10 idiomas.

## Baja

- [ ] Capturas de pantalla para CurseForge.

## Descartado

- Lanzar los hechizos con `CastSpellByName` o macros: corta sonidos y provoca `ADDON_ACTION_BLOCKED`.
