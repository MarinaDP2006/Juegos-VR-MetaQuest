-- Mundo abierto de Arrakis (1600x1600 studs): dunas continuas esculpidas con ruido Perlin, cordilleras PBR y 8 asentamientos bien espaciados.
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Terrain = workspace.Terrain

local Shared = ReplicatedStorage:WaitForChild("Dune")
local Config = require(Shared:WaitForChild("Config"))
local ArrakisAsentamientos = require(script.Parent:WaitForChild("ArrakisAsentamientos"))
local TerrenoRocas = require(script.Parent:WaitForChild("TerrenoRocas"))

local ArrakisWorld = {}

ArrakisWorld.PUNTOS = {}
ArrakisWorld.SPAWNS_FACCION = {}
ArrakisWorld.DESTINOS_ORNITOPTERO = {}

local ESPECIA = Color3.fromRGB(238, 168, 56)
local LUZ_CALIDA = Color3.fromRGB(255, 198, 122)

-- Mesetas planas exactas para cada asentamiento (espacio inmenso de desierto abierto entre ciudades).
local PLATAFORMAS_PLANAS = {
	{ x = -440, z = -380, rPlano = 132, rSuave = 185 }, -- Arrakeen + Puerto Espacial
	{ x = -410, z = 330, rPlano = 60, rSuave = 105 },   -- Sietch Tabr
	{ x = 20, z = 440, rPlano = 85, rSuave = 128 },     -- Canones Muralla Escudo
	{ x = 430, z = -50, rPlano = 85, rSuave = 135 },    -- Campos de Especia
	{ x = 380, z = -400, rPlano = 105, rSuave = 155 },  -- Carthag (Harkonnen)
	{ x = -30, z = -420, rPlano = 62, rSuave = 102 },   -- Estacion Imperial y Refugios
	{ x = 0, z = 0, rPlano = 72, rSuave = 115 },        -- Zona de Aterrizaje Central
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
		return -1.2
	end
	-- Dunas gigantes esculpidas por el viento en mundo abierto
	local n1 = math.noise(x / 180, z / 130, 1.7)
	local n2 = math.noise(x / 70, z / 62, 4.3)
	local cresta = math.abs(math.noise(x / 220, z / 220, 9.1))
	local h = (n1 * 18 + n2 * 6.0 + cresta * 16 + 6) * f

	-- Cordillera natural en el limite exterior (> 640 studs)
	local distCentro = math.sqrt(x * x + z * z)
	if distCentro > 640 then
		local tBorde = math.clamp((distCentro - 640) / 140, 0, 1)
		h += tBorde * tBorde * 65
	end
	return math.max(-1.2, h)
end

-- Esculpe el terreno completo de 1600x1600 studs en bloques rapidos con WriteVoxels (cero musgo verde).
local function esculpirTerrenoDesierto()
	local PASO = 4
	local MIN_X, MAX_X = -768, 768
	local MIN_Z, MAX_Z = -768, 768
	local MIN_Y, MAX_Y = -12, 80
	local CHUNK = 128 -- 32x32 celdas por bloque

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
					local esRoca = h > 30
					for iy = 1, sizeY do
						local wy = MIN_Y + (iy - 0.5) * PASO
						local diff = h - wy
						if diff >= PASO * 0.5 then
							colM[iy][iz] = if esRoca and wy > 22 then TerrenoRocas.materialEstrato(wx, wy, wz) else Enum.Material.Sand
							colO[iy][iz] = 1
						elseif diff > -PASO * 0.5 then
							colM[iy][iz] = if esRoca and wy > 22 then TerrenoRocas.materialEstrato(wx, wy, wz) else Enum.Material.Sand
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
	local resultado = workspace:Raycast(Vector3.new(x, 160, z), Vector3.new(0, -200, 0), params)
	return if resultado then resultado.Position.Y else 0
end

-- El relieve del horizonte se esculpe integramente con terreno organico Sandstone/Sand para evitar bordes recortados.
local function colocarRelievePBR(_carpeta: Instance)
	-- Reservado para cordilleras cerradas 360°; actualmente el anillo montanoso del Terrain crea el horizonte limpio de Arrakis.
end

local function construirMarDeDunas(carpeta: Instance, centro: Vector3)
	local grupo = Instance.new("Folder")
	grupo.Name = "MarDeDunas"
	grupo.Parent = carpeta

	-- Destellos de especia melange sobre las dunas reales del Erg Profundo
	for i = 1, 26 do
		local angulo = i * 1.85
		local radio = 24 + (i % 6) * 20
		local x = centro.X + math.cos(angulo) * radio
		local z = centro.Z + math.sin(angulo) * radio
		local y = alturaTerrenoEn(x, z)
		local brillo = Instance.new("Part")
		brillo.Name = "BrilloEspecia" .. i
		brillo.Size = Vector3.new(1.8, 0.25, 1.8)
		brillo.CFrame = CFrame.new(x, y + 0.18, z) * CFrame.Angles(0, angulo, 0)
		brillo.Color = ESPECIA
		brillo.Material = Enum.Material.Neon
		brillo.Anchored = true
		brillo.CanCollide = false
		brillo.CastShadow = false
		brillo.Parent = grupo
	end

	-- Afloramiento rocoso seguro en el borde del erg con martilleadores y ganchos de montador
	local roca = centro + Vector3.new(-95, 0, -85)
	TerrenoRocas.macizo(roca + Vector3.new(0, -2, 0), 20, 15, 13, "domo", 51, 30)
	TerrenoRocas.macizo(roca + Vector3.new(14, -2, -10), 6, 5, 18, "aguja", 52)
	local yRoca = alturaTerrenoEn(roca.X, roca.Z)
	ArrakisAsentamientos.crearMesaSuministros(grupo, "PuestoMartilleadorDunas", Vector3.new(roca.X, yRoca, roca.Z), {
		"Martilleador",
		"GanchosMontador",
		"CantimploraDestiltraje",
	})

	ArrakisWorld.PUNTOS.MarDeDunas = CFrame.lookAt(Vector3.new(roca.X, yRoca + 4.5, roca.Z + 10), centro + Vector3.new(0, 8, 0))
end

-- Balizas de piedra entre ciudades para orientarse en el mundo abierto
local function construirBalizasRuta(carpeta: Instance)
	local grupo = Instance.new("Folder")
	grupo.Name = "HitosRuta"
	grupo.Parent = carpeta
	local rutas = {
		Vector3.new(-240, 0, -210),
		Vector3.new(-120, 0, -105),
		Vector3.new(-220, 0, -405),
		Vector3.new(175, 0, -410),
		Vector3.new(210, 0, -25),
		Vector3.new(-205, 0, 165),
		Vector3.new(-200, 0, 390),
		Vector3.new(215, 0, 385),
	}
	for idx, pos in rutas do
		local y = alturaTerrenoEn(pos.X, pos.Z)
		-- Hito de roca natural (aguja de terreno con estratos), visible de lejos para orientarse
		TerrenoRocas.macizo(Vector3.new(pos.X, y - 2, pos.Z), 5.5, 4.5, 17, "aguja", 60 + idx, idx * 37)
		ArrakisAsentamientos.crearLuz(grupo, "LuzHito" .. idx, Vector3.new(pos.X + 7, y + 2, pos.Z), LUZ_CALIDA, 1.3, 34)
	end
end

-- Scatter organico 3D de rocas de arenisca y arbustos secos del desierto entre asentamientos (<= 240 piezas totales, cero planos).
local function construirScatterDesierto(carpeta: Instance)
	local grupo = Instance.new("Folder")
	grupo.Name = "ScatterDesierto3D"
	grupo.Parent = carpeta

	local rng = Random.new(20261214)
	local piezas = 0
	local MAX_PIEZAS = 240

	for _ = 1, 140 do
		if piezas >= MAX_PIEZAS then
			break
		end
		local x = rng:NextNumber(-580, 580)
		local z = rng:NextNumber(-580, 580)
		-- Solo fuera de las mesetas planas de los asentamientos
		if factorPlanicie(x, z) > 0.35 then
			local y = alturaTerrenoEn(x, z)
			if y > -1 and y < 38 then
				if rng:NextNumber() < 0.62 then
					-- Roca de arenisca 3D semienterrada con volumen real
					local sx = rng:NextNumber(2.8, 7.2)
					local sy = rng:NextNumber(1.6, 4.2)
					local sz = rng:NextNumber(2.6, 6.8)
					local roca = Instance.new("Part")
					roca.Name = "RocaDesierto3D"
					roca.Shape = Enum.PartType.Ball
					roca.Size = Vector3.new(sx, sy, sz)
					roca.Color = Color3.fromRGB(148 + rng:NextInteger(-14, 14), 114 + rng:NextInteger(-10, 10), 78 + rng:NextInteger(-8, 8))
					roca.Material = Enum.Material.Limestone
					roca.Anchored = true
					roca.CanCollide = (sx >= 5.0)
					roca.CFrame = CFrame.new(x, y + sy * 0.25, z) * CFrame.Angles(rng:NextNumber(-0.3, 0.3), rng:NextNumber(0, math.pi * 2), rng:NextNumber(-0.3, 0.3))
					roca.Parent = grupo
					piezas += 1
				else
					-- Arbusto seco 3D del desierto (3 ramas cilindricas inclinadas con volumen)
					for rama = 1, 3 do
						if piezas >= MAX_PIEZAS then
							break
						end
						local ang = rama * 2.1 + rng:NextNumber(-0.4, 0.4)
						local alto = rng:NextNumber(1.4, 2.5)
						local palo = Instance.new("Part")
						palo.Name = "ArbustoSeco3D"
						palo.Shape = Enum.PartType.Cylinder
						palo.Size = Vector3.new(alto, 0.24, 0.24)
						palo.Color = Color3.fromRGB(118, 92, 62)
						palo.Material = Enum.Material.Wood
						palo.Anchored = true
						palo.CanCollide = false
						palo.CFrame = CFrame.new(x + math.cos(ang) * 0.4, y + alto * 0.35, z + math.sin(ang) * 0.4)
							* CFrame.Angles(0, ang, math.rad(55))
						palo.Parent = grupo
						piezas += 1
					end
				end
			end
		end
	end
end

local function construirAmbiente()
	Lighting.ClockTime = 15.1
	Lighting.GeographicLatitude = 20
	Lighting.Brightness = 3.1
	Lighting.GlobalShadows = true
	Lighting.ShadowSoftness = Config.Ambiente.ShadowSoftness -- sombras suaves; ShadowMap como Marvel, va bien en Quest
	Lighting.EnvironmentDiffuseScale = 0.85
	Lighting.EnvironmentSpecularScale = 0.9
	Lighting.OutdoorAmbient = Color3.fromRGB(156, 130, 96)
	Lighting.Ambient = Color3.fromRGB(108, 88, 64)
	Lighting.ColorShift_Top = Color3.fromRGB(255, 224, 174)
	Lighting.ColorShift_Bottom = Color3.fromRGB(174, 134, 88)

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
	atmosfera.Density = Config.Ambiente.AtmosferaDensidad
	atmosfera.Offset = 0.14
	atmosfera.Color = Color3.fromRGB(224, 178, 122)
	atmosfera.Decay = Color3.fromRGB(124, 86, 52)
	atmosfera.Glare = 0.34
	atmosfera.Haze = Config.Ambiente.AtmosferaHaze -- calima de polvo en el horizonte

	local bloom = Lighting:FindFirstChild("DuneBloom") :: BloomEffect?
	if not bloom then
		bloom = Instance.new("BloomEffect")
		bloom.Name = "DuneBloom"
		bloom.Parent = Lighting
	end
	bloom.Intensity = Config.Ambiente.BloomNormal
	bloom.Size = 26
	bloom.Threshold = 1.02

	local rayos = Lighting:FindFirstChild("DuneSunRays") :: SunRaysEffect?
	if not rayos then
		rayos = Instance.new("SunRaysEffect")
		rayos.Name = "DuneSunRays"
		rayos.Parent = Lighting
	end
	rayos.Intensity = Config.Ambiente.RayosIntensidad
	rayos.Spread = Config.Ambiente.RayosSpread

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
	dof.FarIntensity = 0.12
	dof.FocusDistance = 75
	dof.InFocusRadius = 150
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
	-- Terrain.Decoration no es scriptable en runtime: va en su propio pcall para no cancelar SetMaterialColor!
	pcall(function()
		Terrain.Decoration = false
	end)
	pcall(function()
		Terrain:SetMaterialColor(Enum.Material.Sand, Color3.fromRGB(204, 158, 98))
		Terrain:SetMaterialColor(Enum.Material.Sandstone, Color3.fromRGB(158, 114, 72))
		Terrain:SetMaterialColor(Enum.Material.Slate, Color3.fromRGB(118, 86, 58)) -- estratos de roca calidos (sin tono turquesa)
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
	construirScatterDesierto(mundo)

	return mundo
end

return ArrakisWorld
