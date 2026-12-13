# Qué falta en Dune y cómo corregirlo sin Claude (solo Antigravity/Gemini + Copilot)

Nina no tiene Claude hasta el jueves a las 12:00. Este plan funciona solo con Antigravity/Gemini y Copilot, en tareas pequeñas y probables una a una. No subir nada a GitHub sin aprobación de Nina.


## ⚠️ REGLA OBLIGATORIA — TODO EN 3D REAL, NADA CUTRE NI BARATO

**Todo está hecho en 3D de verdad dentro del mundo.** Sin excepciones:

- Mundo, asentamientos, dunas, props, NPC, trajes, armas, vehículos y efectos: **objetos 3D reales** (meshes, Parts/WedgeParts con volumen, materiales PBR, luces y sombras reales), que se ven bien desde cualquier ángulo y al caminar alrededor.
- **Prohibido**: imágenes superpuestas, billboards o carteles planos haciendo de objeto/personaje/fondo, fondos planos pintados, sprites, planos con textura fingiendo volumen, y cualquier solución cutre o barata que solo se vea bien desde una cámara.
- **Prohibido** disfrazar el mundo con HUD: el HUD es solo interfaz (misión, vida, zona, botones). Nada del mundo ni de los NPC puede ser un elemento de pantalla.
- Si algo no se puede hacer en 3D real con calidad, se dice y se deja pendiente; **no** se sustituye por una imagen ni por un apaño barato.
- Prueba obligatoria de cada tarea: girar la cámara 360° y caminar alrededor de lo creado; si desde algún ángulo se ve plano, como una imagen o como un cartel, está mal y hay que rehacerlo en 3D.

## Estado actual de Dune

Dune es el juego más avanzado de los tres en código: 23 archivos Luau, unas 6.863 líneas.

- **Mundo:** Arrakis abierto 1600x1600 generado por código (`ArrakisWorld`, `ArrakisAsentamientos`, `ArrakisNaves`): Arrakeen, Sietch Tabr, Muralla Escudo/cañones, campos de especia, Carthag/Harkonnen, mar de dunas, asentamientos y horizonte orgánico de dunas.
- **NPC:** `NPCServidor` con Paul, Gurney, Duncan, Liet-Kynes, Stilgar, Chani, Rabban y más, con diálogos y ProximityPrompt. Personajes humanos Rthro/R15.
- **Traje:** `VestuarioServidor` aplica destiltraje por facción (Fremen, Atreides, Harkonnen) con capa, mochila, insignia y ojos de Ibad. Tiene los errores auditados abajo.
- **Manos VR:** `ManosRobot` en cliente, modo VR solo en Quest, avatar invisible en VR y tercera persona en PC.
- **Agarre:** `AgarreServidor` + tecla E en PC y agarre VR, conectado a campaña y martilleador.
- **HUD/interfaz:** `InterfazDune` (1.200 líneas) con interfaz cinematográfica 3D, etiqueta de zona, `Vistas3D`, elección de facción, viaje por mapa y ornitóptero.
- **Misiones:** campaña de 10 misiones en `Misiones.luau` + `CampanaServidor`: Arrakeen → destiltraje → ornitóptero → Kynes → Muralla Escudo → Sietch Tabr → crysknife → especia → Carthag → martilleador/gusano.
- **Tienda:** `TiendaServidor` + `PreciosRobux` (10-100 Robux) y `VIP.luau`.
- **Guardado:** `GuardadoServidor` con DataStore, facción, progreso y guardado con tecla G.
- **Gusano y naves:** `GusanoServidor` (Shai-Hulud letal y montable Fremen), `NavesServidor` (ornitópteros pilotables), `DesiertoServidor` (ritmo en arena abierta llama al gusano).
- **Música:** controlador listo en cliente, pero `Config.Musica.TemaPrincipalId` está vacío y no hay .mp3 en `assets/musica/`: no suena nada hasta subir audio a Creator Hub y pegar el AssetId.

## Qué falta para jugable normal + VR Quest 3

1. **Corregir el traje** (abajo). Es lo más visible.
2. **Probar en Quest 3 real:** manos, agarre, HUD legible, sentarse en ornitóptero, montar gusano. En código está, sin prueba en gafas no se sabe.
3. **Rendimiento Quest:** mundo procedural grande + NPC + luces. Falta medir FPS en Quest y recortar: sin PointLight por jugador, NPC sin colisión, distancias de dibujo y StreamingEnabled revisados.
4. **Música:** subir 1 pista a Creator Hub, pegar AssetId en Config y créditos. Sin eso, silencio.
5. **Modelos del creator store revisados:** iconos y portada existen; faltan modelos fieles a Villeneuve revisados sin scripts desconocidos para ornitóptero, cosechadora y gusano si se quiere más realismo.
6. **Publicación:** place privado de prueba, icono/portada subidos, descripción con nota de fan no oficial, y prueba con otra persona en normal y VR.
7. **Equilibrio:** velocidad de gusano, daño, tiempos de misión y precios Robux solo cosméticos, probados jugando la campaña entera de principio a fin sin trucos.

## Errores del traje (resumen de ERRORES_TRAJE_Y_CORRECCIONES.md)

1. Gurney, Duncan y Rabban (SoldadoRthro) no se tiñen: salen con ropa de plantilla.
2. Liet-Kynes y Chani (MujerR15) conservan ropa original bajo el traje.
3. Traje del jugador tapado si el avatar lleva Shirt/Pants.
4. Capa y mochila se solapan y atraviesan piernas.
5. Insignia y ojos flotan o se hunden según escala del avatar.
6. Piezas del traje tocables/agarrrables en VR (CanQuery/CanTouch).
7. Traje aplicado a los 0,4 s, la descripción del avatar puede sobrescribirlo.
8. NPC con HumanoidRootPart colisionable: bloque invisible en VR.
9. Arma, capa y ojos de NPC sin soldar: flotan si el NPC se mueve.
10. PointLight por jugador y ojos duplicados: coste en Quest 3.

## Prompts para Antigravity, en orden, uno a uno

Regla para Nina: pegar un prompt, esperar, probar en Studio modo normal, luego en Quest 3, y solo entonces el siguiente. Si Antigravity quiere tocar muchos archivos, decirle que pare y haga solo esa tarea.

### Prompt 1 — Inventario sin tocar nada

> **Regla 3D (obligatoria en este prompt):** todo lo que crees o arregles debe ser 3D real en el mundo (meshes/parts con volumen, materiales, luces). Prohibido imágenes superpuestas, billboards/carteles planos, fondos planos, HUD disfrazado de mundo y soluciones cutres o baratas. El HUD es solo interfaz; mundo y NPC, siempre 3D. Al probar, gira la cámara 360°: si algo se ve plano desde algún ángulo, está mal.
```
En el repo Juegos-VR-MetaQuest, carpeta RobloxVR/Dune, haz solo inventario: lista archivos Luau, qué hace cada uno en una línea y errores evidentes que veas. No modifiques ningún archivo. No borres nada. Hoy solo Dune, nada de Marvel ni HTTYD.
```

### Prompt 2 — Traje NPC que no se tiñe

> **Regla 3D (obligatoria en este prompt):** todo lo que crees o arregles debe ser 3D real en el mundo (meshes/parts con volumen, materiales, luces). Prohibido imágenes superpuestas, billboards/carteles planos, fondos planos, HUD disfrazado de mundo y soluciones cutres o baratas. El HUD es solo interfaz; mundo y NPC, siempre 3D. Al probar, gira la cámara 360°: si algo se ve plano desde algún ángulo, está mal.
```
En RobloxVR/Dune/roblox/src/server/NPCServidor.luau, corrige solo esto: el recolor y borrado de Shirt/Pants/SurfaceAppearance solo se aplica a PersonajeHombreRthro. Haz que se aplique también a SoldadoRthro y PersonajeMujerR15, conservando pelo y rostro. No cambies nombres de remotes ni otros archivos. Al terminar dime archivo, líneas cambiadas y cómo probarlo en Studio.
```

### Prompt 3 — Traje del jugador visible

> **Regla 3D (obligatoria en este prompt):** todo lo que crees o arregles debe ser 3D real en el mundo (meshes/parts con volumen, materiales, luces). Prohibido imágenes superpuestas, billboards/carteles planos, fondos planos, HUD disfrazado de mundo y soluciones cutres o baratas. El HUD es solo interfaz; mundo y NPC, siempre 3D. Al probar, gira la cámara 360°: si algo se ve plano desde algún ángulo, está mal.
```
En RobloxVR/Dune/roblox/src/server/VestuarioServidor.luau, corrige solo esto: al aplicar el traje, destruye Shirt, Pants y ShirtGraphic del personaje antes de pintar BodyColors, quita accesorios de torso/espalda que choquen con capa y mochila conservando el pelo, y aplica el traje también tras CharacterAppearanceLoaded además del delay de 0,4 segundos. Una sola tarea, sin tocar otros archivos.
```

### Prompt 4 — Capa, mochila, insignia y ojos

> **Regla 3D (obligatoria en este prompt):** todo lo que crees o arregles debe ser 3D real en el mundo (meshes/parts con volumen, materiales, luces). Prohibido imágenes superpuestas, billboards/carteles planos, fondos planos, HUD disfrazado de mundo y soluciones cutres o baratas. El HUD es solo interfaz; mundo y NPC, siempre 3D. Al probar, gira la cámara 360°: si algo se ve plano desde algún ángulo, está mal.
```
En VestuarioServidor.luau y NPCServidor.luau de Dune, corrige solo geometría del traje: capa Size 1.55x2.2x0.06 con offset (0,-0.55,0.78), mochila en z 0,52 por delante de la capa, insignia con z = -(UpperTorso.Size.Z/2+0.05) y ojos con z = -(Head.Size.Z/2+0.03). En soldarPieza añade CanQuery=false y CanTouch=false. Sin otros cambios.
```

### Prompt 5 — NPC sin bloque invisible ni piezas flotantes

> **Regla 3D (obligatoria en este prompt):** todo lo que crees o arregles debe ser 3D real en el mundo (meshes/parts con volumen, materiales, luces). Prohibido imágenes superpuestas, billboards/carteles planos, fondos planos, HUD disfrazado de mundo y soluciones cutres o baratas. El HUD es solo interfaz; mundo y NPC, siempre 3D. Al probar, gira la cámara 360°: si algo se ve plano desde algún ángulo, está mal.
```
En NPCServidor.luau de Dune, corrige solo esto: CanCollide=false en todas las partes del NPC, y arma/capa/ojos soldados con WeldConstraint a mano/torso/cabeza con Anchored=false en la pieza. Nombra los ojos OjoIbadIzq y OjoIbadDer. Sin tocar diálogos ni misiones.
```

### Prompt 6 — Rendimiento Quest 3

> **Regla 3D (obligatoria en este prompt):** todo lo que crees o arregles debe ser 3D real en el mundo (meshes/parts con volumen, materiales, luces). Prohibido imágenes superpuestas, billboards/carteles planos, fondos planos, HUD disfrazado de mundo y soluciones cutres o baratas. El HUD es solo interfaz; mundo y NPC, siempre 3D. Al probar, gira la cámara 360°: si algo se ve plano desde algún ángulo, está mal.
```
En Dune, quita la PointLight por jugador de VestuarioServidor.luau dejando solo Neon con transparencia en los ojos de Ibad. Revisa StreamingEnabled y distancias en ArrakisWorld sin cambiar el diseño del mundo. Dime qué has tocado y qué FPS debería mirar en Quest 3.
```

### Prompt 7 — Prueba completa de campaña

> **Regla 3D (obligatoria en este prompt):** todo lo que crees o arregles debe ser 3D real en el mundo (meshes/parts con volumen, materiales, luces). Prohibido imágenes superpuestas, billboards/carteles planos, fondos planos, HUD disfrazado de mundo y soluciones cutres o baratas. El HUD es solo interfaz; mundo y NPC, siempre 3D. Al probar, gira la cámara 360°: si algo se ve plano desde algún ángulo, está mal.
```
Sin modificar código: dame una checklist para jugar las 10 misiones de Dune en modo normal y luego en VR Quest 3, misión a misión, con qué debe pasar en cada una según Misiones.luau y qué error apuntar si falla.
```

### Prompt 8 — Música

> **Regla 3D (obligatoria en este prompt):** todo lo que crees o arregles debe ser 3D real en el mundo (meshes/parts con volumen, materiales, luces). Prohibido imágenes superpuestas, billboards/carteles planos, fondos planos, HUD disfrazado de mundo y soluciones cutres o baratas. El HUD es solo interfaz; mundo y NPC, siempre 3D. Al probar, gira la cámara 360°: si algo se ve plano desde algún ángulo, está mal.
```
En Dune, dime exactamente dónde pegar el AssetId de la música subida a Creator Hub en Config.luau y qué escribir en assets/CREDITOS_MUSICA.md. No subas audio ni uses enlaces de YouTube en el juego.
```

## Hasta el jueves a las 12

Sin Claude: Antigravity para código Luau con los prompts de arriba, Copilot para completar líneas en VS Code, y Friday para diseño, revisión de modelos y coordinación. El jueves, con Claude de vuelta, revisión de arquitectura de lo que Antigravity haya cambiado.


## Objetivo visual (referencia The Dune Universe, Roblox)
Mundo cinematográfico, no fotorrealista ni blocky: luz cálida polvorienta, tormentas de arena, dunas/rocas con textura PBR, Future lighting, Atmosphere, sol bajo, asentamientos fieles a Villeneuve (Arrakeen, Sietch Tabr, Carthag, campos de especia), destiltraje oscuro con capa, soldados por facción en filas/patrulla, gusanos gigantes, ornitópteros. Personajes Roblox semi-realistas. Nada de losa plana vacía.

## Funcionamiento completo de Dune (lo que debe ser)
Campaña 10 misiones Arrakeen→destiltraje→ornitóptero→Kynes→Muralla Escudo→Sietch Tabr→crysknife→especia→Carthag→martilleador/gusano. NPC se mueven y trabajan por facción: Fremen patrulla/cosecha/vigía, Atreides guardia/oficial/mecánico, Harkonnen patrulla/obrero. Mundo poblado cerca del spawn, mínimo 3-4 NPC por asentamiento principal, hasta MaxNPC 29. Traje por facción visible, capa/mochila sin solapar, ojos Ibad. Manos/agarre normal (E) y VR, HUD cinematográfico, tienda Robux 10-100 solo cosmético/comodidad, VIP solo quien contacte con Nina y ella apruebe, guardado DataStore, música subida a Creator Hub con AssetId en Config. Modo normal primero; Quest NO se prueba por ahora o nunca, no bloquear por Quest. Sin Claude hasta jueves 12:00: solo Antigravity/Gemini + Copilot, una tarea por prompt.

## Reglas para Antigravity (pegar al inicio de cada sesión)
```
Trabajas solo en RobloxVR/Dune. Una sola tarea por prompt. No toques Marvel ni HTTYD. No borres archivos. No cambies nombres de remotes, misiones ni diálogos salvo que el prompt lo diga. Antes de editar dime archivo y líneas; al terminar dime qué cambiaste, cómo probarlo en Studio modo normal y qué debe verse si está bien. Si quieres tocar más de 2 archivos, para y pregunta.
```

## Qué falta, en orden de prioridad (detalle)
1. NPC estatuas anclados, sin MoveTo/rutinas, solo 8: ver NPC_Y_MUNDO_NO_FUNCIONAN.md. Sin esto no hay juego vivo.
2. Mundo losa vacía: asentamientos planos, decenas de bloques, lugares a 300-800 studs, colocarRelievePBR vacía.
3. Traje: SoldadoRthro/MujerR15 no se tiñen, jugador tapado por Shirt/Pants, capa/mochila solapadas, insignia/ojos flotantes, piezas tocables VR, PointLight por jugador.
4. Música sin sonar: AssetId vacío.
5. Campaña sin jugar entera sin trucos en normal.
6. Rendimiento/Quest: no probar ahora; solo no añadir luces por jugador ni colisiones inútiles.

## Prompts mascaítos extra (uno a uno, probar en normal entre cada uno)
Cada prompt: pegar, esperar, Play en Studio normal, mirar consola, comprobar "debe verse", apuntar error exacto si falla, no seguir al siguiente si falla.

### Prompt A — Tormenta y luz cinematográfica

> **Regla 3D (obligatoria en este prompt):** todo lo que crees o arregles debe ser 3D real en el mundo (meshes/parts con volumen, materiales, luces). Prohibido imágenes superpuestas, billboards/carteles planos, fondos planos, HUD disfrazado de mundo y soluciones cutres o baratas. El HUD es solo interfaz; mundo y NPC, siempre 3D. Al probar, gira la cámara 360°: si algo se ve plano desde algún ángulo, está mal.
Archivo: ArrakisWorld/DesiertoServidor. No tocar NPC/misiones.
```
En Dune, añade solo ambiente: Atmosphere cálida, niebla de polvo suave, sol bajo y tormenta de arena periódica que reduzca visibilidad 30s sin matar al jugador. No toques NPC, traje ni misiones. Prueba normal: al dar Play en Arrakeen se ve luz cálida y polvo; a los minutos entra tormenta y se ve peor. Error a apuntar: pantalla blanca/negra o FPS caído.
```
### Prompt B — Combate y especia (referencia, sin copiar)

> **Regla 3D (obligatoria en este prompt):** todo lo que crees o arregles debe ser 3D real en el mundo (meshes/parts con volumen, materiales, luces). Prohibido imágenes superpuestas, billboards/carteles planos, fondos planos, HUD disfrazado de mundo y soluciones cutres o baratas. El HUD es solo interfaz; mundo y NPC, siempre 3D. Al probar, gira la cámara 360°: si algo se ve plano desde algún ángulo, está mal.
```
En Dune, revisa solo que crysknife/espada y cosecha de especia funcionen en normal con tecla E, con pausa y efecto visual simple. No añadas sistemas nuevos ni toques campaña. Prueba: equipar, golpear objetivo, cosechar especia y ver contador. Error: no equipa, no cuenta, consola roja.
```
### Prompt C — Cierre de sesión

> **Regla 3D (obligatoria en este prompt):** todo lo que crees o arregles debe ser 3D real en el mundo (meshes/parts con volumen, materiales, luces). Prohibido imágenes superpuestas, billboards/carteles planos, fondos planos, HUD disfrazado de mundo y soluciones cutres o baratas. El HUD es solo interfaz; mundo y NPC, siempre 3D. Al probar, gira la cámara 360°: si algo se ve plano desde algún ángulo, está mal.
```
Sin modificar código: resume archivos tocados hoy, pruebas hechas en normal, qué se vio bien, errores pendientes con archivo/línea y siguiente tarea única. No generes nada más.
```
