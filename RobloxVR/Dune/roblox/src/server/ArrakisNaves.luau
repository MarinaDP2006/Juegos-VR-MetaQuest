-- Constructores de naves de Dune (exterior e interior transitable): ornitopteros, fragatas, cargueros, carryall y cosechadora.
local CollectionService = game:GetService("CollectionService")

local ArrakisNaves = {}

local OSCURO = Color3.fromRGB(42, 40, 38)
local PIEDRA = Color3.fromRGB(108, 97, 82)
local COBRE = Color3.fromRGB(142, 88, 52)
local METAL_ATREIDES = Color3.fromRGB(88, 96, 90)
local METAL_HARKONNEN = Color3.fromRGB(38, 36, 38)
local METAL_CARGUERO = Color3.fromRGB(116, 102, 82)
local CRISTAL = Color3.fromRGB(36, 52, 60)
local LUZ_CALIDA = Color3.fromRGB(255, 198, 124)
local LUZ_AZUL = Color3.fromRGB(95, 190, 255)
local LUZ_NARANJA = Color3.fromRGB(255, 140, 58)
local ESPECIA = Color3.fromRGB(224, 154, 54)

local function crearParteLocal(
	modelo: Instance,
	origen: CFrame,
	nombre: string,
	tamano: Vector3,
	offset: Vector3,
	color: Color3,
	material: Enum.Material,
	rotLocal: CFrame?,
	colision: boolean?
): Part
	local cf = origen * CFrame.new(offset) * (rotLocal or CFrame.new())
	local p = Instance.new("Part")
	p.Name = nombre
	p.Size = tamano
	p.CFrame = cf
	p.Color = color
	p.Material = material
	p.Anchored = true
	p.CanCollide = if colision == nil then true else colision
	p.CastShadow = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = modelo
	return p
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
	-- WedgePart sube de -Z (bajo) a +Z (alto)
	w.CFrame = CFrame.lookAt(centro, centro - dir)
	w.Parent = modelo
	return w
end

local function crearLuzLocal(modelo: Instance, origen: CFrame, nombre: string, offset: Vector3, color: Color3, brillo: number, rango: number)
	local tira = crearParteLocal(modelo, origen, nombre, Vector3.new(1.8, 0.25, 0.5), offset, color, Enum.Material.Neon, nil, false)
	tira.CastShadow = false
	local luz = Instance.new("PointLight")
	luz.Color = color
	luz.Brightness = brillo
	luz.Range = rango
	luz.Parent = tira
end

-- 1) Ornitoptero de Arrakis con cabina detallada y consola interactiva de viaje.
function ArrakisNaves.crearOrnitoptero(padre: Instance, nombre: string, centroBase: Vector3, orientacionY: number, origenId: string): Model
	local modelo = Instance.new("Model")
	modelo.Name = nombre
	modelo.Parent = padre

	local origen = CFrame.new(centroBase) * CFrame.Angles(0, math.rad(orientacionY), 0)

	crearParteLocal(modelo, origen, "Fuselaje", Vector3.new(4.4, 2.8, 10.6), Vector3.new(0, 2.8, 0), METAL_ATREIDES, Enum.Material.Metal)
	local cabina = crearParteLocal(modelo, origen, "CabinaCristal", Vector3.new(3.8, 2.2, 4.6), Vector3.new(0, 3.1, -5.8), CRISTAL, Enum.Material.Glass)
	cabina.Transparency = 0.3
	-- Asiento de piloto visible en la cabina
	local asiento = Instance.new("Seat")
	asiento.Name = "AsientoPiloto"
	asiento.Size = Vector3.new(2, 0.5, 2)
	asiento.CFrame = origen * CFrame.new(0, 2.3, -5.2)
	asiento.Color = OSCURO
	asiento.Material = Enum.Material.Fabric
	asiento.Anchored = true
	asiento.Parent = modelo

	crearParteLocal(modelo, origen, "Cola", Vector3.new(1.3, 1.1, 9.2), Vector3.new(0, 3.2, 9.4), Color3.fromRGB(74, 78, 74), Enum.Material.Metal)
	crearParteLocal(modelo, origen, "EstabilizadorCola", Vector3.new(5.0, 0.25, 1.5), Vector3.new(0, 3.6, 13.4), OSCURO, Enum.Material.Metal)

	-- Patines y tren de aterrizaje
	crearParteLocal(modelo, origen, "PatinIzq", Vector3.new(0.45, 0.45, 9.2), Vector3.new(-2.5, 0.25, -0.4), OSCURO, Enum.Material.Metal)
	crearParteLocal(modelo, origen, "PatinDer", Vector3.new(0.45, 0.45, 9.2), Vector3.new(2.5, 0.25, -0.4), OSCURO, Enum.Material.Metal)
	crearParteLocal(modelo, origen, "SoporteIzq", Vector3.new(0.35, 1.8, 0.45), Vector3.new(-2.1, 1.2, -1.6), OSCURO, Enum.Material.Metal)
	crearParteLocal(modelo, origen, "SoporteDer", Vector3.new(0.35, 1.8, 0.45), Vector3.new(2.1, 1.2, -1.6), OSCURO, Enum.Material.Metal)

	-- 4 alas de libelula
	local alas = {
		{ "AlaDelIzq", Vector3.new(-7.6, 3.9, -1.0), CFrame.Angles(0, math.rad(12), math.rad(6)) },
		{ "AlaDelDer", Vector3.new(7.6, 3.9, -1.0), CFrame.Angles(0, math.rad(-12), math.rad(-6)) },
		{ "AlaTrasIzq", Vector3.new(-7.0, 3.8, 2.4), CFrame.Angles(0, math.rad(-10), math.rad(4)) },
		{ "AlaTrasDer", Vector3.new(7.0, 3.8, 2.4), CFrame.Angles(0, math.rad(10), math.rad(-4)) },
	}
	for _, ala in alas do
		crearParteLocal(modelo, origen, ala[1], Vector3.new(12.0, 0.18, 1.4), ala[2], Color3.fromRGB(64, 66, 62), Enum.Material.Metal, ala[3])
	end

	-- Consola lateral de viaje
	local consola = crearParteLocal(modelo, origen, "ConsolaVuelo", Vector3.new(1.3, 3.2, 1.3), Vector3.new(-5.0, 1.6, -2.5), COBRE, Enum.Material.Metal)
	consola:SetAttribute("OrigenOrnitoptero", origenId)
	CollectionService:AddTag(consola, "ConsolaOrnitoptero")
	crearLuzLocal(modelo, origen, "LuzConsola", Vector3.new(-5.0, 3.35, -2.5), LUZ_AZUL, 1.2, 14)

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "VolarOrnitoptero"
	prompt.ActionText = "Viajar en ornitoptero"
	prompt.ObjectText = "Ornitoptero (" .. origenId .. ")"
	prompt.KeyboardKeyCode = Enum.KeyCode.F
	prompt.HoldDuration = 0.15
	prompt.MaxActivationDistance = 14
	prompt.RequiresLineOfSight = false
	prompt.Parent = consola

	return modelo
end

-- 2) Nave de transporte / fragata monumental con rampa de embarque, bodega interior y puente de mando caminable.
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
	local colorInterior = colorCasco:Lerp(Color3.fromRGB(165, 160, 148), 0.25)

	-- Patas de aterrizaje
	for _, pos in {
		Vector3.new(-8.5, 1.3, -10),
		Vector3.new(8.5, 1.3, -10),
		Vector3.new(-8.5, 1.3, 10),
		Vector3.new(8.5, 1.3, 10),
	} do
		crearParteLocal(modelo, origen, "TrenAterrizaje", Vector3.new(2.2, 2.6, 2.2), pos, OSCURO, Enum.Material.Metal)
	end

	-- Cubierta interior caminable (altura Y = 2.6)
	crearParteLocal(modelo, origen, "SueloBodega", Vector3.new(16, 0.6, 30), Vector3.new(0, 2.3, 0), OSCURO, Enum.Material.DiamondPlate)

	-- Rampa de embarque abierta en la popa (Z = +15 a +24) para subir andando sin saltar
	crearRampaLocal(modelo, origen, "RampaEmbarque", Vector3.new(0, 0, 24), Vector3.new(0, 2.6, 15), 8.4, PIEDRA, Enum.Material.DiamondPlate)

	-- Paredes laterales del casco (interior hueco de 14 studs de ancho y 8.5 de alto)
	crearParteLocal(modelo, origen, "CascoIzq", Vector3.new(1.2, 9.0, 30), Vector3.new(-7.4, 7.1, 0), colorCasco, Enum.Material.Metal)
	crearParteLocal(modelo, origen, "CascoDer", Vector3.new(1.2, 9.0, 30), Vector3.new(7.4, 7.1, 0), colorCasco, Enum.Material.Metal)
	crearParteLocal(modelo, origen, "TechoCasco", Vector3.new(16.6, 1.0, 31), Vector3.new(0, 11.6, 0), colorCasco, Enum.Material.Metal)

	-- Popa con compuerta abierta (hueco central de 8.4 x 7.5 para entrar a la nave)
	crearParteLocal(modelo, origen, "PopaIzq", Vector3.new(3.8, 9.0, 1.2), Vector3.new(-5.7, 7.1, 14.4), colorCasco, Enum.Material.Metal)
	crearParteLocal(modelo, origen, "PopaDer", Vector3.new(3.8, 9.0, 1.2), Vector3.new(5.7, 7.1, 14.4), colorCasco, Enum.Material.Metal)
	crearParteLocal(modelo, origen, "DintelCompuerta", Vector3.new(8.6, 1.8, 1.2), Vector3.new(0, 10.7, 14.4), COBRE, Enum.Material.Metal)

	-- Proa panoramica del puente de mando con ventana al desierto
	crearParteLocal(modelo, origen, "ProaBaja", Vector3.new(15.2, 3.2, 1.2), Vector3.new(0, 4.2, -14.4), colorCasco, Enum.Material.Metal)
	local ventanal = crearParteLocal(modelo, origen, "VentanalPuente", Vector3.new(13.6, 4.4, 0.5), Vector3.new(0, 8.0, -14.4), CRISTAL, Enum.Material.Glass)
	ventanal.Transparency = 0.35
	crearParteLocal(modelo, origen, "ProaAlta", Vector3.new(15.2, 1.4, 1.2), Vector3.new(0, 10.9, -14.4), colorCasco, Enum.Material.Metal)

	-- Blindaje inclinado aerodinamico en flancos y proa (silueta brutalista Dune)
	crearRampaLocal(modelo, origen, "FlancoInclinadoIzq", Vector3.new(-10.8, 2.3, 0), Vector3.new(-7.4, 11.4, 0), 28, colorCasco, Enum.Material.CorrodedMetal)
	crearRampaLocal(modelo, origen, "FlancoInclinadoDer", Vector3.new(10.8, 2.3, 0), Vector3.new(7.4, 11.4, 0), 28, colorCasco, Enum.Material.CorrodedMetal)
	crearRampaLocal(modelo, origen, "MorroInclinado", Vector3.new(0, 2.3, -19.5), Vector3.new(0, 5.5, -14.4), 14.4, colorCasco, Enum.Material.CorrodedMetal)

	-- Motores laterales y brillo de propulsores
	crearParteLocal(modelo, origen, "MotorIzq", Vector3.new(3.4, 4.2, 18), Vector3.new(-9.6, 6.2, 2), colorCasco, Enum.Material.Metal)
	crearParteLocal(modelo, origen, "MotorDer", Vector3.new(3.4, 4.2, 18), Vector3.new(9.6, 6.2, 2), colorCasco, Enum.Material.Metal)
	crearParteLocal(modelo, origen, "AletaDorsal", Vector3.new(1.0, 5.2, 16), Vector3.new(0, 14.5, 4), colorCasco, Enum.Material.Metal)
	crearParteLocal(modelo, origen, "PropulsorIzq", Vector3.new(2.6, 2.6, 0.5), Vector3.new(-9.6, 6.2, 11.2), colorLuz, Enum.Material.Neon, nil, false)
	crearParteLocal(modelo, origen, "PropulsorDer", Vector3.new(2.6, 2.6, 0.5), Vector3.new(9.6, 6.2, 11.2), colorLuz, Enum.Material.Neon, nil, false)

	-- Mobiliario interior: cajas de carga en bodega + consolas en el puente de mando
	crearParteLocal(modelo, origen, "CargaIzq1", Vector3.new(2.4, 2.0, 3.2), Vector3.new(-5.0, 3.6, 6), COBRE, Enum.Material.Metal)
	crearParteLocal(modelo, origen, "CargaIzq2", Vector3.new(2.2, 1.8, 2.8), Vector3.new(-5.0, 3.5, 1.5), PIEDRA, Enum.Material.Metal)
	crearParteLocal(modelo, origen, "CargaDer1", Vector3.new(2.4, 2.2, 3.4), Vector3.new(5.0, 3.7, 5), colorInterior, Enum.Material.Metal)
	crearParteLocal(modelo, origen, "ConsolaPuente", Vector3.new(8.2, 2.4, 2.2), Vector3.new(0, 3.8, -11.5), OSCURO, Enum.Material.Metal)
	crearParteLocal(modelo, origen, "PantallaPuente", Vector3.new(6.8, 1.1, 0.25), Vector3.new(0, 5.2, -12.4), colorLuz, Enum.Material.Neon, nil, false)

	local asientoCapitan = Instance.new("Seat")
	asientoCapitan.Name = "AsientoCapitan"
	asientoCapitan.Size = Vector3.new(2.4, 0.6, 2.4)
	asientoCapitan.CFrame = origen * CFrame.new(0, 3.2, -8.5)
	asientoCapitan.Color = COBRE
	asientoCapitan.Material = Enum.Material.Fabric
	asientoCapitan.Anchored = true
	asientoCapitan.Parent = modelo

	-- Iluminacion interior de la bodega y puente
	crearLuzLocal(modelo, origen, "LuzBodegaPopa", Vector3.new(0, 10.7, 7), LUZ_CALIDA, 1.5, 28)
	crearLuzLocal(modelo, origen, "LuzBodegaCentro", Vector3.new(0, 10.7, -1), LUZ_CALIDA, 1.5, 28)
	crearLuzLocal(modelo, origen, "LuzPuente", Vector3.new(0, 10.7, -10), colorLuz, 1.4, 24)

	return modelo
end

-- 3) Cosechadora de Especia monumental con rampa trasera e interior de sala de tolva y cabina.
function ArrakisNaves.crearCosechadoraInterior(padre: Instance, nombre: string, centroBase: Vector3): Model
	local modelo = Instance.new("Model")
	modelo.Name = nombre
	modelo.Parent = padre

	local origen = CFrame.new(centroBase)

	-- Orugas gigantes laterales
	crearParteLocal(modelo, origen, "OrugaIzq", Vector3.new(4.6, 3.8, 28), Vector3.new(-10.8, 1.9, 0), OSCURO, Enum.Material.Metal)
	crearParteLocal(modelo, origen, "OrugaDer", Vector3.new(4.6, 3.8, 28), Vector3.new(10.8, 1.9, 0), OSCURO, Enum.Material.Metal)

	-- Plataforma interior caminable (Y = 3.2) y rampa trasera de acceso
	crearParteLocal(modelo, origen, "CubiertaInterior", Vector3.new(17, 0.6, 24), Vector3.new(0, 2.9, 0), OSCURO, Enum.Material.DiamondPlate)
	crearRampaLocal(modelo, origen, "RampaCosechadora", Vector3.new(0, 0, 21), Vector3.new(0, 3.2, 12), 7.5, PIEDRA, Enum.Material.DiamondPlate)

	-- Casco hueco (interior de 15 studs de ancho x 7.5 de alto)
	crearParteLocal(modelo, origen, "ParedIzq", Vector3.new(1.2, 8.0, 24), Vector3.new(-8.0, 7.2, 0), PIEDRA, Enum.Material.Metal)
	crearParteLocal(modelo, origen, "ParedDer", Vector3.new(1.2, 8.0, 24), Vector3.new(8.0, 7.2, 0), PIEDRA, Enum.Material.Metal)
	crearParteLocal(modelo, origen, "TechoCasco", Vector3.new(17.6, 1.0, 25), Vector3.new(0, 11.4, 0), PIEDRA, Enum.Material.Metal)

	-- Acceso trasero abierto (7.5 x 7.2)
	crearParteLocal(modelo, origen, "TraseraIzq", Vector3.new(4.8, 8.0, 1.2), Vector3.new(-6.0, 7.2, 11.4), PIEDRA, Enum.Material.Metal)
	crearParteLocal(modelo, origen, "TraseraDer", Vector3.new(4.8, 8.0, 1.2), Vector3.new(6.0, 7.2, 11.4), PIEDRA, Enum.Material.Metal)

	-- Frente con cabina panoramica y boca de succion de especia
	crearParteLocal(modelo, origen, "FrenteBajo", Vector3.new(16.6, 3.4, 1.2), Vector3.new(0, 4.9, -11.4), PIEDRA, Enum.Material.Metal)
	local cristal = crearParteLocal(modelo, origen, "VentanalCosechadora", Vector3.new(14.0, 3.6, 0.5), Vector3.new(0, 8.4, -11.4), CRISTAL, Enum.Material.Glass)
	cristal.Transparency = 0.35
	crearParteLocal(modelo, origen, "BocaSuccion", Vector3.new(14.5, 2.2, 4.2), Vector3.new(0, 1.4, -13.6), COBRE, Enum.Material.Metal)

	-- Interior: tolva central de melange brillando y consolas de control
	crearParteLocal(modelo, origen, "TolvaMelange", Vector3.new(4.5, 6.2, 4.5), Vector3.new(-4.4, 6.3, 2), ESPECIA, Enum.Material.Neon)
	crearParteLocal(modelo, origen, "PanelControlCosecha", Vector3.new(7.0, 2.2, 2.0), Vector3.new(0, 4.3, -8.5), OSCURO, Enum.Material.Metal)
	crearParteLocal(modelo, origen, "RadarEspecia", Vector3.new(5.6, 0.9, 0.25), Vector3.new(0, 5.6, -9.3), LUZ_NARANJA, Enum.Material.Neon, nil, false)
	crearLuzLocal(modelo, origen, "LuzInteriorCosechadora", Vector3.new(0, 10.4, -2), LUZ_CALIDA, 1.6, 28)

	-- Torre superior y baliza de aviso
	crearParteLocal(modelo, origen, "Superestructura", Vector3.new(10, 4.2, 9), Vector3.new(0, 14.0, -3), Color3.fromRGB(71, 79, 79), Enum.Material.Metal)
	crearLuzLocal(modelo, origen, "BalizaCosechadora", Vector3.new(0, 16.6, -3), LUZ_NARANJA, 2.0, 40)

	return modelo
end

-- 4) Nave Carryall de transporte aereo sobre los Campos de Especia.
function ArrakisNaves.crearCarryall(padre: Instance, nombre: string, centroBase: Vector3, orientacionY: number): Model
	local modelo = Instance.new("Model")
	modelo.Name = nombre
	modelo.Parent = padre

	local origen = CFrame.new(centroBase) * CFrame.Angles(0, math.rad(orientacionY), 0)

	crearParteLocal(modelo, origen, "CuerpoCarryall", Vector3.new(9, 4.8, 22), Vector3.new(0, 18, 0), METAL_CARGUERO, Enum.Material.Metal)
	crearParteLocal(modelo, origen, "AlaIzqCarryall", Vector3.new(26, 1.2, 8.5), Vector3.new(-16, 19, -1), Color3.fromRGB(96, 86, 72), Enum.Material.Metal, CFrame.Angles(0, 0, math.rad(-5)))
	crearParteLocal(modelo, origen, "AlaDerCarryall", Vector3.new(26, 1.2, 8.5), Vector3.new(16, 19, -1), Color3.fromRGB(96, 86, 72), Enum.Material.Metal, CFrame.Angles(0, 0, math.rad(5)))
	crearParteLocal(modelo, origen, "GarraIzq", Vector3.new(1.4, 5.5, 2.0), Vector3.new(-4.8, 13.5, 0), OSCURO, Enum.Material.Metal)
	crearParteLocal(modelo, origen, "GarraDer", Vector3.new(1.4, 5.5, 2.0), Vector3.new(4.8, 13.5, 0), OSCURO, Enum.Material.Metal)
	crearLuzLocal(modelo, origen, "FocoCarryall", Vector3.new(0, 15.2, -6), LUZ_CALIDA, 1.6, 45)

	return modelo
end

return ArrakisNaves
