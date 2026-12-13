-- NPC realistas R15 de Dune (8 en total, < 29) con dialogos escritos en espanol y ProximityPrompt [F] sin bloqueos.
local Players = game:GetService("Players")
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
	colorPiel: Color3,
	colorTorso: Color3,
	colorPiernas: Color3,
	colorAcento: Color3,
	dialogo: string,
}

local LISTA_NPC: { DefinicionNPC } = {
	{
		id = "OficialAtreides",
		nombre = "Oficial Atreides",
		faccion = "Atreides",
		lugar = "Arrakeen",
		desplazamiento = Vector3.new(5, 0.95, -18),
		mirarHacia = Vector3.new(0, 0.95, 14),
		colorPiel = Color3.fromRGB(216, 174, 142),
		colorTorso = Color3.fromRGB(54, 82, 64),
		colorPiernas = Color3.fromRGB(36, 42, 38),
		colorAcento = Color3.fromRGB(186, 148, 76),
		dialogo = "Bienvenido a Arrakeen. Revisa la mesa de suministros de la plaza (pulsa E para coger equipo) y explora el Palacio o el Puerto Espacial.",
	},
	{
		id = "IntendenteArrakeen",
		nombre = "Intendente de Suministros",
		faccion = "Atreides",
		lugar = "Arrakeen",
		desplazamiento = Vector3.new(-13, 0.95, 8.5),
		mirarHacia = Vector3.new(-13, 0.95, 4),
		colorPiel = Color3.fromRGB(198, 152, 118),
		colorTorso = Color3.fromRGB(88, 76, 62),
		colorPiernas = Color3.fromRGB(52, 46, 40),
		colorAcento = Color3.fromRGB(142, 92, 52),
		dialogo = "Acercate a cualquier objeto de la mesa y pulsa E para equiparlo en tu mano: Crysknife, Cantimplora del destiltraje, Frasco de especia o Martilleador.",
	},
	{
		id = "PilotoOrnitoptero",
		nombre = "Piloto de Ornitoptero",
		faccion = "Atreides",
		lugar = "ZonaAterrizaje",
		desplazamiento = Vector3.new(-8, 1.6, 5),
		mirarHacia = Vector3.new(-12, 1.6, 14),
		colorPiel = Color3.fromRGB(210, 166, 134),
		colorTorso = Color3.fromRGB(76, 82, 76),
		colorPiernas = Color3.fromRGB(44, 46, 44),
		colorAcento = Color3.fromRGB(162, 112, 58),
		dialogo = "Desde el Mapa puedes teletransportarte con un clic a cualquier asentamiento, o usar la consola del ornitoptero con F.",
	},
	{
		id = "VigiliaRefugio",
		nombre = "Vigia del Refugio",
		faccion = "Fremen",
		lugar = "Refugios",
		desplazamiento = Vector3.new(7, 0.6, 10),
		mirarHacia = Vector3.new(0, 0.6, 17),
		colorPiel = Color3.fromRGB(178, 132, 98),
		colorTorso = Color3.fromRGB(98, 76, 54),
		colorPiernas = Color3.fromRGB(58, 46, 36),
		colorAcento = Color3.fromRGB(74, 172, 235),
		dialogo = "Las tiendas destiladoras protegen del calor extremo. Lleva siempre una cantimplora antes de cruzar hacia Carthag o el Mar de Dunas.",
	},
	{
		id = "ExploradorCanones",
		nombre = "Explorador de la Muralla",
		faccion = "Fremen",
		lugar = "Canyones",
		desplazamiento = Vector3.new(-32, 0.5, -3),
		mirarHacia = Vector3.new(-10, 0.5, 0),
		colorPiel = Color3.fromRGB(168, 122, 92),
		colorTorso = Color3.fromRGB(108, 86, 62),
		colorPiernas = Color3.fromRGB(62, 50, 38),
		colorAcento = Color3.fromRGB(74, 172, 235),
		dialogo = "La Muralla Escudo frena a los gusanos de arena. Al oeste espera Sietch Tabr; al este se extiende el Mar de Dunas.",
	},
	{
		id = "GuiaFremen",
		nombre = "Guia Fremen",
		faccion = "Fremen",
		lugar = "SietchTabr",
		desplazamiento = Vector3.new(5, 0.6, 4),
		mirarHacia = Vector3.new(0, 0.6, -18),
		colorPiel = Color3.fromRGB(172, 126, 94),
		colorTorso = Color3.fromRGB(76, 60, 48),
		colorPiernas = Color3.fromRGB(46, 38, 32),
		colorAcento = Color3.fromRGB(78, 182, 245),
		dialogo = "El agua de Sietch Tabr pertenece a la tribu. Coge un Crysknife o un Martilleador de la mesa y camina sin ritmo en el desierto profundo.",
	},
	{
		id = "OteadorEspecia",
		nombre = "Oteador de Especia",
		faccion = "Atreides",
		lugar = "CamposEspecia",
		desplazamiento = Vector3.new(-6, 0.2, 14),
		mirarHacia = Vector3.new(-16, 0.2, 22),
		colorPiel = Color3.fromRGB(204, 158, 122),
		colorTorso = Color3.fromRGB(116, 96, 70),
		colorPiernas = Color3.fromRGB(58, 50, 42),
		colorAcento = Color3.fromRGB(232, 162, 54),
		dialogo = "Puedes subir por la rampa trasera de la Cosechadora para ver su cabina interior. Vigila tu ritmo sobre la arena abierta.",
	},
	{
		id = "CapatazCarthag",
		nombre = "Capataz de Carthag",
		faccion = "Harkonnen",
		lugar = "InstalacionesHarkonnen",
		desplazamiento = Vector3.new(-3, 0.8, 16),
		mirarHacia = Vector3.new(-8, 0.8, 22),
		colorPiel = Color3.fromRGB(224, 218, 214),
		colorTorso = Color3.fromRGB(36, 34, 36),
		colorPiernas = Color3.fromRGB(26, 24, 26),
		colorAcento = Color3.fromRGB(232, 118, 48),
		dialogo = "La fundicion de Carthag nunca descansa. Entra por las compuertas principales o inspecciona el Transporte Harkonnen en la plataforma.",
	},
}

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
		if desc:IsA("LuaSourceContainer") then
			desc:Destroy()
		elseif desc:IsA("BasePart") then
			desc.Anchored = true
		end
	end
	return clon
end

-- Crea un personaje humanoide R15 proporcionado y vestido segun faccion (nada de cubos tipo Minecraft).
local function construirHumanoideR15(def: DefinicionNPC, baseCF: CFrame): (Model?, BasePart?)
	local desc = Instance.new("HumanoidDescription")
	desc.BodyTypeScale = 0.72
	desc.ProportionScale = 0.55
	desc.HeightScale = 1.04
	desc.WidthScale = 0.96
	desc.DepthScale = 0.94
	desc.HeadScale = 0.94

	desc.HeadColor = def.colorPiel
	desc.TorsoColor = def.colorTorso
	desc.LeftArmColor = def.colorTorso
	desc.RightArmColor = def.colorTorso
	desc.LeftLegColor = def.colorPiernas
	desc.RightLegColor = def.colorPiernas

	local ok, modelo = pcall(function()
		return Players:CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R15)
	end)
	if not (ok and modelo and modelo:IsA("Model")) then
		return nil, nil
	end

	modelo.Name = def.id
	local hum = modelo:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	end

	for _, d in modelo:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = (d.Name == "HumanoidRootPart")
			d.Material = if d.Name == "Head" then Enum.Material.SmoothPlastic else Enum.Material.Fabric
		end
	end

	local raiz = modelo:FindFirstChild("HumanoidRootPart") :: BasePart?
	local torso = (modelo:FindFirstChild("UpperTorso") or raiz) :: BasePart?
	if raiz then
		modelo.PrimaryPart = raiz
		-- Elevar ligeramente sobre la base para que los pies apoyen en el suelo exacto
		local _, size = modelo:GetBoundingBox()
		modelo:PivotTo(baseCF * CFrame.new(0, size.Y / 2, 0))
	end

	-- Capa ligera de tela acorde a la faccion (detalle realista sin bloques toscos)
	if torso then
		local capa = Instance.new("Part")
		capa.Name = "CapaFaccion"
		capa.Size = Vector3.new(1.55, 2.75, 0.1)
		capa.Color = def.colorTorso:Lerp(Color3.new(0, 0, 0), 0.2)
		capa.Material = Enum.Material.Fabric
		capa.Anchored = true
		capa.CanCollide = false
		capa.CFrame = torso.CFrame * CFrame.new(0, -0.75, 0.58) * CFrame.Angles(math.rad(6), 0, 0)
		capa.Parent = modelo

		local insignia = Instance.new("Part")
		insignia.Name = "InsigniaFaccion"
		insignia.Size = Vector3.new(0.45, 0.45, 0.08)
		insignia.Color = def.colorAcento
		insignia.Material = Enum.Material.Metal
		insignia.Anchored = true
		insignia.CanCollide = false
		insignia.CFrame = torso.CFrame * CFrame.new(0, 0.25, -0.45)
		insignia.Parent = modelo
	end

	return modelo, (torso or raiz)
end

local function agregarEtiquetaYPrompt(ancla: BasePart, def: DefinicionNPC, dialogoRemote: RemoteEvent, campana: any)
	local cartel = Instance.new("BillboardGui")
	cartel.Name = "NombreNPC"
	cartel.Size = UDim2.fromOffset(210, 44)
	cartel.StudsOffset = Vector3.new(0, 3.4, 0)
	cartel.MaxDistance = 48
	cartel.AlwaysOnTop = false
	cartel.Parent = ancla

	local texto = Instance.new("TextLabel")
	texto.Size = UDim2.fromScale(1, 1)
	texto.BackgroundColor3 = Color3.fromRGB(20, 16, 12)
	texto.BackgroundTransparency = 0.25
	texto.TextColor3 = Color3.fromRGB(242, 212, 152)
	texto.Font = Enum.Font.Jura
	texto.TextSize = 15
	texto.Text = def.nombre .. "  ·  " .. def.faccion
	texto.Parent = cartel

	local esquinas = Instance.new("UICorner")
	esquinas.CornerRadius = UDim.new(0, 8)
	esquinas.Parent = texto

	local borde = Instance.new("UIStroke")
	borde.Color = def.colorAcento
	borde.Thickness = 1.2
	borde.Transparency = 0.35
	borde.Parent = texto

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "HablarNPC"
	prompt.ActionText = "Hablar"
	prompt.ObjectText = def.nombre
	prompt.KeyboardKeyCode = Enum.KeyCode.F
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 15
	prompt.RequiresLineOfSight = false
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
				modelo, ancla = construirHumanoideR15(def, baseCF)
			end

			if modelo and ancla then
				modelo.Parent = carpeta
				agregarEtiquetaYPrompt(ancla, def, dialogoRemote, campana)
				creados += 1
			end
		end
	end

	print("[Dune] NPC R15 cargados:", creados)
end

return NPCServidor
