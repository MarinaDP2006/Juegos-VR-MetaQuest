# Arranque lunes — Marvel en Roblox Studio

Proyectos en Claude: Dune, Marvel y HTTYD. Los tres para Roblox normal y para VR Meta Quest 3.

## Lunes 10:00 — checklist 5 minutos
1. Conectar el PC y abrir Roblox Studio.
2. Abrir el proyecto Marvel.
3. Comprobar manos VR y agarre en Quest 3.
4. Probar también en modo normal (sin VR): movimiento, cámara y agarre con ratón/teclado.
5. Guardar y subir cambios a la rama `marvel-roblox` (a `main` solo cuando Marvel esté completo).

## Texto para pegar a Copilot
Copilot, une las manos VR y el sistema de agarre de Marvel. Debe funcionar en Roblox normal y en VR Meta Quest 3. Lugares fieles al UCM, aspecto semi-realista, nada de bloques. Tarea pequeña, probada en Studio y en Quest antes de seguir. Orden de juegos: Marvel, Dune, HTTYD.

## Roles
- Copilot: programador principal Luau.
- Claude: arquitecto y revisor, con los tres proyectos.
- Friday: diseño, entorno, coordinación y revisión de modelos del creator store.
- ChatGPT: ideas y textos, en reserva.

## Le toca a Copilot (revisado por Claude, 13-12-2026)
Las manos y el agarre ya están unidos en `RobloxVR/Marvel/roblox` (`Hands.luau`,
`GrabServer.luau`, `init.client.luau`). La tarea del lunes es probar y corregir, no reescribir:

1. Studio sin visor: WASD andar, `E` coge/suelta (lanza), clic izquierdo dobla el índice,
   `Tab` TemPad, `G` guardar. Coger la taza, el expediente, el cubo y la porra de reinicio.
2. Quest 3: empuñadura coge, al soltar lanza, gatillo dobla el índice, pasar un objeto de una mano a otra.
3. Si las palmas salen giradas en el visor, ajustar solo `Config.Hand.RollRight/RollLeft/Pitch`.
4. Arreglar solo lo que falle, en un PR pequeño a la rama `marvel-roblox`, diciendo qué se ha probado.

**Ojo:** no hacer `rojo build -o MarvelTVA.rbxlx` sobre el lugar de Nina, que machacaría los
modelos. Usar `rojo serve` + plugin, o un nombre distinto (`MarvelTVA-codigo.rbxlx`).

## Dónde está cada cosa
- Código: `RobloxVR/Marvel/roblox` (Rojo + Luau), rama `marvel-roblox`.
- Lugar con modelos: `Documents\Juegos-VR-MetaQuest\MarvelRoblox\MarvelTVA.rbxlx` en el PC de Nina (no va a GitHub).

## Pendiente
- Probar guantes (manos con mallas de la Tienda en lugar de bloques).
- Muebles realistas de la TVA, revisados con Friday.
- Anotar autor y enlace de cada modelo en `RobloxVR/Marvel/roblox/assets/tienda-creadores/CREDITOS.md`.
- Robux: crear en Creator Dashboard los productos de 10 a 100 y poner sus IDs en `PreciosRobux.luau`.
