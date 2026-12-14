-- Tormenta de Coriolis: evento del servidor para que todos la vivan a la vez.
-- El servidor solo decide CUANDO y CUANTO; cada cliente la pinta (TormentaCliente).
-- Atributos en workspace que leen los clientes:
--   FaseTormenta        "calma" | "aviso" (el muro de arena avanza por el horizonte) | "activa" | "amaina"
--   InicioFase          workspace:GetServerTimeNow() al empezar la fase
--   DuracionFase        segundos que dura la fase
--   IntensidadTormenta  0..1 dentro de la tormenta
--   VientoTormenta      Vector3 horizontal unitario (de donde a donde sopla)
-- Dentro del Sietch y de los Refugios no hay tormenta (lo comprueba cada cliente).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Dune")
local Config = require(Shared:WaitForChild("Config"))

local TormentaServidor = {}

local PERIODO_MIN = 210 -- segundos de calma entre tormentas
local PERIODO_MAX = 330
local AVISO = 25 -- el muro de arena se ve venir por el horizonte
local SUBIDA = 6 -- el muro pasa por encima
local PLENA = 35
local BAJADA = 15

-- Opcional y APAGADO por defecto: dano leve a quien se quede a la intemperie.
local DANO_ACTIVO = false
local DANO_POR_TICK = 2
local TICK_DANO = 3

local REFUGIOS = {
	{ lugar = "SietchTabr", radio = 62 },
	{ lugar = "Refugios", radio = 48 },
}

local activa = false
local notificacionGuardada: RemoteEvent? = nil

local function aCubierto(pos: Vector3): boolean
	for _, r in REFUGIOS do
		local info = Config.LugaresInfo[r.lugar]
		if info and info.centro then
			if Vector3.new(pos.X - info.centro.X, 0, pos.Z - info.centro.Z).Magnitude < r.radio then
				return true
			end
		end
	end
	return pos.Y < -40
end

local function avisarTodos(titulo: string, texto: string)
	local n = notificacionGuardada
	if not n then
		return
	end
	for _, j in Players:GetPlayers() do
		n:FireClient(j, { tipo = "tormenta", titulo = titulo, texto = texto })
	end
end

local function fase(nombre: string, duracion: number)
	workspace:SetAttribute("FaseTormenta", nombre)
	workspace:SetAttribute("InicioFase", workspace:GetServerTimeNow())
	workspace:SetAttribute("DuracionFase", duracion)
end

local function rampa(desde: number, hasta: number, segundos: number)
	local pasos = math.max(1, math.floor(segundos / 0.25))
	for i = 1, pasos do
		workspace:SetAttribute("IntensidadTormenta", desde + (hasta - desde) * (i / pasos))
		task.wait(0.25)
	end
end

local function lanzarTormenta()
	if activa then
		return
	end
	activa = true
	local ang = math.random() * math.pi * 2
	workspace:SetAttribute("VientoTormenta", Vector3.new(math.cos(ang), 0, math.sin(ang)))

	fase("aviso", AVISO)
	avisarTodos("Tormenta de Coriolis", "Un muro de arena avanza por el horizonte. Busca refugio en el Sietch o en los Refugios.")
	task.wait(AVISO)

	fase("activa", SUBIDA + PLENA)
	rampa(0, 1, SUBIDA)
	if DANO_ACTIVO then
		local fin = os.clock() + PLENA
		while os.clock() < fin do
			for _, j in Players:GetPlayers() do
				local personaje = j.Character
				local hum = personaje and personaje:FindFirstChildOfClass("Humanoid")
				local raiz = personaje and personaje:FindFirstChild("HumanoidRootPart") :: BasePart?
				if hum and raiz and hum.Health > 0 and hum.SeatPart == nil and not aCubierto(raiz.Position) then
					hum:TakeDamage(DANO_POR_TICK)
				end
			end
			task.wait(TICK_DANO)
		end
	else
		task.wait(PLENA)
	end

	fase("amaina", BAJADA)
	rampa(1, 0, BAJADA)
	workspace:SetAttribute("IntensidadTormenta", 0)
	fase("calma", 0)
	avisarTodos("La tormenta amaina", "El viento se calma y el sol vuelve a asomar sobre Arrakis.")
	activa = false
end

-- Para probar en Studio (barra de comandos, en Play):
-- require(game.ServerScriptService.DuneServer.TormentaServidor).lanzarAhora()
function TormentaServidor.lanzarAhora()
	task.spawn(lanzarTormenta)
end

function TormentaServidor.start(remotes: Folder)
	notificacionGuardada = remotes:WaitForChild("NotificacionDune") :: RemoteEvent
	workspace:SetAttribute("IntensidadTormenta", 0)
	workspace:SetAttribute("VientoTormenta", Vector3.new(1, 0, 0.3).Unit)
	fase("calma", 0)

	task.spawn(function()
		while true do
			task.wait(math.random(PERIODO_MIN, PERIODO_MAX))
			lanzarTormenta()
		end
	end)
end

return TormentaServidor
