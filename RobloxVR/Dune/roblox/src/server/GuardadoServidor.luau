-- Guardado persistente del progreso de Dune en DataStoreService con reintentos, BindToClose, faccion, traje personalizado y cosmeticos.
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Dune")
local Config = require(Shared:WaitForChild("Config"))
local Misiones = require(Shared:WaitForChild("Misiones"))
local PreciosRobux = require(Shared:WaitForChild("PreciosRobux"))
local VIP = require(script.Parent:WaitForChild("VIP"))

local GuardadoServidor = {}

export type EstadoJugador = {
	version: number,
	lugar: string,
	faccion: string,
	faccionConfirmada: boolean,
	trajeId: string,
	ojosIbad: boolean,
	misionActual: number,
	misionesCompletadas: { [string]: boolean },
	lugaresDescubiertos: { [string]: boolean },
	cosmeticosDesbloqueados: { [string]: boolean },
	cosmeticosEquipados: { [string]: string },
}

local store: DataStore? = nil
local estados: { [Player]: EstadoJugador } = {}
local ultimoGuardadoManual: { [Player]: number } = {}
local estadoRemote: RemoteEvent? = nil
local resultadoGuardadoRemote: RemoteEvent? = nil
local notificacionRemote: RemoteEvent? = nil
local arrakisWorldRef: any = nil
local alCambiarFaccionFn: ((Player) -> ())? = nil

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

local function trajeInicialDe(faccionId: string): string
	local lista = Config.TrajesPorFaccion[faccionId]
	return (lista and lista[1] and lista[1].id) or "atreides_combate"
end

local function estadoPorDefecto(): EstadoJugador
	return {
		version = 3,
		lugar = "Arrakeen",
		faccion = "Atreides",
		faccionConfirmada = false,
		trajeId = "atreides_combate",
		ojosIbad = false,
		misionActual = 1,
		misionesCompletadas = {},
		lugaresDescubiertos = { Arrakeen = true },
		cosmeticosDesbloqueados = { luz_fremen_gratis = true },
		cosmeticosEquipados = {},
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
	base.trajeId = trajeInicialDe(base.faccion)
	if type(datos.trajeId) == "string" then
		local lista = Config.TrajesPorFaccion[base.faccion] or {}
		for _, t in lista do
			if t.id == datos.trajeId then
				base.trajeId = t.id
				break
			end
		end
	end
	if type(datos.ojosIbad) == "boolean" then
		base.ojosIbad = datos.ojosIbad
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
	if type(datos.cosmeticosDesbloqueados) == "table" then
		for id, ok in datos.cosmeticosDesbloqueados do
			if type(id) == "string" and ok == true and PreciosRobux.PorId[id] then
				base.cosmeticosDesbloqueados[id] = true
			end
		end
	end
	if type(datos.cosmeticosEquipados) == "table" then
		for ranura, id in datos.cosmeticosEquipados do
			if type(ranura) == "string" and type(id) == "string" and PreciosRobux.PorId[id] then
				base.cosmeticosEquipados[ranura] = id
			end
		end
	end
	return base
end

local function sincronizarAtributos(jugador: Player, estado: EstadoJugador)
	jugador:SetAttribute("Lugar", estado.lugar)
	jugador:SetAttribute("Faccion", estado.faccion)
	jugador:SetAttribute("FaccionConfirmada", estado.faccionConfirmada)
	jugador:SetAttribute("TrajeId", estado.trajeId)
	jugador:SetAttribute("MisionActual", estado.misionActual)
	jugador:SetAttribute("EsVIP", VIP.esVIP(jugador.UserId))
end

local function contarCompletadas(estado: EstadoJugador): number
	local total = 0
	for _, ok in estado.misionesCompletadas do
		if ok then
			total += 1
		end
	end
	return total
end

function GuardadoServidor.setAlCambiarFaccion(fn: (Player) -> ())
	alCambiarFaccionFn = fn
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
	local completadas = contarCompletadas(estado)
	for _, item in PreciosRobux.Catalogo do
		if item.precio == 0 and not item.soloVIP and item.requisitoMisiones then
			if completadas >= item.requisitoMisiones or item.requisitoMisiones <= 1 then
				estado.cosmeticosDesbloqueados[item.id] = true
			end
		end
	end

	sincronizarAtributos(jugador, estado)
	if estadoRemote then
		local mision = Misiones.porNumero(estado.misionActual)
		estadoRemote:FireClient(jugador, {
			lugar = estado.lugar,
			faccion = estado.faccion,
			faccionConfirmada = estado.faccionConfirmada,
			trajeId = estado.trajeId,
			ojosIbad = estado.ojosIbad,
			misionActual = estado.misionActual,
			misionesCompletadasCount = completadas,
			totalMisiones = #Misiones.Lista,
			mision = mision,
			esVIP = VIP.esVIP(jugador.UserId),
			lugaresDescubiertos = estado.lugaresDescubiertos,
			cosmeticosDesbloqueados = estado.cosmeticosDesbloqueados,
			cosmeticosEquipados = estado.cosmeticosEquipados,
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

local function moverAAsentamientoFaccion(jugador: Player, faccionId: string)
	if not arrakisWorldRef then
		return
	end
	local spawnCF = arrakisWorldRef.SPAWNS_FACCION[faccionId] or arrakisWorldRef.PUNTOS.Arrakeen
	local personaje = jugador.Character
	if spawnCF and personaje then
		pcall(function()
			jugador:RequestStreamAroundAsync(spawnCF.Position, 3)
		end)
		personaje:PivotTo(spawnCF)
	end
end

local function cargarJugador(jugador: Player)
	local estado = estadoPorDefecto()
	if store then
		local ok, datos = conReintentos(function()
			return (store :: DataStore):GetAsync(claveJugador(jugador))
		end)
		if ok and type(datos) == "table" then
			estado = sanitizarEstado(datos)
			estado.faccionConfirmada = false
			jugador:SetAttribute("ProgresoCargado", true)
		else
			jugador:SetAttribute("ProgresoCargado", false)
		end
	else
		jugador:SetAttribute("ProgresoCargado", false)
	end

	estados[jugador] = estado
	GuardadoServidor.notificarCliente(jugador)

	jugador.CharacterAdded:Connect(function(personaje)
		task.defer(function()
			local st = estados[jugador]
			if st and st.faccionConfirmada then
				moverAAsentamientoFaccion(jugador, st.faccion)
			elseif arrakisWorldRef and arrakisWorldRef.PUNTOS.Arrakeen then
				pcall(function()
					jugador:RequestStreamAroundAsync(arrakisWorldRef.PUNTOS.Arrakeen.Position, 3)
				end)
				personaje:PivotTo(arrakisWorldRef.PUNTOS.Arrakeen)
			end
		end)
	end)

	if jugador.Character and arrakisWorldRef and arrakisWorldRef.PUNTOS.Arrakeen then
		task.defer(function()
			pcall(function()
				jugador:RequestStreamAroundAsync(arrakisWorldRef.PUNTOS.Arrakeen.Position, 3)
			end)
			if jugador.Character then
				jugador.Character:PivotTo(arrakisWorldRef.PUNTOS.Arrakeen)
			end
		end)
	end
end

function GuardadoServidor.start(remotes: Folder, arrakisWorld: any)
	arrakisWorldRef = arrakisWorld
	estadoRemote = remotes:WaitForChild("EstadoCampana") :: RemoteEvent
	resultadoGuardadoRemote = remotes:WaitForChild("ResultadoGuardado") :: RemoteEvent
	notificacionRemote = remotes:WaitForChild("NotificacionDune") :: RemoteEvent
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

	elegirFaccion.OnServerEvent:Connect(function(jugador, faccionId, irAlAsentamiento)
		if type(faccionId) ~= "string" or not Config.FaccionPorId[faccionId] then
			return
		end
		local infoFaccion = Config.FaccionPorId[faccionId]
		local estado = GuardadoServidor.obtenerEstado(jugador)
		estado.faccion = faccionId
		estado.faccionConfirmada = true
		estado.trajeId = trajeInicialDe(faccionId)
		estado.ojosIbad = (faccionId == "Fremen")

		if irAlAsentamiento == true then
			local lugarInicio = infoFaccion.asentamientoInicio
			estado.lugar = lugarInicio
			estado.lugaresDescubiertos[lugarInicio] = true
			moverAAsentamientoFaccion(jugador, faccionId)
			if notificacionRemote then
				notificacionRemote:FireClient(jugador, {
					tipo = "faccion",
					titulo = "Faccion elegida: " .. infoFaccion.nombre,
					texto = "Has llegado a " .. infoFaccion.asentamientoNombre .. ". Puedes personalizar tu traje en el boton TRAJE.",
				})
			end
		end

		if alCambiarFaccionFn then
			alCambiarFaccionFn(jugador)
		end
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
