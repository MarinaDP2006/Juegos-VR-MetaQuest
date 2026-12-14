-- Tormenta de Coriolis: evento del servidor para que todos la vivan a la vez.
-- El servidor solo decide CUANDO y CUANTO (atributo "IntensidadTormenta" en workspace, 0..1);
-- cada cliente pinta el polvo, la luz y el sonido (TormentaCliente), y dentro del Sietch y
-- de los Refugios no hay tormenta.
local Players = game:GetService("Players")

local TormentaServidor = {}

local PERIODO_MIN = 210 -- segundos de calma entre tormentas
local PERIODO_MAX = 330
local AVISO_ANTES = 15 -- aviso en la interfaz antes de que llegue
local SUBIDA = 10 -- segundos hasta la intensidad maxima
local PLENA = 28
local BAJADA = 12

local activa = false

local function avisarTodos(notificacion: RemoteEvent, titulo: string, texto: string)
	for _, j in Players:GetPlayers() do
		notificacion:FireClient(j, { tipo = "tormenta", titulo = titulo, texto = texto })
	end
end

local function rampa(desde: number, hasta: number, segundos: number)
	local pasos = math.max(1, math.floor(segundos / 0.5))
	for i = 1, pasos do
		workspace:SetAttribute("IntensidadTormenta", desde + (hasta - desde) * (i / pasos))
		task.wait(0.5)
	end
end

local function lanzarTormenta(notificacion: RemoteEvent)
	if activa then
		return
	end
	activa = true
	-- Direccion del viento de esta tormenta (horizontal), la leen los clientes
	local ang = math.random() * math.pi * 2
	workspace:SetAttribute("VientoTormenta", Vector3.new(math.cos(ang), 0, math.sin(ang)))

	avisarTodos(notificacion, "Tormenta de Coriolis", "Se acerca una tormenta de arena. Busca refugio en el Sietch o en los Refugios.")
	task.wait(AVISO_ANTES)
	rampa(0, 1, SUBIDA)
	task.wait(PLENA)
	rampa(1, 0, BAJADA)
	workspace:SetAttribute("IntensidadTormenta", 0)
	avisarTodos(notificacion, "La tormenta amaina", "El viento se calma sobre Arrakis.")
	activa = false
end

-- Para probar en Studio desde la barra de comandos:
-- require(game.ServerScriptService.DuneServer.TormentaServidor).lanzarAhora()
local notificacionGuardada: RemoteEvent? = nil
function TormentaServidor.lanzarAhora()
	if notificacionGuardada then
		task.spawn(lanzarTormenta, notificacionGuardada)
	end
end

function TormentaServidor.start(remotes: Folder)
	local notificacion = remotes:WaitForChild("NotificacionDune") :: RemoteEvent
	notificacionGuardada = notificacion
	workspace:SetAttribute("IntensidadTormenta", 0)
	workspace:SetAttribute("VientoTormenta", Vector3.new(1, 0, 0.3).Unit)

	task.spawn(function()
		while true do
			task.wait(math.random(PERIODO_MIN, PERIODO_MAX))
			lanzarTormenta(notificacion)
		end
	end)
end

return TormentaServidor
