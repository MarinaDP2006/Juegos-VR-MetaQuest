-- Configuracion compartida de Dune Experience VR.
local Config = {}

Config.Titulo = "Dune Experience VR"
Config.Lugares = { "Arrakeen", "SietchTabr", "Canyones", "MarDeDunas", "CamposEspecia", "InstalacionesHarkonnen", "Refugios", "ZonaAterrizaje" }
Config.MaxNPC = 29
Config.Estilo = "First Hand, manos robot y desierto cinematografico"
Config.Plataformas = { "MetaQuest2", "MetaQuest3", "MetaQuest3S", "PC", "Movil" }

-- Musica: subir el .mp3 de assets/musica/ a Roblox Creator Hub y pegar aqui el rbxassetid://...
Config.Musica = {
	TemaPrincipalId = "",
	VolumenInicial = 0.35,
}

-- Imagenes opcionales subidas a Creator Hub (los PNG generados estan en assets/icono/).
-- Mientras esten vacias, la interfaz renderiza vistas 3D en vivo con ViewportFrame.
Config.Imagenes = {
	IconoJuego = "",
	Portada = "",
}

-- Facciones jugables fieles a las peliculas de Denis Villeneuve (2021 y 2024).
Config.Facciones = {
	{
		id = "Fremen",
		nombre = "FREMEN",
		subtitulo = "Hijos del Desierto",
		asentamientoInicio = "SietchTabr",
		asentamientoNombre = "Sietch Tabr",
		descripcion = "Domina las cuevas ocultas de Sietch Tabr, camina sin ritmo sobre las dunas y convoca a Shai-Hulud con el martilleador.",
		color = Color3.fromRGB(196, 146, 78),
		colorAcento = Color3.fromRGB(84, 186, 255),
	},
	{
		id = "Atreides",
		nombre = "CASA ATREIDES",
		subtitulo = "Guardianes de Arrakeen",
		asentamientoInicio = "Arrakeen",
		asentamientoNombre = "Palacio de Arrakeen",
		descripcion = "Comienza en la ciudad amurallada de Arrakeen, explora el Palacio, la Base Atreides y despega desde el Puerto Espacial.",
		color = Color3.fromRGB(64, 108, 82),
		colorAcento = Color3.fromRGB(224, 186, 104),
	},
	{
		id = "Harkonnen",
		nombre = "CASA HARKONNEN",
		subtitulo = "Senores de Carthag",
		asentamientoInicio = "InstalacionesHarkonnen",
		asentamientoNombre = "Fundicion de Carthag",
		descripcion = "Controla la maquinaria industrial de Carthag, sus muelles de transporte y las rutas hacia los campos de especia.",
		color = Color3.fromRGB(132, 62, 52),
		colorAcento = Color3.fromRGB(238, 134, 64),
	},
}

Config.FaccionPorId = {}
for _, faccion in Config.Facciones do
	Config.FaccionPorId[faccion.id] = faccion
end

-- Informacion, faccion asociada y coordenadas normalizadas (0..1) en el mapa tactico de Arrakis.
Config.LugaresInfo = {
	Arrakeen = {
		nombre = "Arrakeen",
		faccion = "Atreides",
		descripcion = "Ciudad amurallada, Palacio con gran sala interior, bases Atreides y Harkonnen y Puerto Espacial con Fragata.",
		centro = Vector3.new(-205, 0, -178),
		radio = 120,
		arenaAbierta = false,
		tieneOrnitoptero = true,
		mapaX = 0.20,
		mapaY = 0.22,
	},
	Refugios = {
		nombre = "Refugios del Desierto",
		faccion = "Fremen",
		descripcion = "Campamento avanzado de tiendas destiladoras abiertas por dentro con suministros y reservas de agua.",
		centro = Vector3.new(-25, 0, -194),
		radio = 55,
		arenaAbierta = false,
		tieneOrnitoptero = false,
		mapaX = 0.46,
		mapaY = 0.20,
	},
	InstalacionesHarkonnen = {
		nombre = "Carthag (Harkonnen)",
		faccion = "Harkonnen",
		descripcion = "Complejo industrial con fundicion interior, chimeneas de forja, Transporte Harkonnen y muelle de vuelo.",
		centro = Vector3.new(68, 0, -210),
		radio = 80,
		arenaAbierta = false,
		tieneOrnitoptero = true,
		mapaX = 0.68,
		mapaY = 0.18,
	},
	ZonaAterrizaje = {
		nombre = "Zona de Aterrizaje",
		faccion = "Neutral",
		descripcion = "Plataforma central de ornitopteros con torre de control interior y Carguero de Especia estacionado.",
		centro = Vector3.new(10, 0, 4),
		radio = 60,
		arenaAbierta = false,
		tieneOrnitoptero = true,
		mapaX = 0.50,
		mapaY = 0.48,
	},
	CamposEspecia = {
		nombre = "Campos de Especia",
		faccion = "Neutral",
		descripcion = "Yacimiento de melange con Cosechadora transitable por dentro, Carryall aereo y pista de reconocimiento.",
		centro = Vector3.new(169, 0, -79),
		radio = 90,
		arenaAbierta = true,
		tieneOrnitoptero = true,
		mapaX = 0.80,
		mapaY = 0.38,
	},
	SietchTabr = {
		nombre = "Sietch Tabr",
		faccion = "Fremen",
		descripcion = "Cuevas Fremen excavadas en roca con pasillos iluminados, Sala Comun y Depositos Sagrados de Agua.",
		centro = Vector3.new(-158, 0, 134),
		radio = 65,
		arenaAbierta = false,
		tieneOrnitoptero = false,
		mapaX = 0.24,
		mapaY = 0.72,
	},
	Canyones = {
		nombre = "Muralla Escudo",
		faccion = "Fremen",
		descripcion = "Canones rocosos naturales con puesto de vigilancia interior que resguardan la cuenca de los gusanos.",
		centro = Vector3.new(9, 0, 220),
		radio = 85,
		arenaAbierta = false,
		tieneOrnitoptero = false,
		mapaX = 0.52,
		mapaY = 0.84,
	},
	MarDeDunas = {
		nombre = "Mar de Dunas",
		faccion = "Neutral",
		descripcion = "Erg profundo de dunas doradas, destellos de especia y dominio abierto de Shai-Hulud.",
		centro = Vector3.new(177, 0, 130),
		radio = 95,
		arenaAbierta = true,
		tieneOrnitoptero = false,
		mapaX = 0.80,
		mapaY = 0.74,
	},
}

-- Medidas y controles de las manos de primera persona (solo activas en Modo VR en Quest).
Config.Mano = {
	Alcance = 1.3,
	AlcanceEscritorio = 6,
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
