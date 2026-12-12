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
- Realismo visual (`ConstructorVisual.Realismo`): cielo de Arrakis, sietch con más luz y menos bruma, rocas con textura y normal, polvo que sigue a la cámara (`PolvoDesierto`), objetos grandes marcados como oclusores. La oclusión se hornea aparte con **Dune VR › Hornear oclusión** (tarda; no se hace al construir).
- Armas (`ConstructorArmas.ArmasDeFaccion`): crys y espada (ya existían), pistola Atreides, láser Harkonnen y cinturón del escudo Holtzman (`EscudoHoltzman`: botón A/X, 8 s, frena golpes rápidos y deja pasar los lentos), en el sietch, la residencia Atreides y la fortaleza Harkonnen. Golpes al muñeco y a los soldados Harkonnen con `RecibeGolpe`.
- Modelos según las fotos de referencia de Nina (`Dune/img`, solo para mirar; no se suben ni se usan como textura): ornitópteros con 4 pares de alas de libélula y cabina de dos cristales, gusano con boca de dientes y anillos, sietch con estratos de arenisca, haces de luz y fachada tallada, torres de Arrakeen con almenas. Helpers de malla en `MallasDune.cs`; las mallas se rehacen en cada construcción.
- NPC y vista previa de medio cuerpo (decisión de Nina): `RobotHumanoide.medioCuerpo` (en KitComun, desactivado por defecto para HTTYD), con remate redondeado y aro luminoso en la cintura.
- Quest: módulo Android (SDK, NDK, OpenJDK) instalado en Unity 6000.6.11f1. **Dune VR › Configurar URP para Quest** asigna OpenXR en Android y activa los perfiles de mando de Quest.

## Falta (en orden)
1. Comprobar en Play los haces de luz del sietch (se dieron la vuelta y se hicieron más tenues; aún sin captura nueva).
2. Hecho y probado en Play el 11-dic (PRUEBA OK, capturas vista_nave_estrellada, vista_explosion_especia, vista_cuenca_hagga, vista_cosechadora, vista_sietch_interior): `ConstructorDesierto.cs` con dos naves estrelladas, explosión de especia (columna con prewarm) y la Cuenca Hagga de la novela (llano hundido en (-80, 1180) al pie de la Muralla Escudo, con afloramientos y arena dura); rueda de la cosechadora con aro y 10 cangilones; rayos del sietch tenues y anchos abajo. La Aldea Harko es del videojuego Dune Awakening: no se recrea. Pendiente: dar forma de roca menos cúbica a los afloramientos.
3. Probar con las Quest y ajustar: vehículos (asiento, sensibilidad, mareo), lanzar objetos, armas (disparo, escudo), rendimiento a 72 fps. Falta que Nina active el modo desarrollador (app Meta Horizon); después, Configurar URP para Quest, cambiar la plataforma a Android y Build And Run.
4. La oclusión se estaba horneando en el editor de Nina (11-dic); comprobar que terminó y medir rendimiento en el casco.
5. Fuera del finde: el evento de huir del gusano (no el gusano como transporte).

Al acabar cada punto: commit en esta rama, push y un comentario corto en el PR #5 (qué se hizo, qué se probó y qué no).

## Notas
- No subas los cambios locales de Nina en `Dune/ProjectSettings` (Graphics, Quality, EditorBuildSettings, ProjectSettings) ni `Marvel/ROBLOX_VR.md`.
- Si Nina tiene el editor abierto, las pruebas se lanzan desde su ventana: **Dune VR › Pruebas › Configurar y construir todo** y **Probar el mapa en Play**; el informe y las capturas quedan en `%LOCALAPPDATA%\Temp\DefaultCompany\Dune\PruebasDuneVR`.
- La comprobación de gravedad de la prueba falló una vez (0,91 m) y pasó al repetir (0,01 m): depende de cuántos fotogramas da tiempo a simular en modo batch.
