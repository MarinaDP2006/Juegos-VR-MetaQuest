# Créditos — Tienda de creadores (Dune Experience VR)

Todos los modelos revisados y limpiados de scripts (`Script`, `LocalScript`, `ModuleScript`) antes de integrarse.

| Modelo | Autor | Enlace | Uso |
|---|---|---|---|
| Realistic Desert Sky Skybox Clouds Sunset Dark Day | Neonbla8945 | https://create.roblox.com/store/asset/85524104454962 | Cielo realista del desierto de Arrakis |
| Realistic Desert Mountain Hill Terrain Rock Mesh | Content Deleted - 158552482 | https://create.roblox.com/store/asset/104656816514476 | Montañas y mesetas rocosas de Arrakis |
| Palm Tree Realistic Tropical Island Coconut | Xz_StormChaserHMBolt | https://create.roblox.com/store/asset/107809162401505 | Palmeras sagradas de Arrakeen |
| KA-BAR Knife PBR Sketchfab | Claner_Head | https://create.roblox.com/store/asset/11211207824 | Malla PBR base para el Crysknife |
| Lantern | Bry10022 | https://create.roblox.com/store/asset/107374657005546 | Faroles realistas en interiores y Sietch Tabr |
| Very Realistic Character (Male) | winkytoot | https://create.roblox.com/store/asset/8436546393 | Base humana Rthro masculina para personajes de Dune |
| Summer R15 Package | Mario5697 | https://create.roblox.com/store/asset/4494062134 | Base humana R15 femenina para personajes de Dune |
| Soldier Rthro | zibrafoxy | https://create.roblox.com/store/asset/5095153540 | Base humana Rthro acorazada para oficiales y soldados |
| Civilian Transport Ship | MrElfy0007 | https://create.roblox.com/store/asset/7836129155 | Nave de transporte pesada en Arrakeen y Carthag |
| Unknown Vtol | MrElfy0007 | https://create.roblox.com/store/asset/10551768980 | Aeronave VTOL pilotable en Arrakis |
| Rapier | oltcheron | https://create.roblox.com/store/asset/9206690275 | Espada ceremonial de la Casa Atreides |
| Egypt pillar Strong White Decor Column Classic Set | OliverNinjaAce367620 | https://create.roblox.com/store/asset/94228000084146 | Columnas monumentales en Palacio de Arrakeen y Sietch Tabr |

## Archivos en el repo (ssets/modelos/)

Rojo carga esta carpeta en ServerStorage/Modelos. Exportados desde lugares-locales/Dune.rbxlx el 14-12-2026, **sin scripts** (ninguno traía) y sin referencias a piezas de fuera del modelo.
El número exacto de triángulos solo se ve en Studio; aquí va el peso aproximado (piezas, mallas, texturas PBR) para vigilar Quest 3.

| Archivo | Piezas | Mallas | Texturas PBR (SurfaceAppearance) | Luces | Tamaño | Peso para Quest |
|---|---|---|---|---|---|---|
| CieloDesiertoRealista.rbxmx | 0 | 0 | 0 | 0 | 9 KB | ligero (solo cielo) |
| MontanaDesiertoPBR.rbxmx | 1 | 1 | 1 | 0 | 34 KB | ligero (ya no se usa: montañas de terreno) |
| PalmeraRealistaPBR.rbxmx | 3 | 3 | 2 | 0 | 31 KB | ligero |
| CuchilloPBR.rbxmx | 1 | 1 | 1 | 0 | 26 KB | ligero |
| FarolPBR.rbxmx | 4 | 0 | 0 | 1 | 33 KB | ligero |
| PersonajeHombreRthro.rbxmx | 21 | 20 | 20 | 0 | 6,6 MB | **pesado**: 20 texturas PBR por personaje; limitar cuántos hay a la vez |
| NaveTransportePBR.rbxmx | 28 | 2 | 0 | 0 | 168 KB | medio |
| NaveVtolPBR.rbxmx | 3 | 1 | 0 | 0 | 37 KB | ligero |
| EspadaAtreidesPBR.rbxmx | 25 | 0 | 0 | 0 | 204 KB | ligero |
| ColumnasPiedraPBR.rbxmx | 76 | 0 | 0 | 0 | 292 KB | medio (76 piezas por juego de columnas) |
| PersonajeMujerR15.rbxmx | 17 | 14 | 0 | 0 | 267 KB | medio |
| SoldadoRthro.rbxmx | 44 | 36 | 2 | 2 | 764 KB | medio-pesado: quitar sus 2 luces si baja FPS |

Para añadir un modelo nuevo: insertarlo en Studio, borrar todo Script/LocalScript/ModuleScript, clic derecho > *Save to File…* como .rbxmx en ssets/modelos/ y añadir su fila arriba (nombre, autor, enlace).
