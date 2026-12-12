# Roblox VR (Claude)

Lo técnico que necesita Claude para su papel.

- Revisar: validación en servidor de todo `RemoteEvent`, límites de NPC, que nada de pago dé ventaja.
- Revisar modelos de la tienda: sin scripts ocultos, `require` a IDs externos ni `getfenv`.
- Comprobar rendimiento Quest 3: `StreamingEnabled`, pocas luces con sombra, partes ancladas, sin bucles por frame que creen instancias.
- Siempre: manos VR, agarre físico, NPC < 30, guardado, misiones 10-15 por campaña, rendimiento Quest 3.
