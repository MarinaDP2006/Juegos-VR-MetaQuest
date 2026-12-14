# Documentación — MARVEL — TVA / UCM

## Idea completa
Viaja con la TVA por las líneas temporales del UCM. Héroes elegibles: Cap América, Iron Man, Black Widow, Hawkeye, Hulk, Scarlet Witch, Loki, Thor, Doctor Strange, Thunderbolts (Yelena, Sentry, Ghost, Bucky/Winter Soldier), 4 Fantásticos, X-Men (Jean Grey, Lobezno, Cyclops, Magneto, Mystique), Black Panther. Traje modificable en TVA/AVT. Tempad ocultable en VR e interfaz: editar traje, viaje rápido a ubicaciones o AVT, guardar partida, huir si estás a punto de morir. Viaje directo entre puertas AVT. Gestión de héroe, misiones, habilidades y tienda en AVT. NPC interactuables, algunos principales ayudan en misiones con IA defendiéndote o acompañándote, tráfico, vehículos y mundos completos en los 4 mundos.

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
