# Funcionamiento de los 3 juegos — documento de Nina

Tres juegos de historia, **1 jugador** (no cooperativo ni multijugador), **+16, no infantil**, en Roblox normal y VR con Meta Quest 3 desde Roblox. Cada uno con su objetivo y funcionamiento interno.

## Monetización, VIP y comunidad
- **10 Robux:** objeto cosmético, color/montura básica, gesto.
- **25 Robux:** herramienta u objeto útil, ropa, accesorio.
- **50 Robux:** zona extra pequeña, vehículo/montura especial, héroe/facción variante.
- **100 Robux:** pack grande, lugar extra, objeto legendario cosmético.
- Reglas: nada de pagar para ganar misiones principales; lo de pago es avance de misiones (sin hacer una no haces la otra), ventajas en armas/habilidades o dragones. Precios en Developer Products / Game Passes creados en cada juego.

### VIP solo contactando con Nina
VIP no se compra solo en el juego: quien quiera VIP contacta con Nina, Nina lo aprueba y se añade su UserId a la lista VIP del servidor (`src/server/VIP.luau`). Ventajas: acceso anticipado a lugares, objetos cosméticos VIP, sala/comunidad privada, nombre destacado. Quitar VIP = quitar el UserId de la lista.

### Comunidad de los 3 juegos
Una comunidad/grupo de Roblox para Marvel + Dune + HTTYD: mismo grupo, anuncios de novedades, eventos en los 3 juegos y normas claras. Enlazar los 3 juegos entre sí con portales/teletransportes a las otras experiencias.

---

## HTTYD — Cómo entrenar a tu dragón
Vive en Berk, entrena a tu dragón y vuela en primera persona hasta la Isla Melodía y la Isla de los Dragones. En VR con Meta Quest 3 desde Roblox. Juego +16, no infantil.

### Funcionamiento del juego y del usuario
El usuario entra, aparece en la Isla de Berk por defecto en el spawn y elige ser **Vikingo, Explorador o Entrenador de Dragones**:
- **Vikingo:** vive en las islas, se mueve por barco, trabaja, ayuda a entrenadores y exploradores, tiene casa propia sin poder decorarla, con objetos interactuables como cama, sillas, herramientas de trabajo, etc.
- **Explorador:** spawnea en Berk; se mueve por las islas con barcos, ayuda a NPC en misiones para desbloquear islas aún no exploradas; no tiene casa propia, pero sí barco como casa y lugar de descanso.
- **Entrenador de Dragones:** crea un vínculo con el dragón inicial que elija (los dragones de los protagonistas) y puede desbloquear otros según misión o encontrándoselos por las islas: alimentarlos, sanarlos si están heridos y montarlos, pero no vuelven a ti salvo el del vínculo inicial.

Después hace 1 misión principal y al completarla desbloquea Isla Melodía e Isla de los Dragones. Berk completa como isla principal, con casas, NPC y trabajadores; no están los personajes de HTTYD, sino vikingos de la saga, porque no es 100% la línea temporal de HTTYD, sino una más futura con dragones aún. **10 misiones por facción**, en días reales del juego, sin límite de tiempo pero sí de días; se reinician si no se cumplen.

### Dragones
Los dragones de cada isla son hostiles sin vínculo: pueden atacar, defenderse o huir si el dragón es más grande que ellos o hay más de uno cerca. El dragón con vínculo tiene montura; personalizable el color principal del dragón y los colores de la montura. Vuelo: **WASD** moverse, ratón cámara, **click derecho mantenido** fuego, **click derecho a toques** ráfagas de fuego según dragón, **SHIFT** impulso de velocidad sin límite.

### Lugares, viaje y ambiente
- **Berk:** aldea vikinga, Gran Salón, arena de entrenamiento, puerto, casas con tejados de turba, acantilados, bosques, cuevas, playas, zonas de anidación, zonas transitables e interactuables.
- **Isla Melodía:** valles, cascadas, costa rocosa, arco natural y vegetación.
- **Isla de los Dragones:** columnas de basalto, cuevas, costa volcánica.
- Viaje entre islas en barco o dragón. Ambiente: Feroe e Irlanda del Norte, ciclo día/noche en Berk, vikingos semi-realistas (personas), dragones como criaturas.
- **Océano:** peligros, tormentas, 2 grandes leviatanes bajo el mar con animaciones de ataque o movimiento.

### Misiones propuestas por Friday (10 por facción)
**Vikingo:** 1 Reparar el puerto tras la tormenta. 2 Llevar herramientas al Gran Salón. 3 Apagar un incendio en una casa. 4 Pescar para la aldea antes de noche. 5 Reforzar la arena de entrenamiento. 6 Acompañar a un entrenador herido. 7 Recoger turba y madera. 8 Vigilar la costa de noche. 9 Ayudar a varar un barco. 10 Fiesta de Berk: preparar el Gran Salón.
**Explorador:** 1 Cartografiar la costa de Berk. 2 Seguir un dragón herido. 3 Llegar a Isla Melodía en barco. 4 Encontrar la cascada oculta. 5 Rescatar a un vikingo varado. 6 Mapear corrientes peligrosas. 7 Avistar un leviatán sin acercarte. 8 Llegar a Isla de los Dragones. 9 Explorar una cueva de basalto. 10 Volver a Berk con el mapa completo.
**Entrenador:** 1 Crear el vínculo con tu dragón. 2 Alimentarlo y curarlo. 3 Primer vuelo corto sobre Berk. 4 Vuelo a Isla Melodía. 5 Calmar un dragón hostil sin pelear. 6 Sanar un dragón salvaje. 7 Esquivar una tormenta en vuelo. 8 Llegar a Isla de los Dragones. 9 Defender Berk de dragones hostiles. 10 Vuelo nocturno con tu dragón vinculado.

### Ideas de Friday
Diario de explorador con mapa que se dibuja al descubrir; clima que afecta al vuelo y al barco; dragones con carácter (miedo, hambre, confianza); casas con rutina de NPC por horas; leviatanes que solo se ven si haces ruido en el agua.

---

## MARVEL
Viaja con la TVA por las líneas temporales del UCM: Nueva York, Wakanda y Asgard. En VR con Meta Quest 3: coge objetos con las manos, habla con personajes y cumple misiones. Juego +16, no infantil.

### Funcionamiento del jugador
Elige héroe: Vengadores (Capitán América, Iron Man, Black Widow, Hawkeye, Hulk), Scarlet Witch, Loki, Thor, Doctor Strange, Thunderbolts (solo Yelena, Sentry, Ghost, Bucky Barnes/Winter Soldier), 4 Fantásticos, X-Men (solo Jean Grey, Lobezno, Cyclops, Magneto y Mystique), Black Panther. Según elija, el spawn lo lleva a NY, Asgard o Wakanda. Puede conducir naves; volar si es hechicero o tiene poderes de vuelo (mismo control que el dragón en HTTYD, pero atacar con **click derecho**, protegerse con **click izquierdo**, habilidades **1-4**, diferentes por héroe). Puede modificar su traje en la TVA/AVT. Tendrá una **tempad** ocultable en VR e interfaz: editar traje, viaje rápido a ubicaciones de cada mundo o a la AVT, guardar partida en el almacenamiento y huir si está a punto de morir. **10 misiones por facción**, días reales, se reinician si no se cumplen.

### Funcionamiento del juego
Viaje directo entre puertas de la AVT. Gestión de jugador, héroe, misiones, habilidades y tienda en la AVT. NPC interactuables (algunos principales ayudan al héroe en misiones con IA, defendiéndolo o acompañándolo) por los 4 mundos, tráfico, vehículos y mundos completos.

### Lugares y ambiente
- **TVA/AVT:** sala de control retro, escritorios, pantallas naranjas, pasillos, sala de interrogatorio, ascensores, puertas temporales.
- **Nueva York:** Torre Stark/Avengers, calles de Manhattan, Sanctum Sanctorum, metro, tejados.
- **Wakanda:** ciudad, laboratorio de Shuri, campo de batalla, minas de vibranium, cascadas.
- **Asgard:** palacio dorado, puente Bifrost, sala del trono, prisiones, taberna. Kamar-Taj y Sanctums si entran en misiones.
- Ambiente: luz cinematográfica, materiales PBR, escala real, sonido espacial.

### Misiones propuestas por Friday (10 por mundo/facción)
**TVA:** 1 Registrarse y recibir la tempad. 2 Cerrar una rama temporal menor. 3 Interrogar a una variante. 4 Reparar una puerta temporal. 5 Escapar de una línea podada. 6 Proteger la sala de control. 7 Seguir a un agente corrupto. 8 Elegir: podar o salvar una línea. 9 Defender la AVT. 10 Decisión final de la línea sagrada.
**Nueva York:** 1 Patrulla en Manhattan. 2 Defender la Torre Stark. 3 Persecución por tejados/metro. 4 Proteger el Sanctum. 5 Rescatar civiles. 6 Detener un convoy enemigo. 7 Investigar una anomalía temporal. 8 Pelea en la calle con tráfico. 9 Evacuar un edificio. 10 Batalla final sobre NY.
**Wakanda:** 1 Llegar a la ciudad. 2 Proteger el laboratorio de Shuri. 3 Defender las minas de vibranium. 4 Escoltar un transporte. 5 Pelea en el campo de batalla. 6 Rescatar mineros. 7 Defender las cascadas. 8 Sabotaje enemigo. 9 Unir tribus para la defensa. 10 Batalla por Wakanda.
**Asgard:** 1 Llegar por el Bifrost. 2 Audiencia en la sala del trono. 3 Defender el palacio. 4 Liberar a un prisionero injusto. 5 Pelea en la taberna. 6 Proteger el puente. 7 Investigar una traición. 8 Defender la ciudad. 9 Duelo en el palacio. 10 Ragnarök evitado: defender Asgard.

### Ideas de Friday
Variantes del héroe como cosméticos; tempad con mapa de líneas; decisiones que cambian el siguiente mundo; NPC principales con memoria de tus decisiones; tráfico y peatones que reaccionan a la pelea.

---

## DUNE
Sobrevive en Arrakis con los Fremen, la Casa Atreides o la Casa Harkonnen: Arrakeen, Sietch Tabr, las dunas, los campos de especia y Carthag. En VR con Meta Quest 3: camina a ritmo para no llamar al gusano, monta en él con martilleador si eres Fremen y pilota naves. Objetivo: completar misiones, sobrevivir en la arena, pelear con bandidos o NPC que amenacen tu supervivencia, interactuar con personajes de Dune, pilotar naves emblemáticas y recorrer la arena de diferentes formas. Sobrevive... o muere. Juego +16, no infantil.

### Funcionamiento del juego
Trajes por facción ajustados al avatar con capucha, tubos, mochila, guantes y botas. Personajes reconocibles: Paul, Gurney, Duncan, Stilgar, Chani, Liet-Kynes y Rabban. NPC vivos caminando y trabajando según facción, ciudades pobladas. El gusano sale de la arena con animación al emerger. Enemigos de la facción elegida patrullan, persiguen, atacan, roban especia según facción o enfrentan a la facción enemiga. Si la facción puede montar el gusano, se monta con ganchos. Tormenta de Coriolis aleatoria, decente y peligrosa. Asentamientos e interiores fieles a pelis y libro: Arrakeen, Sietch Tabr y Carthag con edificios y bases de respawn. Naves grandes y realistas con movimiento diferente según nave e interiores, pilotables (**WASD** dirección, **E** subir, **Q** bajar, **SHIFT** impulso, **click derecho** disparar), con asientos, movimiento del volante al pilotar y movimiento propio de la nave. Mira diferente al disparar en naves y con armas. Armas usables y combate como el reel: crysknife, espadas, escudos pegados al cuerpo. **10 misiones por facción**, días reales, se reinician si no se cumplen.

### Funcionamiento del jugador
Entra, elige facción y spawnea en la base de esa facción, donde se equipa todo (traje, objetos, armas). Equipado, empiezan las misiones, con libre albedrío para completarlas, moverse y sobrevivir; en ciclos de noche debe resguardarse porque siempre habrá tormenta. Pelea con el escudo característico de Dune: **click derecho** atacar, **click izquierdo** bloquear, **Ctrl** esquivar. Agua del traje ilimitada, sin control de comida ni agua; si te hieren, ir al respawn, donde habrá objetos para curarse o equiparse, lejos de atacantes/gusano/tormenta, y resguardarse.

### Lugares y ambiente
- **Arrakeen:** ciudad de piedra, palacio, puerto espacial, bases Atreides y Harkonnen.
- **Sietch Tabr:** cuevas, sala común, depósitos de agua, pasillos de roca.
- Cañones rocosos de la Muralla Escudo. Mar de dunas y Erg: dunas enormes, especia brillando, gusanos. Campos de especia con cosechadoras y ornitópteros.
- **Carthag:** instalaciones Harkonnen, industria oscura, maquinaria. Refugios del desierto y zona de aterrizaje.
- Ambiente: sol duro, niebla de arena, tormentas, escala monumental, robots vestidos de personaje.

### Misiones propuestas por Friday (10 por facción)
**Fremen:** 1 Equiparte en Sietch Tabr. 2 Caminar sin ritmo y llamar al gusano. 3 Montar el gusano con ganchos. 4 Cosechar especia sin atraerlo. 5 Emboscar una patrulla Harkonnen. 6 Proteger los depósitos de agua. 7 Sobrevivir la tormenta de noche. 8 Rescatar a un fremen herido. 9 Asaltar una cosechadora. 10 Defender el sietch.
**Atreides:** 1 Audiencia en Arrakeen. 2 Patrulla en ornitóptero. 3 Proteger una cosechadora. 4 Escoltar un convoy de especia. 5 Investigar sabotaje Harkonnen. 6 Defender el puerto espacial. 7 Rescatar pilotos derribados. 8 Negociar con los fremen. 9 Defender el palacio. 10 Batalla por Arrakeen.
**Harkonnen:** 1 Equiparte en Carthag. 2 Patrulla industrial. 3 Robar especia a una cosechadora. 4 Cazar fremen en las dunas. 5 Defender las instalaciones. 6 Sabotear una nave Atreides. 7 Sobrevivir al gusano. 8 Asaltar un refugio. 9 Proteger el cargamento. 10 Asalto final a Arrakeen.

### Ideas de Friday
Ritmo en la arena visible en interfaz con iconos; mapa ilustrado con jugador y zonas; reputación por facción; especia como moneda de misión; noches con tormenta siempre, refugios marcados en el mapa.

---

## Ramas y trabajo
`main` documentación común. Ramas `marvel`, `httyd` y `dune` para programar cada juego, actualizándose según avance. Ninguna IA las borra; solo Nina. Código existente se conserva como respaldo, no se borra sin orden de Nina.
