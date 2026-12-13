--!strict
-- Agarre de objetos para PC y VR. El servidor valida cada petición y nunca se fía del cliente.
-- Lógica basada en RobloxVR/Marvel/roblox/src/server/GrabServer.luau, sin nada propio de Marvel.
--
-- VR: el cliente mueve el objeto con sus manos; aquí solo se valida y se le da la propiedad de red.
-- PC: el servidor suelda el objeto a la mano derecha del avatar (tercera persona) y lo lanza al soltar.
--
-- Remotes (los crea init.server.luau):
--   RequestGrab:FireServer(part: BasePart, modo: "VR" | "PC")
--   Release:FireServer(part: BasePart, lanzar: boolean)
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("HTTYD"):WaitForChild("Config"))

local GrabServer = {}

local lastRequest: { [Player]: number } = {}
-- Soldaduras de PC activas: objeto → soldadura
local welds: { [BasePart]: WeldConstraint } = {}

local function validPart(part: any): boolean
	return typeof(part) == "Instance"
		and part:IsA("BasePart")
		and part:IsDescendantOf(workspace)
		and CollectionService:HasTag(part, Config.GrabTag)
		and not part.Anchored
end

local function rootOf(player: Player): BasePart?
	local char = player.Character
	return char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
end

-- Mano derecha del avatar: R15 (RightHand) o R6 (Right Arm)
local function rightHandOf(player: Player): BasePart?
	local char = player.Character
	if not char then
		return nil
	end
	local hand = char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm")
	return if hand and hand:IsA("BasePart") then hand else nil
end

local function tooFast(player: Player): boolean
	local now = os.clock()
	if (lastRequest[player] or 0) > now - Config.Server.RequestCooldown then
		return true
	end
	lastRequest[player] = now
	return false
end

local function devolverFisica(part: BasePart)
	-- El jugador conserva la física un momento para que el lanzamiento se vea fluido.
	task.delay(3, function()
		if part.Parent and part:GetAttribute("HeldBy") == nil then
			pcall(function()
				part:SetNetworkOwnershipAuto()
			end)
		end
	end)
end

local function soltarPC(part: BasePart)
	local weld = welds[part]
	if weld then
		weld:Destroy()
		welds[part] = nil
	end
	part.Massless = false
	part.CanCollide = part:GetAttribute("CanCollideOriginal") ~= false
	part:SetAttribute("CanCollideOriginal", nil)
	part:SetAttribute("HeldBy", nil)
end

local function cogerPC(player: Player, part: BasePart)
	local hand = rightHandOf(player)
	if not hand or (hand.Position - part.Position).Magnitude > Config.PC.GrabReach then
		return
	end
	-- Si el jugador ya lleva algo en la mano, lo suelta primero
	for other, weld in welds do
		if weld.Part0 == hand then
			soltarPC(other)
		end
	end
	local grip = hand:FindFirstChild("RightGripAttachment") :: Attachment?
	part:SetAttribute("CanCollideOriginal", part.CanCollide)
	part.CanCollide = false
	part.Massless = true -- no desequilibra al avatar
	part.CFrame = if grip then grip.WorldCFrame else hand.CFrame * CFrame.new(0, -hand.Size.Y / 2, 0)
	local weld = Instance.new("WeldConstraint")
	weld.Name = "AgarrePC"
	weld.Part0 = hand
	weld.Part1 = part
	weld.Parent = part
	welds[part] = weld
	part:SetAttribute("HeldBy", player.UserId)
end

local function cogerVR(player: Player, part: BasePart)
	local root = rootOf(player)
	if not root or (root.Position - part.Position).Magnitude > Config.Server.MaxGrabDistance then
		return
	end
	local ok = pcall(function()
		part:SetNetworkOwner(player)
	end)
	if ok then
		part:SetAttribute("HeldBy", player.UserId)
	end
end

local function soltarTodo(player: Player)
	for _, part in CollectionService:GetTagged(Config.GrabTag) do
		if part:IsA("BasePart") and part:GetAttribute("HeldBy") == player.UserId then
			if welds[part] then
				soltarPC(part)
			else
				part:SetAttribute("HeldBy", nil)
			end
			devolverFisica(part)
		end
	end
end

function GrabServer.start(remotes: Folder)
	local requestGrab = remotes:WaitForChild("RequestGrab") :: RemoteEvent
	local release = remotes:WaitForChild("Release") :: RemoteEvent

	requestGrab.OnServerEvent:Connect(function(player: Player, part: any, modo: any)
		if tooFast(player) or not validPart(part) then
			return
		end
		local holder = part:GetAttribute("HeldBy")
		if holder ~= nil and holder ~= player.UserId then
			return -- ya lo tiene otro jugador
		end
		if modo == "PC" then
			cogerPC(player, part)
		elseif modo == "VR" then
			cogerVR(player, part)
		end
	end)

	release.OnServerEvent:Connect(function(player: Player, part: any, lanzar: any)
		if not validPart(part) or part:GetAttribute("HeldBy") ~= player.UserId then
			return
		end
		if welds[part] then
			soltarPC(part)
			if lanzar == true then
				-- El servidor calcula el lanzamiento: hacia donde mira el avatar
				local root = rootOf(player)
				if root then
					pcall(function()
						part:SetNetworkOwner(nil)
					end)
					part.AssemblyLinearVelocity = (root.CFrame.LookVector + Vector3.new(0, 0.35, 0)).Unit
						* Config.PC.ThrowSpeed
				end
			end
		else
			-- VR: la velocidad del lanzamiento la pone el cliente, dueño de la física
			part:SetAttribute("HeldBy", nil)
		end
		devolverFisica(part)
	end)

	local function onPlayer(player: Player)
		player.CharacterRemoving:Connect(function()
			soltarTodo(player)
		end)
	end
	Players.PlayerAdded:Connect(onPlayer)
	for _, p in Players:GetPlayers() do
		onPlayer(p)
	end
	Players.PlayerRemoving:Connect(function(player)
		lastRequest[player] = nil
		soltarTodo(player)
	end)
end

return GrabServer
