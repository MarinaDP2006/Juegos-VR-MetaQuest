-- Agarre y manipulacion de armas y equipo de Dune: Crysknife, Espada Atreides, Pistola Maula, Ganchos, Cantimplora, Especia y Martilleador.
local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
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
		mensajeCoger = "Has empunado el Crysknife sagrado Fremen. Haz clic para blandirlo.",
		mensajeUso = "El filo tallado de un diente de Shai-Hulud corta el aire del desierto.",
	},
	EspadaAtreides = {
		nombre = "EspadaAtreides",
		mensajeCoger = "Has empunado la Espada Ceremonial Atreides. Haz clic para realizar una estocada.",
		mensajeUso = "Ejecutas una estocada precisa segun la escuela de Duncan Idaho y Gurney Halleck.",
	},
	PistolaMaula = {
		nombre = "PistolaMaula",
		mensajeCoger = "Has equipado la Pistola Maula. Haz clic para disparar dardos de resorte.",
		mensajeUso = "Disparas un dardo silencioso de Pistola Maula.",
	},
	GanchosMontador = {
		nombre = "GanchosMontador",
		mensajeCoger = "Has recogido los Ganchos de Montador Fremen. Usalos con un Martilleador en el Mar de Dunas.",
		mensajeUso = "Preparas los Ganchos de Montador para abrir los anillos de Shai-Hulud.",
	},
	CantimploraDestiltraje = {
		nombre = "Cantimplora",
		mensajeCoger = "Has recogido la Cantimplora del Destiltraje. Haz clic para beber agua.",
		mensajeUso = "Recuperas vitalidad bebiendo agua filtrada de tu destiltraje.",
	},
	FrascoEspecia = {
		nombre = "FrascoEspecia",
		mensajeCoger = "Has recogido el Frasco de Especia Melange. Haz clic para inspeccionarlo.",
		mensajeUso = "El aroma a canela y el destello dorado de la melange inundan tus sentidos.",
	},
	Martilleador = {
		nombre = "Martilleador",
		mensajeCoger = "Has recogido el Martilleador. Llevalo al Mar de Dunas y haz clic para convocar a Shai-Hulud.",
		mensajeUso = "El martilleador golpea la arena con ritmo profundo...",
	},
}

local function crearChispasImpacto(posicion: Vector3, colorChispa: Color3)
	local ancla = Instance.new("Part")
	ancla.Name = "ChispasCombate3D"
	ancla.Size = Vector3.new(0.4, 0.4, 0.4)
	ancla.Transparency = 1
	ancla.Anchored = true
	ancla.CanCollide = false
	ancla.CanQuery = false
	ancla.CanTouch = false
	ancla.Position = posicion
	ancla.Parent = workspace

	local chispas = Instance.new("ParticleEmitter")
	chispas.Color = ColorSequence.new(colorChispa, Color3.fromRGB(255, 240, 185))
	chispas.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.45),
		NumberSequenceKeypoint.new(1, 0.05),
	})
	chispas.LightEmission = 1
	chispas.Lifetime = NumberRange.new(0.22, 0.48)
	chispas.Speed = NumberRange.new(12, 28)
	chispas.SpreadAngle = Vector2.new(180, 180)
	chispas.Acceleration = Vector3.new(0, -32, 0)
	chispas.Rate = 0
	chispas.Parent = ancla
	chispas:Emit(24)

	local luz = Instance.new("PointLight")
	luz.Color = colorChispa
	luz.Brightness = 3.2
	luz.Range = 12
	luz.Parent = ancla

	Debris:AddItem(ancla, 0.65)
end

-- Combate cuerpo a cuerpo 3D con Crysknife / Espada Atreides: dana a NPCs o jugadores frente al jugador con chispas Holtzman.
local function golpeCuerpoACuerpo(jugador: Player, dano: number, alcance: number, colorChispa: Color3): string?
	local personaje = jugador.Character
	local raiz = personaje and personaje:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not raiz then
		return nil
	end
	local frente = raiz.CFrame.LookVector
	local golpeado: string? = nil

	local function intentarGolpear(modelo: Model, nombreMostrar: string)
		if modelo == personaje then
			return
		end
		local hum = modelo:FindFirstChildOfClass("Humanoid") or modelo:FindFirstChildWhichIsA("Humanoid", true)
		local rObj = (modelo:FindFirstChild("HumanoidRootPart", true) or modelo.PrimaryPart) :: BasePart?
		if not (hum and hum.Health > 0 and rObj) then
			return
		end
		local delta = rObj.Position - raiz.Position
		if delta.Magnitude <= alcance and delta.Unit:Dot(frente) > 0.2 then
			hum:TakeDamage(dano)
			crearChispasImpacto(rObj.Position + Vector3.new(0, 0.8, 0), colorChispa)
			golpeado = nombreMostrar .. " (-" .. tostring(dano) .. " HP)"
		end
	end

	for _, npc in CollectionService:GetTagged("NPCCombate") do
		if npc:IsA("Model") then
			intentarGolpear(npc, tostring(npc:GetAttribute("NombreNPC") or npc.Name))
		end
	end
	for _, otro in Players:GetPlayers() do
		if otro ~= jugador and otro.Character then
			intentarGolpear(otro.Character, otro.Name)
		end
	end
	return golpeado
end

local function dispararDardoMaula(jugador: Player, handle: BasePart)
	local personaje = jugador.Character
	local raiz = personaje and personaje:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not raiz then
		return
	end
	local dir = raiz.CFrame.LookVector
	local origen = handle.Position + dir * 1.6
	local dardo = Instance.new("Part")
	dardo.Name = "DardoMaula"
	dardo.Size = Vector3.new(0.16, 0.16, 1.4)
	dardo.Color = Color3.fromRGB(242, 188, 92)
	dardo.Material = Enum.Material.Neon
	dardo.CanCollide = false
	dardo.Anchored = false
	dardo.CFrame = CFrame.lookAt(origen, origen + dir * 20)
	dardo.Parent = workspace
	dardo.AssemblyLinearVelocity = dir * 140

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { personaje, dardo }
	local hit = workspace:Raycast(origen, dir * 110, params)
	if hit and hit.Instance then
		local modeloHit = hit.Instance:FindFirstAncestorOfClass("Model")
		local hum = modeloHit and (modeloHit:FindFirstChildOfClass("Humanoid") or modeloHit:FindFirstChildWhichIsA("Humanoid", true))
		if hum and hum.Health > 0 then
			local distancia = (hit.Position - origen).Magnitude
			task.delay(math.clamp(distancia / 140, 0.03, 0.8), function()
				if hum.Parent and hum.Health > 0 then
					hum:TakeDamage(22)
					crearChispasImpacto(hit.Position, Color3.fromRGB(255, 178, 72))
				end
			end)
		end
	end

	Debris:AddItem(dardo, 1.4)
end

local function efectoEstocada(handle: BasePart, colorEstela: Color3)
	local a0 = Instance.new("Attachment")
	a0.Position = Vector3.new(0, 0.8, 0)
	a0.Parent = handle
	local a1 = Instance.new("Attachment")
	a1.Position = Vector3.new(0, -0.8, 0)
	a1.Parent = handle
	local trail = Instance.new("Trail")
	trail.Attachment0 = a0
	trail.Attachment1 = a1
	trail.Color = ColorSequence.new(colorEstela)
	trail.Lifetime = 0.25
	trail.Parent = handle
	Debris:AddItem(trail, 0.45)
	Debris:AddItem(a0, 0.45)
	Debris:AddItem(a1, 0.45)
end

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
			p.Size = Vector3.new(0.14, 0.22, 1.85)
			p.Color = Color3.fromRGB(234, 228, 208)
			p.Material = Enum.Material.SmoothPlastic
			p.CanCollide = false
			p.Parent = tool
			handle = p
		end
	elseif tipoObjeto == "EspadaAtreides" then
		local espadaPBR = modelos and modelos:FindFirstChild("EspadaAtreidesPBR")
		local meshOrigen = espadaPBR and espadaPBR:FindFirstChildWhichIsA("MeshPart", true)
		if meshOrigen then
			local clon = meshOrigen:Clone()
			clon.Name = "Handle"
			clon.Size = Vector3.new(0.22, 3.2, 0.42)
			clon.Anchored = false
			clon.CanCollide = false
			clon.Parent = tool
			handle = clon
		else
			local p = Instance.new("Part")
			p.Name = "Handle"
			p.Size = Vector3.new(0.14, 0.24, 3.0)
			p.Color = Color3.fromRGB(204, 206, 212)
			p.Material = Enum.Material.Metal
			p.CanCollide = false
			p.Parent = tool
			handle = p
		end
	elseif tipoObjeto == "PistolaMaula" then
		local p = Instance.new("Part")
		p.Name = "Handle"
		p.Size = Vector3.new(0.26, 0.56, 1.3)
		p.Color = Color3.fromRGB(48, 46, 50)
		p.Material = Enum.Material.Metal
		p.CanCollide = false
		p.Parent = tool
		handle = p
	elseif tipoObjeto == "GanchosMontador" then
		local p = Instance.new("Part")
		p.Name = "Handle"
		p.Shape = Enum.PartType.Cylinder
		p.Size = Vector3.new(2.2, 0.22, 0.22)
		p.Color = Color3.fromRGB(154, 122, 84)
		p.Material = Enum.Material.Metal
		p.CanCollide = false
		p.Parent = tool
		handle = p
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
		local espera = if tipoObjeto == "PistolaMaula" then 0.45 else 1.1
		if ahora - ultimoUso < espera then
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
		elseif tipoObjeto == "PistolaMaula" then
			dispararDardoMaula(jugador, handle)
		elseif tipoObjeto == "Crysknife" or tipoObjeto == "EspadaAtreides" then
			local colorChispa = if tipoObjeto == "Crysknife" then Color3.fromRGB(112, 206, 255) else Color3.fromRGB(255, 198, 92)
			local dano = if tipoObjeto == "Crysknife" then 30 else 35
			efectoEstocada(handle, colorChispa)
			local impacto = golpeCuerpoACuerpo(jugador, dano, 8.5, colorChispa)
			notificacionRemote:FireClient(jugador, {
				tipo = "objeto",
				titulo = info.nombre,
				texto = if impacto then ("Impacto cuerpo a cuerpo: " .. impacto) else info.mensajeUso,
			})
		elseif tipoObjeto == "CantimploraDestiltraje" then
			local hum = personaje and personaje:FindFirstChildOfClass("Humanoid")
			if hum and hum.Health > 0 then
				hum.Health = math.min(hum.MaxHealth, hum.Health + 25)
			end
			notificacionRemote:FireClient(jugador, {
				tipo = "objeto",
				titulo = info.nombre,
				texto = info.mensajeUso,
			})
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

local function liberarObjeto(objeto: BasePart)
	objeto:SetAttribute("HeldBy", nil)
	pcall(function()
		objeto:SetNetworkOwnershipAuto()
	end)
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

	local function liberarObjetosDelJugador(jugador: Player)
		for _, objeto in CollectionService:GetTagged(Config.Servidor.EtiquetaAgarrable) do
			if objeto:IsA("BasePart") and objeto:GetAttribute("HeldBy") == jugador.UserId then
				liberarObjeto(objeto)
			end
		end
	end

	local function conectarPersonaje(jugador: Player, personaje: Model)
		local humanoide = personaje:FindFirstChildOfClass("Humanoid")
		if humanoide then
			humanoide.Died:Connect(function()
				liberarObjetosDelJugador(jugador)
			end)
		end
	end

	local function conectarJugador(jugador: Player)
		jugador.CharacterAdded:Connect(function(personaje)
			conectarPersonaje(jugador, personaje)
		end)
		jugador.CharacterRemoving:Connect(function()
			liberarObjetosDelJugador(jugador)
		end)
		if jugador.Character then
			conectarPersonaje(jugador, jugador.Character)
		end
	end

	for _, jugador in Players:GetPlayers() do
		conectarJugador(jugador)
	end
	Players.PlayerAdded:Connect(conectarJugador)
	Players.PlayerRemoving:Connect(function(jugador)
		ultimaPeticion[jugador] = nil
		liberarObjetosDelJugador(jugador)
	end)

	task.spawn(function()
		while true do
			task.wait(0.5)
			for _, objeto in CollectionService:GetTagged(Config.Servidor.EtiquetaAgarrable) do
				if objeto:IsA("BasePart") then
					local heldBy = objeto:GetAttribute("HeldBy")
					if heldBy ~= nil then
						local dueno = if typeof(heldBy) == "number" then Players:GetPlayerByUserId(heldBy) else nil
						local personaje = dueno and dueno.Character
						local raiz = personaje and personaje:FindFirstChild("HumanoidRootPart") :: BasePart?
						if not raiz or (raiz.Position - objeto.Position).Magnitude > Config.Servidor.MaxDistanciaAgarre * 2 then
							liberarObjeto(objeto)
						end
					end
				end
			end
		end
	end)
end

return AgarreServidor
