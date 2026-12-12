# Dune Experience VR — Guia mascadita

## 1. Crear en Roblox Studio
1. Abre Roblox Studio > New > Baseplate.
2. Game Settings > Permissions: privado mientras pruebas.
3. Game Settings > Avatar: escala realista, sin avatar generico de cuadritos.
4. Lighting: Technology = Future. Atmosphere + Bloom + ColorCorrection suaves.
5. Workspace: StreamingEnabled activado para Quest.

## 2. Carpetas (donde va cada cosa)
- ServerScriptService: src/server (guardado, NPC, misiones)
- StarterPlayerScripts: src/client (manos VR, agarre, movimiento)
- ReplicatedStorage: src/shared (Config, datos de misiones)
- Workspace/Lugares: Arrakeen, SietchTabr, Canyones, MarDeDunas, CamposEspecia, InstalacionesHarkonnen, Refugios, ZonaAterrizaje
- ServerStorage/Modelos: modelos de la tienda de creadores revisados
- ReplicatedStorage/Mallas: MeshParts con SurfaceAppearance PBR

## 3. Tienda de creadores
Busca modelos realistas, revisa que no traigan scripts desconocidos,
quita scripts sospechosos, deja solo mallas/materiales y anota autor en assets/tienda-creadores/CREDITOS.md.
Estilo buscado: First Hand, robots vestidos de personaje, desierto cinematografico.

## 4. Probar en Quest 3
Publica privado, abre Roblox en las Quest 3, entra a tu experiencia.
Sin modo desarrollador, sin APK, sin tienda de Meta.

## 5. Orden de trabajo
1) Un lugar jugable. 2) Manos y agarre. 3) Un NPC. 4) Una mision.
5) Guardado. 6) Repetir lugar por lugar. No hacer los 3 juegos a la vez.
