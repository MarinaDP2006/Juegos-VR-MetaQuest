# Documentación — CÓMO ENTRENAR A TU DRAGÓN

## Idea completa
Vive en Berk, entrena a tu dragón y vuela en primera persona. Vikingo: vive en islas, barco, trabaja, ayuda a entrenadores/exploradores, casa propia no decorable con cama, sillas, herramientas interactuables. Explorador: spawn Berk, barcos entre islas, misiones NPC para desbloquear islas, sin casa, barco como casa/descanso. Entrenador: vínculo con dragón inicial a elegir (dragones de protagonistas), desbloquea otros por misión o encontrándolos: alimentarlos, sanarlos, montarlos, pero no vuelven a ti salvo el vínculo inicial. 1 misión principal para desbloquear Isla Melodía e Isla de Dragones; Berk completa con casas, NPC y trabajadores, vikingos de la saga en línea futura con dragones, no personajes HTTYD. Dragones de isla hostiles sin vínculo: atacan, se defienden o huyen si el otro es más grande o son varios. Montura en dragón vínculo, color principal y montura personalizables. Océano peligroso: tormentas, 2 leviatanes bajo el mar con animaciones de ataque/movimiento. Ambiente Feroe/Irlanda del Norte, ciclo día/noche en Berk, vikingos semi-realistas, dragones criaturas. Fiel a películas animadas, no live-action.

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
