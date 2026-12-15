# Guía del juego — DUNE — Arrakis

Funcionamiento completo frontend y backend.

## Funcionamiento
Trajes por facción ajustados al avatar (capucha, tubos, mochila, guantes, botas). Paul, Gurney, Duncan, Stilgar, Chani, Liet-Kynes y Rabban reconocibles. NPC vivos caminando/trabajando por facción, ciudades pobladas, patrullas enemigas que persiguen, atacan y roban especia. Un solo gusano 3D que emerge con animación, montable con ganchos si eres Fremen (martilleador). Tormenta de Coriolis aleatoria y siempre de noche: resguardarse. Naves grandes realistas, interiores, asientos, volante que se mueve y movimiento propio según nave. Crysknife, espadas, escudo pegado al cuerpo. Agua del traje ilimitada, sin comida/agua; si te hieren, respawn/base con objetos para curarse y reequiparse lejos de atacantes, gusano y tormenta. Libre albedrío para misiones, moverse y sobrevivir.

## Lugares
Arrakeen (ciudad de piedra, palacio, puerto espacial, bases), Sietch Tabr (cuevas, sala común, depósitos de agua, pasillos), Muralla Escudo, Mar de Dunas y Erg, campos de especia con cosechadoras y ornitópteros, Carthag industrial Harkonnen, refugios y zona de aterrizaje

## Frontend (cliente)
Interfaz cinematográfica: menús, botones, letra elegante legible PC/VR, iconos/artefactos generados (facción, mapa, traje, tienda, armas, misiones, vida), vista previa real al cambiar traje/héroe/dragón, mapa ilustrado con jugador y zonas, HUD que no tape el mundo, animaciones suaves.

## Backend (servidor)
Spawn por facción/héroe, NPC vivos con rutinas, enemigos/patrullas, misiones y progreso por días reales con reinicio, guardado, tienda Developer Products/Game Passes, VIP por UserId aprobado por Nina, portales comunidad, clima/tormentas/ciclo día-noche según juego, combate y vehículos autoritativos en servidor.

## Monetización, VIP y comunidad — Arrakis
- **10 Robux:** tinte de destiltraje, insignia de facción (halcón Atreides, sol Harkonnen o marca Fremen) y gesto de saludo del desierto.
- **25 Robux:** ganchos de montar mejorados, destilador de bolsillo, capa corta y accesorios del traje (tubos, válvula, capucha de 4 pliegues).
- **50 Robux:** variante de facción, ornithopter especial o acceso a una zona extra de Arrakeen/Sietch Tabr/Carthag.
- **100 Robux:** pack legendario de Arrakis: crysknife ceremonial, traje completo de gala de la Casa y lugar extra en el Erg profundo.
- Pagar no gana las misiones principales de Fremen, Atreides ni Harkonnen: lo de pago es avance entre misiones encadenadas y ventaja en armas/habilidades, nunca saltarse la historia. Developer Products / Game Passes propios de Dune.
- **VIP solo contactando con Nina:** no se compra dentro del juego; Nina aprueba y se añade el UserId a `codigo/server/VIP.luau` (quitar VIP = quitar el UserId). Ventajas en Arrakis: acceso anticipado a zonas, cosméticos VIP de facción, sala privada en la base de su facción y nombre destacado.
- Comunidad única de los 3 juegos, con portales en la zona de aterrizaje de Arrakeen hacia Marvel y ComoEntrenarADragon. Detalle completo: `documentacion/MONETIZACION_VIP_COMUNIDAD.md`.

## Misiones (10 por facción)
### Fremen
1. Ritmo en la arena: cruza el Erg sin llamar al gusano
2. Agua para el sietch: escolta depósitos hasta Sietch Tabr
3. Primera monta: martilleador, ganchos y postura sobre Shai-Hulud
4. Especia robada: recupera la cosecha de una patrulla Harkonnen
5. Noche de Coriolis: guía a dos fremen al refugio antes de la tormenta
6. Duelo de crysknife: defiende el sietch de bandidos
7. Ojos de Ibad: recoge especia sin ser detectado
8. La Muralla Escudo: explora cañones y marca rutas seguras
9. Sabotaje en Carthag: inutiliza una cosechadora enemiga
10. El nombre del desierto: sobrevive una noche entera fuera del sietch
### Casa Atreides
1. Audiencia en Arrakeen: presenta el informe de especia
2. Puerto espacial: defiende el aterrizaje de un transporte
3. Cosechadora en peligro: evacua a la tripulación antes del gusano
4. Patrulla de ornitóptero: reconoce los campos de especia
5. Espía en la ciudad: sigue a un agente Harkonnen sin ser visto
6. Agua y orden: reparte suministros en Arrakeen
7. Emboscada en el Erg: protege un convoy terrestre
8. El palacio: asegura la sala del trono durante una alerta
9. Contraataque: recupera una base avanzada
10. Honor Atreides: escolta a Paul hasta la Muralla Escudo
### Casa Harkonnen
1. Cuota de especia: supera la cosecha exigida por el Barón
2. Carthag en marcha: reactiva la maquinaria industrial
3. Caza de fremen: rastrea una patrulla en las dunas
4. Castigo ejemplar: recupera especia robada
5. Tormenta útil: ataca durante la Coriolis
6. Prisioneros: traslada detenidos a Carthag
7. Sabotaje Atreides: corta su ruta de suministro
8. La bestia Rabban: impone orden en un asentamiento
9. Gusano provocado: usa el martilleador contra un convoy enemigo
10. Dominio de Arrakis: toma un campo de especia completo
