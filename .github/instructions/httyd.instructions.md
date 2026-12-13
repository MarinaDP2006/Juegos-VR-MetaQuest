---
description: Reglas de trabajo para HTTYD Experience VR en Roblox Studio
applyTo: "RobloxVR/HTTYD/**"
---

# HTTYD (Cómo entrenar a tu dragón) en Roblox

Cuando trabajes en `RobloxVR/HTTYD/`, el juego activo es HTTYD. Respeta las películas animadas de DreamWorks, los lugares de `RobloxVR/HTTYD/roblox/docs/LUGARES_FIELES.md` y no mezcles sus archivos con otros juegos.

- Rama de trabajo: `como-entrenar-a-tu-dragon-roblox`. No fusiones con `main` ni publiques sin petición explícita de Nina.
- Proyecto Rojo: `RobloxVR/HTTYD/roblox/default.project.json`; `src/shared` va a `ReplicatedStorage/HTTYD`, `src/server` a `ServerScriptService/HTTYDServer` y `src/client` a `StarterPlayerScripts/HTTYDClient`.
- Reparto del equipo: Claude mantiene `src/server` y `src/shared`; Copilot mantiene `src/client`. Coordina antes de tocar los archivos de otra persona.
- Los RemoteEvents los crea el servidor en `ReplicatedStorage.HTTYD.Remotes`; el cliente usa `WaitForChild` y el servidor valida las peticiones.
- PC: avatar en tercera persona; `E` agarra/suelta y clic izquierdo lanza. VR: manos vikingas de hombre o mujer según el atributo `Genero`.
- Vikingos semi-realistas, nada de bloques; usa mallas con `SurfaceAppearance`, terreno y `Lighting.Technology = Future`. De Marvel solo reutiliza la lógica de agarre; no copies héroes, guantes ni TemPad.
- Durante el desarrollo prueba PC con Play en Roblox Studio. Nina probará Quest 3 cuando el juego esté terminado; no afirmes pruebas de VR que no se hayan hecho.
- Respeta `RobloxVR/MONETIZACION_Y_VIP.md`: no pagar para ganar las misiones principales; Robux solo para cosméticos, comodidad o extras dentro de los límites aprobados. VIP requiere aprobación de Nina.
- Haz una tarea pequeña cada vez. Escribe comentarios y documentación en español. Informa de los archivos cambiados y de las pruebas realizadas y pendientes.
