# Documentación — DUNE — Arrakis

## Idea completa
Sobrevive en Arrakis. O muere en la arena. Trajes por facción ajustados al avatar (capucha, tubos, mochila, guantes, botas). Paul, Gurney, Duncan, Stilgar, Chani, Liet-Kynes y Rabban reconocibles. NPC vivos caminando/trabajando por facción, ciudades pobladas, patrullas enemigas que persiguen, atacan y roban especia. Un solo gusano 3D que emerge con animación, montable con ganchos si eres Fremen (martilleador). Tormenta de Coriolis aleatoria y siempre de noche: resguardarse. Naves grandes realistas, interiores, asientos, volante que se mueve y movimiento propio según nave. Crysknife, espadas, escudo pegado al cuerpo. Agua del traje ilimitada, sin comida/agua; si te hieren, respawn/base con objetos para curarse y reequiparse lejos de atacantes, gusano y tormenta. Libre albedrío para misiones, moverse y sobrevivir.

## En qué está hecho
Roblox Studio (Luau) publicado en Roblox, normal y VR Meta Quest 3. Modelos realistas creados en Unity (Nina no domina Blender y Roblox Studio genera mal) y exportados FBX/PBR a Roblox Studio. Unity no publica directo en Roblox: modelos fuera, juego dentro.

## IAs que han ayudado y cómo
- Friday: diseño, entorno, coordinación, revisión modelos, documentación y repo.
- Claude: arquitecto/revisor, tres proyectos; encargo jueves: rehacer mundo e interfaz primero con este repo y vídeos de Nina.
- Copilot: programador Luau principal en VS Code (sin crédito hasta 1 enero 2027 según aviso).
- Antigravity/Gemini: generó código Dune, sin plan; no validar sin Play.
- ChatGPT: ideas, textos y referencias en reserva; no toca carpeta ni Studio.
- IA de Roblox: modelos sueltos genéricos sin nombres copyright; traje descartado, palacio como base.

## Vista VR
VR Quest 3: manos/agarre según juego, interfaz legible sin tapar mundo, Tempad/mapa ocultables, controles equivalentes a normal. Nina no probará Quest por ahora o nunca: prioridad modo normal.

## Unity → exportar a Roblox
1. Modelar en Unity lugares, ropa, naves/criaturas con referencias visuales. 2. Exportar FBX + texturas PBR. 3. Importar en Roblox Studio, escala avatar, SurfaceAppearance. 4. Programar en Luau, probar Play normal, luego VR si Nina quiere. Encargo Claude jueves: aplicar esto empezando por mundo completo, mapa e interfaz con iconos.
