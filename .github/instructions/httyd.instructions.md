---
applyTo: "RobloxVR/HTTYD/**"
---
# HTTYD (Cómo entrenar a tu dragón) en Roblox

Cuando trabajes en archivos de `RobloxVR/HTTYD/`, el juego activo es **HTTYD**, aunque otras instrucciones digan «Ahora: Marvel».

- Rama de trabajo: `como-entrenar-a-tu-dragon-roblox`. Nada se fusiona con `main` sin el visto bueno de Nina.
- Roblox Studio con Rojo (`RobloxVR/HTTYD/roblox/default.project.json`):
  `ReplicatedStorage/HTTYD` ← `src/shared`, `ServerScriptService/HTTYDServer` ← `src/server`, `StarterPlayerScripts/HTTYDClient` ← `src/client`.
- Reparto para no pisarse: **Claude escribe `src/server` y `src/shared`**; **Copilot escribe `src/client`**. Si necesitas cambiar un archivo del otro, dilo en el chat en vez de cambiarlo.
- Los RemoteEvents los crea solo el servidor en `ReplicatedStorage.HTTYD.Remotes`. El cliente hace `WaitForChild`. El servidor valida todo.
- Dos modos obligatorios:
  - **PC**: avatar de Roblox en tercera persona. E coge/suelta, clic izquierdo lanza.
  - **VR Meta Quest 3**: primera persona con manos vikingas de hombre o de mujer (atributo `Genero` del jugador).
- Dragón: PC con WASD, Shift corre, clic derecho fuego, clic izquierdo ráfagas. VR con riendas: inclinarse acelera, tirar de las riendas frena.
- Vikingos semi-realistas (personas, no robots). Nada de bloques: mallas con `SurfaceAppearance`, `Lighting.Technology = Future`, terreno.
- De Marvel solo se copia la lógica de manos y agarre; nada de héroes, guantes, TemPad ni su aspecto.
- Robux de 10 a 100 para desbloqueos y mejoras; el VIP lo elige Nina desde la comunidad (`src/server/VIP.luau`).
- Una tarea pequeña cada vez. Se prueba en PC (Play en Studio); la VR se prueba en los hitos TestVR. Di siempre qué se ha probado y qué no.
- Responde y comenta el código en español.
