# Roblox — Dune

## Interfaz

Copia `StarterPlayerScripts/DuneInterface.client.lua` como LocalScript en `StarterPlayer/StarterPlayerScripts`. Incluye portada, selección de facción, HUD a pantalla completa, mapa 2D seleccionable, equipo, misiones, tienda, registro y ajustes.

## Mapa

`StudioScripts/BuildArrakisTerrain.lua` crea el terreno medio de Arrakis como operación única desde la Command Bar de Studio. Tras revisar el mapa, `StudioScripts/PlaceArrakisBases.lua` posiciona las escenas de base que ya generó la IA. `Shared/DuneWorldConfig.lua` contiene las dimensiones y ubicaciones compartidas. Lee `StudioScripts/README.md` antes de ejecutarlos.

El terreno aún debe ejecutarse y revisarse en Studio cuando el PC esté disponible. La fase posterior colocará las bases de Atreides/Harkonnen/Fremen y añadirá NPC, naves, cisterna interactuable y gusano.

## Scripts de iluminación

Copia `ServerScriptService/DuneLighting.server.lua` como Script en `ServerScriptService`. Ajusta la iluminación de Arrakis y el ciclo día/noche.
