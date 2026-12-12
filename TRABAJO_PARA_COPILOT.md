# Trabajo para Copilot

Lista de tareas para Copilot, el programador principal. Claude hace de arquitecto y revisor: revisa cada PR contra los READMEs.
Actualizado el 12-12-2026. **Solo Dune.** No tocar HTTYD, Marvel ni KitComun.

## Antes de empezar
- Lee `Dune/README.md`. Si algo choca con esta lista, manda el README.
- El proyecto Unity es la carpeta `Dune/` y el código está en `Dune/Assets/DuneVR/`.
- Plataforma: **solo Meta Quest 3**, con Unity 6 LTS, URP, OpenXR y XR Interaction Toolkit 3.7.
- Las escenas se generan con el menú **Dune VR › Construir prototipo** (`Editor/ConstructorDuneVR.cs`). Amplía ese constructor; no hagas escenas sueltas a mano.
- Colores: solo los de `Scripts/PaletaDune.cs`.
- Haz un PR por tarea, pequeño, y di en él qué has probado en Unity y qué no.

## Reglas que no se rompen
- Diálogos escritos y predeterminados. Nada de IA generativa ni chatbots.
- Menos de 30 NPC en total; ahora hay 6. Solo entran personajes que ya nombra el README.
- Sin niveles, sin estadísticas que suban, sin hand tracking y sin micrófono. Se juega solo con los mandos.
- No se recrea el planeta entero: hay zonas separadas, colocadas sobre el mapa de Arrakis (README, apartado 1).
- No subir al repositorio imágenes de referencia protegidas. Terrenos, texturas y modelos tienen que ser originales.

## Tareas, en este orden

### 1. Zona de prueba: mar de dunas con Unity Terrain
- Un Terrain de 1 a 2 km de lado, generado desde el constructor con `TerrainData`:
  - Relieve de dunas largas y asimétricas (puedes reutilizar la función `Altura` del constructor).
  - Un macizo de roca en un borde.
- Tres `TerrainLayer`:
  - Arena lisa.
  - Arena con ondas.
  - Roca.
  - Las texturas pueden generarse por código (ruido) o ser CC0. Mezcla por pendiente y altura.
- El suelo de arena lleva `Superficie.Tipo.Arena`. La roca lleva un collider aparte con `Superficie.Tipo.Roca`, para que el gusano y las pisadas sigan funcionando.
- Mantén la niebla y la luz de `AmbienteDune`.
- **Criterio:** se puede andar por la zona y, en Quest 3, va a 72 fps o más (compruébalo con el OVR Metrics Tool).

### 2. Gusano de cuerpo continuo
- Sustituye los anillos sueltos de `GusanoArena.ConstruirCuerpo()` por **un solo cuerpo continuo**. Puede ser una malla generada por código, tipo tubo que se estrecha poco, o un modelo hecho en Blender.
- Superficie anillada con placas y vetas onduladas, en color arena pálido y mate.
- Boca circular al frente:
  - Láminas radiales finas hacia un centro oscuro.
  - Grandes placas curvas alrededor que se abren como mandíbulas.
  - Las mandíbulas sustituyen a los `petalos` actuales.
- No cambies su comportamiento, solo el aspecto.

### 3. Martilleador y montar el gusano (solo Fremen)
- Objeto que se puede coger: el **martilleador**. Se clava en la arena y da golpes rítmicos que llaman al gusano, igual que `GusanoArena.Invocar(...)`.
- Estado nuevo `Montado` en `GusanoArena`:
  - El jugador va pegado al lomo del gusano.
  - Dirige con los mandos.
  - Baja al llegar a la roca.
- Solo disponible si `GestorPartida.Datos.faccion == Faccion.Fremen`.
- Comodidad: la cámara no se inclina hacia los lados.

### 4. Ornitópteros (Atreides y Harkonnen)
- Un único script `Ornitoptero.cs` para los dos. Las versiones de cada facción solo cambian de materiales y silueta.
- Se entra con `InteraccionMano` y el jugador queda sentado.
- Se pilota con los joysticks. La altura está limitada.
- Comodidad: la cámara no se inclina hacia los lados.

### 5. Siguientes zonas, una por PR
1. Cañón y Sietch Tabr.
2. Arrakeen, con la base Atreides y la fortaleza Harkonnen, y la zona de aterrizaje.
3. Instalaciones Harkonnen (Carthag).

Todas con Unity Terrain y siguiendo la colocación del mapa (README, apartado 1).

## Fuera de esta lista (no hacer)
- Creador de personajes.
- Contenido de las misiones y campañas.
- Personajes con aspecto realista detallado: por ahora, solo siluetas con capa y traje destilador.
