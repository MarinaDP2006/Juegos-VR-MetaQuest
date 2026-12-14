-- Rocas de Arrakis hechas con Terrain de verdad (nada de Parts): mesetas con acantilados, domos, agujas,
-- estratos de color y tallado de cuevas con ruido para que nada quede liso ni redondo de mas.
local TerrenoRocas = {}

local Terrain = workspace.Terrain
local PASO = 4 -- resolucion de voxel de Roblox

-- Estratos de abajo arriba (Slate tiene color calido; no se usa Rock para no tener tonos verdosos).
local ESTRATOS = {
	Enum.Material.Sandstone,
	Enum.Material.Sandstone,
	Enum.Material.Slate,
	Enum.Material.Sandstone,
	Enum.Material.Slate,
	Enum.Material.Sandstone,
}
local GROSOR_ESTRATO = 5

-- Material segun la altura, con algo de ruido para que las capas no sean rectas.
function TerrenoRocas.materialEstrato(x: number, y: number, z: number): Enum.Material
	local ondulacion = math.noise(x / 40, z / 40, 3.3) * 3
	local capa = math.floor((y + ondulacion) / GROSOR_ESTRATO) % #ESTRATOS + 1
	return ESTRATOS[capa]
end

export type Perfil = "meseta" | "domo" | "aguja"

-- Altura de la roca (relativa a su base) en un punto, segun la distancia normalizada al centro (0 centro, 1 borde).
local function alturaPerfil(perfil: Perfil, d: number, alto: number, ruidoCima: number): number
	if d >= 1 then
		return -math.huge
	end
	if perfil == "meseta" then
		-- Cima casi plana y acantilado fuerte en el ultimo 30 % del radio.
		local t = math.clamp((1 - d) / 0.3, 0, 1)
		local acantilado = t * t * (3 - 2 * t)
		return alto * acantilado + ruidoCima * 4 * acantilado
	elseif perfil == "aguja" then
		return alto * (1 - d) ^ 0.6 + ruidoCima * 2
	end
	-- domo
	return alto * math.sqrt(1 - d * d) + ruidoCima * 3
end

-- Crea una masa de roca con ruido y la mezcla con el terreno que ya hay (no borra la arena de alrededor).
-- base: centro de la base. radioX/radioZ: tamano. alto: altura. rotY: giro en grados. semilla: cambia la forma.
function TerrenoRocas.macizo(base: Vector3, radioX: number, radioZ: number, alto: number, perfil: Perfil, semilla: number, rotY: number?)
	local margen = PASO * 2
	local radioMax = math.max(radioX, radioZ) * 1.25 + margen
	local minimo = Vector3.new(base.X - radioMax, base.Y - PASO * 2, base.Z - radioMax)
	local maximo = Vector3.new(base.X + radioMax, base.Y + alto + 12, base.Z + radioMax)
	local region = Region3.new(minimo, maximo):ExpandToGrid(PASO)
	local materiales, ocupaciones = Terrain:ReadVoxels(region, PASO)
	local tam = materiales.Size
	local esquina = region.CFrame.Position - region.Size / 2
	local giro = math.rad(rotY or 0)
	local cosG, senG = math.cos(giro), math.sin(giro)

	for ix = 1, tam.X do
		local wx = esquina.X + (ix - 0.5) * PASO
		for iz = 1, tam.Z do
			local wz = esquina.Z + (iz - 0.5) * PASO
			local dx, dz = wx - base.X, wz - base.Z
			-- Girar al sistema local de la roca
			local lx = dx * cosG - dz * senG
			local lz = dx * senG + dz * cosG
			-- Borde erosionado: el radio cambia con el ruido
			local erosion = 1 + math.noise(lx / 18, lz / 18, semilla) * 0.22 + math.noise(lx / 7, lz / 7, semilla + 5) * 0.08
			local d = math.sqrt((lx / radioX) ^ 2 + (lz / radioZ) ^ 2) / erosion
			local ruidoCima = math.noise(lx / 12, lz / 12, semilla + 11)
			local h = alturaPerfil(perfil, d, alto, ruidoCima)
			if h > 0 then
				local cima = base.Y + h
				for iy = 1, tam.Y do
					local wy = esquina.Y + (iy - 0.5) * PASO
					local diff = cima - wy
					local occ = if diff >= PASO * 0.5 then 1 elseif diff > -PASO * 0.5 then math.clamp((diff + PASO * 0.5) / PASO, 0, 1) else 0
					if occ > ocupaciones[ix][iy][iz] then
						ocupaciones[ix][iy][iz] = occ
						materiales[ix][iy][iz] = TerrenoRocas.materialEstrato(wx, wy, wz)
					end
				end
			end
		end
	end
	Terrain:WriteVoxels(region, PASO, materiales, ocupaciones)
end

-- Talla un hueco (cueva, pasillo) con bolas de aire de radio irregular a lo largo de un camino.
function TerrenoRocas.tallarTunel(desde: Vector3, hasta: Vector3, radio: number, semilla: number)
	local largo = (hasta - desde).Magnitude
	local pasos = math.max(1, math.ceil(largo / (radio * 0.5)))
	for i = 0, pasos do
		local t = i / pasos
		local p = desde:Lerp(hasta, t)
		local r = radio * (1 + math.noise(t * 4, semilla, 0.5) * 0.18)
		local desvio = Vector3.new(math.noise(t * 3, semilla, 2.1), math.noise(t * 3, semilla, 4.7) * 0.4, math.noise(t * 3, semilla, 7.3)) * radio * 0.25
		Terrain:FillBall(p + desvio, r, Enum.Material.Air)
	end
end

-- Talla una sala irregular: una bola grande y varias pequenas alrededor.
function TerrenoRocas.tallarSala(centro: Vector3, radio: number, semilla: number)
	Terrain:FillBall(centro, radio, Enum.Material.Air)
	for i = 1, 5 do
		local ang = i * 1.257 + semilla
		local off = Vector3.new(math.cos(ang), math.noise(i, semilla, 1.9) * 0.3, math.sin(ang)) * radio * 0.55
		Terrain:FillBall(centro + off, radio * (0.55 + (math.noise(i, semilla, 3.1) + 1) * 0.15), Enum.Material.Air)
	end
end

-- Suelo de terreno plano (para caminar comodo dentro de cuevas o caminos). superficieY = altura del suelo.
function TerrenoRocas.suelo(centro: Vector3, tamanoX: number, tamanoZ: number, superficieY: number, material: Enum.Material, rotY: number?)
	local grosor = PASO
	local cf = CFrame.new(centro.X, superficieY - grosor / 2, centro.Z) * CFrame.Angles(0, math.rad(rotY or 0), 0)
	Terrain:FillBlock(cf, Vector3.new(tamanoX, grosor, tamanoZ), material)
end

return TerrenoRocas
