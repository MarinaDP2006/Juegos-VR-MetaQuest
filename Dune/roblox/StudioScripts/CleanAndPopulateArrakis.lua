-- DUNE / ARRAKIS: limpieza segura + población completa de bases.
-- Uso: pegar TODO en View > Command Bar (modo Edit) y ejecutar UNA vez.
-- Es idempotente: borra su carpeta anterior ArrakisPopulation y la recrea.
-- No borra bases ni terreno. Solo retira objetos cuyo nombre indique placeholder/prueba
-- y piezas sueltas muy pequeñas y negras fuera de las bases (cubos provisionales).

local Workspace = game:GetService("Workspace")

local function groundY(x, z)
	local hit = Workspace:Raycast(Vector3.new(x, 220, z), Vector3.new(0, -440, 0))
	return hit and hit.Position.Y or 0
end

-- 1) Limpieza segura de provisionales
local removed = 0
local baseCenters = {Vector3.new(-520,0,-280), Vector3.new(520,0,-280), Vector3.new(0,0,450)}
local function nearBase(pos)
	for _, c in ipairs(baseCenters) do
		if (Vector3.new(pos.X,0,pos.Z)-c).Magnitude < 150 then return true end
	end
	return false
end
for _, obj in ipairs(Workspace:GetDescendants()) do
	if obj:IsA("BasePart") and not obj:IsDescendantOf(Workspace.Terrain) then
		local n = string.lower(obj.Name)
		local provisionalName = n:find("placeholder") or n:find("prueba") or n:find("test") or n == "cube" or n == "cubo"
		local tinyBlackLoose = obj.Size.Magnitude < 9 and obj.Color.R < 0.08 and obj.Color.G < 0.08 and obj.Color.B < 0.08 and not nearBase(obj.Position)
		if provisionalName or tinyBlackLoose then
			obj:Destroy(); removed += 1
		end
	end
end

local old = Workspace:FindFirstChild("ArrakisPopulation")
if old then old:Destroy() end
local root = Instance.new("Folder"); root.Name = "ArrakisPopulation"; root.Parent = Workspace
local npcFolder = Instance.new("Folder"); npcFolder.Name = "NPC"; npcFolder.Parent = root
local propFolder = Instance.new("Folder"); propFolder.Name = "Props"; propFolder.Parent = root
local borderFolder = Instance.new("Folder"); borderFolder.Name = "WorldBorder"; borderFolder.Parent = root

local function part(parent, name, size, cframe, color, material)
	local p = Instance.new("Part")
	p.Name = name; p.Size = size; p.CFrame = cframe; p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.Anchored = true; p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

-- 2) Bordes del mundo: falda de arena al horizonte, anillo de rocas y muros invisibles
local sand = Color3.fromRGB(196, 141, 92)
local rock = Color3.fromRGB(96, 78, 62)
part(borderFolder, "SandSkirt", Vector3.new(7000, 2, 7000), CFrame.new(0, -16, 0), sand, Enum.Material.Sand)
local rng = Random.new(12345)
for i = 1, 90 do
	local angle = (i / 90) * math.pi * 2
	local radiusX, radiusZ = 980 + rng:NextNumber(-40, 90), 830 + rng:NextNumber(-40, 90)
	local x, z = math.cos(angle) * radiusX, math.sin(angle) * radiusZ
	local h = rng:NextNumber(45, 120)
	local rockPart = part(borderFolder, "BorderRock"..i,
		Vector3.new(rng:NextNumber(70, 150), h, rng:NextNumber(60, 120)),
		CFrame.new(x, groundY(x, z) + h/2 - 18, z) * CFrame.Angles(0, rng:NextNumber(0, math.pi), rng:NextNumber(-0.08, 0.08)),
		rock, Enum.Material.Rock)
	rockPart.Shape = Enum.PartType.Block
end
local walls = {
	{Vector3.new(0, 60, -790), Vector3.new(1900, 220, 4)},
	{Vector3.new(0, 60, 790), Vector3.new(1900, 220, 4)},
	{Vector3.new(-940, 60, 0), Vector3.new(4, 220, 1600)},
	{Vector3.new(940, 60, 0), Vector3.new(4, 220, 1600)},
}
for i, w in ipairs(walls) do
	local wall = part(borderFolder, "InvisibleWall"..i, w[2], CFrame.new(w[1]), sand)
	wall.Transparency = 1; wall.CanCollide = true; wall.CanQuery = false
end

-- 3) NPC: rig humanoide sencillo pero vestido por facción, con nombre visible.
local skinTones = {Color3.fromRGB(198,150,110), Color3.fromRGB(160,112,78), Color3.fromRGB(226,184,145), Color3.fromRGB(120,82,58)}
local function makeNPC(def, index)
	local model = Instance.new("Model"); model.Name = def.id; model.Parent = npcFolder
	local x, z = def.x, def.z
	local y = groundY(x, z)
	local facing = CFrame.lookAt(Vector3.new(x, y, z), Vector3.new(x + def.fx, y, z + def.fz))
	local function limb(name, size, offset, color, material)
		local p = part(model, name, size, facing * CFrame.new(offset), color, material)
		p.Anchored = false; p.CanCollide = false
		return p
	end
	local suit, accent = def.suit, def.accent
	local skin = def.skin or skinTones[(index % #skinTones) + 1]
	local torso = limb("Torso", Vector3.new(2, 2, 1), Vector3.new(0, 3.1, 0), suit, Enum.Material.Fabric)
	limb("Head", Vector3.new(1.1, 1.1, 1.1), Vector3.new(0, 4.75, 0), skin, Enum.Material.SmoothPlastic)
	limb("Left Arm", Vector3.new(0.7, 2, 0.7), Vector3.new(-1.35, 3.1, 0), suit, Enum.Material.Fabric)
	limb("Right Arm", Vector3.new(0.7, 2, 0.7), Vector3.new(1.35, 3.1, 0), suit, Enum.Material.Fabric)
	limb("Left Leg", Vector3.new(0.8, 2.1, 0.8), Vector3.new(-0.5, 1.05, 0), accent, Enum.Material.Fabric)
	limb("Right Leg", Vector3.new(0.8, 2.1, 0.8), Vector3.new(0.5, 1.05, 0), accent, Enum.Material.Fabric)
	-- Detalles de traje: mochila/tubos, cinturón, capucha o casco según facción
	limb("Backpack", Vector3.new(1.5, 1.7, 0.55), Vector3.new(0, 3.25, 0.78), accent, Enum.Material.Metal)
	limb("Belt", Vector3.new(2.05, 0.35, 1.05), Vector3.new(0, 2.05, 0), accent, Enum.Material.Leather)
	if def.hood then
		limb("Hood", Vector3.new(1.45, 0.55, 1.45), Vector3.new(0, 5.35, 0.1), suit, Enum.Material.Fabric)
		limb("Mask", Vector3.new(1.0, 0.55, 0.2), Vector3.new(0, 4.55, -0.58), accent, Enum.Material.Fabric)
	elseif def.helmet then
		limb("Helmet", Vector3.new(1.35, 0.7, 1.35), Vector3.new(0, 5.25, 0), accent, Enum.Material.Metal)
	end
	if def.cape then limb("Cape", Vector3.new(2.1, 3.0, 0.18), Vector3.new(0, 2.9, 0.72), accent, Enum.Material.Fabric) end
	if def.hooks then limb("MakerHooks", Vector3.new(0.18, 1.6, 0.18), Vector3.new(1.75, 2.2, 0), Color3.fromRGB(210,200,180), Enum.Material.Metal) end
	if def.blade then limb("Blade", Vector3.new(0.14, 1.7, 0.3), Vector3.new(1.8, 2.0, 0), Color3.fromRGB(225,220,205), Enum.Material.Metal) end
	local humanoid = Instance.new("Humanoid")
	humanoid.DisplayName = def.label; humanoid.MaxHealth = 100; humanoid.Health = 100
	humanoid.WalkSpeed = 8; humanoid.Parent = model
	local rootPart = limb("HumanoidRootPart", Vector3.new(2, 2, 1), Vector3.new(0, 3.1, 0), suit)
	rootPart.Transparency = 1
	model.PrimaryPart = rootPart
	for _, p in ipairs(model:GetChildren()) do
		if p:IsA("BasePart") and p ~= rootPart then
			local weld = Instance.new("WeldConstraint"); weld.Part0 = rootPart; weld.Part1 = p; weld.Parent = p
		end
	end
	model:SetAttribute("HomeX", x); model:SetAttribute("HomeZ", z)
	model:SetAttribute("Faction", def.faction); model:SetAttribute("Role", def.role)
	local billboard = Instance.new("BillboardGui")
	billboard.Name = "NameTag"; billboard.Size = UDim2.fromScale(6, 1.2)
	billboard.StudsOffset = Vector3.new(0, 3.6, 0); billboard.AlwaysOnTop = false; billboard.Parent = torso
	local text = Instance.new("TextLabel")
	text.Size = UDim2.fromScale(1, 1); text.BackgroundTransparency = 1
	text.Text = def.label; text.Font = Enum.Font.GothamMedium; text.TextScaled = true
	text.TextColor3 = Color3.fromRGB(245, 232, 205); text.TextStrokeTransparency = 0.35
	text.Parent = billboard
	return model
end

local atreides, atreidesAccent = Color3.fromRGB(35,72,81), Color3.fromRGB(24,38,48)
local harkonnen, harkonnenAccent = Color3.fromRGB(28,28,32), Color3.fromRGB(85,88,94)
local fremen, fremenAccent = Color3.fromRGB(120,79,49), Color3.fromRGB(74,52,34)
local people = {
	{id="NPC_Atreides_Guardia", label="Guardia Atreides", faction="ATREIDES", role="guardia", x=-505, z=-255, fx=1, fz=0, suit=atreides, accent=atreidesAccent, helmet=true},
	{id="NPC_Atreides_Tecnico", label="Técnica Atreides", faction="ATREIDES", role="tecnico", x=-535, z=-300, fx=0, fz=1, suit=atreides, accent=atreidesAccent},
	{id="NPC_Atreides_Civil", label="Civil de Arrakeen", faction="ATREIDES", role="civil", x=-490, z=-295, fx=-1, fz=0, suit=Color3.fromRGB(150,132,105), accent=atreides, cape=true},
	{id="NPC_Harkonnen_Guardia", label="Guardia Harkonnen", faction="HARKONNEN", role="guardia", x=505, z=-255, fx=-1, fz=0, suit=harkonnen, accent=harkonnenAccent, helmet=true},
	{id="NPC_Harkonnen_Operario", label="Operario de Carthag", faction="HARKONNEN", role="operario", x=540, z=-305, fx=0, fz=1, suit=harkonnen, accent=harkonnenAccent},
	{id="NPC_Harkonnen_Oficial", label="Oficial Harkonnen", faction="HARKONNEN", role="oficial", x=492, z=-292, fx=1, fz=0, suit=harkonnen, accent=Color3.fromRGB(15,15,18), cape=true, blade=true},
	{id="NPC_Fremen_Guardia", label="Guardia Fremen", faction="FREMEN", role="guardia", x=18, z=425, fx=0, fz=-1, suit=fremen, accent=fremenAccent, hood=true, hooks=true},
	{id="NPC_Fremen_Cisterna", label="Guardiana del agua", faction="FREMEN", role="cisterna", x=-22, z=438, fx=1, fz=0, suit=fremen, accent=fremenAccent, hood=true},
	{id="NPC_Fremen_Explorador", label="Explorador Fremen", faction="FREMEN", role="explorador", x=34, z=462, fx=-1, fz=-1, suit=fremen, accent=fremenAccent, hood=true, cape=true},
	{id="NPC_Fremen_Civil", label="Civil del sietch", faction="FREMEN", role="civil", x=-34, z=468, fx=1, fz=-1, suit=Color3.fromRGB(158,124,88), accent=fremenAccent, hood=true},
	{id="ICON_PAUL_ATREIDES", label="Paul Atreides", faction="ATREIDES", role="iconico", x=-455, z=-240, fx=1, fz=1, suit=Color3.fromRGB(52,58,60), accent=atreides, cape=true, blade=true, skin=Color3.fromRGB(226,184,145)},
	{id="ICON_FEYD_RAUTHA", label="Feyd-Rautha", faction="HARKONNEN", role="iconico", x=462, z=-238, fx=-1, fz=1, suit=Color3.fromRGB(12,12,15), accent=harkonnenAccent, cape=true, blade=true, skin=Color3.fromRGB(232,220,205)},
	{id="ICON_STILGAR", label="Stilgar", faction="FREMEN", role="iconico", x=0, z=408, fx=0, fz=-1, suit=fremen, accent=fremenAccent, hood=true, hooks=true, skin=Color3.fromRGB(160,112,78)},
}
for i, def in ipairs(people) do makeNPC(def, i) end

-- 4) Props de base: cajas de especia, barriles de agua y lámparas cálidas
local function propSet(cx, cz, tint)
	for i = 1, 6 do
		local x, z = cx + (i % 3) * 7 - 7, cz + math.floor(i / 3) * 8
		local y = groundY(x, z)
		part(propFolder, "SpiceCrate", Vector3.new(3, 3, 3), CFrame.new(x, y + 1.5, z), tint, Enum.Material.Wood)
	end
	for i = 1, 4 do
		local x, z = cx - 18 + i * 5, cz + 20
		local y = groundY(x, z)
		local barrel = part(propFolder, "WaterBarrel", Vector3.new(2.4, 3.6, 2.4), CFrame.new(x, y + 1.8, z), Color3.fromRGB(70, 95, 100), Enum.Material.Metal)
		barrel.Shape = Enum.PartType.Cylinder
	end
	for i = 1, 4 do
		local x, z = cx + (i % 2 == 0 and 24 or -24), cz + (i > 2 and 24 or -24)
		local y = groundY(x, z)
		part(propFolder, "LampPost", Vector3.new(0.5, 9, 0.5), CFrame.new(x, y + 4.5, z), Color3.fromRGB(45,42,40), Enum.Material.Metal)
		local bulb = part(propFolder, "LampBulb", Vector3.new(1.2, 1.2, 1.2), CFrame.new(x, y + 9.4, z), Color3.fromRGB(255, 205, 130), Enum.Material.Neon)
		bulb.Shape = Enum.PartType.Ball
		local light = Instance.new("PointLight")
		light.Color = Color3.fromRGB(255, 190, 110); light.Brightness = 1.6; light.Range = 34; light.Parent = bulb
	end
end
propSet(-520, -280, atreides)
propSet(520, -280, harkonnenAccent)
propSet(0, 450, fremen)

print(string.format("Arrakis limpio y poblado: %d provisionales retirados, %d personajes (10 NPC + Paul, Feyd-Rautha y Stilgar), bordes y props creados. Guarda con Ctrl+S.", removed, #people))
