-- DUNE / ARRAKIS: mapa CUADRADO completo, agua en el centro.
-- Ejecutar UNA vez en Vista > Barra de comandos (Edit), con copia de seguridad guardada.
-- Rehace el terreno como cuadrado 2000x2000, recoloca las bases existentes si están,
-- crea la reserva de agua central visible, Muralla Escudo, rutas y borde cuadrado.
local Workspace = game:GetService("Workspace")
local Terrain = Workspace.Terrain
local SIZE = 2000
local HALF = SIZE / 2

local population = Workspace:FindFirstChild("ArrakisPopulation")
if population then population:Destroy() end

Terrain:Clear()
-- Base cuadrada de arena
Terrain:FillBlock(CFrame.new(0, -24, 0), Vector3.new(SIZE, 48, SIZE), Enum.Material.Sand)
-- Dunas suaves por todo el cuadrado (fuera del centro y de las bases)
local rng = Random.new(20261216)
local bases = {Vector3.new(-620,0,-620), Vector3.new(620,0,-620), Vector3.new(0,0,650)}
local function clearOf(x, z, r)
	if math.sqrt(x*x + z*z) < 260 then return false end
	for _, b in ipairs(bases) do
		if math.sqrt((x-b.X)^2 + (z-b.Z)^2) < r then return false end
	end
	return true
end
for _ = 1, 260 do
	local x, z = rng:NextNumber(-HALF+80, HALF-80), rng:NextNumber(-HALF+80, HALF-80)
	if clearOf(x, z, 300) then
		local r = rng:NextNumber(70, 190)
		Terrain:FillBall(Vector3.new(x, -r*0.72, z), r, Enum.Material.Sand)
	end
end
-- Muralla Escudo: cadena rocosa en el norte
for x = -HALF+60, HALF-60, 85 do
	local h = rng:NextNumber(90, 170)
	Terrain:FillBall(Vector3.new(x + rng:NextNumber(-25,25), h*0.18, -HALF+95 + rng:NextNumber(-30,30)), h, Enum.Material.Rock)
end
-- Centro: cuenca de agua protegida, visible, como en las películas
Terrain:FillCylinder(CFrame.new(0, -6, 0), 26, 300, Enum.Material.Rock)
Terrain:FillCylinder(CFrame.new(0, 2, 0), 18, 238, Enum.Material.Water)
for i = 1, 28 do
	local a = (i/28) * math.pi * 2
	Terrain:FillBall(Vector3.new(math.cos(a)*285, 6, math.sin(a)*285), rng:NextNumber(38,62), Enum.Material.Rock)
end

local root = Instance.new("Folder"); root.Name = "ArrakisSquare"; root.Parent = Workspace
local function part(name, size, cframe, color, material, transparency)
	local p = Instance.new("Part")
	p.Name = name; p.Size = size; p.CFrame = cframe; p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.Anchored = true; p.Transparency = transparency or 0
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = root
	return p
end
-- Lámina de agua central brillante por si el terreno no la muestra
local water = part("CentralWater", Vector3.new(430, 3, 430), CFrame.new(0, 4, 0), Color3.fromRGB(38, 105, 120), Enum.Material.Glass, 0.18)
water.Shape = Enum.PartType.Cylinder
water.CFrame = CFrame.new(0, 4, 0) * CFrame.Angles(0, 0, math.rad(90))
-- Rutas entre centro y bases
local function road(x1, z1, x2, z2)
	local dx, dz = x2-x1, z2-z1
	local len = math.sqrt(dx*dx + dz*dz)
	local angle = math.atan2(dx, dz)
	part("CaravanRoad", Vector3.new(34, 1.2, len),
		CFrame.new((x1+x2)/2, 1.2, (z1+z2)/2) * CFrame.Angles(0, angle, 0),
		Color3.fromRGB(158, 118, 82), Enum.Material.Sand)
end
road(0, 0, -620, -620); road(0, 0, 620, -620); road(0, 0, 0, 650)
road(-620, -620, 620, -620)
-- Campos de especia brillantes (suroeste y sureste)
for _, c in ipairs({Vector3.new(-650,0,420), Vector3.new(650,0,420)}) do
	for _ = 1, 90 do
		local x, z = c.X + rng:NextNumber(-190,190), c.Z + rng:NextNumber(-150,150)
		local spice = part("Spice", Vector3.new(rng:NextNumber(3,8), 1, rng:NextNumber(3,8)),
			CFrame.new(x, 2, z), Color3.fromRGB(255, 150, 60), Enum.Material.Neon, 0.25)
		spice.CanCollide = false
	end
end
-- Borde cuadrado: muralla rocosa continua + muros invisibles
for side = 1, 4 do
	for t = -HALF, HALF, 95 do
		local x, z
		if side == 1 then x, z = t, -HALF
		elseif side == 2 then x, z = t, HALF
		elseif side == 3 then x, z = -HALF, t
		else x, z = HALF, t end
		local h = rng:NextNumber(80, 150)
		Terrain:FillBall(Vector3.new(x, h*0.15, z), h, Enum.Material.Rock)
	end
end
local walls = {
	{Vector3.new(0,80,-HALF+30), Vector3.new(SIZE,260,4)},
	{Vector3.new(0,80,HALF-30), Vector3.new(SIZE,260,4)},
	{Vector3.new(-HALF+30,80,0), Vector3.new(4,260,SIZE)},
	{Vector3.new(HALF-30,80,0), Vector3.new(4,260,SIZE)},
}
for i, w in ipairs(walls) do
	local wall = part("InvisibleWall"..i, w[2], CFrame.new(w[1]), Color3.new(1,1,1), nil, 1)
	wall.CanQuery = false
end
-- Recolocar bases existentes a sus esquinas si existen
local placements = {
	["Arrakis Limestone Outpost"] = Vector3.new(-620, 0, -620),
	["Carthag Blackstone Industrial Outpost"] = Vector3.new(620, 0, -620),
	["Tabr Sandstone Refuge"] = Vector3.new(0, 0, 650),
	["Sandstone Water Refuge"] = Vector3.new(0, 0, -330),
}
local moved = 0
for name, target in pairs(placements) do
	local model = Workspace:FindFirstChild(name)
	if model and model:IsA("Model") then
		local cf, size = model:GetBoundingBox()
		local delta = Vector3.new(target.X - cf.Position.X, (size.Y/2 + 2) - cf.Position.Y, target.Z - cf.Position.Z)
		model:PivotTo(model:GetPivot() + delta)
		moved += 1
	end
end
print(string.format("Arrakis cuadrado %dx%d creado: agua central visible, Muralla Escudo al norte, rutas, especia y borde cuadrado. Bases recolocadas: %d. Guarda solo si se ve bien.", SIZE, SIZE, moved))
