# TODO

## Ahora (0.3.0)

- [ ] Verla en el juego con un personaje con Herboristería y Minería.
- [ ] Capturas, láminas, guía de la web y ficha de CurseForge.

## Próximas, una por versión

- [ ] 0.4.0: fijar un material con un clic en su icono. Hecho y apagado: poner `ns.CAN_PIN = true` en `Core.lua`, quitar «Fijar un material» de «Lo que viene» y contarlo en la ficha y la guía. Plan en `.agents/plans/fijar-material/`.
- [ ] Contador de recolección: lo recogido en la sesión, por hora y su valor, con la misma ventana que la sesión de FishForever.
- [ ] Nivel que necesitas: en la ayuda de cada planta o veta, si puedes recogerla y si todavía te sube la profesión.

## Ideas sin anunciar

- [ ] Recordar dónde has recogido y enseñarlo en el mapa y el minimapa.
- [ ] **Cambio por cercanía** (petición del usuario, 27-12-2026: que cambiar no le quite el hechizo al atacar). Con los sitios recordados, dejar un rastreo fijo y cambiar solo al acercarse a un sitio conocido del otro material: de un cambio cada 5 s a unos pocos por zona. Los sitios, de lo recogido por el jugador y lo compartido por la web; las posiciones de Questie no se pueden publicar.
- [ ] Compartir esos sitios por la web y un mapa de hierbas y minerales de Azeroth, como el de la pesca.
- [ ] Vuelta de recolección que pase por los sitios recordados.
- [ ] A qué zona ir según tu nivel de profesión.
- [ ] Aviso si te falta el pico de minería o las bolsas están llenas.

## Descartado

- Lanzar los hechizos con `CastSpellByName` o macros: corta sonidos y provoca `ADDON_ACTION_BLOCKED`.
- Los dos rastreos a la vez o sin tiempo de reutilización global: el juego no lo permite (probado el 2026-12-02).
- Registro de errores propio: ya lo hace LuaGuard, y apuntaba como suyos los fallos de otros addons.
- Avisar cuando aparece un nodo en el minimapa: los addons no pueden leer esos puntos.
