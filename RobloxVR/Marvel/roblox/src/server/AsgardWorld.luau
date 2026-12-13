-- Asgard, parte exterior: isla principal con colinas, playa, lago y una montaña,
-- islotes alrededor, mar, nubes, bosque (pinos, robles y abedules), hierba,
-- flores, arbustos, juncos y rocas, un pueblo de casas de piedra y madera con
-- remates dorados alrededor de una plaza, un muelle con barcas y fauna (cabras,
-- ciervos, aves, peces y mariposas: la animación la hace cada cliente en
-- src/client/Fauna.luau, así el servidor no gasta red en ello).
--
-- Lo difícil (palacio dorado, Bifrost, sala del trono) va aparte, más adelante.
-- Diseño propio con terreno y piezas de Roblox: nada de assets de Marvel.
--
-- Si en ServerStorage hay carpetas ModelosArboles o ModelosCasas con modelos de
-- la Tienda de creadores (sin scripts), se usan en lugar de los de piezas.
local CollectionService = game:GetService("CollectionService")
local ServerStorage = game:GetService("ServerStorage")
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Marvel"):WaitForChild("Config"))

local AsgardWorld = {}

local function zona(id: string)
	for _, z in Config.Zonas do
		if z.id == id then
			return z
		end
	end
	error("Falta la zona " .. id .. " en Config.Zonas")
end

local Z = zona("asgard")
local O: Vector3 = Z.centro -- todo lo de abajo va en coordenadas relativas a este punto
local HALF: number = Z.medio -- medio lado del mar
local SEA = 0 -- altura de la superficie del mar
local SEABED = -22 -- fondo del mar
local CELL = 8 -- tamaño de cada columna de terreno

local rng = Random.new(1121) -- semilla fija: la isla sale siempre igual

-- Islas: x, z = centro; r = radio; base y relieve = altura media y variación
local ISLAS = {
	{ x = 0, z = 0, r = 330, base = 6, relieve = 26, principal = true },
	{ x = 560, z = -260, r = 80, base = 3, relieve = 10 },
	{ x = -560, z = 180, r = 95, base = 3, relieve = 12 },
	{ x = 230, z = 600, r = 60, base = 2, relieve = 8 },
	{ x = -300, z = -560, r = 70, base = 3, relieve = 10 },
}
local MONTE = { x = -130, z = -110, r = 150, alto = 75 }
local LAGO = { x = 120, z = -60, r = 42, nivel = 14 }
local PUEBLO = { x = 0, z = 150, r = 70, nivel = 9 }

---------------------------------------------------------------------------
-- Alturas (pura matemática: sirve igual para el terreno y para colocar cosas)
---------------------------------------------------------------------------
local function lerp(a: number, b: number, t: number): number
	return a + (b - a) * t
end

local function smooth(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

local function dist(x: number, z: number, cx: number, cz: number): number
	return math.sqrt((x - cx) ^ 2 + (z - cz) ^ 2)
end

local function alturaIsla(isla, x: number, z: number): number
	local dx, dz = x - isla.x, z - isla.z
	local d = math.sqrt(dx * dx + dz * dz)
	local ang = math.atan2(dz, dx)
	-- costa irregular: el radio cambia con el ángulo
	local r = isla.r * (1 + 0.18 * math.noise(math.cos(ang) * 1.7 + isla.x * 0.01, math.sin(ang) * 1.7 + isla.z * 0.01, 0.37))
	local t = d / r
	if t >= 1.25 then
		return SEABED
	elseif t >= 1 then
		return lerp(-2, SEABED, smooth((t - 1) / 0.25)) -- plataforma bajo el agua
	end
	local interior = isla.base
		+ isla.relieve * (math.noise(x / 140, z / 140, 1.3) + 0.5)
		+ isla.relieve * 0.35 * math.noise(x / 45, z / 45, 4.1)
	local costa = smooth((1 - t) / 0.3) -- 0 en la orilla, 1 tierra adentro
	local h = lerp(-2, interior, costa)
	if isla.principal then
		-- montaña
		local dm = dist(x, z, MONTE.x, MONTE.z)
		h += MONTE.alto * smooth(1 - dm / MONTE.r) ^ 1.5 * (0.85 + 0.3 * (math.noise(x / 30, z / 30, 9.2) + 0.5))
		-- lago con orilla un poco más alta que el agua
		local dl = dist(x, z, LAGO.x, LAGO.z)
		if dl < LAGO.r then
			h = LAGO.nivel - 1 - 5 * (1 - (dl / LAGO.r) ^ 2)
		elseif dl < LAGO.r + 25 then
			h = lerp(math.max(h, LAGO.nivel + 1.5), h, smooth((dl - LAGO.r) / 25))
		end
		-- explanada del pueblo
		local dp = dist(x, z, PUEBLO.x, PUEBLO.z)
		h = lerp(h, PUEBLO.nivel, smooth((PUEBLO.r + 30 - dp) / 30))
	end
	return h
end

local function altura(x: number, z: number): number
	local h = SEABED
	for _, isla in ISLAS do
		h = math.max(h, alturaIsla(isla, x, z))
	end
	return h
end

local function pendiente(x: number, z: number): number
	local s = 3
	local dx = math.abs(altura(x + s, z) - altura(x - s, z))
	local dz = math.abs(altura(x, z + s) - altura(x, z - s))
	return math.max(dx, dz) / (2 * s)
end

local function enLago(x: number, z: number, margen: number): boolean
	return dist(x, z, LAGO.x, LAGO.z) < LAGO.r + margen
end

local function enPueblo(x: number, z: number, margen: number): boolean
	return dist(x, z, PUEBLO.x, PUEBLO.z) < PUEBLO.r + margen
end

-- La orilla al sur del pueblo (donde va el muelle)
local function orillaSur(): number
	local z = PUEBLO.z + 40
	while altura(PUEBLO.x, z) > 0.5 and z < 600 do
		z += 1
	end
	return z
end

local ORILLA = orillaSur() -- se calcula una vez

local function suelo(x: number, z: number): Vector3
	return O + Vector3.new(x, altura(x, z), z)
end

-- Llegada: lado sur de la plaza, mirando al norte (montaña y lago)
AsgardWorld.SPAWN = CFrame.lookAt(suelo(PUEBLO.x, PUEBLO.z + 30) + Vector3.new(0, 3.5, 0), suelo(PUEBLO.x, PUEBLO.z - 40) + Vector3.new(0, 3.5, 0))

---------------------------------------------------------------------------
-- Piezas
---------------------------------------------------------------------------
local function part(props: { [string]: any }, class: string?): BasePart
	local p = Instance.new(class or "Part") :: BasePart
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.CastShadow = false
	for k, v in props do
		(p :: any)[k] = v
	end
	return p
end

-- Adorno: no choca, no se toca, no lo ven los rayos (más barato en Quest)
local function adorno(props: { [string]: any }): BasePart
	props.CanCollide = false
	props.CanTouch = false
	props.CanQuery = false
	return part(props)
end

local function model(name: string, parent: Instance): Model
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = parent
	return m
end

local function folder(name: string, parent: Instance): Folder
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = parent
	return f
end

local function pick<T>(list: { T }): T
	return list[rng:NextInteger(1, #list)]
end

local function vary(c: Color3, amount: number): Color3
	local k = 1 + rng:NextNumber(-amount, amount)
	return Color3.new(math.clamp(c.R * k, 0, 1), math.clamp(c.G * k, 0, 1), math.clamp(c.B * k, 0, 1))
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

-- Modelo de la Tienda de creadores, escalado para ocupar `tam` studs de alto.
local function modeloTienda(carpeta: string, parent: Instance, cf: CFrame, tam: number): Model?
	local f = ServerStorage:FindFirstChild(carpeta)
	local list = f and f:GetChildren() or {}
	if #list == 0 then
		return nil
	end
	local m = (list[rng:NextInteger(1, #list)] :: Model):Clone()
	local _, size = m:GetBoundingBox()
	m:ScaleTo(m:GetScale() * tam / math.max(size.Y, 0.1))
	local box, s2 = m:GetBoundingBox()
	m:PivotTo(cf * CFrame.new(0, s2.Y / 2 - (box.Position.Y - m:GetPivot().Position.Y), 0))
	m.Parent = parent
	return m
end

local GOLD = Color3.fromRGB(212, 168, 70)
local BARK = Color3.fromRGB(86, 62, 44)
local DARKWOOD = Color3.fromRGB(70, 48, 34)
local STONE = Color3.fromRGB(122, 118, 110)

---------------------------------------------------------------------------
-- Terreno, agua y cielo
---------------------------------------------------------------------------
local function material(x: number, z: number, h: number): Enum.Material
	if h < 3.2 then
		return Enum.Material.Sand
	end
	if enLago(x, z, 0) then
		return Enum.Material.Mud
	end
	local dp = dist(x, z, PUEBLO.x, PUEBLO.z)
	if dp < 22 then
		return Enum.Material.Cobblestone -- plaza
	end
	if math.abs(x - PUEBLO.x) < 4 and z > PUEBLO.z and z < ORILLA then
		return Enum.Material.Ground -- camino al muelle
	end
	local s = pendiente(x, z)
	if s > 0.8 or h > 68 then
		return Enum.Material.Rock
	elseif s > 0.55 then
		return Enum.Material.Ground
	end
	if math.noise(x / 60, z / 60, 7.7) > 0.2 then
		return Enum.Material.LeafyGrass
	end
	return Enum.Material.Grass
end

local function construirTerreno()
	local T = workspace.Terrain
	-- Mar y fondo, en baldosas para no pedir una región gigante de golpe
	local TILE = HALF / 2.5
	for tx = -HALF, HALF - 1, TILE do
		for tz = -HALF, HALF - 1, TILE do
			local cx, cz = O.X + tx + TILE / 2, O.Z + tz + TILE / 2
			T:FillBlock(CFrame.new(cx, SEABED - 4, cz), Vector3.new(TILE, 8, TILE), Enum.Material.Sand)
			T:FillBlock(CFrame.new(cx, (SEABED + SEA) / 2, cz), Vector3.new(TILE, SEA - SEABED, TILE), Enum.Material.Water)
		end
		task.wait()
	end
	-- Islas: una columna por celda (roca debajo y la capa de superficie arriba)
	local n = 0
	for gx = -HALF, HALF - CELL, CELL do
		for gz = -HALF, HALF - CELL, CELL do
			local x, z = gx + CELL / 2, gz + CELL / 2
			local h = altura(x, z)
			if h > SEABED + 0.3 then
				local wx, wz = O.X + x, O.Z + z
				local capa = math.max(SEABED, h - 4)
				if capa - SEABED > 0.1 then
					T:FillBlock(CFrame.new(wx, (SEABED + capa) / 2, wz), Vector3.new(CELL, capa - SEABED, CELL), Enum.Material.Rock)
				end
				if h - capa > 0.1 then
					local mat = material(x, z, h)
					T:FillBlock(CFrame.new(wx, (capa + h) / 2, wz), Vector3.new(CELL, h - capa, CELL), mat)
				end
				if enLago(x, z, 0) and h < LAGO.nivel then
					T:FillBlock(CFrame.new(wx, (h + LAGO.nivel) / 2, wz), Vector3.new(CELL, LAGO.nivel - h, CELL), Enum.Material.Water)
				end
				n += 1
				if n % 300 == 0 then
					task.wait()
				end
			end
		end
	end

	-- Agua: mar claro, olas suaves
	T.WaterColor = Color3.fromRGB(38, 112, 128)
	T.WaterWaveSize = 0.12
	T.WaterWaveSpeed = 9
	T.WaterReflectance = 0.6
	T.WaterTransparency = 0.45
	pcall(function()
		(T :: any).Decoration = true -- briznas de hierba animadas sobre Grass
	end)
	T:SetMaterialColor(Enum.Material.Grass, Color3.fromRGB(92, 138, 62))
	T:SetMaterialColor(Enum.Material.LeafyGrass, Color3.fromRGB(110, 140, 70))
	T:SetMaterialColor(Enum.Material.Sand, Color3.fromRGB(214, 196, 150))
	T:SetMaterialColor(Enum.Material.Cobblestone, Color3.fromRGB(150, 142, 128))

	-- Nubes (el cliente solo las enseña dentro de Asgard: src/client/Ambiente.luau)
	local clouds = T:FindFirstChildOfClass("Clouds") or Instance.new("Clouds")
	clouds.Cover = 0.55
	clouds.Density = 0.45
	clouds.Color = Color3.fromRGB(255, 246, 232)
	clouds.Parent = T
end

---------------------------------------------------------------------------
-- Vegetación
---------------------------------------------------------------------------
local LEAVES = { Color3.fromRGB(58, 98, 52), Color3.fromRGB(72, 112, 56), Color3.fromRGB(88, 120, 60), Color3.fromRGB(64, 104, 70) }
local PINE = { Color3.fromRGB(40, 72, 50), Color3.fromRGB(46, 80, 56), Color3.fromRGB(36, 64, 46) }
local FLOWERS = { Color3.fromRGB(240, 220, 90), Color3.fromRGB(230, 90, 110), Color3.fromRGB(160, 120, 220), Color3.fromRGB(250, 250, 245), Color3.fromRGB(240, 150, 60) }

local function pino(parent: Instance, at: Vector3, s: number)
	local m = model("Pino", parent)
	local trunkH = 9 * s
	part({ Name = "Tronco", Shape = Enum.PartType.Cylinder, Size = Vector3.new(trunkH + 1, 1.1 * s, 1.1 * s), CFrame = CFrame.new(at + Vector3.new(0, trunkH / 2 - 0.5, 0)) * CFrame.Angles(0, 0, math.rad(90)), Color = vary(BARK, 0.1), Material = Enum.Material.Wood, Parent = m })
	local color = pick(PINE)
	-- Pisos de ramas cada vez más estrechos (silueta de abeto)
	for i = 0, 4 do
		local w = (8.5 - i * 1.6) * s
		local y = (3 + i * 2.6) * s
		local p = adorno({ Name = "Ramas", Shape = Enum.PartType.Cylinder, Size = Vector3.new(2.4 * s, w, w), CFrame = CFrame.new(at + Vector3.new(0, y, 0)) * CFrame.Angles(0, rng:NextNumber(0, 6.28), math.rad(90)), Color = vary(color, 0.08), Material = Enum.Material.Grass, Parent = m })
		p.CastShadow = true
	end
	adorno({ Name = "Punta", Size = Vector3.new(0.8 * s, 2.2 * s, 0.8 * s), CFrame = CFrame.new(at + Vector3.new(0, (3 + 5 * 2.6) * s - 0.6 * s, 0)), Color = color, Material = Enum.Material.Grass, Parent = m })
end

local function roble(parent: Instance, at: Vector3, s: number)
	local m = model("Roble", parent)
	local trunkH = 7 * s
	part({ Name = "Tronco", Shape = Enum.PartType.Cylinder, Size = Vector3.new(trunkH, 1.7 * s, 1.7 * s), CFrame = CFrame.new(at + Vector3.new(0, trunkH / 2 - 0.3, 0)) * CFrame.Angles(0, 0, math.rad(90)), Color = vary(BARK, 0.1), Material = Enum.Material.Wood, Parent = m })
	for _, a in { 0.5, 2.6, 4.6 } do
		local dir = CFrame.Angles(0, a + rng:NextNumber(-0.4, 0.4), 0)
		adorno({ Name = "Rama", Size = Vector3.new(0.7 * s, 0.7 * s, 4 * s), CFrame = CFrame.new(at + Vector3.new(0, trunkH * 0.8, 0)) * dir * CFrame.Angles(math.rad(35), 0, 0) * CFrame.new(0, 0, -1.6 * s), Color = BARK, Material = Enum.Material.Wood, Parent = m })
	end
	local color = pick(LEAVES)
	for i = 1, 5 do
		local off = if i == 1 then Vector3.new(0, 2.5, 0) else Vector3.new(rng:NextNumber(-3, 3), rng:NextNumber(0, 2), rng:NextNumber(-3, 3))
		local d = rng:NextNumber(5.5, 7.5) * s
		local p = adorno({ Name = "Copa", Shape = Enum.PartType.Ball, Size = Vector3.one * d, Position = at + Vector3.new(0, trunkH + 1.5 * s, 0) + off * s, Color = vary(color, 0.1), Material = Enum.Material.LeafyGrass, Parent = m })
		p.CastShadow = true
	end
end

local function abedul(parent: Instance, at: Vector3, s: number)
	local m = model("Abedul", parent)
	local trunkH = 10 * s
	part({ Name = "Tronco", Shape = Enum.PartType.Cylinder, Size = Vector3.new(trunkH, 0.8 * s, 0.8 * s), CFrame = CFrame.new(at + Vector3.new(0, trunkH / 2 - 0.3, 0)) * CFrame.Angles(0, 0, math.rad(90)), Color = Color3.fromRGB(228, 226, 216), Material = Enum.Material.SmoothPlastic, Parent = m })
	for i = 1, 3 do
		adorno({ Name = "Marca", Size = Vector3.new(0.85 * s, 0.25, 0.4 * s), CFrame = CFrame.new(at + Vector3.new(0, i * 2.4 * s, 0)) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0), Color = Color3.fromRGB(40, 38, 36), Material = Enum.Material.SmoothPlastic, Parent = m })
	end
	local color = Color3.fromRGB(128, 160, 70)
	for i = 1, 3 do
		local p = adorno({ Name = "Copa", Shape = Enum.PartType.Ball, Size = Vector3.one * rng:NextNumber(3.5, 5) * s, Position = at + Vector3.new(rng:NextNumber(-1.2, 1.2) * s, trunkH - 1 + i * 1.3 * s, rng:NextNumber(-1.2, 1.2) * s), Color = vary(color, 0.1), Material = Enum.Material.LeafyGrass, Parent = m })
		p.CastShadow = true
	end
end

local function arbusto(parent: Instance, at: Vector3)
	local m = model("Arbusto", parent)
	local color = pick(LEAVES)
	for _ = 1, 3 do
		local d = rng:NextNumber(2, 3.4)
		adorno({ Name = "Hojas", Shape = Enum.PartType.Ball, Size = Vector3.one * d, Position = at + Vector3.new(rng:NextNumber(-1.2, 1.2), d * 0.3, rng:NextNumber(-1.2, 1.2)), Color = vary(color, 0.12), Material = Enum.Material.LeafyGrass, Parent = m })
	end
end

local function flores(parent: Instance, at: Vector3)
	local m = model("Flores", parent)
	local color = pick(FLOWERS)
	for _ = 1, 4 do
		local p = at + Vector3.new(rng:NextNumber(-1.5, 1.5), 0, rng:NextNumber(-1.5, 1.5))
		local h = rng:NextNumber(0.8, 1.4)
		adorno({ Name = "Tallo", Size = Vector3.new(0.12, h, 0.12), Position = p + Vector3.new(0, h / 2 - 0.2, 0), Color = Color3.fromRGB(70, 120, 50), Material = Enum.Material.Grass, Parent = m })
		adorno({ Name = "Flor", Shape = Enum.PartType.Ball, Size = Vector3.one * rng:NextNumber(0.45, 0.65), Position = p + Vector3.new(0, h - 0.2, 0), Color = vary(color, 0.08), Material = Enum.Material.SmoothPlastic, Parent = m })
	end
end

local function roca(parent: Instance, at: Vector3, s: number)
	local p = part({ Name = "Roca", Size = Vector3.new(rng:NextNumber(3, 6), rng:NextNumber(2, 4), rng:NextNumber(3, 6)) * s, CFrame = CFrame.new(at) * CFrame.Angles(rng:NextNumber(-0.4, 0.4), rng:NextNumber(0, 6.28), rng:NextNumber(-0.4, 0.4)), Color = vary(Color3.fromRGB(110, 108, 104), 0.12), Material = pick({ Enum.Material.Rock, Enum.Material.Slate, Enum.Material.Basalt }), Parent = parent })
	p.CastShadow = true
end

local function junco(parent: Instance, at: Vector3)
	local h = rng:NextNumber(2.5, 4)
	adorno({ Name = "Junco", Size = Vector3.new(0.15, h, 0.15), CFrame = CFrame.new(at + Vector3.new(0, h / 2 - 0.5, 0)) * CFrame.Angles(rng:NextNumber(-0.15, 0.15), 0, rng:NextNumber(-0.15, 0.15)), Color = Color3.fromRGB(120, 130, 70), Material = Enum.Material.Grass, Parent = parent })
end

-- Punto al azar en alguna isla, y si sirve para plantar algo
local function puntoAlAzar(): (number, number)
	local isla = if rng:NextNumber() < 0.8 then ISLAS[1] else ISLAS[rng:NextInteger(2, #ISLAS)]
	local a, r = rng:NextNumber(0, math.pi * 2), isla.r * math.sqrt(rng:NextNumber())
	return isla.x + math.cos(a) * r, isla.z + math.sin(a) * r
end

local function sirve(x: number, z: number, minH: number, maxPend: number): boolean
	local h = altura(x, z)
	if h < minH or h > 70 or enLago(x, z, 6) or enPueblo(x, z, 12) then
		return false
	end
	if math.abs(x - PUEBLO.x) < 7 and z > PUEBLO.z then
		return false -- camino al muelle
	end
	return pendiente(x, z) < maxPend
end

local function construirVegetacion(root: Instance)
	local bosque = folder("Bosque", root)
	local plantados, intentos = 0, 0
	while plantados < 200 and intentos < 4000 do
		intentos += 1
		local x, z = puntoAlAzar()
		-- los árboles se agrupan en bosquecillos
		if math.noise(x / 90, z / 90, 2.2) > -0.08 and sirve(x, z, 4, 0.6) then
			local at = suelo(x, z)
			local s = rng:NextNumber(0.85, 1.3)
			local h = altura(x, z)
			local cf = CFrame.new(at) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0)
			if not modeloTienda("ModelosArboles", bosque, cf, 16 * s) then
				local k = rng:NextNumber()
				if h > 35 or k < 0.5 then
					pino(bosque, at, s)
				elseif k < 0.82 then
					roble(bosque, at, s)
				else
					abedul(bosque, at, s)
				end
			end
			plantados += 1
			if plantados % 25 == 0 then
				task.wait()
			end
		end
	end

	local plantas = folder("Plantas", root)
	for _ = 1, 60 do
		local x, z = puntoAlAzar()
		if sirve(x, z, 3.5, 0.6) then
			arbusto(plantas, suelo(x, z))
		end
	end
	-- Flores en prados (fuera de los bosques)
	local n = 0
	for _ = 1, 600 do
		local x, z = puntoAlAzar()
		if math.noise(x / 90, z / 90, 2.2) < 0 and sirve(x, z, 4, 0.45) then
			flores(plantas, suelo(x, z))
			n += 1
			if n >= 110 then
				break
			end
		end
	end
	-- Juncos alrededor del lago
	for _ = 1, 45 do
		local a = rng:NextNumber(0, math.pi * 2)
		local r = LAGO.r + rng:NextNumber(-4, 3)
		local x, z = LAGO.x + math.cos(a) * r, LAGO.z + math.sin(a) * r
		junco(plantas, suelo(x, z))
	end

	local rocas = folder("Rocas", root)
	for _ = 1, 70 do
		local x, z = puntoAlAzar()
		local h = altura(x, z)
		if h > 0.5 and not enPueblo(x, z, 8) and not enLago(x, z, 2) then
			roca(rocas, suelo(x, z), if h > 40 then rng:NextNumber(1.2, 2.4) else rng:NextNumber(0.6, 1.3))
		end
	end
end

---------------------------------------------------------------------------
-- Pueblo
---------------------------------------------------------------------------
local WALLS = { Color3.fromRGB(196, 176, 142), Color3.fromRGB(176, 150, 112), Color3.fromRGB(150, 120, 90) }
local ROOFS = { Color3.fromRGB(70, 52, 40), Color3.fromRGB(78, 86, 96), Color3.fromRGB(92, 60, 44) }

-- Casa con la puerta mirando a -Z de `cf` (cf = centro de la casa a ras de suelo)
local function casa(parent: Instance, cf: CFrame, w: number, d: number, conLuz: boolean)
	if modeloTienda("ModelosCasas", parent, cf, 16) then
		return
	end
	local m = model("Casa", parent)
	local H, T = 10, 1
	local DW, DH = 4.5, 7.5
	local wall = pick(WALLS)
	local roofC = pick(ROOFS)
	local function p(props)
		props.Parent = m
		local x = part(props)
		x.CastShadow = true
		return x
	end
	p({ Name = "Cimiento", Size = Vector3.new(w + 1.2, 4, d + 1.2), CFrame = cf * CFrame.new(0, -1, 0), Color = STONE, Material = Enum.Material.Cobblestone })
	p({ Name = "Suelo", Size = Vector3.new(w - 1, 0.2, d - 1), CFrame = cf * CFrame.new(0, 1.1, 0), Color = Color3.fromRGB(120, 86, 58), Material = Enum.Material.WoodPlanks })
	local y = 1 + H / 2
	-- Paredes (la de delante con hueco de puerta)
	p({ Name = "Pared", Size = Vector3.new(w, H, T), CFrame = cf * CFrame.new(0, y, d / 2 - T / 2), Color = wall, Material = Enum.Material.Plaster })
	for _, s in { -1, 1 } do
		p({ Name = "Pared", Size = Vector3.new(T, H, d - 2 * T), CFrame = cf * CFrame.new(s * (w / 2 - T / 2), y, 0), Color = wall, Material = Enum.Material.Plaster })
		local segW = (w - DW) / 2
		p({ Name = "Pared", Size = Vector3.new(segW, H, T), CFrame = cf * CFrame.new(s * (DW / 2 + segW / 2), y, -d / 2 + T / 2), Color = wall, Material = Enum.Material.Plaster })
	end
	p({ Name = "Dintel", Size = Vector3.new(DW, H - DH, T), CFrame = cf * CFrame.new(0, 1 + DH + (H - DH) / 2, -d / 2 + T / 2), Color = wall, Material = Enum.Material.Plaster })
	p({ Name = "MarcoPuerta", Size = Vector3.new(DW + 1, 0.6, T + 0.4), CFrame = cf * CFrame.new(0, 1 + DH + 0.3, -d / 2 + T / 2), Color = DARKWOOD, Material = Enum.Material.Wood })
	-- Entramado de madera: postes en las esquinas y viga a media altura
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			p({ Name = "Poste", Size = Vector3.new(1.3, H, 1.3), CFrame = cf * CFrame.new(sx * w / 2, y, sz * d / 2), Color = DARKWOOD, Material = Enum.Material.Wood })
		end
	end
	p({ Name = "Viga", Size = Vector3.new(w + 0.4, 0.7, d + 0.4), CFrame = cf * CFrame.new(0, 1 + H - 0.35, 0), Color = DARKWOOD, Material = Enum.Material.Wood })
	-- Ventanas con luz cálida en los laterales
	for _, s in { -1, 1 } do
		for _, z in { -d / 4, d / 4 } do
			p({ Name = "Ventana", Size = Vector3.new(T + 0.2, 2.6, 2.4), CFrame = cf * CFrame.new(s * (w / 2 - T / 2), 1 + 5.2, z), Color = Color3.fromRGB(255, 196, 120), Material = Enum.Material.Glass, Transparency = 0.25 })
			p({ Name = "Contraventana", Size = Vector3.new(0.2, 2.8, 1.3), CFrame = cf * CFrame.new(s * (w / 2 + 0.15), 1 + 5.2, z - 1.9), Color = Color3.fromRGB(60, 90, 110), Material = Enum.Material.WoodPlanks })
		end
	end
	-- Tejado a dos aguas con cumbrera dorada y remates cruzados
	local roofH = d * 0.5
	local ov = 1.5
	for _, s in { -1, 1 } do
		local wedge = part({ Name = "Tejado", Size = Vector3.new(w + 2, roofH, d / 2 + ov), CFrame = cf * CFrame.new(0, 1 + H + roofH / 2, s * (d / 2 + ov) / 2) * CFrame.Angles(0, if s > 0 then math.pi else 0, 0), Color = roofC, Material = Enum.Material.WoodPlanks, Parent = m }, "WedgePart")
		wedge.CastShadow = true
	end
	local top = 1 + H + roofH
	p({ Name = "Cumbrera", Size = Vector3.new(w + 2.4, 0.6, 0.9), CFrame = cf * CFrame.new(0, top, 0), Color = GOLD, Material = Enum.Material.Metal, Reflectance = 0.15 })
	for _, sx in { -1, 1 } do
		for _, r in { -0.5, 0.5 } do
			p({ Name = "Remate", Size = Vector3.new(0.4, 3, 0.4), CFrame = cf * CFrame.new(sx * (w / 2 + 1.1), top + 0.9, 0) * CFrame.Angles(r, 0, 0), Color = GOLD, Material = Enum.Material.Metal })
		end
	end
	p({ Name = "Chimenea", Size = Vector3.new(2, roofH + 3, 2), CFrame = cf * CFrame.new(w / 4, 1 + H + (roofH + 3) / 2, d / 4), Color = STONE, Material = Enum.Material.Brick })
	-- Dentro: mesa, dos bancos y el hogar
	p({ Name = "Mesa", Size = Vector3.new(4, 0.4, 2.4), CFrame = cf * CFrame.new(0, 1.2 + 2.6, 1), Color = Color3.fromRGB(120, 84, 54), Material = Enum.Material.Wood })
	p({ Name = "PataMesa", Size = Vector3.new(0.6, 2.6, 0.6), CFrame = cf * CFrame.new(0, 1.2 + 1.3, 1), Color = DARKWOOD, Material = Enum.Material.Wood })
	for _, s in { -1, 1 } do
		p({ Name = "Banco", Size = Vector3.new(4, 0.4, 0.9), CFrame = cf * CFrame.new(0, 1.2 + 1.6, 1 + s * 2), Color = DARKWOOD, Material = Enum.Material.Wood })
	end
	local hogar = p({ Name = "Hogar", Size = Vector3.new(3, 1.2, 2), CFrame = cf * CFrame.new(w / 4, 1.8, d / 2 - 2.2), Color = STONE, Material = Enum.Material.Slate })
	if conLuz then
		local brasas = p({ Name = "Brasas", Size = Vector3.new(2, 0.3, 1.2), CFrame = hogar.CFrame * CFrame.new(0, 0.7, 0), Color = Color3.fromRGB(255, 120, 40), Material = Enum.Material.Neon })
		local light = Instance.new("PointLight")
		light.Range = 16
		light.Brightness = 1.6
		light.Color = Color3.fromRGB(255, 160, 80)
		light.Shadows = false
		light.Parent = brasas
	end
end

local function brasero(parent: Instance, at: Vector3)
	local m = model("Brasero", parent)
	part({ Name = "Pie", Shape = Enum.PartType.Cylinder, Size = Vector3.new(4, 0.6, 0.6), CFrame = CFrame.new(at + Vector3.new(0, 2, 0)) * CFrame.Angles(0, 0, math.rad(90)), Color = GOLD, Material = Enum.Material.Metal, Parent = m })
	local cuenco = part({ Name = "Cuenco", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.8, 2.4, 2.4), CFrame = CFrame.new(at + Vector3.new(0, 4.2, 0)) * CFrame.Angles(0, 0, math.rad(90)), Color = GOLD, Material = Enum.Material.Metal, Parent = m })
	local fire = Instance.new("Fire")
	fire.Size = 3
	fire.Heat = 6
	fire.Color = Color3.fromRGB(255, 150, 60)
	fire.SecondaryColor = Color3.fromRGB(255, 220, 120)
	fire.Parent = cuenco
	local light = Instance.new("PointLight")
	light.Range = 18
	light.Brightness = 1.4
	light.Color = Color3.fromRGB(255, 170, 90)
	light.Parent = cuenco
end

local function pozo(parent: Instance, at: Vector3)
	local m = model("Pozo", parent)
	part({ Name = "Brocal", Shape = Enum.PartType.Cylinder, Size = Vector3.new(3, 7, 7), CFrame = CFrame.new(at + Vector3.new(0, 1.2, 0)) * CFrame.Angles(0, 0, math.rad(90)), Color = STONE, Material = Enum.Material.Cobblestone, Parent = m })
	part({ Name = "Agua", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.2, 5.6, 5.6), CFrame = CFrame.new(at + Vector3.new(0, 2.4, 0)) * CFrame.Angles(0, 0, math.rad(90)), Color = Color3.fromRGB(40, 100, 120), Material = Enum.Material.Glass, Transparency = 0.2, CanCollide = false, Parent = m })
	for _, s in { -1, 1 } do
		part({ Name = "Poste", Size = Vector3.new(0.6, 7, 0.6), Position = at + Vector3.new(s * 3, 5, 0), Color = DARKWOOD, Material = Enum.Material.Wood, Parent = m })
	end
	for _, s in { -1, 1 } do
		part({ Name = "Tejadillo", Size = Vector3.new(7.6, 0.4, 3), CFrame = CFrame.new(at + Vector3.new(0, 8.8, s * 1.2)) * CFrame.Angles(s * math.rad(28), 0, 0), Color = ROOFS[1], Material = Enum.Material.WoodPlanks, Parent = m })
	end
	part({ Name = "Cumbrera", Size = Vector3.new(7.8, 0.4, 0.6), Position = at + Vector3.new(0, 9.5, 0), Color = GOLD, Material = Enum.Material.Metal, Parent = m })
end

local function muelle(parent: Instance)
	local m = model("Muelle", parent)
	local z0 = ORILLA - 10
	local len = 50
	local x = PUEBLO.x
	part({ Name = "Tablas", Size = Vector3.new(6, 0.6, len), Position = O + Vector3.new(x, SEA + 2, z0 + len / 2), Color = Color3.fromRGB(122, 92, 64), Material = Enum.Material.WoodPlanks, Parent = m })
	for z = z0 + 4, z0 + len, 8 do
		for _, s in { -1, 1 } do
			part({ Name = "Pilote", Shape = Enum.PartType.Cylinder, Size = Vector3.new(12, 0.9, 0.9), CFrame = CFrame.new(O + Vector3.new(x + s * 3.2, SEA - 3.5, z)) * CFrame.Angles(0, 0, math.rad(90)), Color = DARKWOOD, Material = Enum.Material.Wood, Parent = m })
		end
	end
	-- Barcas amarradas (el cliente las mece: etiqueta Fauna, Tipo "flotante")
	for i, s in { -1, 1 } do
		local b = model("Barca", parent)
		local cf = CFrame.new(O + Vector3.new(x + s * 9, SEA + 0.4, z0 + 18 + i * 14))
		local hull = Color3.fromRGB(110, 76, 50)
		part({ Name = "Fondo", Size = Vector3.new(4, 1, 12), CFrame = cf, Color = hull, Material = Enum.Material.WoodPlanks, Parent = b })
		for _, sx in { -1, 1 } do
			part({ Name = "Borda", Size = Vector3.new(0.5, 1.8, 12), CFrame = cf * CFrame.new(sx * 2.1, 0.8, 0) * CFrame.Angles(0, 0, sx * math.rad(-14)), Color = hull, Material = Enum.Material.WoodPlanks, Parent = b })
		end
		for _, sz in { -1, 1 } do
			part({ Name = "Proa", Size = Vector3.new(3.6, 1.8, 2.6), CFrame = cf * CFrame.new(0, 0.8, sz * 6.6) * CFrame.Angles(0, if sz > 0 then math.pi else 0, 0), Color = hull, Material = Enum.Material.WoodPlanks, Parent = b }, "WedgePart")
		end
		part({ Name = "Mastil", Size = Vector3.new(0.4, 10, 0.4), CFrame = cf * CFrame.new(0, 5.5, -1), Color = DARKWOOD, Material = Enum.Material.Wood, Parent = b })
		adorno({ Name = "Vela", Size = Vector3.new(0.1, 6, 5), CFrame = cf * CFrame.new(0.3, 6.5, 1.6), Color = Color3.fromRGB(236, 226, 200), Material = Enum.Material.Fabric, Parent = b })
		part({ Name = "Remate", Size = Vector3.new(0.4, 2.4, 0.4), CFrame = cf * CFrame.new(0, 2.4, -7.2) * CFrame.Angles(math.rad(-25), 0, 0), Color = GOLD, Material = Enum.Material.Metal, Parent = b })
		b.WorldPivot = cf
		b:SetAttribute("Tipo", "flotante")
		CollectionService:AddTag(b, "Fauna")
	end
end

local function portal(parent: Instance, at: CFrame, radius: number, destino: string, texto: string)
	local m = model("Portal_" .. destino, parent)
	local segments = 24
	for i = 1, segments do
		local a = (i / segments) * math.pi * 2
		part({ Name = "Aro", Size = Vector3.new(0.6, 0.6, 2 * math.pi * radius / segments + 0.1), CFrame = at * CFrame.new(0, radius + 0.5, 0) * CFrame.Angles(0, 0, a) * CFrame.new(radius, 0, 0) * CFrame.Angles(math.rad(90), 0, 0), Color = Color3.fromRGB(255, 140, 40), Material = Enum.Material.Neon, CanCollide = false, Parent = m })
	end
	local core = part({ Name = "Nucleo", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.2, radius * 2 - 0.6, radius * 2 - 0.6), CFrame = at * CFrame.new(0, radius + 0.5, 0) * CFrame.Angles(0, math.rad(90), 0), Color = Color3.fromRGB(255, 170, 80), Material = Enum.Material.ForceField, CanCollide = false, Parent = m })
	core:SetAttribute("PortalTo", destino)
	CollectionService:AddTag(core, "Portal")
	local sign = part({ Name = "Cartel", Size = Vector3.new(radius * 1.8, 1.6, 0.3), CFrame = at * CFrame.new(0, radius * 2 + 2.2, 0), Color = DARKWOOD, Material = Enum.Material.Wood, Parent = m })
	label(sign, Enum.NormalId.Back, texto, Color3.fromRGB(255, 190, 120))
	return m
end

local function construirPueblo(root: Instance)
	local pueblo = folder("Pueblo", root)
	local V = suelo(PUEBLO.x, PUEBLO.z)
	pozo(pueblo, V)
	for _, a in { 45, 135, 225, 315 } do
		local r = math.rad(a)
		brasero(pueblo, suelo(PUEBLO.x + math.cos(r) * 16, PUEBLO.z + math.sin(r) * 16))
	end
	-- Dos anillos de casas mirando a la plaza; se dejan libres el sur (camino al
	-- muelle) y el oeste (portal de vuelta a la TVA).
	local casas = folder("Casas", pueblo)
	local anillos = {
		{ r = 40, angulos = { 40, 80, 120, 160, 200, 320 } },
		{ r = 64, angulos = { 30, 60, 95, 130, 165, 205, 300, 335 } },
	}
	local i = 0
	for _, anillo in anillos do
		for _, deg in anillo.angulos do
			i += 1
			-- ángulo 0 = sur (+Z), 90 = este (+X)
			local r = math.rad(deg)
			local x, z = PUEBLO.x + math.sin(r) * anillo.r, PUEBLO.z + math.cos(r) * anillo.r
			local at = suelo(x, z)
			casa(casas, CFrame.lookAt(at, Vector3.new(V.X, at.Y, V.Z)), rng:NextInteger(12, 16), rng:NextInteger(11, 14), i % 2 == 0)
		end
		task.wait()
	end
	muelle(pueblo)
	-- Portal de vuelta a la TVA al oeste de la plaza, mirando a la plaza
	local pAt = suelo(PUEBLO.x - 30, PUEBLO.z)
	portal(pueblo, CFrame.lookAt(pAt, Vector3.new(V.X, pAt.Y, V.Z)), 5, "tva", "TVA")
end

---------------------------------------------------------------------------
-- Fauna (solo se coloca: la mueve el cliente)
---------------------------------------------------------------------------
local function etiquetar(m: Model, tipo: string, centro: Vector3, radio: number, extra: { [string]: any }?)
	m:SetAttribute("Tipo", tipo)
	m:SetAttribute("Centro", centro)
	m:SetAttribute("Radio", radio)
	for k, v in extra or {} do
		m:SetAttribute(k, v)
	end
	pcall(function()
		m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	end)
	CollectionService:AddTag(m, "Fauna")
end

-- Cuadrúpedo (cabra o ciervo). El pivote queda a ras de suelo y mira a -Z.
local function cuadrupedo(parent: Instance, at: Vector3, nombre: string, pelo: Color3, cuernos: Color3, astas: boolean): Model
	local m = model(nombre, parent)
	local cf = CFrame.new(at) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0)
	local function p(props)
		props.Parent = m
		props.CanCollide = false
		props.CanQuery = false
		return part(props)
	end
	p({ Name = "Cuerpo", Size = Vector3.new(1.5, 1.5, 2.8), CFrame = cf * CFrame.new(0, 2.5, 0), Color = pelo, Material = Enum.Material.Fabric })
	for _, sx in { -0.5, 0.5 } do
		for _, sz in { -1, 1 } do
			p({ Name = "Pata", Size = Vector3.new(0.35, 1.9, 0.35), CFrame = cf * CFrame.new(sx, 0.95, sz * 1.05), Color = pelo:Lerp(Color3.new(0, 0, 0), 0.35), Material = Enum.Material.Fabric })
		end
	end
	p({ Name = "Cuello", Size = Vector3.new(0.7, 1.4, 0.7), CFrame = cf * CFrame.new(0, 3.3, -1.3) * CFrame.Angles(math.rad(-30), 0, 0), Color = pelo, Material = Enum.Material.Fabric })
	p({ Name = "Cabeza", Size = Vector3.new(0.8, 0.8, 1.3), CFrame = cf * CFrame.new(0, 3.9, -1.9), Color = pelo, Material = Enum.Material.Fabric })
	p({ Name = "Cola", Size = Vector3.new(0.3, 0.5, 0.3), CFrame = cf * CFrame.new(0, 3, 1.45), Color = pelo, Material = Enum.Material.Fabric })
	for _, sx in { -1, 1 } do
		if astas then
			p({ Name = "Asta", Size = Vector3.new(0.2, 1.8, 0.2), CFrame = cf * CFrame.new(sx * 0.35, 4.9, -1.7) * CFrame.Angles(0, 0, sx * math.rad(-25)), Color = cuernos, Material = Enum.Material.Wood })
			p({ Name = "Asta", Size = Vector3.new(0.18, 0.9, 0.18), CFrame = cf * CFrame.new(sx * 0.65, 5.2, -1.9) * CFrame.Angles(math.rad(-30), 0, sx * math.rad(-50)), Color = cuernos, Material = Enum.Material.Wood })
		else
			p({ Name = "Cuerno", Size = Vector3.new(0.22, 1.1, 0.22), CFrame = cf * CFrame.new(sx * 0.25, 4.6, -1.6) * CFrame.Angles(math.rad(35), 0, sx * math.rad(-12)), Color = cuernos, Material = Enum.Material.Slate })
			p({ Name = "Barba", Size = Vector3.new(0.2, 0.5, 0.2), CFrame = cf * CFrame.new(0, 3.3, -2.4), Color = pelo:Lerp(Color3.new(1, 1, 1), 0.3), Material = Enum.Material.Fabric })
		end
	end
	m.WorldPivot = cf
	return m
end

-- Ave: pivote en el cuerpo, alas que el cliente bate (AlaIzq/AlaDer)
local function ave(parent: Instance, at: Vector3, cuerpo: Color3, alas: Color3): Model
	local m = model("Ave", parent)
	local cf = CFrame.new(at)
	local function p(props)
		props.Parent = m
		return adorno(props)
	end
	p({ Name = "Cuerpo", Size = Vector3.new(0.6, 0.5, 1.5), CFrame = cf, Color = cuerpo, Material = Enum.Material.SmoothPlastic })
	p({ Name = "Cabeza", Shape = Enum.PartType.Ball, Size = Vector3.one * 0.55, CFrame = cf * CFrame.new(0, 0.15, -0.85), Color = cuerpo, Material = Enum.Material.SmoothPlastic })
	p({ Name = "Pico", Size = Vector3.new(0.15, 0.12, 0.4), CFrame = cf * CFrame.new(0, 0.1, -1.25), Color = Color3.fromRGB(230, 160, 50), Material = Enum.Material.SmoothPlastic })
	p({ Name = "Cola", Size = Vector3.new(0.5, 0.08, 0.6), CFrame = cf * CFrame.new(0, 0, 0.95), Color = alas, Material = Enum.Material.SmoothPlastic })
	p({ Name = "AlaIzq", Size = Vector3.new(2.2, 0.08, 0.8), CFrame = cf * CFrame.new(-0.3 - 1.1, 0.1, 0), Color = alas, Material = Enum.Material.SmoothPlastic })
	p({ Name = "AlaDer", Size = Vector3.new(2.2, 0.08, 0.8), CFrame = cf * CFrame.new(0.3 + 1.1, 0.1, 0), Color = alas, Material = Enum.Material.SmoothPlastic })
	m.WorldPivot = cf
	return m
end

local function pez(parent: Instance, at: Vector3, color: Color3): Model
	local m = model("Pez", parent)
	local cf = CFrame.new(at)
	adorno({ Name = "Cuerpo", Size = Vector3.new(0.4, 0.7, 1.6), CFrame = cf, Color = color, Material = Enum.Material.SmoothPlastic, Reflectance = 0.2, Parent = m })
	adorno({ Name = "Cola", Size = Vector3.new(0.1, 0.8, 0.5), CFrame = cf * CFrame.new(0, 0, 1), Color = color, Material = Enum.Material.SmoothPlastic, Parent = m })
	m.WorldPivot = cf
	return m
end

local function mariposa(parent: Instance, at: Vector3, color: Color3): Model
	local m = model("Mariposa", parent)
	local cf = CFrame.new(at)
	adorno({ Name = "Cuerpo", Size = Vector3.new(0.08, 0.08, 0.35), CFrame = cf, Color = Color3.fromRGB(30, 30, 30), Material = Enum.Material.SmoothPlastic, Parent = m })
	adorno({ Name = "AlaIzq", Size = Vector3.new(0.4, 0.03, 0.35), CFrame = cf * CFrame.new(-0.04 - 0.2, 0, 0), Color = color, Material = Enum.Material.Neon, Parent = m })
	adorno({ Name = "AlaDer", Size = Vector3.new(0.4, 0.03, 0.35), CFrame = cf * CFrame.new(0.04 + 0.2, 0, 0), Color = color, Material = Enum.Material.Neon, Parent = m })
	m.WorldPivot = cf
	return m
end

local function construirFauna(root: Instance)
	local fauna = folder("Fauna", root)
	-- Cabras en las laderas de la montaña
	for _ = 1, 6 do
		local a, r = rng:NextNumber(0, 6.28), rng:NextNumber(40, 110)
		local x, z = MONTE.x + math.cos(a) * r, MONTE.z + math.sin(a) * r
		local m = cuadrupedo(fauna, suelo(x, z), "Cabra", Color3.fromRGB(226, 222, 210), Color3.fromRGB(70, 66, 60), false)
		etiquetar(m, "terrestre", suelo(x, z), 30, { Velocidad = 3 })
	end
	-- Ciervos en el bosque y junto al lago
	for i = 1, 5 do
		local x, z
		if i <= 2 then
			x, z = LAGO.x + rng:NextNumber(-60, 60), LAGO.z + rng:NextNumber(50, 80)
		else
			repeat
				x, z = puntoAlAzar()
			until sirve(x, z, 5, 0.5) and dist(x, z, 0, 0) < 280
		end
		local m = cuadrupedo(fauna, suelo(x, z), "Ciervo", Color3.fromRGB(150, 100, 62), Color3.fromRGB(200, 180, 150), true)
		m:ScaleTo(1.25)
		etiquetar(m, "terrestre", suelo(x, z), 35, { Velocidad = 4 })
	end
	-- Gaviotas sobre la costa y dos cuervos sobre la montaña
	for _ = 1, 10 do
		local a = rng:NextNumber(0, 6.28)
		local c = O + Vector3.new(math.cos(a) * 300, 0, math.sin(a) * 300)
		local m = ave(fauna, c + Vector3.new(0, 30, 0), Color3.fromRGB(240, 240, 236), Color3.fromRGB(170, 176, 184))
		etiquetar(m, "ave", c, rng:NextNumber(40, 90), { Altura = rng:NextNumber(22, 45), Velocidad = rng:NextNumber(14, 22) })
	end
	for _ = 1, 2 do
		local c = suelo(MONTE.x, MONTE.z)
		local m = ave(fauna, c + Vector3.new(0, 25, 0), Color3.fromRGB(20, 20, 24), Color3.fromRGB(30, 30, 36))
		m:ScaleTo(1.3)
		etiquetar(m, "ave", c, rng:NextNumber(25, 45), { Altura = rng:NextNumber(20, 35), Velocidad = rng:NextNumber(10, 16) })
	end
	-- Peces que saltan junto al muelle y en el lago
	local muelleC = O + Vector3.new(PUEBLO.x, SEA, ORILLA + 30)
	for i = 1, 7 do
		local enLagoPez = i > 4
		local c = if enLagoPez then O + Vector3.new(LAGO.x, LAGO.nivel, LAGO.z) else muelleC
		local m = pez(fauna, c - Vector3.new(0, 3, 0), pick({ Color3.fromRGB(190, 196, 204), Color3.fromRGB(220, 140, 70), Color3.fromRGB(120, 150, 160) }))
		etiquetar(m, "pez", c, if enLagoPez then LAGO.r * 0.6 else 25, { Agua = c.Y })
	end
	-- Mariposas en los prados de flores
	for _ = 1, 14 do
		local x, z
		repeat
			x, z = puntoAlAzar()
		until sirve(x, z, 4, 0.5)
		local c = suelo(x, z)
		local m = mariposa(fauna, c + Vector3.new(0, 2, 0), pick(FLOWERS))
		etiquetar(m, "mariposa", c, 6)
	end
end

---------------------------------------------------------------------------
-- Portal en la TVA (al fondo a la izquierda, lejos de los pedestales)
---------------------------------------------------------------------------
function AsgardWorld.portalEnTVA()
	local tva = workspace:FindFirstChild("TVA") or workspace
	if tva:FindFirstChild("Portal_asgard") then
		return
	end
	local at = CFrame.lookAt(Vector3.new(-30, 0, -56), Vector3.new(-30, 0, 0))
	portal(tva, at, 6, "asgard", "ASGARD")
end

function AsgardWorld.build()
	if workspace:FindFirstChild("Asgard") then
		AsgardWorld.portalEnTVA() -- ya guardada en el lugar: se respeta
		return
	end
	local t0 = os.clock()
	local root = Instance.new("Folder")
	root.Name = "Asgard"
	construirTerreno()
	construirVegetacion(root)
	construirPueblo(root)
	construirFauna(root)
	root.Parent = workspace
	AsgardWorld.portalEnTVA()
	print(string.format("[Marvel] Asgard lista en %.1f s", os.clock() - t0))
end

return AsgardWorld
