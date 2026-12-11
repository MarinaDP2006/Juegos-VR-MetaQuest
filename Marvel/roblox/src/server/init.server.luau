-- Arranque del servidor de la TVA (lugar principal de Marvel VR).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Marvel")

-- Los RemoteEvents se crean aquí, en un solo sitio, antes de que nadie los use.
local remotes = Instance.new("Folder")
remotes.Name = "Remotes"
for _, name in { "RequestGrab", "Release", "SelectHero", "SaveGame", "SaveResult" } do
	local ev = Instance.new("RemoteEvent")
	ev.Name = name
	ev.Parent = remotes
end
remotes.Parent = Shared

require(script.TVAWorld).build()
require(script.GrabServer).start(remotes)
require(script.ProgressServer).start(remotes)

Players.CharacterAutoLoads = true
