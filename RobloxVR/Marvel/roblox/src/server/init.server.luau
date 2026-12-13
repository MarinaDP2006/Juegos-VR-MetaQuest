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
local NY = require(script.NewYorkWorld)
NY.build()
require(script.GrabServer).start(remotes)
require(script.ProgressServer).start(remotes)

require(script.Travel).start({
	tva = CFrame.lookAt(Vector3.new(0, 4, -38), Vector3.new(0, 4, 0)),
	nuevayork = NY.SPAWN,
})
require(script.Traffic).start(NY, 10)

-- Taxis conducibles: quien se sienta al volante simula su física (sin retardo)
local CollectionService = game:GetService("CollectionService")
for _, car in CollectionService:GetTagged("DrivableCar") do
	local seat = car:FindFirstChild("Conductor") :: VehicleSeat
	local body = car.PrimaryPart :: BasePart
	seat:GetPropertyChangedSignal("Occupant"):Connect(function()
		local hum = seat.Occupant
		local player = hum and Players:GetPlayerFromCharacter(hum.Parent)
		pcall(function()
			if player then
				body:SetNetworkOwner(player)
			else
				body:SetNetworkOwnershipAuto()
			end
		end)
	end)
end

-- NPC: 12 civiles en Nueva York + 4 analistas en la TVA (límite global < 30)
local Civilians = require(script.Civilians)
Civilians.start(NY, 12)
local analysts = Instance.new("Folder")
analysts.Name = "Analistas"
analysts.Parent = workspace:WaitForChild("TVA")
Civilians.standing(analysts, {
	CFrame.lookAt(Vector3.new(66, 0, -50), Vector3.new(100, 0, -36)),
	CFrame.lookAt(Vector3.new(76, 0, -28), Vector3.new(100, 0, -36)),
	CFrame.lookAt(Vector3.new(-50, 0, 30), Vector3.new(-80, 0, 30)),
	CFrame.lookAt(Vector3.new(-14, 0, 12), Vector3.new(-22, 0, 8)),
})

Players.CharacterAutoLoads = true
