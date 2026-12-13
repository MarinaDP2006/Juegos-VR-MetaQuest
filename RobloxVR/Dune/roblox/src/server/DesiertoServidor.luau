-- Mecanicas de Arrakis: deteccion de lugar, ritmo del desierto -> persecucion letal de Shai-Hulud, martilleador/monta Fremen y viaje rapido.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Dune")
local Config = require(Shared:WaitForChild("Config"))

local DesiertoServidor = {}

local ritmoJugador: { [Player]: number } = {}
local ultimoNivelEnviado: { [Player]: number } = {}
local ultimoViaje: { [Player]: number } = {}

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

function DesiertoServidor.esArenaAbierta(posicion: Vector3): boolean
	local lugarId = detectarLugar(posicion)
	local info = lugarId and Config.LugaresInfo[lugarId] or nil
	return (lugarId == nil) or (info ~= nil and info.arenaAbierta)
end

local function activarMartilleadorEn(jugador: Player, posicion: Vector3, campana: any, guardado: any, gusano: any, notificacionRemote: RemoteEvent)
	local lugarId = detectarLugar(posicion)
	local enArenaAbierta = DesiertoServidor.esArenaAbierta(posicion)
	if not enArenaAbierta then
		notificacionRemote:FireClient(jugador, {
			tipo = "aviso",
			titulo = "Martilleador",
			texto = "El martilleador solo atrae a Shai-Hulud en arena abierta (Mar de Dunas, Campos de Especia o desierto abierto).",
		})
		return
	end
	campana.registrarMartilleador(jugador, lugarId or "MarDeDunas")
	local estado = guardado.obtenerEstado(jugador)
	local esFremen = estado.faccion == "Fremen"
	gusano.invocarConMartilleador(jugador, posicion, esFremen)
end

function DesiertoServidor.start(remotes: Folder, arrakisWorld: any, campana: any, guardado: any, gusano: any)
	local alertaGusano = remotes:WaitForChild("AlertaGusano") :: RemoteEvent
	local notificacionRemote = remotes:WaitForChild("NotificacionDune") :: RemoteEvent
	local viajarOrnitoptero = remotes:WaitForChild("ViajarOrnitoptero") :: RemoteEvent
	local viajarMapa = remotes:WaitForChild("ViajarMapa") :: RemoteEvent

	function DesiertoServidor.activarMartilleadorPorJugador(jugador: Player)
		local personaje = jugador.Character
		local raiz = personaje and personaje:FindFirstChild("HumanoidRootPart") :: BasePart?
		if raiz then
			activarMartilleadorEn(jugador, raiz.Position, campana, guardado, gusano, notificacionRemote)
		end
	end

	local function transportarA(jugador: Player, destinoId: string, desdeMapa: boolean?)
		local ahora = os.clock()
		if (ultimoViaje[jugador] or 0) > ahora - 1.2 then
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
		if hum.SeatPart then
			hum.Sit = false
		end
		ultimoViaje[jugador] = ahora
		pcall(function()
			jugador:RequestStreamAroundAsync(destinoCF.Position, 3)
		end)
		personaje:PivotTo(destinoCF)
		ritmoJugador[jugador] = 0
		campana.registrarVisita(jugador, destinoId)
		local info = Config.LugaresInfo[destinoId]
		notificacionRemote:FireClient(jugador, {
			tipo = "viaje",
			titulo = desdeMapa and "Viaje por Arrakis" or "Ornitoptero",
			texto = "Has llegado a " .. (info and info.nombre or destinoId) .. ".",
		})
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

	-- Conecta los martilleadores fisicos colocados en el mundo
	for _, objeto in CollectionService:GetTagged(Config.Servidor.EtiquetaAgarrable) do
		if objeto:GetAttribute("EsMartilleador") then
			local prompt = objeto:FindFirstChild("ActivarMartilleador") :: ProximityPrompt?
			if prompt then
				prompt.Triggered:Connect(function(jugador)
					activarMartilleadorEn(jugador, objeto.Position, campana, guardado, gusano, notificacionRemote)
				end)
			end
		end
	end

	-- Bucle de deteccion de zona y ritmo en arena abierta (si sigues corriendo -> Shai-Hulud emerge, te persigue y te devora)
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

					local montandoONave = hum.SeatPart ~= nil or gusano.estaMontando(jugador)
					local enArenaAbierta = (not montandoONave) and DesiertoServidor.esArenaAbierta(raiz.Position)
					local ritmo = ritmoJugador[jugador] or 0

					if enArenaAbierta then
						local velHorizontal = Vector3.new(raiz.AssemblyLinearVelocity.X, 0, raiz.AssemblyLinearVelocity.Z).Magnitude
						if velHorizontal > Config.Desierto.VelocidadPasoSeguro then
							ritmo = math.min(Config.Desierto.RitmoAlertaGusano, ritmo + 18)
						elseif velHorizontal > 2.5 then
							ritmo = math.max(0, ritmo - 4)
						else
							ritmo = math.max(0, ritmo - 10)
						end
					else
						ritmo = math.max(0, ritmo - 24)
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
						alertaGusano:FireClient(jugador, 100, true)
						gusano.perseguirJugador(jugador)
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
