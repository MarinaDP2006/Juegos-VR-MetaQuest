-- Seguimiento de la campana de 10 misiones en el servidor (autoritativo, sin pagar para ganar).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Dune")
local Misiones = require(Shared:WaitForChild("Misiones"))

local CampanaServidor = {}

local guardadoRef: any = nil
local notificacionRemote: RemoteEvent? = nil

local function completarMisionActual(jugador: Player, mision: Misiones.Mision)
	local estado = guardadoRef.obtenerEstado(jugador)
	if estado.misionesCompletadas[mision.id] then
		return
	end
	estado.misionesCompletadas[mision.id] = true
	estado.misionActual = math.min(#Misiones.Lista + 1, mision.numero + 1)

	if notificacionRemote then
		notificacionRemote:FireClient(jugador, {
			tipo = "mision",
			titulo = "Mision " .. mision.numero .. " completada: " .. mision.titulo,
			texto = mision.dialogoFin,
		})
	end
	guardadoRef.notificarCliente(jugador)
	task.spawn(guardadoRef.guardar, jugador)
end

function CampanaServidor.start(remotes: Folder, guardado: any)
	guardadoRef = guardado
	notificacionRemote = remotes:WaitForChild("NotificacionDune") :: RemoteEvent
end

function CampanaServidor.registrarHablado(jugador: Player, npcId: string): string?
	if not guardadoRef then
		return nil
	end
	local estado = guardadoRef.obtenerEstado(jugador)
	local mision = Misiones.porNumero(estado.misionActual)
	if mision and mision.tipo == "hablar" and mision.objetivo == npcId then
		local texto = mision.dialogoInicio .. "\n" .. mision.dialogoFin
		completarMisionActual(jugador, mision)
		return texto
	end
	return nil
end

function CampanaServidor.registrarAgarre(jugador: Player, objeto: BasePart)
	if not guardadoRef then
		return
	end
	local tipoObjeto = objeto:GetAttribute("TipoObjeto") or objeto.Name
	local estado = guardadoRef.obtenerEstado(jugador)
	local mision = Misiones.porNumero(estado.misionActual)
	if mision and mision.tipo == "agarrar" and mision.objetivo == tipoObjeto then
		completarMisionActual(jugador, mision)
	end
end

function CampanaServidor.registrarVisita(jugador: Player, lugarId: string)
	if not guardadoRef then
		return
	end
	local estado = guardadoRef.obtenerEstado(jugador)
	local cambio = false
	if estado.lugar ~= lugarId then
		estado.lugar = lugarId
		cambio = true
	end
	if not estado.lugaresDescubiertos[lugarId] then
		estado.lugaresDescubiertos[lugarId] = true
		cambio = true
	end

	local mision = Misiones.porNumero(estado.misionActual)
	if mision and mision.tipo == "visitar" and mision.objetivo == lugarId then
		completarMisionActual(jugador, mision)
		return
	end

	if cambio then
		guardadoRef.notificarCliente(jugador)
	end
end

function CampanaServidor.registrarMartilleador(jugador: Player, lugarId: string)
	if not guardadoRef then
		return
	end
	if lugarId ~= "MarDeDunas" and lugarId ~= "CamposEspecia" then
		return
	end
	local estado = guardadoRef.obtenerEstado(jugador)
	local mision = Misiones.porNumero(estado.misionActual)
	if mision and mision.tipo == "martilleador" then
		completarMisionActual(jugador, mision)
	end
end

return CampanaServidor
