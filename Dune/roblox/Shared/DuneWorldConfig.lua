-- Dune world layout. Copy this ModuleScript to ReplicatedStorage as DuneWorldConfig.
-- World coordinates match the 2D map in DuneInterface.client.lua.
local WorldConfig = {
	Version = "arrakis-medium-v1",
	Bounds = {
		MinX = -900,
		MaxX = 900,
		MinZ = -750,
		MaxZ = 750,
		BaseY = -12,
	},
	ScaleMetersPerStud = 0.28,
	Regions = {
		ShieldWall = { Position = Vector3.new(0, 0, -680), Radius = 160 },
		Arrakeen = { Faction = "ATREIDES", Position = Vector3.new(-520, -12, -280), Facing = Vector3.new(1, 0, 0), Radius = 150 },
		Carthag = { Faction = "HARKONNEN", Position = Vector3.new(520, -12, -280), Facing = Vector3.new(-1, 0, 0), Radius = 160 },
		SietchTabr = { Faction = "FREMEN", Position = Vector3.new(0, -12, 450), Facing = Vector3.new(0, 0, -1), Radius = 145 },
		CentralCistern = { Position = Vector3.new(0, -18, 0), Radius = 58 },
		SpiceErg = { Position = Vector3.new(500, -12, 300), Radius = 190 },
	},
}

return WorldConfig
