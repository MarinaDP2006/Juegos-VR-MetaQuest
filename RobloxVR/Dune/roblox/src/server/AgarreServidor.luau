-- Agarre y recogida de objetos de Dune: en PC equipa un Tool real en la mano con [E]; en VR mantiene agarre fisico validado.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Shared = ReplicatedStorage:WaitForChild("Dune")
local Config = require(Shared:WaitForChild("Config"))

local AgarreServidor = {}

local ultimaPeticion: { [Player]: number } = {}

local INFO_TOOL = {
	Crysknife = {
		nombre = "Crysknife",
		mensajeCoger = "Has empunado el Crysknife. Haz clic para blandirlo.",
		mensajeUso = "El filo tallado de Shai-Hulud brilla bajo el sol de Arrakis.",
	},
	CantimploraDestiltraje = {
		nombre = "Cantimplora",
		mensajeCoger = "Has recogido la Cantimplora del Destiltraje. Haz clic para beber agua.",
		mensajeUso = "Recuperas fuerzas bebiendo agua fresca del destiltraje.",
	},
	FrascoEspecia = {
		nombre = "FrascoEspecia",
		mensajeCoger = "Has recogido el Frasco de Especia Melange. Haz clic para inspeccionarlo.",
		mensajeUso = "El polvo dorado de melange destella intensamente en tus manos.",
	},
	Martilleador = {
		nombre = "Martilleador",
		mensajeCoger = "Has recogido el Martilleador. Llevalo a las dunas y haz clic para llamar a Shai-Hulud.",
		mensajeUso = "El martilleador golpea la arena con ritmo profundo...",
	},
}

local function crearToolObjeto(tipoObjeto: string, notificacionRemote: RemoteEvent, alUsarMartilleador: ((Player) -> ())?): Tool
	local info = INFO_TOOL[tipoObjeto] or { nombre = tipoObjeto, mensajeUso = "Objeto usado." }
	local tool = Instance.new("Tool")
	tool.Name = info.nombre
	tool.CanBeDropped = true
	tool.RequiresHandle = true
	tool:SetAttribute("TipoObjeto", tipoObjeto)

	local modelos = ServerStorage:FindFirstChild("Modelos")
	local handle: BasePart

	if tipoObjeto == "Crysknife" then
		local cuchilloPBR = modelos and modelos:FindFirstChild("CuchilloPBR")
		local meshOrigen = cuchilloPBR and cuchilloPBR:FindFirstChildWhichIsA("MeshPart", true)
		if meshOrigen then
			local clon = meshOrigen:Clone()
			clon.Name = "Handle"
			clon.Size = Vector3.new(0.18, 1.85, 0.36)
			clon.Color = Color3.fromRGB(234, 228, 208)
			clon.Anchored = false
			clon.CanCollide = false
			clon.Parent = tool
			handle = clon
		else
			local p = Instance.new("Part")
			p.Name = "Handle"
			p.Size = Vector3.new(0.14, 0.22, 1.8)
			p.Color = Color3.fromRGB(234, 228, 208)
			p.Material = Enum.Material.SmoothPlastic
			p.CanCollide = false
			p.Parent = tool
			handle = p
		end
	elseif tipoObjeto == "CantimploraDestiltraje" then
		local p = Instance.new("Part")
		p.Name = "Handle"
		p.Shape = Enum.PartType.Cylinder
		p.Size = Vector3.new(1.05, 0.72, 0.72)
		p.Color = Color3.fromRGB(78, 60, 44)
		p.Material = Enum.Material.Metal
		p.CanCollide = false
		p.Parent = tool
		handle = p
	elseif tipoObjeto == "FrascoEspecia" then
		local p = Instance.new("Part")
		p.Name = "Handle"
		p.Shape = Enum.PartType.Cylinder
		p.Size = Vector3.new(0.95, 0.56, 0.56)
		p.Color = Color3.fromRGB(234, 162, 54)
		p.Material = Enum.Material.Glass
		p.CanCollide = false
		p.Parent = tool
		local luz = Instance.new("PointLight")
		luz.Color = Color3.fromRGB(234, 162, 54)
		luz.Brightness = 0.9
		luz.Range = 8
		luz.Parent = p
		handle = p
	else
		local p = Instance.new("Part")
		p.Name = "Handle"
		p.Shape = Enum.PartType.Cylinder
		p.Size = Vector3.new(1.95, 0.3, 0.3)
		p.Color = Color3.fromRGB(118, 82, 50)
		p.Material = Enum.Material.Wood
		p.CanCollide = false
		p.Parent = tool
		handle = p
	end

	local ultimoUso = 0
	tool.Activated:Connect(function()
		local ahora = os.clock()
		if ahora - ultimoUso < 1.5 then
			return
		end
		ultimoUso = ahora
		local personaje = tool.Parent
		local jugador = personaje and Players:GetPlayerFromCharacter(personaje)
		if not jugador then
			return
		end
		if tipoObjeto == "Martilleador" and alUsarMartilleador then
			alUsarMartilleador(jugador)
		else
			notificacionRemote:FireClient(jugador, {
				tipo = "objeto",
				titulo = info.nombre,
				texto = info.mensajeUso,
			})
		end
	end)

	return tool
end

local function validoFisico(objeto: any): boolean
	return typeof(objeto) == "Instance"
		and objeto:IsA("BasePart")
		and objeto:IsDescendantOf(workspace)
		and CollectionService:HasTag(objeto, Config.Servidor.EtiquetaAgarrable)
		and not objeto.Anchored
end

local function cercaDelJugador(jugador: Player, objeto: BasePart): boolean
	local personaje = jugador.Character
	local raiz = personaje and personaje:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not raiz then
		return false
	end
	return (raiz.Position - objeto.Position).Magnitude <= Config.Servidor.MaxDistanciaAgarre
end

function AgarreServidor.start(remotes: Folder, alAgarrar: ((Player, BasePart) -> ())?, alUsarMartilleador: ((Player) -> ())?)
	local pedir = remotes:WaitForChild("PedirAgarre") :: RemoteEvent
	local soltar = remotes:WaitForChild("Soltar") :: RemoteEvent
	local notificacion = remotes:WaitForChild("NotificacionDune") :: RemoteEvent

	-- 1) Recogida directa con [E] (ProximityPrompt) -> equipa Tool real en la mano del jugador
	local function conectarObjeto(objeto: Instance)
		if not objeto:IsA("BasePart") then
			return
		end
		local prompt = objeto:FindFirstChild("CogerObjeto") :: ProximityPrompt?
		if not prompt then
			return
		end
		prompt.Triggered:Connect(function(jugador)
			local tipoObjeto = tostring(objeto:GetAttribute("TipoObjeto") or objeto.Name)
			local info = INFO_TOOL[tipoObjeto]
			local nombreTool = info and info.nombre or tipoObjeto

			local backpack = jugador:FindFirstChildOfClass("Backpack")
			local personaje = jugador.Character
			local hum = personaje and personaje:FindFirstChildOfClass("Humanoid")

			local existente = (personaje and personaje:FindFirstChild(nombreTool)) or (backpack and backpack:FindFirstChild(nombreTool))
			if existente and existente:IsA("Tool") then
				if hum then
					hum:EquipTool(existente)
				end
			else
				local tool = crearToolObjeto(tipoObjeto, notificacion, alUsarMartilleador)
				if backpack then
					tool.Parent = backpack
				end
				if hum then
					hum:EquipTool(tool)
				end
			end

			if alAgarrar then
				alAgarrar(jugador, objeto)
			end
			notificacion:FireClient(jugador, {
				tipo = "objeto",
				titulo = nombreTool,
				texto = info and info.mensajeCoger or ("Has recogido " .. nombreTool .. "."),
			})
		end)
	end

	for _, obj in CollectionService:GetTagged(Config.Servidor.EtiquetaAgarrable) do
		conectarObjeto(obj)
	end
	CollectionService:GetInstanceAddedSignal(Config.Servidor.EtiquetaAgarrable):Connect(conectarObjeto)

	-- 2) Agarre fisico por red para VR (Meta Quest)
	pedir.OnServerEvent:Connect(function(jugador, objeto)
		local ahora = os.clock()
		if (ultimaPeticion[jugador] or 0) > ahora - 0.1 then
			return
		end
		ultimaPeticion[jugador] = ahora
		if not validoFisico(objeto) or not cercaDelJugador(jugador, objeto) then
			return
		end

		local duenio = objeto:GetAttribute("HeldBy")
		if duenio and duenio ~= jugador.UserId then
			return
		end

		local ok = pcall(function()
			objeto:SetNetworkOwner(jugador)
		end)
		if ok then
			objeto:SetAttribute("HeldBy", jugador.UserId)
			if alAgarrar then
				alAgarrar(jugador, objeto)
			end
		end
	end)

	soltar.OnServerEvent:Connect(function(jugador, objeto)
		if not validoFisico(objeto) or objeto:GetAttribute("HeldBy") ~= jugador.UserId then
			return
		end
		objeto:SetAttribute("HeldBy", nil)
		task.delay(3, function()
			if objeto.Parent and objeto:GetAttribute("HeldBy") == nil then
				pcall(function()
					objeto:SetNetworkOwnershipAuto()
				end)
			end
		end)
	end)

	Players.PlayerRemoving:Connect(function(jugador)
		ultimaPeticion[jugador] = nil
		for _, objeto in CollectionService:GetTagged(Config.Servidor.EtiquetaAgarrable) do
			if objeto:IsA("BasePart") and objeto:GetAttribute("HeldBy") == jugador.UserId then
				objeto:SetAttribute("HeldBy", nil)
				pcall(function()
					objeto:SetNetworkOwnershipAuto()
				end)
			end
		end
	end)
end

return AgarreServidor
