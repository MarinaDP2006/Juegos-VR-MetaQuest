# Fase de mundo de Arrakis — inventario de generación

Este inventario se ejecuta **después** de construir y revisar terreno y bases. Los recursos se generan con Roblox AI dentro de Studio; las referencias visuales y enlaces por categoría están en `referenciasVisuales/`.

## Identidad visual compartida

- Ciencia ficción antigua, monumental y utilitaria; superficies de roca tallada, cerámica mate, metal gastado y tela polvorienta.
- Silueta legible a distancia y detalle fino cerca. Sombras de contacto y piezas apoyadas sobre terreno; evitar adornos suspendidos.
- Nada de bloques apilados, plástico brillante, colores primarios, tubos de neón gratuitos ni rostros caricaturescos.
- Paletas: Atreides petróleo/azul oscuro; Harkonnen carbón/negro/acero; Fremen arena y marrón de roca.
- La ambientación de Arrakis mantiene el desierto abierto. La vegetación aparece solo muy cerca del refugio y de la cisterna.

## Bases ya colocadas

`PlaceArrakisBases.lua` posiciona las escenas generadas de Arrakeen, Carthag, Sietch Tabr y la reserva central en las coordenadas del módulo `Shared/DuneWorldConfig.lua`. Revisar sus apoyos y entradas antes de poblarlas.

## 10 NPC corrientes

Distribución: **3 Atreides, 3 Harkonnen y 4 Fremen**. Cada base tiene guardia, técnico/operario y personaje civil; Sietch Tabr recibe una cuarta persona para su cisterna.

1. `NPC_Atreides_Guardia` — uniforme azul petróleo, casco compacto, rifle de servicio enfundado.
2. `NPC_Atreides_Tecnico` — uniforme de trabajo, herramientas de mantenimiento, postura ocupada.
3. `NPC_Atreides_Civil` — ropa de Arrakeen, capa ligera y mochila de viaje.
4. `NPC_Harkonnen_Guardia` — armadura negra lisa, máscara cerrada, postura rígida.
5. `NPC_Harkonnen_Operario` — mono industrial carbón, placas de seguridad y herramienta pesada.
6. `NPC_Harkonnen_Oficial` — capa y uniforme de mando, insignia original de facción.
7. `NPC_Fremen_Guardia` — stillsuit desgastado, capucha/máscara, maker hooks enfundados.
8. `NPC_Fremen_Cisterna` — stillsuit de trabajo, anillos/contenedores sellados y útiles de agua.
9. `NPC_Fremen_Explorador` — capa de arena, gafas, mochila compacta y marcas de viento.
10. `NPC_Fremen_Civil` — ropa de sietch en tonos piedra; herramientas de vida diaria.

Generar rigs R15 animables con ropa y accesorios integrados; no añadir armas a manos rígidas ni repetir el mismo cuerpo/cara. Mantener el límite global de diez NPC corrientes.

## 3 personajes icónicos

- `ICON_PAUL_ATREIDES` en la transición Arrakeen/desierto: joven líder, stillsuit oscuro, capa de viaje, ojos azules por especia. Rasgos originales inspirados en la descripción del personaje; no copiar la cara de un actor.
- `ICON_FEYD_RAUTHA` dentro del sector Carthag: luchador Harkonnen pálido, cabeza rasurada, uniforme negro ceremonial, hoja corta. Mantener gesto sereno y amenaza contenida.
- `ICON_STILGAR` en el acceso a Sietch Tabr: líder Fremen curtido, stillsuit usado, capucha, cicatriz y ganchos. Postura protectora y mirada directa.

Son tres modelos con nombre, separados del recuento de diez NPC corrientes. Evitar clones de actores reales o logotipos oficiales.

## Naves

- `THOPTER_ATREIDES` — transporte de reconocimiento azul petróleo, cabina para dos, seis alas articuladas, tren de aterrizaje ancho, detalles de mantenimiento.
- `THOPTER_HARKONNEN` — variante de asalto negra, cabina blindada y alas de aspecto más pesado; mantener una silueta que siga leyendo como ornithopter.
- `THOPTER_FREMEN` — aeronave capturada/adaptada, cubierta por tela color arena, reparaciones visibles y equipo de supervivencia.

Las tres se colocan dentro de zonas de aterrizaje y reposan en patas, no flotan. Cada una debe tener interior visible, asiento, puerta/rampa, mandos, tren y alas articuladas. El manejo y animación de vuelo se implementan en la fase de mecánicas.

## Gusano

Solo uno: `SHAI_HULUD`. Longitud visual prevista 280–360 studs, boca con anillos concéntricos, cerdas sensoriales, placas erosionadas y polvo adherido. Evitar ojos expresivos o rasgos de dragón.

El cuerpo debe construirse como varios segmentos enlazados/animables; un único MeshPart rígido no sirve para ondular ni emerger convincentemente. En reposo queda bajo la arena. Al emerger, la trayectoria y el montículo de arena preceden a la boca/cabeza; el volumen debe chocar y proyectar sombra. Reservar un corredor de arena al este/sur del mapa para el recorrido.

## Interactuables para añadir después de colocar las mallas

- Cisterna central cerrada, con compuerta/manivela; marcador de agua dentro, sin lago abierto.
- Terminales de facción, panel de carga, estiba de especia, camilla y estación de reparación.
- Thumper anclado en arena, maker hooks guardados y placa de llamada del gusano en Sietch Tabr.
- Asientos, rampas y mandos dentro de los ornithopters.

Cada objeto lleva una etiqueta discreta de interacción en mundo 3D; no repetir la guía de controles o las doctrinas de facción ya presentadas en la interfaz.

## Orden de trabajo dentro de Studio

1. Ejecutar `BuildArrakisTerrain.lua`, encuadrar la huella completa y revisar dunas, Muralla Escudo y agua central.
2. Ejecutar `PlaceArrakisBases.lua`, comprobar separación, suelo y accesos.
3. Generar e insertar las 10 figuras de facción y los 3 personajes icónicos; anclar solo accesorios rígidos y mantener rigs animables.
4. Generar las tres naves, interiores y puntos de aterrizaje.
5. Generar Shai-Hulud, revisar escala/contacto con arena y situarlo bajo tierra antes de añadir la mecánica.
6. Añadir props interactuables, vegetación escasa, rocas y polvo local.
7. Con el mundo visual completo, implementar AI/rutinas, vuelo y movimiento, daño, detección sísmica y llamada/monta Fremen.

No validar ninguna afirmación visual como probada hasta revisar la escena con Play en modo normal. El PC está apagado; este archivo prepara la fase siguiente sin adelantar mecánicas.
