# Marvel VR — Arquitectura para Roblox Studio VR

Guía técnica para construir **Marvel Experience** en **Roblox Studio** y jugarlo en **Meta Quest 2 / 3 / 3S** a través de la aplicación oficial de Roblox (sin `.apk` ni modo desarrollador).

> Este documento define la arquitectura técnica prevista tras la decisión del 11-12-2026. No afirma que el proyecto `.rbxl` esté ya creado ni probado en visor.

## Por qué Roblox VR para Marvel
- **Dune** y **HTTYD** se desarrollan en **Unity 6 LTS** y generan archivos `.apk` para instalar en visores Meta Quest con acceso de desarrollador / sideload.
- **Marvel** pasa a **Roblox Studio VR (Luau)** para poder probarlo y jugarlo directamente en la app oficial de Roblox en Meta Quest cuando el visor no permite instalar `.apk` externos.

## Reglas visuales en Roblox Studio
- **Prohibido el estilo «Roblox barato»**: no usar avatares R6/R15 genéricos ni bloques sin acabado. Los héroes jugables, NPC y manos en primera persona deben usar mallas personalizadas estilizadas (*Arcane* / *Marvel Rivals*) con `SurfaceAppearance` (PBR) y materiales cuidados.
- **Personajes**: en Marvel **no son robots** (a diferencia de Dune y HTTYD).
- **Manos en primera persona**: visibles al mover los mandos de Quest; el cuerpo del avatar local no debe tapar la cámara.
- **Rendimiento Quest**: limitar sombras dinámicas, luces puntuales con sombra y piezas con demasiados polígonos; aprovechar `StreamingEnabled` en zonas amplias como Nueva York o Wakanda.

## Servicios y controles VR en Roblox (Luau)

| Sistema | API de Roblox | Uso en Marvel VR |
|---|---|---|
| Seguimiento cabeza y mandos | `VRService` (`VREnabled`, `GetUserCFrame`, `UserCFrameChanged`) | Posicionar las manos en primera persona (`Enum.UserCFrame.LeftHand`, `RightHand`, `Head`). |
| Botones y joysticks Quest | `UserInputService` (`InputBegan`, `InputChanged`, `GetGamepadState`) | Gatillo (`ButtonR2`/`ButtonL2`), empuñadura (`ButtonR1`/`ButtonL1`), botones (`ButtonA`/`B`/`X`/`Y`), joysticks (`Thumbstick1`/`Thumbstick2`). |
| Vibración háptica | `HapticService` (`SetMotor`) | Feedback al agarrar objetos, activar poderes, golpear o usar la TemPad. |
| Guardado | `DataStoreService` | Guardado manual desde el menú **Ajustes › Guardar** y progreso por héroe/cuenta. |
| Mundos y cooperativo (2 jugadores) | `TeleportService` + servidores privados/reservados | Viajes desde la **TVA** hacia Nueva York, Wakanda y Asgard; salas cooperativas opcionales de 2 héroes. |
| Pantallas e interfaz VR | `SurfaceGui` en objetos 3D / TemPad | Menú 3D inmersivo en la TVA y TemPad física en la mano/muñeca (evitar `ScreenGui` planos pegados a la cara). |

## Estructura recomendada del proyecto en Roblox Studio
Cuando se inicie el desarrollo de Marvel (después de Dune y HTTYD), organizar en `Marvel/`:
- Un lugar (*Place*) principal para la **TVA** (menú inicial 3D, selección de héroe, portales, Ajustes/Guardar).
- Sub-lugares (*Places* dentro del mismo *Universe*) para **Tierra (Nueva York / Wakanda)** y **Asgard**, conectados mediante `TeleportService`.
- Scripts Luau versionados en el repo (por ejemplo bajo `Marvel/src/` compatible con Rojo o exportados desde Studio):
  - `ReplicatedStorage/`: datos de héroes, misiones y diálogos predeterminados (sin IA generativa).
  - `StarterPlayerScripts/`: controlador VR de manos, movimiento (físico + joystick + teletransporte opcional + opciones de comodidad), gestos de poderes e inventario de mochila/hechicero.
  - `ServerScriptService/`: guardado (`DataStoreService`), rutinas de NPC (< 30 NPC globales) y estado cooperativo para 1–2 jugadores.

## Cómo probarlo en Meta Quest
1. En **Roblox Studio**: *Game Settings › Options / Permissions* (publicar experiencia privada para tu cuenta o grupo de prueba) y activar la vista previa VR en Studio si tienes enlace PC VR, o publicar a Roblox.
2. En **Meta Quest**: abrir la aplicación oficial de **Roblox**, iniciar sesión con tu cuenta y entrar a la experiencia privada publicada.
3. No requiere cable, ADB, SideQuest ni modo desarrollador en el visor.
