-- Wakanda (Black Panther): meseta de selva y sabana rodeada de acantilados y
-- un lago, con las Cataratas del Guerrero (Warrior Falls): un cañón redondo con
-- repisas de roca para los espectadores, una poza con la roca del duelo en el
-- centro y la cascada del río al fondo. Al este, una aldea de chozas redondas.
--
-- Todo el suelo es terreno de Roblox (hierba animada, roca, barro, arena, agua):
-- nada de bloques. Árboles, casas y animales salen de
-- ServerStorage/ModelosNaturaleza si Friday ya ha elegido modelos; si no, se
-- ponen versiones sencillas para probar.
local Naturaleza = require(script.Parent.Naturaleza)
local Travel = require(script.Parent.Travel)

local WakandaWorld = {}

local M = Enum.Material

WakandaWorld.ORIGIN = Vector3.new(-1600, 0, 0) -- lejos de la TVA (0) y Nueva York (1000)
local O = WakandaWorld.ORIGIN
local HALF = 300 -- el lugar mide 600×600 studs (~170 m)
local PLATEAU = 40 -- altura media de la meseta

-- Puntos clave (coordenadas locales x, z)
local FALLS = Vector2.new(0, -40) -- centro del cañón de las cataratas
local VILLAGE = Vector2.new(140, 90) -- claro de la aldea
local SPRING = -165 -- z del manantial donde nace el río
local RIVER_WATER = 36
local POOL_WATER = -5

local function smooth(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

-- El río serpentea, pero llega recto al borde de la cascada
local function riverX(z: number): number
	return 14 * math.noise(z / 90, 0.37, 2.2) * smooth((FALLS.Y - 50 - z) / 80)
end

-- Distancia de (x, z) al segmento a-b
local function distSeg(x: number, z: number, a: Vector2, b: Vector2): number
	local p, ab = Vector2.new(x, z), b - a
	local t = math.clamp((p - a):Dot(ab) / ab:Dot(ab), 0, 1)
	return (p - (a + ab * t)).Magnitude
end

local PATH_END = FALLS + (VILLAGE - FALLS).Unit * 84

-- Mapa de alturas: altura, material y nivel de agua de cada punto
local function sample(x: number, z: number): (number, Enum.Material, number?)
	local R = math.sqrt(x * x + z * z)
	local ang = math.atan2(z, x)
	local h = PLATEAU + 5 * math.noise(x / 110, z / 110, 1.7) + 2 * math.noise(x / 35, z / 35, 5.3)
	local jungle = math.noise(x / 200, z / 200, 4.4) + x / 600 > 0
	local top = if jungle or math.noise(x / 60, z / 60, 9.1) > 0.25 then M.LeafyGrass else M.Grass
	local water: number? = nil

	-- Río: del manantial al borde del cañón, con orillas de barro
	local fx, fz = x - FALLS.X, z - FALLS.Y
	local rf = math.sqrt(fx * fx + fz * fz)
	local rfn = rf + 3 * math.noise(math.cos(math.atan2(fz, fx)) * 1.5, math.sin(math.atan2(fz, fx)) * 1.5, 7.7)
	local dr = math.abs(x - riverX(z))
	local onRiver = z > SPRING and z < FALLS.Y and dr < 26
	local springD = (Vector2.new(x, z) - Vector2.new(riverX(SPRING), SPRING)).Magnitude
	if onRiver or springD < 40 then
		h = math.max(h, PLATEAU - 2) -- orillas por encima del agua
	end
	local north = math.abs(math.atan2(fz, fx) + math.pi / 2) < 0.32 -- lado de la cascada
	local channel = math.min(if z > SPRING and z < FALLS.Y then dr / 12 else math.huge, springD / 24)
	local riverLip = north and rfn > 53 -- el cauce llega hasta el borde de la cascada
	if channel < 1 and (rfn > 76 or riverLip) then
		h = math.min(h, 29 + 9 * channel * channel)
		top = if channel < 0.85 then M.Mud else top
		water = RIVER_WATER
	end

	-- Aldea: claro llano de tierra batida
	local dv = (Vector2.new(x, z) - VILLAGE).Magnitude
	if dv < 55 then
		local w = smooth((55 - dv) / 25)
		h = h * (1 - w) + PLATEAU * w
		if dv < 36 + 4 * math.noise(x / 10, z / 10, 3.3) then
			top = M.Ground
		end
	end
	-- Sendero de la aldea a las cataratas
	if distSeg(x, z, VILLAGE, PATH_END) < 3.5 + math.noise(x / 12, z / 12, 6.6) then
		top = M.Ground
	end

	-- Cañón de las Cataratas del Guerrero: repisas en anillo
	if rfn <= 76 and not (riverLip and channel < 1) then
		water = POOL_WATER
		if rfn < 12 then
			h, top = -3, M.Slate -- roca del duelo
		elseif rfn < 46 then
			h, top = -20, M.Rock -- fondo de la poza
		elseif north then
			-- pared lisa bajo la cascada
			h, top = if rfn < 50 then -20 else -20 + (PLATEAU + 20) * smooth((rfn - 50) / 6), M.Rock
		elseif rfn < 52 then
			h, top = -2, M.Slate -- repisa baja, junto al agua
		elseif rfn < 56 then
			h, top = -2 + 16 * smooth((rfn - 52) / 4), M.Rock
		elseif rfn < 61 then
			h, top = 14, M.Slate -- repisa media
		elseif rfn < 65 then
			h, top = 14 + 14 * smooth((rfn - 61) / 4), M.Rock
		elseif rfn < 70 then
			h, top = 28, M.Slate -- repisa alta
		else
			h, top = 28 + (math.max(h, PLATEAU) - 28) * smooth((rfn - 70) / 6), M.Rock
		end
	end

	-- Costa: la meseta cae en acantilados a un lago que la rodea
	local shore = 255 + 18 * math.noise(math.cos(ang) * 2, math.sin(ang) * 2, 3.1)
	if R > shore - 40 then
		local t = smooth((R - (shore - 40)) / 40)
		h = h * (1 - t) - 10 * t
		water = 0
		if h < 2.5 then
			top = M.Sand
		elseif t > 0.15 then
			top = M.Rock
		end
	end
	return h, top, water
end

-- Punto de llegada: a la entrada de la aldea, mirando a la hoguera
local function groundPoint(x: number, z: number): Vector3
	return O + Vector3.new(x, (sample(x, z)), z)
end
local ENTRY = groundPoint(VILLAGE.X - 34, VILLAGE.Y - 4)
WakandaWorld.SPAWN = CFrame.lookAt(ENTRY + Vector3.new(4, 4, 0), groundPoint(VILLAGE.X, VILLAGE.Y) + Vector3.new(0, 4, 0))

-- Altura del suelo para colocar cosas, o nil si ahí no se debe poner nada
local function dryGround(x: number, z: number, margin: number): number?
	local h, top, water = sample(x, z)
	if water and h < water + 0.5 then
		return nil
	end
	if top == M.Rock or top == M.Sand or top == M.Mud then
		return nil
	end
	local fr = (Vector2.new(x, z) - FALLS).Magnitude
	local dv = (Vector2.new(x, z) - VILLAGE).Magnitude
	if fr < 80 + margin or dv < 40 + margin or distSeg(x, z, VILLAGE, PATH_END) < 5 + margin then
		return nil
	end
	if math.sqrt(x * x + z * z) > 210 then
		return nil
	end
	return h
end

-- Choza redonda: pared de adobe con franja pintada y tejado de paja en capas
local function choza(parent: Instance, at: CFrame, rng: Random)
	local m = Naturaleza.model("Choza", parent)
	local part = Naturaleza.part
	local r = rng:NextNumber(5.5, 7)
	local wallH = 8
	local adobe = Color3.fromRGB(rng:NextInteger(150, 176), rng:NextInteger(96, 112), rng:NextInteger(66, 78))
	local up = CFrame.Angles(0, 0, math.rad(90))
	part({ Name = "Zocalo", Shape = Enum.PartType.Cylinder, Size = Vector3.new(1.2, r * 2 + 0.6, r * 2 + 0.6), CFrame = at * CFrame.new(0, 0.3, 0) * up, Color = Color3.fromRGB(110, 84, 64), Material = M.Cobblestone, Parent = m })
	part({ Name = "Pared", Shape = Enum.PartType.Cylinder, Size = Vector3.new(wallH, r * 2, r * 2), CFrame = at * CFrame.new(0, wallH / 2, 0) * up, Color = adobe, Material = M.Plaster, CastShadow = true, Parent = m })
	-- Franja decorativa (colores de las tribus, diseño propio)
	local band = ({ Color3.fromRGB(120, 40, 60), Color3.fromRGB(60, 50, 110), Color3.fromRGB(170, 110, 40) })[rng:NextInteger(1, 3)]
	part({ Name = "Franja", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.9, r * 2 + 0.12, r * 2 + 0.12), CFrame = at * CFrame.new(0, wallH - 2.2, 0) * up, Color = band, Material = M.Fabric, Parent = m })
	-- Puerta (mirando hacia el centro de la aldea: -Z del CFrame)
	part({ Name = "Puerta", Size = Vector3.new(3.4, 6, 0.4), CFrame = at * CFrame.new(0, 3, -r + 0.05), Color = Color3.fromRGB(40, 28, 20), Material = M.Wood, Parent = m })
	for _, s in { -1, 1 } do
		part({ Name = "Jamba", Size = Vector3.new(0.5, 6.6, 0.6), CFrame = at * CFrame.new(s * 1.95, 3.3, -r - 0.05), Color = Color3.fromRGB(92, 66, 44), Material = M.Wood, Parent = m })
	end
	part({ Name = "Dintel", Size = Vector3.new(4.4, 0.5, 0.6), CFrame = at * CFrame.new(0, 6.6, -r - 0.05), Color = Color3.fromRGB(92, 66, 44), Material = M.Wood, Parent = m })
	-- Tejado cónico de paja: discos cada vez más pequeños
	local straw = Color3.fromRGB(176, 146, 92)
	local tiers = 7
	for i = 0, tiers - 1 do
		local t = i / tiers
		local d = (r + 2) * 2 * (1 - t) + 0.8
		part({ Name = "Paja", Shape = Enum.PartType.Cylinder, Size = Vector3.new(1.3, d, d), CFrame = at * CFrame.new(0, wallH + 0.4 + i * 1.05, 0) * up, Color = straw:Lerp(Color3.fromRGB(120, 96, 60), t * 0.4), Material = M.Grass, CastShadow = i == 0, Parent = m })
	end
	part({ Name = "Remate", Size = Vector3.new(0.4, 2, 0.4), CFrame = at * CFrame.new(0, wallH + tiers * 1.05 + 0.6, 0), Color = Color3.fromRGB(92, 66, 44), Material = M.Wood, Parent = m })
	return m
end

local function hoguera(parent: Instance, at: Vector3)
	local m = Naturaleza.model("Hoguera", parent)
	for i = 1, 9 do
		local a = i / 9 * math.pi * 2
		Naturaleza.part({ Name = "Piedra", Shape = Enum.PartType.Ball, Size = Vector3.new(1.4, 1.4, 1.4), Position = at + Vector3.new(math.cos(a) * 2.4, 0.3, math.sin(a) * 2.4), Color = Color3.fromRGB(90, 86, 80), Material = M.Rock, Parent = m })
	end
	local core = Naturaleza.part({ Name = "Brasas", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.3, 3.4, 3.4), CFrame = CFrame.new(at + Vector3.new(0, 0.15, 0)) * CFrame.Angles(0, 0, math.rad(90)), Color = Color3.fromRGB(40, 24, 16), Material = M.CrackedLava, Parent = m })
	local fire = Instance.new("Fire")
	fire.Size = 5
	fire.Heat = 7
	fire.Parent = core
	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(255, 150, 70)
	light.Range = 22
	light.Brightness = 1.5
	light.Shadows = false
	light.Parent = core
end

function WakandaWorld.build()
	if workspace:FindFirstChild("Wakanda") then
		return -- ya está guardada en el lugar (decorada a mano): se respeta
	end
	local root = Instance.new("Folder")
	root.Name = "Wakanda"
	root.Parent = workspace
	local plants = Instance.new("Folder")
	plants.Name = "Vegetacion"
	plants.Parent = root
	local village = Instance.new("Folder")
	village.Name = "Aldea"
	village.Parent = root
	local fauna = Instance.new("Folder")
	fauna.Name = "Fauna"
	fauna.Parent = root

	local rng = Random.new(2018) -- semilla fija: Wakanda sale siempre igual

	Naturaleza.agua(Color3.fromRGB(34, 92, 86))
	Naturaleza.terreno(O, HALF, -24, 64, sample)

	-- Rocas sueltas: unas en la meseta y otras asomando en la poza
	for _, p in Naturaleza.repartir(rng, 200, 22, 30, function(x, z)
		return dryGround(x, z, 0)
	end) do
		Naturaleza.roca(O + p + Vector3.new(0, rng:NextNumber(-1, 1), 0), rng:NextNumber(3, 7))
	end
	for i = 1, 6 do
		local a = i / 6 * math.pi * 2 + 0.4
		local d = rng:NextNumber(20, 38)
		Naturaleza.roca(O + Vector3.new(FALLS.X + math.cos(a) * d, POOL_WATER - 1, FALLS.Y + math.sin(a) * d), rng:NextNumber(2.5, 4.5), M.Slate)
	end

	-- La cascada: el río cae por la pared norte del cañón hasta la poza
	local lipZ = FALLS.Y - 52
	Naturaleza.cascada(root, O + Vector3.new(riverX(lipZ), RIVER_WATER, lipZ + 2), O + Vector3.new(riverX(lipZ), POOL_WATER, lipZ + 3), 16, Vector3.new(0, 0, 1))

	-- Árboles: selva al noreste, acacias dispersas en la sabana
	local trees = Naturaleza.repartir(rng, 210, 75, 13, function(x, z)
		return dryGround(x, z, 4)
	end)
	for _, p in trees do
		local jungle = math.noise(p.X / 200, p.Z / 200, 4.4) + p.X / 600 > 0
		local category = if jungle then "ArbolesSelva" else "Acacias"
		local fromStore = Naturaleza.deTienda(category, rng)
		if fromStore then
			Naturaleza.colocar(fromStore, plants, O + p, rng)
		elseif jungle then
			Naturaleza.arbolSelva(plants, O + p, rng)
		elseif rng:NextNumber() < 0.55 then
			Naturaleza.acacia(plants, O + p, rng)
		end
	end
	for _, p in Naturaleza.repartir(rng, 210, 70, 7, function(x, z)
		return dryGround(x, z, 0)
	end) do
		local fromStore = Naturaleza.deTienda("Plantas", rng)
		if fromStore then
			Naturaleza.colocar(fromStore, plants, O + p, rng, 0.7, 1.3)
		else
			Naturaleza.arbusto(plants, O + p, rng)
		end
	end

	-- Aldea: chozas en corro mirando a la hoguera
	local vc = O + Vector3.new(VILLAGE.X, PLATEAU, VILLAGE.Y)
	local huts = 8
	for i = 1, huts do
		local a = i / huts * math.pi * 2 + rng:NextNumber(-0.12, 0.12)
		if math.abs(math.atan2(math.sin(a - math.pi), math.cos(a - math.pi))) < 0.45 then
			continue -- hueco hacia el oeste: entrada del sendero
		end
		local pos = vc + Vector3.new(math.cos(a) * 26, 0, math.sin(a) * 26)
		local cf = CFrame.lookAt(pos, Vector3.new(vc.X, pos.Y, vc.Z))
		local fromStore = Naturaleza.deTienda("Casas", rng)
		if fromStore then
			fromStore:PivotTo(cf)
			fromStore.Parent = village
		else
			choza(village, cf, rng)
		end
	end
	hoguera(village, vc)

	-- Fauna (solo con modelos de la tienda): animales que pastan en la sabana
	local animals = {}
	for _, p in Naturaleza.repartir(rng, 190, 6, 40, function(x, z)
		local jungle = math.noise(x / 200, z / 200, 4.4) + x / 600 > 0
		return if jungle then nil else dryGround(x, z, 10)
	end) do
		local a = Naturaleza.deTienda("Fauna", rng)
		if not a then
			break
		end
		Naturaleza.colocar(a, fauna, O + p, rng, 0.95, 1.05)
		table.insert(animals, a)
	end
	Naturaleza.pasear(animals, O, 200, rng, function(x, z)
		return dryGround(x, z, 10)
	end, 4)

	-- Portal de vuelta a la TVA a la entrada de la aldea
	local back = groundPoint(VILLAGE.X - 40, VILLAGE.Y + 6)
	Travel.portal(root, CFrame.lookAt(back, Vector3.new(vc.X, back.Y, vc.Z)), "tva")
end

return WakandaWorld
