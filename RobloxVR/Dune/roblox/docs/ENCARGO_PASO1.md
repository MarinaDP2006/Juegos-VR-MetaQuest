# Encargo para Copilot — Dune, paso 1: manos robot y agarre

Lo prepara Claude (arquitecto y revisor). Copilot programa. Nina prueba y aprueba.
**No hagas push ni PR hasta que Nina diga que le gusta.** Trabaja en la rama local `dune/manos-agarre`.
**No uses la IA de Roblox Studio (Assistant)** para generar código ni modelos: Nina no se fía.

## Objetivo
Dune jugable en Roblox normal (ratón y teclado) y en VR Meta Quest 3, con:
1. Manos robot en primera persona (boceto de Nina: palma gris piedra, juntas negras, dedos de 3 falanges, pulgar cobrizo, manga oscura).
2. Agarre físico validado por el servidor, y lanzar al soltar.
3. Una sala de pruebas pequeña para probar sin montar Arrakis entero.

## Punto de partida (no reescribir: adaptar)
- `RobloxVR/Marvel/roblox/src/client/Hands.luau` → `RobloxVR/Dune/roblox/src/client/ManosRobot.luau`
- `RobloxVR/Marvel/roblox/src/server/GrabServer.luau` → `RobloxVR/Dune/roblox/src/server/AgarreServidor.luau`
- `RobloxVR/Marvel/roblox/src/client/init.client.luau` como modelo del arranque del cliente (solo manos, sin TemPad ni héroes).
- No toques nada dentro de `RobloxVR/Marvel/` ni `RobloxVR/HTTYD/` (solo leer).

## Pasos
1. Rojo (`RobloxVR/Dune/roblox/default.project.json`): `src/shared` → `ReplicatedStorage/Dune`, `src/server` → `ServerScriptService/DuneServer`, `src/client` → `StarterPlayer/StarterPlayerScripts/DuneClient`. `Lighting.Technology = Future`, `Workspace.StreamingEnabled = true`.
2. Config (`src/shared/Config.luau`): conservar los campos que ya hay y añadir `Config.Mano` (alcance 1.3, alcance escritorio 5, giros RollRight -90 / RollLeft 90 / Pitch -15, colores) y `Config.Servidor` (MaxDistanciaAgarre 25, DataStore "DuneProgreso_v1"). Etiqueta de objetos agarrables: `Agarrable`.
3. Manos robot (`ManosRobot.luau`), mismas articulaciones que Marvel pero con aspecto de robot Dune:
   - Palma gris piedra (metal), juntas negras en forma de bola en cada falange, punta de los dedos con luz azul (Neon pequeño), pulgar cobrizo.
   - Manga de destiltraje: cilindro marrón oscuro hacia el codo con 3 o 4 nervaduras (anillos) un poco más oscuros.
   - Gatillo = índice; empuñadura = corazón, anular y meñique; A/B (derecha) o X/Y (izquierda) = bajar el pulgar. Con el puño cerrado sin pulsar A/B sale el pulgar arriba.
   - Sin `Instance.new` en cada frame: crear las piezas una vez y moverlas con `workspace:BulkMoveTo`. Sin sombras en las manos.
4. Modo normal sin visor: manos delante de la cámara; clic izquierdo = índice; `E` = coger/soltar; primera persona.
5. Cliente (`init.client.luau`): quitar los mandos y el láser de Roblox VR (`VREnableControllerModels` false, `VRLaserPointerMode` 0), ocultar el propio avatar, crear las manos y llamar `update(dt)` en `BindToRenderStep`. Clic del joystick izquierdo (L3) o `Shift` = correr (`WalkSpeed` 10 → 18).
6. Servidor (`init.server.luau`): crear `ReplicatedStorage.Dune.Remotes` con `PedirAgarre` y `Soltar` antes de arrancar `AgarreServidor.start(remotes)`. Validar: tipo, etiqueta, no anclado, distancia, límite de ritmo, que no lo tenga otro jugador. Mantener el guardado que ya hay con reintentos y `BindToClose`.
7. Sala de pruebas (`src/server/SalaPruebas.luau`): suelo de arena, una mesa de piedra y 4 objetos etiquetados `Agarrable` hechos con piezas simples (por ahora): crys (cuchillo), cantimplora del destiltraje, frasco de especia y martilleador. Se cambiarán por mallas de la Tienda de creadores más adelante.
8. Borrar los esbozos `ManosVR.client.luau` y `AgarreVR.client.luau` de Dune (los sustituyen los nuevos).

## Cómo probar (dilo en el resumen)
- Studio, sin visor: andar, correr con Shift, ver las manos, clic cierra el índice, `E` coge y suelta los 4 objetos.
- Quest 3: manos siguen a los mandos, dedos con gatillo/empuñadura/A-B, coger con empuñadura, lanzar al soltar, sin mareo.
- Consola de Studio sin errores.
- Di qué se ha probado y qué no.
