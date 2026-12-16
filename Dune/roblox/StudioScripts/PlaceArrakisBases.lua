-- DUNE / ARRakis — coloca las escenas de base que ya generó la IA.
-- Ejecutar desde Command Bar DESPUÉS de BuildArrakisTerrain.lua.

local Workspace = game:GetService("Workspace")
local stampName = "ArrakisBasesPlacementStamp"
if Workspace:FindFirstChild(stampName) then
	warn("Faction bases were already positioned. Remove Workspace." .. stampName .. " only to place them again.")
	return
end

local terrainStamp = Workspace:FindFirstChild("ArrakisTerrainBuildStamp")
if not terrainStamp then
	error("BuildArrakisTerrain.lua must run before the base placement step.")
end

local targets = {
	{ name = "Arrakis Limestone Outpost", id = "ATREIDES", position = Vector3.new(-520, -12, -280), maxRadius = 165 },
	{ name = "Carthag Blackstone Industrial Outpost", id = "HARKONNEN", position = Vector3.new(520, -12, -280), maxRadius = 175 },
	{ name = "Tabr Sandstone Refuge", id = "FREMEN", position = Vector3.new(0, -12, 450), maxRadius = 160 },
	{ name = "Sandstone Water Refuge", id = "CENTRAL_CISTERN", position = Vector3.new(0, -12, 0), maxRadius = 105 },
}

local function getBounds(parts)
	local minimum = Vector3.new(math.huge, math.huge, math.huge)
	local maximum = Vector3.new(-math.huge, -math.huge, -math.huge)
	for _, part in ipairs(parts) do
		local half = part.Size * 0.5
		for sx = -1, 1, 2 do
			for sy = -1, 1, 2 do
				for sz = -1, 1, 2 do
					local corner = part.CFrame:PointToWorldSpace(Vector3.new(half.X * sx, half.Y * sy, half.Z * sz))
					minimum = Vector3.new(math.min(minimum.X, corner.X), math.min(minimum.Y, corner.Y), math.min(minimum.Z, corner.Z))
					maximum = Vector3.new(math.max(maximum.X, corner.X), math.max(maximum.Y, corner.Y), math.max(maximum.Z, corner.Z))
				end
			end
		end
	end
	return minimum, maximum
end

local placedCount = 0
for _, target in ipairs(targets) do
	local folder = Workspace:FindFirstChild(target.name)
	if not folder then
		warn("Generated scene is missing:", target.name)
		continue
	end
	local parts = {}
	for _, item in ipairs(folder:GetDescendants()) do
		if item:IsA("BasePart") then table.insert(parts, item) end
	end
	if #parts == 0 then
		warn("Generated scene has no geometry:", target.name)
		continue
	end

	local minimum, maximum = getBounds(parts)
	local center = (minimum + maximum) * 0.5
	local delta = Vector3.new(target.position.X - center.X, target.position.Y - minimum.Y, target.position.Z - center.Z)
	for _, part in ipairs(parts) do
		part.CFrame = CFrame.new(delta) * part.CFrame
		part.Anchored = true
	end

	local footprint = math.max(maximum.X - minimum.X, maximum.Z - minimum.Z) * 0.5
	if footprint > target.maxRadius then
		warn(target.id, "generated footprint is larger than its map zone:", math.floor(footprint), "studs radius")
	end
	folder:SetAttribute("FactionId", target.id)
	folder:SetAttribute("MapX", target.position.X)
	folder:SetAttribute("MapZ", target.position.Z)
	placedCount += 1
	print(target.id, "placed at", target.position, "with", #parts, "anchored parts")
end

-- Generator scripts are leftovers after the AI scene folders have been created.
-- Disable them so Play mode won't create a second copy over the saved architecture.
local disabledScripts = 0
for _, item in ipairs(Workspace:GetDescendants()) do
	if item:IsA("Script") and item.Name == "GeneratedLayout" then
		item.Disabled = true
		disabledScripts += 1
	end
end

local spawn = Workspace:FindFirstChildOfClass("SpawnLocation")
if spawn then
	spawn.Position = Vector3.new(0, -11.5, 150)
	spawn.Anchored = true
end

local stamp = Instance.new("Folder")
stamp.Name = stampName
stamp:SetAttribute("Version", "arrakis-bases-medium-v1")
stamp:SetAttribute("PlacedBaseCount", placedCount)
stamp:SetAttribute("DisabledGeneratorScripts", disabledScripts)
stamp.Parent = Workspace

print("Arrakis faction bases placed. Inspect footprints and save the place before continuing with NPCs and vehicles.")
