# Roblox — Dune

## Interfaz

Copia `StarterPlayerScripts/DuneInterface.client.lua` como LocalScript en `StarterPlayer/StarterPlayerScripts`. Incluye portada, selección de facción, HUD a pantalla completa, mapa 2D seleccionable, equipo, misiones, tienda, registro y ajustes.

## Mapa

`StudioScripts/BuildArrakisTerrain.lua` crea el terreno medio de Arrakis como operación única desde la Command Bar de Studio. `Shared/DuneWorldConfig.lua` contiene las dimensiones y ubicaciones que deben compartir el mapa y las bases. Lee `StudioScripts/README.md` antes de ejecutarlo.

El terreno aún debe ejecutarse y revisarse en Studio cuando el PC esté disponible. La fase posterior colocará las bases de Atreides/Harkonnen/Fremen y añadirá NPC, naves, cisterna interactuable y gusano.

## Scripts de iluminación

Copia `ServerScriptService/DuneLighting.server.lua` como Script en `ServerScriptService`. Ajusta la iluminación de Arrakis y el ciclo día/noche.
