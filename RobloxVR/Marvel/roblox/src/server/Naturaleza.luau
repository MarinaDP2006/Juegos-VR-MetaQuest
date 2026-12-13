-- Herramientas de naturaleza reutilizables para todos los lugares (Wakanda,
-- Asgard, Nuevo Asgard...): terreno por mapa de alturas, agua, rocas, árboles,
-- arbustos, cascadas y fauna.
--
-- Árboles, casas y animales: si en ServerStorage/ModelosNaturaleza hay modelos
-- de la Tienda de creadores (revisados por Friday, sin scripts), se usan esos.
-- Si la carpeta está vacía, se ponen versiones sencillas hechas con piezas
-- redondas para poder probar el lugar ya.
local ServerStorage = game:GetService("ServerStorage")

local Naturaleza = {}

local M = Enum.Material
local RES = 4 -- tamaño de vóxel del terreno (studs)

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
Naturaleza.part = part

local function model(name: string, parent: Instance): Model
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = parent
	return m
end
Naturaleza.model = model

-- Cilindro de pie (en Roblox el eje del cilindro es X)
local function upright(at: Vector3): CFrame
	return CFrame.new(at) * CFrame.Angles(0, 0, math.rad(90))
end

----------------------------------------------------------------------------
-- Terreno
----------------------------------------------------------------------------

export type Muestra = (x: number, z: number) -> (number, Enum.Material, number?)

-- Escribe el terreno de un cuadrado de lado 2*half alrededor de origin.
-- sample(x, z) recibe coordenadas locales y devuelve:
--   altura del suelo, material de la superficie y (opcional) nivel del agua.
-- Debajo de la superficie pone tierra y, más abajo, roca.
-- origin, half, yMin e yMax deben ser múltiplos de 4.
function Naturaleza.terreno(origin: Vector3, half: number, yMin: number, yMax: number, sample: Muestra)
	local terrain = workspace.Terrain
	local CHUNK = 32
	local cols = math.floor(2 * half / RES)
	local ny = math.floor((yMax - yMin) / RES)
	for cx0 = 0, cols - 1, CHUNK do
		for cz0 = 0, cols - 1, CHUNK do
			local nx, nz = math.min(CHUNK, cols - cx0), math.min(CHUNK, cols - cz0)
			local mats, occs = table.create(nx), table.create(nx)
			for i = 1, nx do
				mats[i], occs[i] = table.create(ny), table.create(ny)
				for j = 1, ny do
					mats[i][j], occs[i][j] = table.create(nz), table.create(nz)
				end
			end
			for i = 1, nx do
				local x = -half + (cx0 + i - 1) * RES + RES / 2
				for k = 1, nz do
					local z = -half + (cz0 + k - 1) * RES + RES / 2
					local h, top, water = sample(x, z)
					local rocky = top == M.Rock or top == M.Slate or top == M.Basalt
					for j = 1, ny do
						local y0 = yMin + (j - 1) * RES
						local solid = math.clamp((h - y0) / RES, 0, 1)
						local mat, occ = M.Air, 0
						if solid > 0 then
							local depth = h - (y0 + RES)
							occ = solid
							if depth < 3 then
								mat = top
							elseif depth < 12 then
								mat = if rocky then top else M.Ground
							else
								mat = M.Rock
							end
						elseif water and y0 < water then
							mat, occ = M.Water, math.clamp((water - y0) / RES, 0, 1)
						end
						mats[i][j][k], occs[i][j][k] = mat, occ
					end
				end
			end
			local min = origin + Vector3.new(-half + cx0 * RES, yMin, -half + cz0 * RES)
			terrain:WriteVoxels(Region3.new(min, min + Vector3.new(nx * RES, ny * RES, nz * RES)), RES, mats, occs)
			task.wait() -- no bloquear el servidor mientras se genera
		end
	end
end

function Naturaleza.roca(at: Vector3, radius: number, material: Enum.Material?)
	workspace.Terrain:FillBall(at, radius, material or M.Rock)
end

-- Agua bonita y hierba animada (afecta a todo el terreno del juego)
function Naturaleza.agua(color: Color3)
	local t = workspace.Terrain
	t.WaterColor = color
	t.WaterTransparency = 0.45
	t.WaterReflectance = 0.6
	t.WaterWaveSize = 0.12
	t.WaterWaveSpeed = 8
	t.Decoration = true
end

----------------------------------------------------------------------------
-- Modelos de la Tienda de creadores (ServerStorage/ModelosNaturaleza/<Categoria>)
----------------------------------------------------------------------------

-- Devuelve una copia limpia de un modelo al azar de la categoría, o nil.
-- Siempre quita scripts: aunque Friday los revise, mejor no fiarse.
function Naturaleza.deTienda(categoria: string, rng: Random): Model?
	local lib = ServerStorage:FindFirstChild("ModelosNaturaleza")
	local folder = lib and lib:FindFirstChild(categoria)
	if not folder then
		return nil
	end
	local options = {}
	for _, c in folder:GetChildren() do
		if c:IsA("Model") then
			table.insert(options, c)
		end
	end
	if #options == 0 then
		return nil
	end
	local m = options[rng:NextInteger(1, #options)]:Clone()
	for _, d in m:GetDescendants() do
		if d:IsA("LuaSourceContainer") then
			d:Destroy()
		elseif d:IsA("BasePart") then
			d.Anchored = true
		end
	end
	return m
end

-- Coloca un modelo de tienda apoyado en el suelo, girado y con tamaño variado
function Naturaleza.colocar(m: Model, parent: Instance, ground: Vector3, rng: Random, minScale: number?, maxScale: number?)
	m:ScaleTo(m:GetScale() * rng:NextNumber(minScale or 0.85, maxScale or 1.15))
	local _, size = m:GetBoundingBox()
	local pivotToBottom = m:GetPivot().Position.Y - (m:GetBoundingBox().Position.Y - size.Y / 2)
	m:PivotTo(CFrame.new(ground + Vector3.new(0, pivotToBottom - 0.3, 0)) * CFrame.Angles(0, rng:NextNumber(0, math.pi * 2), 0))
	m.Parent = parent
end

----------------------------------------------------------------------------
-- Vegetación de repuesto (solo si no hay modelos de tienda)
----------------------------------------------------------------------------

local LEAVES = { Color3.fromRGB(52, 92, 44), Color3.fromRGB(64, 104, 50), Color3.fromRGB(44, 80, 40), Color3.fromRGB(78, 110, 52) }
local BARK = Color3.fromRGB(86, 66, 50)

-- Árbol de selva: tronco alto un poco inclinado y copa amplia en varias bolas.
function Naturaleza.arbolSelva(parent: Instance, at: Vector3, rng: Random)
	local m = model("ArbolSelva", parent)
	local h = rng:NextNumber(22, 34)
	local lean = CFrame.Angles(rng:NextNumber(-0.08, 0.08), rng:NextNumber(0, 6.28), rng:NextNumber(-0.08, 0.08))
	local base = CFrame.new(at) * lean
	local trunkW = rng:NextNumber(1.6, 2.4)
	part({ Name = "Tronco", Shape = Enum.PartType.Cylinder, Size = Vector3.new(h, trunkW, trunkW), CFrame = base * CFrame.new(0, h / 2 - 1, 0) * CFrame.Angles(0, 0, math.rad(90)), Color = BARK, Material = M.Wood, CastShadow = true, Parent = m })
	-- Raíces de contrafuerte
	for i = 1, 3 do
		local a = i * 2.1
		part({ Name = "Raiz", Shape = Enum.PartType.Cylinder, Size = Vector3.new(5, 0.9, 0.9), CFrame = base * CFrame.Angles(0, a, 0) * CFrame.new(1.6, 0.8, 0) * CFrame.Angles(0, 0, math.rad(35)), Color = BARK, Material = M.Wood, Parent = m })
	end
	local top = (base * CFrame.new(0, h - 1, 0)).Position
	local green = LEAVES[rng:NextInteger(1, #LEAVES)]
	for i = 1, rng:NextInteger(4, 6) do
		local s = rng:NextNumber(8, 13)
		local off = Vector3.new(rng:NextNumber(-6, 6), rng:NextNumber(-2, 3), rng:NextNumber(-6, 6))
		if i == 1 then
			off = Vector3.zero
		end
		part({ Name = "Copa", Shape = Enum.PartType.Ball, Size = Vector3.new(s, s, s), Position = top + off, Color = green:Lerp(Color3.new(0, 0, 0), rng:NextNumber(0, 0.15)), Material = M.LeafyGrass, CanCollide = false, CastShadow = true, Parent = m })
	end
	return m
end

-- Acacia de sabana: tronco que se abre en dos y copa plana en discos.
function Naturaleza.acacia(parent: Instance, at: Vector3, rng: Random)
	local m = model("Acacia", parent)
	local h = rng:NextNumber(12, 17)
	local spin = CFrame.Angles(0, rng:NextNumber(0, 6.28), 0)
	local base = CFrame.new(at) * spin
	part({ Name = "Tronco", Shape = Enum.PartType.Cylinder, Size = Vector3.new(h * 0.55, 1.4, 1.4), CFrame = base * CFrame.new(0, h * 0.27, 0) * CFrame.Angles(0, 0, math.rad(90)), Color = Color3.fromRGB(96, 78, 60), Material = M.Wood, CastShadow = true, Parent = m })
	local fork = base * CFrame.new(0, h * 0.5, 0)
	local green = Color3.fromRGB(rng:NextInteger(84, 104), rng:NextInteger(108, 122), rng:NextInteger(48, 58))
	for _, s in { -1, 1 } do
		local branch = fork * CFrame.Angles(0, 0, math.rad(s * 28))
		part({ Name = "Rama", Shape = Enum.PartType.Cylinder, Size = Vector3.new(h * 0.55, 0.9, 0.9), CFrame = branch * CFrame.new(0, h * 0.27, 0) * CFrame.Angles(0, 0, math.rad(90)), Color = Color3.fromRGB(96, 78, 60), Material = M.Wood, Parent = m })
		local tip = (branch * CFrame.new(0, h * 0.52, 0)).Position
		local d = rng:NextNumber(12, 16)
		part({ Name = "Copa", Shape = Enum.PartType.Cylinder, Size = Vector3.new(1.6, d, d), CFrame = upright(tip + Vector3.new(0, 0.6, 0)), Color = green, Material = M.LeafyGrass, CanCollide = false, CastShadow = true, Parent = m })
		part({ Name = "Copa", Shape = Enum.PartType.Cylinder, Size = Vector3.new(1.2, d * 0.7, d * 0.7), CFrame = upright(tip + Vector3.new(0, 1.8, 0)), Color = green:Lerp(Color3.new(1, 1, 0.8), 0.08), Material = M.LeafyGrass, CanCollide = false, CastShadow = true, Parent = m })
	end
	return m
end

function Naturaleza.arbusto(parent: Instance, at: Vector3, rng: Random)
	local m = model("Arbusto", parent)
	local green = LEAVES[rng:NextInteger(1, #LEAVES)]
	for _ = 1, rng:NextInteger(2, 4) do
		local s = rng:NextNumber(2.5, 4.5)
		part({ Name = "Hojas", Shape = Enum.PartType.Ball, Size = Vector3.new(s, s, s), Position = at + Vector3.new(rng:NextNumber(-1.5, 1.5), s * 0.3, rng:NextNumber(-1.5, 1.5)), Color = green, Material = M.LeafyGrass, CanCollide = false, Parent = m })
	end
	return m
end

----------------------------------------------------------------------------
-- Reparto al azar con separación mínima
----------------------------------------------------------------------------

-- Busca hasta `count` puntos dentro de [-half, half]² que `accept(x, z)`
-- dé por buenos (devolviendo la altura del suelo), separados `spacing`.
function Naturaleza.repartir(rng: Random, half: number, count: number, spacing: number, accept: (number, number) -> number?): { Vector3 }
	local points: { Vector3 } = {}
	local tries = 0
	while #points < count and tries < count * 30 do
		tries += 1
		local x, z = rng:NextNumber(-half, half), rng:NextNumber(-half, half)
		local y = accept(x, z)
		if y then
			local ok = true
			for _, p in points do
				if (p.X - x) ^ 2 + (p.Z - z) ^ 2 < spacing * spacing then
					ok = false
					break
				end
			end
			if ok then
				table.insert(points, Vector3.new(x, y, z))
			end
		end
	end
	return points
end

----------------------------------------------------------------------------
-- Cascada: lámina de agua + partículas que caen + bruma abajo
----------------------------------------------------------------------------

function Naturaleza.cascada(parent: Instance, top: Vector3, bottom: Vector3, width: number, facing: Vector3)
	local m = model("Cascada", parent)
	local height = top.Y - bottom.Y
	local mid = Vector3.new(top.X, (top.Y + bottom.Y) / 2, top.Z)
	local cf = CFrame.lookAt(mid, mid + facing)
	local sheet = part({ Name = "Lamina", Size = Vector3.new(width, height, 1), CFrame = cf, Color = Color3.fromRGB(210, 232, 238), Material = M.Glass, Transparency = 0.35, CanCollide = false, Parent = m })
	local fall = Instance.new("ParticleEmitter")
	fall.Name = "Caida"
	fall.EmissionDirection = Enum.NormalId.Front
	fall.Rate = 45
	fall.Lifetime = NumberRange.new(1.2, 1.8)
	fall.Speed = NumberRange.new(1, 3)
	fall.Acceleration = Vector3.new(0, -50, 0)
	fall.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 2.5), NumberSequenceKeypoint.new(1, 5) })
	fall.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 1) })
	fall.Color = ColorSequence.new(Color3.fromRGB(235, 245, 250))
	fall.LightEmission = 0.15
	fall.Parent = sheet

	local base = part({ Name = "Bruma", Size = Vector3.new(width + 6, 2, 10), CFrame = CFrame.lookAt(bottom, bottom + facing) * CFrame.new(0, 1, -4), Transparency = 1, CanCollide = false, Parent = m })
	local mist = Instance.new("ParticleEmitter")
	mist.Rate = 14
	mist.Lifetime = NumberRange.new(2.5, 4)
	mist.Speed = NumberRange.new(2, 5)
	mist.SpreadAngle = Vector2.new(60, 60)
	mist.EmissionDirection = Enum.NormalId.Top
	mist.Drag = 1.5
	mist.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 6), NumberSequenceKeypoint.new(1, 16) })
	mist.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.7), NumberSequenceKeypoint.new(1, 1) })
	mist.Color = ColorSequence.new(Color3.fromRGB(240, 248, 250))
	mist.Parent = base
	return m
end

----------------------------------------------------------------------------
-- Fauna: animales de la tienda que pasean despacio (pocos, por rendimiento)
----------------------------------------------------------------------------

-- animals: modelos ya colocados. groundAt(x, z) da la altura del suelo local.
function Naturaleza.pasear(animals: { Model }, origin: Vector3, half: number, rng: Random, groundAt: (number, number) -> number?, speed: number)
	if #animals == 0 then
		return
	end
	task.spawn(function()
		local state = {}
		for _, a in animals do
			local pos = a:GetPivot().Position
			local gy = groundAt(pos.X - origin.X, pos.Z - origin.Z) or (pos.Y - origin.Y)
			-- distancia del pivote al suelo, para que siga pegado al terreno al andar
			state[a] = { target = pos, wait = rng:NextNumber(0, 6), offset = pos.Y - (origin.Y + gy) }
		end
		local step = 0.1
		while true do
			task.wait(step)
			for _, a in animals do
				if not a.Parent then
					continue
				end
				local s = state[a]
				local pos = a:GetPivot().Position
				if s.wait > 0 then
					s.wait -= step
				elseif Vector3.new(s.target.X - pos.X, 0, s.target.Z - pos.Z).Magnitude < 1 then
					-- nuevo destino cerca, a veces se para a pastar
					local x = pos.X - origin.X + rng:NextNumber(-30, 30)
					local z = pos.Z - origin.Z + rng:NextNumber(-30, 30)
					local y = math.abs(x) < half and math.abs(z) < half and groundAt(x, z)
					if y then
						s.target = origin + Vector3.new(x, 0, z)
					end
					s.wait = rng:NextNumber(2, 8)
				else
					local flatTarget = Vector3.new(s.target.X, pos.Y, s.target.Z)
					local dir = (flatTarget - pos)
					local move = math.min(dir.Magnitude, speed * step)
					local nextPos = pos + dir.Unit * move
					local gy = groundAt(nextPos.X - origin.X, nextPos.Z - origin.Z)
					if gy then
						nextPos = Vector3.new(nextPos.X, origin.Y + gy + s.offset, nextPos.Z)
					end
					a:PivotTo(CFrame.lookAt(nextPos, nextPos + Vector3.new(dir.X, 0, dir.Z)))
				end
			end
		end
	end)
end

return Naturaleza
