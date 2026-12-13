# Marvel Experience VR — Guia mascadita

## 1. Crear en Roblox Studio
1. Abre Roblox Studio > New > Baseplate.
2. Game Settings > Permissions: privado mientras pruebas.
3. Game Settings > Avatar: escala realista, sin avatar generico de cuadritos.
4. Lighting: Technology = Future. Atmosphere + Bloom + ColorCorrection suaves.
5. Workspace: StreamingEnabled activado para Quest.

## 2. Carpetas (donde va cada cosa)
- ServerScriptService/MarvelServer: src/server (mundo, guardado, NPC, tráfico, viajes)
- StarterPlayerScripts/MarvelClient: src/client (manos VR, agarre, TemPad, conducción)
- ReplicatedStorage/Marvel: src/shared (Config, héroes, guantes)
- Qué hace cada módulo: docs/CODIGO.md
- Workspace/Lugares: TVA, NuevaYork, Wakanda, Asgard
- ServerStorage/ModelosNPC, ModelosCoches, ModelosEdificios: modelos de la tienda de creadores revisados (sin scripts)
- ReplicatedStorage/Mallas: MeshParts con SurfaceAppearance PBR

## 3. Tienda de creadores
Busca modelos realistas, revisa que no traigan scripts desconocidos,
quita scripts sospechosos, deja solo mallas/materiales y anota autor en assets/tienda-creadores/CREDITOS.md.
Estilo buscado: Arcane / Marvel Rivals, mallas PBR, nada de avatar generico.

## 4. Probar en Quest 3
Publica privado, abre Roblox en las Quest 3, entra a tu experiencia.
Sin modo desarrollador, sin APK, sin tienda de Meta.

## 5. Orden de trabajo
1) Un lugar jugable. 2) Manos y agarre. 3) Un NPC. 4) Una mision.
5) Guardado. 6) Repetir lugar por lugar. No hacer los 3 juegos a la vez.
