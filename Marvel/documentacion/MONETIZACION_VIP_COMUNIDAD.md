# Marvel — Monetización, VIP y comunidad

> Adaptado al MCU: TVA/AVT, líneas temporales, héroes elegibles, tempad y mundos (Nueva York, Wakanda, Asgard). Juego de historia para 1 jugador, +16, normal y VR Meta Quest 3.

## Qué se puede desbloquear y por cuánto

| Precio | Tipo | En Marvel |
|---|---|---|
| **10 Robux** | Cosmético | Color/patrón del traje, gesto de héroe, emblema para el traje editable en la TVA |
| **25 Robux** | Útil | Herramienta/accesorio: variante de arma o gadget del héroe, prenda/accesorio (capa, hombreras, máscara), mejora visual de habilidad |
| **50 Robux** | Zona / variante | Zona extra pequeña (sala cerrada de la TVA o azotea de Nueva York), vehículo especial, variante de héroe/facción (traje alternativo de Avenger, Thunderbolt, X-Men o Fantastic Four) |
| **100 Robux** | Pack grande | Pack legendario: lugar extra (ala de interrogatorios de la TVA o mina de vibranium), nave/vehículo grande pilotable y cosmético legendario de héroe |

- Las ventajas en habilidades son de aspecto, comodidad y variantes (efectos, animaciones, cooldown visual), no poder para saltarse misiones de la TVA ni para ganar sin jugar.
- El tempad sigue siendo gratis para todos: editar traje, viaje rápido, guardar y huir de un combate no se venden.

## VIP en Marvel

- Acceso anticipado a mundos y zonas nuevas (Nueva York, Wakanda, Asgard y lo que venga) antes que el resto.
- Cosméticos VIP: traje con ribetes TVA dorados, tempad dorado y nombre destacado en la sala de control.
- Sala privada VIP en la TVA, solo para UserIds aprobados por Nina.

## Comunidad y portales en Marvel

- Grupo único compartido con Dune y Cómo entrenar a tu dragón; eventos y anuncios de los 3 juegos en el mismo sitio.
- Portales en la TVA: dos puertas temporales naranjas, una hacia **Dune** y otra hacia **Cómo entrenar a tu dragón**, con cartel de destino antes de teletransportar. Encaja con el viaje por puertas temporales del propio juego.

## Reglas comunes (no negociables)

- **Nada de pagar para ganar las misiones principales.** Lo de pago es avance de misiones (sin hacer una, no haces la otra), ventajas en armas/habilidades o dragones, comodidad y cosmética. La historia se puede completar sin pagar.
- Precios cerrados: **10 / 25 / 50 / 100 Robux**. Nada fuera de esa escala sin que Nina lo apruebe.
- Cada precio se crea en este juego como **Developer Product** (consumible o desbloqueo de una vez) o **Game Pass** (ventaja permanente), según la tabla. Los IDs reales se pegan en la configuración de la tienda al crearlos en Creator Hub; hasta entonces quedan como `0` y la tienda no cobra nada.
- La compra se procesa en servidor (`ProcessReceipt`), se guarda en DataStore y no se entrega dos veces. Si algo falla, no se cobra el desbloqueo y se anota para revisarlo.
- Lo comprado es de la cuenta del jugador en este juego. No se transfiere entre juegos salvo lo que diga la comunidad única.

## VIP — solo contactando con Nina

- **El VIP no se compra solo dentro del juego.** Quien quiera ser VIP contacta con Nina, Nina lo aprueba o no, y solo entonces su `UserId` entra en la lista VIP del servidor (`codigo/servidor/VIP.luau`).
- Quitar el VIP = quitar el `UserId` de esa lista. Sin discusiones dentro del juego: lo decide Nina.
- Ventajas VIP: acceso anticipado a lugares nuevos, objetos cosméticos VIP, sala privada de la comunidad y nombre destacado.
- El VIP no da ventaja para saltarse misiones principales ni para ganar combates contra otros: es acceso, cosmética y reconocimiento.

## Comunidad única de los 3 juegos

- **Una sola comunidad/grupo de Roblox para Marvel + Dune + Cómo entrenar a tu dragón.** Mismo grupo, anuncios de novedades y eventos en los 3 juegos, reglas claras y las mismas para todos.
- Los 3 juegos se enlazan con **portales/teletransportes** a las otras dos experiencias, visibles desde la zona principal de este juego (ver abajo dónde va cada portal).
- Ser VIP en la comunidad lo aprueba Nina igual que arriba; la lista VIP se revisa en los 3 juegos para que coincida.
- En la descripción de este juego y en su sala de comunidad se enlaza el grupo único, no grupos separados por juego.

## Checklist de implementación

1. Crear en Creator Hub los Developer Products / Game Passes de la tabla y pegar sus IDs en la configuración de la tienda de este juego.
2. Tienda en interfaz con icono, nombre, precio en Robux y qué desbloquea exactamente, sin letra pequeña engañosa.
3. Servidor: `ProcessReceipt`, guardado en DataStore, entrega idempotente y registro de compras.
4. Lista VIP en `codigo/servidor/VIP.luau`, solo editable por Nina; nombre destacado y sala privada comprobando esa lista en servidor.
5. Portales a los otros dos juegos con teletransporte entre experiencias y cartel claro de a dónde va cada uno.
6. Probar en modo normal: comprar, salir, volver a entrar y comprobar que el desbloqueo sigue; probar sin VIP y con VIP.
