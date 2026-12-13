-- Cielo e iluminación de cada zona. Roblox solo tiene una iluminación para todo
-- el juego, así que el cliente (client/Ambiente.luau) la cambia en local según
-- dónde esté el jugador. Solo datos: para ajustar el aspecto se toca aquí.
-- Pensado para Quest 3: Atmosphere y nubes (baratas), pocas luces y sin sombras
-- de más.
local C = Color3.fromRGB

local Ambientes = {}

Ambientes.Zonas = {
	{
		id = "TVA",
		centro = Vector3.new(0, 0, 0),
		radio = 250,
		luz = { ClockTime = 0, Brightness = 2, Ambient = C(125, 105, 90), OutdoorAmbient = C(115, 100, 85), EnvironmentDiffuseScale = 0.4, EnvironmentSpecularScale = 0.6, ExposureCompensation = 0 },
		atmosfera = { Density = 0, Offset = 0, Haze = 0, Glare = 0, Color = C(200, 170, 140), Decay = C(90, 70, 60) },
		tinte = { TintColor = C(255, 246, 234), Contrast = 0.08, Saturation = -0.08, Brightness = 0 },
		nubes = 0,
	},
	{
		id = "NuevaYork",
		centro = Vector3.new(1000, 0, 0),
		radio = 450,
		luz = { ClockTime = 15.5, GeographicLatitude = 40.7, Brightness = 3, Ambient = C(70, 72, 80), OutdoorAmbient = C(120, 122, 130), EnvironmentDiffuseScale = 0.6, EnvironmentSpecularScale = 0.8, ExposureCompensation = 0 },
		atmosfera = { Density = 0.32, Offset = 0.2, Haze = 1.4, Glare = 0.3, Color = C(200, 205, 215), Decay = C(110, 120, 140) },
		tinte = { TintColor = C(255, 252, 248), Contrast = 0.06, Saturation = -0.05, Brightness = 0 },
		nubes = 0.5,
		colorNubes = C(235, 238, 242),
	},
	{
		-- Atardecer dorado de Black Panther: calima cálida y sol bajo
		id = "Wakanda",
		centro = Vector3.new(-1600, 0, 0),
		radio = 450,
		luz = { ClockTime = 16.8, GeographicLatitude = -1, Brightness = 3.2, Ambient = C(86, 74, 62), OutdoorAmbient = C(140, 122, 102), EnvironmentDiffuseScale = 0.7, EnvironmentSpecularScale = 0.8, ExposureCompensation = 0.1 },
		atmosfera = { Density = 0.36, Offset = 0.25, Haze = 2.2, Glare = 0.7, Color = C(232, 204, 166), Decay = C(150, 108, 80) },
		tinte = { TintColor = C(255, 242, 226), Contrast = 0.1, Saturation = 0.05, Brightness = 0 },
		nubes = 0.55,
		colorNubes = C(250, 236, 220),
	},
	{
		-- Nuevo Asgard (Endgame): mediodía nublado de Noruega, luz fría y bruma de mar
		id = "NuevoAsgard",
		centro = Vector3.new(0, 0, 1600),
		radio = 450,
		luz = { ClockTime = 11.5, GeographicLatitude = 59.3, Brightness = 2.2, Ambient = C(78, 84, 92), OutdoorAmbient = C(128, 136, 146), EnvironmentDiffuseScale = 0.6, EnvironmentSpecularScale = 0.6, ExposureCompensation = 0 },
		atmosfera = { Density = 0.4, Offset = 0.15, Haze = 2.4, Glare = 0.1, Color = C(196, 206, 214), Decay = C(120, 132, 146) },
		tinte = { TintColor = C(240, 246, 255), Contrast = 0.08, Saturation = -0.12, Brightness = 0 },
		nubes = 0.8,
		colorNubes = C(206, 212, 220),
	},
}

-- Zona más cercana al punto (en horizontal), o nil si no está en ninguna
function Ambientes.zonaEn(pos: Vector3)
	local best, bestD = nil, math.huge
	for _, z in Ambientes.Zonas do
		local d = Vector2.new(pos.X - z.centro.X, pos.Z - z.centro.Z).Magnitude
		if d < z.radio and d < bestD then
			best, bestD = z, d
		end
	end
	return best
end

return Ambientes
