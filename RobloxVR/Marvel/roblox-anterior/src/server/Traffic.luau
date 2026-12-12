-- Tráfico: taxis que circulan por los carriles. Movimiento cinemático (anclado)
-- para que sea barato en Quest; frenan si hay alguien delante.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Traffic = {}

function Traffic.start(NY: any, count: number)
	local folder = Instance.new("Folder")
	folder.Name = "Trafico"
	folder.Parent = workspace:WaitForChild("NuevaYork")
	local O = NY.ORIGIN
	local half = NY.span / 2
	local cars = {}
	local rng = Random.new(77)
	for i = 1, count do
		local c = NY.roadCenters[rng:NextInteger(1, #NY.roadCenters)]
		local alongX = i % 2 == 0
		local dir = rng:NextNumber() < 0.5 and 1 or -1
		-- Se circula por la derecha: el carril depende del sentido
		local lane = dir * 3.4
		-- Coches realistas de ServerStorage/ModelosCoches si los hay; si no, taxis
		local models = game:GetService("ServerStorage"):FindFirstChild("ModelosCoches")
		local m: Model
		if models and #models:GetChildren() > 0 then
			local list = models:GetChildren()
			m = list[rng:NextInteger(1, #list)]:Clone()
			for _, d in m:GetDescendants() do
				if d:IsA("BaseScript") then
					d:Destroy()
				elseif d:IsA("BasePart") then
					d.Anchored = true
				end
			end
			m.Parent = folder
		else
			m = NY.taxi(folder, CFrame.new(), false)
		end
		table.insert(cars, {
			model = m,
			alongX = alongX,
			dir = dir,
			fixed = c + (alongX and -lane or lane),
			t = rng:NextNumber(-half, half),
			speed = rng:NextNumber(30, 42),
			current = 0,
		})
	end

	local function carCFrame(car): CFrame
		local pos, look
		if car.alongX then
			pos = O + Vector3.new(car.t, 0, car.fixed)
			look = Vector3.new(car.dir, 0, 0)
		else
			pos = O + Vector3.new(car.fixed, 0, car.t)
			look = Vector3.new(0, 0, car.dir)
		end
		return CFrame.lookAt(pos, pos + look)
	end

	local acc = 0
	RunService.Heartbeat:Connect(function(dt)
		acc += dt
		if acc < 1 / 30 then
			return
		end
		local step = acc
		acc = 0
		local roots = {}
		for _, p in Players:GetPlayers() do
			local r = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
			if r then
				table.insert(roots, r.Position)
			end
		end
		local models, cfs = {}, {}
		for _, car in cars do
			local cf = carCFrame(car)
			local blocked = false
			for _, r in roots do
				local rel = cf:PointToObjectSpace(r)
				if rel.Z < -3 and rel.Z > -22 and math.abs(rel.X) < 5 then
					blocked = true
					break
				end
			end
			local target = blocked and 0 or car.speed
			car.current += (target - car.current) * math.min(1, step * (blocked and 4 or 1.2))
			car.t += car.dir * car.current * step
			if car.t > half - 4 then
				car.t = -half + 4
			elseif car.t < -half + 4 then
				car.t = half - 4
			end
			table.insert(models, car.model)
			table.insert(cfs, carCFrame(car))
		end
		for i, m in models do
			m:PivotTo(cfs[i])
		end
	end)
end

return Traffic
