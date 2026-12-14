-- Personalizacion de trajes segun faccion (Destiltraje Fremen, Armadura Atreides, Coraza Harkonnen) y Ojos de Ibad.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Dune")
local Config = require(Shared:WaitForChild("Config"))
local TrajeDune = require(script.Parent:WaitForChild("TrajeDune"))

local VestuarioServidor = {}

local guardadoRef: any = nil
local notificacionRemote: RemoteEvent? = nil

local function buscarTraje(faccionId: string, trajeId: string?): any
	local lista = Config.TrajesPorFaccion[faccionId] or Config.TrajesPorFaccion.Atreides
	if trajeId then
		for _, t in lista do
			if t.id == trajeId then
				return t
			end
		end
	end
	return lista[1]
end

local function limpiarAccesoriosTraje(personaje: Model)
	TrajeDune.quitar(personaje)
	for _, nombre in { "CapaDuneJugador", "MochilaDestiltraje", "InsigniaPechoDune", "OjoIbadIzq", "OjoIbadDer" } do
		local viejo = personaje:FindFirstChild(nombre)
		if viejo then
			viejo:Destroy()
		end
	end
end

local function soldarPieza(personaje: Model, padrePart: BasePart, nombre: string, tamano: Vector3, offsetCF: CFrame, color: Color3, material: Enum.Material, transparencia: number?): Part
	local p = Instance.new("Part")
	p.Name = nombre
	p.Size = tamano
	p.Color = color
	p.Material = material
	p.Transparency = transparencia or 0
	p.Anchored = false
	p.CanCollide = false
	-- Que las manos VR, el agarre y los raycasts no detecten capa, mochila, insignia ni ojos
	p.CanQuery = false
	p.CanTouch = false
	p.Massless = true
	p.CastShadow = false
	p.CFrame = padrePart.CFrame * offsetCF
	p.Parent = personaje

	local w = Instance.new("WeldConstraint")
	w.Part0 = padrePart
	w.Part1 = p
	w.Parent = p
	return p
end

-- Accesorios que se conservan (pelo, sombrero y cara). El resto (ropa en capas, espalda, cintura, hombros...) choca con capa y mochila.
local TIPOS_ACCESORIO_CONSERVAR = {
	[Enum.AccessoryType.Hair] = true,
	[Enum.AccessoryType.Hat] = true,
	[Enum.AccessoryType.Face] = true,
	[Enum.AccessoryType.Eyebrow] = true,
	[Enum.AccessoryType.Eyelash] = true,
}

local function esAccesorioDeCabeza(acc: Accessory): boolean
	if TIPOS_ACCESORIO_CONSERVAR[acc.AccessoryType] then
		return true
	end
	if acc.AccessoryType ~= Enum.AccessoryType.Unknown then
		return false
	end
	-- Accesorios antiguos sin tipo: se decide por el punto donde se enganchan
	local handle = acc:FindFirstChild("Handle")
	local enganche = handle and handle:FindFirstChildWhichIsA("Attachment")
	if not enganche then
		return true
	end
	local n = enganche.Name
	return n:find("Hair") ~= nil or n:find("Hat") ~= nil or n:find("Face") ~= nil
end

-- Quita la ropa 2D y los accesorios de cuerpo del avatar para que se vea el traje de faccion (pelo y cara se quedan).
local function quitarRopaAvatar(personaje: Model)
	for _, hijo in personaje:GetChildren() do
		if hijo:IsA("Shirt") or hijo:IsA("Pants") or hijo:IsA("ShirtGraphic") then
			hijo:Destroy()
		elseif hijo:IsA("Accessory") and not esAccesorioDeCabeza(hijo) then
			hijo:Destroy()
		end
	end
end

local avisados: { [Player]: boolean } = {}

function VestuarioServidor.aplicarTraje(jugador: Player)
	if not guardadoRef then
		return
	end
	local personaje = jugador.Character
	if not personaje then
		return
	end
	local humanoid = personaje:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		if not avisados[jugador] then
			avisados[jugador] = true
			warn("[Dune] Vestuario: el personaje de " .. jugador.Name .. " aun no tiene Humanoid; se reintenta al cargar la apariencia.")
		end
		return
	end

	local estado = guardadoRef.obtenerEstado(jugador)
	local traje = buscarTraje(estado.faccion, estado.trajeId)
	if not traje then
		return
	end
	estado.trajeId = traje.id

	limpiarAccesoriosTraje(personaje)
	quitarRopaAvatar(personaje)

	-- Aplicar paleta de colores del traje a torso, brazos y piernas (tanto en BodyColors como en MeshParts Rthro, respetando cabeza y manos)
	local bodyColors = personaje:FindFirstChildOfClass("BodyColors")
	if bodyColors then
		bodyColors.TorsoColor3 = traje.torso
		bodyColors.LeftArmColor3 = traje.torso
		bodyColors.RightArmColor3 = traje.torso
		bodyColors.LeftLegColor3 = traje.piernas
		bodyColors.RightLegColor3 = traje.piernas
	end
	for _, parte in personaje:GetChildren() do
		if parte:IsA("BasePart") and not parte:GetAttribute("PiezaTrajeDune") then
			local n = parte.Name
			if n:find("Torso") or n:find("Arm") then
				parte.Color = traje.torso
				parte.Material = Enum.Material.Fabric
				if parte:IsA("MeshPart") then
					parte.TextureID = ""
				end
				local sa = parte:FindFirstChildOfClass("SurfaceAppearance")
				if sa then
					sa:Destroy()
				end
			elseif n:find("Leg") or n:find("Foot") then
				parte.Color = traje.piernas
				parte.Material = Enum.Material.Fabric
				if parte:IsA("MeshPart") then
					parte.TextureID = ""
				end
				local sa = parte:FindFirstChildOfClass("SurfaceAppearance")
				if sa then
					sa:Destroy()
				end
			end
		end
	end

	-- R15 usa UpperTorso; R6 solo tiene Torso. Las medidas salen del tamano real de la pieza, asi vale para cualquier escala.
	local esR6 = humanoid.RigType == Enum.HumanoidRigType.R6
	local upperTorso = (if esR6 then personaje:FindFirstChild("Torso") else personaje:FindFirstChild("UpperTorso")) :: BasePart?
	if upperTorso then
		-- Traje redondeado hecho con codigo (destiltraje, armaduras), igual para jugador y NPC
		local cabezaTraje = personaje:FindFirstChild("Head") :: BasePart?
		TrajeDune.vestir(personaje, upperTorso, cabezaTraje, estado.faccion, {
			torso = traje.torso,
			piernas = traje.piernas,
			capa = traje.capa,
			acento = traje.acento,
		}, estado.faccion == "Fremen")
	end

	-- Ojos de Ibad (azul melange sutil en la mirada, fiel a los Fremen y a Paul Muad'Dib). Solo Neon, sin luz: en Quest 3 cada luz cuesta.
	local head = personaje:FindFirstChild("Head") :: BasePart?
	if head and estado.ojosIbad == true then
		local azulIbad = Color3.fromRGB(64, 178, 255)
		local escalaCara = head.Size.X / 1.2
		local zCara = -(head.Size.Z / 2 + 0.03)
		local tamOjo = Vector3.new(0.14 * escalaCara, 0.1 * escalaCara, 0.06)
		soldarPieza(personaje, head, "OjoIbadIzq", tamOjo, CFrame.new(-0.22 * escalaCara, 0.12 * escalaCara, zCara), azulIbad, Enum.Material.Neon, 0.25)
		soldarPieza(personaje, head, "OjoIbadDer", tamOjo, CFrame.new(0.22 * escalaCara, 0.12 * escalaCara, zCara), azulIbad, Enum.Material.Neon, 0.25)
	end
end

function VestuarioServidor.start(remotes: Folder, guardado: any)
	guardadoRef = guardado
	notificacionRemote = remotes:WaitForChild("NotificacionDune") :: RemoteEvent
	local cambiarTraje = remotes:WaitForChild("CambiarTraje") :: RemoteEvent

	cambiarTraje.OnServerEvent:Connect(function(jugador, datos)
		if type(datos) ~= "table" then
			return
		end
		local estado = guardado.obtenerEstado(jugador)
		if type(datos.trajeId) == "string" then
			local encontrado = buscarTraje(estado.faccion, datos.trajeId)
			if encontrado and encontrado.id == datos.trajeId then
				estado.trajeId = datos.trajeId
			end
		end
		if type(datos.ojosIbad) == "boolean" then
			estado.ojosIbad = datos.ojosIbad
		end
		VestuarioServidor.aplicarTraje(jugador)
		guardado.notificarCliente(jugador)
		if notificacionRemote then
			local traje = buscarTraje(estado.faccion, estado.trajeId)
			notificacionRemote:FireClient(jugador, {
				tipo = "objeto",
				titulo = "Vestuario actualizado",
				texto = "Has equipado: " .. (traje and traje.nombre or "Traje de faccion") .. (estado.ojosIbad and " (con Ojos de Ibad)." or "."),
			})
		end
	end)

	-- Aplica el traje solo si el personaje sigue siendo el mismo (evita vestir un personaje ya destruido)
	local function aplicarSiSigue(jugador: Player, personaje: Model)
		if jugador.Character == personaje and personaje.Parent then
			VestuarioServidor.aplicarTraje(jugador)
		end
	end

	local function conectarJugador(jugador: Player)
		jugador.CharacterAdded:Connect(function(personaje)
			task.delay(0.4, aplicarSiSigue, jugador, personaje)
		end)
		-- La descripcion del avatar puede llegar despues y sobrescribir el traje: se vuelve a aplicar al terminar de cargar
		jugador.CharacterAppearanceLoaded:Connect(function(personaje)
			aplicarSiSigue(jugador, personaje)
		end)
		if jugador.Character then
			task.delay(0.4, aplicarSiSigue, jugador, jugador.Character)
		end
	end

	Players.PlayerRemoving:Connect(function(jugador)
		avisados[jugador] = nil
	end)

	Players.PlayerAdded:Connect(conectarJugador)
	for _, j in Players:GetPlayers() do
		conectarJugador(j)
	end
end

return VestuarioServidor
