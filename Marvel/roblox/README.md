# Marvel VR · Proyecto de Roblox Studio (TVA)

Código Luau del primer lugar jugable de Marvel Experience: la **TVA**, el centro desde el que se eligen héroe y campaña. Es una primera versión: **sin probar todavía en un visor Meta Quest**.

## Qué hay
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
| Guardar | Tocar el botón naranja de la TemPad con el índice derecho | G |

## Cómo abrirlo
**Opción A, archivo:** `rojo build default.project.json -o MarvelTVA.rbxlx` y abrir el `.rbxlx` en Roblox Studio.

**Opción B, Rojo en vivo:** instalar Rojo 7.4 y su plugin de Studio, `rojo serve` en esta carpeta y *Connect* desde el plugin.

El guardado solo funciona en un lugar publicado con *Enable Studio Access to API Services* activado. Sin eso, la TemPad avisa de que no está disponible.

## Pendiente de ajustar en visor
- `Config.Hand.RollRight/RollLeft/Pitch`: orientación de las manos respecto a los mandos.
- Escala de manos y alcance de agarre (`Config.Hand`).

## Reglas
- Nada de assets con copyright de Marvel (ni imágenes de las películas, ni logos). Los modelos de la Tienda de creadores se usan sin sus scripts.
- No se publica nada en Roblox sin que Nina lo diga.
