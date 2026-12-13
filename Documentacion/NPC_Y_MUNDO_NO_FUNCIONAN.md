# Dune: por qué los NPC no se mueven, no trabajan y el mundo se ve vacío

Auditoría del repo `MarinaDP2006/Juegos-VR-MetaQuest`, carpeta `RobloxVR/Dune/roblox`.
Sin Claude hasta el jueves 12:00: todo está pensado para Antigravity/Gemini y Copilot.
No se ha subido nada a GitHub.


## ⚠️ REGLA OBLIGATORIA — TODO EN 3D REAL, NADA CUTRE NI BARATO

**Todo está hecho en 3D de verdad dentro del mundo.** Sin excepciones:

- Mundo, asentamientos, dunas, props, NPC, trajes, armas, vehículos y efectos: **objetos 3D reales** (meshes, Parts/WedgeParts con volumen, materiales PBR, luces y sombras reales), que se ven bien desde cualquier ángulo y al caminar alrededor.
- **Prohibido**: imágenes superpuestas, billboards o carteles planos haciendo de objeto/personaje/fondo, fondos planos pintados, sprites, planos con textura fingiendo volumen, y cualquier solución cutre o barata que solo se vea bien desde una cámara.
- **Prohibido** disfrazar el mundo con HUD: el HUD es solo interfaz (misión, vida, zona, botones). Nada del mundo ni de los NPC puede ser un elemento de pantalla.
- Si algo no se puede hacer en 3D real con calidad, se dice y se deja pendiente; **no** se sustituye por una imagen ni por un apaño barato.
- Prueba obligatoria de cada tarea: girar la cámara 360° y caminar alrededor de lo creado; si desde algún ángulo se ve plano, como una imagen o como un cartel, está mal y hay que rehacerlo en 3D.

## La verdad en una frase

Nina tiene razón: eso **no está en el juego**. El código promete personajes humanos con diálogos y un mundo abierto 1600×1600, pero los NPC nacen **anclados como estatuas**, no existe ni una línea de movimiento ni de rutina por facción, solo hay **8 NPC** para 8 lugares separados por cientos de studs, y los asentamientos son unas decenas de piezas de bloque sobre mesetas planas. En pantalla: estatuas en un desierto enorme y vacío.

## Causa raíz 1: los NPC están anclados a propósito en el código

En `src/server/NPCServidor.luau`:

- Línea 300: al clonar la plantilla, **todas** las piezas se ponen `desc.Anchored = true`. Un personaje anclado no puede caminar aunque tenga Humanoid.
- Línea 384: el fallback humanoide hace lo mismo, `d.Anchored = true`.
- Líneas 192, 207, 217, 242, 253, 268: arma, capa, insignia y ojos de Ibad también `Anchored = true` y **sin soldar** (no hay WeldConstraint ni Motor6D). Si el NPC se moviera, el traje se quedaría flotando donde nació.
- Línea 301 y 385: `CanCollide = (desc.Name == "HumanoidRootPart")`, bloque invisible que empuja al jugador en VR y en normal.
- Búsqueda en todo `src/`: **cero** `Humanoid:MoveTo`, cero `PathfindingService`, cero `WalkSpeed` de NPC, cero rutinas, cero bucles de patrulla. El único WalkSpeed del proyecto es el del jugador (`src/client/init.client.luau:119`).
- Líneas 320-323 y 378-381: al Humanoid solo se le apaga el nombre y la salud. No se le da velocidad, ni animación de andar, ni destino.
- La lista `LISTA_NPC` (líneas 30-175) solo define nombre, facción, lugar, desplazamiento fijo, plantilla, arma, colores y un diálogo. **No hay campo de rutina, trabajo ni puntos de patrulla.** La facción solo sirve para el color del traje y la etiqueta.
- Solo hay **8 NPC** (Paul, Gurney, Duncan, Liet-Kynes, Fedaykin, Stilgar, Chani, Rabban), uno por lugar, aunque `Config.MaxNPC = 29` (`src/shared/Config.luau:6`). Cada asentamiento tiene como mucho 1-2 figuras quietas: por eso se ve vacío aunque el NPC se viera.

## Causa raíz 2: el mundo es enorme, plano y se genera solo al dar a Play

- `ArrakisWorld.build()` (`src/server/ArrakisWorld.luau:292-332`) borra el Terrain y lo esculpe en tiempo de ejecución. En modo edición de Studio no hay mundo: se ve vacío o la baseplate. Solo existe tras Play, y tarda: escribe 1536×1536 studs en bloques con `task.wait()` por columna (líneas 67-118).
- Los 8 lugares están a 300-800 studs entre sí (`Config.LugaresInfo`, líneas 81-170: Arrakeen -440,-380; Sietch -410,330; Carthag 380,-400...). Caminando a 10-20 studs/s son minutos de arena sin nada.
- Cada asentamiento se aplana a propósito: `PLATAFORMAS_PLANAS` (líneas 21-29) deja mesetas a altura -1.2 sin dunas, y encima `ArrakisAsentamientos.luau` coloca unas decenas de piezas `Part`/`WedgePart` de bloque (plaza, monolitos, un edificio interior, 4 palmeras, faroles). No hay calles, mercado, cajas, tiendas de campaña, vehículos aparcados, rocas repartidas ni props entre edificios. Resultado visual: bloques brutalistas sueltos sobre una losa plana.
- `colocarRelievePBR` (líneas 129-131) está **vacía**: solo un comentario. No hay cordilleras PBR ni modelos de la tienda colocados salvo farol, cuchillo y palmera si existen en ServerStorage/Modelos.
- `StreamingEnabled = true` en `default.project.json`: en un mundo de 1600, lo lejano ni se carga; desde Arrakeen no se ve vida en ningún otro sitio.
- El `.rbxlx` local sí contiene los scripts (1 Script, 1 LocalScript, 20 ModuleScript) y las plantillas, así que **no es un problema de Rojo sin sincronizar**: el código que corre es este, y este código deja los NPC quietos. Si se abre una copia vieja del lugar o se juega sin sincronizar Rojo, además faltarían los cambios nuevos, pero la causa principal es el código.

## Qué hay que implementar (orden, una tarea cada vez)

1. **Desanclar y soldar**: NPC con piezas sin anclar, HumanoidRootPart sin colisión, arma/capa/insignia/ojos soldados con WeldConstraint a torso/cabeza/mano, CanQuery/CanTouch en false en piezas del traje.
2. **Movimiento básico**: Humanoid WalkSpeed 8-12, `Humanoid:MoveTo` entre 2-4 puntos de patrulla por NPC, pausa y giro al llegar, reintento si se atasca (MoveToFinished con timeout y salto pequeño).
3. **Rutinas por facción** con campo `rutina` en cada NPC:
   - Fremen: patrulla del sietch, vigía que sube y baja, cosechador que se agacha junto a la especia, aguador que va del estanque a la sala común.
   - Atreides: guardia que patrulla la plaza, oficial que va del palacio al puerto, mecánico junto al ornitóptero.
   - Harkonnen: patrulla de Carthag, obrero de fundición que lleva cajas, guardia de plataforma.
   - Neutrales: piloto en la zona de aterrizaje, planetóloga entre refugios.
4. **Población ambiental**: generador de NPC de fondo (guardias, obreros, fremen) hasta acercarse a MaxNPC 29, con nombres genéricos por facción, reutilizando plantillas y trajes ya corregidos. Mínimo 3-4 por asentamiento principal.
5. **Mundo no vacío**: props repartidos por código en cada asentamiento (cajas, barriles, tiendas, rocas, restos de nave, carteles, caminos de piedra entre edificios), scatter de rocas y arbustos secos entre lugares, y reducir la sensación de vacío acercando actividad al spawn de cada facción.
6. **Prueba en normal primero** (Nina no prueba Quest por ahora): Play en Studio, consola sin errores, ver NPC caminando en Arrakeen y Sietch, hablar con uno en movimiento (el ProximityPrompt debe seguirle al ir soldado a su torso).

## Prompts exactos para Antigravity (pegar uno a uno, probar entre cada uno)

### Prompt 1 — Inventario sin tocar nada

> **Regla 3D (obligatoria en este prompt):** todo lo que crees o arregles debe ser 3D real en el mundo (meshes/parts con volumen, materiales, luces). Prohibido imágenes superpuestas, billboards/carteles planos, fondos planos, HUD disfrazado de mundo y soluciones cutres o baratas. El HUD es solo interfaz; mundo y NPC, siempre 3D. Al probar, gira la cámara 360°: si algo se ve plano desde algún ángulo, está mal.
```
En RobloxVR/Dune/roblox, lee src/server/NPCServidor.luau, ArrakisWorld.luau, ArrakisAsentamientos.luau, init.server.luau y src/shared/Config.luau. No modifiques nada. Dime: cuántos NPC se crean, si están anclados, si existe algún MoveTo/Pathfinding/rutina, y qué piezas construye cada asentamiento. Responde con archivo y línea.
```

### Prompt 2 — NPC que caminan (solo movimiento, sin rutinas aún)

> **Regla 3D (obligatoria en este prompt):** todo lo que crees o arregles debe ser 3D real en el mundo (meshes/parts con volumen, materiales, luces). Prohibido imágenes superpuestas, billboards/carteles planos, fondos planos, HUD disfrazado de mundo y soluciones cutres o baratas. El HUD es solo interfaz; mundo y NPC, siempre 3D. Al probar, gira la cámara 360°: si algo se ve plano desde algún ángulo, está mal.
```
En src/server/NPCServidor.luau: los NPC nacen Anchored=true (líneas ~300 y ~384) y por eso no se mueven. Corrige solo esto: piezas del NPC sin anclar, HumanoidRootPart CanCollide=false, arma/capa/insignia/ojos soldados con WeldConstraint a mano/torso/cabeza y CanQuery=false, CanTouch=false. Añade a cada NPC 3 puntos de patrulla alrededor de su lugar (desplazamientos en su definición) y un bucle con Humanoid:MoveTo, WalkSpeed 10, pausa de 3-6 s al llegar y giro hacia el siguiente punto. Si MoveToFinished no llega en 8 s, salta y pasa al siguiente punto. No cambies diálogos, trajes ni misiones. Prueba: en Play, Paul y Stilgar deben caminar y su capa y arma moverse con ellos.
```

### Prompt 3 — Rutinas por facción

> **Regla 3D (obligatoria en este prompt):** todo lo que crees o arregles debe ser 3D real en el mundo (meshes/parts con volumen, materiales, luces). Prohibido imágenes superpuestas, billboards/carteles planos, fondos planos, HUD disfrazado de mundo y soluciones cutres o baratas. El HUD es solo interfaz; mundo y NPC, siempre 3D. Al probar, gira la cámara 360°: si algo se ve plano desde algún ángulo, está mal.
```
Añade campo rutina a cada NPC de LISTA_NPC en NPCServidor.luau y ejecútala: Fremen patrulla/vigía/cosecha de especia con pausa agachado junto a un brillo de especia; Atreides guardia de plaza y oficial palacio-puerto; Harkonnen patrulla de Carthag y obrero que va y viene de la fundición; Duncan entre ornitópteros; Liet-Kynes entre refugios. Cada rutina es una lista de paradas {posicion, esperaSegundos, accion} reutilizando el movimiento del paso anterior. Sin animaciones externas: usa pausas, giros y agacharse bajando el HumanoidRootPart no; si no hay animación, quédate quieto mirando el punto de trabajo. No rompas el diálogo con ProximityPrompt.
```

### Prompt 4 — Población ambiental hasta 29

> **Regla 3D (obligatoria en este prompt):** todo lo que crees o arregles debe ser 3D real en el mundo (meshes/parts con volumen, materiales, luces). Prohibido imágenes superpuestas, billboards/carteles planos, fondos planos, HUD disfrazado de mundo y soluciones cutres o baratas. El HUD es solo interfaz; mundo y NPC, siempre 3D. Al probar, gira la cámara 360°: si algo se ve plano desde algún ángulo, está mal.
```
Crea NPC de fondo reutilizando plantillas y trajes de NPCServidor: 4 guardias/obrero en Arrakeen, 4 fremen en Sietch Tabr, 4 harkonnen en Carthag, 2 en Zona de Aterrizaje, 2 en Campos de Especia, 2 en Refugios, sin pasar Config.MaxNPC=29 contando los 8 con nombre. Nombres genéricos por facción, sin diálogo de misión, con patrullas cortas de su rutina. Si baja el rendimiento en Studio, reduce primero los de lugares lejanos al spawn.
```

### Prompt 5 — Asentamientos no vacíos

> **Regla 3D (obligatoria en este prompt):** todo lo que crees o arregles debe ser 3D real en el mundo (meshes/parts con volumen, materiales, luces). Prohibido imágenes superpuestas, billboards/carteles planos, fondos planos, HUD disfrazado de mundo y soluciones cutres o baratas. El HUD es solo interfaz; mundo y NPC, siempre 3D. Al probar, gira la cámara 360°: si algo se ve plano desde algún ángulo, está mal.
```
En ArrakisAsentamientos.luau añade props por código en cada asentamiento sin modelos externos: cajas, barriles, tiendas de campaña, rocas, restos metálicos, carteles de facción, caminos de losas entre edificios y faroles ya existentes reutilizados. Mínimo 25 props por asentamiento principal, todos Anchored, CanCollide solo en los grandes. Añade scatter de rocas y arbustos secos entre asentamientos usando alturaTerrenoEn de ArrakisWorld, máximo 300 piezas en todo el mapa. Objetivo: desde el spawn de Arrakeen se ve actividad y objetos, no una losa vacía.
```

### Prompt 6 — Verificación en normal

> **Regla 3D (obligatoria en este prompt):** todo lo que crees o arregles debe ser 3D real en el mundo (meshes/parts con volumen, materiales, luces). Prohibido imágenes superpuestas, billboards/carteles planos, fondos planos, HUD disfrazado de mundo y soluciones cutres o baratas. El HUD es solo interfaz; mundo y NPC, siempre 3D. Al probar, gira la cámara 360°: si algo se ve plano desde algún ángulo, está mal.
```
Sin tocar Quest/VR: dime cómo probar en Roblox Studio en modo normal que (1) los NPC caminan con capa y arma soldadas, (2) cada facción hace su rutina, (3) hablar con un NPC en movimiento funciona, (4) la consola no da errores. Si algo falla, corrige solo eso y dime archivo y línea.
```

## Nota para el jueves

Claude vuelve el jueves a las 12:00. Hasta entonces Antigravity debe hacer una tarea por prompt y Nina probar en normal tras cada una. No generar todo de golpe: fue así como el código llegó a prometer vida que en juego no existe.


## Objetivo visual (referencia The Dune Universe, Roblox)
Mundo cinematográfico, no fotorrealista ni blocky: luz cálida polvorienta, tormentas de arena, dunas/rocas con textura PBR, Future lighting, Atmosphere, sol bajo, asentamientos fieles a Villeneuve (Arrakeen, Sietch Tabr, Carthag, campos de especia), destiltraje oscuro con capa, soldados por facción en filas/patrulla, gusanos gigantes, ornitópteros. Personajes Roblox semi-realistas. Nada de losa plana vacía.

## Funcionamiento completo de Dune (lo que debe ser)
Campaña 10 misiones Arrakeen→destiltraje→ornitóptero→Kynes→Muralla Escudo→Sietch Tabr→crysknife→especia→Carthag→martilleador/gusano. NPC se mueven y trabajan por facción: Fremen patrulla/cosecha/vigía, Atreides guardia/oficial/mecánico, Harkonnen patrulla/obrero. Mundo poblado cerca del spawn, mínimo 3-4 NPC por asentamiento principal, hasta MaxNPC 29. Traje por facción visible, capa/mochila sin solapar, ojos Ibad. Manos/agarre normal (E) y VR, HUD cinematográfico, tienda Robux 10-100 solo cosmético/comodidad, VIP solo quien contacte con Nina y ella apruebe, guardado DataStore, música subida a Creator Hub con AssetId en Config. Modo normal primero; Quest NO se prueba por ahora o nunca, no bloquear por Quest. Sin Claude hasta jueves 12:00: solo Antigravity/Gemini + Copilot, una tarea por prompt.

## Reglas para Antigravity (pegar al inicio de cada sesión)
```
Trabajas solo en RobloxVR/Dune. Una sola tarea por prompt. No toques Marvel ni HTTYD. No borres archivos. No cambies nombres de remotes, misiones ni diálogos salvo que el prompt lo diga. Antes de editar dime archivo y líneas; al terminar dime qué cambiaste, cómo probarlo en Studio modo normal y qué debe verse si está bien. Si quieres tocar más de 2 archivos, para y pregunta.
```

## Prompts mascaítos extra (uno a uno)
### Prompt 7 — Animación de andar

> **Regla 3D (obligatoria en este prompt):** todo lo que crees o arregles debe ser 3D real en el mundo (meshes/parts con volumen, materiales, luces). Prohibido imágenes superpuestas, billboards/carteles planos, fondos planos, HUD disfrazado de mundo y soluciones cutres o baratas. El HUD es solo interfaz; mundo y NPC, siempre 3D. Al probar, gira la cámara 360°: si algo se ve plano desde algún ángulo, está mal.
Archivo: NPCServidor. No tocar diálogos/trajes/misiones.
```
Añade animación de andar a NPC usando la animación por defecto del Humanoid si existe; si no, balanceo suave de brazos al moverse. Prueba normal: Paul camina y mueve brazos/piernas, al parar se queda quieto. Error: T-pose, se desliza sin mover piernas, consola roja.
```
### Prompt 8 — Trabajo visible por facción

> **Regla 3D (obligatoria en este prompt):** todo lo que crees o arregles debe ser 3D real en el mundo (meshes/parts con volumen, materiales, luces). Prohibido imágenes superpuestas, billboards/carteles planos, fondos planos, HUD disfrazado de mundo y soluciones cutres o baratas. El HUD es solo interfaz; mundo y NPC, siempre 3D. Al probar, gira la cámara 360°: si algo se ve plano desde algún ángulo, está mal.
```
Cada NPC en su parada de trabajo debe mirar su punto, esperar 5-10s y hacer gesto simple: cosechador agachado junto a especia, guardia mirando plaza, obrero junto a cajas, mecánico junto a ornitóptero. Sin animaciones externas. Prueba: en Sietch un Fremen cosecha, en Arrakeen un Atreides vigila, en Carthag un Harkonnen trabaja. Error: miran a la pared, atraviesan objetos, se quedan atascados.
```
### Prompt 9 — Anti-atasco y rendimiento

> **Regla 3D (obligatoria en este prompt):** todo lo que crees o arregles debe ser 3D real en el mundo (meshes/parts con volumen, materiales, luces). Prohibido imágenes superpuestas, billboards/carteles planos, fondos planos, HUD disfrazado de mundo y soluciones cutres o baratas. El HUD es solo interfaz; mundo y NPC, siempre 3D. Al probar, gira la cámara 360°: si algo se ve plano desde algún ángulo, está mal.
```
Si un NPC no llega en 8s, salta una vez y pasa al siguiente punto; máximo 29 NPC; NPC lejanos al jugador pausan su bucle. Prueba normal 5 minutos: ningún NPC atascado contra pared, consola sin errores, FPS estable. Error apuntar: nombre NPC, lugar y qué hacía.
```
### Prompt 10 — Checklist final normal (sin Quest)

> **Regla 3D (obligatoria en este prompt):** todo lo que crees o arregles debe ser 3D real en el mundo (meshes/parts con volumen, materiales, luces). Prohibido imágenes superpuestas, billboards/carteles planos, fondos planos, HUD disfrazado de mundo y soluciones cutres o baratas. El HUD es solo interfaz; mundo y NPC, siempre 3D. Al probar, gira la cámara 360°: si algo se ve plano desde algún ángulo, está mal.
```
Sin modificar código: checklist Play normal: spawn Arrakeen con vida visible, NPC caminando con capa/arma, hablar con NPC en movimiento, viajar a Sietch y Carthag y ver rutinas, consola limpia. Quest no se prueba. Dame resultado punto por punto.
```
