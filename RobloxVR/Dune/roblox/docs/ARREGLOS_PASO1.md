# Arreglos del paso 1 (revisión de Claude) — para Copilot

Rama local: `dune/arreglos-paso1`. **No hagas commit, push ni PR.** Nina prueba y aprueba.
Solo toca los archivos que se nombran aquí, dentro de `RobloxVR/Dune/roblox/src`. Nada de Marvel ni HTTYD.
No uses la IA de Roblox Studio. Todo en Luau, comentarios en español, `--!strict` no hace falta.

## 1. La sala de pruebas no se crea nunca (importante)
`server/SalaPruebas.luau` existe pero `server/init.server.luau` no lo llama.
- Añade a `shared/Config.luau`: `Config.SalaPruebas = { Activa = true, SoloEnStudio = true, Centro = Vector3.new(0, 400, 0) }`.
- En `SalaPruebas.build(centro: Vector3)` coloca todo (suelo, mesa, patas, 4 objetos, tapa, SpawnLocation) relativo a `centro`, para que no choque con Arrakis en 0,0,0. El suelo debe ser una plataforma flotante de 60x1x60 anclada.
- En `init.server.luau`, después de `ArrakisWorld.build()`: si `Config.SalaPruebas.Activa` y (`not SoloEnStudio` o `RunService:IsStudio()`), llama `SalaPruebas.build(Config.SalaPruebas.Centro)`.
- El `SpawnLocation` de la sala solo debe existir en Studio (ya lo garantiza lo anterior).
- Usa `Config.Servidor.EtiquetaAgarrable` en vez del texto "Agarrable" en `SalaPruebas.luau`.

## 2. La tecla E hace dos cosas a la vez en PC (importante)
Los objetos del mundo (`ArrakisAsentamientos.luau`) tienen un ProximityPrompt `CogerObjeto` con tecla E que da una Tool,
y además `client/init.client.luau` usa E para `manos:alternarAgarreEscritorio()` (agarre físico).
Regla nueva:
- **PC:** si el objeto tiene ProximityPrompt `CogerObjeto`, se coge solo por el prompt (Tool). La E física solo agarra objetos sin prompt (los de la sala de pruebas).
- **VR:** agarre físico con empuñadura para todos.
Cambia `objetoMasCercano` en `client/ManosRobot.luau` para que, cuando no esté en modo VR real, ignore objetos que tengan hijo `CogerObjeto`.

## 3. Servidor: soltar bien al morir y no "robar" objetos (`server/AgarreServidor.luau`)
- Al morir o al cambiar de personaje (`CharacterRemoving` y `Humanoid.Died`), libera todos los objetos con `HeldBy == jugador.UserId` (quita el atributo y `SetNetworkOwnershipAuto`). Hoy solo se hace al salir del juego.
- Cada 0,5 s (un solo bucle, no uno por objeto): si un objeto con `HeldBy` está a más de `Config.Servidor.MaxDistanciaAgarre * 2` de la raíz de su dueño, suéltalo (`HeldBy = nil`, propiedad automática). Así nadie se lleva objetos lejos por trampas.
- `dispararDardoMaula`: cambia `BodyVelocity` (obsoleto) por `dardo.AssemblyLinearVelocity = dir * 140` y `dardo.Anchored = false`, sin gravedad no hace falta.

## 4. No cambiar
- PC sigue en 3a persona con manos invisibles (decisión de Nina). VR en 1a persona con manos robot.
- `Lighting.Technology` se queda como está (ShadowMap, mejor para Quest).

## Al terminar
Resume en el chat qué archivos cambiaste y cómo probar:
- Studio (Play): aparezco en la sala flotante, veo la mesa y 4 objetos; con E cojo/suelto el crys; los objetos de Arrakis se cogen con su prompt E y no se mueven a la vez.
- Matar al personaje (Reset) con un objeto cogido: el objeto queda libre.
- Consola sin errores.
