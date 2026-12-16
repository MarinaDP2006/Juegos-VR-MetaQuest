-- DUNE: sistemas completos de juego (facción, traje, combate, misiones, guardado, Coriolis).
local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local store = nil
pcall(function() store = DataStoreService:GetDataStore("DuneArrakisV1") end)

local remotes = ReplicatedStorage:FindFirstChild("DuneRemotes") or Instance.new("Folder")
remotes.Name = "DuneRemotes"; remotes.Parent = ReplicatedStorage
local function remote(name)
	local r = remotes:FindFirstChild(name) or Instance.new("RemoteEvent")
	r.Name = name; r.Parent = remotes; return r
end
local chooseFaction = remote("ChooseFaction")
local attackRemote = remote("Attack")
local missionRemote = remote("MissionUpdate")

local factionColors = {
	ATREIDES = Color3.fromRGB(35,72,81),
	HARKONNEN = Color3.fromRGB(20,20,26),
	FREMEN = Color3.fromRGB(120,79,49),
}
local spawns = {
	ATREIDES = Vector3.new(-620, 30, -545),
	HARKONNEN = Vector3.new(620, 30, -545),
	FREMEN = Vector3.new(0, 30, 372),
}
local function applySuit(player)
	local character = player.Character
	if not character then return end
	local color = factionColors[player:GetAttribute("Faction") or "FREMEN"]
	for _, part in ipairs(character:GetDescendants()) do
		if part:IsA("BasePart") and part.Name ~= "Head" and part.Name ~= "HumanoidRootPart" then
			part.Color = color; part.Material = Enum.Material.Fabric
		end
	end
end
local function loadPlayer(player)
	player:SetAttribute("Faction", "FREMEN")
	player:SetAttribute("Mission", 1)
	player:SetAttribute("Spice", 0)
	if store then
		local ok, data = pcall(function() return store:GetAsync("player_"..player.UserId) end)
		if ok and type(data) == "table" then
			if data.Faction then player:SetAttribute("Faction", data.Faction) end
			if data.Mission then player:SetAttribute("Mission", data.Mission) end
			if data.Spice then player:SetAttribute("Spice", data.Spice) end
		end
	end
end
local function savePlayer(player)
	if not store then return end
	pcall(function()
		store:SetAsync("player_"..player.UserId, {
			Faction = player:GetAttribute("Faction"),
			Mission = player:GetAttribute("Mission"),
			Spice = player:GetAttribute("Spice"),
		})
	end)
end
Players.PlayerAdded:Connect(function(player)
	loadPlayer(player)
	player.CharacterAdded:Connect(function() task.wait(0.4); applySuit(player) end)
end)
Players.PlayerRemoving:Connect(savePlayer)
game:BindToClose(function() for _, p in ipairs(Players:GetPlayers()) do savePlayer(p) end end)

chooseFaction.OnServerEvent:Connect(function(player, faction)
	if not spawns[faction] then return end
	player:SetAttribute("Faction", faction)
	applySuit(player)
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if root then root.CFrame = CFrame.new(spawns[faction]) end
	missionRemote:FireClient(player, player:GetAttribute("Mission") or 1)
	savePlayer(player)
end)

-- Combate cuerpo a cuerpo con escudo: daño a NPC cercanos delante del jugador
attackRemote.OnServerEvent:Connect(function(player)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local now = os.clock()
	if now - (player:GetAttribute("LastAttack") or 0) < 0.55 then return end
	player:SetAttribute("LastAttack", now)
	local complete = workspace:FindFirstChild("ArrakisComplete")
	local npcFolder = complete and complete:FindFirstChild("NPC")
	if not npcFolder then return end
	for _, model in ipairs(npcFolder:GetChildren()) do
		local humanoid = model:FindFirstChildOfClass("Humanoid")
		local targetRoot = model:FindFirstChild("HumanoidRootPart")
		if humanoid and targetRoot and humanoid.Health > 0 then
			local delta = targetRoot.Position - root.Position
			if delta.Magnitude < 9 and root.CFrame.LookVector:Dot(delta.Unit) > 0.35 then
				humanoid:TakeDamage(25)
				if humanoid.Health <= 0 then
					player:SetAttribute("Spice", (player:GetAttribute("Spice") or 0) + 10)
				end
			end
		end
	end
end)

-- Misiones: avanzar al llegar a objetivos por facción (centro, base rival, sietch...)
local objectives = {
	Vector3.new(0,0,0), Vector3.new(-620,0,-620), Vector3.new(620,0,-620),
	Vector3.new(0,0,650), Vector3.new(-650,0,420), Vector3.new(650,0,420),
	Vector3.new(0,0,-905), Vector3.new(-430,0,-430), Vector3.new(430,0,-430), Vector3.new(0,0,0),
}
task.spawn(function()
	while true do
		task.wait(2)
		for _, player in ipairs(Players:GetPlayers()) do
			local mission = player:GetAttribute("Mission") or 1
			local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
			if root and mission <= 10 then
				local target = objectives[mission]
				if (Vector3.new(root.Position.X,0,root.Position.Z) - target).Magnitude < 120 then
					player:SetAttribute("Mission", mission + 1)
					player:SetAttribute("Spice", (player:GetAttribute("Spice") or 0) + 25)
					missionRemote:FireClient(player, mission + 1)
					savePlayer(player)
				end
			end
		end
	end
end)

-- Tormenta de Coriolis: solo de noche, viento y daño fuera de refugio
local atmosphere = Lighting:FindFirstChild("ArrakisDust")
task.spawn(function()
	while true do
		task.wait(45)
		local h = Lighting.ClockTime
		local night = h >= 20 or h < 5
		if night and math.random() < 0.45 then
			ReplicatedStorage:SetAttribute("Coriolis", true)
			if atmosphere then atmosphere.Density = 0.55; atmosphere.Haze = 2.4 end
			for _ = 1, 12 do
				task.wait(5)
				for _, player in ipairs(Players:GetPlayers()) do
					local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
					local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
					if root and humanoid then
						local sheltered = root.Position.Y < -10
							or (Vector3.new(root.Position.X,0,root.Position.Z)-Vector3.new(-620,0,-620)).Magnitude < 285
							or (Vector3.new(root.Position.X,0,root.Position.Z)-Vector3.new(620,0,-620)).Magnitude < 295
						if not sheltered then humanoid:TakeDamage(4) end
					end
				end
			end
			ReplicatedStorage:SetAttribute("Coriolis", false)
			if atmosphere then atmosphere.Density = 0.12; atmosphere.Haze = 0.75 end
		end
	end
end)
