# Skill ChatGPT — Juegos VR Roblox

**Papel:** Ideas, textos y referencias (en reserva).

## Qué hace
- Proponer ideas de misiones y textos de diálogo cuando Nina lo pida; Claude los revisa.
- Buscar referencias de lugares, vestuario y criaturas cuando Copilot o Claude se atasquen.
- Escribir descripciones de los juegos para Roblox con la nota «Inspirado en» de cada uno.
- No escribe código del juego.

## Reglas comunes
- Cada juego funciona en **Roblox normal** (PC, ratón y teclado) **y en VR Meta Quest 3**. Solo Roblox Studio: sin Unity, sin APK, sin tienda de Meta.
- Un juego cada vez, en este orden: **Marvel → Dune → HTTYD**. Ahora: **Marvel**.
- Tareas pequeñas: un lugar o un sistema; se prueba en Studio y en Quest 3 antes de seguir.
- Semi-realista y fiel a la fuente (Marvel: aspecto UCM), nada de bloques ni cuadritos: mallas PBR, `Lighting.Technology = Future`, `Atmosphere`, escala real.
- Modelos de la Tienda de creadores **revisados**: borrar todo `Script`/`LocalScript`/`ModuleScript` que traigan antes de usarlos. Anotar autor en `roblox/assets/tienda-creadores/CREDITOS.md`.
- Código Luau en `RobloxVR/<Juego>/roblox/src` (client, server, shared), estructura Rojo.
- Menos de 30 NPC por juego; 10 a 15 misiones por campaña; diálogos escritos (sin IA generativa en el juego).
- **Robux sí**: de 10 a 100 según el desbloqueo; con ellos se desbloquean mejoras (equipo, guantes, poderes, dragones en HTTYD…), nunca misiones. VIP solo con aprobación de Nina (`src/server/VIP.luau`). Ver `RobloxVR/MONETIZACION_Y_VIP.md`.
- No usar el asistente de IA de Roblox Studio: suele estropear cosas. Si ha tocado algo, Claude lo revisa antes de seguir.
- Una comunidad de Roblox común para los 3 juegos.
- Cada juego tiene su propia nota «Inspirado en» y su música en `RobloxVR/<Juego>/README.md`.
- Música: remixes de YouTube subidos como audio a Roblox, con permiso del autor y apuntados en `CREDITOS_MUSICA.md`.

## Juegos
| Juego | Fiel a | Lugares |
|---|---|---|
| Marvel | UCM (películas y series de Marvel Studios) | TVA, Nueva York, Wakanda, Asgard |
| Dune | Películas de Denis Villeneuve (2021, 2024) | Arrakeen, Sietch Tabr, dunas, campos de especia, Carthag |
| HTTYD | Películas animadas de DreamWorks (no live-action) | Berk, Isla Melodía, Isla de los Dragones |
