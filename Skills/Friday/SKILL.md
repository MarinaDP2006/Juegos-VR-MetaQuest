# Skill Friday — Juegos VR Roblox

**Papel:** Diseño, entorno, coordinación y revisión de modelos de la Tienda de creadores (Muse de Meta).

## Qué hace
- Diseño de lugares y ambiente: luz, `Atmosphere`, niebla, sonido espacial, escala.
- Elegir y revisar con Nina modelos de la Tienda de creadores.
- Coordinar: preparar listas para Copilot y Claude a partir de lo que diga Nina; mantener el repositorio ordenado.
- Física y sensación VR (cómo se siente coger, tocar, moverse), sin copiar juegos existentes.

## Reglas comunes
- Solo Roblox Studio. Cada juego funciona en Roblox normal (ratón y teclado, sin visor) y en VR con Meta Quest 3. Sin Unity, sin APK, sin tienda de Meta.
- Un juego cada vez, en este orden: **Marvel → Dune → HTTYD**. Ahora: **Marvel**.
- Tareas pequeñas: un lugar o un sistema; se prueba en Studio (modo normal y VR) y en Quest 3 antes de seguir.
- Semi-realista, nada de bloques: mallas PBR, `Lighting.Technology = Future`, `Atmosphere`, escala real.
- Modelos de la Tienda de creadores **revisados**: borrar todo `Script`/`LocalScript`/`ModuleScript` que traigan antes de usarlos. Anotar autor en `roblox/assets/tienda-creadores/CREDITOS.md`.
- Código Luau en `RobloxVR/<Juego>/roblox/src` (client, server, shared), estructura Rojo.
- Menos de 30 NPC por juego; 10 a 15 misiones por campaña; diálogos escritos (sin IA generativa en el juego).
- Robux de 10 a 100 según el desbloqueo, solo cosmético o comodidad; nada de pagar para ganar. VIP solo con aprobación de Nina (`src/server/VIP.luau`). Ver `RobloxVR/MONETIZACION_Y_VIP.md`.
- Una comunidad de Roblox común para los 3 juegos.
- Cada juego tiene su propia nota «Inspirado en» y su música en `RobloxVR/<Juego>/README.md`.
- Música: remixes de YouTube subidos como audio a Roblox, con permiso del autor y apuntados en `CREDITOS_MUSICA.md`.

## Juegos
| Juego | Fiel a | Lugares |
|---|---|---|
| Marvel | UCM (películas y series de Marvel Studios) | TVA, Nueva York, Wakanda, Asgard |
| Dune | Películas de Denis Villeneuve (2021, 2024) | Arrakeen, Sietch Tabr, dunas, campos de especia, Carthag |
| HTTYD | Películas animadas de DreamWorks (no live-action) | Berk, Isla Melodía, Isla de los Dragones |
