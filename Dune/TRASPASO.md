# Dune VR — Traspaso para seguir trabajando (Gemini, Antigravity, Copilot u otro asistente)

Léelo entero antes de tocar nada. Lo dejó Claude el 11-12-2026 en la rama `claude/project-thread-9zu86y` (PR #5).

## Reglas
- Trabaja en la rama `claude/project-thread-9zu86y` y no hagas merge a `main`: eso lo decide Nina.
- No toques Marvel, HTTYD (de momento) ni Arcane, ni las imágenes de `img/` ni `img-local-privado/`.
- No subas `Library/`, `Temp/`, `Logs/`, `UserSettings/`, `.vscode/`, `*.slnx` ni las carpetas generadas (ya están en `.gitignore`).
- Todos los personajes son robots vestidos de su personaje (`KitComun.RobotHumanoide` + `Vestuario`). Menos de 30 NPC. Sin IA generativa dentro del juego.
- Las manos robot (`KitComun.ManoRobot`) le gustan a Nina: no cambies su aspecto. Para poses, usa `Forzar(indice, resto, pulgar)` y `Soltar()`.
- Presupuesto de Meta Quest: pocos materiales, nada de luces con sombras en tiempo real salvo el sol, y objetos estáticos con `Estatico()` (LOD + flags estáticos).

## Cómo está hecho
- Unity 6000.6.11f1, URP, XR Interaction Toolkit 3.7.0 (rig «XR Origin (XR Rig)» de los Starter Assets), OpenXR.
- Toda la escena se genera desde código: `Dune/Assets/DuneVR/Editor/ConstructorDuneVR.cs` (clase parcial, repartida en `ConstructorMapaArrakis.cs`, `ConstructorCreacion.cs`, `ConstructorNavegacion.cs`, `ConstructorObjetos.cs`, `ConstructorVehiculos.cs`, `TexturasDune.cs`, `VestuariosCasas.cs`). Menú **Dune VR › Construir prototipo**. No edites las escenas a mano: se rehacen.
- Escenas: `DuneVR_CreacionPersonaje` (primera del build) y `DuneVR_Prototipo` (Arrakis).
- Scripts de juego en `Dune/Assets/DuneVR/Scripts`. Guardado con `KitComun.AlmacenGuardado` (`GestorPartida`).

## Cómo se prueba (Unity cerrado; si Nina tiene Unity abierto, no se puede)
```
U="/c/Program Files/Unity/Hub/Editor/6000.6.11f1/Editor/Unity.exe"
P="C:/Users/Nina/Documents/Juegos-VR-MetaQuest/Juegos-VR-MetaQuest/Dune"
"$U" -batchmode -projectPath "$P" -executeMethod DuneVR.Herramientas.PruebasDuneVR.ConstruirTodo -logFile build.log -quit
"$U" -batchmode -projectPath "$P" -executeMethod DuneVR.Herramientas.PruebasDuneVR.ProbarEnPlay -salida C:/ruta/salida -logFile play.log
"$U" -batchmode -projectPath "$P" -executeMethod DuneVR.Herramientas.PruebasDuneVR.ProbarCreacion -salida C:/ruta/salida -logFile creacion.log
```
La prueba en Play escribe `informe.txt` y capturas PNG en la carpeta de salida; termina con «PRUEBA OK» o «PRUEBA CON n FALLOS». Desde el editor: menú **Dune VR › Pruebas**. Añade comprobaciones nuevas en `PruebasDuneVR.cs` (`ComprobarLocomocion` / `MedirLocomocion` o el evento `ExtraPrueba`).

## Hecho (probado en Unity en modo batch, sin casco)
- Mapa de Arrakis en un Terrain de 2 km: sietch Tabr, cañón, Arrakeen con la residencia Atreides y la fortaleza Harkonnen, zona de aterrizaje, instalaciones Harkonnen con cosechadora, cañones del sur, refugios, Muralla Escudo. 21 NPC robot con rutinas.
- Creación de personaje (facción, ocupación, cuerpo, pelo…) que guarda y te lleva a la base de tu facción.
- Locomoción: andar y girar con los joysticks, correr (clic del joystick), gravedad; teletransporte apagado (`LocomocionDune`). NPC por malla de navegación horneada en el editor.
- 30 objetos para coger, soltar y lanzar (`ObjetoAgarrable`).
- Vehículos empezados: ornitóptero Atreides (zona de aterrizaje de Arrakeen) y Harkonnen (instalaciones), pilotables con los mandos (`VehiculoOrnitoptero`); gusano montable con garfios (`MonturaGusano`) en el desierto. Ver el último comentario del PR #5 para su estado exacto.

## Falta (en orden)
1. Probar los vehículos con las Quest y ajustar (asiento, sensibilidad de los mandos, mareo).
2. Realismo visual: el sietch está oscuro, oclusión de objetos (StaticOcclusionCulling), niebla y polvo, cielo, texturas de roca con normales.
3. Armas: crys, espada, escudo Holtzman, armas de fuego de facción, láser Harkonnen; con `XRGrabInteractable`, poses de `ManoRobot`, golpes al muñeco y a los NPC enemigos, vibración.
4. Fuera del finde: el evento de huir del gusano (no el gusano como transporte).

Al acabar cada punto: commit en esta rama, push y un comentario corto en el PR #5 (qué se hizo, qué se probó y qué no).

## Estado a las 16:30 del 11-12-2026 (a Claude se le acabó el límite)
- Copilot ha escrito, **sin revisar, sin unir y sin probar**, y sin commit: `Editor/ConstructorVisual.cs` (Realismo: cielo, luz del sietch, rocas con textura, polvo, oclusión), `Editor/ConstructorArmas.cs` (ArmasDeFaccion), `Scripts/EscudoHoltzman.cs`, `Scripts/ArmaDeFuego.cs`, `Scripts/RecibeGolpe.cs` y quizá cambios en `Scripts/Arma.cs`. El encargo que se le dio está resumido en «Falta» (puntos 2 y 3).
- Siguiente paso: revisarlos (que no se herede escala al emparentar el rig, que no se enciendan luces con sombras, nombres de XRI 3), llamar a `Realismo()` y `ArmasDeFaccion()` al final de `ConstructorDuneVR.Construir()` (tras `Navegacion()`), construir y pasar la prueba en Play, añadir comprobaciones en `PruebasDuneVR.cs`, commit, push y comentario en el PR #5.
- No subas los cambios locales de Nina en `Dune/ProjectSettings` (Graphics, Quality, EditorBuildSettings).
- Para probar en las Quest hace falta que Nina active el modo desarrollador (app Meta Horizon) y añada a Unity el módulo Android Build Support; luego configurar OpenXR (perfil Meta Quest).
