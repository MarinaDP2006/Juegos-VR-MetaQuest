-- Applies Roblox AI-generated PBR MaterialVariants to the existing terrain.
-- Run in Studio Edit after BuildArrakisTerrain.lua. Safe to rerun: it reuses slots.

local Terrain = workspace.Terrain
local MaterialService = game:GetService("MaterialService")
local materialFolder = MaterialService:FindFirstChild("AssistantMaterials")
local function findVariant(name)
	if not materialFolder then return nil end
	for _, item in ipairs(materialFolder:GetDescendants()) do
		if item:IsA("MaterialVariant") and item.Name == name then return item end
	end
	return nil
end

local sandVariant = findVariant("DuneArrakisSand")
local rockVariant = findVariant("DuneShieldRock")
assert(sandVariant and sandVariant.BaseMaterial == Enum.Material.Sand, "Generate DuneArrakisSand with Roblox AI first")
assert(rockVariant and rockVariant.BaseMaterial == Enum.Material.Rock, "Generate DuneShieldRock with Roblox AI first")

local function getOrCreateSlot(material, variantName)
	for slot = 23, 63 do
		local currentMaterial, currentVariant = Terrain:GetMaterialSlot(slot)
		if currentMaterial == material and currentVariant == variantName then return slot end
	end
	for slot = 23, 63 do
		if Terrain:GetMaterialSlot(slot) == nil then
			Terrain:SetMaterialSlot(slot, material, variantName, Color3.new(1, 1, 1))
			return slot
		end
	end
	error("No free terrain material slots")
end

local sandSlot = getOrCreateSlot(Enum.Material.Sand, sandVariant.Name)
local rockSlot = getOrCreateSlot(Enum.Material.Rock, rockVariant.Name)
local paintedSand, paintedRock = 0, 0
for x0 = -900, 899, 128 do
	for z0 = -750, 749, 128 do
		for y0 = -16, 127, 128 do
			local region = Region3.new(Vector3.new(x0, y0, z0), Vector3.new(math.min(x0 + 128, 900), math.min(y0 + 128, 128), math.min(z0 + 128, 750))):ExpandToGrid(4)
			local data = Terrain:ReadVoxelChannels(region, 4, {"SolidMaterial", "SolidMaterialIndex", "SolidOccupancy"})
			for ix = 1, data.Size.X do
				for iy = 1, data.Size.Y do
					for iz = 1, data.Size.Z do
						if data.SolidOccupancy[ix][iy][iz] > 0 then
							local material = data.SolidMaterial[ix][iy][iz]
							if material == Enum.Material.Sand then
								data.SolidMaterialIndex[ix][iy][iz] = sandSlot
								paintedSand += 1
							elseif material == Enum.Material.Rock then
								data.SolidMaterialIndex[ix][iy][iz] = rockSlot
								paintedRock += 1
							end
						end
					end
				end
			end
			Terrain:WriteVoxelChannels(region, 4, {SolidMaterialIndex = data.SolidMaterialIndex, SolidOccupancy = data.SolidOccupancy})
			task.wait()
		end
	end
end
print("AI terrain materials applied", sandVariant.Name, sandSlot, paintedSand, rockVariant.Name, rockSlot, paintedRock)
