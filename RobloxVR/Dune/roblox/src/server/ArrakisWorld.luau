-- Mapa realista de Arrakis: dunas esculpidas con ruido Perlin, arenisca sin musgo, cielo PBR y modelos revisados de Tienda.
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Terrain = workspace.Terrain

local Shared = ReplicatedStorage:WaitForChild("Dune")
local Config = require(Shared:WaitForChild("Config"))
local ArrakisAsentamientos = require(script.Parent:WaitForChild("ArrakisAsentamientos"))

local ArrakisWorld = {}

ArrakisWorld.PUNTOS = {}
ArrakisWorld.SPAWNS_FACCION = {}
ArrakisWorld.DESTINOS_ORNITOPTERO = {}

local ESPECIA = Color3.fromRGB(238, 168, 56)
local LUZ_CALIDA = Color3.fromRGB(255, 198, 122)

-- Alturas suaves de terreno (0 en las plazas de asentamientos, dunas y crestas fluidas en el desierto abierto).
local PLATAFORMAS_PLANAS = {
	{ x = -205, z = -178, rPlano = 112, rSuave = 152 }, -- Arrakeen + Puerto Espacial
	{ x = -158, z = 134, rPlano = 48, rSuave = 78 },    -- Sietch Tabr
	{ x = 9, z = 220, rPlano = 75, rSuave = 105 },      -- Canones Muralla Escudo
	{ x = 169, z = -79, rPlano = 72, rSuave = 105 },    -- Campos de Especia
	{ x = 68, z = -210, rPlano = 76, rSuave = 112 },    -- Carthag
	{ x = -25, z = -194, rPlano = 46, rSuave = 74 },    -- Refugios
	{ x = 10, z = 4, rPlano = 58, rSuave = 88 },        -- Zona de Aterrizaje
}

local function factorPlanicie(x: number, z: number): number
	local factor = 1
	for _, p in PLATAFORMAS_PLANAS do
		local d = math.sqrt((x - p.x) * (x - p.x) + (z - p.z) * (z - p.z))
		if d <= p.rPlano then
			return 0
		elseif d < p.rSuave then
			local t = (d - p.rPlano) / (p.rSuave - p.rPlano)
			local suave = t * t * (3 - 2 * t)
			factor = math.min(factor, suave)
		end
	end
	return factor
end

local function alturaDunaEn(x: number, z: number): number
	local f = factorPlanicie(x, z)
	if f <= 0 then
		return 0
	end
	-- Dunas amplias esculpidas por el viento (dos octavas de ruido Perlin + crestas alargadas)
	local n1 = math.noise(x / 135, z / 95, 1.7)
	local n2 = math.noise(x / 52, z / 46, 4.3)
	local cresta = math.abs(math.noise(x / 170, z / 170, 9.1))
	local h = (n1 * 12 + n2 * 4.5 + cresta * 10 + 4) * f

	-- Elevacion monumental en el borde del horizonte (> 335 studs)
	local distCentro = math.sqrt(x * x + z * z)
	if distCentro > 335 then
		local tBorde = math.clamp((distCentro - 335) / 85, 0, 1)
		h += tBorde * tBorde * 44
	end
	return math.max(0, h)
end

-- Esculpe el terreno completo de Arrakis usando bloques suaves de WriteVoxels (sin esferas toscas ni musgo verde).
local function esculpirTerrenoDesierto()
	local PASO = 4 -- resolucion de voxel de Roblox
	local MIN_X, MAX_X = -432, 432
	local MIN_Z, MAX_Z = -432, 432
	local MIN_Y, MAX_Y = -12, 60
	local CHUNK = 108 -- 27 celdas por chunk para fluidez

	local sizeY = math.floor((MAX_Y - MIN_Y) / PASO)
	for cx = MIN_X, MAX_X - 1, CHUNK do
		for cz = MIN_Z, MAX_Z - 1, CHUNK do
			local x1 = math.min(cx + CHUNK, MAX_X)
			local z1 = math.min(cz + CHUNK, MAX_Z)
			local sizeX = math.floor((x1 - cx) / PASO)
			local sizeZ = math.floor((z1 - cz) / PASO)

			local mats = table.create(sizeX)
			local occs = table.create(sizeX)

			for ix = 1, sizeX do
				local wx = cx + (ix - 0.5) * PASO
				local colM = table.create(sizeY)
				local colO = table.create(sizeY)
				for iy = 1, sizeY do
					colM[iy] = table.create(sizeZ, Enum.Material.Air)
					colO[iy] = table.create(sizeZ, 0)
				end
				for iz = 1, sizeZ do
					local wz = cz + (iz - 0.5) * PASO
					local h = alturaDunaEn(wx, wz)
					local esRoca = h > 22
					for iy = 1, sizeY do
						local wy = MIN_Y + (iy - 0.5) * PASO
						local diff = h - wy
						if diff >= PASO * 0.5 then
							colM[iy][iz] = if esRoca and wy > 16 then Enum.Material.Sandstone else Enum.Material.Sand
							colO[iy][iz] = 1
						elseif diff > -PASO * 0.5 then
							colM[iy][iz] = if esRoca and wy > 16 then Enum.Material.Sandstone else Enum.Material.Sand
							colO[iy][iz] = math.clamp((diff + PASO * 0.5) / PASO, 0.05, 1)
						end
					end
				end
				mats[ix] = colM
				occs[ix] = colO
			end

			local region = Region3.new(Vector3.new(cx, MIN_Y, cz), Vector3.new(x1, MAX_Y, z1))
			Terrain:WriteVoxels(region, PASO, mats, occs)
		end
		task.wait()
	end
end

local function alturaTerrenoEn(x: number, z: number): number
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { Terrain }
	local resultado = workspace:Raycast(Vector3.new(x, 140, z), Vector3.new(0, -180, 0), params)
	return if resultado then resultado.Position.Y else 0
end

-- Coloca montanas y acantilados PBR revisados de la Tienda de creadores en el horizonte para realismo total.
local function colocarRelievePBR(carpeta: Instance)
	local modelos = ServerStorage:FindFirstChild("Modelos")
	if not modelos then
		return
	end
	local montana = modelos:FindFirstChild("MontanaDesiertoPBR")
	local acantilado = modelos:FindFirstChild("AcantiladoAreniscaPBR")

	local grupo = Instance.new("Folder")
	grupo.Name = "CordillerasPBR"
	grupo.Parent = carpeta

	if montana and montana:IsA("Model") then
		local posiciones = {
			{ Vector3.new(-325, 22, -255), 35, 2.2 },
			{ Vector3.new(-320, 18, -60), 110, 2.0 },
			{ Vector3.new(-295, 20, 195), 160, 2.1 },
			{ Vector3.new(-95, 20, -315), -20, 2.2 },
			{ Vector3.new(185, 22, -305), 40, 2.3 },
			{ Vector3.new(315, 22, -165), -70, 2.1 },
			{ Vector3.new(330, 20, 45), 15, 2.2 },
			{ Vector3.new(295, 22, 265), 130, 2.3 },
			{ Vector3.new(-110, 22, 315), 85, 2.2 },
		}
		for i, dato in posiciones do
			local clon = montana:Clone()
			clon.Name = "MontanaPBR_" .. i
			for _, d in clon:GetDescendants() do
				if d:IsA("LuaSourceContainer") then
					d:Destroy()
				elseif d:IsA("BasePart") then
					d.Anchored = true
				end
			end
			pcall(function()
				clon:ScaleTo(dato[3])
			end)
			clon:PivotTo(CFrame.new(dato[1]) * CFrame.Angles(0, math.rad(dato[2]), 0))
			clon.Parent = grupo
		end
	end

	if acantilado and acantilado:IsA("Model") then
		local vistas = {
			{ Vector3.new(-250, 55, -365), 15, 0.75 },
			{ Vector3.new(125, 55, -365), -25, 0.75 },
			{ Vector3.new(10, 52, 355), 175, 0.75 },
		}
		for i, v in vistas do
			local clon = acantilado:Clone()
			clon.Name = "AcantiladoPBR_" .. i
			for _, d in clon:GetDescendants() do
				if d:IsA("LuaSourceContainer") then
					d:Destroy()
				elseif d:IsA("BasePart") then
					d.Anchored = true
				end
			end
			pcall(function()
				clon:ScaleTo(v[3])
			end)
			clon:PivotTo(CFrame.new(v[1]) * CFrame.Angles(0, math.rad(v[2]), 0))
			clon.Parent = grupo
		end
	end
end

local function construirMarDeDunas(carpeta: Instance, centro: Vector3)
	local grupo = Instance.new("Folder")
	grupo.Name = "MarDeDunas"
	grupo.Parent = carpeta

	-- Brillos de especia y polvo de melange sobre la superficie exacta de las dunas
	for i = 1, 20 do
		local angulo = i * 1.95
		local radio = 16 + (i % 5) * 12
		local x = centro.X + math.cos(angulo) * radio
		local z = centro.Z + math.sin(angulo) * radio
		local y = alturaTerrenoEn(x, z)
		local brillo = Instance.new("Part")
		brillo.Name = "BrilloEspecia" .. i
		brillo.Size = Vector3.new(1.5, 0.25, 1.5)
		brillo.CFrame = CFrame.new(x, y + 0.18, z) * CFrame.Angles(0, angulo, 0)
		brillo.Color = ESPECIA
		brillo.Material = Enum.Material.Neon
		brillo.Anchored = true
		brillo.CanCollide = false
		brillo.CastShadow = false
		brillo.Parent = grupo
	end

	-- Afloramiento de arenisca (sin musgo verde) con puesto de martilleadores
	local roca = centro + Vector3.new(-54, 0, -48)
	Terrain:FillBall(roca + Vector3.new(0, -5, 0), 14, Enum.Material.Sandstone)
	local yRoca = alturaTerrenoEn(roca.X, roca.Z)
	ArrakisAsentamientos.crearMesaSuministros(grupo, "PuestoMartilleadorDunas", Vector3.new(roca.X, yRoca, roca.Z), {
		"Martilleador",
		"CantimploraDestiltraje",
	})

	ArrakisWorld.PUNTOS.MarDeDunas = CFrame.lookAt(Vector3.new(roca.X, yRoca + 4, roca.Z + 9), centro + Vector3.new(0, 6, 0))
end

local function construirBalizasRuta(carpeta: Instance)
	local grupo = Instance.new("Folder")
	grupo.Name = "HitosRuta"
	grupo.Parent = carpeta
	local rutas = {
		Vector3.new(-110, 0, -100),
		Vector3.new(-55, 0, -45),
		Vector3.new(-90, 0, -188),
		Vector3.new(22, 0, -202),
		Vector3.new(88, 0, -38),
		Vector3.new(-72, 0, 68),
		Vector3.new(-78, 0, 198),
		Vector3.new(102, 0, 195),
	}
	for idx, pos in rutas do
		local y = alturaTerrenoEn(pos.X, pos.Z)
		local monolito = Instance.new("WedgePart")
		monolito.Name = "HitoMonolito" .. idx
		monolito.Size = Vector3.new(2.2, 8.5, 3.2)
		monolito.CFrame = CFrame.new(pos.X, y + 4.0, pos.Z) * CFrame.Angles(0, math.rad(idx * 37), 0)
		monolito.Color = Color3.fromRGB(132, 112, 86)
		monolito.Material = Enum.Material.Concrete
		monolito.Anchored = true
		monolito.Parent = grupo
		ArrakisAsentamientos.crearLuz(grupo, "LuzHito" .. idx, Vector3.new(pos.X, y + 8.6, pos.Z), LUZ_CALIDA, 1.1, 28)
	end
end

-- Ambiente cinematografico Denis Villeneuve con cielo realista PBR, bruma dorada, rayos de sol y profundidad de campo.
local function construirAmbiente()
	Lighting.ClockTime = 16.4
	Lighting.GeographicLatitude = 18
	Lighting.Brightness = 2.7
	Lighting.GlobalShadows = true
	Lighting.ShadowSoftness = 0.28
	Lighting.EnvironmentDiffuseScale = 0.75
	Lighting.EnvironmentSpecularScale = 0.9
	Lighting.OutdoorAmbient = Color3.fromRGB(136, 108, 78)
	Lighting.Ambient = Color3.fromRGB(86, 68, 50)
	Lighting.ColorShift_Top = Color3.fromRGB(255, 206, 146)
	Lighting.ColorShift_Bottom = Color3.fromRGB(154, 114, 72)

	-- Cielo realista del desierto (asset verificado 85524104454962, libre de scripts, acreditado en CREDITOS.md)
	local cielo = Lighting:FindFirstChildOfClass("Sky")
	if not cielo then
		cielo = Instance.new("Sky")
		cielo.Parent = Lighting
	end
	cielo.SkyboxBk = "rbxassetid://3194795480"
	cielo.SkyboxFt = "rbxassetid://3194795182"
	cielo.SkyboxLf = "rbxassetid://3194795702"
	cielo.SkyboxRt = "rbxassetid://3194794016"
	cielo.SkyboxUp = "rbxassetid://3194794737"
	cielo.SkyboxDn = "rbxassetid://3194794964"
	cielo.SunAngularSize = 24
	cielo.MoonAngularSize = 12
	cielo.CelestialBodiesShown = true

	local atmosfera = Lighting:FindFirstChildOfClass("Atmosphere")
	if not atmosfera then
		atmosfera = Instance.new("Atmosphere")
		atmosfera.Parent = Lighting
	end
	atmosfera.Density = 0.36
	atmosfera.Offset = 0.12
	atmosfera.Color = Color3.fromRGB(224, 178, 122)
	atmosfera.Decay = Color3.fromRGB(124, 86, 52)
	atmosfera.Glare = 0.34
	atmosfera.Haze = 2.15

	local bloom = Lighting:FindFirstChild("DuneBloom") :: BloomEffect?
	if not bloom then
		bloom = Instance.new("BloomEffect")
		bloom.Name = "DuneBloom"
		bloom.Parent = Lighting
	end
	bloom.Intensity = 0.4
	bloom.Size = 26
	bloom.Threshold = 1.0

	local rayos = Lighting:FindFirstChild("DuneSunRays") :: SunRaysEffect?
	if not rayos then
		rayos = Instance.new("SunRaysEffect")
		rayos.Name = "DuneSunRays"
		rayos.Parent = Lighting
	end
	rayos.Intensity = 0.22
	rayos.Spread = 0.78

	local correccion = Lighting:FindFirstChild("DuneColor") :: ColorCorrectionEffect?
	if not correccion then
		correccion = Instance.new("ColorCorrectionEffect")
		correccion.Name = "DuneColor"
		correccion.Parent = Lighting
	end
	correccion.Brightness = 0.02
	correccion.Contrast = 0.14
	correccion.Saturation = -0.05
	correccion.TintColor = Color3.fromRGB(255, 234, 204)

	local dof = Lighting:FindFirstChild("DuneDepthOfField") :: DepthOfFieldEffect?
	if not dof then
		dof = Instance.new("DepthOfFieldEffect")
		dof.Name = "DuneDepthOfField"
		dof.Parent = Lighting
	end
	dof.FarIntensity = 0.14
	dof.FocusDistance = 60
	dof.InFocusRadius = 110
	dof.NearIntensity = 0
end

local function limpiarBaseplatePorDefecto()
	local baseplate = workspace:FindFirstChild("Baseplate")
	if baseplate and baseplate:IsA("BasePart") then
		baseplate:Destroy()
	end
	local spawnBase = workspace:FindFirstChild("SpawnLocation")
	if spawnBase and spawnBase:IsA("SpawnLocation") then
		spawnBase:Destroy()
	end
end

function ArrakisWorld.build()
	limpiarBaseplatePorDefecto()

	local existente = workspace:FindFirstChild("Lugares")
	if existente then
		existente:Destroy()
	end

	Terrain:Clear()
	pcall(function()
		Terrain.Decoration = false
		Terrain:SetMaterialColor(Enum.Material.Sand, Color3.fromRGB(204, 158, 98))
		Terrain:SetMaterialColor(Enum.Material.Sandstone, Color3.fromRGB(148, 108, 70))
		Terrain:SetMaterialColor(Enum.Material.Basalt, Color3.fromRGB(48, 44, 42))
		Terrain.WaterColor = Color3.fromRGB(42, 132, 156)
		Terrain.WaterTransparency = 0.22
	end)

	local mundo = Instance.new("Folder")
	mundo.Name = "Lugares"
	mundo.Parent = workspace

	local okAmb, errAmb = pcall(construirAmbiente)
	if not okAmb then
		warn("[Dune] Aviso al configurar ambiente:", errAmb)
	end

	esculpirTerrenoDesierto()
	pcall(colocarRelievePBR, mundo)
	construirMarDeDunas(mundo, Config.LugaresInfo.MarDeDunas.centro)
	ArrakisAsentamientos.construirArrakeen(mundo, Config.LugaresInfo.Arrakeen.centro, ArrakisWorld.PUNTOS, ArrakisWorld.SPAWNS_FACCION, ArrakisWorld.DESTINOS_ORNITOPTERO)
	ArrakisAsentamientos.construirSietch(mundo, Config.LugaresInfo.SietchTabr.centro, ArrakisWorld.PUNTOS, ArrakisWorld.SPAWNS_FACCION)
	ArrakisAsentamientos.construirCanones(mundo, Config.LugaresInfo.Canyones.centro, ArrakisWorld.PUNTOS)
	ArrakisAsentamientos.construirCampoEspecia(mundo, Config.LugaresInfo.CamposEspecia.centro, ArrakisWorld.PUNTOS, ArrakisWorld.DESTINOS_ORNITOPTERO)
	ArrakisAsentamientos.construirCarthag(mundo, Config.LugaresInfo.InstalacionesHarkonnen.centro, ArrakisWorld.PUNTOS, ArrakisWorld.SPAWNS_FACCION, ArrakisWorld.DESTINOS_ORNITOPTERO)
	ArrakisAsentamientos.construirRefugios(mundo, Config.LugaresInfo.Refugios.centro, ArrakisWorld.PUNTOS)
	ArrakisAsentamientos.construirZonaAterrizaje(mundo, Config.LugaresInfo.ZonaAterrizaje.centro, ArrakisWorld.PUNTOS, ArrakisWorld.DESTINOS_ORNITOPTERO)
	construirBalizasRuta(mundo)

	return mundo
end

return ArrakisWorld
