-- Naves realistas y PILOTABLES de Dune: Ornitopteros (alas articuladas + vuelo libre), VTOL PBR, Transportes PBR y Cosechadora con interior.
local CollectionService = game:GetService("CollectionService")
local ServerStorage = game:GetService("ServerStorage")

local ArrakisNaves = {}

local OSCURO = Color3.fromRGB(36, 34, 36)
local PIEDRA = Color3.fromRGB(116, 102, 84)
local COBRE = Color3.fromRGB(148, 92, 52)
local METAL_ATREIDES = Color3.fromRGB(76, 86, 78)
local METAL_HARKONNEN = Color3.fromRGB(34, 32, 34)
local METAL_CARGUERO = Color3.fromRGB(118, 102, 80)
local CRISTAL = Color3.fromRGB(34, 52, 62)
local LUZ_CALIDA = Color3.fromRGB(255, 198, 124)
local LUZ_AZUL = Color3.fromRGB(92, 192, 255)
local LUZ_NARANJA = Color3.fromRGB(255, 136, 52)
local ESPECIA = Color3.fromRGB(234, 162, 54)

local function soldar(a: BasePart, b: BasePart)
	local w = Instance.new("WeldConstraint")
	w.Part0 = a
	w.Part1 = b
	w.Parent = b
end

local function crearParte(
	modelo: Instance,
	origen: CFrame,
	nombre: string,
	tamano: Vector3,
	offset: Vector3,
	color: Color3,
	material: Enum.Material,
	rotLocal: CFrame?,
	colision: boolean?,
	anclado: boolean?
): Part
	local cf = origen * CFrame.new(offset) * (rotLocal or CFrame.new())
	local p = Instance.new("Part")
	p.Name = nombre
	p.Size = tamano
	p.CFrame = cf
	p.Color = color
	p.Material = material
	p.Anchored = if anclado == nil then true else anclado
	p.CanCollide = if colision == nil then true else colision
	p.CastShadow = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = modelo
	return p
end

local function crearCuna(
	modelo: Instance,
	origen: CFrame,
	nombre: string,
	tamano: Vector3,
	offset: Vector3,
	color: Color3,
	material: Enum.Material,
	rotLocal: CFrame?,
	anclado: boolean?
): WedgePart
	local cf = origen * CFrame.new(offset) * (rotLocal or CFrame.new())
	local w = Instance.new("WedgePart")
	w.Name = nombre
	w.Size = tamano
	w.CFrame = cf
	w.Color = color
	w.Material = material
	w.Anchored = if anclado == nil then true else anclado
	w.CanCollide = true
	w.CastShadow = true
	w.TopSurface = Enum.SurfaceType.Smooth
	w.BottomSurface = Enum.SurfaceType.Smooth
	w.Parent = modelo
	return w
end

local function crearRampaLocal(
	modelo: Instance,
	origen: CFrame,
	nombre: string,
	inicioBajoLocal: Vector3,
	finAltoLocal: Vector3,
	ancho: number,
	color: Color3,
	material: Enum.Material
): WedgePart
	local inicioMundo = (origen * CFrame.new(inicioBajoLocal)).Position
	local finMundo = (origen * CFrame.new(finAltoLocal)).Position
	local delta = finMundo - inicioMundo
	local largoH = Vector3.new(delta.X, 0, delta.Z).Magnitude
	local altura = math.max(0.2, delta.Y)
	local centro = Vector3.new((inicioMundo.X + finMundo.X) / 2, inicioMundo.Y + altura / 2, (inicioMundo.Z + finMundo.Z) / 2)
	local dir = Vector3.new(delta.X, 0, delta.Z).Unit

	local w = Instance.new("WedgePart")
	w.Name = nombre
	w.Size = Vector3.new(ancho, altura, largoH)
	w.Color = color
	w.Material = material
	w.Anchored = true
	w.CanCollide = true
	w.TopSurface = Enum.SurfaceType.Smooth
	w.BottomSurface = Enum.SurfaceType.Smooth
	w.CFrame = CFrame.lookAt(centro, centro - dir)
	w.Parent = modelo
	return w
end

local function crearLuzLocal(modelo: Instance, origen: CFrame, nombre: string, offset: Vector3, color: Color3, brillo: number, rango: number)
	local tira = crearParte(modelo, origen, nombre, Vector3.new(1.6, 0.25, 0.5), offset, color, Enum.Material.Neon, nil, false, true)
	tira.CastShadow = false
	local luz = Instance.new("PointLight")
	luz.Color = color
	luz.Brightness = brillo
	luz.Range = rango
	luz.Parent = tira
end

-- 1) ORNITOPTERO PILOTABLE (vuelo libre por todo Arrakis + alas de libelula articuladas + consola de viaje rapido).
function ArrakisNaves.crearOrnitoptero(padre: Instance, nombre: string, centroBase: Vector3, orientacionY: number, origenId: string, faccionEstilo: string?): Model
	local modelo = Instance.new("Model")
	modelo.Name = nombre
	modelo.Parent = padre

	local origen = CFrame.new(centroBase) * CFrame.Angles(0, math.rad(orientacionY), 0)
	local colorCasco = if faccionEstilo == "Harkonnen"
		then METAL_HARKONNEN
		elseif faccionEstilo == "Fremen" then Color3.fromRGB(118, 96, 68)
		else METAL_ATREIDES

	-- Chasis principal (PrimaryPart para vuelo fluido)
	local chasis = crearParte(modelo, origen, "ChasisOrnitoptero", Vector3.new(4.4, 2.4, 10.2), Vector3.new(0, 2.8, 0), colorCasco, Enum.Material.Metal, nil, true, true)
	modelo.PrimaryPart = chasis

	local partes: { BasePart } = {}
	local function anadir(p: BasePart)
		p.Massless = true
		table.insert(partes, p)
		return p
	end

	-- Morro aerodinamico inclinado + cabina de cristal panoramica
	anadir(crearCuna(modelo, origen, "MorroSuperior", Vector3.new(4.0, 1.5, 4.8), Vector3.new(0, 3.6, -7.2), colorCasco, Enum.Material.Metal, nil, true))
	local cabina = anadir(crearParte(modelo, origen, "CabinaCristal", Vector3.new(3.8, 1.8, 4.4), Vector3.new(0, 3.2, -5.6), CRISTAL, Enum.Material.Glass, nil, false, true))
	cabina.Transparency = 0.35

	-- Cola alargada con estabilizadores inclinados
	anadir(crearParte(modelo, origen, "Cola", Vector3.new(1.3, 1.0, 10.0), Vector3.new(0, 3.1, 9.8), colorCasco:Lerp(OSCURO, 0.2), Enum.Material.Metal, nil, true, true))
	anadir(crearCuna(modelo, origen, "AletaColaIzq", Vector3.new(0.25, 1.8, 4.2), Vector3.new(-1.8, 3.8, 13.6), OSCURO, Enum.Material.Metal, CFrame.Angles(0, math.rad(-15), math.rad(28)), true))
	anadir(crearCuna(modelo, origen, "AletaColaDer", Vector3.new(0.25, 1.8, 4.2), Vector3.new(1.8, 3.8, 13.6), OSCURO, Enum.Material.Metal, CFrame.Angles(0, math.rad(15), math.rad(-28)), true))

	-- Patines de aterrizaje
	anadir(crearParte(modelo, origen, "PatinIzq", Vector3.new(0.42, 0.42, 9.4), Vector3.new(-2.6, 0.25, -0.4), OSCURO, Enum.Material.Metal, nil, true, true))
	anadir(crearParte(modelo, origen, "PatinDer", Vector3.new(0.42, 0.42, 9.4), Vector3.new(2.6, 0.25, -0.4), OSCURO, Enum.Material.Metal, nil, true, true))
	anadir(crearParte(modelo, origen, "SoporteIzq1", Vector3.new(0.32, 2.2, 0.35), Vector3.new(-2.2, 1.4, -2.2), OSCURO, Enum.Material.Metal, nil, false, true))
	anadir(crearParte(modelo, origen, "SoporteDer1", Vector3.new(0.32, 2.2, 0.35), Vector3.new(2.2, 1.4, -2.2), OSCURO, Enum.Material.Metal, nil, false, true))
	anadir(crearParte(modelo, origen, "SoporteIzq2", Vector3.new(0.32, 2.2, 0.35), Vector3.new(-2.2, 1.4, 2.2), OSCURO, Enum.Material.Metal, nil, false, true))
	anadir(crearParte(modelo, origen, "SoporteDer2", Vector3.new(0.32, 2.2, 0.35), Vector3.new(2.2, 1.4, 2.2), OSCURO, Enum.Material.Metal, nil, false, true))

	-- 4 alas de libelula articuladas (marcadas con atributo AlaOrnitoptero para aletear al volar)
	local alas = {
		{ "AlaDelIzq", Vector3.new(-8.2, 4.1, -1.2), CFrame.Angles(0, math.rad(12), math.rad(4)), -1 },
		{ "AlaDelDer", Vector3.new(8.2, 4.1, -1.2), CFrame.Angles(0, math.rad(-12), math.rad(-4)), 1 },
		{ "AlaTrasIzq", Vector3.new(-7.6, 4.0, 2.2), CFrame.Angles(0, math.rad(-10), math.rad(4)), -1 },
		{ "AlaTrasDer", Vector3.new(7.6, 4.0, 2.2), CFrame.Angles(0, math.rad(10), math.rad(-4)), 1 },
	}
	for _, ala in alas do
		local pAla = anadir(crearParte(modelo, origen, ala[1], Vector3.new(13.5, 0.16, 1.45), ala[2], Color3.fromRGB(58, 60, 58), Enum.Material.Metal, ala[3], false, true))
		pAla:SetAttribute("LadoAla", ala[4])
	end

	-- Asiento real de piloto (VehicleSeat) con prompt [F] Pilotar Ornitoptero
	local seat = Instance.new("VehicleSeat")
	seat.Name = "AsientoPiloto"
	seat.Size = Vector3.new(2.2, 0.5, 2.2)
	seat.CFrame = origen * CFrame.new(0, 2.55, -4.6)
	seat.Color = COBRE
	seat.Material = Enum.Material.Fabric
	seat.Anchored = true
	seat.CanCollide = false
	seat.HeadsUpDisplay = false
	seat.MaxSpeed = 0
	seat.Torque = 0
	seat.Parent = modelo
	anadir(seat)

	for _, p in partes do
		soldar(chasis, p)
	end

	local promptPilotar = Instance.new("ProximityPrompt")
	promptPilotar.Name = "PilotarNave"
	promptPilotar.ActionText = "Pilotar ornitoptero"
	promptPilotar.ObjectText = nombre .. " (WASD + Espacio/Q)"
	promptPilotar.KeyboardKeyCode = Enum.KeyCode.F
	promptPilotar.HoldDuration = 0
	promptPilotar.MaxActivationDistance = 14
	promptPilotar.RequiresLineOfSight = false
	promptPilotar.Parent = chasis

	modelo:SetAttribute("TipoNave", "Ornitoptero")
	modelo:SetAttribute("OrigenPista", origenId)
	modelo:SetAttribute("VelocidadNave", 95)
	modelo:SetAttribute("SpawnCFrame", chasis.CFrame)
	CollectionService:AddTag(modelo, "NavePilotable")

	return modelo
end

-- 2) NAVE VTOL PBR PILOTABLE (modelo realista de la Tienda de creadores + vuelo libre).
function ArrakisNaves.crearNaveVtolPBR(padre: Instance, nombre: string, centroBase: Vector3, orientacionY: number, origenId: string): Model?
	local modelos = ServerStorage:FindFirstChild("Modelos")
	local plantilla = modelos and modelos:FindFirstChild("NaveVtolPBR")
	if not (plantilla and plantilla:IsA("Model")) then
		return ArrakisNaves.crearOrnitoptero(padre, nombre, centroBase, orientacionY, origenId, "Atreides")
	end

	local clon = plantilla:Clone()
	clon.Name = nombre
	for _, d in clon:GetDescendants() do
		if d:IsA("LuaSourceContainer") then
			d:Destroy()
		end
	end

	pcall(function()
		clon:ScaleTo(0.24)
	end)

	local origen = CFrame.new(centroBase + Vector3.new(0, 4.5, 0)) * CFrame.Angles(0, math.rad(orientacionY), 0)
	clon:PivotTo(origen)
	clon.Parent = padre

	local chasis = crearParte(clon, origen, "ChasisVTOL", Vector3.new(5, 2, 10), Vector3.new(0, 0, 0), OSCURO, Enum.Material.Metal, nil, false, true)
	chasis.Transparency = 1
	clon.PrimaryPart = chasis

	local seat = Instance.new("VehicleSeat")
	seat.Name = "AsientoPiloto"
	seat.Size = Vector3.new(2.2, 0.5, 2.2)
	seat.CFrame = origen * CFrame.new(0, -1.2, -2)
	seat.Transparency = 1
	seat.Anchored = true
	seat.CanCollide = false
	seat.HeadsUpDisplay = false
	seat.MaxSpeed = 0
	seat.Torque = 0
	seat.Parent = clon

	for _, d in clon:GetDescendants() do
		if d:IsA("BasePart") and d ~= chasis then
			d.Anchored = true
			d.Massless = true
			soldar(chasis, d)
		end
	end

	local promptPilotar = Instance.new("ProximityPrompt")
	promptPilotar.Name = "PilotarNave"
	promptPilotar.ActionText = "Pilotar nave VTOL"
	promptPilotar.ObjectText = "Lanzadera VTOL (WASD + Espacio/Q)"
	promptPilotar.KeyboardKeyCode = Enum.KeyCode.F
	promptPilotar.HoldDuration = 0
	promptPilotar.MaxActivationDistance = 18
	promptPilotar.RequiresLineOfSight = false
	promptPilotar.Parent = chasis

	clon:SetAttribute("TipoNave", "VTOL")
	clon:SetAttribute("OrigenPista", origenId)
	clon:SetAttribute("VelocidadNave", 120)
	clon:SetAttribute("SpawnCFrame", chasis.CFrame)
	CollectionService:AddTag(clon, "NavePilotable")

	return clon
end

-- 3) FRAGATA / TRANSPORTE PESADO (usa modelo PBR si existe + fragata con rampa e interior caminable).
function ArrakisNaves.crearFragataTransporte(padre: Instance, nombre: string, centroBase: Vector3, orientacionY: number, estilo: string): Model
	local modelo = Instance.new("Model")
	modelo.Name = nombre
	modelo.Parent = padre

	local origen = CFrame.new(centroBase) * CFrame.Angles(0, math.rad(orientacionY), 0)

	local colorCasco = if estilo == "Harkonnen"
		then METAL_HARKONNEN
		elseif estilo == "Carguero" then METAL_CARGUERO
		else METAL_ATREIDES
	local colorLuz = if estilo == "Harkonnen" then LUZ_NARANJA else LUZ_AZUL

	-- Si tenemos la nave PBR de transporte en ServerStorage/Modelos, la colocamos como nave auxiliar en cubierta/flanco
	local modelos = ServerStorage:FindFirstChild("Modelos")
	local transPBR = modelos and modelos:FindFirstChild("NaveTransportePBR")
	if transPBR and transPBR:IsA("Model") and estilo ~= "Carguero" then
		local clon = transPBR:Clone()
		clon.Name = nombre .. "_CascoPBR"
		for _, d in clon:GetDescendants() do
			if d:IsA("LuaSourceContainer") then
				d:Destroy()
			elseif d:IsA("BasePart") then
				d.Anchored = true
				if estilo == "Harkonnen" then
					d.Color = METAL_HARKONNEN
				end
			end
		end
		pcall(function()
			clon:ScaleTo(0.14)
		end)
		clon:PivotTo(origen * CFrame.new(0, 7.5, 0))
		clon.Parent = modelo
		return modelo
	end

	-- Fragata con interior transitable (bodega + puente panoramico + rampa)
	for _, pos in { Vector3.new(-8.5, 1.3, -10), Vector3.new(8.5, 1.3, -10), Vector3.new(-8.5, 1.3, 10), Vector3.new(8.5, 1.3, 10) } do
		crearParte(modelo, origen, "TrenAterrizaje", Vector3.new(2.2, 2.6, 2.2), pos, OSCURO, Enum.Material.Metal)
	end

	crearParte(modelo, origen, "SueloBodega", Vector3.new(16, 0.6, 30), Vector3.new(0, 2.3, 0), OSCURO, Enum.Material.DiamondPlate)
	crearRampaLocal(modelo, origen, "RampaEmbarque", Vector3.new(0, 0, 24), Vector3.new(0, 2.6, 15), 8.4, PIEDRA, Enum.Material.DiamondPlate)

	crearParte(modelo, origen, "CascoIzq", Vector3.new(1.2, 9.0, 30), Vector3.new(-7.4, 7.1, 0), colorCasco, Enum.Material.Metal)
	crearParte(modelo, origen, "CascoDer", Vector3.new(1.2, 9.0, 30), Vector3.new(7.4, 7.1, 0), colorCasco, Enum.Material.Metal)
	crearParte(modelo, origen, "TechoCasco", Vector3.new(16.6, 1.0, 31), Vector3.new(0, 11.6, 0), colorCasco, Enum.Material.Metal)
	crearRampaLocal(modelo, origen, "FlancoIzq", Vector3.new(-10.8, 2.3, 0), Vector3.new(-7.4, 11.4, 0), 28, colorCasco, Enum.Material.Metal)
	crearRampaLocal(modelo, origen, "FlancoDer", Vector3.new(10.8, 2.3, 0), Vector3.new(7.4, 11.4, 0), 28, colorCasco, Enum.Material.Metal)

	crearParte(modelo, origen, "PopaIzq", Vector3.new(3.8, 9.0, 1.2), Vector3.new(-5.7, 7.1, 14.4), colorCasco, Enum.Material.Metal)
	crearParte(modelo, origen, "PopaDer", Vector3.new(3.8, 9.0, 1.2), Vector3.new(5.7, 7.1, 14.4), colorCasco, Enum.Material.Metal)
	crearParte(modelo, origen, "DintelCompuerta", Vector3.new(8.6, 1.8, 1.2), Vector3.new(0, 10.7, 14.4), COBRE, Enum.Material.Metal)

	crearParte(modelo, origen, "ProaBaja", Vector3.new(15.2, 3.2, 1.2), Vector3.new(0, 4.2, -14.4), colorCasco, Enum.Material.Metal)
	local ventanal = crearParte(modelo, origen, "VentanalPuente", Vector3.new(13.6, 4.4, 0.5), Vector3.new(0, 8.0, -14.4), CRISTAL, Enum.Material.Glass)
	ventanal.Transparency = 0.35
	crearParte(modelo, origen, "ProaAlta", Vector3.new(15.2, 1.4, 1.2), Vector3.new(0, 10.9, -14.4), colorCasco, Enum.Material.Metal)

	crearParte(modelo, origen, "ConsolaPuente", Vector3.new(8.2, 2.4, 2.2), Vector3.new(0, 3.8, -11.5), OSCURO, Enum.Material.Metal)
	crearParte(modelo, origen, "PantallaPuente", Vector3.new(6.8, 1.1, 0.25), Vector3.new(0, 5.2, -12.4), colorLuz, Enum.Material.Neon, nil, false)
	crearLuzLocal(modelo, origen, "LuzBodega", Vector3.new(0, 10.7, 4), LUZ_CALIDA, 1.6, 30)
	crearLuzLocal(modelo, origen, "LuzPuente", Vector3.new(0, 10.7, -10), colorLuz, 1.5, 26)

	return modelo
end

-- 4) COSECHADORA DE ESPECIA GIGANTE CON INTERIOR TRANSITABLE.
function ArrakisNaves.crearCosechadoraInterior(padre: Instance, nombre: string, centroBase: Vector3): Model
	local modelo = Instance.new("Model")
	modelo.Name = nombre
	modelo.Parent = padre

	local origen = CFrame.new(centroBase)
	crearParte(modelo, origen, "OrugaIzq", Vector3.new(4.8, 4.0, 30), Vector3.new(-11.2, 2.0, 0), OSCURO, Enum.Material.Metal)
	crearParte(modelo, origen, "OrugaDer", Vector3.new(4.8, 4.0, 30), Vector3.new(11.2, 2.0, 0), OSCURO, Enum.Material.Metal)
	crearParte(modelo, origen, "CubiertaInterior", Vector3.new(18, 0.6, 26), Vector3.new(0, 3.0, 0), OSCURO, Enum.Material.DiamondPlate)
	crearRampaLocal(modelo, origen, "RampaCosechadora", Vector3.new(0, 0, 22), Vector3.new(0, 3.3, 13), 8.0, PIEDRA, Enum.Material.DiamondPlate)

	crearParte(modelo, origen, "ParedIzq", Vector3.new(1.2, 8.4, 26), Vector3.new(-8.4, 7.5, 0), PIEDRA, Enum.Material.Metal)
	crearParte(modelo, origen, "ParedDer", Vector3.new(1.2, 8.4, 26), Vector3.new(8.4, 7.5, 0), PIEDRA, Enum.Material.Metal)
	crearParte(modelo, origen, "TechoCasco", Vector3.new(18.6, 1.0, 27), Vector3.new(0, 11.9, 0), PIEDRA, Enum.Material.Metal)
	crearParte(modelo, origen, "TraseraIzq", Vector3.new(5.0, 8.4, 1.2), Vector3.new(-6.4, 7.5, 12.4), PIEDRA, Enum.Material.Metal)
	crearParte(modelo, origen, "TraseraDer", Vector3.new(5.0, 8.4, 1.2), Vector3.new(6.4, 7.5, 12.4), PIEDRA, Enum.Material.Metal)

	crearParte(modelo, origen, "FrenteBajo", Vector3.new(17.6, 3.6, 1.2), Vector3.new(0, 5.0, -12.4), PIEDRA, Enum.Material.Metal)
	local cristal = crearParte(modelo, origen, "VentanalCosechadora", Vector3.new(14.8, 3.8, 0.5), Vector3.new(0, 8.6, -12.4), CRISTAL, Enum.Material.Glass)
	cristal.Transparency = 0.35
	crearParte(modelo, origen, "BocaSuccion", Vector3.new(15.2, 2.4, 4.6), Vector3.new(0, 1.4, -14.8), COBRE, Enum.Material.Metal)

	crearParte(modelo, origen, "TolvaMelange", Vector3.new(4.8, 6.4, 4.8), Vector3.new(-4.5, 6.5, 2), ESPECIA, Enum.Material.Neon)
	crearParte(modelo, origen, "PanelControlCosecha", Vector3.new(7.4, 2.2, 2.0), Vector3.new(0, 4.4, -9.2), OSCURO, Enum.Material.Metal)
	crearParte(modelo, origen, "RadarEspecia", Vector3.new(6.0, 0.9, 0.25), Vector3.new(0, 5.7, -10.0), LUZ_NARANJA, Enum.Material.Neon, nil, false)
	crearLuzLocal(modelo, origen, "LuzInteriorCosechadora", Vector3.new(0, 10.9, -2), LUZ_CALIDA, 1.7, 30)

	crearParte(modelo, origen, "Superestructura", Vector3.new(10.5, 4.4, 9.5), Vector3.new(0, 14.5, -3), Color3.fromRGB(71, 79, 79), Enum.Material.Metal)
	crearLuzLocal(modelo, origen, "BalizaCosechadora", Vector3.new(0, 17.2, -3), LUZ_NARANJA, 2.0, 44)

	return modelo
end

-- 5) CARRYALL AEREO SOBRE LOS CAMPOS DE ESPECIA.
function ArrakisNaves.crearCarryall(padre: Instance, nombre: string, centroBase: Vector3, orientacionY: number): Model
	local modelo = Instance.new("Model")
	modelo.Name = nombre
	modelo.Parent = padre

	local origen = CFrame.new(centroBase) * CFrame.Angles(0, math.rad(orientacionY), 0)
	crearParte(modelo, origen, "CuerpoCarryall", Vector3.new(9.5, 5.0, 24), Vector3.new(0, 22, 0), METAL_CARGUERO, Enum.Material.Metal)
	crearParte(modelo, origen, "AlaIzqCarryall", Vector3.new(28, 1.2, 9.0), Vector3.new(-17, 23, -1), Color3.fromRGB(96, 86, 72), Enum.Material.Metal, CFrame.Angles(0, 0, math.rad(-5)))
	crearParte(modelo, origen, "AlaDerCarryall", Vector3.new(28, 1.2, 9.0), Vector3.new(17, 23, -1), Color3.fromRGB(96, 86, 72), Enum.Material.Metal, CFrame.Angles(0, 0, math.rad(5)))
	crearParte(modelo, origen, "GarraIzq", Vector3.new(1.5, 6.0, 2.2), Vector3.new(-5.0, 17.0, 0), OSCURO, Enum.Material.Metal)
	crearParte(modelo, origen, "GarraDer", Vector3.new(1.5, 6.0, 2.2), Vector3.new(5.0, 17.0, 0), OSCURO, Enum.Material.Metal)
	crearLuzLocal(modelo, origen, "FocoCarryall", Vector3.new(0, 19.2, -6), LUZ_CALIDA, 1.8, 52)

	return modelo
end

return ArrakisNaves
