-- Construye una primera version jugable de Arrakis con terreno suave y formas organicas.
local Lighting = game:GetService("Lighting")
local Terrain = workspace.Terrain

local ArrakisWorld = {}

local PIEDRA = Color3.fromRGB(105, 94, 78)
local PIEDRA_CLARA = Color3.fromRGB(157, 145, 122)
local COBRE = Color3.fromRGB(134, 83, 49)
local OSCURO = Color3.fromRGB(45, 43, 40)
local ESPECIA = Color3.fromRGB(220, 151, 53)

local function nuevaForma(
	nombre: string,
	tamano: Vector3,
	posicion: Vector3,
	color: Color3,
	material: Enum.Material,
	forma: Enum.PartType,
	padre: Instance,
	rotacion: CFrame?
): Part
	local pieza = Instance.new("Part")
	pieza.Name = nombre
	pieza.Size = tamano
	pieza.Color = color
	pieza.Material = material
	pieza.Shape = forma
	pieza.Anchored = true
	pieza.CanCollide = true
	pieza.CanQuery = true
	pieza.CanTouch = true
	pieza.CastShadow = true
	pieza.TopSurface = Enum.SurfaceType.Smooth
	pieza.BottomSurface = Enum.SurfaceType.Smooth
	pieza.CFrame = CFrame.new(posicion) * (rotacion or CFrame.new())
	pieza.Parent = padre
	return pieza
end

local function crearCilindroVertical(nombre: string, centro: Vector3, altura: number, diametro: number, color: Color3, material: Enum.Material, padre: Instance): Part
	local centroAlzado = centro + Vector3.new(0, altura / 2, 0)
	return nuevaForma(
		nombre,
		Vector3.new(altura, diametro, diametro),
		centroAlzado,
		color,
		material,
		Enum.PartType.Cylinder,
		padre,
		CFrame.Angles(0, 0, math.rad(90))
	)
end

local function crearTorre(padre: Instance, nombre: string, base: Vector3, altura: number, diametro: number, color: Color3, material: Enum.Material)
	crearCilindroVertical(nombre, base, altura, diametro, color, material, padre)
	nuevaForma(
		nombre .. "Cupula",
		Vector3.new(diametro * 1.08, diametro * 0.72, diametro * 1.08),
		base + Vector3.new(0, altura + diametro * 0.17, 0),
		color:Lerp(Color3.new(1, 1, 1), 0.12),
		material,
		Enum.PartType.Ball,
		padre
	)
end

local function zona(carpeta: Instance, nombre: string): Folder
	local grupo = Instance.new("Folder")
	grupo.Name = nombre
	grupo.Parent = carpeta
	return grupo
end

local function formarDunas(centro: Vector3, carpeta: Instance)
	for x = -2, 2 do
		for z = -2, 2 do
			local radio = 23 + ((x * 19 + z * 13 + 80) % 12)
			local altura = radio * 0.34 + math.abs(math.sin(x * 1.7 + z)) * 5
			local punto = centro + Vector3.new(x * 27, altura, z * 27)
			Terrain:FillBall(punto, radio, Enum.Material.Sand)
		end
	end

	for i = 1, 8 do
		local angulo = i * math.pi / 4
		local posicion = centro + Vector3.new(math.cos(angulo) * 55, 1, math.sin(angulo) * 55)
		Terrain:FillBall(posicion, 17 + (i % 3) * 3, Enum.Material.Sand)
	end

	for i = 1, 12 do
		local angulo = i * 2.4
		local radio = 16 + (i % 4) * 5
		local punto = centro + Vector3.new(math.cos(angulo) * radio, 2, math.sin(angulo) * radio)
		nuevaForma(
			"BrilloEspecia" .. i,
			Vector3.new(0.7, 0.35, 0.7),
			punto,
			ESPECIA,
			Enum.Material.Neon,
			Enum.PartType.Ball,
			carpeta
		)
	end
end

local function construirArrakeen(carpeta: Instance, centro: Vector3)
	local grupo = zona(carpeta, "Arrakeen")
	local torres = {
		{ -35, -22, 18, 12 }, { -18, 12, 24, 15 }, { 7, -28, 20, 13 },
		{ 29, -7, 16, 11 }, { 20, 23, 21, 14 }, { -10, 34, 15, 10 },
		{ -43, 12, 13, 9 }, { 43, 18, 14, 9 }, { 1, 3, 30, 19 },
	}
	for i, dato in torres do
		local punto = centro + Vector3.new(dato[1], 0, dato[2])
		crearTorre(grupo, "TorrePiedra" .. i, punto, dato[3], dato[4], PIEDRA_CLARA, Enum.Material.Sandstone)
	end

	local palacio = centro + Vector3.new(0, 0, -48)
	crearTorre(grupo, "PalacioCentral", palacio, 31, 24, PIEDRA_CLARA, Enum.Material.Sandstone)
	crearTorre(grupo, "AlaPalacioIzquierda", palacio + Vector3.new(-20, 0, 8), 20, 15, PIEDRA, Enum.Material.Sandstone)
	crearTorre(grupo, "AlaPalacioDerecha", palacio + Vector3.new(20, 0, 8), 23, 16, PIEDRA, Enum.Material.Sandstone)

	local puerto = centro + Vector3.new(70, 0, -16)
	nuevaForma(
		"PlataformaPuertoEspacial",
		Vector3.new(3, 78, 78),
		puerto + Vector3.new(0, 1.5, 0),
		PIEDRA,
		Enum.Material.Slate,
		Enum.PartType.Cylinder,
		grupo,
		CFrame.Angles(0, 0, math.rad(90))
	)
	crearTorre(grupo, "TorreControlPuerto", puerto + Vector3.new(0, 0, 39), 13, 9, PIEDRA_CLARA, Enum.Material.Sandstone)

	crearTorre(grupo, "BaseAtreides", centro + Vector3.new(-58, 0, 42), 11, 18, Color3.fromRGB(112, 121, 119), Enum.Material.Metal)
	crearTorre(grupo, "BaseHarkonnen", centro + Vector3.new(57, 0, 39), 13, 20, OSCURO, Enum.Material.Metal)

	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "SpawnArrakeen"
	spawn.Size = Vector3.new(8, 1, 8)
	spawn.Position = centro + Vector3.new(0, 1, 0)
	spawn.Transparency = 1
	spawn.Anchored = true
	spawn.Neutral = true
	spawn.Parent = grupo
end

local function construirSietch(carpeta: Instance, centro: Vector3)
	local grupo = zona(carpeta, "SietchTabr")
	Terrain:FillBall(centro + Vector3.new(0, 13, 0), 38, Enum.Material.Rock)
	for i = 0, 4 do
		Terrain:FillBall(centro + Vector3.new(0, 8, -29 + i * 9), 8, Enum.Material.Air)
	end
	Terrain:FillBall(centro + Vector3.new(0, 8, 19), 10, Enum.Material.Air)

	nuevaForma(
		"DepositoAgua",
		Vector3.new(2, 11, 11),
		centro + Vector3.new(16, 5.5, 4),
		Color3.fromRGB(59, 93, 103),
		Enum.Material.Glass,
		Enum.PartType.Cylinder,
		grupo,
		CFrame.Angles(0, 0, math.rad(90))
	).Transparency = 0.2
	crearTorre(grupo, "ColumnaInterior", centro + Vector3.new(-13, 0, 6), 7, 5, PIEDRA_CLARA, Enum.Material.Rock)
end

local function construirCanones(carpeta: Instance, centro: Vector3)
	zona(carpeta, "Canyones")
	for i = -3, 3 do
		local altura = 28 + math.abs(i) * 3
		Terrain:FillBall(centro + Vector3.new(i * 19, altura * 0.48, -22), altura, Enum.Material.Rock)
		Terrain:FillBall(centro + Vector3.new(i * 19 + 8, altura * 0.42, 22), altura * 0.9, Enum.Material.Rock)
	end
	for i = -2, 2 do
		Terrain:FillBall(centro + Vector3.new(i * 31, 12, 0), 11, Enum.Material.Air)
	end
end

local function construirCampoEspecia(carpeta: Instance, centro: Vector3)
	local grupo = zona(carpeta, "CamposEspecia")
	for i = 1, 18 do
		local x = ((i * 37) % 88) - 44
		local z = ((i * 53) % 72) - 36
		local punto = centro + Vector3.new(x, 0.6, z)
		nuevaForma(
			"CristalEspecia" .. i,
			Vector3.new(0.7, 1.8 + (i % 4) * 0.45, 0.7),
			punto + Vector3.new(0, 0.8, 0),
			ESPECIA,
			Enum.Material.Neon,
			Enum.PartType.Ball,
			grupo
		)
	end

	local cosechadora = centro + Vector3.new(0, 0, -26)
	crearCilindroVertical("CuerpoCosechadora", cosechadora, 8, 18, PIEDRA, Enum.Material.Metal, grupo)
	nuevaForma(
		"CabinaCosechadora",
		Vector3.new(9, 6, 9),
		cosechadora + Vector3.new(0, 9, 0),
		Color3.fromRGB(71, 79, 79),
		Enum.Material.Metal,
		Enum.PartType.Ball,
		grupo
	)
end

local function construirCarthag(carpeta: Instance, centro: Vector3)
	local grupo = zona(carpeta, "InstalacionesHarkonnen")
	for i = 1, 7 do
		local x = ((i * 23) % 64) - 32
		local z = ((i * 31) % 54) - 27
		crearTorre(
			grupo,
			"ChimeneaIndustrial" .. i,
			centro + Vector3.new(x, 0, z),
			16 + (i % 3) * 7,
			8 + (i % 2) * 4,
			OSCURO,
			Enum.Material.Metal
		)
	end
	for i = 1, 3 do
		nuevaForma(
			"TuberiaIndustrial" .. i,
			Vector3.new(50, 5, 5),
			centro + Vector3.new(0, 8 + i * 7, -22 + i * 20),
			PIEDRA,
			Enum.Material.Metal,
			Enum.PartType.Cylinder,
			grupo
		)
	end
end

local function construirRefugios(carpeta: Instance, centro: Vector3)
	local grupo = zona(carpeta, "Refugios")
	for i = 1, 4 do
		local x = (i - 2.5) * 13
		local altura = 6 + (i % 2) * 2
		nuevaForma(
			"RefugioDomo" .. i,
			Vector3.new(12, altura * 1.35, 12),
			centro + Vector3.new(x, altura * 0.45, 0),
			Color3.fromRGB(104, 78, 55),
			Enum.Material.Fabric,
			Enum.PartType.Ball,
			grupo
		)
	end
end

local function construirZonaAterrizaje(carpeta: Instance, centro: Vector3)
	local grupo = zona(carpeta, "ZonaAterrizaje")
	nuevaForma(
		"PlataformaAterrizaje",
		Vector3.new(2, 54, 54),
		centro + Vector3.new(0, 1, 0),
		PIEDRA_CLARA,
		Enum.Material.Slate,
		Enum.PartType.Cylinder,
		grupo,
		CFrame.Angles(0, 0, math.rad(90))
	)
	nuevaForma(
		"AnilloAterrizaje",
		Vector3.new(0.4, 62, 62),
		centro + Vector3.new(0, 2.2, 0),
		COBRE,
		Enum.Material.Metal,
		Enum.PartType.Cylinder,
		grupo,
		CFrame.Angles(0, 0, math.rad(90))
	)
end

local function construirAmbiente()
	Lighting.Technology = Enum.Technology.Future
	Lighting.ClockTime = 14
	Lighting.Brightness = 2
	Lighting.OutdoorAmbient = Color3.fromRGB(146, 127, 102)

	local atmosfera = Lighting:FindFirstChildOfClass("Atmosphere")
	if not atmosfera then
		atmosfera = Instance.new("Atmosphere")
		atmosfera.Parent = Lighting
	end
	atmosfera.Density = 0.28
	atmosfera.Offset = 0.15
	atmosfera.Color = Color3.fromRGB(222, 190, 145)
	atmosfera.Decay = Color3.fromRGB(118, 93, 69)
	atmosfera.Glare = 0.18
	atmosfera.Haze = 1.3
end

function ArrakisWorld.build()
	local existente = workspace:FindFirstChild("Lugares")
	if existente then
		existente:Destroy()
	end

	local mundo = Instance.new("Folder")
	mundo.Name = "Lugares"
	mundo.Parent = workspace

	Terrain:SetMaterialColor(Enum.Material.Sand, Color3.fromRGB(173, 145, 101))
	Terrain:SetMaterialColor(Enum.Material.Rock, PIEDRA)
	Terrain:FillBlock(CFrame.new(0, -12, 0), Vector3.new(700, 24, 700), Enum.Material.Sand)
	construirAmbiente()

	local centroArrakeen = Vector3.new(-205, 0, -178)
	formarDunas(Vector3.new(177, 0, 130), zona(mundo, "MarDeDunas"))
	construirArrakeen(mundo, centroArrakeen)
	construirSietch(mundo, Vector3.new(-158, 0, 134))
	construirCanones(mundo, Vector3.new(9, 0, 220))
	construirCampoEspecia(mundo, Vector3.new(169, 0, -79))
	construirCarthag(mundo, Vector3.new(68, 0, -210))
	construirRefugios(mundo, Vector3.new(-25, 0, -194))
	construirZonaAterrizaje(mundo, Vector3.new(10, 0, 4))

	for i = 1, 12 do
		local angulo = i * math.pi / 6
		local borde = Vector3.new(math.cos(angulo) * 315, 14, math.sin(angulo) * 315)
		Terrain:FillBall(borde, 30 + (i % 3) * 5, Enum.Material.Sand)
	end

	return mundo
end

return ArrakisWorld
