-- Guardado persistente del progreso de Dune en DataStoreService con reintentos, BindToClose y guardado manual.
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Dune")
local Config = require(Shared:WaitForChild("Config"))
local Misiones = require(Shared:WaitForChild("Misiones"))
local VIP = require(script.Parent:WaitForChild("VIP"))

local GuardadoServidor = {}

export type EstadoJugador = {
	version: number,
	lugar: string,
	faccion: string,
	misionActual: number,
	misionesCompletadas: { [string]: boolean },
	lugaresDescubiertos: { [string]: boolean },
}

local store: DataStore? = nil
local estados: { [Player]: EstadoJugador } = {}
local ultimoGuardadoManual: { [Player]: number } = {}
local estadoRemote: RemoteEvent? = nil
local resultadoGuardadoRemote: RemoteEvent? = nil

do
	local okStore, resultadoStore = pcall(function()
		return DataStoreService:GetDataStore(Config.Servidor.DataStore)
	end)
	if okStore then
		store = resultadoStore
	else
		warn("[Dune] DataStore no disponible (lugar sin publicar o sin acceso API en Studio):", resultadoStore)
	end
end

local function conReintentos<T>(funcion: () -> T): (boolean, T?)
	for intento = 1, 3 do
		local ok, resultado = pcall(funcion)
		if ok then
			return true, resultado
		end
		warn("[Dune] DataStore intento", intento, "fallo:", resultado)
		task.wait(intento)
	end
	return false, nil
end

local function claveJugador(jugador: Player): string
	return "u_" .. jugador.UserId
end

local function estadoPorDefecto(): EstadoJugador
	return {
		version = 1,
		lugar = "Arrakeen",
		faccion = "Fremen",
		misionActual = 1,
		misionesCompletadas = {},
		lugaresDescubiertos = { Arrakeen = true },
	}
end

local function sanitizarEstado(datos: any): EstadoJugador
	local base = estadoPorDefecto()
	if type(datos) ~= "table" then
		return base
	end
	if type(datos.lugar) == "string" and Config.LugaresInfo[datos.lugar] then
		base.lugar = datos.lugar
	end
	if type(datos.faccion) == "string" and Config.FaccionPorId[datos.faccion] then
		base.faccion = datos.faccion
	end
	if type(datos.misionActual) == "number" then
		base.misionActual = math.clamp(math.floor(datos.misionActual), 1, #Misiones.Lista + 1)
	end
	if type(datos.misionesCompletadas) == "table" then
		for id, completada in datos.misionesCompletadas do
			if type(id) == "string" and completada == true and Misiones.PorId[id] then
				base.misionesCompletadas[id] = true
			end
		end
	end
	if type(datos.lugaresDescubiertos) == "table" then
		for id, visto in datos.lugaresDescubiertos do
			if type(id) == "string" and visto == true and Config.LugaresInfo[id] then
				base.lugaresDescubiertos[id] = true
			end
		end
	end
	return base
end

local function sincronizarAtributos(jugador: Player, estado: EstadoJugador)
	jugador:SetAttribute("Lugar", estado.lugar)
	jugador:SetAttribute("Faccion", estado.faccion)
	jugador:SetAttribute("MisionActual", estado.misionActual)
	jugador:SetAttribute("EsVIP", VIP.esVIP(jugador.UserId))
end

function GuardadoServidor.obtenerEstado(jugador: Player): EstadoJugador
	local estado = estados[jugador]
	if not estado then
		estado = estadoPorDefecto()
		estados[jugador] = estado
		sincronizarAtributos(jugador, estado)
	end
	return estado
end

function GuardadoServidor.notificarCliente(jugador: Player)
	local estado = GuardadoServidor.obtenerEstado(jugador)
	sincronizarAtributos(jugador, estado)
	if estadoRemote then
		local mision = Misiones.porNumero(estado.misionActual)
		estadoRemote:FireClient(jugador, {
			lugar = estado.lugar,
			faccion = estado.faccion,
			misionActual = estado.misionActual,
			totalMisiones = #Misiones.Lista,
			mision = mision,
			esVIP = VIP.esVIP(jugador.UserId),
			lugaresDescubiertos = estado.lugaresDescubiertos,
		})
	end
end

function GuardadoServidor.guardar(jugador: Player): boolean
	local estado = estados[jugador]
	if not estado or not store then
		return false
	end
	local ok = conReintentos(function()
		return (store :: DataStore):SetAsync(claveJugador(jugador), estado, { jugador.UserId })
	end)
	return ok
end

local function cargarJugador(jugador: Player)
	local estado = estadoPorDefecto()
	if store then
		local ok, datos = conReintentos(function()
			return (store :: DataStore):GetAsync(claveJugador(jugador))
		end)
		if ok and type(datos) == "table" then
			estado = sanitizarEstado(datos)
			jugador:SetAttribute("ProgresoCargado", true)
		else
			jugador:SetAttribute("ProgresoCargado", false)
		end
	else
		jugador:SetAttribute("ProgresoCargado", false)
	end

	estados[jugador] = estado
	GuardadoServidor.notificarCliente(jugador)
end

function GuardadoServidor.start(remotes: Folder)
	estadoRemote = remotes:WaitForChild("EstadoCampana") :: RemoteEvent
	resultadoGuardadoRemote = remotes:WaitForChild("ResultadoGuardado") :: RemoteEvent
	local guardarPartida = remotes:WaitForChild("GuardarPartida") :: RemoteEvent
	local elegirFaccion = remotes:WaitForChild("ElegirFaccion") :: RemoteEvent
	local pedirEstado = remotes:WaitForChild("PedirEstado") :: RemoteEvent

	Players.PlayerAdded:Connect(cargarJugador)
	for _, jugador in Players:GetPlayers() do
		task.spawn(cargarJugador, jugador)
	end

	pedirEstado.OnServerEvent:Connect(function(jugador)
		GuardadoServidor.notificarCliente(jugador)
	end)

	elegirFaccion.OnServerEvent:Connect(function(jugador, faccionId)
		if type(faccionId) ~= "string" or not Config.FaccionPorId[faccionId] then
			return
		end
		local estado = GuardadoServidor.obtenerEstado(jugador)
		estado.faccion = faccionId
		GuardadoServidor.notificarCliente(jugador)
	end)

	guardarPartida.OnServerEvent:Connect(function(jugador)
		local ahora = os.clock()
		if (ultimoGuardadoManual[jugador] or -math.huge) > ahora - Config.Servidor.EsperaGuardadoManual then
			if resultadoGuardadoRemote then
				resultadoGuardadoRemote:FireClient(jugador, false, "Espera unos segundos antes de volver a guardar.")
			end
			return
		end
		ultimoGuardadoManual[jugador] = ahora
		if not store then
			if resultadoGuardadoRemote then
				resultadoGuardadoRemote:FireClient(jugador, false, "Guardado local activo (DataStore requiere lugar publicado o API en Studio).")
			end
			return
		end
		local ok = GuardadoServidor.guardar(jugador)
		if resultadoGuardadoRemote then
			resultadoGuardadoRemote:FireClient(jugador, ok, ok and "Partida guardada en Arrakis." or "No se pudo guardar ahora.")
		end
	end)

	Players.PlayerRemoving:Connect(function(jugador)
		GuardadoServidor.guardar(jugador)
		estados[jugador] = nil
		ultimoGuardadoManual[jugador] = nil
	end)

	game:BindToClose(function()
		for _, jugador in Players:GetPlayers() do
			GuardadoServidor.guardar(jugador)
		end
	end)
end

return GuardadoServidor
