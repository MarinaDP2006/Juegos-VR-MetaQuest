# Construcción del terreno de Arrakis

El mapa ocupa **1800 × 1500 studs** (aprox. 504 × 420 m), ajustado al encuadre del plano que compartió Nina. La escala y las ubicaciones previstas se guardan en `Shared/DuneWorldConfig.lua`.

## Fase de mapa: ejecutar al volver a abrir Roblox Studio

1. Abrir **Dune Experience** en modo **Edit**.
2. Abrir `BuildArrakisTerrain.lua`, copiar su contenido completo y pegarlo en **View → Command Bar**.
3. Ejecutarlo una sola vez. Esperar a que la Command Bar muestre `Arrakis terrain built...`.
4. Guardar el place con Ctrl+S y encuadrar la escena desde una vista alta.

El generador despeja el terreno existente y retira el Baseplate de prueba, crea dunas suaves con terreno de Roblox, levanta la Muralla Escudo con roca, abre una cisterna contenida en el centro y procura aplicar los materiales de arena y roca generados con IA. Las zonas de las tres bases quedan despejadas para la fase siguiente. No genera ni mueve edificios, NPC o naves.

Si aparece `No free terrain material slot`, el terreno se crea con Arena estándar; la forma del mapa no se pierde. Si se necesita reconstruir el terreno, quitar `Workspace.ArrakisTerrainBuildStamp` a mano y volver a ejecutar el builder. Es una acción destructiva sobre Terrain; conservar antes cualquier terreno que Nina haya añadido desde la interfaz de Studio.

El archivo de interfaz `StarterPlayerScripts/DuneInterface.client.lua` ya tiene una cartografía ilustrada seleccionable. Coordenadas de bases en el módulo compartido: Arrakeen oeste (-520, -280), Carthag este (520, -280), Sietch Tabr sur (0, 450), cisterna central (0, 0), con la Muralla Escudo al norte.

## Fase de mundo: bases ya generadas

Tras revisar el terreno desde arriba y confirmar que su tamaño y cisterna encajan con el esquema, abre `PlaceArrakisBases.lua`, copia todo el contenido y ejecútalo desde la Command Bar. Desplaza las escenas Atreides, Harkonnen y Fremen a sus zonas; coloca el refugio de agua sobre la reserva central, ancla las piezas y desactiva los scripts residuales que generaron las escenas. No crea NPC, naves ni el gusano: esos se añaden después de inspeccionar que las tres bases están separadas y apoyadas correctamente.

