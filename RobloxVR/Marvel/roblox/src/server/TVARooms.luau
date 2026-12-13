-- Salas anexas de la TVA: sala de control, cafetería, archivos y oficinas.
-- Se entra por las puertas laterales de la sala principal (z = ±36).
local CollectionService = game:GetService("CollectionService")

local TVARooms = {}

local WOOD = Color3.fromRGB(92, 60, 38)
local DARKWOOD = Color3.fromRGB(64, 42, 28)
local WALL = Color3.fromRGB(198, 150, 104)
local FLOOR = Color3.fromRGB(110, 86, 62)
local BRASS = Color3.fromRGB(196, 150, 70)
local WARM = Color3.fromRGB(255, 190, 120)
local CRT = Color3.fromRGB(160, 140, 110)
local ORANGE = Color3.fromRGB(255, 150, 50)

local HALL_X = 45 -- media anchura de la sala principal
local DEPTH, H = 56, 22

local rng = Random.new(1955)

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

local function label(parent: BasePart, face: Enum.NormalId, text: string, color: Color3, font: Enum.Font?, bg: Color3?)
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	gui.LightInfluence = 0
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 60
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = bg and 0 or 1
	t.BackgroundColor3 = bg or Color3.new()
	t.Text = text
	t.TextScaled = true
	t.Font = font or Enum.Font.GothamBold
	t.TextColor3 = color
	t.Parent = gui
	gui.Parent = parent
end

local function grabbable(p: BasePart)
	p.Anchored = false
	p.CustomPhysicalProperties = PhysicalProperties.new(0.4, 0.6, 0.2)
	CollectionService:AddTag(p, "Grabbable")
end

-- Sala rectangular pegada a la pared de la sala principal (side = 1 este, -1 oeste)
local function room(parent: Instance, name: string, side: number, z0: number, z1: number, doorZ: number): (Folder, (x: number, y: number, z: number) -> Vector3)
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = parent
	local zc, zl = (z0 + z1) / 2, z1 - z0
	local xc = side * (HALL_X + DEPTH / 2)
	part({ Name = "Suelo", Size = Vector3.new(DEPTH, 1, zl), Position = Vector3.new(xc, -0.5, zc), Color = FLOOR, Material = Enum.Material.WoodPlanks, Parent = f })
	part({ Name = "Techo", Size = Vector3.new(DEPTH, 1, zl), Position = Vector3.new(xc, H + 0.5, zc), Color = WOOD, Material = Enum.Material.Wood, Parent = f })
	part({ Name = "ParedFondo", Size = Vector3.new(1, H, zl), Position = Vector3.new(side * (HALL_X + DEPTH), H / 2, zc), Color = WALL, Material = Enum.Material.Concrete, Parent = f })
	for _, z in { z0, z1 } do
		part({ Name = "ParedLado", Size = Vector3.new(DEPTH, H, 1), Position = Vector3.new(xc, H / 2, z), Color = WALL, Material = Enum.Material.Concrete, Parent = f })
	end
	part({ Name = "Zocalo", Size = Vector3.new(0.6, 4, zl), Position = Vector3.new(side * (HALL_X + DEPTH - 0.8), 2, zc), Color = DARKWOOD, Material = Enum.Material.WoodPlanks, Parent = f })
	for _, z in { zc - zl / 4, zc + zl / 4 } do
		local strip = part({ Name = "LuzTecho", Size = Vector3.new(DEPTH - 12, 0.4, 1.6), Position = Vector3.new(xc, H - 0.3, z), Color = WARM, Material = Enum.Material.Neon, Parent = f })
		local light = Instance.new("SurfaceLight")
		light.Face = Enum.NormalId.Bottom
		light.Range = 30
		light.Angle = 150
		light.Brightness = 2.5
		light.Color = WARM
		light.Parent = strip
	end
	-- Cartel sobre la puerta, visible desde la sala principal
	local sign = part({ Name = "Cartel", Size = Vector3.new(0.3, 2.2, 11), Position = Vector3.new(side * (HALL_X - 0.8), 16.6, doorZ), Color = DARKWOOD, Material = Enum.Material.Wood, Parent = parent })
	label(sign, side > 0 and Enum.NormalId.Left or Enum.NormalId.Right, string.upper(name), WARM)
	-- Convierte coordenadas locales (x hacia dentro de la sala) a mundo
	local function at(x: number, y: number, z: number): Vector3
		return Vector3.new(side * (HALL_X + x), y, zc + z)
	end
	return f, at
end

local function crt(parent: Instance, cf: CFrame, text: string)
	local box = part({ Name = "Monitor", Size = Vector3.new(2, 1.7, 1.8), CFrame = cf, Color = CRT, Material = Enum.Material.SmoothPlastic, Parent = parent })
	local screen = part({ Name = "Pantalla", Size = Vector3.new(1.6, 1.25, 0.05), CFrame = cf * CFrame.new(0, 0.05, -0.92), Color = Color3.fromRGB(20, 14, 8), Material = Enum.Material.Glass, Parent = parent })
	label(screen, Enum.NormalId.Front, text, ORANGE, Enum.Font.Code)
	part({ Name = "Teclado", Size = Vector3.new(1.8, 0.15, 0.7), CFrame = cf * CFrame.new(0, -0.8, -1.4), Color = Color3.fromRGB(190, 175, 150), Material = Enum.Material.SmoothPlastic, Parent = parent })
	return box
end

local function chair(parent: Instance, cf: CFrame)
	part({ Name = "Asiento", Size = Vector3.new(1.8, 0.3, 1.8), CFrame = cf * CFrame.new(0, 1.9, 0), Color = Color3.fromRGB(120, 60, 40), Material = Enum.Material.Leather, Parent = parent })
	part({ Name = "Respaldo", Size = Vector3.new(1.8, 2, 0.3), CFrame = cf * CFrame.new(0, 3, 0.8), Color = Color3.fromRGB(120, 60, 40), Material = Enum.Material.Leather, Parent = parent })
	part({ Name = "Pie", Shape = Enum.PartType.Cylinder, Size = Vector3.new(1.8, 0.3, 0.3), CFrame = cf * CFrame.new(0, 0.9, 0) * CFrame.Angles(0, 0, math.rad(90)), Color = Color3.fromRGB(40, 40, 40), Material = Enum.Material.Metal, Parent = parent })
end

local function desk(parent: Instance, cf: CFrame, w: number)
	part({ Name = "Mesa", Size = Vector3.new(w, 0.3, 3.2), CFrame = cf * CFrame.new(0, 3.1, 0), Color = WOOD, Material = Enum.Material.WoodPlanks, Parent = parent })
	part({ Name = "Cajonera", Size = Vector3.new(1.6, 2.9, 3), CFrame = cf * CFrame.new(w / 2 - 0.9, 1.5, 0), Color = DARKWOOD, Material = Enum.Material.Wood, Parent = parent })
	part({ Name = "Pata", Size = Vector3.new(0.3, 2.9, 3), CFrame = cf * CFrame.new(-w / 2 + 0.2, 1.5, 0), Color = DARKWOOD, Material = Enum.Material.Wood, Parent = parent })
end

local STATUS = { "SECTOR 3\nESTABLE", "SECTOR 7\nESTABLE", "RAMA 12\nDETECTADA", "NEXO\nNIVEL 2", "SECTOR 9\nESTABLE", "PODA\nPROGRAMADA", "VARIANTE\nEN SEGUIMIENTO", "SECTOR 1\nESTABLE" }

local function controlRoom(parent: Instance)
	local f, at = room(parent, "Sala de control", 1, -60, -12, -36)
	-- Gran pantalla de la línea temporal en la pared del fondo
	local screen = part({ Name = "PantallaLinea", Size = Vector3.new(0.4, 12, 36), Position = at(DEPTH - 0.8, 11, 0), Color = Color3.fromRGB(14, 10, 6), Material = Enum.Material.Glass, Parent = f })
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Left
	gui.LightInfluence = 0
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 30
	gui.Parent = screen
	local title = Instance.new("TextLabel")
	title.Size = UDim2.fromScale(1, 0.15)
	title.BackgroundTransparency = 1
	title.Text = "LÍNEA TEMPORAL"
	title.Font = Enum.Font.Code
	title.TextScaled = true
	title.TextColor3 = ORANGE
	title.Parent = gui
	local main = Instance.new("Frame")
	main.Size = UDim2.new(0.9, 0, 0, 6)
	main.Position = UDim2.fromScale(0.05, 0.55)
	main.BackgroundColor3 = ORANGE
	main.BorderSizePixel = 0
	main.Parent = gui
	for i = 1, 5 do
		local branch = Instance.new("Frame")
		branch.Size = UDim2.new(0, 3, rng:NextNumber(0.1, 0.3), 0)
		branch.Position = UDim2.fromScale(0.1 + i * 0.15, rng:NextNumber() < 0.5 and 0.3 or 0.57)
		branch.BackgroundColor3 = i == 3 and Color3.fromRGB(255, 60, 40) or Color3.fromRGB(255, 200, 120)
		branch.BorderSizePixel = 0
		branch.Parent = gui
	end
	-- Tres filas de puestos con monitores mirando a la pantalla
	local n = 0
	for row = 0, 2 do
		for col = -2, 2 do
			n += 1
			local base = CFrame.lookAt(at(14 + row * 11, 0, col * 8), at(DEPTH, 0, col * 8))
			desk(f, base, 6)
			crt(f, base * CFrame.new(-1, 4.15, -0.2) * CFrame.Angles(0, math.pi, 0), STATUS[(n % #STATUS) + 1])
			chair(f, base * CFrame.new(-1, 0, 2.6))
		end
	end
	-- Reloj de pared
	part({ Name = "Reloj", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.4, 5, 5), CFrame = CFrame.new(at(26, 16, 23.2)) * CFrame.Angles(0, math.rad(90), 0), Color = Color3.fromRGB(240, 225, 190), Material = Enum.Material.SmoothPlastic, Parent = f })
	return f
end

local function cafeteria(parent: Instance)
	local f, at = room(parent, "Cafetería", 1, 12, 60, 36)
	-- Mostrador con cafetera y vitrina
	local counterCF = CFrame.lookAt(at(DEPTH - 6, 0, 0), at(0, 0, 0))
	part({ Name = "Mostrador", Size = Vector3.new(28, 3.6, 3), CFrame = counterCF * CFrame.new(0, 1.8, 0), Color = DARKWOOD, Material = Enum.Material.Wood, Parent = f })
	part({ Name = "Encimera", Size = Vector3.new(28.4, 0.3, 3.4), CFrame = counterCF * CFrame.new(0, 3.75, 0), Color = Color3.fromRGB(200, 190, 170), Material = Enum.Material.Marble, Parent = f })
	part({ Name = "Cafetera", Size = Vector3.new(3, 3, 2), CFrame = counterCF * CFrame.new(-8, 5.4, 0.3), Color = Color3.fromRGB(170, 170, 175), Material = Enum.Material.Metal, Reflectance = 0.2, Parent = f })
	part({ Name = "Vitrina", Size = Vector3.new(8, 2.4, 2.6), CFrame = counterCF * CFrame.new(5, 5.1, 0), Color = Color3.fromRGB(200, 230, 240), Material = Enum.Material.Glass, Transparency = 0.5, Parent = f })
	for i = -3, 3 do
		local donut = part({ Name = "Rosquilla", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.35, 0.9, 0.9), CFrame = counterCF * CFrame.new(5 + i, 4.2, 0) * CFrame.Angles(0, 0, math.rad(90)), Color = Color3.fromRGB(200, 140, 80), Material = Enum.Material.SmoothPlastic, Parent = f })
		grabbable(donut)
	end
	-- Máquina expendedora
	local vend = part({ Name = "Expendedora", Size = Vector3.new(4, 8, 3), Position = at(DEPTH - 3, 4, 20), Color = Color3.fromRGB(150, 40, 30), Material = Enum.Material.Metal, Parent = f })
	label(part({ Name = "PanelExpendedora", Size = Vector3.new(0.1, 5, 2.6), Position = at(DEPTH - 4.6, 4.6, 20), Color = Color3.fromRGB(255, 220, 180), Material = Enum.Material.Neon, Parent = f }), Enum.NormalId.Left, "REFRESCOS\nTVA", Color3.fromRGB(120, 30, 20))
	vend.Name = "Expendedora"
	-- Mesas redondas con sillas y tazas
	for _, x in { 12, 24, 36 } do
		for _, z in { -12, 10 } do
			local c = at(x, 0, z)
			part({ Name = "Mesa", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.3, 5, 5), CFrame = CFrame.new(c + Vector3.new(0, 3.2, 0)) * CFrame.Angles(0, 0, math.rad(90)), Color = WOOD, Material = Enum.Material.WoodPlanks, Parent = f })
			part({ Name = "Pie", Shape = Enum.PartType.Cylinder, Size = Vector3.new(3, 0.5, 0.5), CFrame = CFrame.new(c + Vector3.new(0, 1.5, 0)) * CFrame.Angles(0, 0, math.rad(90)), Color = Color3.fromRGB(40, 40, 40), Material = Enum.Material.Metal, Parent = f })
			for k = 0, 3 do
				local a = k * math.pi / 2
				chair(f, CFrame.lookAt(c + Vector3.new(math.cos(a) * 3.6, 0, math.sin(a) * 3.6), c))
			end
			local mug = part({ Name = "Taza", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.5, 0.45, 0.45), CFrame = CFrame.new(c + Vector3.new(0.8, 3.65, 0.4)) * CFrame.Angles(0, 0, math.rad(90)), Color = Color3.fromRGB(235, 225, 205), Material = Enum.Material.SmoothPlastic, Parent = f })
			grabbable(mug)
		end
	end
	return f
end

local function archives(parent: Instance)
	local f, at = room(parent, "Archivos", -1, -60, -12, -36)
	-- Filas de estanterías altas llenas de cajas de expedientes
	for row = 0, 5 do
		local x = 10 + row * 7.5
		for _, z in { -12, 11 } do
			local c = at(x, 0, z)
			part({ Name = "Estanteria", Size = Vector3.new(2.6, 16, 18), Position = c + Vector3.new(0, 8, 0), Color = DARKWOOD, Material = Enum.Material.Wood, Transparency = 0, Parent = f })
			for shelf = 0, 4 do
				for b = -3, 3 do
					if rng:NextNumber() < 0.8 then
						part({ Name = "Caja", Size = Vector3.new(2.8, 2, 2.2), Position = c + Vector3.new(0, 1.6 + shelf * 3.2, b * 2.5), Color = Color3.fromRGB(196 + rng:NextInteger(-15, 15), 170 + rng:NextInteger(-15, 15), 120), Material = Enum.Material.Cardboard, Parent = f })
					end
				end
			end
		end
	end
	-- Mesa de consulta con expedientes que se pueden coger
	local base = CFrame.lookAt(at(DEPTH - 6, 0, 0), at(0, 0, 0))
	desk(f, base, 8)
	for i = -2, 2 do
		local file = part({ Name = "Expediente", Size = Vector3.new(0.9, 0.12, 1.2), CFrame = base * CFrame.new(i * 1.3, 3.35, 0) * CFrame.Angles(0, rng:NextNumber(-0.3, 0.3), 0), Color = Color3.fromRGB(210, 180, 120), Material = Enum.Material.Fabric, Parent = f })
		grabbable(file)
	end
	return f
end

local function offices(parent: Instance)
	local f, at = room(parent, "Oficinas", -1, 12, 60, 36)
	-- Cubículos 2 x 4 con mampara, mesa, monitor, silla y planta
	for gx = 0, 3 do
		for gz = 0, 1 do
			local c = at(10 + gx * 10, 0, -14 + gz * 18)
			local cf = CFrame.lookAt(c, c + Vector3.new(0, 0, -1))
			part({ Name = "Mampara", Size = Vector3.new(9, 5.5, 0.4), CFrame = cf * CFrame.new(0, 2.75, -3.2), Color = Color3.fromRGB(150, 120, 90), Material = Enum.Material.Fabric, Parent = f })
			part({ Name = "Mampara", Size = Vector3.new(0.4, 5.5, 6.4), CFrame = cf * CFrame.new(-4.5, 2.75, 0), Color = Color3.fromRGB(150, 120, 90), Material = Enum.Material.Fabric, Parent = f })
			desk(f, cf * CFrame.new(0, 0, -1.4), 6)
			crt(f, cf * CFrame.new(-0.8, 4.15, -1.8) * CFrame.Angles(0, math.pi, 0), STATUS[rng:NextInteger(1, #STATUS)])
			chair(f, cf * CFrame.new(-0.8, 0, 1.4))
			if rng:NextNumber() < 0.5 then
				part({ Name = "Maceta", Shape = Enum.PartType.Cylinder, Size = Vector3.new(1.2, 1, 1), CFrame = cf * CFrame.new(2.2, 3.85, -2.2) * CFrame.Angles(0, 0, math.rad(90)), Color = Color3.fromRGB(150, 80, 50), Material = Enum.Material.Slate, Parent = f })
				part({ Name = "Planta", Shape = Enum.PartType.Ball, Size = Vector3.new(1.4, 1.4, 1.4), CFrame = cf * CFrame.new(2.2, 4.9, -2.2), Color = Color3.fromRGB(70, 110, 50), Material = Enum.Material.LeafyGrass, Parent = f })
			end
		end
	end
	-- Despacho acristalado del fondo
	local glassX = DEPTH - 12
	-- La cristalera se parte en dos para dejar pasar
	for _, s in { -1, 1 } do
		part({ Name = "Cristalera", Size = Vector3.new(0.3, 12, 20), Position = at(glassX, 6, s * 13), Color = Color3.fromRGB(200, 220, 225), Material = Enum.Material.Glass, Transparency = 0.6, Parent = f })
	end
	desk(f, CFrame.lookAt(at(DEPTH - 5, 0, 0), at(0, 0, 0)), 9)
	return f
end

function TVARooms.build(parent: Instance)
	local f = Instance.new("Folder")
	f.Name = "Salas"
	f.Parent = parent
	controlRoom(f)
	cafeteria(f)
	archives(f)
	offices(f)
end

return TVARooms
