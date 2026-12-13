-- Configuracion compartida de Dune Experience VR.
local Config = {}

Config.Titulo = "Dune Experience VR"
Config.Lugares = { "Arrakeen", "SietchTabr", "Canyones", "MarDeDunas", "CamposEspecia", "InstalacionesHarkonnen", "Refugios", "ZonaAterrizaje" }
Config.MaxNPC = 29
Config.Estilo = "First Hand, manos robot y desierto cinematografico"
Config.Plataformas = { "MetaQuest2", "MetaQuest3", "MetaQuest3S", "PC", "Movil" }

-- Medidas y controles de las manos de primera persona.
Config.Mano = {
	Alcance = 1.3,
	AlcanceEscritorio = 5,
	RollRight = -90,
	RollLeft = 90,
	Pitch = -15,
	Palma = Color3.fromRGB(145, 143, 132),
	Juntas = Color3.fromRGB(35, 38, 42),
	LuzDedos = Color3.fromRGB(70, 170, 255),
	Pulgar = Color3.fromRGB(155, 105, 62),
	Manga = Color3.fromRGB(82, 56, 38),
	MangaAnillos = Color3.fromRGB(61, 41, 28),
}

Config.Servidor = {
	MaxDistanciaAgarre = 25,
	DataStore = "DuneProgreso_v1",
}

return Config
