-- NPC de Dune (8 en total, muy por debajo del limite de 29) con dialogos escritos en espanol.
-- Si hay modelos revisados en ServerStorage/Modelos (con Humanoid), se usan tras eliminar todos sus scripts.
-- Si la carpeta esta vacia, crea figuras robot vestidas de personaje fieles al estilo de Dune.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Shared = ReplicatedStorage:WaitForChild("Dune")
local Config = require(Shared:WaitForChild("Config"))

local NPCServidor = {}

type DefinicionNPC = {
	id: string,
	nombre: string,
	faccion: string,
	lugar: string,
	desplazamiento: Vector3,
	mirarHacia: Vector3,
	colorTraje: Color3,
	colorAcento: Color3,
	colorVisor: Color3,
	dialogo: string,
}

local LISTA_NPC: { DefinicionNPC } = {
	{
		id = "OficialAtreides",
		nombre = "Oficial Atreides",
		faccion = "Atreides",
		lugar = "Arrakeen",
		desplazamiento = Vector3.new(4, 0.4, -18),
		mirarHacia = Vector3.new(0, 0.4, 14),
		colorTraje = Color3.fromRGB(68, 94, 76),
		colorAcento = Color3.fromRGB(168, 134, 72),
		colorVisor = Color3.fromRGB(120, 210, 255),
		dialogo = "Arrakeen esta en alerta. Revisa la mesa de suministros de la plaza antes de dirigirte al puerto espacial o a la Zona de Aterrizaje.",
	},
	{
		id = "IntendenteArrakeen",
		nombre = "Intendente de Suministros",
		faccion = "Atreides",
		lugar = "Arrakeen",
		desplazamiento = Vector3.new(-11, 0.4, 8),
		mirarHacia = Vector3.new(-11, 0.4, 4),
		colorTraje = Color3.fromRGB(98, 86, 68),
		colorAcento = Color3.fromRGB(134, 83, 49),
		colorVisor = Color3.fromRGB(90, 185, 255),
		dialogo = "En esta mesa tienes crys, cantimplora del destiltraje, frasco de especia y martilleador. En PC pulsa E para agarrar y soltar; en Quest usa la empunadura.",
	},
	{
		id = "PilotoOrnitoptero",
		nombre = "Piloto de Ornitoptero",
		faccion = "Atreides",
		lugar = "ZonaAterrizaje",
		desplazamiento = Vector3.new(-8, 1.6, 5),
		mirarHacia = Vector3.new(-14, 1.6, 12),
		colorTraje = Color3.fromRGB(84, 88, 82),
		colorAcento = Color3.fromRGB(148, 102, 56),
		colorVisor = Color3.fromRGB(255, 198, 110),
		dialogo = "Usa la consola del ornitoptero para volar entre Arrakeen, la Zona de Aterrizaje, los Campos de Especia y Carthag.",
	},
	{
		id = "VigiliaRefugio",
		nombre = "Vigia del Refugio",
		faccion = "Fremen",
		lugar = "Refugios",
		desplazamiento = Vector3.new(7, 0.3, 9),
		mirarHacia = Vector3.new(0, 0.3, 16),
		colorTraje = Color3.fromRGB(94, 72, 52),
		colorAcento = Color3.fromRGB(61, 41, 28),
		colorVisor = Color3.fromRGB(70, 170, 255),
		dialogo = "Las tiendas protegen del calor seco. Lleva siempre agua del destiltraje antes de cruzar hacia Carthag o el sur.",
	},
	{
		id = "ExploradorCanones",
		nombre = "Explorador de la Muralla",
		faccion = "Fremen",
		lugar = "Canyones",
		desplazamiento = Vector3.new(-30, 0.4, -4),
		mirarHacia = Vector3.new(-10, 0.4, 0),
		colorTraje = Color3.fromRGB(108, 88, 66),
		colorAcento = Color3.fromRGB(70, 52, 38),
		colorVisor = Color3.fromRGB(70, 170, 255),
		dialogo = "Este paso atraviesa la Muralla Escudo. Al oeste espera Sietch Tabr; al este comienza el Mar de Dunas.",
	},
	{
		id = "GuiaFremen",
		nombre = "Guia Fremen",
		faccion = "Fremen",
		lugar = "SietchTabr",
		desplazamiento = Vector3.new(5, 0.5, 4),
		mirarHacia = Vector3.new(0, 0.5, -18),
		colorTraje = Color3.fromRGB(78, 62, 48),
		colorAcento = Color3.fromRGB(52, 92, 112),
		colorVisor = Color3.fromRGB(80, 185, 255),
		dialogo = "El agua de Sietch Tabr sostiene a toda la tribu. Toma un crys o un martilleador y camina sin ritmo cuando pises arena abierta.",
	},
	{
		id = "OteadorEspecia",
		nombre = "Oteador de Especia",
		faccion = "Atreides",
		lugar = "CamposEspecia",
		desplazamiento = Vector3.new(-6, 0, 14),
		mirarHacia = Vector3.new(-16, 0, 22),
		colorTraje = Color3.fromRGB(116, 98, 72),
		colorAcento = Color3.fromRGB(220, 151, 53),
		colorVisor = Color3.fromRGB(255, 190, 90),
		dialogo = "Las cosechadoras levantan nubes de melange, pero el ruido atrae a Shai-Hulud. No corras sin parar sobre la arena.",
	},
	{
		id = "CapatazCarthag",
		nombre = "Capataz de Carthag",
		faccion = "Harkonnen",
		lugar = "InstalacionesHarkonnen",
		desplazamiento = Vector3.new(-8, 0.5, 18),
		mirarHacia = Vector3.new(0, 0.5, 26),
		colorTraje = Color3.fromRGB(44, 42, 42),
		colorAcento = Color3.fromRGB(120, 68, 42),
		colorVisor = Color3.fromRGB(255, 130, 70),
		dialogo = "La maquinaria de Carthag nunca se detiene. Si buscas especia en bruto, vuela desde el muelle hacia los Campos de Especia.",
	},
}

local function crearParte(nombre: string, tamano: Vector3, cf: CFrame, color: Color3, material: Enum.Material, padre: Instance): Part
	local parte = Instance.new("Part")
	parte.Name = nombre
	parte.Size = tamano
	parte.CFrame = cf
	parte.Color = color
	parte.Material = material
	parte.Anchored = true
	parte.CanCollide = false
	parte.CastShadow = true
	parte.TopSurface = Enum.SurfaceType.Smooth
	parte.BottomSurface = Enum.SurfaceType.Smooth
	parte.Parent = padre
	return parte
end

-- Limpia cualquier script de un modelo importado de la Tienda de creadores antes de instanciarlo.
local function buscarModeloRevisado(idNpc: string): Model?
	local carpeta = ServerStorage:FindFirstChild("Modelos")
	if not carpeta then
		return nil
	end
	local plantilla = carpeta:FindFirstChild(idNpc)
	if not (plantilla and plantilla:IsA("Model")) then
		return nil
	end
	local clon = plantilla:Clone()
	for _, desc in clon:GetDescendants() do
		if desc:IsA("BaseScript") then
			desc:Destroy()
		elseif desc:IsA("BasePart") then
			desc.Anchored = true
		end
	end
	return clon
end

-- Construye una figura robot vestida de personaje (estilo First Hand / Dune) si no hay malla importada.
local function construirRobotVestido(def: DefinicionNPC, baseCFrame: CFrame): (Model, BasePart)
	local modelo = Instance.new("Model")
	modelo.Name = def.id

	local juntaColor = Color3.fromRGB(35, 38, 42)
	local metalClaro = Color3.fromRGB(145, 143, 132)

	-- Piernas roboticas y botas
	crearParte("PiernaIzq", Vector3.new(0.55, 2.3, 0.55), baseCFrame * CFrame.new(-0.45, 1.15, 0), def.colorTraje, Enum.Material.Fabric, modelo)
	crearParte("PiernaDer", Vector3.new(0.55, 2.3, 0.55), baseCFrame * CFrame.new(0.45, 1.15, 0), def.colorTraje, Enum.Material.Fabric, modelo)
	crearParte("RodillaIzq", Vector3.new(0.45, 0.45, 0.45), baseCFrame * CFrame.new(-0.45, 1.2, -0.18), juntaColor, Enum.Material.Metal, modelo).Shape = Enum.PartType.Ball
	crearParte("RodillaDer", Vector3.new(0.45, 0.45, 0.45), baseCFrame * CFrame.new(0.45, 1.2, -0.18), juntaColor, Enum.Material.Metal, modelo).Shape = Enum.PartType.Ball

	-- Torso vestido con tunica/destiltraje y cinturon
	local torso = crearParte("Torso", Vector3.new(1.6, 2.1, 0.9), baseCFrame * CFrame.new(0, 3.35, 0), def.colorTraje, Enum.Material.Fabric, modelo)
	torso.CanCollide = true
	crearParte("Pechera", Vector3.new(1.3, 1.2, 0.98), baseCFrame * CFrame.new(0, 3.55, 0), def.colorAcento, Enum.Material.Metal, modelo)
	crearParte("Capa", Vector3.new(1.5, 2.7, 0.16), baseCFrame * CFrame.new(0, 2.9, 0.52), def.colorTraje:Lerp(Color3.new(0, 0, 0), 0.18), Enum.Material.Fabric, modelo)

	-- Brazos articulados
	crearParte("BrazoIzq", Vector3.new(0.42, 1.9, 0.42), baseCFrame * CFrame.new(-1.05, 3.25, 0), def.colorTraje, Enum.Material.Fabric, modelo)
	crearParte("BrazoDer", Vector3.new(0.42, 1.9, 0.42), baseCFrame * CFrame.new(1.05, 3.25, 0), def.colorTraje, Enum.Material.Fabric, modelo)
	crearParte("ManoIzq", Vector3.new(0.36, 0.36, 0.36), baseCFrame * CFrame.new(-1.05, 2.2, 0), metalClaro, Enum.Material.Metal, modelo).Shape = Enum.PartType.Ball
	crearParte("ManoDer", Vector3.new(0.36, 0.36, 0.36), baseCFrame * CFrame.new(1.05, 2.2, 0), metalClaro, Enum.Material.Metal, modelo).Shape = Enum.PartType.Ball

	-- Cabeza robotica con capucha/casco y visor iluminado
	crearParte("Cuello", Vector3.new(0.4, 0.35, 0.4), baseCFrame * CFrame.new(0, 4.55, 0), juntaColor, Enum.Material.Metal, modelo)
	local cabeza = crearParte("Cabeza", Vector3.new(1.05, 1.05, 1.05), baseCFrame * CFrame.new(0, 5.15, 0), metalClaro, Enum.Material.Metal, modelo)
	cabeza.Shape = Enum.PartType.Ball
	crearParte("Capucha", Vector3.new(1.22, 0.65, 1.2), baseCFrame * CFrame.new(0, 5.45, 0.08), def.colorTraje, Enum.Material.Fabric, modelo)
	local visor = crearParte("Visor", Vector3.new(0.76, 0.22, 0.18), baseCFrame * CFrame.new(0, 5.15, -0.48), def.colorVisor, Enum.Material.Neon, modelo)
	visor.CastShadow = false

	modelo.PrimaryPart = torso
	return modelo, torso
end

local function agregarEtiquetaYPrompt(modelo: Model, ancla: BasePart, def: DefinicionNPC, dialogoRemote: RemoteEvent, campana: any)
	local cartel = Instance.new("BillboardGui")
	cartel.Name = "NombreNPC"
	cartel.Size = UDim2.fromOffset(190, 42)
	cartel.StudsOffset = Vector3.new(0, 3.2, 0)
	cartel.MaxDistance = 42
	cartel.AlwaysOnTop = false
	cartel.Parent = ancla

	local texto = Instance.new("TextLabel")
	texto.Size = UDim2.fromScale(1, 1)
	texto.BackgroundColor3 = Color3.fromRGB(24, 20, 16)
	texto.BackgroundTransparency = 0.35
	texto.TextColor3 = Color3.fromRGB(242, 224, 190)
	texto.Font = Enum.Font.GothamSemibold
	texto.TextScaled = true
	texto.Text = def.nombre .. " [" .. def.faccion .. "]"
	texto.Parent = cartel

	local esquinas = Instance.new("UICorner")
	esquinas.CornerRadius = UDim.new(0, 6)
	esquinas.Parent = texto

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "HablarNPC"
	prompt.ActionText = "Hablar"
	prompt.ObjectText = def.nombre
	prompt.KeyboardKeyCode = Enum.KeyCode.F
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 12
	prompt.Parent = ancla

	prompt.Triggered:Connect(function(jugador)
		local textoMision = campana.registrarHablado(jugador, def.id)
		dialogoRemote:FireClient(jugador, {
			npcId = def.id,
			nombre = def.nombre,
			faccion = def.faccion,
			texto = textoMision or def.dialogo,
		})
	end)
end

function NPCServidor.start(remotes: Folder, campana: any)
	local dialogoRemote = remotes:WaitForChild("DialogoNPC") :: RemoteEvent

	local existente = workspace:FindFirstChild("NPCsDune")
	if existente then
		existente:Destroy()
	end
	local carpeta = Instance.new("Folder")
	carpeta.Name = "NPCsDune"
	carpeta.Parent = workspace

	local creados = 0
	for _, def in LISTA_NPC do
		if creados >= Config.MaxNPC then
			break
		end
		local infoLugar = Config.LugaresInfo[def.lugar]
		if infoLugar then
			local pos = infoLugar.centro + def.desplazamiento
			local objetivo = infoLugar.centro + def.mirarHacia
			local baseCF = CFrame.lookAt(pos, Vector3.new(objetivo.X, pos.Y, objetivo.Z))

			local modelo = buscarModeloRevisado(def.id)
			local ancla: BasePart? = nil
			if modelo then
				modelo:PivotTo(baseCF)
				ancla = modelo.PrimaryPart or modelo:FindFirstChildWhichIsA("BasePart")
			else
				modelo, ancla = construirRobotVestido(def, baseCF)
			end

			if modelo and ancla then
				modelo.Parent = carpeta
				agregarEtiquetaYPrompt(modelo, ancla, def, dialogoRemote, campana)
				creados += 1
			end
		end
	end

	print("[Dune] NPC cargados:", creados)
end

return NPCServidor
