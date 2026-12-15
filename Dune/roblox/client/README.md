# Interfaz Dune

## Instalación
Coloca `DuneInterface.client.lua` como `LocalScript` en `StarterPlayer/StarterPlayerScripts`. No requiere assets externos: construye una pantalla de título y selección inicial adaptable a pantalla completa.

## Estado y alcance
- Portada cinematográfica oscura, tipografía editorial, acento arena/óxido y CTA visible.
- Navegación portada → elección Atreides/Harkonnen/Fremen → volver. La selección queda como atributo `SelectedFaction` de la pantalla.
- No crea HUD ni mecánicas en esta entrega. El fondo 3D y emblemas reales se integrarán como assets cuando estén listos.
- Prioridad: completar la interfaz y el mapa antes de crear mundo y mecánicas, como indica el README raíz.

La UI se genera por código para evitar iconos temporales de baja calidad. La música no se referencia ni modifica.
