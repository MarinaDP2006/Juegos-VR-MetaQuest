# Dune completo — funcionamiento, qué falta y cómo arreglarlo

Documento maestro de Dune para Nina, Antigravity/Gemini y Copilot.
Actualizado: 2026-12-14. Nos centramos en Dune; Marvel y HTTYD quedan en pausa.
Sin Claude hasta el jueves a las 12:00: todo funciona solo con Antigravity + Copilot.
Quest 3: Nina no lo probará por ahora, quizá en otro momento o nunca. Prioridad: modo normal.

> La verdad hoy: el código promete un Arrakis vivo, pero en el juego los NPC no se mueven ni trabajan y el mundo se ve vacío. Eso es lo primero que hay que arreglar, antes que nada bonito.


## ⚠️ REGLA OBLIGATORIA — TODO EN 3D REAL, NADA CUTRE NI BARATO

**Todo está hecho en 3D de verdad dentro del mundo.** Sin excepciones:

- Mundo, asentamientos, dunas, props, NPC, trajes, armas, vehículos y efectos: **objetos 3D reales** (meshes, Parts/WedgeParts con volumen, materiales PBR, luces y sombras reales), que se ven bien desde cualquier ángulo y al caminar alrededor.
- **Prohibido**: imágenes superpuestas, billboards o carteles planos haciendo de objeto/personaje/fondo, fondos planos pintados, sprites, planos con textura fingiendo volumen, y cualquier solución cutre o barata que solo se vea bien desde una cámara.
- **Prohibido** disfrazar el mundo con HUD: el HUD es solo interfaz (misión, vida, zona, botones). Nada del mundo ni de los NPC puede ser un elemento de pantalla.
- Si algo no se puede hacer en 3D real con calidad, se dice y se deja pendiente; **no** se sustituye por una imagen ni por un apaño barato.
- Prueba obligatoria de cada tarea: girar la cámara 360° y caminar alrededor de lo creado; si desde algún ángulo se ve plano, como una imagen o como un cartel, está mal y hay que rehacerlo en 3D.

## 1. Objetivo visual (referencia: The Dune Universe, Roblox)

Reel de referencia visto: https://www.instagram.com/reel/De3niSDhhYl/ — The Dune Universe en Roblox.
No es fotorrealista y los personajes siguen siendo avatares Roblox, pero el mundo es cinematográfico.
Ese es el nivel a copiar, con las ideas de funcionamiento de Nina:

- Luz cálida y polvorienta, sol bajo, Atmosphere, niebla cálida, Future lighting.
- Dunas orgánicas con relieve y rocas con textura, no una losa plana ni bloques brutalistas.
- Tormentas de arena anaranjadas que reducen visibilidad y son peligrosas.
- Gusanos gigantes emergiendo de la arena, ornitóptero sobrevolando el desierto.
- Soldados por facciones formados, combate cuerpo a cuerpo con chispas.
- Asentamiento desértico con palmeras, cueva con cristales, minería y fabricación como referencia.
- Nada blocky en el entorno: meshes, materiales PBR, props por todas partes.
- Lugares fieles a Villeneuve: Arrakeen, Sietch Tabr, campos de especia, Carthag/Harkonnen, Muralla Escudo.

## 2. Funcionamiento completo de Dune (cómo debe ser)

### Campaña: 10 misiones
En `Misiones.luau` + `CampanaServidor`, jugable entera sin trucos:
Arrakeen → destiltraje → ornitóptero → Kynes → Muralla Escudo → Sietch Tabr → crysknife → especia → Carthag → martilleador/gusano.

### NPC por facción, moviéndose y trabajando
Esto es el corazón del juego y hoy NO está en el juego (ver sección 3). Debe ser:
- NPC desanclados, soldados, caminando con Humanoid:MoveTo / Pathfinding, WalkSpeed 8-12, pausa y giro al llegar, reintento si se atasca.
- Rutinas por facción, con campo `rutina` en cada NPC:
  - Fremen: patrulla del sietch, vigía que sube y baja, cosechador agachado junto a la especia, aguador del estanque a la sala común.
  - Atreides: guardia patrullando la plaza, oficial del palacio al puerto, mecánico junto al ornitóptero.
  - Harkonnen: patrulla de Carthag, obrero de fundición llevando cajas, guardia de plataforma.
  - Neutrales: piloto en zona de aterrizaje, planetóloga (Liet-Kynes) entre refugios, Duncan entre ornitópteros.
- Población ambiental hasta `Config.MaxNPC = 29`: guardias, obreros y fremen de fondo, mínimo 3-4 por asentamiento principal, nombres genéricos por facción.
- Diálogo con ProximityPrompt funcionando también con el NPC en movimiento (prompt soldado a su torso).
- Personajes con nombre: Paul, Gurney, Duncan, Liet-Kynes, Fedaykin, Stilgar, Chani, Rabban.

### Mundo poblado, no vacío
- Arrakis abierto 1600x1600 (`ArrakisWorld`, `ArrakisAsentamientos`, `ArrakisNaves`): Arrakeen, Sietch Tabr, Muralla Escudo/cañones, campos de especia, Carthag, mar de dunas.
- Cada asentamiento con calles, mercado, cajas, barriles, tiendas, rocas, restos metálicos, carteles de facción, caminos de losas, faroles, cosechadoras y ornitópteros aparcados. Mínimo 25 props por asentamiento principal.
- Scatter de rocas y arbustos secos entre asentamientos, máximo 300 piezas en todo el mapa.
- Actividad cerca del spawn de cada facción: desde Arrakeen se debe ver vida y objetos, no arena vacía minutos caminando.
- Peligros ambientales: ritmo en arena abierta llama al gusano (`DesiertoServidor`), Shai-Hulud letal y montable Fremen (`GusanoServidor`), tormentas de arena.

### Traje destiltraje
- `VestuarioServidor` aplica traje por facción (Fremen, Atreides, Harkonnen) con capa, mochila, insignia y ojos de Ibad.
- Visible siempre, también si el avatar lleva Shirt/Pants. Capa y mochila sin solapar ni atravesar piernas. Insignia y ojos pegados según escala del avatar.
- Piezas no tocables ni agarrrables en VR (CanQuery/CanTouch en false).

### Manos y agarre, normal + VR
- Modo normal PC primero: tecla E para agarrar (`AgarreServidor`), tercera persona.
- VR Quest 3 cuando Nina quiera (o nunca): `ManosRobot`, avatar invisible en VR, agarre con manos, HUD legible, sentarse en ornitóptero, montar gusano. Sin probar en gafas no se da por hecho.
- Ornitópteros pilotables (`NavesServidor`).

### HUD e interfaz
- `InterfazDune` cinematográfica 3D, etiqueta de zona, `Vistas3D`, elección de facción, viaje por mapa y ornitóptero.

### Tienda, Robux y VIP
- `TiendaServidor` + `PreciosRobux`: desbloqueos de 10 a 100 Robux según lo que se desbloquee (10 cosmético menor, 25 objeto útil, 50 zona/montura/variante, 100 pack grande). Solo cosmético/comodidad/extra, nada de pagar para pasar misiones principales.
- VIP solo quien contacte con Nina y ella apruebe: su UserId entra en la lista VIP del servidor (`VIP.luau`). No se compra solo en el juego.
- Comunidad compartida de los 3 juegos.

### Guardado
- `GuardadoServidor` con DataStore: facción, progreso de campaña, guardado con tecla G.

### Música
- Controlador listo en cliente. Falta subir audio a Creator Hub, pegar AssetId en `Config.Musica.TemaPrincipalId` y créditos en `assets/CREDITOS_MUSICA.md`. Roblox no reproduce audio de YouTube y revisa lo subido.
- Hasta entonces: silencio.

## 3. Qué falta hoy (auditado en el repo)

### NPC estatuas
- `NPCServidor.luau` líneas ~300 y ~384: todas las piezas nacen `Anchored = true`. Un NPC anclado no camina.
- Arma, capa, insignia y ojos también anclados y sin soldar: si el NPC se moviera, quedarían flotando.
- Cero `MoveTo`, cero Pathfinding, cero rutinas en todo `src/`. La facción solo cambia color y etiqueta.
- Solo 8 NPC para 8 lugares, aunque `MaxNPC = 29`. Cada asentamiento tiene 1-2 figuras quietas.
- HumanoidRootPart colisionable: bloque invisible que empuja al jugador.

### Mundo losa vacía
- Mundo 1600x1600 generado solo al dar a Play; en edición se ve vacío. Lugares a 300-800 studs entre sí: minutos de arena sin nada.
- Asentamientos aplanados a mesetas con unas decenas de piezas de bloque. Sin calles, mercado ni props entre edificios.
- `colocarRelievePBR` vacía: no hay cordilleras PBR ni modelos colocados salvo farol, cuchillo y palmera si existen.
- StreamingEnabled: lo lejano ni se carga; desde el spawn no se ve vida.

### Errores del traje
1. Gurney, Duncan y Rabban (SoldadoRthro) no se tiñen: salen con ropa de plantilla.
2. Liet-Kynes y Chani (MujerR15) conservan su ropa original bajo el traje.
3. Traje del jugador tapado si el avatar lleva Shirt/Pants (solo se cambia BodyColors).
4. Capa (z 0,62, alto 2,85) y mochila (z 0,68) se solapan y atraviesan piernas.
5. Insignia y ojos con offsets fijos: flotan o se hunden según escala del avatar.
6. Piezas del traje tocables/agarrrables en VR: falta CanQuery/CanTouch en false.
7. Traje aplicado a los 0,4 s: la descripción del avatar puede sobrescribirlo después.
8. PointLight por jugador con ojos Ibad y nombres de ojos duplicados: coste en Quest 3.
9. Tinte de pelo tiñe todos los accesorios, no solo el pelo.

### Lo demás que falta
- Música sin sonar: AssetId vacío, sin audio subido.
- Campaña sin jugar entera sin trucos: equilibrio de gusano, daño, tiempos y precios sin probar.
- Modelos fieles a Villeneuve revisados sin scripts desconocidos (ornitóptero, cosechadora, gusano) si se quiere más realismo.
- Rendimiento sin medir: mundo procedural + NPC + luces. Recortar luces por jugador y colisiones.
- Quest 3 sin probar, y Nina no lo probará por ahora o nunca: no bloquear el avance por eso, probar en normal.
- Publicación: place privado de prueba, icono/portada, descripción con nota de fan no oficial.

## 4. Prompts para Antigravity, en orden

Regla: pegar un prompt, esperar, probar en Studio en modo normal, y solo entonces el siguiente.
Si Antigravity quiere tocar muchos archivos de golpe, decirle que pare: una tarea por prompt.
Fue generar todo de golpe lo que dejó código que promete vida que en juego no existe.

### Prompt 1 — Inventario sin tocar nada

> **Regla 3D (obligatoria en este prompt):** todo lo que crees o arregles debe ser 3D real en el mundo (meshes/parts con volumen, materiales, luces). Prohibido imágenes superpuestas, billboards/carteles planos, fondos planos, HUD disfrazado de mundo y soluciones cutres o baratas. El HUD es solo interfaz; mundo y NPC, siempre 3D. Al probar, gira la cámara 360°: si algo se ve plano desde algún ángulo, está mal.
```
En RobloxVR/Dune/roblox, lee src/server/NPCServidor.luau, ArrakisWorld.luau, ArrakisAsentamientos.luau, init.server.luau y src/shared/Config.luau. No modifiques nada. Dime: cuántos NPC se crean, si están anclados, si existe algún MoveTo/Pathfinding/rutina, y qué piezas construye cada asentamiento. Responde con archivo y línea. Hoy solo Dune.
```

### Prompt 2 — NPC que caminan

> **Regla 3D (obligatoria en este prompt):** todo lo que crees o arregles debe ser 3D real en el mundo (meshes/parts con volumen, materiales, luces). Prohibido imágenes superpuestas, billboards/carteles planos, fondos planos, HUD disfrazado de mundo y soluciones cutres o baratas. El HUD es solo interfaz; mundo y NPC, siempre 3D. Al probar, gira la cámara 360°: si algo se ve plano desde algún ángulo, está mal.
```
En src/server/NPCServidor.luau: los NPC nacen Anchored=true (líneas ~300 y ~384) y por eso no se mueven. Corrige solo esto: piezas del NPC sin anclar, HumanoidRootPart CanCollide=false, arma/capa/insignia/ojos soldados con WeldConstraint a mano/torso/cabeza y CanQuery=false, CanTouch=false. Añade a cada NPC 3 puntos de patrulla alrededor de su lugar y un bucle con Humanoid:MoveTo, WalkSpeed 10, pausa de 3-6 s al llegar y giro hacia el siguiente punto. Si MoveToFinished no llega en 8 s, salta y pasa al siguiente punto. No cambies diálogos, trajes ni misiones. Prueba: en Play, Paul y Stilgar deben caminar y su capa y arma moverse con ellos.
```

### Prompt 3 — Rutinas por facción

> **Regla 3D (obligatoria en este prompt):** todo lo que crees o arregles debe ser 3D real en el mundo (meshes/parts con volumen, materiales, luces). Prohibido imágenes superpuestas, billboards/carteles planos, fondos planos, HUD disfrazado de mundo y soluciones cutres o baratas. El HUD es solo interfaz; mundo y NPC, siempre 3D. Al probar, gira la cámara 360°: si algo se ve plano desde algún ángulo, está mal.
```
Añade campo rutina a cada NPC de LISTA_NPC en NPCServidor.luau y ejecútala: Fremen patrulla/vigía/cosecha de especia con pausa junto a un brillo de especia; Atreides guardia de plaza y oficial palacio-puerto; Harkonnen patrulla de Carthag y obrero que va y viene de la fundición; Duncan entre ornitópteros; Liet-Kynes entre refugios. Cada rutina es una lista de paradas {posicion, esperaSegundos, accion} reutilizando el movimiento anterior. Sin animaciones externas: pausas, giros y quedarse mirando el punto de trabajo. No rompas el diálogo con ProximityPrompt.
```

### Prompt 4 — Población ambiental hasta 29

> **Regla 3D (obligatoria en este prompt):** todo lo que crees o arregles debe ser 3D real en el mundo (meshes/parts con volumen, materiales, luces). Prohibido imágenes superpuestas, billboards/carteles planos, fondos planos, HUD disfrazado de mundo y soluciones cutres o baratas. El HUD es solo interfaz; mundo y NPC, siempre 3D. Al probar, gira la cámara 360°: si algo se ve plano desde algún ángulo, está mal.
```
Crea NPC de fondo reutilizando plantillas y trajes de NPCServidor: 4 guardias/obrero en Arrakeen, 4 fremen en Sietch Tabr, 4 harkonnen en Carthag, 2 en Zona de Aterrizaje, 2 en Campos de Especia, 2 en Refugios, sin pasar Config.MaxNPC=29 contando los 8 con nombre. Nombres genéricos por facción, sin diálogo de misión, con patrullas cortas de su rutina. Si baja el rendimiento en Studio, reduce primero los de lugares lejanos al spawn.
```

### Prompt 5 — Asentamientos no vacíos

> **Regla 3D (obligatoria en este prompt):** todo lo que crees o arregles debe ser 3D real en el mundo (meshes/parts con volumen, materiales, luces). Prohibido imágenes superpuestas, billboards/carteles planos, fondos planos, HUD disfrazado de mundo y soluciones cutres o baratas. El HUD es solo interfaz; mundo y NPC, siempre 3D. Al probar, gira la cámara 360°: si algo se ve plano desde algún ángulo, está mal.
```
En ArrakisAsentamientos.luau añade props por código en cada asentamiento sin modelos externos: cajas, barriles, tiendas de campaña, rocas, restos metálicos, carteles de facción, caminos de losas entre edificios y faroles reutilizados. Mínimo 25 props por asentamiento principal, todos Anchored, CanCollide solo en los grandes. Añade scatter de rocas y arbustos secos entre asentamientos usando alturaTerrenoEn de ArrakisWorld, máximo 300 piezas en todo el mapa. Objetivo: desde el spawn de Arrakeen se ve actividad y objetos, no una losa vacía.
```

### Prompt 6 — Traje NPC que no se tiñe

> **Regla 3D (obligatoria en este prompt):** todo lo que crees o arregles debe ser 3D real en el mundo (meshes/parts con volumen, materiales, luces). Prohibido imágenes superpuestas, billboards/carteles planos, fondos planos, HUD disfrazado de mundo y soluciones cutres o baratas. El HUD es solo interfaz; mundo y NPC, siempre 3D. Al probar, gira la cámara 360°: si algo se ve plano desde algún ángulo, está mal.
```
En NPCServidor.luau, corrige solo esto: el recolor y borrado de Shirt/Pants/SurfaceAppearance solo se aplica a PersonajeHombreRthro. Haz que se aplique también a SoldadoRthro y PersonajeMujerR15, conservando pelo y rostro. Tiñe solo accesorios de pelo. No cambies nombres de remotes ni otros archivos. Al terminar dime archivo, líneas cambiadas y cómo probarlo en Studio.
```

### Prompt 7 — Traje del jugador visible y geometría

> **Regla 3D (obligatoria en este prompt):** todo lo que crees o arregles debe ser 3D real en el mundo (meshes/parts con volumen, materiales, luces). Prohibido imágenes superpuestas, billboards/carteles planos, fondos planos, HUD disfrazado de mundo y soluciones cutres o baratas. El HUD es solo interfaz; mundo y NPC, siempre 3D. Al probar, gira la cámara 360°: si algo se ve plano desde algún ángulo, está mal.
```
En VestuarioServidor.luau y NPCServidor.luau, corrige solo el traje: al aplicar, destruye Shirt/Pants/ShirtGraphic antes de pintar BodyColors y reaplica tras CharacterAppearanceLoaded además del delay de 0,4 s. Capa Size 1.55x2.2x0.06 offset (0,-0.55,0.78), mochila en z 0,52 por delante de la capa, insignia z=-(UpperTorso.Size.Z/2+0.05), ojos z=-(Head.Size.Z/2+0.03). En soldarPieza añade CanQuery=false y CanTouch=false. Quita la PointLight por jugador, deja Neon con transparencia, y nombra los ojos OjoIbadIzq/OjoIbadDer.
```

### Prompt 8 — Realismo visual tipo The Dune Universe

> **Regla 3D (obligatoria en este prompt):** todo lo que crees o arregles debe ser 3D real en el mundo (meshes/parts con volumen, materiales, luces). Prohibido imágenes superpuestas, billboards/carteles planos, fondos planos, HUD disfrazado de mundo y soluciones cutres o baratas. El HUD es solo interfaz; mundo y NPC, siempre 3D. Al probar, gira la cámara 360°: si algo se ve plano desde algún ángulo, está mal.
```
Sin tocar NPC ni misiones: mejora solo el aspecto de Dune hacia mundo cinematográfico tipo The Dune Universe de Roblox. Future lighting, Atmosphere con niebla cálida, sol bajo, dunas con relieve orgánico y rocas con textura, tormenta de arena anaranjada periódica que reduzca visibilidad y avise en HUD. Nada blocky en el entorno. Dime qué archivos tocas y cómo probarlo en modo normal.
```

### Prompt 9 — Música

> **Regla 3D (obligatoria en este prompt):** todo lo que crees o arregles debe ser 3D real en el mundo (meshes/parts con volumen, materiales, luces). Prohibido imágenes superpuestas, billboards/carteles planos, fondos planos, HUD disfrazado de mundo y soluciones cutres o baratas. El HUD es solo interfaz; mundo y NPC, siempre 3D. Al probar, gira la cámara 360°: si algo se ve plano desde algún ángulo, está mal.
```
En Dune, dime exactamente dónde pegar el AssetId de la música subida a Creator Hub en Config.luau y qué escribir en assets/CREDITOS_MUSICA.md. No subas audio ni uses enlaces de YouTube en el juego.
```

### Prompt 10 — Verificación en normal y campaña

> **Regla 3D (obligatoria en este prompt):** todo lo que crees o arregles debe ser 3D real en el mundo (meshes/parts con volumen, materiales, luces). Prohibido imágenes superpuestas, billboards/carteles planos, fondos planos, HUD disfrazado de mundo y soluciones cutres o baratas. El HUD es solo interfaz; mundo y NPC, siempre 3D. Al probar, gira la cámara 360°: si algo se ve plano desde algún ángulo, está mal.
```
Sin tocar Quest/VR: dame una checklist para jugar las 10 misiones de Dune en modo normal, misión a misión, con qué debe pasar en cada una según Misiones.luau, y cómo comprobar que los NPC caminan con capa y arma soldadas, cada facción hace su rutina, hablar con un NPC en movimiento funciona y la consola no da errores. Si algo falla, corrige solo eso y dime archivo y línea.
```

## 5. Hasta el jueves a las 12:00

Sin Claude: Antigravity para código Luau con estos prompts, Copilot para completar líneas en VS Code, Friday para diseño, revisión de modelos y coordinación.
El jueves, con Claude de vuelta, revisión de arquitectura de lo que Antigravity haya cambiado.
Documentos de detalle que acompañan a este: errores del traje, qué falta en Dune, NPC y mundo no funcionan, objetivo realista.

## 6. Cómo usar estos prompts sin fallos (mascaíto)
Reglas para Nina: pegar UN prompt, esperar a que Antigravity termine, abrir Roblox Studio, Play en modo normal, mirar consola (View > Output), comprobar lo que dice "debe verse", y solo si está bien pegar el siguiente. Si falla, copiar el error exacto de consola y pegárselo a Antigravity diciendo "corrige solo esto". Nunca pegar dos prompts a la vez. Nunca aceptar que toque Marvel/HTTYD ni que borre archivos. Quest no se prueba por ahora o nunca.
Regla para Antigravity al inicio de cada sesión:
```
Trabajas solo en RobloxVR/Dune. Una sola tarea por prompt. No toques Marvel ni HTTYD. No borres archivos. No cambies remotes, misiones ni diálogos salvo que el prompt lo diga. Antes de editar dime archivo y líneas; al terminar dime qué cambiaste, cómo probarlo en Studio modo normal y qué debe verse si está bien. Si quieres tocar más de 2 archivos, para y pregunta.
```
Debe verse tras cada bloque: NPC caminando con capa/arma soldadas y trabajando por facción, asentamientos con props y vida cerca del spawn, traje visible sin ropa de plantilla, luz cálida cinematográfica, consola sin errores rojos. Error a apuntar siempre: nombre del NPC/lugar, qué hacía, y texto exacto de consola.
