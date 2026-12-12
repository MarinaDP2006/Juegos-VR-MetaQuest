-- Construye la sala principal de la TVA: estética retro-futurista (madera, latón,
-- luz cálida), pedestales de héroes, mesas con objetos agarrables y el portal.
-- Los muebles detallados de la Tienda de creadores se colocan después en Studio.
local Lighting = game:GetService("Lighting")
local CollectionService = game:GetService("CollectionService")
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Marvel"):WaitForChild("Config"))

local TVAWorld = {}

local WOOD = Color3.fromRGB(92, 60, 38)
local WALL = Color3.fromRGB(198, 150, 104)
local FLOOR = Color3.fromRGB(122, 96, 70)
local BRASS = Color3.fromRGB(196, 150, 70)
local WARM = Color3.fromRGB(255, 190, 120)

local function part(props: { [string]: any }): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.CastShadow = false
	for k, v in props do
		(p :: any)[k] = v
	end
	return p
end

local function label(parent: BasePart, face: Enum.NormalId, text: string, color: Color3)
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	gui.LightInfluence = 0
	gui.PixelsPerStud = 80
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.Text = text
	t.TextScaled = true
	t.Font = Enum.Font.GothamBold
	t.TextColor3 = color
	t.Parent = gui
	gui.Parent = parent
end

local function setupLighting()
	Lighting.ClockTime = 0
	Lighting.Brightness = 2
	Lighting.Ambient = Color3.fromRGB(125, 105, 90)
	Lighting.OutdoorAmbient = Color3.fromRGB(115, 100, 85)
	Lighting.EnvironmentDiffuseScale = 0.4
	Lighting.EnvironmentSpecularScale = 0.6
	Lighting.GlobalShadows = true

	if Lighting:FindFirstChildOfClass("ColorCorrectionEffect") then
		return -- ya configurada (lugar guardado)
	end
	local cc = Instance.new("ColorCorrectionEffect")
	cc.TintColor = Color3.fromRGB(255, 246, 234)
	cc.Contrast = 0.08
	cc.Saturation = -0.08
	cc.Parent = Lighting
	local bloom = Instance.new("BloomEffect")
	bloom.Intensity = 0.6
	bloom.Size = 30
	bloom.Threshold = 1.4
	bloom.Parent = Lighting
end

local function buildHall(root: Folder)
	local W, L, H = 90, 120, 34
	part({ Name = "Suelo", Size = Vector3.new(W, 1, L), Position = Vector3.new(0, -0.5, 0), Color = FLOOR, Material = Enum.Material.Marble, Parent = root })
	part({ Name = "Alfombra", Size = Vector3.new(14, 0.05, L - 20), Position = Vector3.new(0, 0.03, 0), Color = Color3.fromRGB(120, 50, 30), Material = Enum.Material.Fabric, Parent = root })
	part({ Name = "Techo", Size = Vector3.new(W, 1, L), Position = Vector3.new(0, H + 0.5, 0), Color = WOOD, Material = Enum.Material.Wood, Parent = root })
	for _, s in { -1, 1 } do
		part({ Name = "Pared", Size = Vector3.new(W, H, 1), Position = Vector3.new(0, H / 2, s * L / 2), Color = WALL, Material = Enum.Material.Concrete, Parent = root })
		-- Paredes laterales con dos puertas (z = ±36) hacia las salas anexas
		local DOOR_W, DOOR_H = 12, 14
		local cuts = { { -L / 2, -36 - DOOR_W / 2 }, { -36 + DOOR_W / 2, 36 - DOOR_W / 2 }, { 36 + DOOR_W / 2, L / 2 } }
		for _, c in cuts do
			local len, mid = c[2] - c[1], (c[1] + c[2]) / 2
			part({ Name = "Pared", Size = Vector3.new(1, H, len), Position = Vector3.new(s * W / 2, H / 2, mid), Color = WALL, Material = Enum.Material.Concrete, Parent = root })
			part({ Name = "Zocalo", Size = Vector3.new(0.6, 5, len), Position = Vector3.new(s * (W / 2 - 0.8), 2.5, mid), Color = WOOD, Material = Enum.Material.WoodPlanks, Parent = root })
		end
		for _, z in { -36, 36 } do
			part({ Name = "Dintel", Size = Vector3.new(1, H - DOOR_H, DOOR_W), Position = Vector3.new(s * W / 2, DOOR_H + (H - DOOR_H) / 2, z), Color = WALL, Material = Enum.Material.Concrete, Parent = root })
			part({ Name = "Marco", Size = Vector3.new(1.6, 1, DOOR_W + 1.6), Position = Vector3.new(s * W / 2, DOOR_H + 0.5, z), Color = BRASS, Material = Enum.Material.Metal, Parent = root })
		end
		-- Columnas de latón
		for z = -L / 2 + 15, L / 2 - 15, 18 do
			part({ Name = "Columna", Shape = Enum.PartType.Cylinder, Size = Vector3.new(H, 3, 3), CFrame = CFrame.new(s * (W / 2 - 3), H / 2, z) * CFrame.Angles(0, 0, math.rad(90)), Color = BRASS, Material = Enum.Material.Metal, Reflectance = 0.1, Parent = root })
		end
	end
	-- Tiras de luz cálida en el techo (pocas luces reales: rendimiento en Quest)
	for i, z in { -40, -10, 20, 45 } do
		local strip = part({ Name = "LuzTecho", Size = Vector3.new(30, 0.4, 2), Position = Vector3.new(0, H - 0.3, z), Color = WARM, Material = Enum.Material.Neon, Parent = root })
		local light = Instance.new("SurfaceLight")
		light.Face = Enum.NormalId.Bottom
		light.Range = 60
		light.Angle = 150
		light.Brightness = 3
		light.Color = WARM
		light.Shadows = i % 2 == 0
		light.Parent = strip
	end
	-- Relojes en la pared del fondo (motivo de la TVA)
	for _, x in { -25, 25 } do
		local clock = part({ Name = "Reloj", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.6, 10, 10), CFrame = CFrame.new(x, 22, L / 2 - 0.8) * CFrame.Angles(0, math.rad(90), 0), Color = Color3.fromRGB(240, 225, 190), Material = Enum.Material.SmoothPlastic, Parent = root })
		local hand = part({ Name = "Aguja", Size = Vector3.new(0.3, 4, 0.2), CFrame = clock.CFrame * CFrame.new(-0.4, 0, 0) * CFrame.Angles(0, math.rad(90), 0) * CFrame.new(0, 1.8, 0), Color = Color3.fromRGB(30, 25, 20), Parent = root })
		hand:SetAttribute("Spin", true)
	end
end

local function buildPortal(root: Folder)
	-- "Acceso al Árbol": aro de neón al fondo de la sala. Más adelante: TeleportService.
	local center = CFrame.new(0, 11, -52)
	local radius, segments = 9, 32
	for i = 1, segments do
		local a = (i / segments) * math.pi * 2
		part({
			Name = "Aro",
			Size = Vector3.new(1.2, 1.2, 2 * math.pi * radius / segments + 0.1),
			CFrame = center * CFrame.Angles(0, 0, a) * CFrame.new(radius, 0, 0) * CFrame.Angles(math.rad(90), 0, 0),
			Color = Color3.fromRGB(255, 140, 40),
			Material = Enum.Material.Neon,
			CanCollide = false,
			Parent = root,
		})
	end
	local core = part({ Name = "PortalNucleo", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.2, radius * 2 - 1, radius * 2 - 1), CFrame = center * CFrame.Angles(0, math.rad(90), 0), Color = Color3.fromRGB(255, 170, 80), Material = Enum.Material.ForceField, Transparency = 0.2, CanCollide = false, Parent = root })
	core:SetAttribute("PortalTo", "nuevayork")
	CollectionService:AddTag(core, "Portal")
	local light = Instance.new("PointLight")
	light.Range = 30
	light.Brightness = 2
	light.Color = Color3.fromRGB(255, 150, 60)
	light.Parent = core
	label(part({ Name = "CartelPortal", Size = Vector3.new(16, 2.5, 0.3), CFrame = center * CFrame.new(0, radius + 3, 0), Color = WOOD, Material = Enum.Material.Wood, Parent = root }), Enum.NormalId.Back, "PORTAL · NUEVA YORK", WARM)
end

local function buildHeroPedestals(root: Folder)
	local folder = Instance.new("Folder")
	folder.Name = "Pedestales"
	folder.Parent = root
	local count = #Config.Heroes
	for i, hero in Config.Heroes do
		-- Semicírculo delante del portal, mirando al centro de la sala
		local a = math.rad(-70 + 140 * (i - 1) / (count - 1))
		local pos = Vector3.new(math.sin(a) * 24, 0, -30 + math.cos(a) * -6 + 14)
		local cf = CFrame.lookAt(pos, Vector3.new(0, 0, 10))
		part({ Name = "Base_" .. hero.id, Shape = Enum.PartType.Cylinder, Size = Vector3.new(3, 3.2, 3.2), CFrame = cf * CFrame.new(0, 1.5, 0) * CFrame.Angles(0, 0, math.rad(90)), Color = WOOD, Material = Enum.Material.Wood, Parent = folder })
		local plate = part({ Name = "Placa_" .. hero.id, Size = Vector3.new(3, 3.2, 0.2), CFrame = cf * CFrame.new(0, 6.2, 0), Color = Color3.fromRGB(25, 20, 18), Material = Enum.Material.Glass, Transparency = 0.15, Parent = folder })
		label(plate, Enum.NormalId.Front, hero.name .. "\n" .. hero.world, hero.color)
		local button = part({ Name = "Boton_" .. hero.id, Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.4, 1.1, 1.1), CFrame = cf * CFrame.new(0, 3.2, -0.4) * CFrame.Angles(0, 0, math.rad(90)), Color = hero.color, Material = Enum.Material.Neon, Parent = folder })
		button:SetAttribute("HeroId", hero.id)
		CollectionService:AddTag(button, "HeroButton")
	end
end

local function grabbable(p: BasePart)
	p.Anchored = false
	p.CanCollide = true
	p.CustomPhysicalProperties = PhysicalProperties.new(0.4, 0.6, 0.2)
	CollectionService:AddTag(p, "Grabbable")
end

local function buildDesks(root: Folder)
	local folder = Instance.new("Folder")
	folder.Name = "Mesas"
	folder.Parent = root
	for _, x in { -22, 22 } do
		for _, z in { 8, 26 } do
			local top = part({ Name = "Mesa", Size = Vector3.new(8, 0.4, 4), Position = Vector3.new(x, 3.2, z), Color = WOOD, Material = Enum.Material.WoodPlanks, Parent = folder })
			for _, dx in { -3.6, 3.6 } do
				part({ Name = "Pata", Size = Vector3.new(0.4, 3, 3.6), Position = top.Position + Vector3.new(dx, -1.7, 0), Color = WOOD, Material = Enum.Material.Wood, Parent = folder })
			end
			-- Ordenador de tubo (sustituible por un modelo de la Tienda de creadores)
			local screen = part({ Name = "Monitor", Size = Vector3.new(2.2, 1.8, 1.8), Position = top.Position + Vector3.new(-2, 1.1, 0.6), Color = Color3.fromRGB(150, 130, 100), Material = Enum.Material.SmoothPlastic, Parent = folder })
			label(screen, Enum.NormalId.Front, "TVA\nMIRAMAR", Color3.fromRGB(255, 170, 60))
			-- Objetos agarrables: expediente, taza y cubo de registro
			local file = part({ Name = "Expediente", Size = Vector3.new(0.9, 0.12, 1.2), Position = top.Position + Vector3.new(1, 0.3, 0), Color = Color3.fromRGB(210, 180, 120), Material = Enum.Material.Fabric, Parent = folder })
			grabbable(file)
			local mug = part({ Name = "Taza", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.5, 0.45, 0.45), CFrame = CFrame.new(top.Position + Vector3.new(2.2, 0.45, -0.6)) * CFrame.Angles(0, 0, math.rad(90)), Color = Color3.fromRGB(230, 220, 200), Material = Enum.Material.SmoothPlastic, Parent = folder })
			grabbable(mug)
			local cube = part({ Name = "CuboRegistro", Size = Vector3.new(0.45, 0.45, 0.45), Position = top.Position + Vector3.new(0, 0.5, -1.2), Color = Color3.fromRGB(255, 140, 40), Material = Enum.Material.Neon, Parent = folder })
			grabbable(cube)
		end
	end
	-- Porra de reinicio: objeto largo para probar agarre con dos manos más adelante
	local baton = part({ Name = "PorraReinicio", Shape = Enum.PartType.Cylinder, Size = Vector3.new(2.4, 0.18, 0.18), Position = Vector3.new(0, 3.6, 18), Color = Color3.fromRGB(60, 50, 45), Material = Enum.Material.Metal, Parent = folder })
	local tip = part({ Name = "PuntaPorra", Size = Vector3.new(0.3, 0.22, 0.22), CFrame = baton.CFrame * CFrame.new(1.25, 0, 0), Color = Color3.fromRGB(255, 140, 40), Material = Enum.Material.Neon, CanCollide = false, Parent = folder })
	tip.Anchored = false
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = baton
	weld.Part1 = tip
	weld.Parent = baton
	grabbable(baton)
	local stand = part({ Name = "Soporte", Size = Vector3.new(3, 3.2, 1.2), Position = Vector3.new(0, 1.6, 18), Color = WOOD, Material = Enum.Material.Wood, Parent = folder })
	label(stand, Enum.NormalId.Back, "Cógeme", WARM)
end

local function spinClocks(root: Folder)
	task.spawn(function()
		local hands = {}
		for _, d in root:GetDescendants() do
			if d:IsA("BasePart") and d:GetAttribute("Spin") then
				table.insert(hands, { part = d, pivot = d.CFrame * CFrame.new(0, -1.8, 0) })
			end
		end
		while root.Parent do
			local a = (os.clock() * 0.6) % (math.pi * 2)
			for _, h in hands do
				h.part.CFrame = h.pivot * CFrame.Angles(0, 0, -a) * CFrame.new(0, 1.8, 0)
			end
			task.wait(0.1)
		end
	end)
end

function TVAWorld.build()
	setupLighting()
	local old = workspace:FindFirstChild("Baseplate")
	if old then
		old:Destroy()
	end
	-- Si la sala ya está guardada en el lugar (decorada a mano en Studio con
	-- modelos de la Tienda de creadores), se respeta y no se reconstruye.
	local existing = workspace:FindFirstChild("TVA")
	if existing then
		spinClocks(existing :: Folder)
		return
	end
	local folder = Instance.new("Folder")
	folder.Name = "TVA"
	folder.Parent = workspace

	buildHall(folder)
	buildPortal(folder)
	buildHeroPedestals(folder)
	buildDesks(folder)
	require(script.Parent.TVARooms).build(folder)
	spinClocks(folder)

	local spawn = workspace:FindFirstChildOfClass("SpawnLocation") or Instance.new("SpawnLocation")
	spawn.Anchored = true
	spawn.Size = Vector3.new(6, 0.2, 6)
	spawn.CFrame = CFrame.new(0, 0.1, 30) * CFrame.Angles(0, math.rad(0), 0)
	spawn.Material = Enum.Material.Metal
	spawn.Color = BRASS
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.Parent = workspace
end

return TVAWorld
