# Roblox — Dune

## Clonar y trabajar
Clona el repositorio `MarinaDP2006/Juegos-VR-Roblox` y trabaja en la rama `main`. La carpeta de este juego es `Dune/`.

## Interfaz completa en código
Copia `StarterPlayerScripts/DuneInterface.client.lua` como LocalScript en `StarterPlayer/StarterPlayerScripts` (la copia de `client/` es idéntica, de respaldo). Incluye:
- Portada cinematográfica DUNE / ARRAKIS.
- Selección de facción Atreides / Harkonnen / Fremen con colores, base, ventajas y guía propia. Los emblemas 3D son opcionales: si existe `ReplicatedStorage/FactionEmblems/<FACCION>` se muestran; si no, la interfaz funciona igual.
- HUD con facción, ubicación en tiempo real según la zona, reloj con fase del día (desde `Lighting.ClockTime`), vida enlazada al Humanoid, escudo y stillsuit.
- Mapa completo de Arrakis: Muralla Escudo, Arrakeen, Carthag, Sietch Tabr, reserva central, zona de aterrizaje, refugio del desierto, campos de especia y Erg, con rutas, leyenda, fichas de cada zona y marcador del jugador en tiempo real orientado según la cámara.
- Equipo, las 10 misiones en orden de la facción elegida, tienda (10/25/50/100 Robux; faltan los IDs reales de producto), registro y ajustes de música/efectos/sensibilidad/subtítulos/reducir sacudidas.
- Pausa con Escape, mapa con M, controles de combate y naves.

## Mapa / mundo en Studio
1. `StudioScripts/BuildArrakisTerrain.lua`: pega todo su contenido en View → Command Bar de Roblox Studio (modo Edit) y ejecútalo una vez. Crea el terreno 1800 × 1500 studs con dunas, Muralla Escudo y cisterna central. Guarda con Ctrl+S y revisa desde arriba.
2. `StudioScripts/ApplyArrakisMaterials.lua`: aplica materiales de arena y roca si están disponibles.
3. `StudioScripts/PlaceArrakisBases.lua`: coloca las bases ya generadas en Arrakeen, Carthag y Sietch Tabr y el refugio central. Revisa apoyos y accesos.
4. `Shared/DuneWorldConfig.lua`: ModuleScript para `ReplicatedStorage` como `DuneWorldConfig`, con dimensiones y coordenadas que coinciden con el mapa 2D.
5. `ServerScriptService/DuneLighting.server.lua`: Script en `ServerScriptService` para luz y ciclo día/noche.

Lee `StudioScripts/README.md` y `StudioScripts/WorldAssetManifest.md` antes de ejecutarlos.

## Pendiente de verificar en Play
El código está completo para interfaz y mapa, pero aún debe probarse en Roblox Studio (normal y VR Quest 3): ejecución del terreno, colocación de bases, NPC, ornithopters, gusano, música subida a Roblox e IDs de productos de la tienda. Nada de eso se da por verificado hasta verlo en Play.

## Rojo (plugin de Roblox Studio)
Desde la carpeta `Dune/` del repo clonado, ejecuta `rojo serve` y en Roblox Studio abre el plugin de Rojo y pulsa Connect. El archivo `Dune/default.project.json` sincroniza automáticamente:
- `roblox/StarterPlayerScripts/` → `StarterPlayer/StarterPlayerScripts` (interfaz)
- `roblox/ServerScriptService/` → `ServerScriptService` (iluminación)
- `roblox/Shared/DuneWorldConfig.lua` → `ReplicatedStorage/DuneWorldConfig`

Los scripts de `roblox/StudioScripts/` no se sincronizan: son de un solo uso en la Command Bar para construir terreno, materiales y bases.

## Limpieza y población (una sola ejecución en Studio)
`StudioScripts/CleanAndPopulateArrakis.lua`: pega todo su contenido en View → Command Bar (modo Edit) y ejecútalo una vez. Retira objetos provisionales, crea falda de arena, anillo de rocas y muros invisibles en los bordes, puebla las bases con 10 NPC + Paul Atreides, Feyd-Rautha y Stilgar, y añade cajas, barriles de agua y lámparas. Guarda con Ctrl+S. `ServerScriptService/DuneNPC.server.lua` (sincronizado por Rojo) hace que los NPC deambulen cerca de su puesto en Play.
