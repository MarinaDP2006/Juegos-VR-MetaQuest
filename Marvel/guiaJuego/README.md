# Guía del juego — MARVEL — TVA / UCM

Funcionamiento completo frontend y backend.

## Funcionamiento
Héroes elegibles: Cap América, Iron Man, Black Widow, Hawkeye, Hulk, Scarlet Witch, Loki, Thor, Doctor Strange, Thunderbolts (Yelena, Sentry, Ghost, Bucky/Winter Soldier), 4 Fantásticos, X-Men (Jean Grey, Lobezno, Cyclops, Magneto, Mystique), Black Panther. Traje modificable en TVA/AVT. Tempad ocultable en VR e interfaz: editar traje, viaje rápido a ubicaciones o AVT, guardar partida, huir si estás a punto de morir. Viaje directo entre puertas AVT. Gestión de héroe, misiones, habilidades y tienda en AVT. NPC interactuables, algunos principales ayudan en misiones con IA defendiéndote o acompañándote, tráfico, vehículos y mundos completos en los 4 mundos.

## Lugares
TVA (sala de control retro, escritorios, pantallas naranjas, pasillos, interrogatorio, ascensores, puertas temporales), Nueva York (Torre Stark/Avengers, Manhattan, Sanctum Sanctorum, metro, tejados), Wakanda (ciudad, laboratorio de Shuri, campo de batalla, minas de vibranium, cascadas), Asgard (palacio dorado, Bifrost, sala del trono, prisiones, taberna), Kamar-Taj y Sanctums si entran en misiones

## Frontend (cliente)
Interfaz cinematográfica: menús, botones, letra elegante legible PC/VR, iconos/artefactos generados (facción, mapa, traje, tienda, armas, misiones, vida), vista previa real al cambiar traje/héroe/dragón, mapa ilustrado con jugador y zonas, HUD que no tape el mundo, animaciones suaves.

## Backend (servidor)
Spawn por facción/héroe, NPC vivos con rutinas, enemigos/patrullas, misiones y progreso por días reales con reinicio, guardado, tienda Developer Products/Game Passes, VIP por UserId aprobado por Nina, portales comunidad, clima/tormentas/ciclo día-noche según juego, combate y vehículos autoritativos en servidor.

## Monetización, VIP y comunidad — TVA / MCU
- **10 Robux:** color de traje, emblema de héroe (Vengadores, X-Men, Cuatro Fantásticos o Thunderbolts) y gesto de pose heroica.
- **25 Robux:** accesorio útil de héroe, variante de ropa civil de Nueva York/Wakanda/Asgard y funda decorativa del tempad (el tempad en sí es gratis).
- **50 Robux:** variante de héroe, vehículo especial o zona extra pequeña en la TVA, Manhattan, Wakanda o Asgard.
- **100 Robux:** pack legendario MCU: traje completo de variante, lugar extra temporal y cosmético legendario de la TVA.
- Pagar no gana las misiones principales de ningún héroe: lo de pago es avance entre misiones encadenadas y ventaja en armas/habilidades, nunca saltarse la historia. Developer Products / Game Passes propios de Marvel.
- **VIP solo contactando con Nina:** no se compra dentro del juego; Nina aprueba y se añade el UserId a `codigo/server/VIP.luau` (quitar VIP = quitar el UserId). Ventajas en la TVA: acceso anticipado a líneas temporales, cosméticos VIP, sala privada en la TVA y nombre destacado.
- Comunidad única de los 3 juegos, con puertas temporales naranjas en la TVA hacia Dune y ComoEntrenarADragon. Detalle completo: `documentacion/MONETIZACION_VIP_COMUNIDAD.md`.

## Misiones (10 por facción)
### Vengadores
1. Variante en Manhattan: localiza la anomalía temporal
2. Torre Stark: defiende el reactor de agentes HYDRA
3. Sanctum: cierra un portal antes de que se abra del todo
4. Metro de Nueva York: evacua civiles y persigue al variante
5. Wakanda: protege las minas de vibranium
6. Asgard: alerta en el Bifrost
7. Kamar-Taj: recupera una reliquia robada
8. Juicio en la TVA: escolta a un prisionero temporal
9. Sentry descontrolado: conténlo sin destruir la ciudad
10. Doom mueve hilos: sigue la señal hasta su robot infiltrado
### Thunderbolts
1. Misión encubierta: infiltra una base HYDRA
2. Yelena y Ghost: roba datos sin ser detectado
3. Bucky: protege a un testigo en Manhattan
4. Sentry: estabiliza su poder en la TVA
5. Tráfico hostil: intercepta un convoy en Nueva York
6. Wakanda: recupera tecnología robada
7. Asgard: prisionero fugado de las prisiones
8. Puerta temporal rota: repara el nodo AVT
9. Doble agente: descubre al infiltrado
10. Operación final: asalta el almacén de Doom
### X-Men / Fantásticos
1. Jean Grey: contiene una explosión psíquica
2. Lobezno: rastrea a un mutante capturado
3. Cyclops y Magneto: defiende un refugio mutante
4. Mystique: infiltra la TVA disfrazada
5. Fantásticos: anomalía cósmica sobre Nueva York
6. Franklin en peligro: protege al niño de robots de Doom
7. Wakanda: alianza por el vibranium
8. Asgard: diplomacia con Thor y Loki
9. Sanctum: Strange pide ayuda contra una incursión
10. Convergencia: cierra la línea temporal antes del colapso
