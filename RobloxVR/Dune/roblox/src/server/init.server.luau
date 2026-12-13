-- Arranque del servidor de Dune Experience VR: remotos, Arrakis, agarre, guardado, NPC, campana y desierto.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Dune")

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
} do
	local remoto = Instance.new("RemoteEvent")
	remoto.Name = nombre
	remoto.Parent = remotes
end
remotes.Parent = Shared

local ArrakisWorld = require(script:WaitForChild("ArrakisWorld"))
local AgarreServidor = require(script:WaitForChild("AgarreServidor"))
local GuardadoServidor = require(script:WaitForChild("GuardadoServidor"))
local CampanaServidor = require(script:WaitForChild("CampanaServidor"))
local NPCServidor = require(script:WaitForChild("NPCServidor"))
local DesiertoServidor = require(script:WaitForChild("DesiertoServidor"))

ArrakisWorld.build()
GuardadoServidor.start(remotes)
CampanaServidor.start(remotes, GuardadoServidor)
AgarreServidor.start(remotes, function(jugador, objeto)
	CampanaServidor.registrarAgarre(jugador, objeto)
end)
NPCServidor.start(remotes, CampanaServidor)
DesiertoServidor.start(remotes, ArrakisWorld, CampanaServidor, GuardadoServidor)

Players.CharacterAutoLoads = true
print("[Dune] Arrakis, manos/agarre, NPC, campana y guardado listos.")
