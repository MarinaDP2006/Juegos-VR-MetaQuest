# MARVEL VR EXPERIENCE
Experiencia de realidad virtual nativa para Meta Quest ambientada en el universo cinematográfico de Marvel (MCU). Este README recoge el **diseño acordado**, no una afirmación de que todas las funciones estén implementadas o probadas.

## Plataforma: Roblox Studio VR

Decisión del 11-12-2026: Marvel Experience se desarrolla en **Roblox Studio con VR**, no en Unity para Meta Quest. Motivo: Nina no puede instalar en su Meta Quest. Dune y HTTYD siguen en Unity para Meta Quest y son los que se probarán en visor (con ayuda de un amigo para instalarlos). Marvel no usa el KitComun de Unity.

El juego tendrá tres mundos principales de tamaño medio y con límites de exploración:
1. **Tierra:** Nueva York y Wakanda.
2. **Asgard.**
3. **TVA:** centro de gestión, selección de destinos y viajes.

No será un mundo abierto gigantesco. No habrá creador de personaje: el jugador seleccionará un héroe disponible para cada campaña. El menú inicial será 3D e inmersivo y la TVA conectará las distintas campañas.

## 1. Mundos y entornos

### Nueva York
Recreación de localizaciones vistas en las películas del MCU. La selección de zonas se basará en lugares como:
- Midtown y Grand Central Terminal.
- Park Avenue y el entorno de Avengers Tower.
- Greenwich Village y el Sanctum Sanctorum.
- Washington Square Park.
- Central Park y Bethesda Terrace.
- Zonas residenciales de Queens.
- Staten Island Ferry.
- Chrysler Building.
- Brooklyn Bridge.

La lista definitiva y el nivel de detalle se concretarán durante la producción. El entorno tendrá calles, edificios e interiores explorables; los interiores tendrán menos de tres plantas. Habrá tráfico, vehículos y transporte público. El límite global será de **menos de 30 NPC en total para todo el juego**, no por ciudad o entorno. Ultrón y Doctor Doom tendrán bases o territorios propios.

**Héroes seleccionables:**
- Los Vengadores.
- Doctor Strange.
- Wanda Maximoff, con su versión de *Doctor Strange in the Multiverse of Madness*.
- Vision.
- Spider-Man, con la versión indicada de *Spider-Man: Brand New Day*.

No se añadirán otros personajes secundarios aparte de héroes seleccionables, villanos y civiles. Ultrón y Doctor Doom tendrán campañas diferentes y no aparecerán como villanos de una misma campaña.

### Wakanda
Inspirada en *Black Panther* (2018) y *Black Panther: Wakanda Forever* (2022).
Zonas previstas:
- Birnin Zana / Golden City.
- Palacio real.
- Laboratorio de Shuri.
- Warrior Falls y las cascadas.
- Selva y zonas naturales.
- Territorios montañosos de Jabari.
- Zonas fronterizas y otros espacios relevantes de Wakanda.

Habrá un máximo de **15 personajes en total** en el entorno, incluyendo personajes jugables, NPC y antagonistas. La selección definitiva de NPC queda pendiente; tendrán actividades y rutinas programadas.

**Personajes seleccionables:**
- **T'Challa**, como Black Panther.
- **Shuri**, como personaje jugable independiente, no como Black Panther.
- **Okoye**, miembro de las Dora Milaje.

Se podrán explorar el palacio y el laboratorio, además de utilizar naves y tecnología wakandiana cuando corresponda. El villano principal será **Namor**. Talokan no será una zona explorable independiente. El entorno incluirá fauna característica, vehículos, tecnología, trajes, armas y objetos wakandianos.

### Asgard
Zonas previstas:
- Palacio.
- Ciudad y pequeño pueblo explorable.
- Bifrost.
- Observatorio.
- Habitaciones de los príncipes.
- Mazmorras.
- Patio de entrenamiento.

El pueblo tendrá NPC con rutinas y actividades programadas. También aparecerán los Tres Guerreros y un número reducido de habitantes, respetando el límite global de menos de 30 NPC para todo el juego.

**Personajes seleccionables:** Thor y Loki.
Thanos aparecerá únicamente en determinadas misiones. Odin será antagonista en la campaña de Loki. No se visitarán otros reinos ni se añadirán criaturas, fauna o ejércitos ajenos a lo definido.

### TVA
Funcionará como centro de gestión y conexión entre los mundos.
Zonas previstas:
- Sala de control.
- Oficinas.
- Archivos.
- Cafetería.
- Sala temporal.
- Acceso al Árbol.

Habrá un máximo de cinco analistas aleatorios. Loki y Mobius serán NPC interactivos. La TVA no será un mundo de combate, no tendrá villano ni acontecimientos especiales. Se aplicará el límite global de menos de 30 NPC para todo el juego.

Desde la TVA se podrá:
- Elegir destino y campaña.
- Viajar mediante TemPad y portales (`TeleportService` entre *places* de Roblox).
- Gestionar personaje, vestimenta y armas.
- Consultar pantallas y mapas interactivos (`SurfaceGui`).
- Guardar partidas desde Ajustes, mediante la opción **Guardar** (`DataStoreService`).

## 2. Campañas y misiones
Cada héroe jugable tendrá una campaña personalizada y diferenciada, con misiones, acontecimientos, progresión, diálogos y final propios.

- Cada campaña tendrá **entre 10 y 15 misiones principales**.
- No habrá misiones secundarias.
- El jugador podrá elegir el orden de las misiones disponibles y repetirlas.
- Habrá enfrentamientos finales contra villanos.
- La dificultad será fija y estará adaptada a cada campaña.
- Las decisiones afectarán únicamente al final de la campaña.

Los acompañantes podrán luchar, hablar, reaccionar y acompañar al jugador mediante **comportamientos y respuestas programados**, cuando la misión lo requiera. No utilizarán inteligencia artificial generativa ni mantendrán conversaciones libres generadas por IA.

## 3. Personajes e interacciones
Los personajes tendrán rutinas programadas y contextuales: caminar, trabajar, entrenar, conversar y desplazarse por sus ubicaciones.

Los diálogos serán predeterminados. Cambiarán según el héroe elegido, las acciones del jugador, los acontecimientos previstos en el juego y las interacciones anteriores. Los personajes recordarán acciones e interacciones previas, pero no habrá memoria de regalos. No habrá diálogos generados por inteligencia artificial ni conversaciones libres con modelos de IA.

Las relaciones y la afinidad respetarán las relaciones canónicas del MCU y variarán según el héroe seleccionado. No se busca animación facial detallada ni animación corporal compleja, pero sí animaciones básicas para rutinas, desplazamientos y acciones. No habrá escenas cinemáticas tradicionales dentro de VR.

Las voces serán originales y no imitarán directamente las voces de los actores del MCU.

## 4. Interacción física VR
La interacción se realizará mediante los mandos de Meta Quest dentro de **Roblox VR** (`VRService` y `UserInputService`). **No se utilizará hand tracking.**

El jugador podrá agarrar y soltar objetos, abrir y cerrar puertas, activar mecanismos, manipular armas y equipamiento, tocar personajes, entregar y recibir objetos con las manos, dar la mano cuando un personaje la extienda y responder a gestos y acercamientos mediante manos articuladas en primera persona (sin mostrar el avatar genérico de Roblox).

Los poderes se activarán mediante combinaciones de gestos con los mandos y botones. Se buscarán físicas estables para armas, objetos y poderes dentro de los límites de rendimiento de Roblox en Quest.

## 5. Movimiento y comodidad
Se combinarán:
- Movimiento físico de cabeza y manos dentro del espacio de juego.
- Joystick para desplazarse más allá de la habitación.
- Teletransporte opcional.

Habrá opciones de accesibilidad y comodidad en Ajustes (giro por pasos o continuo, viñeta de comodidad y ajuste de altura) para reducir el mareo.

## 6. Cooperativo online
Se podrá jugar individualmente o permitir que un segundo jugador se una online desde el menú inicial mediante el **multijugador nativo de Roblox** (servidores privados o salas reservadas para 2 jugadores).

- Cada jugador controlará un héroe diferente.
- Las misiones se adaptarán a dos héroes.
- El juego detectará la presencia del segundo jugador y ajustará la experiencia.
- El cooperativo permitirá completar las campañas más rápidamente.
- Cada jugador conservará su propio progreso de campaña en su cuenta de Roblox (`DataStoreService`).

El cooperativo será opcional y para dos jugadores. El modo individual seguirá estando disponible.

## 7. Inventario y desbloqueables
Los personajes utilizarán una mochila o maleta situada en la espalda para seleccionar objetos. Los hechiceros serán la excepción: podrán hacer aparecer en la mano los objetos seleccionados. Habrá trajes alternativos inspirados en las películas, desbloqueables durante el juego, y una galería de personajes, lugares y objetos descubiertos. No habrá un sistema independiente de colección de objetos, trajes y equipamiento.

## 8. Interfaz, audio e idiomas
- Menú inicial 3D inmersivo con estética Marvel.
- Interfaz minimalista durante las misiones.
- TemPad como dispositivo principal para consultar información.
- Audio espacial y música ambiental diferenciada para cada mundo.
- Idiomas previstos: español y wakandiano, con traducción mediante la TemPad.

La representación exacta del wakandiano y su traducción se concretarán durante el desarrollo.

## 9. Dirección visual
Se busca una estética estilizada de alta calidad, tomando como referencias la animación de *Arcane*, *Marvel Rivals* y los juegos VR de Marvel investigados. Aunque el juego se desarrolle en **Roblox Studio**, se evitará el aspecto de «Roblox barato» (muñecos R6/R15 cuadriculados por defecto): los héroes, NPC y manos en primera persona usarán mallas personalizadas estilizadas y materiales PBR (`SurfaceAppearance`). La dirección artística definitiva y su adaptación al rendimiento de cada visor se concretarán mediante pruebas. La iluminación y las físicas deberán responder dinámicamente cuando sea viable en el hardware objetivo.

## Plataforma objetivo
- Meta Quest 2, Meta Quest 3 y Meta Quest 3S **a través de la aplicación oficial de Roblox (Roblox VR)**.
- También compatible con visores PC VR en Roblox. Será una experiencia VR en primera persona, sin modo tradicional de pantalla plana.

## Tecnología prevista
- **Roblox Studio** y **Luau** (no Unity ni `KitComun/`).
- API VR de Roblox: `VRService`, `UserInputService`, `HapticService`, `SurfaceGui` y `RenderStepped`.
- `DataStoreService` para guardado y `TeleportService` para viajes entre mundos (TVA, Nueva York, Wakanda, Asgard) y cooperativo de 2 jugadores.

El juego no incorporará IA generativa, chatbots ni generación automática de diálogos.

## Cómo jugar / Instalación
A diferencia de Dune y HTTYD, **no habrá `.apk` para Marvel**:
1. Abrir el proyecto en **Roblox Studio** o publicarlo en Roblox con modo VR habilitado.
2. Entrar desde la aplicación oficial de **Roblox** en Meta Quest 2, 3 o 3S.
3. Consulta **[ROBLOX_VR.md](ROBLOX_VR.md)** para la guía técnica de configuración VR.
