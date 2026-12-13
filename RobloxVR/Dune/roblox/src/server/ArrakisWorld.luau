-- Construye Arrakis lugar por lugar con colisiones limpias, recorridos caminables y ambiente cinematografico.
-- Los hitos son una base jugable en Luau; se sustituiran o completaran con MeshParts PBR revisados al aprobar modelos.
local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Terrain = workspace.Terrain

local Shared = ReplicatedStorage:WaitForChild("Dune")
local Config = require(Shared:WaitForChild("Config"))

local ArrakisWorld = {}

-- Puntos seguros de referencia (usados por NPC, misiones, ornitopteros y viajes).
ArrakisWorld.PUNTOS = {}
ArrakisWorld.DESTINOS_ORNITOPTERO = {}

local PIEDRA = Color3.fromRGB(105, 94, 78)
local PIEDRA_CLARA = Color3.fromRGB(157, 145, 122)
local PIEDRA_OSCURA = Color3.fromRGB(76, 68, 58)
local COBRE = Color3.fromRGB(134, 83, 49)
local OSCURO = Color3.fromRGB(45, 43, 40)
local METAL_CLARO = Color3.fromRGB(118, 124, 120)
local ATREIDES_VERDE = Color3.fromRGB(68, 98, 78)
local ESPECIA = Color3.fromRGB(224, 154, 54)
local AGUA = Color3.fromRGB(59, 118, 134)
local LUZ_CALIDA = Color3.fromRGB(255, 198, 124)
local TELA_REFUGIO = Color3.fromRGB(112, 86, 61)

local function nuevaForma(
	nombre: string,
	tamano: Vector3,
	posicion: Vector3,
	color: Color3,
	material: Enum.Material,
	forma: Enum.PartType,
	padre: Instance,
	rotacion: CFrame?,
	colision: boolean?
): Part
	local pieza = Instance.new("Part")
	pieza.Name = nombre
	pieza.Size = tamano
	pieza.Color = color
	pieza.Material = material
	pieza.Shape = forma
	pieza.Anchored = true
	local puedeColisionar = if colision == nil then true else colision
	pieza.CanCollide = puedeColisionar
	pieza.CanQuery = true
	pieza.CanTouch = puedeColisionar
	pieza.CastShadow = true
	pieza.TopSurface = Enum.SurfaceType.Smooth
	pieza.BottomSurface = Enum.SurfaceType.Smooth
	pieza.CFrame = CFrame.new(posicion) * (rotacion or CFrame.new())
	pieza.Parent = padre
	return pieza
end

local function crearCilindroVertical(
	nombre: string,
	base: Vector3,
	altura: number,
	diametro: number,
	color: Color3,
	material: Enum.Material,
	padre: Instance
): Part
	local centroAlzado = base + Vector3.new(0, altura / 2, 0)
	return nuevaForma(
		nombre,
		Vector3.new(altura, diametro, diametro),
		centroAlzado,
		color,
		material,
		Enum.PartType.Cylinder,
		padre,
		CFrame.Angles(0, 0, math.rad(90))
	)
end

local function crearTorre(padre: Instance, nombre: string, base: Vector3, altura: number, diametro: number, color: Color3, material: Enum.Material)
	crearCilindroVertical(nombre, base, altura, diametro, color, material, padre)
	nuevaForma(
		nombre .. "Cupula",
		Vector3.new(diametro * 0.96, diametro * 0.68, diametro * 0.96),
		base + Vector3.new(0, altura + diametro * 0.12, 0),
		color:Lerp(Color3.new(1, 1, 1), 0.1),
		material,
		Enum.PartType.Ball,
		padre
	)
end

local function crearRampa(
	padre: Instance,
	nombre: string,
	inicioBajo: Vector3,
	finAlto: Vector3,
	ancho: number,
	color: Color3,
	material: Enum.Material
): WedgePart
	local delta = finAlto - inicioBajo
	local largoHorizontal = Vector3.new(delta.X, 0, delta.Z).Magnitude
	local altura = math.max(0.2, delta.Y)
	local centro = Vector3.new((inicioBajo.X + finAlto.X) / 2, inicioBajo.Y + altura / 2, (inicioBajo.Z + finAlto.Z) / 2)
	local direccion = Vector3.new(delta.X, 0, delta.Z).Unit

	local rampa = Instance.new("WedgePart")
	rampa.Name = nombre
	rampa.Size = Vector3.new(ancho, altura, largoHorizontal)
	rampa.Color = color
	rampa.Material = material
	rampa.Anchored = true
	rampa.CanCollide = true
	rampa.TopSurface = Enum.SurfaceType.Smooth
	rampa.BottomSurface = Enum.SurfaceType.Smooth
	-- En Roblox, WedgePart sube desde -Z (bajo) hacia +Z (alto), asi que -Z apunta hacia inicioBajo.
	rampa.CFrame = CFrame.lookAt(centro, centro - direccion)
	rampa.Parent = padre
	return rampa
end

local function crearLuzCalida(padre: Instance, nombre: string, posicion: Vector3, brillo: number?, rango: number?)
	local farol = nuevaForma(nombre, Vector3.new(0.6, 0.9, 0.6), posicion, LUZ_CALIDA, Enum.Material.Neon, Enum.PartType.Block, padre, nil, false)
	farol.CastShadow = false
	local luz = Instance.new("PointLight")
	luz.Color = LUZ_CALIDA
	luz.Brightness = brillo or 1.4
	luz.Range = rango or 26
	luz.Parent = farol
end

local function zona(carpeta: Instance, nombre: string): Folder
	local grupo = Instance.new("Folder")
	grupo.Name = nombre
	grupo.Parent = carpeta
	return grupo
end

-- Crea un objeto fisico agarrable con etiqueta Agarrable (compatible con ManosRobot y AgarreServidor).
local function crearObjetoAgarrable(
	padre: Instance,
	tipoObjeto: string,
	posicion: Vector3,
	tamano: Vector3,
	color: Color3,
	material: Enum.Material,
	forma: Enum.PartType?
): Part
	local parte = Instance.new("Part")
	parte.Name = tipoObjeto
	parte.Size = tamano
	parte.Position = posicion
	parte.Color = color
	parte.Material = material
	parte.Shape = forma or Enum.PartType.Block
	parte.Anchored = false
	parte.CanCollide = true
	parte.CastShadow = true
	parte.TopSurface = Enum.SurfaceType.Smooth
	parte.BottomSurface = Enum.SurfaceType.Smooth
	parte:SetAttribute("Agarrable", true)
	parte:SetAttribute("TipoObjeto", tipoObjeto)
	parte.Parent = padre
	CollectionService:AddTag(parte, Config.Servidor.EtiquetaAgarrable)
	return parte
end

-- Coloca una mesa de suministros de Dune con objetos agarrables para probar en Arrakis.
local function crearMesaSuministros(padre: Instance, nombre: string, base: Vector3, objetos: { string })
	local mesa = Instance.new("Model")
	mesa.Name = nombre
	mesa.Parent = padre

	nuevaForma("Tablero", Vector3.new(7.4, 0.35, 2.8), base + Vector3.new(0, 2.5, 0), PIEDRA_OSCURA, Enum.Material.Slate, Enum.PartType.Block, mesa)
	nuevaForma("PataIzq", Vector3.new(0.45, 2.35, 2.2), base + Vector3.new(-3.1, 1.175, 0), PIEDRA_OSCURA, Enum.Material.Slate, Enum.PartType.Block, mesa)
	nuevaForma("PataDer", Vector3.new(0.45, 2.35, 2.2), base + Vector3.new(3.1, 1.175, 0), PIEDRA_OSCURA, Enum.Material.Slate, Enum.PartType.Block, mesa)

	local total = #objetos
	for idx, tipo in objetos do
		local x = ((idx - (total + 1) / 2) * 1.7)
		local posBase = base + Vector3.new(x, 3.35, 0)
		if tipo == "Crysknife" then
			crearObjetoAgarrable(mesa, "Crysknife", posBase, Vector3.new(0.14, 0.12, 1.75), Color3.fromRGB(218, 214, 198), Enum.Material.SmoothPlastic)
		elseif tipo == "CantimploraDestiltraje" then
			crearObjetoAgarrable(mesa, "CantimploraDestiltraje", posBase + Vector3.new(0, 0.25, 0), Vector3.new(0.75, 1.2, 0.75), Color3.fromRGB(72, 54, 38), Enum.Material.SmoothPlastic)
		elseif tipo == "FrascoEspecia" then
			local frasco = crearObjetoAgarrable(mesa, "FrascoEspecia", posBase + Vector3.new(0, 0.15, 0), Vector3.new(0.55, 0.95, 0.55), Color3.fromRGB(168, 94, 38), Enum.Material.Glass)
			local tapa = Instance.new("Part")
			tapa.Name = "TapaderaEspecia"
			tapa.Size = Vector3.new(0.6, 0.14, 0.6)
			tapa.Position = frasco.Position + Vector3.new(0, 0.52, 0)
			tapa.Color = OSCURO
			tapa.Material = Enum.Material.Metal
			tapa.Anchored = false
			tapa.CanCollide = false
			tapa.Parent = mesa
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = frasco
			weld.Part1 = tapa
			weld.Parent = tapa
		elseif tipo == "Martilleador" then
			local martilleador = crearObjetoAgarrable(mesa, "Martilleador", posBase + Vector3.new(0, 0.2, 0), Vector3.new(0.24, 1.9, 0.24), Color3.fromRGB(108, 76, 46), Enum.Material.Wood)
			martilleador:SetAttribute("EsMartilleador", true)
			local prompt = Instance.new("ProximityPrompt")
			prompt.Name = "ActivarMartilleador"
			prompt.ActionText = "Activar martilleador"
			prompt.ObjectText = "Martilleador"
			prompt.KeyboardKeyCode = Enum.KeyCode.F
			prompt.HoldDuration = 0.4
			prompt.MaxActivationDistance = 10
			prompt.Parent = martilleador
		end
	end
end

-- Ornitoptero estilizado con panel de viaje rapido entre pistas descubiertas.
local function crearOrnitoptero(padre: Instance, nombre: string, centroBase: Vector3, orientacionY: number, origenId: string)
	local modelo = Instance.new("Model")
	modelo.Name = nombre
	modelo.Parent = padre

	local rot = CFrame.Angles(0, math.rad(orientacionY), 0)
	local origen = CFrame.new(centroBase) * rot

	local function piezaLocal(n: string, tam: Vector3, offset: Vector3, col: Color3, mat: Enum.Material, rotLocal: CFrame?): Part
		local cf = origen * CFrame.new(offset) * (rotLocal or CFrame.new())
		return nuevaForma(n, tam, cf.Position, col, mat, Enum.PartType.Block, modelo, cf.Rotation)
	end

	piezaLocal("Fuselaje", Vector3.new(4.2, 2.8, 10.5), Vector3.new(0, 2.8, 0), Color3.fromRGB(84, 88, 84), Enum.Material.Metal)
	local cabina = piezaLocal("Cabina", Vector3.new(3.6, 2.1, 4.4), Vector3.new(0, 3.0, -5.6), Color3.fromRGB(36, 48, 54), Enum.Material.Glass)
	cabina.Transparency = 0.25
	piezaLocal("Cola", Vector3.new(1.2, 1.0, 9.0), Vector3.new(0, 3.2, 9.2), Color3.fromRGB(72, 75, 72), Enum.Material.Metal)
	piezaLocal("EstabilizadorCola", Vector3.new(4.6, 0.25, 1.4), Vector3.new(0, 3.6, 13.0), OSCURO, Enum.Material.Metal)

	-- Patines de aterrizaje
	piezaLocal("PatinIzq", Vector3.new(0.45, 0.45, 8.8), Vector3.new(-2.4, 0.25, -0.4), OSCURO, Enum.Material.Metal)
	piezaLocal("PatinDer", Vector3.new(0.45, 0.45, 8.8), Vector3.new(2.4, 0.25, -0.4), OSCURO, Enum.Material.Metal)
	piezaLocal("SoporteIzq", Vector3.new(0.35, 1.7, 0.4), Vector3.new(-2.1, 1.2, -1.6), OSCURO, Enum.Material.Metal)
	piezaLocal("SoporteDer", Vector3.new(0.35, 1.7, 0.4), Vector3.new(2.1, 1.2, -1.6), OSCURO, Enum.Material.Metal)

	-- 4 alas de libelula plegadas ligeramente hacia atras
	local alas = {
		{ "AlaDelIzq", Vector3.new(-7.4, 3.8, -1.0), CFrame.Angles(0, math.rad(12), math.rad(6)) },
		{ "AlaDelDer", Vector3.new(7.4, 3.8, -1.0), CFrame.Angles(0, math.rad(-12), math.rad(-6)) },
		{ "AlaTrasIzq", Vector3.new(-6.8, 3.7, 2.2), CFrame.Angles(0, math.rad(-10), math.rad(4)) },
		{ "AlaTrasDer", Vector3.new(6.8, 3.7, 2.2), CFrame.Angles(0, math.rad(10), math.rad(-4)) },
	}
	for _, ala in alas do
		piezaLocal(ala[1], Vector3.new(11.5, 0.18, 1.35), ala[2], Color3.fromRGB(64, 66, 62), Enum.Material.Metal, ala[3])
	end

	-- Consola lateral de vuelo
	local consola = piezaLocal("ConsolaVuelo", Vector3.new(1.2, 3.2, 1.2), Vector3.new(-4.8, 1.6, -2.5), COBRE, Enum.Material.Metal)
	consola:SetAttribute("OrigenOrnitoptero", origenId)
	CollectionService:AddTag(consola, "ConsolaOrnitoptero")

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "VolarOrnitoptero"
	prompt.ActionText = "Viajar en ornitoptero"
	prompt.ObjectText = "Ornitoptero (" .. origenId .. ")"
	prompt.KeyboardKeyCode = Enum.KeyCode.F
	prompt.HoldDuration = 0.25
	prompt.MaxActivationDistance = 12
	prompt.Parent = consola
end

-- Calcula la altura real del terreno en (x, z) usando Raycast para no enterrar cristales ni hitos.
local function alturaTerrenoEn(x: number, z: number): number
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { Terrain }
	local resultado = workspace:Raycast(Vector3.new(x, 120, z), Vector3.new(0, -160, 0), params)
	if resultado then
		return resultado.Position.Y
	end
	return 0
end

-- 1) Arrakeen: plaza abierta sin torre bloqueando el spawn, palacio, puerto con rampa y bases Atreides/Harkonnen.
local function construirArrakeen(carpeta: Instance, centro: Vector3)
	local grupo = zona(carpeta, "Arrakeen")

	-- Plaza principal transitable (escalon minimo de 0.3 studs)
	nuevaForma("PlazaArrakeen", Vector3.new(58, 0.4, 58), centro + Vector3.new(0, 0.2, 0), PIEDRA_CLARA, Enum.Material.Sandstone, Enum.PartType.Block, grupo)

	-- Torres perimetrales de piedra (todas fuera del radio central de 28 studs para no bloquear el paso)
	local torres = {
		{ -36, -26, 20, 12 }, { -34, 14, 24, 14 }, { 32, -28, 22, 13 },
		{ 34, 18, 19, 12 }, { -16, 36, 17, 11 }, { 16, 36, 18, 11 },
		{ -46, -4, 15, 10 }, { 46, 2, 16, 10 },
	}
	for i, dato in torres do
		local punto = centro + Vector3.new(dato[1], 0, dato[2])
		crearTorre(grupo, "TorrePiedra" .. i, punto, dato[3], dato[4], PIEDRA_CLARA, Enum.Material.Sandstone)
	end

	-- Palacio de Arrakeen al norte de la plaza con portico transitable
	local palacio = centro + Vector3.new(0, 0, -48)
	crearTorre(grupo, "PalacioCentral", palacio, 34, 24, PIEDRA_CLARA, Enum.Material.Sandstone)
	crearTorre(grupo, "AlaPalacioIzquierda", palacio + Vector3.new(-21, 0, 8), 22, 15, PIEDRA, Enum.Material.Sandstone)
	crearTorre(grupo, "AlaPalacioDerecha", palacio + Vector3.new(21, 0, 8), 24, 16, PIEDRA, Enum.Material.Sandstone)
	nuevaForma("PorticoIzq", Vector3.new(3, 12, 6), palacio + Vector3.new(-7, 6, 15), PIEDRA, Enum.Material.Sandstone, Enum.PartType.Block, grupo)
	nuevaForma("PorticoDer", Vector3.new(3, 12, 6), palacio + Vector3.new(7, 6, 15), PIEDRA, Enum.Material.Sandstone, Enum.PartType.Block, grupo)
	nuevaForma("DintelPalacio", Vector3.new(18, 3, 6.5), palacio + Vector3.new(0, 13, 15), PIEDRA_CLARA, Enum.Material.Sandstone, Enum.PartType.Block, grupo)
	crearLuzCalida(grupo, "AntorchaPalacioIzq", palacio + Vector3.new(-9.5, 4.5, 18.5), 1.6, 30)
	crearLuzCalida(grupo, "AntorchaPalacioDer", palacio + Vector3.new(9.5, 4.5, 18.5), 1.6, 30)

	-- Puerto espacial al este con rampa caminable y ornitoptero
	local puerto = centro + Vector3.new(70, 0, -16)
	nuevaForma(
		"PlataformaPuertoEspacial",
		Vector3.new(2.4, 72, 72),
		puerto + Vector3.new(0, 1.2, 0),
		PIEDRA,
		Enum.Material.Slate,
		Enum.PartType.Cylinder,
		grupo,
		CFrame.Angles(0, 0, math.rad(90))
	)
	crearRampa(grupo, "RampaPuertoEspacial", puerto + Vector3.new(-44, 0, 0), puerto + Vector3.new(-35, 2.4, 0), 10, PIEDRA_CLARA, Enum.Material.Sandstone)
	crearTorre(grupo, "TorreControlPuerto", puerto + Vector3.new(0, 0, 38), 16, 10, PIEDRA_CLARA, Enum.Material.Sandstone)
	crearOrnitoptero(grupo, "OrnitopteroArrakeen", puerto + Vector3.new(6, 2.4, -4), -120, "Arrakeen")

	-- Base Atreides y Base Harkonnen en flancos opuestos de Arrakeen
	local baseAtreides = centro + Vector3.new(-54, 0, 38)
	crearTorre(grupo, "BaseAtreides", baseAtreides, 13, 18, METAL_CLARO, Enum.Material.Metal)
	nuevaForma("EstandarteAtreides", Vector3.new(0.4, 8, 3.2), baseAtreides + Vector3.new(9.5, 5, -2), ATREIDES_VERDE, Enum.Material.Fabric, Enum.PartType.Block, grupo)

	local baseHarkonnen = centro + Vector3.new(52, 0, 38)
	crearTorre(grupo, "BaseHarkonnen", baseHarkonnen, 14, 19, OSCURO, Enum.Material.Metal)
	nuevaForma("EstandarteHarkonnen", Vector3.new(0.4, 8, 3.2), baseHarkonnen + Vector3.new(-9.8, 5, -2), Color3.fromRGB(30, 28, 28), Enum.Material.Fabric, Enum.PartType.Block, grupo)

	-- Mesa de suministros agarrables junto a la plaza
	crearMesaSuministros(grupo, "MesaSuministrosArrakeen", centro + Vector3.new(-11, 0.4, 4), {
		"Crysknife",
		"CantimploraDestiltraje",
		"FrascoEspecia",
		"Martilleador",
	})

	-- Punto de aparicion completamente despejado mirando hacia el Palacio
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "SpawnArrakeen"
	spawn.Size = Vector3.new(8, 0.6, 8)
	spawn.CFrame = CFrame.lookAt(centro + Vector3.new(0, 0.7, 14), palacio + Vector3.new(0, 0.7, 0))
	spawn.Transparency = 1
	spawn.Anchored = true
	spawn.CanCollide = false
	spawn.Neutral = true
	spawn.Parent = grupo

	ArrakisWorld.PUNTOS.Arrakeen = CFrame.lookAt(centro + Vector3.new(0, 3.5, 14), palacio + Vector3.new(0, 3.5, 0))
	ArrakisWorld.DESTINOS_ORNITOPTERO.Arrakeen = CFrame.lookAt(puerto + Vector3.new(-16, 5.5, 0), puerto + Vector3.new(6, 5.5, -4))
end

-- 2) Sietch Tabr: montana rocosa con entrada abierta, pasillo transitable, sala comun y depositos de agua visibles.
local function construirSietch(carpeta: Instance, centro: Vector3)
	local grupo = zona(carpeta, "SietchTabr")

	-- Macizo rocoso principal
	Terrain:FillBall(centro + Vector3.new(0, 15, 0), 42, Enum.Material.Rock)

	-- Tunel de entrada abierto desde Z = -48 (fuera de la roca) hasta la sala comun
	for z = -48, -12, 6 do
		Terrain:FillBall(centro + Vector3.new(0, 8, z), 9.5, Enum.Material.Air)
	end

	-- Caverna amplia para la sala comun y los depositos de agua
	local caverna = {
		{ 0, 10, -2, 15 },
		{ -10, 9, 4, 14 },
		{ 10, 9, 4, 14 },
		{ 0, 10, 11, 15 },
		{ 11, 8, -2, 11 },
	}
	for _, c in caverna do
		Terrain:FillBall(centro + Vector3.new(c[1], c[2], c[3]), c[4], Enum.Material.Air)
	end

	-- Suelo nivelado de piedra desde la entrada hasta el fondo de la sala comun
	nuevaForma("SueloPasilloSietch", Vector3.new(16, 0.5, 36), centro + Vector3.new(0, 0.25, -26), PIEDRA_OSCURA, Enum.Material.Rock, Enum.PartType.Block, grupo)
	nuevaForma("SueloSalaComun", Vector3.new(38, 0.5, 30), centro + Vector3.new(0, 0.25, 5), PIEDRA_OSCURA, Enum.Material.Rock, Enum.PartType.Block, grupo)

	-- Arco de entrada en roca (visible desde el norte)
	nuevaForma("PilarEntradaIzq", Vector3.new(3.5, 13, 5), centro + Vector3.new(-8, 6.5, -39), PIEDRA, Enum.Material.Rock, Enum.PartType.Block, grupo)
	nuevaForma("PilarEntradaDer", Vector3.new(3.5, 13, 5), centro + Vector3.new(8, 6.5, -39), PIEDRA, Enum.Material.Rock, Enum.PartType.Block, grupo)
	nuevaForma("DintelEntradaSietch", Vector3.new(20, 3.5, 5.5), centro + Vector3.new(0, 13.5, -39), PIEDRA, Enum.Material.Rock, Enum.PartType.Block, grupo)
	crearLuzCalida(grupo, "AntorchaEntradaIzq", centro + Vector3.new(-6, 5, -36), 1.5, 28)
	crearLuzCalida(grupo, "AntorchaEntradaDer", centro + Vector3.new(6, 5, -36), 1.5, 28)
	crearLuzCalida(grupo, "AntorchaPasillo", centro + Vector3.new(0, 9, -20), 1.6, 32)
	crearLuzCalida(grupo, "AntorchaSalaComun", centro + Vector3.new(0, 12, 6), 1.8, 40)

	-- Depositos de agua Fremen dentro del volumen excavado (X = 12, Z = 0..10)
	for i, zPos in { -1, 9 } do
		local cisterna = crearCilindroVertical("DepositoAgua" .. i, centro + Vector3.new(12, 0.5, zPos), 7.5, 6.8, AGUA, Enum.Material.Glass, grupo)
		cisterna.Transparency = 0.22
		local luzAgua = Instance.new("PointLight")
		luzAgua.Color = Color3.fromRGB(95, 185, 215)
		luzAgua.Brightness = 1.4
		luzAgua.Range = 22
		luzAgua.Parent = cisterna
	end

	-- Columnas interiores y mesa Fremen con crys y martilleador
	crearCilindroVertical("ColumnaInterior1", centro + Vector3.new(-11, 0.5, -2), 11, 3.6, PIEDRA_CLARA, Enum.Material.Rock, grupo)
	crearCilindroVertical("ColumnaInterior2", centro + Vector3.new(-11, 0.5, 10), 11, 3.6, PIEDRA_CLARA, Enum.Material.Rock, grupo)
	crearMesaSuministros(grupo, "MesaFremenSietch", centro + Vector3.new(0, 0.5, 13), {
		"Crysknife",
		"CantimploraDestiltraje",
		"Martilleador",
	})

	ArrakisWorld.PUNTOS.SietchTabr = CFrame.lookAt(centro + Vector3.new(0, 3.5, -28), centro + Vector3.new(0, 3.5, 6))
end

-- 3) Canones rocosos de la Muralla Escudo: paso continuo y totalmente transitable de oeste a este.
local function construirCanones(carpeta: Instance, centro: Vector3)
	local grupo = zona(carpeta, "Canyones")

	for i = -3, 3 do
		local radioNorte = 22 + (math.abs(i) % 3) * 2
		local radioSur = 21 + ((math.abs(i) + 1) % 3) * 2
		Terrain:FillBall(centro + Vector3.new(i * 20, radioNorte * 0.55, -28), radioNorte, Enum.Material.Rock)
		Terrain:FillBall(centro + Vector3.new(i * 20 + 6, radioSur * 0.52, 28), radioSur, Enum.Material.Rock)
	end

	-- Excavacion continua cada 8 studs con radio 11 para garantizar un paso sin bloqueos
	for x = -72, 72, 8 do
		Terrain:FillBall(centro + Vector3.new(x, 7.5, 0), 11, Enum.Material.Air)
	end

	nuevaForma("PasoCanones", Vector3.new(140, 0.4, 14), centro + Vector3.new(0, 0.2, 0), PIEDRA, Enum.Material.Sandstone, Enum.PartType.Block, grupo)
	crearLuzCalida(grupo, "BalizaCanonOeste", centro + Vector3.new(-62, 4.5, -7), 1.3, 28)
	crearLuzCalida(grupo, "BalizaCanonEste", centro + Vector3.new(62, 4.5, 7), 1.3, 28)

	ArrakisWorld.PUNTOS.Canyones = CFrame.lookAt(centro + Vector3.new(-48, 3.5, 0), centro + Vector3.new(48, 3.5, 0))
end

-- 4) Mar de Dunas: dunas caminables, brillos de especia sobre la superficie real y roca refugio.
local function formarDunas(centro: Vector3, carpeta: Instance)
	for x = -2, 2 do
		for z = -2, 2 do
			local radio = 22 + ((x * 19 + z * 13 + 80) % 10)
			-- Dunas anchas con pendiente suave para poder subir andando sin atascarte
			local altura = -radio * 0.55 + 4 + math.abs(math.sin(x * 1.4 + z)) * 5
			local punto = centro + Vector3.new(x * 28, altura, z * 28)
			Terrain:FillBall(punto, radio, Enum.Material.Sand)
		end
	end

	for i = 1, 8 do
		local angulo = i * math.pi / 4
		local posicion = centro + Vector3.new(math.cos(angulo) * 58, -8, math.sin(angulo) * 58)
		Terrain:FillBall(posicion, 18 + (i % 3) * 3, Enum.Material.Sand)
	end

	-- Brillos de especia calculados sobre la superficie exacta de la arena
	for i = 1, 14 do
		local angulo = i * 2.1
		local radio = 14 + (i % 5) * 9
		local x = centro.X + math.cos(angulo) * radio
		local z = centro.Z + math.sin(angulo) * radio
		local y = alturaTerrenoEn(x, z)
		local brillo = nuevaForma(
			"BrilloEspecia" .. i,
			Vector3.new(1.1, 0.35, 1.1),
			Vector3.new(x, y + 0.25, z),
			ESPECIA,
			Enum.Material.Neon,
			Enum.PartType.Block,
			carpeta,
			CFrame.Angles(0, angulo, 0),
			false
		)
		brillo.CastShadow = false
	end

	-- Afloramiento rocoso seguro en el borde norte del erg con martilleador de repuesto
	local roca = centro + Vector3.new(-54, 0, -48)
	Terrain:FillBall(roca + Vector3.new(0, -4, 0), 14, Enum.Material.Rock)
	local yRoca = alturaTerrenoEn(roca.X, roca.Z)
	crearMesaSuministros(carpeta, "PuestoMartilleadorDunas", Vector3.new(roca.X, yRoca, roca.Z), {
		"Martilleador",
		"CantimploraDestiltraje",
	})

	ArrakisWorld.PUNTOS.MarDeDunas = CFrame.lookAt(Vector3.new(roca.X, yRoca + 4, roca.Z + 8), centro + Vector3.new(0, 6, 0))
end

-- 5) Campos de Especia: cristales visibles de melange, cosechadora monumental y pista de ornitoptero.
local function construirCampoEspecia(carpeta: Instance, centro: Vector3)
	local grupo = zona(carpeta, "CamposEspecia")

	-- Cristales de especia sobre el suelo (bloques facetados inclinados para conservar su altura)
	for i = 1, 18 do
		local x = ((i * 37) % 86) - 43
		local z = ((i * 53) % 70) - 35
		local altura = 1.6 + (i % 4) * 0.55
		local punto = centro + Vector3.new(x, altura / 2, z)
		nuevaForma(
			"CristalEspecia" .. i,
			Vector3.new(0.65, altura, 0.65),
			punto,
			ESPECIA,
			Enum.Material.Neon,
			Enum.PartType.Block,
			grupo,
			CFrame.Angles(math.rad((i % 5) * 4 - 8), math.rad(i * 33), math.rad((i % 3) * 5 - 5))
		)
	end

	-- Cosechadora de especia con orugas, cubierta y cabina
	local cosechadora = centro + Vector3.new(8, 0, -24)
	nuevaForma("OrugaIzq", Vector3.new(4.5, 3.6, 26), cosechadora + Vector3.new(-10, 1.8, 0), OSCURO, Enum.Material.Metal, Enum.PartType.Block, grupo)
	nuevaForma("OrugaDer", Vector3.new(4.5, 3.6, 26), cosechadora + Vector3.new(10, 1.8, 0), OSCURO, Enum.Material.Metal, Enum.PartType.Block, grupo)
	nuevaForma("CascoCosechadora", Vector3.new(17, 7.5, 24), cosechadora + Vector3.new(0, 5.8, 0), PIEDRA, Enum.Material.Metal, Enum.PartType.Block, grupo)
	nuevaForma("CabinaCosechadora", Vector3.new(10, 4.8, 9), cosechadora + Vector3.new(0, 11.4, -4), Color3.fromRGB(71, 79, 79), Enum.Material.Metal, Enum.PartType.Block, grupo)
	crearCilindroVertical("TolvaEspecia", cosechadora + Vector3.new(0, 9.5, 6), 5.5, 7, COBRE, Enum.Material.Metal, grupo)
	crearLuzCalida(grupo, "BalizaCosechadora", cosechadora + Vector3.new(0, 14.4, -4), 1.8, 36)

	-- Puesto de recogida y pista de ornitoptero
	local pista = centro + Vector3.new(-38, 0, 20)
	nuevaForma("PlataformaCampoEspecia", Vector3.new(1.4, 34, 34), pista + Vector3.new(0, 0.7, 0), PIEDRA, Enum.Material.Slate, Enum.PartType.Cylinder, grupo, CFrame.Angles(0, 0, math.rad(90)))
	crearRampa(grupo, "RampaCampoEspecia", pista + Vector3.new(23, 0, 0), pista + Vector3.new(16, 1.4, 0), 8, PIEDRA_CLARA, Enum.Material.Sandstone)
	crearOrnitoptero(grupo, "OrnitopteroEspecia", pista + Vector3.new(-3, 1.4, 0), 90, "CamposEspecia")

	crearMesaSuministros(grupo, "MesaCampoEspecia", centro + Vector3.new(-12, 0, 10), {
		"FrascoEspecia",
		"Martilleador",
	})

	ArrakisWorld.PUNTOS.CamposEspecia = CFrame.lookAt(centro + Vector3.new(-16, 3.5, 22), cosechadora + Vector3.new(0, 5, 0))
	ArrakisWorld.DESTINOS_ORNITOPTERO.CamposEspecia = CFrame.lookAt(pista + Vector3.new(10, 4.5, 0), cosechadora + Vector3.new(0, 4.5, 0))
end

-- 6) Instalaciones Harkonnen en Carthag: plataforma industrial, chimeneas, tuberias y muelle de ornitoptero.
local function construirCarthag(carpeta: Instance, centro: Vector3)
	local grupo = zona(carpeta, "InstalacionesHarkonnen")

	nuevaForma("PlataformaIndustrialCarthag", Vector3.new(74, 0.5, 64), centro + Vector3.new(0, 0.25, 0), Color3.fromRGB(54, 52, 50), Enum.Material.Metal, Enum.PartType.Block, grupo)

	local chimeneas = {
		{ -24, -18, 26, 9 }, { 0, -22, 30, 10 }, { 24, -18, 24, 9 },
		{ -26, 16, 19, 8 }, { 24, 14, 22, 9 }, { 8, -4, 18, 8 },
	}
	for i, c in chimeneas do
		crearTorre(grupo, "ChimeneaIndustrial" .. i, centro + Vector3.new(c[1], 0.5, c[2]), c[3], c[4], OSCURO, Enum.Material.Metal)
		crearLuzCalida(grupo, "ForjaCarthag" .. i, centro + Vector3.new(c[1], c[3] + 3.5, c[2]), 1.3, 28)
	end

	for i = 1, 3 do
		nuevaForma(
			"TuberiaIndustrial" .. i,
			Vector3.new(54, 4.2, 4.2),
			centro + Vector3.new(0, 9 + i * 5.5, -24 + i * 16),
			PIEDRA_OSCURA,
			Enum.Material.Metal,
			Enum.PartType.Cylinder,
			grupo
		)
	end

	-- Muelle de ornitoptero en el flanco suroeste de Carthag
	local pista = centro + Vector3.new(-22, 0.5, 42)
	nuevaForma("PlataformaCarthag", Vector3.new(1.4, 34, 34), pista + Vector3.new(0, 0.7, 0), OSCURO, Enum.Material.Metal, Enum.PartType.Cylinder, grupo, CFrame.Angles(0, 0, math.rad(90)))
	crearRampa(grupo, "RampaCarthag", pista + Vector3.new(0, 0, -23), pista + Vector3.new(0, 1.4, -16), 8, PIEDRA_OSCURA, Enum.Material.Metal)
	crearOrnitoptero(grupo, "OrnitopteroCarthag", pista + Vector3.new(0, 1.4, 2), 180, "InstalacionesHarkonnen")

	ArrakisWorld.PUNTOS.InstalacionesHarkonnen = CFrame.lookAt(centro + Vector3.new(0, 3.5, 26), centro + Vector3.new(0, 3.5, -10))
	ArrakisWorld.DESTINOS_ORNITOPTERO.InstalacionesHarkonnen = CFrame.lookAt(pista + Vector3.new(0, 4.5, -10), centro + Vector3.new(0, 4.5, 0))
end

-- 7) Refugios del desierto: tiendas abiertas en los que se puede entrar, con luz y suministros.
local function construirRefugios(carpeta: Instance, centro: Vector3)
	local grupo = zona(carpeta, "Refugios")
	nuevaForma("SueloCampamento", Vector3.new(58, 0.3, 28), centro + Vector3.new(0, 0.15, 0), PIEDRA_CLARA, Enum.Material.Sandstone, Enum.PartType.Block, grupo)

	for i = 1, 4 do
		local x = (i - 2.5) * 13.5
		local base = centro + Vector3.new(x, 0.3, -2)
		-- Tienda abierta por delante (Z positivo) para entrar sin bloquearse
		nuevaForma("RefugioParedIzq" .. i, Vector3.new(0.6, 5.2, 8.2), base + Vector3.new(-4.2, 2.6, 0), TELA_REFUGIO, Enum.Material.Fabric, Enum.PartType.Block, grupo)
		nuevaForma("RefugioParedDer" .. i, Vector3.new(0.6, 5.2, 8.2), base + Vector3.new(4.2, 2.6, 0), TELA_REFUGIO, Enum.Material.Fabric, Enum.PartType.Block, grupo)
		nuevaForma("RefugioFondo" .. i, Vector3.new(9, 5.2, 0.6), base + Vector3.new(0, 2.6, -4.1), TELA_REFUGIO, Enum.Material.Fabric, Enum.PartType.Block, grupo)
		nuevaForma("RefugioTecho" .. i, Vector3.new(9.6, 0.7, 9.2), base + Vector3.new(0, 5.5, 0), Color3.fromRGB(96, 72, 50), Enum.Material.Fabric, Enum.PartType.Block, grupo)
		crearLuzCalida(grupo, "LuzRefugio" .. i, base + Vector3.new(0, 4.4, -2), 1.1, 18)
	end

	crearMesaSuministros(grupo, "MesaRefugios", centro + Vector3.new(0, 0.3, 9), {
		"CantimploraDestiltraje",
		"FrascoEspecia",
		"Martilleador",
	})

	ArrakisWorld.PUNTOS.Refugios = CFrame.lookAt(centro + Vector3.new(0, 3.5, 16), centro + Vector3.new(0, 3.5, -2))
end

-- 8) Zona de Aterrizaje central: pista limpia sin disco bloqueando la parte superior, 4 rampas y ornitoptero.
local function construirZonaAterrizaje(carpeta: Instance, centro: Vector3)
	local grupo = zona(carpeta, "ZonaAterrizaje")

	-- Base cobriza inferior mas ancha (sobresale por los bordes sin tapar la pista)
	nuevaForma(
		"AnilloAterrizaje",
		Vector3.new(0.8, 60, 60),
		centro + Vector3.new(0, 0.4, 0),
		COBRE,
		Enum.Material.Metal,
		Enum.PartType.Cylinder,
		grupo,
		CFrame.Angles(0, 0, math.rad(90))
	)
	-- Plataforma superior caminable (tope en Y = 1.6)
	nuevaForma(
		"PlataformaAterrizaje",
		Vector3.new(1.6, 52, 52),
		centro + Vector3.new(0, 0.8, 0),
		PIEDRA_CLARA,
		Enum.Material.Slate,
		Enum.PartType.Cylinder,
		grupo,
		CFrame.Angles(0, 0, math.rad(90))
	)

	-- 4 rampas cardinales para subir desde cualquier lado en PC y VR
	crearRampa(grupo, "RampaNorte", centro + Vector3.new(0, 0, -35), centro + Vector3.new(0, 1.6, -25), 9, PIEDRA, Enum.Material.Sandstone)
	crearRampa(grupo, "RampaSur", centro + Vector3.new(0, 0, 35), centro + Vector3.new(0, 1.6, 25), 9, PIEDRA, Enum.Material.Sandstone)
	crearRampa(grupo, "RampaOeste", centro + Vector3.new(-35, 0, 0), centro + Vector3.new(-25, 1.6, 0), 9, PIEDRA, Enum.Material.Sandstone)
	crearRampa(grupo, "RampaEste", centro + Vector3.new(35, 0, 0), centro + Vector3.new(25, 1.6, 0), 9, PIEDRA, Enum.Material.Sandstone)

	for i = 1, 8 do
		local ang = i * math.pi / 4
		crearLuzCalida(grupo, "BalizaAterrizaje" .. i, centro + Vector3.new(math.cos(ang) * 25.5, 2.2, math.sin(ang) * 25.5), 1.0, 20)
	end

	crearOrnitoptero(grupo, "OrnitopteroCentral", centro + Vector3.new(4, 1.6, -2), -45, "ZonaAterrizaje")

	ArrakisWorld.PUNTOS.ZonaAterrizaje = CFrame.lookAt(centro + Vector3.new(-14, 4.5, 12), centro + Vector3.new(4, 4.5, -2))
	ArrakisWorld.DESTINOS_ORNITOPTERO.ZonaAterrizaje = ArrakisWorld.PUNTOS.ZonaAterrizaje
end

-- Hitos de piedra en las rutas principales para orientarse visualmente por Arrakis.
local function construirBalizasRuta(carpeta: Instance)
	local grupo = zona(carpeta, "HitosRuta")
	local rutas = {
		{ Vector3.new(-110, 0, -100), Vector3.new(-55, 0, -45) }, -- Arrakeen <-> ZonaAterrizaje
		{ Vector3.new(-90, 0, -188) }, -- Arrakeen <-> Refugios
		{ Vector3.new(22, 0, -202) }, -- Refugios <-> Carthag
		{ Vector3.new(88, 0, -38) }, -- ZonaAterrizaje <-> CamposEspecia
		{ Vector3.new(-72, 0, 68) }, -- ZonaAterrizaje <-> SietchTabr
		{ Vector3.new(-78, 0, 198) }, -- SietchTabr <-> Canones
		{ Vector3.new(102, 0, 195) }, -- Canones <-> MarDeDunas
	}
	local idx = 1
	for _, lista in rutas do
		for _, pos in lista do
			local y = alturaTerrenoEn(pos.X, pos.Z)
			crearCilindroVertical("HitoPiedra" .. idx, Vector3.new(pos.X, y, pos.Z), 6.5, 1.8, PIEDRA, Enum.Material.Sandstone, grupo)
			crearLuzCalida(grupo, "LuzHito" .. idx, Vector3.new(pos.X, y + 6.9, pos.Z), 0.9, 22)
			idx += 1
		end
	end
end

local function construirAmbiente()
	Lighting.Technology = Enum.Technology.Future
	Lighting.ClockTime = 14.5
	Lighting.Brightness = 2.1
	Lighting.OutdoorAmbient = Color3.fromRGB(146, 127, 102)
	Lighting.Ambient = Color3.fromRGB(98, 84, 68)

	local atmosfera = Lighting:FindFirstChildOfClass("Atmosphere")
	if not atmosfera then
		atmosfera = Instance.new("Atmosphere")
		atmosfera.Parent = Lighting
	end
	atmosfera.Density = 0.26
	atmosfera.Offset = 0.16
	atmosfera.Color = Color3.fromRGB(224, 192, 146)
	atmosfera.Decay = Color3.fromRGB(118, 93, 69)
	atmosfera.Glare = 0.18
	atmosfera.Haze = 1.25

	-- Bloom y ColorCorrection suaves (GUIA.md)
	local bloom = Lighting:FindFirstChild("DuneBloom") :: BloomEffect?
	if not bloom then
		bloom = Instance.new("BloomEffect")
		bloom.Name = "DuneBloom"
		bloom.Parent = Lighting
	end
	bloom.Intensity = 0.32
	bloom.Size = 22
	bloom.Threshold = 1.1

	local correccion = Lighting:FindFirstChild("DuneColor") :: ColorCorrectionEffect?
	if not correccion then
		correccion = Instance.new("ColorCorrectionEffect")
		correccion.Name = "DuneColor"
		correccion.Parent = Lighting
	end
	correccion.Brightness = 0.02
	correccion.Contrast = 0.08
	correccion.Saturation = -0.06
	correccion.TintColor = Color3.fromRGB(255, 244, 224)
end

-- Evita conflictos visuales y de aparicion cuando se prueba sobre una plantilla Baseplate nueva de Studio.
local function limpiarBaseplatePorDefecto()
	local baseplate = workspace:FindFirstChild("Baseplate")
	if baseplate and baseplate:IsA("BasePart") then
		baseplate:Destroy()
	end
	local spawnBase = workspace:FindFirstChild("SpawnLocation")
	if spawnBase and spawnBase:IsA("SpawnLocation") then
		spawnBase:Destroy()
	end
end

function ArrakisWorld.build()
	limpiarBaseplatePorDefecto()

	local existente = workspace:FindFirstChild("Lugares")
	if existente then
		existente:Destroy()
	end

	Terrain:Clear()

	local mundo = Instance.new("Folder")
	mundo.Name = "Lugares"
	mundo.Parent = workspace

	Terrain:SetMaterialColor(Enum.Material.Sand, Color3.fromRGB(178, 149, 104))
	Terrain:SetMaterialColor(Enum.Material.Rock, PIEDRA)
	Terrain:FillBlock(CFrame.new(0, -14, 0), Vector3.new(860, 28, 860), Enum.Material.Sand)
	construirAmbiente()

	formarDunas(Config.LugaresInfo.MarDeDunas.centro, zona(mundo, "MarDeDunas"))
	construirArrakeen(mundo, Config.LugaresInfo.Arrakeen.centro)
	construirSietch(mundo, Config.LugaresInfo.SietchTabr.centro)
	construirCanones(mundo, Config.LugaresInfo.Canyones.centro)
	construirCampoEspecia(mundo, Config.LugaresInfo.CamposEspecia.centro)
	construirCarthag(mundo, Config.LugaresInfo.InstalacionesHarkonnen.centro)
	construirRefugios(mundo, Config.LugaresInfo.Refugios.centro)
	construirZonaAterrizaje(mundo, Config.LugaresInfo.ZonaAterrizaje.centro)
	construirBalizasRuta(mundo)

	-- Dunas perimetrales alejadas (radio 385) para enmarcar el horizonte sin tapar Arrakeen ni Carthag
	for i = 1, 16 do
		local angulo = i * math.pi / 8
		local borde = Vector3.new(math.cos(angulo) * 385, 10, math.sin(angulo) * 385)
		Terrain:FillBall(borde, 32 + (i % 3) * 5, Enum.Material.Sand)
	end

	return mundo
end

return ArrakisWorld
