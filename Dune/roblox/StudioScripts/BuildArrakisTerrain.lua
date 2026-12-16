-- DUNE / ARRakis — generador de terreno de una sola ejecución
-- Pega este archivo en la Command Bar de Studio y ejecútalo UNA vez en modo Edit.
-- No es un Script de ejecución del servidor. Deja el terreno guardado en el place.

local Workspace = game:GetService("Workspace")
local MaterialService = game:GetService("MaterialService")
local Terrain = Workspace.Terrain

local BUILD_VERSION = "arrakis-medium-v1"
local markerName = "ArrakisTerrainBuildStamp"
local priorMarker = Workspace:FindFirstChild(markerName)
if priorMarker and priorMarker:GetAttribute("Version") == BUILD_VERSION then
	warn("Arrakis terrain is already built. Remove Workspace." .. markerName .. " only when you intend to rebuild it.")
	return
end

local RNG = Random.new(20261216)
local SAND = Enum.Material.Sand
local ROCK = Enum.Material.Rock
local AIR = Enum.Material.Air

-- The previous scene uses an empty Terrain and a 2048-stud Baseplate placeholder.
-- Rebuild the Terrain intentionally; the faction buildings remain for the later world pass.
Terrain:Clear()
Terrain:FillBlock(CFrame.new(0, -60, 0), Vector3.new(1800, 96, 1500), SAND)

local protected = {
	{ x = -520, z = -280, radius = 205 }, -- Arrakeen pad
	{ x = 520, z = -280, radius = 215 }, -- Carthag pad
	{ x = 0, z = 450, radius = 195 }, -- Sietch Tabr pad
	{ x = 0, z = 0, radius = 130 }, -- cistern basin
}

local function protectedFromDune(x, z, radius)
	for _, region in ipairs(protected) do
		local dx, dz = x - region.x, z - region.z
		if dx * dx + dz * dz < (region.radius + radius * 0.45) ^ 2 then
			return true
		end
	end
	return false
end

-- Wind-softened, irregular dune masses. Each ball overlaps the natural bed so nothing floats.
local duneCount = 0
for z = -610, 610, 185 do
	for x = -760, 760, 190 do
		local px = x + RNG:NextNumber(-52, 52)
		local pz = z + RNG:NextNumber(-48, 48)
		local radius = RNG:NextNumber(76, 118)
		if not protectedFromDune(px, pz, radius) then
			local y = RNG:NextNumber(-6, 12)
			Terrain:FillBall(Vector3.new(px, y, pz), radius, SAND)
			duneCount += 1
			if duneCount % 10 == 0 then task.wait() end
		end
	end
end

-- Shield Wall: a continuous, eroded rock ridge across the northern horizon.
for x = -760, 760, 105 do
	local radius = RNG:NextNumber(72, 96)
	Terrain:FillBall(Vector3.new(x, RNG:NextNumber(20, 36), -674 + RNG:NextNumber(-10, 10)), radius, ROCK)
	if (x + 760) % 315 == 0 then task.wait() end
end

-- Short outcrops frame the south edge and mark sheltered routes without fencing the map.
for x = -690, 690, 230 do
	local radius = RNG:NextNumber(38, 60)
	Terrain:FillBall(Vector3.new(x + RNG:NextNumber(-35, 35), RNG:NextNumber(2, 14), 704 + RNG:NextNumber(-22, 22)), radius, ROCK)
end

-- Protected central cistern: cut a shallow rounded basin, then put the water below the rim.
Terrain:FillBall(Vector3.new(0, -5, 0), 43, AIR)
for index = 0, 15 do
	local angle = math.pi * 2 * index / 16
	local radius = 47
	Terrain:FillBall(Vector3.new(math.cos(angle) * radius, -5, math.sin(angle) * radius), 13, ROCK)
end
Terrain:FillBlock(CFrame.new(0, -25, 0), Vector3.new(52, 14, 48), Enum.Material.Water)

-- Apply the generated AI material variants to terrain sand and rock when their
-- BaseMaterial matches. If a variant is missing, keep the natural Roblox material.
local function ensureTerrainSlot(material, variantName, tint)
	local variant = MaterialService:FindFirstChild(variantName)
	if not (variant and variant:IsA("MaterialVariant") and variant.BaseMaterial == material) then
		variant = nil
	end
	for slot = 23, 63 do
		local currentMaterial, currentVariant = Terrain:GetMaterialSlot(slot)
		if currentMaterial == material and currentVariant == (variant and variant.Name or "") then
			return slot
		end
	end
	for slot = 23, 63 do
		if Terrain:GetMaterialSlot(slot) == nil then
			Terrain:SetMaterialSlot(slot, material, variant and variant.Name or "", tint)
			return slot
		end
	end
	return nil
end

local sandSlot = ensureTerrainSlot(SAND, "DuneArrakisSand", Color3.fromRGB(191, 157, 116))
local rockSlot = ensureTerrainSlot(ROCK, "DuneShieldRock", Color3.fromRGB(117, 106, 91))

-- Paint the generated variants in bounded voxel batches to avoid a single memory spike.
if sandSlot or rockSlot then
	local sandPainted, rockPainted = 0, 0
	for x0 = -900, 899, 256 do
		for z0 = -750, 749, 256 do
			for y0 = -16, 159, 112 do
				local region = Region3.new(Vector3.new(x0, y0, z0), Vector3.new(math.min(x0 + 256, 900), math.min(y0 + 112, 160), math.min(z0 + 256, 750))):ExpandToGrid(4)
				local voxels = Terrain:ReadVoxelChannels(region, 4, { "SolidMaterial", "SolidMaterialIndex", "SolidOccupancy" })
				for ix = 1, voxels.Size.X do
					for iy = 1, voxels.Size.Y do
						for iz = 1, voxels.Size.Z do
							local material = voxels.SolidMaterial[ix][iy][iz]
							if voxels.SolidOccupancy[ix][iy][iz] > 0 and material == SAND and sandSlot then
								voxels.SolidMaterialIndex[ix][iy][iz] = sandSlot
								sandPainted += 1
							elseif voxels.SolidOccupancy[ix][iy][iz] > 0 and material == ROCK and rockSlot then
								voxels.SolidMaterialIndex[ix][iy][iz] = rockSlot
								rockPainted += 1
							end
						end
					end
				end
				Terrain:WriteVoxelChannels(region, 4, {
					SolidMaterialIndex = voxels.SolidMaterialIndex,
					SolidOccupancy = voxels.SolidOccupancy,
				})
				task.wait()
			end
		end
	end
	print("Arrakis terrain materials assigned", "sand slot", sandSlot or "default", "sand voxels", sandPainted, "rock slot", rockSlot or "default", "rock voxels", rockPainted)
else
	warn("No free terrain material slot; the map uses default Sand for now.")
end

local baseplate = Workspace:FindFirstChild("Baseplate")
if baseplate then baseplate:Destroy() end
Workspace.FallenPartsDestroyHeight = -180

local marker = Instance.new("Folder")
marker.Name = markerName
marker:SetAttribute("Version", BUILD_VERSION)
marker:SetAttribute("WidthStuds", 1800)
marker:SetAttribute("DepthStuds", 1500)
marker:SetAttribute("DuneMounds", duneCount)
marker:SetAttribute("WaterFeature", "Protected central cistern")
marker.Parent = Workspace

print(string.format("Arrakis terrain built: 1800 x 1500 studs; %d dune mounds; central protected cistern; Shield Wall to the north.", duneCount))
