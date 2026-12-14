-- Asentamientos brutalistas de Arrakis fieles a Dune (Villeneuve): muros inclinados de hormigon/caliza, cero rejillas Minecraft, palmeras PBR y objetos recogibles.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Shared = ReplicatedStorage:WaitForChild("Dune")
local Config = require(Shared:WaitForChild("Config"))
local ArrakisNaves = require(script.Parent:WaitForChild("ArrakisNaves"))
local TerrenoRocas = require(script.Parent:WaitForChild("TerrenoRocas"))

local ArrakisAsentamientos = {}

-- Paleta organica de piedra/caliza/hormigon (NUNCA Enum.Material.Sandstone en Parts, que genera cuadros tipo Minecraft).
local CALIZA = Color3.fromRGB(178, 152, 118)
local HORMIGON_ARENA = Color3.fromRGB(152, 128, 98)
local PIEDRA_SOMBRA = Color3.fromRGB(104, 88, 68)
local PIEDRA_OSCURA = Color3.fromRGB(68, 60, 52)
local COBRE = Color3.fromRGB(148, 92, 52)
local OSCURO = Color3.fromRGB(38, 36, 36)
local ATREIDES_VERDE = Color3.fromRGB(58, 92, 70)
local TELA_REFUGIO = Color3.fromRGB(122, 92, 62)
local AGUA = Color3.fromRGB(48, 134, 156)
local ESPECIA = Color3.fromRGB(234, 162, 54)
local LUZ_CALIDA = Color3.fromRGB(255, 198, 118)
local LUZ_AZUL = Color3.fromRGB(92, 192, 255)
local LUZ_NARANJA = Color3.fromRGB(255, 136, 52)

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

local function nuevaCuna(
	nombre: string,
	tamano: Vector3,
	cf: CFrame,
	color: Color3,
	material: Enum.Material,
	padre: Instance
): WedgePart
	local w = Instance.new("WedgePart")
	w.Name = nombre
	w.Size = tamano
	w.CFrame = cf
	w.Color = color
	w.Material = material
	w.Anchored = true
	w.CanCollide = true
	w.CastShadow = true
	w.TopSurface = Enum.SurfaceType.Smooth
	w.BottomSurface = Enum.SurfaceType.Smooth
	w.Parent = padre
	return w
end

-- Monolito trapezoidal brutalista (estetica Villeneuve: contrafuertes inclinados y ranuras luminosas, nada de cilindros con bola).
local function crearMonolitoBrutalista(padre: Instance, nombre: string, base: Vector3, ancho: number, alto: number, profundo: number, color: Color3, material: Enum.Material, rotY: number?)
	local m = Instance.new("Model")
	m.Name = nombre
	m.Parent = padre
	local origen = CFrame.new(base) * CFrame.Angles(0, math.rad(rotY or 0), 0)

	-- Nucleo escalonado
	nuevaForma("Nucleo", Vector3.new(ancho, alto, profundo), (origen * CFrame.new(0, alto / 2, 0)).Position, color, material, Enum.PartType.Block, m, origen.Rotation)
	-- Contrafuertes inclinados en los 4 costados (silueta piramidal truncada brutalista)
	local talud = math.max(3, ancho * 0.28)
	nuevaCuna("TaludSur", Vector3.new(ancho, alto, talud), origen * CFrame.new(0, alto / 2, profundo / 2 + talud / 2) * CFrame.Angles(0, math.rad(180), 0), color:Lerp(PIEDRA_SOMBRA, 0.14), material, m)
	nuevaCuna("TaludNorte", Vector3.new(ancho, alto, talud), origen * CFrame.new(0, alto / 2, -profundo / 2 - talud / 2), color:Lerp(PIEDRA_SOMBRA, 0.14), material, m)
	nuevaCuna("TaludOeste", Vector3.new(profundo, alto, talud), origen * CFrame.new(-ancho / 2 - talud / 2, alto / 2, 0) * CFrame.Angles(0, math.rad(90), 0), color:Lerp(PIEDRA_SOMBRA, 0.18), material, m)
	nuevaCuna("TaludEste", Vector3.new(profundo, alto, talud), origen * CFrame.new(ancho / 2 + talud / 2, alto / 2, 0) * CFrame.Angles(0, math.rad(-90), 0), color:Lerp(PIEDRA_SOMBRA, 0.18), material, m)

	-- Cornisa superior de bronce/piedra oscura
	nuevaForma("Cornisa", Vector3.new(ancho + 1.4, 1.2, profundo + 1.4), (origen * CFrame.new(0, alto + 0.6, 0)).Position, PIEDRA_OSCURA, Enum.Material.Slate, Enum.PartType.Block, m, origen.Rotation)
end

function ArrakisAsentamientos.crearRampa(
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
	rampa.CFrame = CFrame.lookAt(centro, centro - direccion)
	rampa.Parent = padre
	return rampa
end

-- Farol realista PBR de la Tienda (si esta en ServerStorage/Modelos) o aplique estilizado de bronce.
function ArrakisAsentamientos.crearLuz(padre: Instance, nombre: string, posicion: Vector3, color: Color3?, brillo: number?, rango: number?)
	local col = color or LUZ_CALIDA
	local modelos = ServerStorage:FindFirstChild("Modelos")
	local farolPBR = modelos and modelos:FindFirstChild("FarolPBR")

	if farolPBR and farolPBR:IsA("Model") then
		local clon = farolPBR:Clone()
		clon.Name = nombre
		for _, d in clon:GetDescendants() do
			if d:IsA("LuaSourceContainer") then
				d:Destroy()
			elseif d:IsA("BasePart") then
				d.Anchored = true
				d.CanCollide = false
			end
		end
		clon:PivotTo(CFrame.new(posicion))
		clon.Parent = padre
		local base = clon:FindFirstChildWhichIsA("BasePart", true)
		if base then
			local luz = Instance.new("PointLight")
			luz.Color = col
			luz.Brightness = brillo or 1.6
			luz.Range = rango or 32
			luz.Parent = base
		end
		return
	end

	local farol = nuevaForma(nombre, Vector3.new(0.45, 0.85, 0.45), posicion, col, Enum.Material.Neon, Enum.PartType.Block, padre, nil, false)
	farol.CastShadow = false
	local luz = Instance.new("PointLight")
	luz.Color = col
	luz.Brightness = brillo or 1.6
	luz.Range = rango or 32
	luz.Parent = farol
end

-- Edificio brutalista hueco con contrafuertes inclinados, columnas exteriores e interior 100% transitable.
local function crearEdificioBrutalistaInterior(
	padre: Instance,
	nombre: string,
	origenCF: CFrame,
	ancho: number,
	alto: number,
	profundo: number,
	colorPared: Color3,
	materialPared: Enum.Material,
	colorSuelo: Color3,
	colorLuz: Color3
): Model
	local modelo = Instance.new("Model")
	modelo.Name = nombre
	modelo.Parent = padre

	local grosor = 1.6
	local anchoPuerta = math.min(11, ancho * 0.42)
	local altoPuerta = math.min(9.5, alto - 2.4)

	local function bloque(n: string, tam: Vector3, offset: Vector3, col: Color3, mat: Enum.Material)
		local cf = origenCF * CFrame.new(offset)
		return nuevaForma(n, tam, cf.Position, col, mat, Enum.PartType.Block, modelo, cf.Rotation)
	end

	-- Suelo elevado y limpio + techo monumental con cornisa (cero rejillas)
	bloque("SueloInterior", Vector3.new(ancho, 0.6, profundo), Vector3.new(0, 0.3, 0), colorSuelo, Enum.Material.Slate)
	bloque("Techo", Vector3.new(ancho + 2.4, 1.4, profundo + 2.4), Vector3.new(0, alto + 0.7, 0), colorPared:Lerp(PIEDRA_OSCURA, 0.2), materialPared)

	-- Paredes con contrafuertes exteriores inclinados estilo Dune (rompen por completo la forma de caja)
	bloque("ParedTrasera", Vector3.new(ancho, alto, grosor), Vector3.new(0, alto / 2, -profundo / 2 + grosor / 2), colorPared, materialPared)
	bloque("ParedIzq", Vector3.new(grosor, alto, profundo), Vector3.new(-ancho / 2 + grosor / 2, alto / 2, 0), colorPared, materialPared)
	bloque("ParedDer", Vector3.new(grosor, alto, profundo), Vector3.new(ancho / 2 - grosor / 2, alto / 2, 0), colorPared, materialPared)

	local talud = 4.2
	nuevaCuna("ContrafuerteIzq", Vector3.new(profundo * 0.88, alto, talud), origenCF * CFrame.new(-ancho / 2 - talud / 2, alto / 2, 0) * CFrame.Angles(0, math.rad(90), 0), colorPared:Lerp(PIEDRA_SOMBRA, 0.14), materialPared, modelo)
	nuevaCuna("ContrafuerteDer", Vector3.new(profundo * 0.88, alto, talud), origenCF * CFrame.new(ancho / 2 + talud / 2, alto / 2, 0) * CFrame.Angles(0, math.rad(-90), 0), colorPared:Lerp(PIEDRA_SOMBRA, 0.14), materialPared, modelo)
	nuevaCuna("ContrafuerteAtras", Vector3.new(ancho * 0.9, alto, talud), origenCF * CFrame.new(0, alto / 2, -profundo / 2 - talud / 2), colorPared:Lerp(PIEDRA_SOMBRA, 0.14), materialPared, modelo)

	-- Fachada frontal (+Z) con portico monumental y contrafuertes flanqueando la entrada
	local tramoLateral = (ancho - anchoPuerta) / 2
	bloque("FachadaIzq", Vector3.new(tramoLateral, alto, grosor), Vector3.new(-(anchoPuerta + tramoLateral) / 2, alto / 2, profundo / 2 - grosor / 2), colorPared, materialPared)
	bloque("FachadaDer", Vector3.new(tramoLateral, alto, grosor), Vector3.new((anchoPuerta + tramoLateral) / 2, alto / 2, profundo / 2 - grosor / 2), colorPared, materialPared)
	bloque("DintelPuerta", Vector3.new(anchoPuerta + 2.2, alto - altoPuerta, grosor + 1.2), Vector3.new(0, altoPuerta + (alto - altoPuerta) / 2, profundo / 2 - grosor / 2 + 0.4), colorPared:Lerp(COBRE, 0.22), Enum.Material.Slate)

	nuevaCuna("PilonEntradaIzq", Vector3.new(2.8, alto * 0.92, 3.6), origenCF * CFrame.new(-anchoPuerta / 2 - 1.5, alto * 0.46, profundo / 2 + 1.8) * CFrame.Angles(0, math.rad(180), 0), colorPared:Lerp(PIEDRA_OSCURA, 0.18), materialPared, modelo)
	nuevaCuna("PilonEntradaDer", Vector3.new(2.8, alto * 0.92, 3.6), origenCF * CFrame.new(anchoPuerta / 2 + 1.5, alto * 0.46, profundo / 2 + 1.8) * CFrame.Angles(0, math.rad(180), 0), colorPared:Lerp(PIEDRA_OSCURA, 0.18), materialPared, modelo)

	-- Franja luminosa interior en el techo
	local tira = bloque("LuzTechoInterior", Vector3.new(ancho * 0.55, 0.25, 0.8), Vector3.new(0, alto - 0.3, 0), colorLuz, Enum.Material.Neon)
	tira.CanCollide = false
	tira.CastShadow = false
	local luz = Instance.new("PointLight")
	luz.Color = colorLuz
	luz.Brightness = 1.8
	luz.Range = math.max(ancho, profundo) * 1.6
	luz.Parent = tira

	return modelo
end

local NOMBRES_OBJETO = {
	Crysknife = "Crysknife (Cuchillo Fremen)",
	EspadaAtreides = "Espada Ceremonial Atreides",
	PistolaMaula = "Pistola Maula",
	GanchosMontador = "Ganchos de Montador (Shai-Hulud)",
	CantimploraDestiltraje = "Cantimplora del Destiltraje",
	FrascoEspecia = "Frasco de Especia Melange",
	Martilleador = "Martilleador (Llamar al Gusano)",
}

-- Crea un objeto realista recogible con ProximityPrompt [E] Coger (funciona al 100% en 3a persona PC y en VR).
local function crearObjetoRecogible(padre: Instance, tipoObjeto: string, posicion: Vector3): BasePart
	local modelos = ServerStorage:FindFirstChild("Modelos")
	local partePrincipal: BasePart

	if tipoObjeto == "Crysknife" then
		local cuchilloPBR = modelos and modelos:FindFirstChild("CuchilloPBR")
		local meshOrigen = cuchilloPBR and cuchilloPBR:FindFirstChildWhichIsA("MeshPart", true)
		if meshOrigen then
			local clon = meshOrigen:Clone()
			clon.Name = tipoObjeto
			clon.Size = Vector3.new(0.18, 1.85, 0.36)
			clon.Color = Color3.fromRGB(232, 226, 206)
			clon.CFrame = CFrame.new(posicion) * CFrame.Angles(math.rad(90), math.rad(25), 0)
			clon.Anchored = true
			clon.CanCollide = false
			clon.Parent = padre
			partePrincipal = clon
		else
			partePrincipal = nuevaForma(tipoObjeto, Vector3.new(0.12, 0.22, 1.85), posicion, Color3.fromRGB(232, 226, 206), Enum.Material.SmoothPlastic, Enum.PartType.Block, padre, CFrame.Angles(0, math.rad(20), 0), false)
		end
	elseif tipoObjeto == "EspadaAtreides" then
		partePrincipal = nuevaForma(tipoObjeto, Vector3.new(0.14, 0.24, 2.8), posicion + Vector3.new(0, 0.08, 0), Color3.fromRGB(196, 198, 204), Enum.Material.Metal, Enum.PartType.Block, padre, CFrame.Angles(0, math.rad(15), 0), false)
	elseif tipoObjeto == "PistolaMaula" then
		partePrincipal = nuevaForma(tipoObjeto, Vector3.new(0.28, 0.65, 1.35), posicion + Vector3.new(0, 0.25, 0), Color3.fromRGB(54, 52, 54), Enum.Material.Metal, Enum.PartType.Block, padre, CFrame.Angles(0, math.rad(35), 0), false)
	elseif tipoObjeto == "GanchosMontador" then
		partePrincipal = nuevaForma(tipoObjeto, Vector3.new(2.2, 0.22, 0.22), posicion + Vector3.new(0, 0.2, 0), Color3.fromRGB(142, 114, 82), Enum.Material.Metal, Enum.PartType.Cylinder, padre, CFrame.Angles(0, math.rad(20), 0), false)
	elseif tipoObjeto == "CantimploraDestiltraje" then
		partePrincipal = nuevaForma(tipoObjeto, Vector3.new(1.15, 0.82, 0.82), posicion + Vector3.new(0, 0.35, 0), Color3.fromRGB(78, 60, 44), Enum.Material.Metal, Enum.PartType.Cylinder, padre, CFrame.Angles(0, 0, math.rad(90)), false)
	elseif tipoObjeto == "FrascoEspecia" then
		partePrincipal = nuevaForma(tipoObjeto, Vector3.new(1.05, 0.62, 0.62), posicion + Vector3.new(0, 0.3, 0), ESPECIA, Enum.Material.Glass, Enum.PartType.Cylinder, padre, CFrame.Angles(0, 0, math.rad(90)), false)
		local luz = Instance.new("PointLight")
		luz.Color = ESPECIA
		luz.Brightness = 0.8
		luz.Range = 8
		luz.Parent = partePrincipal
	else
		partePrincipal = nuevaForma(tipoObjeto, Vector3.new(2.05, 0.32, 0.32), posicion + Vector3.new(0, 0.65, 0), Color3.fromRGB(118, 82, 50), Enum.Material.Wood, Enum.PartType.Cylinder, padre, CFrame.Angles(0, 0, math.rad(90)), false)
		partePrincipal:SetAttribute("EsMartilleador", true)
	end

	partePrincipal:SetAttribute("Agarrable", true)
	partePrincipal:SetAttribute("TipoObjeto", tipoObjeto)
	CollectionService:AddTag(partePrincipal, Config.Servidor.EtiquetaAgarrable)

	-- Prompt [E] Coger visible y sin bloqueos de linea de vision
	local promptCoger = Instance.new("ProximityPrompt")
	promptCoger.Name = "CogerObjeto"
	promptCoger.ActionText = "Coger"
	promptCoger.ObjectText = NOMBRES_OBJETO[tipoObjeto] or tipoObjeto
	promptCoger.KeyboardKeyCode = Enum.KeyCode.E
	promptCoger.HoldDuration = 0
	promptCoger.MaxActivationDistance = 12
	promptCoger.RequiresLineOfSight = false
	promptCoger.Parent = partePrincipal

	if tipoObjeto == "Martilleador" then
		local promptActivar = Instance.new("ProximityPrompt")
		promptActivar.Name = "ActivarMartilleador"
		promptActivar.ActionText = "Activar martilleador"
		promptActivar.ObjectText = "Martilleador"
		promptActivar.KeyboardKeyCode = Enum.KeyCode.F
		promptActivar.HoldDuration = 0.3
		promptActivar.MaxActivationDistance = 12
		promptActivar.RequiresLineOfSight = false
		promptActivar.Parent = partePrincipal
	end

	return partePrincipal
end

-- Estacion de suministros de piedra esculpida con objetos recogibles.
function ArrakisAsentamientos.crearMesaSuministros(padre: Instance, nombre: string, base: Vector3, objetos: { string })
	local mesa = Instance.new("Model")
	mesa.Name = nombre
	mesa.Parent = padre

	nuevaForma("PedestalBase", Vector3.new(8.6, 0.4, 3.6), base + Vector3.new(0, 0.2, 0), PIEDRA_OSCURA, Enum.Material.Basalt, Enum.PartType.Block, mesa)
	nuevaForma("SoporteCentral", Vector3.new(6.8, 2.2, 2.0), base + Vector3.new(0, 1.5, 0), PIEDRA_SOMBRA, Enum.Material.Slate, Enum.PartType.Block, mesa)
	nuevaForma("TableroPiedra", Vector3.new(8.4, 0.42, 3.2), base + Vector3.new(0, 2.8, 0), Color3.fromRGB(92, 80, 66), Enum.Material.Slate, Enum.PartType.Block, mesa)
	nuevaForma("BordeBronce", Vector3.new(8.5, 0.12, 3.3), base + Vector3.new(0, 3.02, 0), COBRE, Enum.Material.Metal, Enum.PartType.Block, mesa, nil, false)

	local total = #objetos
	for idx, tipo in objetos do
		local x = (idx - (total + 1) / 2) * 1.95
		crearObjetoRecogible(mesa, tipo, base + Vector3.new(x, 3.25, 0))
	end
end

-- Palmeras sagradas realistas PBR de la Tienda de creadores.
local function crearPalmeraArrakeen(padre: Instance, posicion: Vector3, indice: number)
	local modelos = ServerStorage:FindFirstChild("Modelos")
	local palmeraPBR = modelos and modelos:FindFirstChild("PalmeraRealistaPBR")
	if palmeraPBR and palmeraPBR:IsA("Model") then
		local clon = palmeraPBR:Clone()
		clon.Name = "PalmeraSagrada_" .. indice
		for _, d in clon:GetDescendants() do
			if d:IsA("LuaSourceContainer") then
				d:Destroy()
			elseif d:IsA("BasePart") then
				d.Anchored = true
			end
		end
		pcall(function()
			clon:ScaleTo(0.42)
		end)
		clon:PivotTo(CFrame.new(posicion + Vector3.new(0, 10.5, 0)) * CFrame.Angles(0, math.rad(indice * 65), 0))
		clon.Parent = padre
		return
	end
end

-- 1) ARRAKEEN: Plaza elevada de pavimento de piedra, Palacio monumental brutalista con interior, Bases Atreides/Harkonnen y Puerto Espacial con naves.
function ArrakisAsentamientos.construirArrakeen(carpeta: Instance, centro: Vector3, puntos: { [string]: CFrame }, spawnsFaccion: { [string]: CFrame }, destinosOrni: { [string]: CFrame })
	local grupo = Instance.new("Folder")
	grupo.Name = "Arrakeen"
	grupo.Parent = carpeta

	-- Plaza principal claramente elevada sobre la arena (Y = 0.8) con piedra caliza organica sin rejilla
	nuevaForma("BasePlazaArrakeen", Vector3.new(78, 0.5, 76), centro + Vector3.new(0, 0.25, -4), PIEDRA_SOMBRA, Enum.Material.Slate, Enum.PartType.Block, grupo)
	nuevaForma("PlazaArrakeen", Vector3.new(72, 0.6, 70), centro + Vector3.new(0, 0.65, -4), CALIZA, Enum.Material.Limestone, Enum.PartType.Block, grupo)
	-- Calzada ceremonial hacia el Palacio
	nuevaForma("CalzadaPalacio", Vector3.new(16, 0.14, 48), centro + Vector3.new(0, 0.98, -10), HORMIGON_ARENA, Enum.Material.Slate, Enum.PartType.Block, grupo, nil, false)

	-- Monolitos brutalistas rodeando Arrakeen (piedra caliza organica, cero rejillas)
	for i, dato in {
		{ -44, -30, 16, 28, 16, 15 },
		{ -42, 16, 18, 24, 16, -10 },
		{ 40, -32, 16, 26, 16, -15 },
		{ 42, 18, 16, 22, 16, 12 },
		{ -22, 42, 15, 20, 14, 0 },
		{ 22, 42, 15, 20, 14, 0 },
	} do
		crearMonolitoBrutalista(grupo, "BastionArrakeen" .. i, centro + Vector3.new(dato[1], 0, dato[2]), dato[3], dato[4], dato[5], HORMIGON_ARENA, Enum.Material.Limestone, dato[6])
	end

	-- Palmeras sagradas PBR flanqueando la calzada ceremonial
	crearPalmeraArrakeen(grupo, centro + Vector3.new(-17, 0.9, -16), 1)
	crearPalmeraArrakeen(grupo, centro + Vector3.new(17, 0.9, -16), 2)
	crearPalmeraArrakeen(grupo, centro + Vector3.new(-17, 0.9, 6), 3)
	crearPalmeraArrakeen(grupo, centro + Vector3.new(17, 0.9, 6), 4)

	-- PALACIO DE ARRAKEEN (exterior brutalista monumental en piedra caliza + Gran Sala interior caminable)
	local palacioBase = centro + Vector3.new(0, 0.9, -52)
	local salaPalacio = crearEdificioBrutalistaInterior(grupo, "PalacioArrakeen", CFrame.new(palacioBase), 40, 18, 30, CALIZA, Enum.Material.Limestone, HORMIGON_ARENA, LUZ_CALIDA)
	crearMonolitoBrutalista(salaPalacio, "CiudadelaPalacio", palacioBase + Vector3.new(0, 18, -5), 24, 24, 18, CALIZA, Enum.Material.Limestone, 0)
	crearMonolitoBrutalista(salaPalacio, "AlaPalacioIzq", palacioBase + Vector3.new(-28, 0, 2), 14, 24, 16, HORMIGON_ARENA, Enum.Material.Limestone, 0)
	crearMonolitoBrutalista(salaPalacio, "AlaPalacioDer", palacioBase + Vector3.new(28, 0, 2), 14, 24, 16, HORMIGON_ARENA, Enum.Material.Limestone, 0)

	-- Interior del Palacio: columnas talladas, Mesa Holografica de Arrakis y Estrado del Consejo
	for _, posCol in { Vector3.new(-12, 0.6, -5), Vector3.new(12, 0.6, -5), Vector3.new(-12, 0.6, 6), Vector3.new(12, 0.6, 6) } do
		nuevaForma("ColumnaPalacio", Vector3.new(2.4, 17, 2.4), palacioBase + posCol + Vector3.new(0, 8.5, 0), CALIZA, Enum.Material.Limestone, Enum.PartType.Block, salaPalacio)
	end
	nuevaForma("MesaHolograficaBase", Vector3.new(9.2, 2.4, 5.4), palacioBase + Vector3.new(0, 1.8, 1), PIEDRA_OSCURA, Enum.Material.Basalt, Enum.PartType.Block, salaPalacio)
	nuevaForma("HologramaArrakis", Vector3.new(8.0, 0.25, 4.4), palacioBase + Vector3.new(0, 3.1, 1), LUZ_AZUL, Enum.Material.Neon, Enum.PartType.Block, salaPalacio, nil, false)
	nuevaForma("EstradoConsejo", Vector3.new(14, 1.0, 6.0), palacioBase + Vector3.new(0, 1.1, -10.5), PIEDRA_OSCURA, Enum.Material.Slate, Enum.PartType.Block, salaPalacio)
	nuevaForma("TapizPalacio", Vector3.new(7, 10, 0.25), palacioBase + Vector3.new(0, 8.5, -13.2), ATREIDES_VERDE, Enum.Material.Fabric, Enum.PartType.Block, salaPalacio)
	ArrakisAsentamientos.crearLuz(grupo, "FarolPalacioIzq", palacioBase + Vector3.new(-9, 3.5, 17.5), LUZ_CALIDA, 1.8, 34)
	ArrakisAsentamientos.crearLuz(grupo, "FarolPalacioDer", palacioBase + Vector3.new(9, 3.5, 17.5), LUZ_CALIDA, 1.8, 34)

	-- BASE ATREIDES (brutalista + interior tactico)
	local baseAtrPos = centro + Vector3.new(-62, 0.2, 34)
	local baseAtrCF = CFrame.new(baseAtrPos) * CFrame.Angles(0, math.rad(55), 0)
	local cuartelAtr = crearEdificioBrutalistaInterior(grupo, "BaseAtreides", baseAtrCF, 24, 11, 20, Color3.fromRGB(112, 118, 110), Enum.Material.Slate, PIEDRA_OSCURA, LUZ_CALIDA)
	nuevaForma("EstandarteAtreides", Vector3.new(0.35, 8, 3.0), (baseAtrCF * CFrame.new(-8, 5.2, 10.6)).Position, ATREIDES_VERDE, Enum.Material.Fabric, Enum.PartType.Block, cuartelAtr, baseAtrCF.Rotation)
	nuevaForma("MapaTacticoAtreides", Vector3.new(6.4, 2.2, 3.4), (baseAtrCF * CFrame.new(0, 1.6, -2.5)).Position, OSCURO, Enum.Material.Metal, Enum.PartType.Block, cuartelAtr, baseAtrCF.Rotation)
	nuevaForma("PantallaAtreides", Vector3.new(5.4, 0.22, 2.6), (baseAtrCF * CFrame.new(0, 2.8, -2.5)).Position, ATREIDES_VERDE, Enum.Material.Neon, Enum.PartType.Block, cuartelAtr, baseAtrCF.Rotation, false)

	-- BASE HARKONNEN EN ARRAKEEN (brutalista oscura + interior)
	local baseHarPos = centro + Vector3.new(60, 0.2, 34)
	local baseHarCF = CFrame.new(baseHarPos) * CFrame.Angles(0, math.rad(-55), 0)
	local bastionHar = crearEdificioBrutalistaInterior(grupo, "BaseHarkonnen", baseHarCF, 24, 11, 20, OSCURO, Enum.Material.Basalt, Color3.fromRGB(34, 32, 32), LUZ_NARANJA)
	nuevaForma("EstandarteHarkonnen", Vector3.new(0.35, 8, 3.0), (baseHarCF * CFrame.new(8, 5.2, 10.6)).Position, Color3.fromRGB(48, 28, 26), Enum.Material.Fabric, Enum.PartType.Block, bastionHar, baseHarCF.Rotation)

	-- PUERTO ESPACIAL con rampa, torre de control interior, Ornitoptero y Fragata Atreides
	local puerto = centro + Vector3.new(80, 0, -18)
	nuevaForma("PlataformaPuertoEspacial", Vector3.new(2.4, 88, 88), puerto + Vector3.new(0, 1.2, 0), PIEDRA_OSCURA, Enum.Material.Basalt, Enum.PartType.Cylinder, grupo, CFrame.Angles(0, 0, math.rad(90)))
	ArrakisAsentamientos.crearRampa(grupo, "RampaPuertoEspacial", puerto + Vector3.new(-54, 0.6, 0), puerto + Vector3.new(-43, 2.4, 0), 12, HORMIGON_ARENA, Enum.Material.Limestone)
	crearEdificioBrutalistaInterior(grupo, "TorreControlPuerto", CFrame.new(puerto + Vector3.new(0, 2.4, 35)) * CFrame.Angles(0, math.rad(180), 0), 16, 11, 13, CALIZA, Enum.Material.Limestone, PIEDRA_OSCURA, LUZ_AZUL)
	ArrakisNaves.crearOrnitoptero(grupo, "OrnitopteroArrakeen", puerto + Vector3.new(-16, 2.4, -14), -125, "Arrakeen")
	ArrakisNaves.crearFragataTransporte(grupo, "FragataAtreides", puerto + Vector3.new(12, 2.4, -4), -25, "Atreides")

	-- Estacion de suministros y armeria sobre la plaza elevada (Y = 0.95)
	ArrakisAsentamientos.crearMesaSuministros(grupo, "MesaSuministrosArrakeen", centro + Vector3.new(-13, 0.95, 4), {
		"EspadaAtreides",
		"CantimploraDestiltraje",
		"PistolaMaula",
		"Martilleador",
	})

	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "SpawnArrakeen"
	spawn.Size = Vector3.new(8, 0.6, 8)
	spawn.CFrame = CFrame.lookAt(centro + Vector3.new(0, 1.3, 14), palacioBase + Vector3.new(0, 1.3, 0))
	spawn.Transparency = 1
	spawn.Anchored = true
	spawn.CanCollide = false
	spawn.Neutral = true
	spawn.Parent = grupo

	local puntoArrakeen = CFrame.lookAt(centro + Vector3.new(0, 4.2, 14), palacioBase + Vector3.new(0, 4.2, 0))
	puntos.Arrakeen = puntoArrakeen
	spawnsFaccion.Atreides = puntoArrakeen
	destinosOrni.Arrakeen = CFrame.lookAt(puerto + Vector3.new(-26, 5.5, 2), puerto + Vector3.new(8, 5.5, -4))
end

-- 2) SIETCH TABR: montana de arenisca (sin musgo verde!), cueva abierta, sala comun, agua real y camara Fremen.
function ArrakisAsentamientos.construirSietch(carpeta: Instance, centro: Vector3, puntos: { [string]: CFrame }, spawnsFaccion: { [string]: CFrame })
	local Terrain = workspace.Terrain
	local grupo = Instance.new("Folder")
	grupo.Name = "SietchTabr"
	grupo.Parent = carpeta

	-- Macizo de roca con estratos y acantilados (terreno de verdad, con ruido; nada de bolas lisas)
	TerrenoRocas.macizo(centro + Vector3.new(0, -2, 0), 46, 42, 42, "meseta", 21)
	TerrenoRocas.macizo(centro + Vector3.new(-26, -2, 18), 30, 24, 30, "domo", 22, 25)
	TerrenoRocas.macizo(centro + Vector3.new(26, -2, 16), 28, 24, 28, "domo", 23, -20)

	-- Cueva tallada en la roca: pasillo de entrada irregular y salas
	TerrenoRocas.tallarTunel(centro + Vector3.new(0, 8, -54), centro + Vector3.new(0, 8, -12), 9.8, 24)
	for i, c in {
		{ 0, 10, -2, 16 },
		{ -11, 9, 4, 15 },
		{ 11, 9, 4, 15 },
		{ 0, 10, 13, 16 },
		{ 12, 8, -2, 11 },
	} do
		TerrenoRocas.tallarSala(centro + Vector3.new(c[1], c[2], c[3]), c[4], 30 + i)
	end

	-- Suelo de la cueva bajo losas limpias para que los voxels de terreno nunca entierren los pies de Stilgar ni la mesa
	TerrenoRocas.suelo(centro + Vector3.new(0, 0, -29), 16, 44, centro.Y - 1.2, Enum.Material.Slate)
	TerrenoRocas.suelo(centro + Vector3.new(0, 0, 6), 40, 34, centro.Y - 1.2, Enum.Material.Slate)
	nuevaForma("SueloPasilloSietch", Vector3.new(15, 0.8, 42), centro + Vector3.new(0, 0.2, -26), PIEDRA_SOMBRA, Enum.Material.Slate, Enum.PartType.Block, grupo)
	nuevaForma("SueloSalaSietch", Vector3.new(36, 0.8, 32), centro + Vector3.new(0, 0.2, 6), PIEDRA_SOMBRA, Enum.Material.Slate, Enum.PartType.Block, grupo)

	-- Portico brutalista excavado en la roca
	nuevaCuna("PilonSietchIzq", Vector3.new(4, 14, 6), CFrame.new(centro + Vector3.new(-9, 7, -40)) * CFrame.Angles(0, math.rad(180), 0), HORMIGON_ARENA, Enum.Material.Limestone, grupo)
	nuevaCuna("PilonSietchDer", Vector3.new(4, 14, 6), CFrame.new(centro + Vector3.new(9, 7, -40)) * CFrame.Angles(0, math.rad(180), 0), HORMIGON_ARENA, Enum.Material.Limestone, grupo)
	nuevaForma("DintelEntradaSietch", Vector3.new(22, 3.2, 6), centro + Vector3.new(0, 14, -40), PIEDRA_SOMBRA, Enum.Material.Limestone, Enum.PartType.Block, grupo)

	ArrakisAsentamientos.crearLuz(grupo, "FarolSietchIzq", centro + Vector3.new(-6.5, 4.5, -36), LUZ_CALIDA, 1.6, 30)
	ArrakisAsentamientos.crearLuz(grupo, "FarolSietchDer", centro + Vector3.new(6.5, 4.5, -36), LUZ_CALIDA, 1.6, 30)
	ArrakisAsentamientos.crearLuz(grupo, "FarolPasillo", centro + Vector3.new(0, 8.5, -20), LUZ_CALIDA, 1.7, 34)
	ArrakisAsentamientos.crearLuz(grupo, "FarolSalaComun", centro + Vector3.new(0, 11.5, 6), LUZ_CALIDA, 1.9, 44)

	-- Sala comun Fremen: alfombra tejida, bancos de piedra y depositos de agua sagrados
	nuevaForma("AlfombraSalaComun", Vector3.new(10, 0.12, 16), centro + Vector3.new(-1, 0.66, 3), Color3.fromRGB(124, 68, 42), Enum.Material.Fabric, Enum.PartType.Block, grupo, nil, false)
	nuevaForma("BancoFremenIzq", Vector3.new(2.2, 1.4, 10), centro + Vector3.new(-7.5, 1.3, 4), PIEDRA_SOMBRA, Enum.Material.Limestone, Enum.PartType.Block, grupo)
	local estanque = nuevaForma("EstanqueSagradoAgua", Vector3.new(8.5, 0.4, 14.5), centro + Vector3.new(12, 0.72, 4), AGUA, Enum.Material.Glass, Enum.PartType.Block, grupo)
	estanque.Transparency = 0.2

	for i, zPos in { -2, 9 } do
		local cisterna = nuevaForma("DepositoAgua" .. i, Vector3.new(8.2, 6.8, 6.8), centro + Vector3.new(12.5, 4.7, zPos), AGUA, Enum.Material.Glass, Enum.PartType.Cylinder, grupo, CFrame.Angles(0, 0, math.rad(90)))
		cisterna.Transparency = 0.22
		local luzAgua = Instance.new("PointLight")
		luzAgua.Color = Color3.fromRGB(85, 195, 225)
		luzAgua.Brightness = 1.6
		luzAgua.Range = 26
		luzAgua.Parent = cisterna
	end

	ArrakisAsentamientos.crearMesaSuministros(grupo, "MesaFremenSietch", centro + Vector3.new(0, 0.6, 15), {
		"Crysknife",
		"GanchosMontador",
		"CantimploraDestiltraje",
		"Martilleador",
	})

	local puntoSietch = CFrame.lookAt(centro + Vector3.new(0, 4.0, -22), centro + Vector3.new(0, 4.0, 8))
	puntos.SietchTabr = puntoSietch
	spawnsFaccion.Fremen = puntoSietch
end

-- 3) CANONES DE LA MURALLA ESCUDO: garganta de arenisca sin musgo + puesto de vigilancia interior.
function ArrakisAsentamientos.construirCanones(carpeta: Instance, centro: Vector3, puntos: { [string]: CFrame })
	local Terrain = workspace.Terrain
	local grupo = Instance.new("Folder")
	grupo.Name = "Canyones"
	grupo.Parent = carpeta

	-- Paredes de la Muralla Escudo: dos mesetas alargadas con acantilados y estratos (terreno de verdad)
	TerrenoRocas.macizo(centro + Vector3.new(0, -2, -36), 84, 22, 38, "meseta", 41, 4)
	TerrenoRocas.macizo(centro + Vector3.new(6, -2, 36), 84, 21, 36, "meseta", 42, -3)
	-- Agujas sueltas a la entrada de la garganta
	TerrenoRocas.macizo(centro + Vector3.new(-86, -2, -16), 8, 7, 28, "aguja", 43)
	TerrenoRocas.macizo(centro + Vector3.new(90, -2, 18), 7, 8, 24, "aguja", 44)

	-- Garganta tallada con ruido entre las dos paredes
	TerrenoRocas.tallarTunel(centro + Vector3.new(-80, 7.5, 0), centro + Vector3.new(80, 7.5, 0), 11.5, 45)
	-- Suelo de arena compacta del paso, plano para andar
	-- Hueco limpio en la pared norte para el puesto de vigilancia (que la roca no lo atraviese)
	Terrain:FillBlock(CFrame.new(centro + Vector3.new(-22, 9, -10)), Vector3.new(22, 18, 20), Enum.Material.Air)
	TerrenoRocas.suelo(centro, 160, 15, centro.Y + 0.5, Enum.Material.Sand)
	TerrenoRocas.suelo(centro + Vector3.new(-22, 0, -10), 22, 20, centro.Y + 0.5, Enum.Material.Sand)
	local puesto = crearEdificioBrutalistaInterior(grupo, "PuestoMurallaEscudo", CFrame.new(centro + Vector3.new(-22, 0.5, -10)), 14, 9, 12, HORMIGON_ARENA, Enum.Material.Limestone, PIEDRA_OSCURA, LUZ_CALIDA)
	nuevaForma("ConsolaVigilia", Vector3.new(5, 2.2, 2), centro + Vector3.new(-22, 1.6, -13.5), OSCURO, Enum.Material.Metal, Enum.PartType.Block, puesto)

	ArrakisAsentamientos.crearLuz(grupo, "BalizaCanonOeste", centro + Vector3.new(-64, 4.5, -7), LUZ_CALIDA, 1.4, 28)
	ArrakisAsentamientos.crearLuz(grupo, "BalizaCanonEste", centro + Vector3.new(64, 4.5, 7), LUZ_CALIDA, 1.4, 28)

	puntos.Canyones = CFrame.lookAt(centro + Vector3.new(-48, 4.0, 0), centro + Vector3.new(48, 4.0, 0))
end

-- 4) CAMPOS DE ESPECIA: cristales de melange, Cosechadora con interior, Carryall y pista de ornitoptero.
function ArrakisAsentamientos.construirCampoEspecia(carpeta: Instance, centro: Vector3, puntos: { [string]: CFrame }, destinosOrni: { [string]: CFrame })
	local grupo = Instance.new("Folder")
	grupo.Name = "CamposEspecia"
	grupo.Parent = carpeta

	for i = 1, 18 do
		local x = ((i * 37) % 86) - 43
		local z = ((i * 53) % 70) - 35
		local altura = 1.6 + (i % 4) * 0.55
		nuevaForma(
			"CristalEspecia" .. i,
			Vector3.new(0.65, altura, 0.65),
			centro + Vector3.new(x, altura / 2, z),
			ESPECIA,
			Enum.Material.Neon,
			Enum.PartType.Block,
			grupo,
			CFrame.Angles(math.rad((i % 5) * 4 - 8), math.rad(i * 33), math.rad((i % 3) * 5 - 5))
		)
	end

	local cosechadoraPos = centro + Vector3.new(12, 0, -24)
	ArrakisNaves.crearCosechadoraInterior(grupo, "CosechadoraEspecia", cosechadoraPos)
	ArrakisNaves.crearCarryall(grupo, "CarryallEspecia", centro + Vector3.new(16, 0, -20), 25)

	local pista = centro + Vector3.new(-40, 0, 20)
	nuevaForma("PlataformaCampoEspecia", Vector3.new(1.4, 36, 36), pista + Vector3.new(0, 0.7, 0), PIEDRA_OSCURA, Enum.Material.Basalt, Enum.PartType.Cylinder, grupo, CFrame.Angles(0, 0, math.rad(90)))
	ArrakisAsentamientos.crearRampa(grupo, "RampaCampoEspecia", pista + Vector3.new(25, 0, 0), pista + Vector3.new(17, 1.4, 0), 9, HORMIGON_ARENA, Enum.Material.Limestone)
	ArrakisNaves.crearOrnitoptero(grupo, "OrnitopteroEspecia", pista + Vector3.new(-3, 1.4, 0), 90, "CamposEspecia")

	ArrakisAsentamientos.crearMesaSuministros(grupo, "MesaCampoEspecia", centro + Vector3.new(-12, 0.1, 10), {
		"FrascoEspecia",
		"Martilleador",
	})

	puntos.CamposEspecia = CFrame.lookAt(centro + Vector3.new(-16, 4.0, 22), cosechadoraPos + Vector3.new(0, 5, 0))
	destinosOrni.CamposEspecia = CFrame.lookAt(pista + Vector3.new(10, 4.5, 0), cosechadoraPos + Vector3.new(0, 4.5, 0))
end

-- 5) CARTHAG (INSTALACIONES HARKONNEN): fundicion brutalista oscura interior + exterior, torres de forja y Transporte Harkonnen.
function ArrakisAsentamientos.construirCarthag(carpeta: Instance, centro: Vector3, puntos: { [string]: CFrame }, spawnsFaccion: { [string]: CFrame }, destinosOrni: { [string]: CFrame })
	local grupo = Instance.new("Folder")
	grupo.Name = "InstalacionesHarkonnen"
	grupo.Parent = carpeta

	nuevaForma("PlataformaIndustrialCarthag", Vector3.new(86, 0.8, 76), centro + Vector3.new(0, 0.4, 0), Color3.fromRGB(46, 44, 44), Enum.Material.Basalt, Enum.PartType.Block, grupo)

	local fundicionPos = centro + Vector3.new(-10, 0.8, -14)
	local fundicion = crearEdificioBrutalistaInterior(grupo, "FundicionCarthag", CFrame.new(fundicionPos), 30, 13, 24, OSCURO, Enum.Material.Basalt, Color3.fromRGB(34, 32, 32), LUZ_NARANJA)
	nuevaForma("NucleoForja", Vector3.new(5.5, 7.8, 5.5), fundicionPos + Vector3.new(0, 4.4, -4.5), LUZ_NARANJA, Enum.Material.Neon, Enum.PartType.Block, fundicion)
	nuevaForma("ConsolaHarkonnenIzq", Vector3.new(4.5, 2.4, 2.2), fundicionPos + Vector3.new(-8, 1.8, 2), PIEDRA_OSCURA, Enum.Material.Metal, Enum.PartType.Block, fundicion)
	nuevaForma("ConsolaHarkonnenDer", Vector3.new(4.5, 2.4, 2.2), fundicionPos + Vector3.new(8, 1.8, 2), PIEDRA_OSCURA, Enum.Material.Metal, Enum.PartType.Block, fundicion)

	for i, c in {
		{ -32, -24, 12, 30, 12 },
		{ 28, -24, 12, 28, 12 },
		{ -34, 18, 10, 22, 10 },
		{ 32, 18, 11, 25, 11 },
	} do
		crearMonolitoBrutalista(grupo, "TorreForjaCarthag" .. i, centro + Vector3.new(c[1], 0.8, c[2]), c[3], c[4], c[5], OSCURO, Enum.Material.Basalt, 0)
		ArrakisAsentamientos.crearLuz(grupo, "ForjaCarthag" .. i, centro + Vector3.new(c[1], c[4] + 2.5, c[2]), LUZ_NARANJA, 1.6, 34)
	end

	ArrakisNaves.crearFragataTransporte(grupo, "TransporteHarkonnen", centro + Vector3.new(28, 0.8, 4), -160, "Harkonnen")

	local pista = centro + Vector3.new(-22, 0.8, 46)
	nuevaForma("PlataformaCarthag", Vector3.new(1.4, 36, 36), pista + Vector3.new(0, 0.7, 0), OSCURO, Enum.Material.Basalt, Enum.PartType.Cylinder, grupo, CFrame.Angles(0, 0, math.rad(90)))
	ArrakisAsentamientos.crearRampa(grupo, "RampaCarthag", pista + Vector3.new(0, 0, -25), pista + Vector3.new(0, 1.4, -17), 9, PIEDRA_OSCURA, Enum.Material.Metal)
	ArrakisNaves.crearOrnitoptero(grupo, "OrnitopteroCarthag", pista + Vector3.new(0, 1.4, 2), 180, "InstalacionesHarkonnen", "Harkonnen")

	ArrakisAsentamientos.crearMesaSuministros(grupo, "MesaCarthag", centro + Vector3.new(-20, 0.8, 16), {
		"PistolaMaula",
		"FrascoEspecia",
		"CantimploraDestiltraje",
		"Martilleador",
	})

	local puntoCarthag = CFrame.lookAt(centro + Vector3.new(-8, 4.2, 22), fundicionPos + Vector3.new(0, 4.2, 0))
	puntos.InstalacionesHarkonnen = puntoCarthag
	spawnsFaccion.Harkonnen = puntoCarthag
	destinosOrni.InstalacionesHarkonnen = CFrame.lookAt(pista + Vector3.new(0, 4.5, -10), fundicionPos + Vector3.new(0, 4.5, 0))
end

-- 6) REFUGIOS DEL DESIERTO: tiendas destiladoras con techo inclinado realista e interior habitable.
function ArrakisAsentamientos.construirRefugios(carpeta: Instance, centro: Vector3, puntos: { [string]: CFrame })
	local grupo = Instance.new("Folder")
	grupo.Name = "Refugios"
	grupo.Parent = carpeta

	nuevaForma("SueloCampamento", Vector3.new(62, 0.6, 32), centro + Vector3.new(0, 0.3, 0), CALIZA, Enum.Material.Limestone, Enum.PartType.Block, grupo)

	for i = 1, 4 do
		local x = (i - 2.5) * 14
		local base = centro + Vector3.new(x, 0.6, -2)
		-- Tienda de arco de lona (forma redonda de tunel, entrada abierta), hecha con tiras curvadas
		local radioTienda = 4.6
		local cuerda = 2 * radioTienda * math.sin(math.rad(15)) + 0.25
		for k = 0, 6 do
			local ang = math.rad(k * 30)
			local pos = base + Vector3.new(math.cos(ang) * radioTienda, math.sin(ang) * radioTienda, 0)
			nuevaForma("RefugioLona" .. i .. "_" .. k, Vector3.new(0.3, cuerda, 8.6), pos, if k % 2 == 0 then TELA_REFUGIO else Color3.fromRGB(98, 72, 48), Enum.Material.Fabric, Enum.PartType.Block, grupo, CFrame.Angles(0, 0, ang))
		end
		-- Fondo en semicirculo (disco medio enterrado)
		nuevaForma("RefugioFondo" .. i, Vector3.new(0.3, radioTienda * 2.1, radioTienda * 2.1), base + Vector3.new(0, 0, -4.3), TELA_REFUGIO, Enum.Material.Fabric, Enum.PartType.Cylinder, grupo, CFrame.Angles(0, math.rad(90), 0))
		nuevaForma("Colchoneta" .. i, Vector3.new(2.8, 0.25, 5.6), base + Vector3.new(-1.8, 0.15, -0.5), Color3.fromRGB(132, 98, 66), Enum.Material.Fabric, Enum.PartType.Block, grupo)
		ArrakisAsentamientos.crearLuz(grupo, "LuzRefugio" .. i, base + Vector3.new(0, 3.4, -2), LUZ_CALIDA, 1.3, 22)
	end

	ArrakisAsentamientos.crearMesaSuministros(grupo, "MesaRefugios", centro + Vector3.new(0, 0.6, 10), {
		"CantimploraDestiltraje",
		"FrascoEspecia",
		"Martilleador",
	})

	puntos.Refugios = CFrame.lookAt(centro + Vector3.new(0, 4.0, 17), centro + Vector3.new(0, 4.0, -2))
end

-- 7) ZONA DE ATERRIZAJE CENTRAL: plataforma asfaltada, 4 rampas, torre de control brutalista interior, Ornitoptero y Carguero.
function ArrakisAsentamientos.construirZonaAterrizaje(carpeta: Instance, centro: Vector3, puntos: { [string]: CFrame }, destinosOrni: { [string]: CFrame })
	local grupo = Instance.new("Folder")
	grupo.Name = "ZonaAterrizaje"
	grupo.Parent = carpeta

	nuevaForma("AnilloAterrizaje", Vector3.new(0.8, 64, 64), centro + Vector3.new(0, 0.4, 0), COBRE, Enum.Material.Metal, Enum.PartType.Cylinder, grupo, CFrame.Angles(0, 0, math.rad(90)))
	nuevaForma("PlataformaAterrizaje", Vector3.new(1.6, 56, 56), centro + Vector3.new(0, 0.8, 0), PIEDRA_OSCURA, Enum.Material.Basalt, Enum.PartType.Cylinder, grupo, CFrame.Angles(0, 0, math.rad(90)))

	ArrakisAsentamientos.crearRampa(grupo, "RampaNorte", centro + Vector3.new(0, 0, -37), centro + Vector3.new(0, 1.6, -27), 10, HORMIGON_ARENA, Enum.Material.Limestone)
	ArrakisAsentamientos.crearRampa(grupo, "RampaSur", centro + Vector3.new(0, 0, 37), centro + Vector3.new(0, 1.6, 27), 10, HORMIGON_ARENA, Enum.Material.Limestone)
	ArrakisAsentamientos.crearRampa(grupo, "RampaOeste", centro + Vector3.new(-37, 0, 0), centro + Vector3.new(-27, 1.6, 0), 10, HORMIGON_ARENA, Enum.Material.Limestone)
	ArrakisAsentamientos.crearRampa(grupo, "RampaEste", centro + Vector3.new(37, 0, 0), centro + Vector3.new(27, 1.6, 0), 10, HORMIGON_ARENA, Enum.Material.Limestone)

	for i = 1, 8 do
		local ang = i * math.pi / 4
		ArrakisAsentamientos.crearLuz(grupo, "BalizaAterrizaje" .. i, centro + Vector3.new(math.cos(ang) * 27.5, 2.2, math.sin(ang) * 27.5), LUZ_CALIDA, 1.1, 24)
	end

	local torrePos = centro + Vector3.new(-16, 1.6, -14)
	local torre = crearEdificioBrutalistaInterior(grupo, "TorreControlCentral", CFrame.new(torrePos) * CFrame.Angles(0, math.rad(35), 0), 15, 10, 13, CALIZA, Enum.Material.Limestone, PIEDRA_OSCURA, LUZ_AZUL)
	nuevaForma("ConsolaRutas", Vector3.new(6, 2.2, 2.2), (CFrame.new(torrePos) * CFrame.Angles(0, math.rad(35), 0) * CFrame.new(0, 1.6, -2.5)).Position, OSCURO, Enum.Material.Metal, Enum.PartType.Block, torre)

	ArrakisNaves.crearOrnitoptero(grupo, "OrnitopteroCentral", centro + Vector3.new(10, 1.6, -6), -45, "ZonaAterrizaje", "Atreides")
	ArrakisNaves.crearNaveVtolPBR(grupo, "LanzaderaVTOL", centro + Vector3.new(-14, 1.6, 12), 135, "ZonaAterrizaje")
	ArrakisNaves.crearFragataTransporte(grupo, "CargueroEspecia", centro + Vector3.new(54, 0, 26), -135, "Carguero")

	local puntoZona = CFrame.lookAt(centro + Vector3.new(-12, 4.5, 14), centro + Vector3.new(8, 4.5, -2))
	puntos.ZonaAterrizaje = puntoZona
	destinosOrni.ZonaAterrizaje = puntoZona
end

return ArrakisAsentamientos
