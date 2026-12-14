-- Sala pequena para probar manos y agarre antes de construir Arrakis.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Dune")
local Config = require(Shared:WaitForChild("Config"))

local SalaPruebas = {}

local function crearParte(nombre: string, tamano: Vector3, posicion: Vector3, color: Color3, material: Enum.Material, padre: Instance): Part
	local parte = Instance.new("Part")
	parte.Name = nombre
	parte.Size = tamano
	parte.Position = posicion
	parte.Color = color
	parte.Material = material
	parte.Anchored = true
	parte.TopSurface = Enum.SurfaceType.Smooth
	parte.BottomSurface = Enum.SurfaceType.Smooth
	parte.Parent = padre
	return parte
end

local function crearAgarrable(nombre: string, tamano: Vector3, posicion: Vector3, color: Color3, material: Enum.Material, padre: Instance): BasePart
	local parte = Instance.new("Part")
	parte.Name = nombre
	parte.Size = tamano
	parte.Position = posicion
	parte.Color = color
	parte.Material = material
	parte.Anchored = false
	parte.CanCollide = true
	parte.CastShadow = true
	parte:SetAttribute(Config.Servidor.EtiquetaAgarrable, true)
	parte.Parent = padre
	CollectionService:AddTag(parte, Config.Servidor.EtiquetaAgarrable)
	return parte
end

function SalaPruebas.build(centro: Vector3)
	local existente = workspace:FindFirstChild("SalaPruebas")
	if existente then
		existente:Destroy()
	end

	local sala = Instance.new("Folder")
	sala.Name = "SalaPruebas"
	sala.Parent = workspace

	crearParte("SueloArena", Vector3.new(60, 1, 60), centro + Vector3.new(0, -0.5, 0), Color3.fromRGB(168, 139, 92), Enum.Material.Sand, sala)
	crearParte("Mesa", Vector3.new(8, 0.35, 3), centro + Vector3.new(0, 1.2, -8), Color3.fromRGB(86, 84, 76), Enum.Material.Slate, sala)
	crearParte("Pataderecha", Vector3.new(0.35, 1.2, 0.35), centro + Vector3.new(3.4, 0.6, -8), Color3.fromRGB(86, 84, 76), Enum.Material.Slate, sala)
	crearParte("Pataizquierda", Vector3.new(0.35, 1.2, 0.35), centro + Vector3.new(-3.4, 0.6, -8), Color3.fromRGB(86, 84, 76), Enum.Material.Slate, sala)

	crearAgarrable("Crysknife", Vector3.new(0.12, 0.12, 1.8), centro + Vector3.new(-2.4, 1.8, -8), Color3.fromRGB(175, 175, 165), Enum.Material.Metal, sala)
	crearAgarrable("CantimploraDestiltraje", Vector3.new(0.8, 1.3, 0.8), centro + Vector3.new(-0.8, 1.8, -8), Color3.fromRGB(69, 51, 35), Enum.Material.SmoothPlastic, sala)

	local frasco = crearAgarrable("FrascoEspecia", Vector3.new(0.5, 0.9, 0.5), centro + Vector3.new(0.8, 1.9, -8), Color3.fromRGB(70, 34, 20), Enum.Material.Glass, sala)
	local tapa = Instance.new("Part")
	tapa.Name = "TapaderaEspecia"
	tapa.Size = Vector3.new(0.55, 0.12, 0.55)
	tapa.Position = centro + Vector3.new(0.8, 2.38, -8)
	tapa.Color = Color3.fromRGB(38, 38, 38)
	tapa.Material = Enum.Material.Metal
	tapa.Anchored = false
	tapa.Parent = sala
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = frasco
	weld.Part1 = tapa
	weld.Parent = tapa

	crearAgarrable("Martilleador", Vector3.new(0.18, 0.18, 2), centro + Vector3.new(2.4, 1.8, -8), Color3.fromRGB(105, 76, 48), Enum.Material.Wood, sala)

	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "SpawnPruebas"
	spawn.Size = Vector3.new(6, 1, 6)
	spawn.Position = centro + Vector3.new(0, 0.5, 8)
	spawn.Anchored = true
	spawn.Neutral = true
	spawn.Transparency = 0.35
	spawn.Parent = sala

	return sala
end

return SalaPruebas
