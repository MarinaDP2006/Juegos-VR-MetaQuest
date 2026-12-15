# Documentación — DUNE — Arrakis

## Idea
Sobrevive en Arrakis. O muere en la arena. Facciones Fremen, Casa Atreides y Casa Harkonnen; un solo gusano 3D, tormenta de Coriolis de noche, naves grandes con interiores, ciudades pobladas con NPC por facción. Todo lo explicativo desarrollado está en `../README.md`; aquí solo guías e ideas.

## En qué está hecho
Roblox Studio (Luau) publicado en Roblox, normal y VR Meta Quest 3. Modelos realistas creados en Unity (Nina no domina Blender y Roblox Studio genera mal) y exportados FBX/PBR a Roblox Studio. Unity no publica directo en Roblox: modelos fuera, juego dentro.

## IAs que han ayudado y cómo
- Friday: diseño, entorno, coordinación, revisión modelos, documentación y repo.
- Claude: arquitecto/revisor, tres proyectos; encargo jueves: rehacer mundo e interfaz primero con este repo y vídeos de Nina.
- Copilot: programador Luau principal en VS Code (sin crédito hasta 1 enero 2027 según aviso).
- Antigravity/Gemini: generó código Dune, sin plan; no validar sin Play.
- ChatGPT: ideas, textos y referencias en reserva; no toca carpeta ni Studio.
- IA de Roblox: modelos sueltos genéricos sin nombres copyright; traje descartado, palacio como base.

## Vista VR — guía
VR Quest 3: manos/agarre según juego, interfaz legible sin tapar mundo, mapa/tempad ocultables, controles equivalentes a normal. Nina no probará Quest por ahora o nunca: prioridad modo normal.

## Guía Unity → exportar a Roblox
1. Modelar en Unity lugares, ropa, naves/criaturas/dragones con referencias visuales.
2. Exportar FBX + texturas PBR.
3. Importar en Roblox Studio, escala avatar, SurfaceAppearance.
4. Programar en Luau, probar Play normal, luego VR si Nina quiere.
Encargo Claude jueves: aplicar esto empezando por mundo completo, mapa e interfaz con iconos.
