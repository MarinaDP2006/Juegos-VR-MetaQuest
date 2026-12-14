# Guía del juego — CÓMO ENTRENAR A TU DRAGÓN

Funcionamiento completo frontend y backend.

## Funcionamiento
Vikingo: vive en islas, barco, trabaja, ayuda a entrenadores/exploradores, casa propia no decorable con cama, sillas, herramientas interactuables. Explorador: spawn Berk, barcos entre islas, misiones NPC para desbloquear islas, sin casa, barco como casa/descanso. Entrenador: vínculo con dragón inicial a elegir (dragones de protagonistas), desbloquea otros por misión o encontrándolos: alimentarlos, sanarlos, montarlos, pero no vuelven a ti salvo el vínculo inicial. 1 misión principal para desbloquear Isla Melodía e Isla de Dragones; Berk completa con casas, NPC y trabajadores, vikingos de la saga en línea futura con dragones, no personajes HTTYD. Dragones de isla hostiles sin vínculo: atacan, se defienden o huyen si el otro es más grande o son varios. Montura en dragón vínculo, color principal y montura personalizables. Océano peligroso: tormentas, 2 leviatanes bajo el mar con animaciones de ataque/movimiento. Ambiente Feroe/Irlanda del Norte, ciclo día/noche en Berk, vikingos semi-realistas, dragones criaturas. Fiel a películas animadas, no live-action.

## Lugares
Berk (aldea vikinga, Gran Salón, arena de entrenamiento, puerto, casas tejados de turba, acantilados, bosques, cuevas, playas, zonas de anidación transitables e interactuables), Isla Melodía (valles, cascadas, costa rocosa, arco natural, vegetación), Isla de los Dragones (columnas de basalto, cuevas, costa volcánica). Viaje entre islas en barco o dragón.

## Frontend (cliente)
Interfaz cinematográfica: menús, botones, letra elegante legible PC/VR, iconos/artefactos generados (facción, mapa, traje, tienda, armas, misiones, vida), vista previa real al cambiar traje/héroe/dragón, mapa ilustrado con jugador y zonas, HUD que no tape el mundo, animaciones suaves.

## Backend (servidor)
Spawn por facción/héroe, NPC vivos con rutinas, enemigos/patrullas, misiones y progreso por días reales con reinicio, guardado, tienda Developer Products/Game Passes, VIP por UserId aprobado por Nina, portales comunidad, clima/tormentas/ciclo día-noche según juego, combate y vehículos autoritativos en servidor.

## Monetización, VIP y comunidad — Berk
- **10 Robux:** color de silla, pintura de escamas del dragón vinculado y gesto vikingo.
- **25 Robux:** herramienta de trabajo útil, ropa vikinga, accesorio de explorador/entrenador y mejora cosmética de la silla.
- **50 Robux:** drakkar especial, montura/dragón variante o zona extra pequeña en Berk, Isla Melodía o Isla de los Dragones.
- **100 Robux:** pack legendario de Berk: silla y colores completos del dragón principal, isla/lugar extra y cosmético legendario vikingo.
- Pagar no gana las misiones principales de Vikingo, Explorador ni Entrenador: lo de pago es avance entre misiones encadenadas y ventaja en dragones/habilidades, nunca saltarse la historia. Developer Products / Game Passes propios de ComoEntrenarADragon.
- **VIP solo contactando con Nina:** no se compra dentro del juego; Nina aprueba y se añade el UserId a `codigo/server/VIP.luau` (quitar VIP = quitar el UserId). Ventajas en Berk: acceso anticipado a islas, cosméticos VIP, sala privada en el Gran Salón y nombre destacado.
- Comunidad única de los 3 juegos, con portales en el puerto de Berk hacia Dune y Marvel. Detalle completo: `documentacion/MONETIZACION_VIP_COMUNIDAD.md`.

## Misiones (10 por facción)
### Vikingo
1. Trabajo en el puerto: repara un drakkar
2. Gran Salón: prepara el banquete
3. Arena: ayuda a entrenadores con un dragón nervioso
4. Bosque de Berk: recoge madera y herramientas
5. Tormenta en el océano: rescata un barco
6. Casa propia: consigue cama y provisiones
7. Acantilados: marca zonas de anidación seguras
8. Leviatán: avisa a Berk y protege el puerto
9. Isla Melodía: lleva suministros en barco
10. Defensa de Berk: dragones hostiles en la costa
### Explorador
1. Primer mapa: cartografía la costa de Berk
2. NPC perdido: encuéntralo en una cueva
3. Isla Melodía: desbloquea la ruta por mar
4. Cascadas: explora el arco natural
5. Tormenta: navega entre olas y rocas
6. Isla de los Dragones: primera llegada
7. Columnas de basalto: marca cuevas seguras
8. Leviatanes: observa sin ser atacado
9. Dragón herido: avisa a un entrenador
10. Ruta completa: une las tres islas en un viaje
### Entrenador de Dragones
1. Vínculo inicial: elige y alimenta a tu dragón
2. Primer vuelo sobre Berk
3. Arena de entrenamiento: ráfagas y fuego controlado
4. Dragón herido en la playa: sánalo
5. Isla Melodía: vuelo entre cascadas
6. Dragones hostiles: defiende a tu vínculo
7. Nuevo dragón: gánate su confianza en una isla
8. Tormenta y leviatán: escapa volando
9. Isla de los Dragones: monta un dragón salvaje
10. Alfa del cielo: protege Berk de una manada hostil
