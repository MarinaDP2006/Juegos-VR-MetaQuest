-- Agarre de objetos: el servidor valida y da la propiedad de red al jugador,
-- para que la física del objeto en su mano sea suave. Nunca se fía del cliente.
local CollectionService = game:GetService("CollectionService")
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Marvel"):WaitForChild("Config"))

local GrabServer = {}

local lastRequest: { [Player]: number } = {}

local function validPart(part: any): boolean
	return typeof(part) == "Instance"
		and part:IsA("BasePart")
		and part:IsDescendantOf(workspace)
		and CollectionService:HasTag(part, "Grabbable")
		and not part.Anchored
end

local function nearPlayer(player: Player, part: BasePart): boolean
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return false
	end
	return (root.Position - part.Position).Magnitude <= Config.Server.MaxGrabDistance
end

function GrabServer.start(remotes: Folder)
	local requestGrab = remotes:WaitForChild("RequestGrab") :: RemoteEvent
	local release = remotes:WaitForChild("Release") :: RemoteEvent

	requestGrab.OnServerEvent:Connect(function(player, part)
		local now = os.clock()
		if (lastRequest[player] or 0) > now - 0.1 then
			return -- limita el ritmo de peticiones
		end
		lastRequest[player] = now
		if not validPart(part) or not nearPlayer(player, part) then
			return
		end
		local holder = part:GetAttribute("HeldBy")
		if holder and holder ~= player.UserId then
			return -- ya lo tiene otro jugador
		end
		local ok = pcall(function()
			part:SetNetworkOwner(player)
		end)
		if ok then
			part:SetAttribute("HeldBy", player.UserId)
		end
	end)

	release.OnServerEvent:Connect(function(player, part)
		if not validPart(part) or part:GetAttribute("HeldBy") ~= player.UserId then
			return
		end
		part:SetAttribute("HeldBy", nil)
		-- El jugador conserva la física un momento para que el lanzamiento se vea fluido.
		task.delay(3, function()
			if part.Parent and part:GetAttribute("HeldBy") == nil then
				pcall(function()
					part:SetNetworkOwnershipAuto()
				end)
			end
		end)
	end)

	game:GetService("Players").PlayerRemoving:Connect(function(player)
		lastRequest[player] = nil
		for _, part in CollectionService:GetTagged("Grabbable") do
			if part:GetAttribute("HeldBy") == player.UserId then
				part:SetAttribute("HeldBy", nil)
			end
		end
	end)
end

return GrabServer
