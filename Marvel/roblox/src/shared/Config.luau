-- Configuración compartida de Marvel VR (TVA). Solo datos: nada de IA generativa.
local Config = {}

-- Héroes seleccionables (README de Marvel). "world" es el mundo de su campaña.
Config.Heroes = {
	{ id = "loki", name = "Loki", world = "Asgard", color = Color3.fromRGB(46, 139, 87) },
	{ id = "thor", name = "Thor", world = "Asgard", color = Color3.fromRGB(70, 110, 200) },
	{ id = "strange", name = "Doctor Strange", world = "Nueva York", color = Color3.fromRGB(170, 40, 50) },
	{ id = "wanda", name = "Wanda Maximoff", world = "Nueva York", color = Color3.fromRGB(190, 30, 60) },
	{ id = "vision", name = "Vision", world = "Nueva York", color = Color3.fromRGB(200, 170, 60) },
	{ id = "spiderman", name = "Spider-Man", world = "Nueva York", color = Color3.fromRGB(200, 30, 40) },
	{ id = "tchalla", name = "T'Challa", world = "Wakanda", color = Color3.fromRGB(90, 60, 160) },
	{ id = "shuri", name = "Shuri", world = "Wakanda", color = Color3.fromRGB(140, 90, 200) },
	{ id = "okoye", name = "Okoye", world = "Wakanda", color = Color3.fromRGB(180, 50, 40) },
}

Config.HeroById = {}
for _, hero in Config.Heroes do
	Config.HeroById[hero.id] = hero
end

-- Manos (1 stud ≈ 28 cm). Valores pensados para ajustarse probando en el visor.
Config.Hand = {
	Reach = 1.3, -- radio de agarre desde la palma (studs)
	DesktopReach = 5, -- radio de agarre en modo escritorio (sin visor)
	PressRadius = 0.18, -- holgura del dedo índice al pulsar botones físicos
	GloveColor = Color3.fromRGB(38, 36, 44),
	-- Giro de la mano respecto al mando de Quest. Si en el visor las palmas salen
	-- mirando hacia donde no toca, se corrige aquí (grados).
	RollRight = -90,
	RollLeft = 90,
	Pitch = -15,
}

Config.Server = {
	MaxGrabDistance = 25, -- distancia máxima del personaje al objeto para aceptar un agarre
	SaveCooldown = 10, -- segundos entre guardados
	DataStoreName = "MarvelProgress_v1",
}

return Config
