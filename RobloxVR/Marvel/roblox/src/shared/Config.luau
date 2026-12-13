-- Configuración compartida de Marvel VR (TVA). Solo datos: nada de IA generativa.
local Config = {}

Config.Titulo = "Marvel Experience VR"
Config.Lugares = { "TVA", "NuevaYork", "Wakanda", "Asgard" }
Config.MaxNPC = 29 -- límite global de NPC en todo el juego
Config.Estilo = "Semi-realista fiel al UCM, mallas PBR, nada de bloques ni avatar genérico"
Config.Plataformas = { "MetaQuest2", "MetaQuest3", "MetaQuest3S", "PC", "Movil" }

-- Héroes seleccionables. glove: aspecto de las manos en primera persona con
-- diseños originales (colores y materiales), no copias de trajes de las películas.
local M = Enum.Material
Config.Heroes = {
	{ id = "loki", name = "Loki", world = "Asgard", color = Color3.fromRGB(46, 139, 87),
		glove = { color = Color3.fromRGB(30, 60, 40), material = M.Leather, accent = Color3.fromRGB(200, 160, 60), accentMaterial = M.Metal } },
	{ id = "thor", name = "Thor", world = "Asgard", color = Color3.fromRGB(70, 110, 200),
		glove = { color = Color3.fromRGB(55, 58, 64), material = M.Leather, accent = Color3.fromRGB(190, 195, 205), accentMaterial = M.Metal, glow = Color3.fromRGB(140, 190, 255) } },
	{ id = "strange", name = "Doctor Strange", world = "Nueva York", color = Color3.fromRGB(170, 40, 50),
		glove = { color = Color3.fromRGB(70, 46, 36), material = M.Leather, accent = Color3.fromRGB(190, 150, 70), accentMaterial = M.Metal, glow = Color3.fromRGB(255, 160, 40) } },
	{ id = "wanda", name = "Wanda Maximoff", world = "Nueva York", color = Color3.fromRGB(190, 30, 60),
		glove = { color = Color3.fromRGB(90, 20, 30), material = M.Leather, accent = Color3.fromRGB(150, 30, 45), accentMaterial = M.Metal, glow = Color3.fromRGB(255, 50, 80) } },
	{ id = "vision", name = "Vision", world = "Nueva York", color = Color3.fromRGB(200, 170, 60),
		glove = { color = Color3.fromRGB(120, 40, 50), material = M.SmoothPlastic, accent = Color3.fromRGB(60, 110, 70), accentMaterial = M.Metal, glow = Color3.fromRGB(255, 220, 90) } },
	{ id = "spiderman", name = "Spider-Man", world = "Nueva York", color = Color3.fromRGB(200, 30, 40),
		glove = { color = Color3.fromRGB(170, 25, 35), material = M.Fabric, accent = Color3.fromRGB(30, 45, 110), accentMaterial = M.Fabric } },
	{ id = "tchalla", name = "T'Challa", world = "Wakanda", color = Color3.fromRGB(90, 60, 160),
		glove = { color = Color3.fromRGB(22, 22, 26), material = M.Fabric, accent = Color3.fromRGB(150, 150, 160), accentMaterial = M.Metal, glow = Color3.fromRGB(150, 90, 255) } },
	{ id = "shuri", name = "Shuri", world = "Wakanda", color = Color3.fromRGB(140, 90, 200),
		glove = { color = Color3.fromRGB(40, 36, 50), material = M.SmoothPlastic, accent = Color3.fromRGB(200, 200, 210), accentMaterial = M.Metal, glow = Color3.fromRGB(170, 120, 255) } },
	{ id = "okoye", name = "Okoye", world = "Wakanda", color = Color3.fromRGB(180, 50, 40),
		glove = { color = Color3.fromRGB(120, 30, 28), material = M.Leather, accent = Color3.fromRGB(210, 170, 70), accentMaterial = M.Metal } },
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
	GloveColor = Color3.fromRGB(72, 64, 70),
	-- Giro de la mano respecto al mando de Quest. Si en el visor las palmas salen
	-- mirando hacia donde no toca, se corrige aquí (grados).
	RollRight = -90,
	RollLeft = 90,
	Pitch = -15,
}

-- Zonas del mapa (todas en el mismo lugar, separadas por distancia). El cliente
-- las usa para cambiar cielo y luz al entrar en cada una; lo que no cae en
-- ninguna es la TVA (interior).
Config.Zonas = {
	{ id = "asgard", centro = Vector3.new(0, 0, 3000), medio = 1000 },
	{ id = "nuevayork", centro = Vector3.new(1000, 0, 0), medio = 400 },
}

Config.Server = {
	MaxGrabDistance = 25, -- distancia máxima del personaje al objeto para aceptar un agarre
	SaveCooldown = 10, -- segundos entre guardados
	DataStoreName = "MarvelProgress_v1",
}

return Config
