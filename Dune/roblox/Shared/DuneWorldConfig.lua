-- Dune world layout. Copy this ModuleScript to ReplicatedStorage as DuneWorldConfig.
-- Mapa CUADRADO completo 2000x2000, agua en el centro.
local WorldConfig = {
	Version = "arrakis-square-v2",
	Bounds = { MinX = -1000, MaxX = 1000, MinZ = -1000, MaxZ = 1000, BaseY = 0 },
	ScaleMetersPerStud = 0.28,
	Regions = {
		ShieldWall = { Position = Vector3.new(0, 0, -905), Radius = 220 },
		Arrakeen = { Faction = "ATREIDES", Position = Vector3.new(-620, 0, -620), Radius = 260 },
		Carthag = { Faction = "HARKONNEN", Position = Vector3.new(620, 0, -620), Radius = 260 },
		SietchTabr = { Faction = "FREMEN", Position = Vector3.new(0, 0, 650), Radius = 260 },
		CentralWater = { Position = Vector3.new(0, 0, 0), Radius = 300 },
		SpiceFieldsWest = { Position = Vector3.new(-650, 0, 420), Radius = 240 },
		SpiceFieldsEast = { Position = Vector3.new(650, 0, 420), Radius = 240 },
	},
}
return WorldConfig
