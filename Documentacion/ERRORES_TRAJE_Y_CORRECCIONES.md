# Errores del traje y correcciones — Dune (para Copilot / Antigravity)

Auditoría de código Luau en GitHub, sin abrir Studio. Orden: corregir de arriba abajo, probar en modo normal y en VR Quest 3 tras cada bloque. No borrar archivos ni cambiar nombres de remotes.

## 1. CRÍTICO — SoldadoRthro no se tiñe: Gurney, Duncan y Rabban salen con la ropa de la plantilla
- Archivo: `RobloxVR/Dune/roblox/src/server/NPCServidor.luau`, líneas 297-340 aprox.
- Causa: el recolor y el borrado de Shirt/Pants/SurfaceAppearance solo se aplican si `def.plantilla == "PersonajeHombreRthro"`. Gurney, Duncan y Rabban usan `SoldadoRthro`, así que conservan colores y ropa originales y no parecen de su facción.
- Corrección: crear `local esRthro = def.plantilla == "PersonajeHombreRthro" or def.plantilla == "SoldadoRthro"` y usar `esRthro` en los tres sitios (SurfaceAppearance, Shirt/Pants/ShirtGraphic, recolor de partes y tinte de pelo).

## 2. CRÍTICO — PersonajeMujerR15 conserva su ropa original (Liet-Kynes y Chani)
- Archivo: `NPCServidor.luau`, mismo bloque.
- Causa: para MujerR15 no se quita Shirt/Pants ni se recolorea, así que el traje Fremen no se ve; solo capa e insignia encima de ropa ajena.
- Corrección: aplicar también a MujerR15 el borrado de Shirt/Pants/ShirtGraphic y el recolor por nombre de parte (Torso/Arm/Hand, Leg/Foot, Head), conservando pelo y rostro.

## 3. CRÍTICO — El traje del jugador no se ve si el avatar lleva Shirt/Pants
- Archivo: `RobloxVR/Dune/roblox/src/server/VestuarioServidor.luau`, líneas 73-82.
- Causa: solo se cambia BodyColors. La ropa del avatar (Shirt/Pants) se dibuja encima y tapa los colores del traje.
- Corrección: al aplicar traje, destruir Shirt, Pants y ShirtGraphic del personaje (o guardarlos y restaurarlos al salir, si se quiere reversibilidad) antes de pintar BodyColors. Quitar también accesorios de torso/espalda que choquen con capa y mochila, conservando pelo.

## 4. ALTO — Capa y mochila se solapan y atraviesan el cuerpo
- Archivos: `VestuarioServidor.luau` líneas 84-110; `NPCServidor.luau` función `vestirDetallesDune`.
- Causa: capa en z=+0.62 con alto 2.85 y mochila en z=+0.68: la mochila queda dentro de la capa, hay z-fighting y la capa atraviesa piernas y suelo al agacharse o sentarse en nave.
- Corrección: capa más corta y separada (Size 1.55 x 2.2 x 0.06, offset CFrame.new(0,-0.55,0.78)), mochila pegada a la espalda (z=+0.52) por delante de la capa, o quitar la capa cuando haya mochila destiltraje. En NPC, mismo ajuste.

## 5. ALTO — Insignia y ojos flotan o se hunden según escala del avatar
- Archivos: `VestuarioServidor.luau` líneas 104-129; `NPCServidor.luau` insignia/ojos.
- Causa: offsets fijos z=-0.56 / -0.58 sin tener en cuenta DepthScale ni tamaño real de UpperTorso/Head. En avatares anchos se hunde, en finos flota.
- Corrección: calcular offset con el tamaño de la parte: `local zPecho = -(upperTorso.Size.Z/2 + 0.05)` y `local zCara = -(head.Size.Z/2 + 0.03)`, y escalar insignia/ojos proporcionalmente a Size.X.

## 6. ALTO — Piezas del traje agarrrables/tocables en VR
- Archivo: `VestuarioServidor.luau`, `soldarPieza` líneas 35-55.
- Causa: CanCollide=false pero CanQuery y CanTouch quedan true: las manos VR y el sistema de agarre pueden detectar capa, mochila e insignia.
- Corrección: en `soldarPieza` añadir `p.CanQuery = false` y `p.CanTouch = false`. Igual en capa/insignia/ojos/arma de NPCServidor.

## 7. MEDIO — Traje aplicado antes de que cargue la descripción del avatar
- Archivo: `VestuarioServidor.luau` líneas 163-178.
- Causa: `task.delay(0.4)` tras CharacterAdded puede aplicar BodyColors antes de que Roblox aplique la descripción del avatar, que lo sobrescribe y el traje desaparece.
- Corrección: esperar a Humanoid y aplicar con reintento: conectar `humanoid:GetPropertyChangedSignal` no basta; usar dos aplicaciones, a 0.4s y a 2s, o escuchar `jugador.CharacterAppearanceLoaded` y aplicar ahí.

## 8. MEDIO — NPC anclados con HumanoidRootPart colisionable
- Archivo: `NPCServidor.luau` líneas 305-320 y fallback 385-395.
- Causa: todas las partes Anchored=true y HumanoidRootPart CanCollide=true: el jugador choca con un bloque invisible y en VR empuja la cámara.
- Corrección: CanCollide=false en todas las partes del NPC; el ProximityPrompt no necesita colisión. Si se quiere bloquear paso, usar una parte invisible separada y pequeña.

## 9. MEDIO — Arma, capa y ojos de NPC sin soldar
- Archivo: `NPCServidor.luau`, `equiparArmaVisual` y `vestirDetallesDune`.
- Causa: piezas Anchored=true sin Weld: si el NPC se mueve, gira o se recoloca con PivotTo después, arma/capa/ojos se quedan flotando donde nacieron.
- Corrección: soldar cada pieza a mano/torso/cabeza con WeldConstraint igual que `soldarPieza` de VestuarioServidor, y Anchored=false en la pieza.

## 10. MEDIO — Ojos de Ibad duplicados y luz por jugador (rendimiento Quest)
- Archivos: `NPCServidor.luau` ojos con mismo Name "OjoIbad"; `VestuarioServidor.luau` PointLight por jugador.
- Causa: nombres duplicados impiden limpiarlos bien; una PointLight por jugador con ojos Ibad cuesta en Quest 3 con varios jugadores.
- Corrección: nombrar OjoIbadIzq/OjoIbadDer también en NPC; quitar la PointLight y dejar solo Neon con transparencia, o una luz solo en cliente local.

## 11. BAJO — Tinte de pelo tiñe todos los accesorios
- Archivo: `NPCServidor.luau` líneas 325-340.
- Causa: se tiñen todos los Accessory, incluidos sombreros o gafas de la plantilla.
- Corrección: teñir solo accesorios con AccessoryType Hair, o cuyo nombre contenga Hair/Pelo.

## 12. BAJO — Sin comprobación de Humanoid ni de escala al soldar
- Archivo: `VestuarioServidor.luau`, `aplicarTraje`.
- Causa: si el personaje aún no tiene Humanoid o es R6, UpperTorso no existe y solo se pinta BodyColors sin avisar.
- Corrección: comprobar Humanoid y RigType; si es R6 usar Torso con offsets propios; registrar aviso en consola una sola vez.

## Pruebas tras corregir
1. Modo normal PC: entrar con avatar con Shirt/Pants y comprobar que se ve el traje de facción, capa sin atravesar piernas, insignia pegada.
2. VR Quest 3: mirar pecho/espalda en espejo o tercera persona, agarrar objetos sin que capa/mochila interfieran, sentarse en ornitóptero sin clipping grave.
3. NPC: Paul, Gurney, Duncan, Rabban, Liet-Kynes, Chani y Stilgar con colores de facción y arma en la mano sin flotar.
4. Rendimiento: sin PointLights por jugador, NPC sin colisión invisible.
