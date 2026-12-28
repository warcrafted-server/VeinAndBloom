# TODO

## Próximas, una por versión

- [ ] 0.4.0, hecha: diario del explorador. Falta probarla en el juego, hasta sellar una medalla.
- [ ] 0.5.0: fijar un material con un clic en su icono. Hecho y apagado: poner `ns.CAN_PIN = true` en `Core.lua`, quitar «Fijar un material» de «Lo que viene» y contarlo en la ficha y la guía. Plan en `.agents/plans/fijar-material/`.
- [ ] Contador de recolección: lo recogido en la sesión, por hora y su valor, con la misma ventana que la sesión de FishForever.
- [ ] Nivel que necesitas: en la ayuda de cada planta o veta, si puedes recogerla y si todavía te sube la profesión.

## Descartado

- Lanzar los hechizos con `CastSpellByName` o macros: corta sonidos y provoca `ADDON_ACTION_BLOCKED`.
- Los dos rastreos a la vez o sin tiempo de reutilización global: el juego no lo permite (probado el 2026-12-02).
- Registro de errores propio: ya lo hace LuaGuard, y apuntaba como suyos los fallos de otros addons.
- Avisar cuando aparece un nodo en el minimapa: los addons no pueden leer esos puntos.
