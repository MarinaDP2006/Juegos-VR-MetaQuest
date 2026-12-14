# Juegos VR Meta Quest — Marvel · Dune · Cómo Entrenar a tu Dragón

Tres juegos de historia para 1 jugador, +16 no infantil, en Roblox normal y VR Meta Quest 3. Realistas/semi-realistas, todo 3D real, nada cutre. Cada juego con su objetivo y funcionamiento propio.

## Arquitectura
```
.github/
Dune/  Marvel/  ComoEntrenarADragon/
  codigo/ referenciasVisuales/ guiaUser/ guiaJuego/ assets/
  documentacion/ capturas/inicial/ capturas/oficiales/ enRedes/
```
Ramas: `marvel`, `httyd`, `dune` — ninguna IA las borra, solo Nina; cada una se actualiza según se programe su juego. Música conservada, no tocar.

## Orden de prioridad de Nina
Mundo completo, mapa completo e interfaz con iconos primero. Movimiento y demás funcionamiento al final, mirando assets. Modelos en Unity exportados a Roblox porque Nina no domina Blender y Roblox Studio genera mal.

## Monetización, VIP y comunidad
- 10 Robux: cosmético, color/montura básica, gesto. 25: herramienta/objeto útil, ropa, accesorio. 50: zona extra pequeña, vehículo/montura especial, héroe/facción variante. 100: pack grande, lugar extra, legendario cosmético.
- Nada de pagar para ganar misiones principales; lo de pago es avance de misiones (sin hacer una no haces la otra), ventajas en armas/habilidades o dragones. Developer Products / Game Passes de cada juego.
- VIP solo contactando con Nina: no se compra solo en el juego, Nina aprueba y se añade UserId a lista VIP servidor (`codigo/server/VIP.luau`); quitar VIP = quitar UserId. Ventajas: acceso anticipado, cosméticos VIP, sala/comunidad privada, nombre destacado.
- Una comunidad/grupo Roblox para Marvel + Dune + HTTYD, anuncios, eventos en los 3, normas claras, portales/teletransportes entre experiencias.
