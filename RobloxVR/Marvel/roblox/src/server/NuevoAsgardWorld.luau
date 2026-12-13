-- Nuevo Asgard (Vengadores: Endgame): el pueblo pesquero de Noruega donde viven
-- los asgardianos tras perder Asgard. Isla de colinas verdes en el mar del
-- Norte, costa de roca, una bahía con muelle de madera y barcas, y el pueblo de
-- casas de madera pintadas (rojo, ocre, blanco) bajando hacia el puerto.
-- Pinos y abedules en las colinas, ovejas pastando, cielo gris nórdico.
--
-- Todo el suelo es terreno de Roblox: nada de bloques. Árboles, casas y
-- animales salen de ServerStorage/ModelosNaturaleza si Friday ya ha elegido
-- modelos; si no, se ponen versiones sencillas para probar ya.
local Naturaleza = require(script.Parent.Naturaleza)
local Travel = require(script.Parent.Travel)

local NuevoAsgardWorld = {}

local M = Enum.Material
local part = Naturaleza.part

NuevoAsgardWorld.ORIGIN = Vector3.new(0, 0, 1600) -- lejos de la TVA, Nueva York y Wakanda
local O = NuevoAsgardWorld.ORIGIN
local HALF = 300 -- 600×600 studs (~170 m)

-- Puntos clave (coordenadas locales x, z). El mar está al sur (+z).
local VILLAGE = Vector2.new(0, 40) -- centro del pueblo, en la ladera
local BAY = Vector2.new(0, 200) -- centro de la bahía del puerto
local PIER_X = 12

local function smooth(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

local function distSeg(x: number, z: number, a: Vector2, b: Vector2): number
	local p, ab = Vector2.new(x, z), b - a
	local t = math.clamp((p - a):Dot(ab) / ab:Dot(ab), 0, 1)
	return (p - (a + ab * t)).Magnitude
end

local ROAD_END = Vector2.new(PIER_X, 118)

-- Mapa de alturas: altura, material y nivel del mar (0)
local function sample(x: number, z: number): (number, Enum.Material, number?)
	local R = math.sqrt(x * x + z * z)
	local ang = math.atan2(z, x)
	-- Colinas suaves, más altas al norte (detrás del pueblo)
	local h = 16 + 12 * math.noise(x / 120, z / 120, 2.3) + 3 * math.noise(x / 30, z / 30, 8.1) + math.clamp(-z / 12, -6, 14)
	local top = if math.noise(x / 50, z / 50, 1.9) > 0.3 then M.LeafyGrass else M.Grass

	-- Pueblo: ladera suave que baja hacia el puerto
	local dv = (Vector2.new(x, z) - VILLAGE).Magnitude
	if dv < 95 then
		local target = 4 + 10 * smooth((VILLAGE.Y + 70 - z) / 140)
		local w = smooth((95 - dv) / 35)
		h = h * (1 - w) + target * w
	end

	-- Bahía del puerto
	local db = (Vector2.new(x, z) - BAY).Magnitude
	if db < 110 then
		local w = smooth((110 - db) / 35)
		h = h * (1 - w) - 10 * w
	end

	-- Costa: la isla cae al mar con roca y playas de arena gris
	local shore = 250 + 20 * math.noise(math.cos(ang) * 2, math.sin(ang) * 2, 6.2)
	if R > shore - 45 then
		local t = smooth((R - (shore - 45)) / 45)
		h = h * (1 - t) - 12 * t
		if t > 0.25 and h > 1.5 then
			top = if math.noise(x / 20, z / 20, 4.2) > 0 then M.Slate else M.Rock
		end
	end
	if h < 2 then
		top = M.Sand
	end

	-- Camino de tierra del pueblo al muelle
	if distSeg(x, z, VILLAGE, ROAD_END) < 3.5 + 0.8 * math.noise(x / 9, z / 9, 5.5) and h > 0.5 then
		top = M.Ground
	end
	return h, top, 0
end

local function groundY(x: number, z: number): number
	return (sample(x, z))
end

local function groundPoint(x: number, z: number): Vector3
	return O + Vector3.new(x, groundY(x, z), z)
end

-- Llegada: en el camino, en el centro del pueblo, mirando al puerto
NuevoAsgardWorld.SPAWN = CFrame.lookAt(groundPoint(VILLAGE.X - 3, VILLAGE.Y - 6) + Vector3.new(0, 4, 0), groundPoint(ROAD_END.X, ROAD_END.Y) + Vector3.new(0, 4, 0))

-- Altura del suelo para plantar cosas, o nil si ahí no toca
local function dryGround(x: number, z: number, margin: number): number?
	local h, top = sample(x, z)
	if h < 2.5 or top == M.Rock or top == M.Slate or top == M.Sand or top == M.Ground then
		return nil
	end
	if (Vector2.new(x, z) - VILLAGE).Magnitude < 90 + margin then
		return nil
	end
	if distSeg(x, z, VILLAGE, ROAD_END) < 6 + margin then
		return nil
	end
	return h
end

----------------------------------------------------------------------------
-- Casas nórdicas de madera
----------------------------------------------------------------------------

local WALLS = {
	Color3.fromRGB(128, 38, 32), -- rojo falun
	Color3.fromRGB(128, 38, 32),
	Color3.fromRGB(196, 150, 70), -- ocre
	Color3.fromRGB(226, 222, 210), -- blanco roto
	Color3.fromRGB(60, 74, 82), -- gris azulado
}
local TRIM = Color3.fromRGB(236, 234, 226)
local ROOF = Color3.fromRGB(46, 44, 44)

local function ventana(m: Model, cf: CFrame)
	part({ Name = "Marco", Size = Vector3.new(3, 3.8, 0.3), CFrame = cf, Color = TRIM, Material = M.Wood, Parent = m })
	part({ Name = "Cristal", Size = Vector3.new(2.4, 3.2, 0.35), CFrame = cf, Color = Color3.fromRGB(40, 52, 62), Material = M.Glass, Reflectance = 0.15, Parent = m })
	part({ Name = "Cruz", Size = Vector3.new(0.25, 3.2, 0.4), CFrame = cf, Color = TRIM, Material = M.Wood, Parent = m })
	part({ Name = "Cruz", Size = Vector3.new(2.4, 0.25, 0.4), CFrame = cf, Color = TRIM, Material = M.Wood, Parent = m })
end

-- Casa de planta rectangular con tejado a dos aguas. La fachada (puerta) mira
-- hacia -Z del CFrame. `at` es el punto del suelo más alto bajo la casa.
local function casa(parent: Instance, at: CFrame, rng: Random, footDrop: number)
	local m = Naturaleza.model("Casa", parent)
	local W = rng:NextNumber(15, 19) -- ancho (X)
	local D = rng:NextNumber(10, 12) -- fondo (Z)
	local H = rng:NextInteger(0, 2) == 0 and 15 or 10 -- una o dos plantas
	local pitch = math.rad(rng:NextNumber(32, 40))
	local wall = WALLS[rng:NextInteger(1, #WALLS)]

	-- Zócalo de piedra (baja hasta el suelo si la ladera tiene pendiente)
	local baseH = 1.5 + footDrop
	part({ Name = "Zocalo", Size = Vector3.new(W + 0.6, baseH, D + 0.6), CFrame = at * CFrame.new(0, 1.5 - baseH / 2, 0), Color = Color3.fromRGB(104, 104, 100), Material = M.Cobblestone, Parent = m })
	local floor = at * CFrame.new(0, 1.5, 0)
	part({ Name = "Paredes", Size = Vector3.new(W, H, D), CFrame = floor * CFrame.new(0, H / 2, 0), Color = wall, Material = M.WoodPlanks, CastShadow = true, Parent = m })
	-- Esquineras blancas
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			part({ Name = "Esquinera", Size = Vector3.new(0.6, H, 0.6), CFrame = floor * CFrame.new(sx * W / 2, H / 2, sz * D / 2), Color = TRIM, Material = M.Wood, Parent = m })
		end
	end

	-- Tejado a dos aguas (cumbrera a lo largo de X)
	local over = 0.9
	local run = D / 2 + over -- horizontal de la cumbrera al alero
	local rise = (D / 2) * math.tan(pitch)
	local ridgeY = H + rise
	for _, s in { -1, 1 } do
		local cy = ridgeY - (run / 2) * math.tan(pitch) + 0.3
		part({
			Name = "Tejado",
			Size = Vector3.new(W + 2 * over, 0.6, run / math.cos(pitch)),
			CFrame = floor * CFrame.new(0, cy, s * run / 2) * CFrame.Angles(s * pitch, 0, 0),
			Color = ROOF,
			Material = M.Slate,
			CastShadow = true,
			Parent = m,
		})
	end
	part({ Name = "Cumbrera", Size = Vector3.new(W + 2 * over, 0.5, 0.7), CFrame = floor * CFrame.new(0, ridgeY + 0.55, 0), Color = ROOF, Material = M.Slate, Parent = m })
	-- Hastiales (triángulos de los lados)
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			local w = Instance.new("WedgePart")
			w.Name = "Hastial"
			w.Anchored = true
			w.CastShadow = false
			w.Size = Vector3.new(0.5, rise, D / 2)
			-- La cara alta de la cuña está en su +Z: la giramos hacia la cumbrera
			w.CFrame = floor * CFrame.new(sx * (W / 2 - 0.25), H + rise / 2, sz * D / 4) * CFrame.Angles(0, if sz > 0 then math.pi else 0, 0)
			w.Color = wall
			w.Material = M.WoodPlanks
			w.Parent = m
		end
	end
	-- Chimenea
	part({ Name = "Chimenea", Size = Vector3.new(1.6, rise + 3, 1.6), CFrame = floor * CFrame.new(W * 0.25, H + (rise + 3) / 2, D * 0.15), Color = Color3.fromRGB(90, 84, 80), Material = M.Brick, Parent = m })

	-- Fachada: puerta y ventanas
	local front = floor * CFrame.new(0, 0, -D / 2 - 0.1)
	part({ Name = "Puerta", Size = Vector3.new(3.2, 6.4, 0.3), CFrame = front * CFrame.new(0, 3.2, 0), Color = Color3.fromRGB(56, 70, 60), Material = M.Wood, Parent = m })
	part({ Name = "Marco", Size = Vector3.new(4, 7, 0.2), CFrame = front * CFrame.new(0, 3.5, 0.05), Color = TRIM, Material = M.Wood, Parent = m })
	part({ Name = "Escalon", Size = Vector3.new(4.4, 1.5, 2), CFrame = floor * CFrame.new(0, -0.75, -D / 2 - 1), Color = Color3.fromRGB(104, 104, 100), Material = M.Slate, Parent = m })
	for _, sx in { -1, 1 } do
		ventana(m, front * CFrame.new(sx * W * 0.3, 4.6, -0.05))
		if H > 12 then
			ventana(m, front * CFrame.new(sx * W * 0.3, 11, -0.05))
		end
		ventana(m, floor * CFrame.new(sx * W * 0.3, 4.6, D / 2 + 0.15))
	end
	if H > 12 then
		ventana(m, front * CFrame.new(0, 11, -0.05))
	end
	-- Luz cálida en la puerta
	local lamp = part({ Name = "Farol", Size = Vector3.new(0.6, 0.9, 0.6), CFrame = front * CFrame.new(2.6, 6, -0.4), Color = Color3.fromRGB(255, 214, 150), Material = M.Neon, Parent = m })
	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(255, 196, 130)
	light.Range = 12
	light.Brightness = 0.8
	light.Shadows = false
	light.Parent = lamp
	return m
end

----------------------------------------------------------------------------
-- Vegetación nórdica de repuesto
----------------------------------------------------------------------------

local function pino(parent: Instance, at: Vector3, rng: Random)
	local m = Naturaleza.model("Pino", parent)
	local h = rng:NextNumber(20, 30)
	local up = CFrame.Angles(0, 0, math.rad(90))
	part({ Name = "Tronco", Shape = Enum.PartType.Cylinder, Size = Vector3.new(h, 1.3, 1.3), CFrame = CFrame.new(at + Vector3.new(0, h / 2 - 0.5, 0)) * up, Color = Color3.fromRGB(78, 58, 44), Material = M.Wood, CastShadow = true, Parent = m })
	local green = Color3.fromRGB(rng:NextInteger(30, 42), rng:NextInteger(62, 76), rng:NextInteger(44, 54))
	local tiers = 6
	for i = 0, tiers - 1 do
		local t = i / tiers
		local d = 12 * (1 - t) + 1.5
		part({ Name = "Ramas", Shape = Enum.PartType.Cylinder, Size = Vector3.new(2.2, d, d), CFrame = CFrame.new(at + Vector3.new(0, h * 0.3 + i * (h * 0.7 / tiers), 0)) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0) * up, Color = green:Lerp(Color3.new(0, 0, 0), t * 0.15), Material = M.LeafyGrass, CanCollide = false, CastShadow = i < 2, Parent = m })
	end
	return m
end

local function abedul(parent: Instance, at: Vector3, rng: Random)
	local m = Naturaleza.model("Abedul", parent)
	local h = rng:NextNumber(16, 22)
	local up = CFrame.Angles(0, 0, math.rad(90))
	local lean = CFrame.Angles(rng:NextNumber(-0.06, 0.06), 0, rng:NextNumber(-0.06, 0.06))
	local base = CFrame.new(at) * lean
	part({ Name = "Tronco", Shape = Enum.PartType.Cylinder, Size = Vector3.new(h, 0.9, 0.9), CFrame = base * CFrame.new(0, h / 2 - 0.5, 0) * up, Color = Color3.fromRGB(226, 224, 216), Material = M.Concrete, CastShadow = true, Parent = m })
	local top = (base * CFrame.new(0, h - 2, 0)).Position
	local green = Color3.fromRGB(rng:NextInteger(96, 116), rng:NextInteger(132, 148), rng:NextInteger(62, 72))
	for i = 1, rng:NextInteger(3, 5) do
		local s = rng:NextNumber(5, 8)
		local off = if i == 1 then Vector3.zero else Vector3.new(rng:NextNumber(-3, 3), rng:NextNumber(-4, 2), rng:NextNumber(-3, 3))
		part({ Name = "Copa", Shape = Enum.PartType.Ball, Size = Vector3.new(s, s, s), Position = top + off, Color = green, Material = M.LeafyGrass, CanCollide = false, CastShadow = true, Parent = m })
	end
	return m
end

-- Oveja de repuesto (mientras Friday no elija una de la Tienda)
local function oveja(parent: Instance, at: Vector3, rng: Random): Model
	local m = Naturaleza.model("Oveja", parent)
	local yaw = CFrame.new(at) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0)
	local function blob(name: string, size: Vector3, cf: CFrame, color: Color3, mat: Enum.Material)
		local p = part({ Name = name, Size = size, CFrame = cf, Color = color, Material = mat, CanCollide = false, Parent = m })
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = p
		return p
	end
	local wool = Color3.fromRGB(232, 228, 218)
	local body = blob("Cuerpo", Vector3.new(2.6, 2.3, 3.6), yaw * CFrame.new(0, 2.4, 0), wool, M.Fabric)
	blob("Cabeza", Vector3.new(1, 1.2, 1.5), yaw * CFrame.new(0, 3, -2.1) * CFrame.Angles(math.rad(-20), 0, 0), Color3.fromRGB(40, 36, 34), M.SmoothPlastic)
	for _, sx in { -0.7, 0.7 } do
		for _, sz in { -1.1, 1.1 } do
			part({ Name = "Pata", Size = Vector3.new(0.35, 1.5, 0.35), CFrame = yaw * CFrame.new(sx, 0.75, sz), Color = Color3.fromRGB(40, 36, 34), Material = M.SmoothPlastic, CanCollide = false, Parent = m })
		end
	end
	m.PrimaryPart = body
	return m
end

----------------------------------------------------------------------------
-- Puerto: muelle de madera y barcas
----------------------------------------------------------------------------

local function muelle(parent: Instance, z0: number, length: number)
	local m = Naturaleza.model("Muelle", parent)
	local deckY = 2.6
	local wood = Color3.fromRGB(108, 88, 68)
	part({ Name = "Tablas", Size = Vector3.new(8, 0.6, length), CFrame = CFrame.new(O + Vector3.new(PIER_X, deckY, z0 + length / 2)), Color = wood, Material = M.WoodPlanks, Parent = m })
	for z = z0 + 2, z0 + length - 1, 6 do
		for _, sx in { -3.6, 3.6 } do
			part({ Name = "Poste", Shape = Enum.PartType.Cylinder, Size = Vector3.new(16, 1, 1), CFrame = CFrame.new(O + Vector3.new(PIER_X + sx, deckY - 7, z)) * CFrame.Angles(0, 0, math.rad(90)), Color = Color3.fromRGB(70, 58, 46), Material = M.Wood, Parent = m })
		end
	end
	-- Bolardos y alguna caja de pescado
	for _, z in { z0 + 14, z0 + length - 4 } do
		part({ Name = "Bolardo", Shape = Enum.PartType.Cylinder, Size = Vector3.new(1.4, 0.9, 0.9), CFrame = CFrame.new(O + Vector3.new(PIER_X + 3.2, deckY + 1, z)) * CFrame.Angles(0, 0, math.rad(90)), Color = Color3.fromRGB(40, 40, 42), Material = M.Metal, Parent = m })
	end
	part({ Name = "Caja", Size = Vector3.new(2.4, 1.4, 1.8), CFrame = CFrame.new(O + Vector3.new(PIER_X - 2.4, deckY + 1, z0 + 9)) * CFrame.Angles(0, 0.3, 0), Color = Color3.fromRGB(150, 120, 80), Material = M.WoodPlanks, Parent = m })
	return deckY
end

local function barca(parent: Instance, cf: CFrame, color: Color3)
	local m = Naturaleza.model("Barca", parent)
	part({ Name = "Casco", Size = Vector3.new(4.4, 1.8, 10), CFrame = cf * CFrame.new(0, 0.6, 0), Color = color, Material = M.WoodPlanks, Parent = m })
	for _, s in { -1, 1 } do
		local w = Instance.new("WedgePart")
		w.Name = "Proa"
		w.Anchored = true
		w.Size = Vector3.new(2.2, 1.8, 3)
		w.CFrame = cf * CFrame.new(s * 1.1, 0.6, -6.5) * CFrame.Angles(0, math.rad(s * 0), 0)
		w.Color = color
		w.Material = M.WoodPlanks
		w.Parent = m
	end
	part({ Name = "Borda", Size = Vector3.new(4.6, 0.3, 10.2), CFrame = cf * CFrame.new(0, 1.6, 0), Color = TRIM, Material = M.Wood, Parent = m })
	part({ Name = "Banco", Size = Vector3.new(4, 0.3, 1.2), CFrame = cf * CFrame.new(0, 1.2, 1), Color = Color3.fromRGB(120, 96, 70), Material = M.Wood, Parent = m })
	return m
end

----------------------------------------------------------------------------

function NuevoAsgardWorld.build()
	if workspace:FindFirstChild("NuevoAsgard") then
		return -- ya está guardado en el lugar (decorado a mano): se respeta
	end
	local root = Instance.new("Folder")
	root.Name = "NuevoAsgard"
	root.Parent = workspace
	local plants = Instance.new("Folder")
	plants.Name = "Vegetacion"
	plants.Parent = root
	local town = Instance.new("Folder")
	town.Name = "Pueblo"
	town.Parent = root
	local harbour = Instance.new("Folder")
	harbour.Name = "Puerto"
	harbour.Parent = root
	local fauna = Instance.new("Folder")
	fauna.Name = "Fauna"
	fauna.Parent = root

	local rng = Random.new(2019) -- semilla fija: sale siempre igual

	Naturaleza.terreno(O, HALF, -24, 56, sample)

	-- Rocas en la costa
	for _, p in Naturaleza.repartir(rng, 270, 30, 22, function(x, z)
		local h, top = sample(x, z)
		return if (top == M.Slate or top == M.Rock or top == M.Sand) and h > -3 then h else nil
	end) do
		Naturaleza.roca(O + p + Vector3.new(0, rng:NextNumber(-1, 1), 0), rng:NextNumber(3, 6), M.Slate)
	end

	-- Pueblo: dos hileras de casas en la ladera, mirando al puerto (sur)
	for _, row in { { z = 10, n = 6 }, { z = 52, n = 5 } } do
		local span = (row.n - 1) * 30
		for i = 0, row.n - 1 do
			local x = -span / 2 + i * 30 + rng:NextNumber(-3, 3)
			if math.abs(x - VILLAGE.X) < 12 then
				x += if x < VILLAGE.X then -10 else 10 -- dejar libre el camino
			end
			local z = row.z + rng:NextNumber(-4, 4)
			-- apoyar en el punto más alto bajo la casa
			local hi, lo = -math.huge, math.huge
			for _, dx in { -9, 9 } do
				for _, dz in { -6, 6 } do
					local y = groundY(x + dx, z + dz)
					hi, lo = math.max(hi, y), math.min(lo, y)
				end
			end
			local pos = O + Vector3.new(x, hi, z)
			local fromStore = Naturaleza.deTienda("CasasNorte", rng)
			local cf = CFrame.lookAt(pos, pos + Vector3.new(rng:NextNumber(-0.15, 0.15), 0, 1))
			if fromStore then
				fromStore:PivotTo(cf)
				fromStore.Parent = town
			else
				casa(town, cf, rng, hi - lo)
			end
		end
	end

	-- Muelle: empieza donde el camino toca el agua
	local z0 = ROAD_END.Y
	for z = 60, 220, 2 do
		if groundY(PIER_X, z) < 1.5 then
			z0 = z - 6
			break
		end
	end
	local deckY = muelle(harbour, z0, 56)
	local colors = { Color3.fromRGB(40, 70, 110), Color3.fromRGB(150, 40, 36), Color3.fromRGB(230, 226, 214) }
	for i, s in { -1, 1, -1 } do
		local cf = CFrame.new(O + Vector3.new(PIER_X + s * 8, 0, z0 + 16 + i * 12)) * CFrame.Angles(0, math.rad(rng:NextNumber(-8, 8)), 0)
		local fromStore = Naturaleza.deTienda("Barcas", rng)
		if fromStore then
			fromStore:PivotTo(cf)
			fromStore.Parent = harbour
		else
			barca(harbour, cf, colors[i])
		end
	end
	local _ = deckY

	-- Árboles: pinos en las colinas altas, abedules más abajo
	for _, p in Naturaleza.repartir(rng, 230, 90, 12, function(x, z)
		return dryGround(x, z, 4)
	end) do
		local high = p.Y > 22
		local fromStore = Naturaleza.deTienda(if high then "Pinos" else "Abedules", rng)
		if fromStore then
			Naturaleza.colocar(fromStore, plants, O + p, rng)
		elseif high or rng:NextNumber() < 0.35 then
			pino(plants, O + p, rng)
		else
			abedul(plants, O + p, rng)
		end
	end
	for _, p in Naturaleza.repartir(rng, 230, 60, 8, function(x, z)
		return dryGround(x, z, 0)
	end) do
		local fromStore = Naturaleza.deTienda("Plantas", rng)
		if fromStore then
			Naturaleza.colocar(fromStore, plants, O + p, rng, 0.7, 1.3)
		else
			Naturaleza.arbusto(plants, O + p, rng)
		end
	end

	-- Fauna: ovejas en los prados (de la Tienda si las hay, si no de repuesto)
	local animals = {}
	for _, p in Naturaleza.repartir(rng, 200, 8, 25, function(x, z)
		return dryGround(x, z, 8)
	end) do
		local a = Naturaleza.deTienda("FaunaNorte", rng)
		if a then
			Naturaleza.colocar(a, fauna, O + p, rng, 0.95, 1.05)
		else
			a = oveja(fauna, O + p, rng)
		end
		table.insert(animals, a)
	end
	Naturaleza.pasear(animals, O, 200, rng, function(x, z)
		return dryGround(x, z, 8)
	end, 2.5)

	-- Portal de vuelta a la TVA junto a la llegada
	local back = groundPoint(VILLAGE.X + 10, VILLAGE.Y - 22)
	Travel.portal(root, CFrame.lookAt(back, back + Vector3.new(0, 0, 1)), "tva")
end

return NuevoAsgardWorld
