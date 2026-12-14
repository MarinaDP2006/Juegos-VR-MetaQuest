-- Arranque del servidor de Dune Experience VR: mundo abierto 1600x1600, naves pilotables, Shai-Hulud letal/montable, personajes humanos, vestuario y campana.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Dune")
local Config = require(Shared:WaitForChild("Config"))

-- Crear todos los RemoteEvents en un unico punto antes de iniciar los modulos.
local remotes = Instance.new("Folder")
remotes.Name = "Remotes"
for _, nombre in {
	"PedirAgarre",
	"Soltar",
	"GuardarPartida",
	"ResultadoGuardado",
	"ElegirFaccion",
	"EstadoCampana",
	"PedirEstado",
	"DialogoNPC",
	"NotificacionDune",
	"AlertaGusano",
	"ViajarOrnitoptero",
	"ViajarMapa",
	"AccionTienda",
	"ControlNave",
	"ControlGusano",
	"CambiarTraje",
	"EstadoVuelo",
	"AccionCombate",
	"EventoCombate",
} do
	local remoto = Instance.new("RemoteEvent")
	remoto.Name = nombre
	remoto.Parent = remotes
end
remotes.Parent = Shared

local ArrakisWorld = require(script:WaitForChild("ArrakisWorld"))
local SalaPruebas = require(script:WaitForChild("SalaPruebas"))
local AgarreServidor = require(script:WaitForChild("AgarreServidor"))
local GuardadoServidor = require(script:WaitForChild("GuardadoServidor"))
local CampanaServidor = require(script:WaitForChild("CampanaServidor"))
local TiendaServidor = require(script:WaitForChild("TiendaServidor"))
local NPCServidor = require(script:WaitForChild("NPCServidor"))
local DesiertoServidor = require(script:WaitForChild("DesiertoServidor"))
local GusanoServidor = require(script:WaitForChild("GusanoServidor"))
local NavesServidor = require(script:WaitForChild("NavesServidor"))
local VestuarioServidor = require(script:WaitForChild("VestuarioServidor"))
local TormentaServidor = require(script:WaitForChild("TormentaServidor"))
local CombateServidor = require(script:WaitForChild("CombateServidor"))

ArrakisWorld.build()
if Config.SalaPruebas.Activa and (not Config.SalaPruebas.SoloEnStudio or RunService:IsStudio()) then
	SalaPruebas.build(Config.SalaPruebas.Centro)
end
GuardadoServidor.start(remotes, ArrakisWorld)
CampanaServidor.start(remotes, GuardadoServidor)
TiendaServidor.start(remotes, GuardadoServidor)
VestuarioServidor.start(remotes, GuardadoServidor)
CombateServidor.start(remotes, GuardadoServidor)
GuardadoServidor.setAlCambiarFaccion(function(jugador)
	VestuarioServidor.aplicarTraje(jugador)
	CombateServidor.actualizarFaccionJugador(jugador)
	AgarreServidor.entregarArmaFaccion(jugador, tostring(jugador:GetAttribute("Faccion") or "Atreides"))
end)
GusanoServidor.start(remotes, DesiertoServidor.esArenaAbierta)
NavesServidor.start(remotes)
TormentaServidor.start(remotes)
DesiertoServidor.start(remotes, ArrakisWorld, CampanaServidor, GuardadoServidor, GusanoServidor)
AgarreServidor.start(remotes, function(jugador, objeto)
	CampanaServidor.registrarAgarre(jugador, objeto)
end, function(jugador)
	DesiertoServidor.activarMartilleadorPorJugador(jugador)
end, CombateServidor)
NPCServidor.start(remotes, CampanaServidor, CombateServidor)

Players.CharacterAutoLoads = true
print("[Dune] Arrakis mundo abierto (naves pilotables, Shai-Hulud letal/montable, personajes humanos, vestuario y campana) listo.")
