# Arranque lunes — Marvel en Roblox Studio

Proyectos en Claude: Dune, Marvel y HTTYD. Los tres para Roblox normal y para VR Meta Quest 3.

## Lunes 10:00 — checklist 5 minutos
1. Conectar el PC y abrir Roblox Studio.
2. Abrir el proyecto Marvel.
3. Comprobar manos VR y agarre en Quest 3.
4. Probar también en modo normal (sin VR): movimiento, cámara y agarre con ratón/teclado.
5. Guardar y subir cambios a GitHub.

## Texto para pegar a Copilot
Copilot, une las manos VR y el sistema de agarre de Marvel. Debe funcionar en Roblox normal y en VR Meta Quest 3. Lugares fieles al UCM, aspecto semi-realista, nada de bloques. Tarea pequeña, probada en Studio y en Quest antes de seguir. Orden de juegos: Marvel, Dune, HTTYD.

## Roles
- Copilot: programador principal Luau.
- Claude: arquitecto y revisor, con los tres proyectos.
- Friday: diseño, entorno, coordinación y revisión de modelos del creator store.
- ChatGPT: ideas y textos, en reserva.

## Le toca a Copilot (revisado por Claude, 13-12-2026)
Las manos y el agarre ya existen, completos, en `RobloxVR/Marvel/roblox-anterior/`.
En `roblox/` solo hay esbozos: `ManosVR.client.luau` no mueve las manos sin visor y
`AgarreVR.client.luau` está vacío. La tarea es pasar lo bueno, no reescribirlo:

1. Rojo: en `roblox/default.project.json`, poner `src/shared` dentro de
   `ReplicatedStorage/Marvel` (el código anterior busca `ReplicatedStorage.Marvel`).
2. Pasar a `roblox/src/shared/Config.luau` los bloques `Config.Hand` y `Config.Server`
   del Config anterior, sin perder los campos nuevos.
3. Copiar `client/Hands.luau` (manos VR + modo ratón/teclado + agarre) y
   `server/GrabServer.luau` (el servidor valida cada agarre) a `roblox/src`.
4. Un solo LocalScript `Marvel.client.luau` que cree las manos y llame a
   `hands:update(dt)` en `BindToRenderStep`. Borrar `ManosVR.client.luau` y
   `AgarreVR.client.luau`.
5. En `init.server.luau`, crear la carpeta `Remotes` con `RequestGrab` y `Release`
   antes de arrancar `GrabServer.start(remotes)`.
6. Probar en Studio sin visor: clic izquierdo cierra el índice, `E` coge/suelta un
   objeto con etiqueta `Grabbable` que no esté anclado. Luego en Quest 3: empuñadura
   coge, al soltar se lanza. Decir en el PR qué se ha probado.

## Dónde está cada cosa
- Código: `RobloxVR/Marvel/roblox` (Rojo + Luau), rama `marvel-roblox`.
- Lugar con modelos: `Documents\Juegos-VR-MetaQuest\MarvelRoblox\MarvelTVA.rbxlx` en el PC de Nina (no va a GitHub).

## Pendiente
- Probar guantes (manos con mallas de la Tienda en lugar de bloques).
- Muebles realistas de la TVA, revisados con Friday.
- Anotar autor y enlace de cada modelo en `RobloxVR/Marvel/roblox/assets/tienda-creadores/CREDITOS.md`.
- Nada de cobrar Robux.
- Después: pasar el resto del código anterior módulo a módulo.
