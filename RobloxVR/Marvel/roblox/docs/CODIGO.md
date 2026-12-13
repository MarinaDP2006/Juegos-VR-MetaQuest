# Marvel VR · Proyecto de Roblox Studio (TVA)

Código Luau del primer lugar jugable de Marvel Experience: la **TVA**, el centro desde el que se eligen héroe y campaña. Es una primera versión: **sin probar todavía en un visor Meta Quest**.

## Qué hay
- **Nueva York** (`src/server/NewYorkWorld.luau`): 4×4 manzanas con calles, doble línea amarilla, pasos de cebra, aceras con bordillo, edificios de ladrillo y de oficinas con ventanas, escaparates y toldos, depósitos de agua en las azoteas, farolas, semáforos, árboles, un parque con fuente y bancos, y rascacielos de fondo.
- **Portal TVA ↔ Nueva York** (`src/server/Travel.luau`): se viaja atravesando el aro naranja; en el parque de Nueva York hay otro para volver.
- **Tráfico** (`src/server/Traffic.luau`): 10 taxis que circulan y frenan si te pones delante.
- **Taxis conducibles** (`src/client/Driving.luau`): siéntate al volante de los dos taxis junto a la llegada.
- **NPC** (`src/server/Civilians.luau`): 12 civiles que pasean y 4 analistas en la TVA (límite < 30).
- **TVA completa** (`src/server/TVARooms.luau`): sala de control con la pantalla de la línea temporal, cafetería, archivos y oficinas, por las puertas laterales.
- **Guantes por héroe** (`Config.Heroes[].glove`): cada héroe tiene manos con su color, material, muñequera y, si tiene poderes, una línea de energía en los nudillos. Diseños originales.
- **Sala de la TVA** construida por código (`src/server/TVAWorld.luau`): suelo, paredes, columnas de latón, luces cálidas, relojes, mesas, portal «Acceso al Árbol» y 9 pedestales de héroes. Si el lugar ya tiene una carpeta `TVA` guardada (decorada a mano con modelos de la Tienda de creadores), se respeta y no se reconstruye.
- **Manos articuladas en primera persona** (`src/client/Hands.luau`), estilo First Hand: gatillo dobla el índice, empuñadura cierra el resto. Avatar de Roblox oculto y mandos/láser por defecto desactivados.
- **Coger, pasar de mano y lanzar objetos** (taza, expediente, cubo, porra de reinicio). El servidor valida cada agarre y da la propiedad de red al jugador (`src/server/GrabServer.luau`).
- **Pedestales**: se elige héroe tocando el botón con la punta del índice.
- **TemPad** en el dorso de la muñeca izquierda (`src/client/TemPad.luau`) con héroe, campaña y botón físico **Guardar** (DataStore, `src/server/ProgressServer.luau`).
- Vibración en los mandos al coger, soltar y pulsar.

## Controles
| Acción | Meta Quest | Escritorio (probar en Studio sin visor) |
| --- | --- | --- |
| Andar | Joystick izquierdo | WASD |
| Coger / soltar (lanzar) | Empuñadura | E |
| Doblar índice | Gatillo | Clic izquierdo |
| Elegir héroe | Tocar el botón del pedestal | Clic en el botón |
| Mostrar/ocultar TemPad | Y | Tab |
| Conducir | Joystick izquierdo (sentado al volante) | WASD |
| Bajar del coche | A | Espacio |
| Guardar | Tocar el botón naranja de la TemPad con el índice derecho | G |

## Cómo abrirlo
**Opción A, archivo:** `rojo build default.project.json -o MarvelTVA.rbxlx` y abrir el `.rbxlx` en Roblox Studio.

**Opción B, Rojo en vivo:** instalar Rojo 7.4 y su plugin de Studio, `rojo serve` en esta carpeta y *Connect* desde el plugin.

El guardado solo funciona en un lugar publicado con *Enable Studio Access to API Services* activado. Sin eso, la TemPad avisa de que no está disponible.

## Pendiente de ajustar en visor
- `Config.Hand.RollRight/RollLeft/Pitch`: orientación de las manos respecto a los mandos.
- Escala de manos y alcance de agarre (`Config.Hand`).

## Modelos de la Tienda de creadores
Los modelos realistas (personas, coches y edificios de Nueva York) se insertaron en Studio y viven **solo en el lugar guardado** (`ServerStorage/ModelosNPC`, `ModelosCoches`, `ModelosEdificios`), no en el repositorio: pesan más de 100 MB y son de sus autores. Se les quitaron todos los scripts. Si una carpeta está vacía, el juego no pone NPC ni usa esos modelos.

**Actualizar el código sin perder los modelos:** `rojo build code.project.json -o MarvelCodigo.rbxmx` (desde `RobloxVR/Marvel/roblox``, en Studio *Insertar › Importar modelo Roblox* en Workspace, y en la barra de comandos mover `Marvel`, `MarvelServer` y `MarvelClient` a ReplicatedStorage, ServerScriptService y StarterPlayerScripts sustituyendo los antiguos.

## Reglas
- Nada de assets con copyright de Marvel (ni imágenes de las películas, ni logos). Los modelos de la Tienda de creadores se usan sin sus scripts.
- No se publica nada en Roblox sin que Nina lo diga.
