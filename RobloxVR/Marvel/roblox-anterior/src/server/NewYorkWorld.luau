-- Zona de Nueva York (Tierra): cuadrícula de manzanas con calles, pasos de
-- cebra, aceras, edificios de ladrillo y de oficinas con ventanas, depósitos de
-- agua en las azoteas, farolas, semáforos, árboles, taxis y un parque.
-- Todo con materiales realistas; los modelos de la Tienda de creadores se
-- añaden encima en Studio.
local Lighting = game:GetService("Lighting")

local NewYorkWorld = {}

NewYorkWorld.ORIGIN = Vector3.new(1000, 0, 0)
NewYorkWorld.SPAWN = CFrame.new(1000 + 15.5, 3.5, 0 + 15.5) * CFrame.Angles(0, math.rad(135), 0)

local BLOCK, ROAD, SIDEWALK, GRID = 80, 24, 7, 4
local CURB = 0.6

local rng = Random.new(1962) -- semilla fija: la ciudad sale siempre igual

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

local function model(name: string, parent: Instance): Model
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = parent
	return m
end

local BRICKS = {
	Color3.fromRGB(140, 72, 52),
	Color3.fromRGB(122, 64, 48),
	Color3.fromRGB(160, 98, 70),
	Color3.fromRGB(110, 80, 66),
	Color3.fromRGB(176, 150, 120), -- piedra caliza
}
local CONCRETE = { Color3.fromRGB(190, 188, 182), Color3.fromRGB(150, 152, 156), Color3.fromRGB(120, 124, 130) }
local GLASS = { Color3.fromRGB(70, 96, 120), Color3.fromRGB(90, 110, 118), Color3.fromRGB(60, 74, 90) }
local AWNINGS = { Color3.fromRGB(30, 70, 50), Color3.fromRGB(120, 30, 34), Color3.fromRGB(30, 40, 80), Color3.fromRGB(40, 40, 40) }

local function pick<T>(list: { T }): T
	return list[rng:NextInteger(1, #list)]
end

-- Ventanas en cuadrícula: bandas de cristal por planta + pilares que las cortan.
local function windowGrid(m: Model, base: CFrame, w: number, h: number, d: number, floorH: number, startY: number, wallColor: Color3, wallMat: Enum.Material, glassColor: Color3, bay: number)
	local floors = math.floor((h - startY - 1) / floorH)
	for i = 0, floors - 1 do
		local y = startY + i * floorH + floorH * 0.55
		part({ Name = "Ventanas", Size = Vector3.new(w + 0.3, floorH * 0.55, d + 0.3), CFrame = base * CFrame.new(0, y, 0), Color = glassColor, Material = Enum.Material.Glass, Reflectance = 0.25, Transparency = 0, Parent = m })
	end
	local top = startY + floors * floorH
	local pillarH = top - startY
	-- Pilares en las cuatro fachadas
	for _, face in { { axis = "x", len = w, off = d / 2 }, { axis = "z", len = d, off = w / 2 } } do
		local n = math.max(2, math.floor(face.len / bay))
		for k = 0, n do
			local t = -face.len / 2 + k * face.len / n
			for _, s in { -1, 1 } do
				local pos = if face.axis == "x" then Vector3.new(t, startY + pillarH / 2, s * (face.off + 0.25)) else Vector3.new(s * (face.off + 0.25), startY + pillarH / 2, t)
				part({ Name = "Pilar", Size = Vector3.new(1.1, pillarH, 1.1), CFrame = base * CFrame.new(pos), Color = wallColor, Material = wallMat, Parent = m })
			end
		end
	end
end

local function waterTower(m: Model, at: CFrame)
	local wood = Color3.fromRGB(96, 72, 54)
	for _, o in { Vector3.new(-2, 0, -2), Vector3.new(2, 0, -2), Vector3.new(-2, 0, 2), Vector3.new(2, 0, 2) } do
		part({ Name = "PataDeposito", Size = Vector3.new(0.4, 6, 0.4), CFrame = at * CFrame.new(o + Vector3.new(0, 3, 0)), Color = Color3.fromRGB(40, 40, 40), Material = Enum.Material.Metal, Parent = m })
	end
	part({ Name = "Deposito", Shape = Enum.PartType.Cylinder, Size = Vector3.new(7, 6.5, 6.5), CFrame = at * CFrame.new(0, 9.5, 0) * CFrame.Angles(0, 0, math.rad(90)), Color = wood, Material = Enum.Material.WoodPlanks, Parent = m })
	part({ Name = "TechoDeposito", Shape = Enum.PartType.Cylinder, Size = Vector3.new(1.2, 7, 7), CFrame = at * CFrame.new(0, 13.4, 0) * CFrame.Angles(0, 0, math.rad(90)), Color = Color3.fromRGB(60, 60, 62), Material = Enum.Material.CorrodedMetal, Parent = m })
end

-- Edificios realistas de la Tienda de creadores (ServerStorage/ModelosEdificios).
-- Son pesados, así que solo se usan en las manzanas centrales.
local function storeBuilding(parent: Instance, center: Vector3, w: number, d: number, facing: number): boolean
	local folder = game:GetService("ServerStorage"):FindFirstChild("ModelosEdificios")
	local list = folder and folder:GetChildren() or {}
	if #list == 0 then
		return false
	end
	local m = (list[rng:NextInteger(1, #list)] :: Model):Clone()
	local _, size = m:GetBoundingBox()
	local fit = math.min(w, d) / math.max(size.X, size.Z)
	m:ScaleTo(m:GetScale() * fit)
	m:PivotTo(CFrame.new(center) * CFrame.Angles(0, math.rad(facing), 0))
	m.Parent = parent
	return true
end

local function building(parent: Instance, center: Vector3, w: number, d: number, facing: number, featured: boolean?)
	if featured and storeBuilding(parent, center, w, d, facing) then
		return
	end
	local office = rng:NextNumber() < 0.35
	local h = if office then rng:NextInteger(70, 150) else rng:NextInteger(26, 70)
	local m = model(office and "EdificioOficinas" or "EdificioLadrillo", parent)
	local base = CFrame.new(center) * CFrame.Angles(0, math.rad(facing), 0)
	local wallColor = office and pick(CONCRETE) or pick(BRICKS)
	local wallMat = office and Enum.Material.Concrete or Enum.Material.Brick
	local glass = pick(GLASS)
	-- Núcleo (ligeramente más pequeño para que se vean las ventanas)
	part({ Name = "Nucleo", Size = Vector3.new(w - 0.6, h, d - 0.6), CFrame = base * CFrame.new(0, h / 2, 0), Color = Color3.fromRGB(35, 38, 42), Material = Enum.Material.SmoothPlastic, Parent = m })
	-- Bajo comercial: escaparates, toldo y zócalo de piedra
	part({ Name = "Zocalo", Size = Vector3.new(w + 0.4, 1.2, d + 0.4), CFrame = base * CFrame.new(0, 0.6, 0), Color = Color3.fromRGB(80, 78, 76), Material = Enum.Material.Granite, Parent = m })
	part({ Name = "Escaparate", Size = Vector3.new(w + 0.2, 7, d + 0.2), CFrame = base * CFrame.new(0, 4.7, 0), Color = Color3.fromRGB(150, 170, 175), Material = Enum.Material.Glass, Transparency = 0.35, Reflectance = 0.2, Parent = m })
	part({ Name = "Toldo", Size = Vector3.new(w * 0.7, 0.3, 3), CFrame = base * CFrame.new(0, 8.4, -d / 2 - 1.5) * CFrame.Angles(math.rad(-12), 0, 0), Color = pick(AWNINGS), Material = Enum.Material.Fabric, Parent = m })
	part({ Name = "Cornisa1", Size = Vector3.new(w + 0.8, 1, d + 0.8), CFrame = base * CFrame.new(0, 9.2, 0), Color = wallColor, Material = wallMat, Parent = m })
	windowGrid(m, base, w, h, d, office and 4.2 or 4.8, 9.7, wallColor, wallMat, glass, office and 4 or 5)
	-- Cornisa superior y azotea
	part({ Name = "Cornisa2", Size = Vector3.new(w + 1.2, 1.4, d + 1.2), CFrame = base * CFrame.new(0, h + 0.2, 0), Color = office and Color3.fromRGB(90, 92, 96) or Color3.fromRGB(150, 130, 110), Material = Enum.Material.Concrete, Parent = m })
	part({ Name = "Azotea", Size = Vector3.new(w - 1, 0.4, d - 1), CFrame = base * CFrame.new(0, h + 1, 0), Color = Color3.fromRGB(70, 70, 72), Material = Enum.Material.Asphalt, Parent = m })
	if not office and rng:NextNumber() < 0.6 then
		waterTower(m, base * CFrame.new(rng:NextNumber(-w / 5, w / 5), h + 1.2, rng:NextNumber(-d / 5, d / 5)))
	else
		for _ = 1, 3 do
			part({ Name = "Climatizador", Size = Vector3.new(4, 2.5, 3), CFrame = base * CFrame.new(rng:NextNumber(-w / 3, w / 3), h + 2.4, rng:NextNumber(-d / 3, d / 3)), Color = Color3.fromRGB(170, 172, 175), Material = Enum.Material.DiamondPlate, Parent = m })
		end
	end
end

local function tree(parent: Instance, at: Vector3)
	local m = model("Arbol", parent)
	part({ Name = "Alcorque", Size = Vector3.new(3.4, 0.1, 3.4), Position = at + Vector3.new(0, 0.05, 0), Color = Color3.fromRGB(70, 52, 38), Material = Enum.Material.Ground, Parent = m })
	part({ Name = "Tronco", Shape = Enum.PartType.Cylinder, Size = Vector3.new(9, 0.8, 0.8), CFrame = CFrame.new(at + Vector3.new(0, 4.5, 0)) * CFrame.Angles(0, 0, math.rad(90)), Color = Color3.fromRGB(78, 60, 46), Material = Enum.Material.Wood, Parent = m })
	local green = Color3.fromRGB(rng:NextInteger(60, 80), rng:NextInteger(100, 125), rng:NextInteger(50, 64))
	for _, o in { Vector3.new(0, 10, 0), Vector3.new(1.6, 8.6, 0.8), Vector3.new(-1.4, 8.8, -1) } do
		local s = rng:NextNumber(5, 7)
		part({ Name = "Copa", Shape = Enum.PartType.Ball, Size = Vector3.new(s, s, s), Position = at + o, Color = green, Material = Enum.Material.LeafyGrass, Parent = m })
	end
end

local function streetLight(parent: Instance, at: Vector3, towardRoad: Vector3)
	local m = model("Farola", parent)
	local dark = Color3.fromRGB(34, 40, 36)
	part({ Name = "Poste", Shape = Enum.PartType.Cylinder, Size = Vector3.new(14, 0.45, 0.45), CFrame = CFrame.new(at + Vector3.new(0, 7, 0)) * CFrame.Angles(0, 0, math.rad(90)), Color = dark, Material = Enum.Material.Metal, Parent = m })
	part({ Name = "Brazo", Size = Vector3.new(0.3, 0.3, 4), CFrame = CFrame.lookAt(at + Vector3.new(0, 14, 0) + towardRoad * 2, at + Vector3.new(0, 14, 0) + towardRoad * 4), Color = dark, Material = Enum.Material.Metal, Parent = m })
	local lamp = part({ Name = "Lampara", Size = Vector3.new(1.2, 0.5, 2), CFrame = CFrame.lookAt(at + Vector3.new(0, 13.7, 0) + towardRoad * 4, at + Vector3.new(0, 13.7, 0) + towardRoad * 6), Color = Color3.fromRGB(255, 236, 200), Material = Enum.Material.Glass, Parent = m })
	lamp:SetAttribute("Farola", true)
end

local function trafficLight(parent: Instance, at: Vector3, facing: Vector3)
	local m = model("Semaforo", parent)
	part({ Name = "Poste", Shape = Enum.PartType.Cylinder, Size = Vector3.new(10, 0.4, 0.4), CFrame = CFrame.new(at + Vector3.new(0, 5, 0)) * CFrame.Angles(0, 0, math.rad(90)), Color = Color3.fromRGB(150, 150, 150), Material = Enum.Material.Metal, Parent = m })
	local box = CFrame.lookAt(at + Vector3.new(0, 9, 0), at + Vector3.new(0, 9, 0) + facing)
	part({ Name = "Caja", Size = Vector3.new(1, 2.8, 0.8), CFrame = box, Color = Color3.fromRGB(200, 160, 30), Material = Enum.Material.Metal, Parent = m })
	for i, c in { Color3.fromRGB(255, 40, 30), Color3.fromRGB(255, 180, 30), Color3.fromRGB(40, 255, 90) } do
		part({ Name = "Luz", Shape = Enum.PartType.Ball, Size = Vector3.new(0.6, 0.6, 0.6), CFrame = box * CFrame.new(0, 0.85 - (i - 1) * 0.85, -0.38), Color = c, Material = i == 3 and Enum.Material.Neon or Enum.Material.Glass, Parent = m })
	end
end

-- Taxi. drivable = true: piezas sueltas soldadas a un chasis con asiento de
-- conductor (VehicleSeat) para conducirlo; si no, es un modelo anclado.
local function taxi(parent: Instance, cf: CFrame, drivable: boolean?): Model
	local m = model(drivable and "TaxiConducible" or "Taxi", parent)
	local yellow = Color3.fromRGB(240, 190, 20)
	local parts = {}
	local function add(props)
		local p = part(props)
		p.Parent = m
		table.insert(parts, p)
		return p
	end
	local body = add({ Name = "Carroceria", Size = Vector3.new(5.6, 1.8, 13), CFrame = cf * CFrame.new(0, 1.9, 0), Color = yellow, Material = Enum.Material.SmoothPlastic, Reflectance = 0.08 })
	add({ Name = "Cabina", Size = Vector3.new(5, 1.7, 6.5), CFrame = cf * CFrame.new(0, 3.6, 0.6), Color = Color3.fromRGB(40, 50, 60), Material = Enum.Material.Glass, Reflectance = 0.3, Transparency = drivable and 0.5 or 0 })
	add({ Name = "Techo", Size = Vector3.new(5.1, 0.2, 5.8), CFrame = cf * CFrame.new(0, 4.5, 0.6), Color = yellow, Material = Enum.Material.SmoothPlastic })
	add({ Name = "Cartel", Size = Vector3.new(2.2, 0.7, 0.6), CFrame = cf * CFrame.new(0, 4.95, 0.6), Color = Color3.fromRGB(255, 250, 235), Material = Enum.Material.Neon })
	add({ Name = "Raya", Size = Vector3.new(5.7, 0.3, 8), CFrame = cf * CFrame.new(0, 2.1, 0), Color = Color3.fromRGB(20, 20, 20), Material = Enum.Material.SmoothPlastic })
	for _, x in { -2.7, 2.7 } do
		for _, z in { -4.2, 4.2 } do
			add({ Name = "Rueda", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.9, 2.2, 2.2), CFrame = cf * CFrame.new(x, 1.1, z), Color = Color3.fromRGB(25, 25, 25), Material = Enum.Material.Rubber })
		end
	end
	for _, x in { -1.8, 1.8 } do
		add({ Name = "Faro", Size = Vector3.new(1, 0.5, 0.2), CFrame = cf * CFrame.new(x, 2.2, -6.5), Color = Color3.fromRGB(255, 250, 230), Material = Enum.Material.Neon })
	end
	m.PrimaryPart = body
	if drivable then
		-- Interior visible desde el asiento: el techo y el cristal no tapan la vista en VR
		local seat = Instance.new("VehicleSeat")
		seat.Name = "Conductor"
		seat.Size = Vector3.new(2, 0.6, 2)
		seat.CFrame = cf * CFrame.new(-1.2, 2.9, 0.8)
		seat.Color = Color3.fromRGB(30, 30, 30)
		seat.Material = Enum.Material.Leather
		seat.MaxSpeed = 60
		seat.Torque = 0
		seat.HeadsUpDisplay = false
		seat.Parent = m
		table.insert(parts, seat)
		for _, p in parts do
			p.Anchored = false
			if p ~= body then
				p.Massless = true
				p.CanCollide = false
				local w = Instance.new("WeldConstraint")
				w.Part0 = body
				w.Part1 = p
				w.Parent = body
			end
		end
		body.CustomPhysicalProperties = PhysicalProperties.new(1, 0, 0, 100, 1) -- sin rozamiento: lo mueve el motor
		local att = Instance.new("Attachment")
		att.Name = "Motor"
		att.Parent = body
		local lv = Instance.new("LinearVelocity")
		lv.Attachment0 = att
		lv.RelativeTo = Enum.ActuatorRelativeTo.Attachment0
		lv.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
		lv.PrimaryTangentAxis = Vector3.new(1, 0, 0)
		lv.SecondaryTangentAxis = Vector3.new(0, 0, 1)
		lv.PlaneVelocity = Vector2.zero
		lv.MaxForce = 4e5
		lv.Parent = body
		local av = Instance.new("AngularVelocity")
		av.Attachment0 = att
		av.RelativeTo = Enum.ActuatorRelativeTo.World
		av.AngularVelocity = Vector3.zero
		av.MaxTorque = 5e6
		av.Parent = body
		game:GetService("CollectionService"):AddTag(m, "DrivableCar")
	end
	return m
end
NewYorkWorld.taxi = taxi

local function park(parent: Instance, center: Vector3)
	local m = model("Parque", parent)
	local size = BLOCK
	part({ Name = "Cesped", Size = Vector3.new(size - 2, 0.8, size - 2), Position = center + Vector3.new(0, 0.4, 0), Color = Color3.fromRGB(78, 118, 58), Material = Enum.Material.Grass, Parent = m })
	for _, rot in { 0, 90 } do
		part({ Name = "Camino", Size = Vector3.new(6, 0.1, size - 2), CFrame = CFrame.new(center + Vector3.new(0, 0.85, 0)) * CFrame.Angles(0, math.rad(rot), 0), Color = Color3.fromRGB(176, 160, 130), Material = Enum.Material.Pebble, Parent = m })
	end
	-- Fuente central
	part({ Name = "Fuente", Shape = Enum.PartType.Cylinder, Size = Vector3.new(1.6, 16, 16), CFrame = CFrame.new(center + Vector3.new(0, 1.4, 0)) * CFrame.Angles(0, 0, math.rad(90)), Color = Color3.fromRGB(190, 180, 160), Material = Enum.Material.Limestone, Parent = m })
	local water = part({ Name = "Agua", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.2, 14, 14), CFrame = CFrame.new(center + Vector3.new(0, 2.15, 0)) * CFrame.Angles(0, 0, math.rad(90)), Color = Color3.fromRGB(70, 120, 140), Material = Enum.Material.Glass, Transparency = 0.3, Reflectance = 0.3, CanCollide = false, Parent = m })
	local splash = Instance.new("ParticleEmitter")
	splash.Rate = 40
	splash.Lifetime = NumberRange.new(1, 1.6)
	splash.Speed = NumberRange.new(10, 14)
	splash.SpreadAngle = Vector2.new(8, 8)
	splash.Acceleration = Vector3.new(0, -24, 0)
	splash.Size = NumberSequence.new(0.4, 0.1)
	splash.Transparency = NumberSequence.new(0.3, 1)
	splash.Color = ColorSequence.new(Color3.fromRGB(220, 240, 255))
	splash.EmissionDirection = Enum.NormalId.Top
	splash.Parent = water
	part({ Name = "Pedestal", Shape = Enum.PartType.Cylinder, Size = Vector3.new(4, 2, 2), CFrame = CFrame.new(center + Vector3.new(0, 4, 0)) * CFrame.Angles(0, 0, math.rad(90)), Color = Color3.fromRGB(170, 160, 140), Material = Enum.Material.Limestone, Parent = m })
	for _ = 1, 14 do
		local x, z = rng:NextNumber(-34, 34), rng:NextNumber(-34, 34)
		if math.abs(x) > 6 and math.abs(z) > 6 and Vector2.new(x, z).Magnitude > 11 then
			tree(m, center + Vector3.new(x, 0.8, z))
		end
	end
	-- Bancos junto al camino
	for _, z in { -24, -14, 14, 24 } do
		for _, s in { -1, 1 } do
			local cf = CFrame.new(center + Vector3.new(s * 4.6, 0.8, z)) * CFrame.Angles(0, math.rad(s * 90), 0)
			part({ Name = "Asiento", Size = Vector3.new(5, 0.3, 1.4), CFrame = cf * CFrame.new(0, 1.4, 0), Color = Color3.fromRGB(90, 66, 44), Material = Enum.Material.WoodPlanks, Parent = m })
			part({ Name = "Respaldo", Size = Vector3.new(5, 1.4, 0.25), CFrame = cf * CFrame.new(0, 2.3, 0.65), Color = Color3.fromRGB(90, 66, 44), Material = Enum.Material.WoodPlanks, Parent = m })
			part({ Name = "PatasBanco", Size = Vector3.new(4.6, 1.3, 1.2), CFrame = cf * CFrame.new(0, 0.65, 0), Color = Color3.fromRGB(30, 34, 30), Material = Enum.Material.Metal, Transparency = 0.2, Parent = m })
		end
	end
end

local function setupDaylight()
	Lighting.ClockTime = 15.5
	Lighting.GeographicLatitude = 40.7
	if not Lighting:FindFirstChildOfClass("Atmosphere") then
		local a = Instance.new("Atmosphere")
		a.Density = 0.32
		a.Offset = 0.2
		a.Color = Color3.fromRGB(200, 205, 215)
		a.Decay = Color3.fromRGB(110, 120, 140)
		a.Glare = 0.3
		a.Haze = 1.4
		a.Parent = Lighting
	end
	if not Lighting:FindFirstChildOfClass("SunRaysEffect") then
		local rays = Instance.new("SunRaysEffect")
		rays.Intensity = 0.06
		rays.Spread = 0.6
		rays.Parent = Lighting
	end
end

-- Portal de vuelta a la TVA, en la esquina del parque
local function returnPortal(parent: Instance, at: CFrame)
	local m = model("PuertaTVA", parent)
	local radius, segments = 5, 24
	for i = 1, segments do
		local a = (i / segments) * math.pi * 2
		part({ Name = "Aro", Size = Vector3.new(0.6, 0.6, 2 * math.pi * radius / segments + 0.1), CFrame = at * CFrame.new(0, radius + 0.5, 0) * CFrame.Angles(0, 0, a) * CFrame.new(radius, 0, 0) * CFrame.Angles(math.rad(90), 0, 0), Color = Color3.fromRGB(255, 140, 40), Material = Enum.Material.Neon, Parent = m })
	end
	local core = part({ Name = "NucleoVuelta", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.2, radius * 2 - 0.6, radius * 2 - 0.6), CFrame = at * CFrame.new(0, radius + 0.5, 0) * CFrame.Angles(0, math.rad(90), 0), Color = Color3.fromRGB(255, 170, 80), Material = Enum.Material.ForceField, CanCollide = false, Parent = m })
	core:SetAttribute("PortalTo", "tva")
	game:GetService("CollectionService"):AddTag(core, "Portal")
end

function NewYorkWorld.build()
	setupDaylight()
	if workspace:FindFirstChild("NuevaYork") then
		return -- ya decorada a mano en Studio: se respeta
	end
	local root = Instance.new("Folder")
	root.Name = "NuevaYork"
	root.Parent = workspace
	local streets = Instance.new("Folder")
	streets.Name = "Calles"
	streets.Parent = root
	local props = Instance.new("Folder")
	props.Name = "Mobiliario"
	props.Parent = root
	local buildings = Instance.new("Folder")
	buildings.Name = "Edificios"
	buildings.Parent = root

	local O = NewYorkWorld.ORIGIN
	local span = GRID * BLOCK + (GRID + 1) * ROAD
	local start = -span / 2
	part({ Name = "Asfalto", Size = Vector3.new(span, 1, span), Position = O + Vector3.new(0, -0.5, 0), Color = Color3.fromRGB(52, 54, 58), Material = Enum.Material.Asphalt, Parent = streets })
	-- Edificios "de fondo" alrededor para que no se vea el borde del mundo
	for side = 0, 3 do
		for k = 0, 9 do
			local along = start - 30 + k * (span + 60) / 9
			local h = rng:NextInteger(80, 200)
			local pos = if side < 2 then Vector3.new(along, h / 2, (side == 0 and -1 or 1) * (span / 2 + 30)) else Vector3.new((side == 2 and -1 or 1) * (span / 2 + 30), h / 2, along)
			part({ Name = "Fondo", Size = Vector3.new(44, h, 44), Position = O + pos, Color = pick(CONCRETE):Lerp(Color3.fromRGB(150, 160, 175), 0.5), Material = Enum.Material.Concrete, Parent = buildings })
		end
	end

	local roadCenters = {}
	for i = 0, GRID do
		table.insert(roadCenters, start + ROAD / 2 + i * (BLOCK + ROAD))
	end
	-- Líneas de calzada (doble línea amarilla) y pasos de cebra
	for _, c in roadCenters do
		for _, off in { -0.35, 0.35 } do
			part({ Name = "LineaAmarilla", Size = Vector3.new(0.25, 0.05, span), Position = O + Vector3.new(c + off, 0.02, 0), Color = Color3.fromRGB(230, 180, 40), Material = Enum.Material.SmoothPlastic, Parent = streets })
			part({ Name = "LineaAmarilla", Size = Vector3.new(span, 0.05, 0.25), Position = O + Vector3.new(0, 0.02, c + off), Color = Color3.fromRGB(230, 180, 40), Material = Enum.Material.SmoothPlastic, Parent = streets })
		end
	end
	for _, cx in roadCenters do
		for _, cz in roadCenters do
			for _, dir in { Vector3.new(1, 0, 0), Vector3.new(-1, 0, 0), Vector3.new(0, 0, 1), Vector3.new(0, 0, -1) } do
				local edge = Vector3.new(cx, 0, cz) + dir * (ROAD / 2 + 2.5)
				for s = -4, 4 do
					local stripeOffset = if dir.X ~= 0 then Vector3.new(0, 0, s * 2.4) else Vector3.new(s * 2.4, 0, 0)
					local size = if dir.X ~= 0 then Vector3.new(4, 0.05, 1.2) else Vector3.new(1.2, 0.05, 4)
					part({ Name = "Cebra", Size = size, Position = O + edge + stripeOffset + Vector3.new(0, 0.02, 0), Color = Color3.fromRGB(225, 225, 220), Material = Enum.Material.SmoothPlastic, Parent = streets })
				end
			end
			if rng:NextNumber() < 0.7 then
				trafficLight(props, O + Vector3.new(cx + ROAD / 2 + 1.5, CURB, cz + ROAD / 2 + 1.5), Vector3.new(-1, 0, 0))
				trafficLight(props, O + Vector3.new(cx - ROAD / 2 - 1.5, CURB, cz - ROAD / 2 - 1.5), Vector3.new(1, 0, 0))
			end
		end
	end

	-- Manzanas
	local parkBlock = { 2, 1 } -- una manzana es parque
	for bx = 0, GRID - 1 do
		for bz = 0, GRID - 1 do
			local center = O + Vector3.new(start + ROAD + BLOCK / 2 + bx * (BLOCK + ROAD), 0, start + ROAD + BLOCK / 2 + bz * (BLOCK + ROAD))
			part({ Name = "Acera", Size = Vector3.new(BLOCK, CURB, BLOCK), Position = center + Vector3.new(0, CURB / 2, 0), Color = Color3.fromRGB(168, 166, 160), Material = Enum.Material.Concrete, Parent = streets })
			part({ Name = "Bordillo", Size = Vector3.new(BLOCK + 0.4, CURB - 0.05, BLOCK + 0.4), Position = center + Vector3.new(0, (CURB - 0.05) / 2, 0), Color = Color3.fromRGB(130, 128, 124), Material = Enum.Material.Slate, Parent = streets })
			local top = center + Vector3.new(0, CURB, 0)
			if bx == parkBlock[1] and bz == parkBlock[2] then
				park(root, top - Vector3.new(0, 0.4, 0))
				returnPortal(root, CFrame.new(top + Vector3.new(-28, 0, -28)) * CFrame.Angles(0, math.rad(45), 0))
			else
				-- 2x2 solares por manzana, fachadas mirando a la calle más cercana
				local lot = (BLOCK - 2 * SIDEWALK) / 2
				for lx = 0, 1 do
					for lz = 0, 1 do
						local c = top + Vector3.new((lx - 0.5) * lot, 0, (lz - 0.5) * lot)
						local facing = if lz == 0 then 0 else 180
						local featured = (bx == 1 or bx == 2) and (bz == 1 or bz == 2)
						building(buildings, c, lot - 1, lot - 1, facing, featured)
					end
				end
			end
			-- Árboles y farolas por las aceras
			for _, dir in { Vector3.new(1, 0, 0), Vector3.new(-1, 0, 0), Vector3.new(0, 0, 1), Vector3.new(0, 0, -1) } do
				local edgeCenter = top + dir * (BLOCK / 2 - 2)
				local along = Vector3.new(dir.Z, 0, dir.X)
				for k = -2, 2 do
					local p = edgeCenter + along * (k * 15)
					if k % 2 == 0 then
						streetLight(props, p, dir)
					elseif not (bx == parkBlock[1] and bz == parkBlock[2]) then
						tree(props, p - dir * 1.5)
					end
				end
			end
		end
	end

	-- Dos taxis conducibles junto al punto de llegada
	local sx, sz = roadCenters[3], roadCenters[3]
	taxi(props, CFrame.new(O + Vector3.new(sx + ROAD / 2 - 3.6, 0.3, sz + 30)), true)
	taxi(props, CFrame.new(O + Vector3.new(sx + 30, 0.3, sz - ROAD / 2 + 3.6)) * CFrame.Angles(0, math.rad(90), 0), true)
	NewYorkWorld.roadCenters = roadCenters
	NewYorkWorld.span = span

	-- Taxis aparcados junto a los bordillos
	for i = 1, 14 do
		local c = roadCenters[rng:NextInteger(1, #roadCenters)]
		local t = start + ROAD + rng:NextNumber(10, span - 2 * ROAD - 10)
		local lane = (rng:NextNumber() < 0.5 and -1 or 1) * (ROAD / 2 - 3.6)
		local cf = if i % 2 == 0 then CFrame.new(O + Vector3.new(c + lane, 0, t)) else CFrame.new(O + Vector3.new(t, 0, c + lane)) * CFrame.Angles(0, math.rad(90), 0)
		taxi(props, cf)
	end
end

return NewYorkWorld
