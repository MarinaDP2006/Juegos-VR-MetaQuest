-- Configuracion compartida de Dune Experience VR.
local Config = {}

Config.Titulo = "Dune Experience VR"
Config.Lugares = { "Arrakeen", "SietchTabr", "Canyones", "MarDeDunas", "CamposEspecia", "InstalacionesHarkonnen", "Refugios", "ZonaAterrizaje" }
Config.MaxNPC = 29
Config.Estilo = "First Hand, manos robot y desierto cinematografico"
Config.Plataformas = { "MetaQuest2", "MetaQuest3", "MetaQuest3S", "PC", "Movil" }

-- Facciones jugables fieles a las peliculas de Denis Villeneuve.
Config.Facciones = {
	{
		id = "Fremen",
		nombre = "Fremen",
		descripcion = "Hijos del desierto. Saben caminar sin ritmo y llamar al gusano con un martilleador.",
		color = Color3.fromRGB(196, 150, 92),
	},
	{
		id = "Atreides",
		nombre = "Casa Atreides",
		descripcion = "Defensores de Arrakeen. Honor, disciplina y pilotos de ornitopteros.",
		color = Color3.fromRGB(78, 112, 92),
	},
	{
		id = "Harkonnen",
		nombre = "Casa Harkonnen",
		descripcion = "Amos industriales de Carthag y las cosechadoras de especia.",
		color = Color3.fromRGB(92, 86, 86),
	},
}

Config.FaccionPorId = {}
for _, faccion in Config.Facciones do
	Config.FaccionPorId[faccion.id] = faccion
end

-- Informacion y centros de cada lugar de Arrakis.
Config.LugaresInfo = {
	Arrakeen = {
		nombre = "Arrakeen",
		descripcion = "Ciudad amurallada de piedra, palacio, puerto espacial y bases Atreides y Harkonnen.",
		centro = Vector3.new(-205, 0, -178),
		radio = 115,
		arenaAbierta = false,
	},
	SietchTabr = {
		nombre = "Sietch Tabr",
		descripcion = "Cuevas Fremen excavadas en roca con sala comun y depositos de agua.",
		centro = Vector3.new(-158, 0, 134),
		radio = 60,
		arenaAbierta = false,
	},
	Canyones = {
		nombre = "Canones de la Muralla Escudo",
		descripcion = "Paso rocoso que protege la cuenca de las tormentas y los gusanos.",
		centro = Vector3.new(9, 0, 220),
		radio = 85,
		arenaAbierta = false,
	},
	MarDeDunas = {
		nombre = "Mar de Dunas",
		descripcion = "Erg profundo con dunas enormes, especia brillante y territorio de Shai-Hulud.",
		centro = Vector3.new(177, 0, 130),
		radio = 95,
		arenaAbierta = true,
	},
	CamposEspecia = {
		nombre = "Campos de Especia",
		descripcion = "Zona de recoleccion con cosechadoras, cristales de melange y riesgo de gusano.",
		centro = Vector3.new(169, 0, -79),
		radio = 85,
		arenaAbierta = true,
	},
	InstalacionesHarkonnen = {
		nombre = "Instalaciones Harkonnen (Carthag)",
		descripcion = "Complejo industrial oscuro de maquinaria pesada y chimeneas.",
		centro = Vector3.new(68, 0, -210),
		radio = 75,
		arenaAbierta = false,
	},
	Refugios = {
		nombre = "Refugios del Desierto",
		descripcion = "Tiendas y puestos avanzados para resguardarse del sol y el viento.",
		centro = Vector3.new(-25, 0, -194),
		radio = 55,
		arenaAbierta = false,
	},
	ZonaAterrizaje = {
		nombre = "Zona de Aterrizaje",
		descripcion = "Plataforma central de ornitopteros conectada con los principales sectores de Arrakis.",
		centro = Vector3.new(10, 0, 4),
		radio = 55,
		arenaAbierta = false,
	},
}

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

Config.Desierto = {
	VelocidadPasoSeguro = 11.5,
	RitmoAlertaGusano = 100,
	DistanciaMinimaMartilleador = 8,
}

Config.Servidor = {
	MaxDistanciaAgarre = 25,
	DataStore = "DuneProgreso_v1",
	EsperaGuardadoManual = 6,
	EtiquetaAgarrable = "Agarrable",
}

return Config
