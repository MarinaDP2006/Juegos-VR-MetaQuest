-- Configuracion compartida de Dune Experience VR (mundo abierto 1600x1600 fiel a Dune peliculas y libros).
local Config = {}

Config.Titulo = "Dune Experience VR"
Config.Lugares = { "Arrakeen", "SietchTabr", "Canyones", "MarDeDunas", "CamposEspecia", "InstalacionesHarkonnen", "Refugios", "ZonaAterrizaje" }
Config.MaxNPC = 28
Config.Estilo = "Desierto cinematografico realista de Arrakis, personajes humanos y mundo abierto"
Config.Plataformas = { "MetaQuest2", "MetaQuest3", "MetaQuest3S", "PC", "Movil" }

-- Musica principal de Arrakis (en bucle con volumen bajo al iniciar Play):
-- 1) Sube assets/musica/dune-music.mp3 (recortado a <= 7 min y <= 20 MB) a Roblox Creator Hub (Audio).
-- 2) Pega aqui el AssetId que te de Roblox (ej. "rbxassetid://1234567890" o solo "1234567890").
-- 3) Anota el AssetId y los creditos en assets/CREDITOS_MUSICA.md.
Config.Musica = {
	TemaPrincipalId = "rbxassetid://85019588045278",
	VolumenInicial = 0.2,
}

-- Imagenes oficiales (los PNG generados estan en assets/icono/ para subir a Creator Hub).
Config.Imagenes = {
	IconoJuego = "",
	Portada = "",
}

-- Facciones jugables fieles a Dune (Frank Herbert y Denis Villeneuve).
Config.Facciones = {
	{
		id = "Fremen",
		nombre = "FREMEN",
		subtitulo = "Hijos del Desierto",
		asentamientoInicio = "SietchTabr",
		asentamientoNombre = "Sietch Tabr",
		descripcion = "Habitas las cavernas de Sietch Tabr, dominas el destiltraje, empunas el Crysknife y puedes montar a Shai-Hulud con martilleador y ganchos.",
		color = Color3.fromRGB(196, 146, 78),
		colorAcento = Color3.fromRGB(84, 186, 255),
	},
	{
		id = "Atreides",
		nombre = "CASA ATREIDES",
		subtitulo = "Guardianes de Arrakeen",
		asentamientoInicio = "Arrakeen",
		asentamientoNombre = "Palacio de Arrakeen",
		descripcion = "Comienzas en la capital amurallada de Arrakeen junto a Paul Atreides y Gurney Halleck, con acceso a la Residencia y el Puerto Espacial.",
		color = Color3.fromRGB(64, 108, 82),
		colorAcento = Color3.fromRGB(224, 186, 104),
	},
	{
		id = "Harkonnen",
		nombre = "CASA HARKONNEN",
		subtitulo = "Senores de Carthag",
		asentamientoInicio = "InstalacionesHarkonnen",
		asentamientoNombre = "Fortaleza de Carthag",
		descripcion = "Controlas la industria pesada de Carthag junto al Comandante Rabban, sus transportes blindados y los yacimientos de melange.",
		color = Color3.fromRGB(132, 62, 52),
		colorAcento = Color3.fromRGB(238, 134, 64),
	},
}

Config.FaccionPorId = {}
for _, faccion in Config.Facciones do
	Config.FaccionPorId[faccion.id] = faccion
end

-- Trajes personalizables segun faccion.
Config.TrajesPorFaccion = {
	Fremen = {
		{ id = "fremen_clasico", nombre = "Destiltraje de Sietch Tabr", torso = Color3.fromRGB(82, 68, 54), piernas = Color3.fromRGB(54, 46, 38), capa = Color3.fromRGB(134, 104, 72), acento = Color3.fromRGB(78, 182, 245) },
		{ id = "fremen_fedaykin", nombre = "Destiltraje Fedaykin", torso = Color3.fromRGB(58, 52, 48), piernas = Color3.fromRGB(40, 36, 34), capa = Color3.fromRGB(168, 136, 94), acento = Color3.fromRGB(92, 206, 255) },
		{ id = "fremen_erg", nombre = "Tunica del Erg Profundo", torso = Color3.fromRGB(122, 98, 70), piernas = Color3.fromRGB(76, 60, 44), capa = Color3.fromRGB(184, 148, 98), acento = Color3.fromRGB(224, 168, 72) },
	},
	Atreides = {
		{ id = "atreides_combate", nombre = "Armadura de Combate Atreides", torso = Color3.fromRGB(54, 76, 62), piernas = Color3.fromRGB(38, 44, 40), capa = Color3.fromRGB(42, 66, 52), acento = Color3.fromRGB(214, 178, 94) },
		{ id = "atreides_ceremonial", nombre = "Uniforme Ceremonial de Arrakeen", torso = Color3.fromRGB(34, 42, 38), piernas = Color3.fromRGB(26, 30, 28), capa = Color3.fromRGB(52, 84, 64), acento = Color3.fromRGB(238, 198, 108) },
		{ id = "atreides_piloto", nombre = "Traje de Piloto de Ornitoptero", torso = Color3.fromRGB(86, 84, 72), piernas = Color3.fromRGB(52, 50, 44), capa = Color3.fromRGB(98, 86, 64), acento = Color3.fromRGB(196, 146, 78) },
	},
	Harkonnen = {
		{ id = "harkonnen_carthag", nombre = "Armadura Pesada de Carthag", torso = Color3.fromRGB(34, 32, 34), piernas = Color3.fromRGB(24, 22, 24), capa = Color3.fromRGB(46, 26, 24), acento = Color3.fromRGB(238, 126, 52) },
		{ id = "harkonnen_oficial", nombre = "Uniforme de Oficial Harkonnen", torso = Color3.fromRGB(48, 44, 46), piernas = Color3.fromRGB(30, 28, 30), capa = Color3.fromRGB(28, 24, 26), acento = Color3.fromRGB(196, 86, 54) },
		{ id = "harkonnen_asalto", nombre = "Coraza de Giedi Prime", torso = Color3.fromRGB(26, 26, 28), piernas = Color3.fromRGB(18, 18, 20), capa = Color3.fromRGB(68, 32, 26), acento = Color3.fromRGB(255, 148, 62) },
	},
}

-- 8 lugares bien espaciados en el mundo abierto de 1600x1600 studs (espacio real de desierto entre ciudades).
Config.LugaresInfo = {
	Arrakeen = {
		nombre = "Arrakeen",
		faccion = "Atreides",
		descripcion = "Capital amurallada de piedra, Palacio de la Residencia con Gran Sala, Base Atreides y Puerto Espacial con naves pilotables.",
		centro = Vector3.new(-440, 0, -380),
		radio = 145,
		arenaAbierta = false,
		tieneOrnitoptero = true,
		mapaX = 0.20,
		mapaY = 0.22,
	},
	Refugios = {
		nombre = "Estacion Imperial y Refugios",
		faccion = "Fremen",
		descripcion = "Tiendas destiladoras del desierto y puesto ecologico de la Dra. Liet-Kynes.",
		centro = Vector3.new(-30, 0, -420),
		radio = 80,
		arenaAbierta = false,
		tieneOrnitoptero = false,
		mapaX = 0.48,
		mapaY = 0.19,
	},
	InstalacionesHarkonnen = {
		nombre = "Carthag (Harkonnen)",
		faccion = "Harkonnen",
		descripcion = "Fortaleza industrial oscura con fundicion interior, torres de forja y naves Harkonnen pilotables.",
		centro = Vector3.new(380, 0, -400),
		radio = 125,
		arenaAbierta = false,
		tieneOrnitoptero = true,
		mapaX = 0.76,
		mapaY = 0.20,
	},
	ZonaAterrizaje = {
		nombre = "Zona de Aterrizaje Central",
		faccion = "Neutral",
		descripcion = "Plataforma rocosa central con torre de control interior, VTOL y ornitopteros pilotables.",
		centro = Vector3.new(0, 0, 0),
		radio = 95,
		arenaAbierta = false,
		tieneOrnitoptero = true,
		mapaX = 0.50,
		mapaY = 0.49,
	},
	CamposEspecia = {
		nombre = "Campos de Especia",
		faccion = "Neutral",
		descripcion = "Yacimiento abierto de melange con Cosechadora transitable, Carryall aereo y peligro constante de Shai-Hulud.",
		centro = Vector3.new(430, 0, -50),
		radio = 135,
		arenaAbierta = true,
		tieneOrnitoptero = true,
		mapaX = 0.80,
		mapaY = 0.44,
	},
	SietchTabr = {
		nombre = "Sietch Tabr",
		faccion = "Fremen",
		descripcion = "Fortaleza subterranea Fremen excavada en la roca: pasillos, Sala Comun, estanque Qanat de agua y armeria.",
		centro = Vector3.new(-410, 0, 330),
		radio = 95,
		arenaAbierta = false,
		tieneOrnitoptero = false,
		mapaX = 0.22,
		mapaY = 0.74,
	},
	Canyones = {
		nombre = "Muralla Escudo (Cuenca Hagga)",
		faccion = "Fremen",
		descripcion = "Canones rocosos monumentales que protegen la cuenca de los gusanos, con puesto de vigilancia interior.",
		centro = Vector3.new(20, 0, 440),
		radio = 115,
		arenaAbierta = false,
		tieneOrnitoptero = false,
		mapaX = 0.52,
		mapaY = 0.83,
	},
	MarDeDunas = {
		nombre = "Mar de Dunas (Erg Profundo)",
		faccion = "Neutral",
		descripcion = "Oceano infinito de dunas doradas, especia brillante y territorio letal de Shai-Hulud.",
		centro = Vector3.new(410, 0, 320),
		radio = 155,
		arenaAbierta = true,
		tieneOrnitoptero = false,
		mapaX = 0.80,
		mapaY = 0.76,
	},
}

-- Medidas y controles de las manos de primera persona (solo activas en Modo VR al entrar con Quest).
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
	DistanciaAtaqueGusano = 19,
	VelocidadPersecucionGusano = 27,
	VelocidadMontaGusano = 48,
}

Config.Servidor = {
	MaxDistanciaAgarre = 25,
	DataStore = "DuneProgreso_v1",
	EsperaGuardadoManual = 6,
	EtiquetaAgarrable = "Agarrable",
}

-- Luz y polvo de Arrakis. El servidor pone la base; cada cliente ajusta lo suyo (VR sin desenfoque y con menos brillo).
Config.Ambiente = {
	ShadowSoftness = 0.45,
	RayosIntensidad = 0.32,
	RayosSpread = 0.6,
	AtmosferaDensidad = 0.36,
	AtmosferaHaze = 2.6,
	BloomNormal = 0.38,
	BloomVR = 0.12,
	Polvo = {
		Activo = true,
		Ritmo = 14, -- particulas por segundo en PC
		RitmoVR = 6, -- menos en Quest 3
		Caja = Vector3.new(44, 14, 44), -- zona alrededor de la camara donde nace el polvo
		Viento = Vector3.new(2.2, 0.15, 0.8),
		Color = Color3.fromRGB(214, 176, 124),
	},
}

Config.SalaPruebas = {
	Activa = true,
	SoloEnStudio = true,
	Centro = Vector3.new(0, 400, 0),
}

return Config
