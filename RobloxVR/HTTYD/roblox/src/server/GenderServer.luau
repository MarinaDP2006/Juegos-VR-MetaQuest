--!strict
-- Elección de hombre o mujer al entrar. El cliente solo propone; el servidor
-- acepta un valor de la lista y solo una vez por partida.
-- (El guardado en DataStore llega en la tarea 5, con ProgressServer.)
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("HTTYD"):WaitForChild("Config"))

local GenderServer = {}

local function esValido(valor: any): boolean
	if type(valor) ~= "string" then
		return false
	end
	for _, g in Config.Generos do
		if g == valor then
			return true
		end
	end
	return false
end

function GenderServer.start(remotes: Folder)
	local elegir = remotes:WaitForChild("ElegirGenero") :: RemoteEvent
	elegir.OnServerEvent:Connect(function(player: Player, valor: any)
		if player:GetAttribute("Genero") ~= nil then
			return -- ya eligió: no se cambia desde el cliente
		end
		if esValido(valor) then
			player:SetAttribute("Genero", valor)
		end
	end)
end

return GenderServer
