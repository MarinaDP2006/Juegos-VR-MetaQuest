# 📖 Funcionamiento de los 3 juegos

## 💰 Monetización, VIP y comunidad
| Robux | Qué desbloquea |
|---|---|
| 10 | Cosmético, color/montura básica, gesto |
| 25 | Herramienta u objeto útil, ropa, accesorio |
| 50 | Zona extra pequeña, vehículo/montura especial, héroe/facción variante |
| 100 | Pack grande, lugar extra, objeto legendario cosmético |

- Nada de pagar para ganar misiones principales: lo de pago es avance de misiones (sin hacer una no haces la otra), ventajas en armas/habilidades o dragones.
- Precios en Developer Products / Game Passes de cada juego.
- **VIP solo contactando con Nina**: Nina aprueba y se añade el UserId a la lista VIP del servidor (`src/server/VIP.luau`). Ventajas: acceso anticipado, cosméticos VIP, sala privada, nombre destacado. Quitar VIP = quitar el UserId.
- **Una comunidad** de Roblox para los 3 juegos, con anuncios, eventos y portales/teletransportes entre experiencias.

## 🐉 HTTYD — Berk
Vive en Berk, entrena a tu dragón y vuela en primera persona hasta la Isla Melodía y la Isla de los Dragones. VR Quest 3, +16.
- **Roles**: Vikingo (casa propia con cama, sillas y herramientas interactuables; se mueve en barco, trabaja y ayuda), Explorador (sin casa, barco como hogar; desbloquea islas con misiones) o Entrenador (vínculo con un dragón inicial de los protagonistas; desbloquea otros alimentándolos, sanándolos y montándolos, pero solo vuelve a ti el del vínculo).
- Berk completa con casas, NPC y trabajadores; no están los personajes de HTTYD, es una línea temporal futura con dragones aún.
- 10 misiones por facción, en días reales de juego, sin límite de tiempo pero sí de días; se reinician si no se cumplen. 1 jugador, historia.
- **Dragones**: hostiles sin vínculo; atacan, se defienden o huyen de dragones mayores o grupos. Montura y color personalizables. Vuelo WASD + ratón, click derecho mantenido = fuego, a toques = ráfagas según dragón, SHIFT = impulso sin límite.
- **Lugares**: Berk (Gran Salón, arena, puerto, casas de turba, acantilados, bosques, cuevas, playas, zonas de anidación), Isla Melodía (valles, cascadas, arco natural), Isla de los Dragones (basalto, cuevas, costa volcánica). Viaje en barco o dragón.
- Ambiente Feroe/Irlanda del Norte, ciclo día/noche, vikingos semi-realistas. Océano con tormentas y 2 leviatanes con animaciones de ataque.

## 🦸 Marvel — TVA y UCM
Viaja con la TVA por las líneas temporales: Nueva York, Wakanda y Asgard. VR Quest 3, manos, misiones, +16.
- **Héroes**: Vengadores (Cap, Iron Man, Black Widow, Hawkeye, Hulk), Scarlet Witch, Loki, Thor, Doctor Strange, Thunderbolts (Yelena, Sentry, Ghost, Bucky), 4 Fantásticos, X-Men (Jean Grey, Lobezno, Cyclops, Magneto, Mystique) y Black Panther. El spawn lleva a NY, Asgard o Wakanda según héroe.
- Conducir naves; volar si el héroe vuela o es hechicero (mismo control que el dragón; click derecho atacar, izquierdo protegerse, habilidades 1-4 distintas por héroe).
- Traje modificable en la TVA. **TemPad** ocultable en VR e interfaz: editar traje, viaje rápido, guardar partida y huir si vas a morir.
- 10 misiones por facción en días reales, 1 jugador historia. Puertas temporales directas, gestión en la TVA, NPC interactuables y aliados con IA, tráfico y mundos completos.
- **Lugares**: TVA (control retro, pantallas naranjas, interrogatorio, ascensores), Nueva York (Torre Stark/Avengers, Manhattan, Sanctum, metro, tejados), Wakanda (ciudad, laboratorio de Shuri, minas de vibranium, cascadas), Asgard (palacio dorado, Bifrost, trono, prisiones, taberna), Kamar-Taj si entra en misiones.
- Luz cinematográfica, PBR, escala real, sonido espacial.

## 🏜️ Dune — Arrakis
Sobrevive con Fremen, Atreides o Harkonnen. VR Quest 3, +16. Completa misiones, sobrevive en la arena, pelea con bandidos y NPC que amenacen tu supervivencia.
- Trajes por facción ajustados al avatar: capucha, tubos, mochila, guantes y botas. Personajes reconocibles: Paul, Gurney, Duncan, Stilgar, Chani, Liet-Kynes y Rabban. NPC vivos caminando y trabajando según facción, ciudades pobladas.
- Gusano que emerge de la arena con animación; enemigos de patrulla que persiguen, atacan y roban especia. Fremen monta el gusano con ganchos. Tormenta de Coriolis aleatoria y peligrosa; de noche siempre tormenta, hay que resguardarse.
- Asentamientos e interiores fieles a pelis y libro, bases de respawn con curación y equipamiento.
- Naves grandes realistas, movimiento distinto según nave e interiores: WASD dirección, E subir, Q bajar, SHIFT impulso, click derecho disparar, mira propia, asientos y volante que se mueve.
- Combate como el reel: crysknife, espadas, escudo pegado al cuerpo. Click derecho atacar, izquierdo bloquear, Ctrl esquivar.
- Spawn en la base de tu facción, te equipas y empiezan las misiones con libre albedrío. Agua del traje ilimitada, sin control de comida/agua; si te hieren, respawn para curarte lejos de atacantes/gusano/tormenta.
- 10 misiones por facción en días reales, 1 jugador historia.
- **Lugares**: Arrakeen, Sietch Tabr, Muralla Escudo, mar de dunas y Erg, campos de especia con cosechadoras y ornitópteros, Carthag industrial, refugios y zona de aterrizaje.
- Sol duro, niebla de arena, escala monumental.

## 💡 Ideas de Friday
- Diario de misión con mapa ilustrado y marcador del jugador en los 3 juegos.
- Foto-modo cinematográfico y logros de exploración sin pagar.
- Eventos de comunidad rotando cada semana en un juego distinto.
