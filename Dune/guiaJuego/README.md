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

## Monetización, VIP y comunidad
- 10 Robux: cosmético, color/montura básica, gesto. 25: herramienta/objeto útil, ropa, accesorio. 50: zona extra pequeña, vehículo/montura especial, héroe/facción variante. 100: pack grande, lugar extra, legendario cosmético.
- Nada de pagar para ganar misiones principales; lo de pago es avance de misiones (sin hacer una no haces la otra), ventajas en armas/habilidades o dragones. Developer Products / Game Passes de cada juego.
- VIP solo contactando con Nina: no se compra solo en el juego, Nina aprueba y se añade UserId a lista VIP servidor (`codigo/server/VIP.luau`); quitar VIP = quitar UserId. Ventajas: acceso anticipado, cosméticos VIP, sala/comunidad privada, nombre destacado.
- Una comunidad/grupo Roblox para Marvel + Dune + HTTYD, anuncios, eventos en los 3, normas claras, portales/teletransportes entre experiencias.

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
