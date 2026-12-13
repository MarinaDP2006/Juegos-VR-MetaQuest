-- Mecanicas de Arrakis: deteccion de lugar, ritmo del desierto/gusano, martilleador y viaje en ornitoptero.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Dune")
local Config = require(Shared:WaitForChild("Config"))

local DesiertoServidor = {}

local ORDEN_PISTAS = { "Arrakeen", "ZonaAterrizaje", "CamposEspecia", "InstalacionesHarkonnen" }

local ritmoJugador: { [Player]: number } = {}
local ultimoNivelEnviado: { [Player]: number } = {}
local ultimoViaje: { [Player]: number } = {}
local gusanoActivo = false

local function detectarLugar(posicion: Vector3): string?
	local mejorLugar: string? = nil
	local mejorDistancia = math.huge
	for _, id in Config.Lugares do
		local info = Config.LugaresInfo[id]
		if info then
			local dist = (Vector3.new(posicion.X, 0, posicion.Z) - Vector3.new(info.centro.X, 0, info.centro.Z)).Magnitude
			if dist <= info.radio and dist < mejorDistancia then
				mejorDistancia = dist
				mejorLugar = id
			end
		end
	end
	return mejorLugar
end

local function cercaDeConsolaOrnitoptero(personaje: Model): boolean
	local raiz = personaje:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not raiz then
		return false
	end
	for _, consola in CollectionService:GetTagged("ConsolaOrnitoptero") do
		if consola:IsA("BasePart") and (consola.Position - raiz.Position).Magnitude <= 24 then
			return true
		end
	end
	return false
end

-- Aparicion visual temporal de Shai-Hulud en arena abierta (sin bloquear el rendimiento del servidor).
local function invocarGusanoVisual(centro: Vector3, jugadorFremen: Player?, notificacionRemote: RemoteEvent)
	if gusanoActivo then
		return
	end
	gusanoActivo = true

	local carpetaGusano = Instance.new("Folder")
	carpetaGusano.Name = "ShaiHuludTemporal"
	carpetaGusano.Parent = workspace

	local segmentos: { Part } = {}
	for i = 1, 7 do
		local anillo = Instance.new("Part")
		anillo.Name = "SegmentoGusano" .. i
		anillo.Shape = Enum.PartType.Cylinder
		local diametro = 18 - i * 0.9
		anillo.Size = Vector3.new(6.5, diametro, diametro)
		anillo.Color = Color3.fromRGB(114, 92, 68)
		anillo.Material = Enum.Material.Rock
		anillo.Anchored = true
		anillo.CanCollide = false
		anillo.CastShadow = true
		anillo.CFrame = CFrame.new(centro + Vector3.new(0, -18 - i * 4, i * 6)) * CFrame.Angles(0, math.rad(90), 0)
		anillo.Parent = carpetaGusano
		table.insert(segmentos, anillo)
	end

	-- Anima el arco monumental de Shai-Hulud emergiendo y sumergiendose de nuevo en la arena
	task.spawn(function()
		local duracion = 8
		local inicio = os.clock()
		local personaje = jugadorFremen and jugadorFremen.Character
		local raiz = personaje and personaje:FindFirstChild("HumanoidRootPart") :: BasePart?
		local montando = jugadorFremen ~= nil and raiz ~= nil

		if jugadorFremen then
			notificacionRemote:FireClient(jugadorFremen, {
				tipo = "gusano",
				titulo = "Shai-Hulud responde",
				texto = "Como Fremen, cabalgas sobre la cresta del gusano a traves de las dunas.",
			})
		end

		while os.clock() - inicio < duracion do
			local t = (os.clock() - inicio) / duracion
			local avanceZ = (t - 0.5) * 95
			for i, seg in segmentos do
				local fase = math.clamp(t - (i - 1) * 0.05, 0, 1)
				local arcoY = math.sin(fase * math.pi) * 20 - 6
				local pos = centro + Vector3.new(0, arcoY, avanceZ - i * 5.5)
				seg.CFrame = CFrame.new(pos) * CFrame.Angles(0, math.rad(90), math.cos(fase * math.pi) * 0.45)
			end
			if montando and personaje and raiz and raiz.Parent then
				local lomo = segmentos[2].Position + Vector3.new(0, 10.5, 0)
				personaje:PivotTo(CFrame.new(lomo, lomo + Vector3.new(0, 0, 10)))
			end
			task.wait(1 / 30)
		end

		carpetaGusano:Destroy()
		gusanoActivo = false
	end)
end

local function siguientePista(origenId: string): string
	for i, id in ORDEN_PISTAS do
		if id == origenId then
			return ORDEN_PISTAS[(i % #ORDEN_PISTAS) + 1]
		end
	end
	return "ZonaAterrizaje"
end

local function activarMartilleadorEn(jugador: Player, posicion: Vector3, campana: any, guardado: any, notificacionRemote: RemoteEvent)
	local lugarId = detectarLugar(posicion)
	local info = lugarId and Config.LugaresInfo[lugarId] or nil
	local enArenaAbierta = (lugarId == nil) or (info ~= nil and info.arenaAbierta)
	if not enArenaAbierta then
		notificacionRemote:FireClient(jugador, {
			tipo = "aviso",
			titulo = "Martilleador",
			texto = "El martilleador solo atrae al gusano en arena abierta (Mar de Dunas o Campos de Especia).",
		})
		return
	end
	campana.registrarMartilleador(jugador, lugarId or "MarDeDunas")
	local estado = guardado.obtenerEstado(jugador)
	local esFremen = estado.faccion == "Fremen"
	invocarGusanoVisual(posicion + Vector3.new(0, 0, -24), esFremen and jugador or nil, notificacionRemote)
	if not esFremen then
		notificacionRemote:FireClient(jugador, {
			tipo = "gusano",
			titulo = "Senal de gusano",
			texto = "Shai-Hulud emerge cerca del martilleador. Cambia a la faccion Fremen si quieres montarlo.",
		})
	end
end

function DesiertoServidor.start(remotes: Folder, arrakisWorld: any, campana: any, guardado: any)
	local alertaGusano = remotes:WaitForChild("AlertaGusano") :: RemoteEvent
	local notificacionRemote = remotes:WaitForChild("NotificacionDune") :: RemoteEvent
	local viajarOrnitoptero = remotes:WaitForChild("ViajarOrnitoptero") :: RemoteEvent
	local viajarMapa = remotes:WaitForChild("ViajarMapa") :: RemoteEvent

	function DesiertoServidor.activarMartilleadorPorJugador(jugador: Player)
		local personaje = jugador.Character
		local raiz = personaje and personaje:FindFirstChild("HumanoidRootPart") :: BasePart?
		if raiz then
			activarMartilleadorEn(jugador, raiz.Position, campana, guardado, notificacionRemote)
		end
	end

	local function transportarA(jugador: Player, destinoId: string, desdeMapa: boolean?)
		local ahora = os.clock()
		if (ultimoViaje[jugador] or 0) > ahora - 1.5 then
			return
		end
		local destinoCF = if desdeMapa
			then (arrakisWorld.PUNTOS[destinoId] or arrakisWorld.DESTINOS_ORNITOPTERO[destinoId])
			else (arrakisWorld.DESTINOS_ORNITOPTERO[destinoId] or arrakisWorld.PUNTOS[destinoId])
		if not destinoCF then
			return
		end
		local personaje = jugador.Character
		local hum = personaje and personaje:FindFirstChildOfClass("Humanoid")
		if not (personaje and hum and hum.Health > 0) then
			return
		end
		ultimoViaje[jugador] = ahora
		-- Precarga streaming alrededor del destino para aterrizar siempre sobre suelo firme
		pcall(function()
			jugador:RequestStreamAroundAsync(destinoCF.Position, 3)
		end)
		personaje:PivotTo(destinoCF)
		campana.registrarVisita(jugador, destinoId)
		local info = Config.LugaresInfo[destinoId]
		notificacionRemote:FireClient(jugador, {
			tipo = "viaje",
			titulo = desdeMapa and "Viaje por Arrakis" or "Ornitoptero",
			texto = "Has llegado a " .. (info and info.nombre or destinoId) .. ".",
		})
	end

	-- Conecta las consolas fisicas de los ornitopteros
	for _, consola in CollectionService:GetTagged("ConsolaOrnitoptero") do
		local prompt = consola:FindFirstChild("VolarOrnitoptero") :: ProximityPrompt?
		if prompt then
			prompt.Triggered:Connect(function(jugador)
				local origen = consola:GetAttribute("OrigenOrnitoptero") or "ZonaAterrizaje"
				local destino = siguientePista(tostring(origen))
				transportarA(jugador, destino)
			end)
		end
	end

	viajarOrnitoptero.OnServerEvent:Connect(function(jugador, destinoId)
		if type(destinoId) ~= "string" then
			return
		end
		transportarA(jugador, destinoId, false)
	end)

	-- Teletransporte directo con 1 clic desde el mapa interactivo de Arrakis
	viajarMapa.OnServerEvent:Connect(function(jugador, destinoId)
		if type(destinoId) ~= "string" or not Config.LugaresInfo[destinoId] then
			return
		end
		transportarA(jugador, destinoId, true)
	end)

	-- Conecta todos los martilleadores fisicos colocados en Arrakis
	for _, objeto in CollectionService:GetTagged(Config.Servidor.EtiquetaAgarrable) do
		if objeto:GetAttribute("EsMartilleador") then
			local prompt = objeto:FindFirstChild("ActivarMartilleador") :: ProximityPrompt?
			if prompt then
				prompt.Triggered:Connect(function(jugador)
					local lugarId = detectarLugar(objeto.Position)
					local info = lugarId and Config.LugaresInfo[lugarId] or nil
					local enArenaAbierta = (lugarId == nil) or (info ~= nil and info.arenaAbierta)
					if not enArenaAbierta then
						notificacionRemote:FireClient(jugador, {
							tipo = "aviso",
							titulo = "Martilleador",
							texto = "El martilleador solo atrae al gusano en arena abierta (Mar de Dunas o Campos de Especia).",
						})
						return
					end
					campana.registrarMartilleador(jugador, lugarId or "MarDeDunas")
					local estado = guardado.obtenerEstado(jugador)
					local esFremen = estado.faccion == "Fremen"
					invocarGusanoVisual(objeto.Position + Vector3.new(0, 0, -24), esFremen and jugador or nil, notificacionRemote)
					if not esFremen then
						notificacionRemote:FireClient(jugador, {
							tipo = "gusano",
							titulo = "Senal de gusano",
							texto = "Shai-Hulud emerge cerca del martilleador. Cambia a la faccion Fremen si quieres montarlo.",
						})
					end
				end)
			end
		end
	end

	-- Bucle ligero (cada 0.5 s) para detectar lugar actual y ritmo en arena abierta
	task.spawn(function()
		while true do
			task.wait(0.5)
			for _, jugador in Players:GetPlayers() do
				local personaje = jugador.Character
				local raiz = personaje and personaje:FindFirstChild("HumanoidRootPart") :: BasePart?
				local hum = personaje and personaje:FindFirstChildOfClass("Humanoid")
				if raiz and hum and hum.Health > 0 then
					local lugarId = detectarLugar(raiz.Position)
					if lugarId then
						campana.registrarVisita(jugador, lugarId)
					end

					local info = lugarId and Config.LugaresInfo[lugarId] or nil
					local enArenaAbierta = (lugarId == nil) or (info ~= nil and info.arenaAbierta)
					local ritmo = ritmoJugador[jugador] or 0
					if enArenaAbierta then
						local velHorizontal = Vector3.new(raiz.AssemblyLinearVelocity.X, 0, raiz.AssemblyLinearVelocity.Z).Magnitude
						if velHorizontal > Config.Desierto.VelocidadPasoSeguro then
							ritmo = math.min(Config.Desierto.RitmoAlertaGusano, ritmo + 14)
						elseif velHorizontal > 2 then
							ritmo = math.max(0, ritmo - 4)
						else
							ritmo = math.max(0, ritmo - 10)
						end
					else
						ritmo = math.max(0, ritmo - 20)
					end
					ritmoJugador[jugador] = ritmo

					local nivelRedondeado = math.floor(ritmo / 5) * 5
					if ultimoNivelEnviado[jugador] ~= nivelRedondeado then
						ultimoNivelEnviado[jugador] = nivelRedondeado
						alertaGusano:FireClient(jugador, nivelRedondeado, enArenaAbierta)
					end

					if ritmo >= Config.Desierto.RitmoAlertaGusano and enArenaAbierta then
						ritmoJugador[jugador] = 0
						ultimoNivelEnviado[jugador] = 0
						alertaGusano:FireClient(jugador, 0, true)
						notificacionRemote:FireClient(jugador, {
							tipo = "gusano",
							titulo = "Ritmo detectado",
							texto = "Has corrido con ritmo en arena abierta. Camina despacio para evitar a Shai-Hulud.",
						})
						invocarGusanoVisual(raiz.Position + Vector3.new(0, 0, -28), nil, notificacionRemote)
					end
				end
			end
		end
	end)

	Players.PlayerRemoving:Connect(function(jugador)
		ritmoJugador[jugador] = nil
		ultimoNivelEnviado[jugador] = nil
		ultimoViaje[jugador] = nil
	end)
end

return DesiertoServidor
