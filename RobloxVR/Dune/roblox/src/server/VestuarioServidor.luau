-- Personalizacion de trajes segun faccion (Destiltraje Fremen, Armadura Atreides, Coraza Harkonnen) y Ojos de Ibad.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Dune")
local Config = require(Shared:WaitForChild("Config"))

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

function VestuarioServidor.aplicarTraje(jugador: Player)
	if not guardadoRef then
		return
	end
	local personaje = jugador.Character
	if not personaje then
		return
	end

	local estado = guardadoRef.obtenerEstado(jugador)
	local traje = buscarTraje(estado.faccion, estado.trajeId)
	if not traje then
		return
	end
	estado.trajeId = traje.id

	limpiarAccesoriosTraje(personaje)

	-- Aplicar paleta de colores del traje a torso, brazos y piernas (respetando cabeza y pelo del avatar)
	local bodyColors = personaje:FindFirstChildOfClass("BodyColors")
	if bodyColors then
		bodyColors.TorsoColor3 = traje.torso
		bodyColors.LeftArmColor3 = traje.torso
		bodyColors.RightArmColor3 = traje.torso
		bodyColors.LeftLegColor3 = traje.piernas
		bodyColors.RightLegColor3 = traje.piernas
	end

	local upperTorso = (personaje:FindFirstChild("UpperTorso") or personaje:FindFirstChild("Torso")) :: BasePart?
	if upperTorso then
		-- Capa del desierto acorde al traje de faccion
		soldarPieza(
			personaje,
			upperTorso,
			"CapaDuneJugador",
			Vector3.new(1.65, 2.85, 0.08),
			CFrame.new(0, -0.85, 0.62) * CFrame.Angles(math.rad(7), 0, 0),
			traje.capa,
			Enum.Material.Fabric
		)
		-- Mochila recicladora del destiltraje / unidad tactica en la espalda
		soldarPieza(
			personaje,
			upperTorso,
			"MochilaDestiltraje",
			Vector3.new(0.95, 1.25, 0.34),
			CFrame.new(0, 0.05, 0.68),
			traje.piernas,
			Enum.Material.Metal
		)
		-- Insignia metalica de faccion en el pecho
		soldarPieza(
			personaje,
			upperTorso,
			"InsigniaPechoDune",
			Vector3.new(0.38, 0.38, 0.08),
			CFrame.new(0.28, 0.28, -0.56),
			traje.acento,
			Enum.Material.Metal
		)
	end

	-- Ojos de Ibad (azul melange sutil en la mirada, fiel a los Fremen y a Paul Muad'Dib)
	local head = personaje:FindFirstChild("Head") :: BasePart?
	if head and estado.ojosIbad == true then
		local azulIbad = Color3.fromRGB(64, 178, 255)
		local izq = soldarPieza(personaje, head, "OjoIbadIzq", Vector3.new(0.14, 0.1, 0.06), CFrame.new(-0.22, 0.12, -0.58), azulIbad, Enum.Material.Neon, 0.12)
		soldarPieza(personaje, head, "OjoIbadDer", Vector3.new(0.14, 0.1, 0.06), CFrame.new(0.22, 0.12, -0.58), azulIbad, Enum.Material.Neon, 0.12)
		local luz = Instance.new("PointLight")
		luz.Color = azulIbad
		luz.Brightness = 0.55
		luz.Range = 5
		luz.Parent = izq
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

	local function conectarJugador(jugador: Player)
		jugador.CharacterAdded:Connect(function()
			task.delay(0.4, function()
				VestuarioServidor.aplicarTraje(jugador)
			end)
		end)
		if jugador.Character then
			task.delay(0.4, function()
				VestuarioServidor.aplicarTraje(jugador)
			end)
		end
	end

	Players.PlayerAdded:Connect(conectarJugador)
	for _, j in Players:GetPlayers() do
		conectarJugador(j)
	end
end

return VestuarioServidor
