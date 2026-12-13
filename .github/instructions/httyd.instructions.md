---
description: Reglas de trabajo para HTTYD Experience VR en Roblox Studio
applyTo: RobloxVR/HTTYD/roblox/**/*.luau
---

# HTTYD Experience VR

- Implementa el juego en Luau para Roblox Studio; los comentarios y la comunicacion van en espanol.
- Respeta las peliculas animadas de DreamWorks y los lugares definidos en `RobloxVR/HTTYD/roblox/docs/LUGARES_FIELES.md`.
- Mantén separados `src/client`, `src/server` y `src/shared`; no cambies otros juegos al trabajar en HTTYD.
- PC debe seguir siendo jugable con teclado y raton. La compatibilidad VR se desarrolla por pasos y no se da por probada sin probarla.
- Valida en Roblox Studio (Play) y comunica claramente lo que queda pendiente de probar.
- Los objetos agarrables deben llevar la etiqueta `Grabbable`; el servidor valida tipo, distancia, propiedad y frecuencia de las peticiones.
- No subas cambios ni abras PR sin que Nina lo pida.
