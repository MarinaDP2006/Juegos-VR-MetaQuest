-- Personajes humanos vivos de Dune (hasta 29 NPC): desanclados, con vida real, animacion de caminar, rutinas de trabajo por faccion y dialogo en movimiento.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local Shared = ReplicatedStorage:WaitForChild("Dune")
local Config = require(Shared:WaitForChild("Config"))
local TrajeDune = require(script.Parent:WaitForChild("TrajeDune"))

local NPCServidor = {}

type ParadaRutina = {
	offset: Vector3,
	espera: number,
	mirar: Vector3?,
	accion: string?, -- "vigilar" | "cosechar" | "revisar" | "agua" | "forja"
}

type DefinicionNPC = {
	id: string,
	nombre: string,
	titulo: string,
	faccion: string,
	lugar: string,
	desplazamiento: Vector3,
	mirarHacia: Vector3,
	plantilla: string, -- "PersonajeHombreRthro" | "PersonajeMujerR15" | "SoldadoRthro"
	arma: string, -- "EspadaAtreides" | "Crysknife" | "PistolaMaula" | "GanchosMontador"
	colorPiel: Color3,
	colorTorso: Color3,
	colorPiernas: Color3,
	colorCapa: Color3,
	colorAcento: Color3,
	ojosIbad: boolean,
	dialogo: string?,
	esAmbiental: boolean?,
	velocidad: number?,
	rutina: { ParadaRutina },
}

-- 8 personajes iconicos con nombre y dialogos de mision + rutinas reales por faccion
local LISTA_NPC: { DefinicionNPC } = {
	{
		id = "PaulAtreides",
		nombre = "Paul Atreides",
		titulo = "Heredero de la Casa Atreides",
		faccion = "Atreides",
		lugar = "Arrakeen",
		desplazamiento = Vector3.new(5, 1.0, -18),
		mirarHacia = Vector3.new(0, 1.0, 14),
		plantilla = "PersonajeHombreRthro",
		arma = "EspadaAtreides",
		colorPiel = Color3.fromRGB(224, 186, 158),
		colorTorso = Color3.fromRGB(48, 72, 56),
		colorPiernas = Color3.fromRGB(32, 38, 34),
		colorCapa = Color3.fromRGB(36, 56, 44),
		colorAcento = Color3.fromRGB(224, 186, 104),
		ojosIbad = false,
		dialogo = "El miedo mata la mente. Explora el Palacio de Arrakeen, recoge tu equipo con Gurney y sobrevuela el desierto en ornitoptero.",
		rutina = {
			{ offset = Vector3.new(5, 1.0, -18), espera = 5.5, mirar = Vector3.new(0, 1.0, 14), accion = "vigilar" },
			{ offset = Vector3.new(0, 1.0, -34), espera = 5.0, mirar = Vector3.new(0, 1.0, -52), accion = "revisar" },
			{ offset = Vector3.new(-6, 1.0, -12), espera = 4.5, mirar = Vector3.new(8, 1.0, 4), accion = "vigilar" },
			{ offset = Vector3.new(9, 1.0, -4), espera = 5.0, mirar = Vector3.new(-10, 1.0, 4), accion = "vigilar" },
		},
	},
	{
		id = "GurneyHalleck",
		nombre = "Gurney Halleck",
		titulo = "Maestro de Armas Atreides",
		faccion = "Atreides",
		lugar = "Arrakeen",
		desplazamiento = Vector3.new(-13, 1.0, 8.5),
		mirarHacia = Vector3.new(-13, 1.0, 4),
		plantilla = "SoldadoRthro",
		arma = "EspadaAtreides",
		colorPiel = Color3.fromRGB(206, 164, 132),
		colorTorso = Color3.fromRGB(64, 76, 66),
		colorPiernas = Color3.fromRGB(40, 44, 40),
		colorCapa = Color3.fromRGB(54, 62, 54),
		colorAcento = Color3.fromRGB(204, 162, 86),
		ojosIbad = false,
		dialogo = "La lucha no es cuestion de humor, muchacho. Acercate a la mesa y pulsa E para equipar tu Espada Atreides, Cantimplora, Pistola Maula o Martilleador.",
		rutina = {
			{ offset = Vector3.new(-13, 1.0, 8.5), espera = 5.0, mirar = Vector3.new(-13, 1.0, 4), accion = "revisar" },
			{ offset = Vector3.new(-22, 1.0, 16), espera = 4.5, mirar = Vector3.new(0, 1.0, 0), accion = "vigilar" },
			{ offset = Vector3.new(-8, 1.0, 18), espera = 4.5, mirar = Vector3.new(-13, 1.0, 4), accion = "vigilar" },
		},
	},
	{
		id = "DuncanIdaho",
		nombre = "Duncan Idaho",
		titulo = "Maestro de Espadas y Piloto",
		faccion = "Atreides",
		lugar = "ZonaAterrizaje",
		desplazamiento = Vector3.new(-8, 1.7, 5),
		mirarHacia = Vector3.new(10, 1.7, -6),
		plantilla = "SoldadoRthro",
		arma = "EspadaAtreides",
		colorPiel = Color3.fromRGB(204, 158, 124),
		colorTorso = Color3.fromRGB(68, 78, 70),
		colorPiernas = Color3.fromRGB(42, 46, 42),
		colorCapa = Color3.fromRGB(78, 74, 60),
		colorAcento = Color3.fromRGB(214, 178, 94),
		ojosIbad = false,
		dialogo = "Todas las naves de pista estan listas. Pulsa F junto a cualquier ornitoptero, VTOL o transporte para pilotarlo libremente por todo Arrakis.",
		rutina = {
			{ offset = Vector3.new(-8, 1.7, 5), espera = 4.5, mirar = Vector3.new(10, 1.7, -6), accion = "revisar" },
			{ offset = Vector3.new(2, 1.7, -11), espera = 5.5, mirar = Vector3.new(10, 1.7, -6), accion = "revisar" },
			{ offset = Vector3.new(-5, 1.7, 15), espera = 4.5, mirar = Vector3.new(-14, 1.7, 12), accion = "vigilar" },
		},
	},
	{
		id = "LietKynes",
		nombre = "Dra. Liet-Kynes",
		titulo = "Planetologa Imperial",
		faccion = "Fremen",
		lugar = "Refugios",
		desplazamiento = Vector3.new(7, 0.7, 10),
		mirarHacia = Vector3.new(0, 0.7, -2),
		plantilla = "PersonajeMujerR15",
		arma = "PistolaMaula",
		colorPiel = Color3.fromRGB(168, 122, 88),
		colorTorso = Color3.fromRGB(98, 82, 62),
		colorPiernas = Color3.fromRGB(56, 48, 38),
		colorCapa = Color3.fromRGB(134, 108, 76),
		colorAcento = Color3.fromRGB(78, 182, 245),
		ojosIbad = true,
		dialogo = "Arrakis podria ser un paraiso si entendemos el ciclo del gusano y el agua. Lleva siempre tu destiltraje antes de entrar en el Erg Profundo.",
		rutina = {
			{ offset = Vector3.new(7, 0.7, 10), espera = 5.0, mirar = Vector3.new(0, 0.7, 10), accion = "revisar" },
			{ offset = Vector3.new(-14, 0.7, 6), espera = 5.5, mirar = Vector3.new(-21, 0.7, -2), accion = "revisar" },
			{ offset = Vector3.new(15, 0.7, 6), espera = 5.5, mirar = Vector3.new(21, 0.7, -2), accion = "revisar" },
		},
	},
	{
		id = "ExploradorCanones",
		nombre = "Fedaykin de la Muralla",
		titulo = "Vigia de la Cuenca Hagga",
		faccion = "Fremen",
		lugar = "Canyones",
		desplazamiento = Vector3.new(-32, 0.6, -2),
		mirarHacia = Vector3.new(10, 0.6, 0),
		plantilla = "PersonajeHombreRthro",
		arma = "Crysknife",
		colorPiel = Color3.fromRGB(174, 128, 94),
		colorTorso = Color3.fromRGB(102, 82, 58),
		colorPiernas = Color3.fromRGB(58, 48, 36),
		colorCapa = Color3.fromRGB(154, 124, 84),
		colorAcento = Color3.fromRGB(78, 182, 245),
		ojosIbad = true,
		dialogo = "La roca de la Muralla Escudo detiene a Shai-Hulud. Al oeste se oculta Sietch Tabr; al este, el Mar de Dunas devora a quien corre con ritmo.",
		rutina = {
			{ offset = Vector3.new(-32, 0.6, -2), espera = 5.0, mirar = Vector3.new(10, 0.6, 0), accion = "vigilar" },
			{ offset = Vector3.new(-8, 0.6, 2), espera = 5.0, mirar = Vector3.new(40, 0.6, 0), accion = "vigilar" },
			{ offset = Vector3.new(-46, 0.6, 0), espera = 4.5, mirar = Vector3.new(-22, 0.6, -10), accion = "vigilar" },
		},
	},
	{
		id = "Stilgar",
		nombre = "Stilgar",
		titulo = "Naib de Sietch Tabr",
		faccion = "Fremen",
		lugar = "SietchTabr",
		desplazamiento = Vector3.new(4, 0.7, 4),
		mirarHacia = Vector3.new(0, 0.7, -18),
		plantilla = "PersonajeHombreRthro",
		arma = "Crysknife",
		colorPiel = Color3.fromRGB(178, 134, 100),
		colorTorso = Color3.fromRGB(76, 62, 48),
		colorPiernas = Color3.fromRGB(46, 38, 32),
		colorCapa = Color3.fromRGB(118, 94, 66),
		colorAcento = Color3.fromRGB(84, 186, 255),
		ojosIbad = true,
		dialogo = "El agua de Sietch Tabr pertenece a la tribu. Toma un Crysknife, Ganchos de Montador y un Martilleador: solo un Fremen puede cabalgar a Shai-Hulud.",
		rutina = {
			{ offset = Vector3.new(4, 0.7, 4), espera = 5.5, mirar = Vector3.new(12, 0.7, 4), accion = "agua" },
			{ offset = Vector3.new(-3, 0.7, 11), espera = 5.0, mirar = Vector3.new(0, 0.7, 15), accion = "revisar" },
			{ offset = Vector3.new(0, 0.7, -8), espera = 4.5, mirar = Vector3.new(0, 0.7, -26), accion = "vigilar" },
		},
	},
	{
		id = "Chani",
		nombre = "Chani",
		titulo = "Guerrera Fremen",
		faccion = "Fremen",
		lugar = "CamposEspecia",
		desplazamiento = Vector3.new(-6, 0.4, 14),
		mirarHacia = Vector3.new(12, 0.4, -24),
		plantilla = "PersonajeMujerR15",
		arma = "Crysknife",
		colorPiel = Color3.fromRGB(184, 138, 102),
		colorTorso = Color3.fromRGB(92, 74, 54),
		colorPiernas = Color3.fromRGB(54, 44, 34),
		colorCapa = Color3.fromRGB(142, 112, 76),
		colorAcento = Color3.fromRGB(84, 186, 255),
		ojosIbad = true,
		dialogo = "Escucha el desierto. Si corres sobre la arena abierta, Shai-Hulud sentira tu ritmo, emergera tras de ti y no tendra piedad. Camina despacio.",
		rutina = {
			{ offset = Vector3.new(-6, 0.4, 14), espera = 5.0, mirar = Vector3.new(-12, 0.4, 10), accion = "vigilar" },
			{ offset = Vector3.new(6, 0.4, 6), espera = 6.0, mirar = Vector3.new(12, 0.4, 2), accion = "cosechar" },
			{ offset = Vector3.new(-16, 0.4, 4), espera = 5.0, mirar = Vector3.new(12, 0.4, -24), accion = "vigilar" },
		},
	},
	{
		id = "RabbanHarkonnen",
		nombre = "Comandante Rabban",
		titulo = "Senor de Carthag",
		faccion = "Harkonnen",
		lugar = "InstalacionesHarkonnen",
		desplazamiento = Vector3.new(-3, 0.9, 16),
		mirarHacia = Vector3.new(-10, 0.9, -14),
		plantilla = "SoldadoRthro",
		arma = "PistolaMaula",
		colorPiel = Color3.fromRGB(228, 224, 222),
		colorTorso = Color3.fromRGB(32, 30, 32),
		colorPiernas = Color3.fromRGB(22, 20, 22),
		colorCapa = Color3.fromRGB(48, 24, 22),
		colorAcento = Color3.fromRGB(238, 126, 52),
		ojosIbad = false,
		dialogo = "Carthag exprime cada gramo de melange de este planeta. Entra a la fundicion o toma nuestro transporte blindado en la plataforma.",
		rutina = {
			{ offset = Vector3.new(-3, 0.9, 16), espera = 5.0, mirar = Vector3.new(-10, 0.9, -14), accion = "vigilar" },
			{ offset = Vector3.new(12, 0.9, 8), espera = 5.0, mirar = Vector3.new(28, 0.9, 4), accion = "revisar" },
			{ offset = Vector3.new(-12, 0.9, 4), espera = 5.0, mirar = Vector3.new(-10, 0.9, -14), accion = "forja" },
		},
	},
}

-- 18 NPCs ambientales de poblacion viva (8 con nombre + 18 ambientales = 26 <= Config.MaxNPC = 29)
local LISTA_AMBIENTALES: { DefinicionNPC } = {
	-- ARRAKEEN (4: 2 guardias de plaza, 1 oficial Palacio-Puerto, 1 mecanico en Puerto)
	{
		id = "GuardiaArrakeen1",
		nombre = "Guardia Atreides",
		titulo = "Patrulla de la Plaza",
		faccion = "Atreides",
		lugar = "Arrakeen",
		desplazamiento = Vector3.new(-18, 1.0, -14),
		mirarHacia = Vector3.new(18, 1.0, -14),
		plantilla = "SoldadoRthro",
		arma = "EspadaAtreides",
		colorPiel = Color3.fromRGB(210, 170, 140),
		colorTorso = Color3.fromRGB(52, 76, 60),
		colorPiernas = Color3.fromRGB(34, 40, 36),
		colorCapa = Color3.fromRGB(40, 62, 48),
		colorAcento = Color3.fromRGB(214, 178, 94),
		ojosIbad = false,
		esAmbiental = true,
		velocidad = 9,
		rutina = {
			{ offset = Vector3.new(-18, 1.0, -14), espera = 4.5, mirar = Vector3.new(0, 1.0, 10), accion = "vigilar" },
			{ offset = Vector3.new(-18, 1.0, 14), espera = 4.5, mirar = Vector3.new(18, 1.0, 14), accion = "vigilar" },
			{ offset = Vector3.new(14, 1.0, 14), espera = 4.5, mirar = Vector3.new(0, 1.0, -25), accion = "vigilar" },
		},
	},
	{
		id = "GuardiaArrakeen2",
		nombre = "Centinela del Palacio",
		titulo = "Guardia de Honor",
		faccion = "Atreides",
		lugar = "Arrakeen",
		desplazamiento = Vector3.new(16, 1.0, -20),
		mirarHacia = Vector3.new(0, 1.0, 8),
		plantilla = "SoldadoRthro",
		arma = "EspadaAtreides",
		colorPiel = Color3.fromRGB(204, 162, 130),
		colorTorso = Color3.fromRGB(48, 70, 56),
		colorPiernas = Color3.fromRGB(32, 36, 34),
		colorCapa = Color3.fromRGB(38, 58, 46),
		colorAcento = Color3.fromRGB(224, 186, 104),
		ojosIbad = false,
		esAmbiental = true,
		velocidad = 9,
		rutina = {
			{ offset = Vector3.new(16, 1.0, -20), espera = 5.5, mirar = Vector3.new(0, 1.0, 10), accion = "vigilar" },
			{ offset = Vector3.new(16, 1.0, 2), espera = 4.5, mirar = Vector3.new(-14, 1.0, 4), accion = "vigilar" },
			{ offset = Vector3.new(4, 1.0, -28), espera = 5.0, mirar = Vector3.new(0, 1.0, 10), accion = "vigilar" },
		},
	},
	{
		id = "OficialArrakeenPuerto",
		nombre = "Oficial de Enlace",
		titulo = "Palacio - Puerto Espacial",
		faccion = "Atreides",
		lugar = "Arrakeen",
		desplazamiento = Vector3.new(26, 1.0, -10),
		mirarHacia = Vector3.new(60, 2.5, -18),
		plantilla = "PersonajeHombreRthro",
		arma = "PistolaMaula",
		colorPiel = Color3.fromRGB(214, 174, 144),
		colorTorso = Color3.fromRGB(42, 58, 48),
		colorPiernas = Color3.fromRGB(30, 34, 32),
		colorCapa = Color3.fromRGB(46, 70, 56),
		colorAcento = Color3.fromRGB(224, 186, 104),
		ojosIbad = false,
		esAmbiental = true,
		velocidad = 10,
		rutina = {
			{ offset = Vector3.new(24, 1.0, -16), espera = 4.0, mirar = Vector3.new(0, 1.0, -16), accion = "revisar" },
			{ offset = Vector3.new(50, 2.5, -18), espera = 5.5, mirar = Vector3.new(72, 2.5, -24), accion = "revisar" },
			{ offset = Vector3.new(14, 1.0, -16), espera = 4.5, mirar = Vector3.new(0, 1.0, -45), accion = "vigilar" },
		},
	},
	{
		id = "MecanicoArrakeen",
		nombre = "Mecanico de Ornitopteros",
		titulo = "Puerto de Arrakeen",
		faccion = "Atreides",
		lugar = "Arrakeen",
		desplazamiento = Vector3.new(60, 2.5, -24),
		mirarHacia = Vector3.new(64, 2.5, -32),
		plantilla = "PersonajeMujerR15",
		arma = "PistolaMaula",
		colorPiel = Color3.fromRGB(196, 152, 118),
		colorTorso = Color3.fromRGB(84, 82, 70),
		colorPiernas = Color3.fromRGB(48, 46, 42),
		colorCapa = Color3.fromRGB(96, 84, 64),
		colorAcento = Color3.fromRGB(196, 146, 78),
		ojosIbad = false,
		esAmbiental = true,
		velocidad = 9,
		rutina = {
			{ offset = Vector3.new(58, 2.5, -24), espera = 6.0, mirar = Vector3.new(64, 2.5, -32), accion = "revisar" },
			{ offset = Vector3.new(72, 2.5, -14), espera = 6.0, mirar = Vector3.new(92, 2.5, -22), accion = "revisar" },
			{ offset = Vector3.new(62, 2.5, -8), espera = 5.0, mirar = Vector3.new(64, 2.5, -32), accion = "revisar" },
		},
	},

	-- SIETCH TABR (4: Aguador, Fedaykin de pasillo, Artesano de armeria, Centinela)
	{
		id = "AguadorSietch",
		nombre = "Aguador Fremen",
		titulo = "Custodio del Qanat",
		faccion = "Fremen",
		lugar = "SietchTabr",
		desplazamiento = Vector3.new(7, 0.7, 2),
		mirarHacia = Vector3.new(12, 0.7, 2),
		plantilla = "PersonajeHombreRthro",
		arma = "Crysknife",
		colorPiel = Color3.fromRGB(172, 128, 94),
		colorTorso = Color3.fromRGB(82, 68, 54),
		colorPiernas = Color3.fromRGB(50, 42, 34),
		colorCapa = Color3.fromRGB(130, 102, 70),
		colorAcento = Color3.fromRGB(78, 182, 245),
		ojosIbad = true,
		esAmbiental = true,
		velocidad = 8.5,
		rutina = {
			{ offset = Vector3.new(7, 0.7, 1), espera = 6.0, mirar = Vector3.new(12, 0.7, 1), accion = "agua" },
			{ offset = Vector3.new(-3, 0.7, 4), espera = 5.0, mirar = Vector3.new(-7, 0.7, 4), accion = "revisar" },
			{ offset = Vector3.new(7, 0.7, 8), espera = 6.0, mirar = Vector3.new(12, 0.7, 8), accion = "agua" },
		},
	},
	{
		id = "FedaykinSietch",
		nombre = "Guerrera Fedaykin",
		titulo = "Guardia del Sietch",
		faccion = "Fremen",
		lugar = "SietchTabr",
		desplazamiento = Vector3.new(-2, 0.7, -14),
		mirarHacia = Vector3.new(0, 0.7, -36),
		plantilla = "PersonajeMujerR15",
		arma = "Crysknife",
		colorPiel = Color3.fromRGB(180, 134, 98),
		colorTorso = Color3.fromRGB(64, 56, 50),
		colorPiernas = Color3.fromRGB(42, 38, 34),
		colorCapa = Color3.fromRGB(152, 122, 84),
		colorAcento = Color3.fromRGB(92, 206, 255),
		ojosIbad = true,
		esAmbiental = true,
		velocidad = 10,
		rutina = {
			{ offset = Vector3.new(-2, 0.7, -14), espera = 4.5, mirar = Vector3.new(0, 0.7, -38), accion = "vigilar" },
			{ offset = Vector3.new(2, 0.7, -32), espera = 5.5, mirar = Vector3.new(0, 0.7, -50), accion = "vigilar" },
			{ offset = Vector3.new(-4, 0.7, -2), espera = 4.5, mirar = Vector3.new(4, 0.7, 4), accion = "vigilar" },
		},
	},
	{
		id = "ArtesanoSietch",
		nombre = "Artesano del Destiltraje",
		titulo = "Armeria de Sietch Tabr",
		faccion = "Fremen",
		lugar = "SietchTabr",
		desplazamiento = Vector3.new(-6, 0.7, 12),
		mirarHacia = Vector3.new(0, 0.7, 15),
		plantilla = "PersonajeHombreRthro",
		arma = "GanchosMontador",
		colorPiel = Color3.fromRGB(176, 132, 98),
		colorTorso = Color3.fromRGB(98, 78, 56),
		colorPiernas = Color3.fromRGB(58, 48, 36),
		colorCapa = Color3.fromRGB(144, 114, 78),
		colorAcento = Color3.fromRGB(224, 168, 72),
		ojosIbad = true,
		esAmbiental = true,
		velocidad = 8.5,
		rutina = {
			{ offset = Vector3.new(-5, 0.7, 12), espera = 6.0, mirar = Vector3.new(0, 0.7, 15), accion = "revisar" },
			{ offset = Vector3.new(4, 0.7, 12), espera = 5.5, mirar = Vector3.new(0, 0.7, 15), accion = "revisar" },
			{ offset = Vector3.new(-5, 0.7, 5), espera = 5.0, mirar = Vector3.new(-7.5, 0.7, 5), accion = "revisar" },
		},
	},
	{
		id = "CentinelaSietch",
		nombre = "Centinela del Portico",
		titulo = "Acceso a Sietch Tabr",
		faccion = "Fremen",
		lugar = "SietchTabr",
		desplazamiento = Vector3.new(4, 0.7, -36),
		mirarHacia = Vector3.new(0, 0.7, -55),
		plantilla = "PersonajeHombreRthro",
		arma = "Crysknife",
		colorPiel = Color3.fromRGB(170, 126, 92),
		colorTorso = Color3.fromRGB(76, 62, 48),
		colorPiernas = Color3.fromRGB(46, 38, 32),
		colorCapa = Color3.fromRGB(128, 98, 66),
		colorAcento = Color3.fromRGB(84, 186, 255),
		ojosIbad = true,
		esAmbiental = true,
		velocidad = 9,
		rutina = {
			{ offset = Vector3.new(4, 0.7, -36), espera = 5.5, mirar = Vector3.new(0, 0.7, -56), accion = "vigilar" },
			{ offset = Vector3.new(-4, 0.7, -36), espera = 5.5, mirar = Vector3.new(0, 0.7, -56), accion = "vigilar" },
			{ offset = Vector3.new(0, 0.7, -24), espera = 4.0, mirar = Vector3.new(0, 0.7, 4), accion = "vigilar" },
		},
	},

	-- CARTHAG HARKONNEN (4: 2 patrullas, 1 obrero de fundicion, 1 guardia de plataforma)
	{
		id = "PatrullaCarthag1",
		nombre = "Soldado Harkonnen",
		titulo = "Patrulla de Carthag",
		faccion = "Harkonnen",
		lugar = "InstalacionesHarkonnen",
		desplazamiento = Vector3.new(-22, 0.9, 6),
		mirarHacia = Vector3.new(10, 0.9, 6),
		plantilla = "SoldadoRthro",
		arma = "PistolaMaula",
		colorPiel = Color3.fromRGB(224, 220, 218),
		colorTorso = Color3.fromRGB(34, 32, 34),
		colorPiernas = Color3.fromRGB(22, 20, 22),
		colorCapa = Color3.fromRGB(52, 24, 22),
		colorAcento = Color3.fromRGB(238, 126, 52),
		ojosIbad = false,
		esAmbiental = true,
		velocidad = 9.5,
		rutina = {
			{ offset = Vector3.new(-22, 0.9, 6), espera = 4.5, mirar = Vector3.new(10, 0.9, 6), accion = "vigilar" },
			{ offset = Vector3.new(-22, 0.9, 26), espera = 4.5, mirar = Vector3.new(10, 0.9, 26), accion = "vigilar" },
			{ offset = Vector3.new(6, 0.9, 26), espera = 4.5, mirar = Vector3.new(-10, 0.9, -10), accion = "vigilar" },
		},
	},
	{
		id = "PatrullaCarthag2",
		nombre = "Guardia de la Forja",
		titulo = "Fortaleza de Carthag",
		faccion = "Harkonnen",
		lugar = "InstalacionesHarkonnen",
		desplazamiento = Vector3.new(16, 0.9, -10),
		mirarHacia = Vector3.new(-10, 0.9, -10),
		plantilla = "SoldadoRthro",
		arma = "PistolaMaula",
		colorPiel = Color3.fromRGB(226, 222, 220),
		colorTorso = Color3.fromRGB(28, 28, 30),
		colorPiernas = Color3.fromRGB(20, 18, 20),
		colorCapa = Color3.fromRGB(64, 28, 24),
		colorAcento = Color3.fromRGB(255, 148, 62),
		ojosIbad = false,
		esAmbiental = true,
		velocidad = 9.5,
		rutina = {
			{ offset = Vector3.new(14, 0.9, -10), espera = 5.0, mirar = Vector3.new(28, 0.9, 4), accion = "vigilar" },
			{ offset = Vector3.new(14, 0.9, 18), espera = 5.0, mirar = Vector3.new(-10, 0.9, 18), accion = "vigilar" },
			{ offset = Vector3.new(-6, 0.9, 20), espera = 4.5, mirar = Vector3.new(-10, 0.9, -14), accion = "vigilar" },
		},
	},
	{
		id = "ObreroFundicionCarthag",
		nombre = "Obrero de Fundicion",
		titulo = "Forja Harkonnen",
		faccion = "Harkonnen",
		lugar = "InstalacionesHarkonnen",
		desplazamiento = Vector3.new(-10, 0.9, -6),
		mirarHacia = Vector3.new(-10, 0.9, -18),
		plantilla = "PersonajeHombreRthro",
		arma = "PistolaMaula",
		colorPiel = Color3.fromRGB(220, 214, 210),
		colorTorso = Color3.fromRGB(48, 44, 46),
		colorPiernas = Color3.fromRGB(30, 28, 30),
		colorCapa = Color3.fromRGB(36, 32, 34),
		colorAcento = Color3.fromRGB(238, 126, 52),
		ojosIbad = false,
		esAmbiental = true,
		velocidad = 8.5,
		rutina = {
			{ offset = Vector3.new(-10, 0.9, -10), espera = 6.0, mirar = Vector3.new(-10, 0.9, -18), accion = "forja" },
			{ offset = Vector3.new(-10, 0.9, 6), espera = 5.0, mirar = Vector3.new(-20, 0.9, 16), accion = "revisar" },
			{ offset = Vector3.new(-16, 0.9, 14), espera = 5.5, mirar = Vector3.new(-20, 0.9, 16), accion = "forja" },
		},
	},
	{
		id = "GuardiaPlataformaCarthag",
		nombre = "Oficial de Plataforma",
		titulo = "Pista Harkonnen",
		faccion = "Harkonnen",
		lugar = "InstalacionesHarkonnen",
		desplazamiento = Vector3.new(-14, 1.5, 42),
		mirarHacia = Vector3.new(-22, 1.5, 48),
		plantilla = "SoldadoRthro",
		arma = "PistolaMaula",
		colorPiel = Color3.fromRGB(224, 220, 218),
		colorTorso = Color3.fromRGB(38, 34, 36),
		colorPiernas = Color3.fromRGB(24, 22, 24),
		colorCapa = Color3.fromRGB(54, 26, 24),
		colorAcento = Color3.fromRGB(238, 126, 52),
		ojosIbad = false,
		esAmbiental = true,
		velocidad = 9,
		rutina = {
			{ offset = Vector3.new(-14, 1.5, 42), espera = 5.5, mirar = Vector3.new(-22, 1.5, 48), accion = "revisar" },
			{ offset = Vector3.new(-28, 1.5, 42), espera = 5.0, mirar = Vector3.new(-22, 1.5, 48), accion = "vigilar" },
			{ offset = Vector3.new(-22, 1.5, 36), espera = 4.5, mirar = Vector3.new(-10, 0.9, 10), accion = "vigilar" },
		},
	},

	-- ZONA DE ATERRIZAJE CENTRAL (2: Piloto de enlace + Tecnico de pista)
	{
		id = "PilotoCentral",
		nombre = "Piloto de Enlace",
		titulo = "Zona de Aterrizaje",
		faccion = "Atreides",
		lugar = "ZonaAterrizaje",
		desplazamiento = Vector3.new(12, 1.7, 10),
		mirarHacia = Vector3.new(10, 1.7, -6),
		plantilla = "PersonajeHombreRthro",
		arma = "PistolaMaula",
		colorPiel = Color3.fromRGB(208, 166, 134),
		colorTorso = Color3.fromRGB(82, 80, 68),
		colorPiernas = Color3.fromRGB(48, 46, 42),
		colorCapa = Color3.fromRGB(92, 82, 62),
		colorAcento = Color3.fromRGB(214, 178, 94),
		ojosIbad = false,
		esAmbiental = true,
		velocidad = 9.5,
		rutina = {
			{ offset = Vector3.new(12, 1.7, 10), espera = 5.0, mirar = Vector3.new(10, 1.7, -6), accion = "revisar" },
			{ offset = Vector3.new(-4, 1.7, 16), espera = 5.0, mirar = Vector3.new(-14, 1.7, 12), accion = "revisar" },
			{ offset = Vector3.new(16, 1.7, -12), espera = 4.5, mirar = Vector3.new(0, 1.7, 0), accion = "vigilar" },
		},
	},
	{
		id = "TecnicoCentral",
		nombre = "Tecnico de Pista",
		titulo = "Torre de Control",
		faccion = "Atreides",
		lugar = "ZonaAterrizaje",
		desplazamiento = Vector3.new(-6, 1.7, -14),
		mirarHacia = Vector3.new(-16, 1.7, -14),
		plantilla = "PersonajeMujerR15",
		arma = "PistolaMaula",
		colorPiel = Color3.fromRGB(198, 154, 120),
		colorTorso = Color3.fromRGB(74, 80, 72),
		colorPiernas = Color3.fromRGB(44, 46, 42),
		colorCapa = Color3.fromRGB(78, 72, 58),
		colorAcento = Color3.fromRGB(196, 146, 78),
		ojosIbad = false,
		esAmbiental = true,
		velocidad = 9,
		rutina = {
			{ offset = Vector3.new(-6, 1.7, -14), espera = 5.5, mirar = Vector3.new(-16, 1.7, -14), accion = "revisar" },
			{ offset = Vector3.new(0, 1.7, 0), espera = 5.0, mirar = Vector3.new(10, 1.7, -6), accion = "vigilar" },
			{ offset = Vector3.new(-18, 1.7, 2), espera = 5.0, mirar = Vector3.new(-14, 1.7, 12), accion = "revisar" },
		},
	},

	-- CAMPOS DE ESPECIA (2: Cosechador junto a especia + Oteador del desierto)
	{
		id = "CosechadorEspecia",
		nombre = "Cosechador Fremen",
		titulo = "Recoleccion de Melange",
		faccion = "Fremen",
		lugar = "CamposEspecia",
		desplazamiento = Vector3.new(10, 0.4, 12),
		mirarHacia = Vector3.new(14, 0.4, 14),
		plantilla = "PersonajeHombreRthro",
		arma = "GanchosMontador",
		colorPiel = Color3.fromRGB(174, 130, 96),
		colorTorso = Color3.fromRGB(108, 86, 62),
		colorPiernas = Color3.fromRGB(62, 50, 38),
		colorCapa = Color3.fromRGB(156, 126, 86),
		colorAcento = Color3.fromRGB(234, 162, 54),
		ojosIbad = true,
		esAmbiental = true,
		velocidad = 8.5,
		rutina = {
			{ offset = Vector3.new(10, 0.4, 12), espera = 6.5, mirar = Vector3.new(14, 0.4, 14), accion = "cosechar" },
			{ offset = Vector3.new(-2, 0.4, 6), espera = 6.5, mirar = Vector3.new(-6, 0.4, 4), accion = "cosechar" },
			{ offset = Vector3.new(-10, 0.4, 14), espera = 5.0, mirar = Vector3.new(-12, 0.4, 10), accion = "revisar" },
		},
	},
	{
		id = "OteadorCampos",
		nombre = "Oteador de Especia",
		titulo = "Vigia de Shai-Hulud",
		faccion = "Atreides",
		lugar = "CamposEspecia",
		desplazamiento = Vector3.new(-28, 1.5, 20),
		mirarHacia = Vector3.new(12, 0.4, -24),
		plantilla = "PersonajeHombreRthro",
		arma = "PistolaMaula",
		colorPiel = Color3.fromRGB(202, 158, 124),
		colorTorso = Color3.fromRGB(98, 86, 64),
		colorPiernas = Color3.fromRGB(54, 48, 40),
		colorCapa = Color3.fromRGB(116, 98, 72),
		colorAcento = Color3.fromRGB(234, 162, 54),
		ojosIbad = false,
		esAmbiental = true,
		velocidad = 9,
		rutina = {
			{ offset = Vector3.new(-30, 1.5, 20), espera = 5.5, mirar = Vector3.new(12, 1.5, -24), accion = "vigilar" },
			{ offset = Vector3.new(-42, 1.5, 12), espera = 5.0, mirar = Vector3.new(-43, 1.5, 20), accion = "revisar" },
			{ offset = Vector3.new(-38, 1.5, 28), espera = 5.5, mirar = Vector3.new(20, 1.5, 20), accion = "vigilar" },
		},
	},

	-- REFUGIOS IMPERIALES (2: Investigador Ecologico + Explorador Fremen)
	{
		id = "InvestigadorRefugios",
		nombre = "Ecologo Imperial",
		titulo = "Estacion de Liet-Kynes",
		faccion = "Fremen",
		lugar = "Refugios",
		desplazamiento = Vector3.new(-14, 0.7, 9),
		mirarHacia = Vector3.new(-21, 0.7, -2),
		plantilla = "PersonajeHombreRthro",
		arma = "PistolaMaula",
		colorPiel = Color3.fromRGB(186, 142, 108),
		colorTorso = Color3.fromRGB(94, 82, 66),
		colorPiernas = Color3.fromRGB(54, 46, 38),
		colorCapa = Color3.fromRGB(124, 102, 74),
		colorAcento = Color3.fromRGB(78, 182, 245),
		ojosIbad = true,
		esAmbiental = true,
		velocidad = 8.5,
		rutina = {
			{ offset = Vector3.new(-18, 0.7, 6), espera = 6.0, mirar = Vector3.new(-21, 0.7, -2), accion = "revisar" },
			{ offset = Vector3.new(-4, 0.7, 6), espera = 5.5, mirar = Vector3.new(-7, 0.7, -2), accion = "revisar" },
			{ offset = Vector3.new(-4, 0.7, 12), espera = 5.0, mirar = Vector3.new(0, 0.7, 10), accion = "revisar" },
		},
	},
	{
		id = "ExploradorRefugios",
		nombre = "Vigia del Refugio",
		titulo = "Guardia de las Tiendas",
		faccion = "Fremen",
		lugar = "Refugios",
		desplazamiento = Vector3.new(20, 0.7, 8),
		mirarHacia = Vector3.new(20, 0.7, 24),
		plantilla = "PersonajeMujerR15",
		arma = "Crysknife",
		colorPiel = Color3.fromRGB(176, 132, 96),
		colorTorso = Color3.fromRGB(84, 68, 52),
		colorPiernas = Color3.fromRGB(52, 42, 34),
		colorCapa = Color3.fromRGB(138, 108, 74),
		colorAcento = Color3.fromRGB(84, 186, 255),
		ojosIbad = true,
		esAmbiental = true,
		velocidad = 9.5,
		rutina = {
			{ offset = Vector3.new(20, 0.7, 8), espera = 5.0, mirar = Vector3.new(20, 0.7, 25), accion = "vigilar" },
			{ offset = Vector3.new(8, 0.7, 12), espera = 5.0, mirar = Vector3.new(0, 0.7, 25), accion = "vigilar" },
			{ offset = Vector3.new(22, 0.7, -6), espera = 5.0, mirar = Vector3.new(40, 0.7, -6), accion = "vigilar" },
		},
	},
}

type EstadoAnimNPC = {
	modelo: Model,
	hum: Humanoid,
	raiz: BasePart,
	motores: { [string]: { m: Motor6D, base: CFrame } },
	fase: number,
	accionActual: string,
	activo: boolean,
}

local npcsAnimados: { EstadoAnimNPC } = {}

-- Suelda una pieza decorativa (arma, ojos) a una parte del NPC para que se mueva con el.
local function soldarANPC(pieza: BasePart, padre: BasePart, modelo: Model)
	pieza.Anchored = false
	pieza.CanCollide = false
	pieza.CanQuery = false
	pieza.CanTouch = false
	pieza.Massless = true
	pieza.Parent = modelo
	local w = Instance.new("WeldConstraint")
	w.Part0 = padre
	w.Part1 = pieza
	w.Parent = pieza
end

local function equiparArmaVisual(modelo: Model, tipoArma: string)
	local mano = (modelo:FindFirstChild("RightHand", true) or modelo:FindFirstChild("Right Arm", true) or modelo:FindFirstChild("UpperTorso", true)) :: BasePart?
	if not mano then
		return
	end
	local modelos = ServerStorage:FindFirstChild("Modelos")

	if tipoArma == "EspadaAtreides" then
		local espadaPBR = modelos and modelos:FindFirstChild("EspadaAtreidesPBR")
		local mesh = espadaPBR and espadaPBR:FindFirstChildWhichIsA("MeshPart", true)
		if mesh then
			local clon = mesh:Clone()
			clon.Name = "ArmaPersonal"
			clon.Size = Vector3.new(0.22, 3.2, 0.42)
			clon.CFrame = mano.CFrame * CFrame.new(0, -0.35, -1.2) * CFrame.Angles(math.rad(-82), 0, 0)
			soldarANPC(clon, mano, modelo)
			return
		end
	elseif tipoArma == "Crysknife" then
		local cuchilloPBR = modelos and modelos:FindFirstChild("CuchilloPBR")
		local mesh = cuchilloPBR and cuchilloPBR:FindFirstChildWhichIsA("MeshPart", true)
		if mesh then
			local clon = mesh:Clone()
			clon.Name = "ArmaPersonal"
			clon.Size = Vector3.new(0.18, 1.85, 0.36)
			clon.Color = Color3.fromRGB(236, 228, 208)
			clon.CFrame = mano.CFrame * CFrame.new(0, -0.25, -0.85) * CFrame.Angles(math.rad(-85), 0, 0)
			soldarANPC(clon, mano, modelo)
			return
		end
	end

	local p = Instance.new("Part")
	p.Name = "ArmaPersonal"
	if tipoArma == "PistolaMaula" then
		p.Size = Vector3.new(0.22, 0.52, 1.15)
		p.Color = Color3.fromRGB(44, 42, 46)
		p.Material = Enum.Material.Metal
		p.CFrame = mano.CFrame * CFrame.new(0, -0.15, -0.55)
	elseif tipoArma == "GanchosMontador" then
		p.Shape = Enum.PartType.Cylinder
		p.Size = Vector3.new(2.1, 0.2, 0.2)
		p.Color = Color3.fromRGB(154, 122, 84)
		p.Material = Enum.Material.Metal
		p.CFrame = mano.CFrame * CFrame.new(0, -0.2, -0.8) * CFrame.Angles(0, math.rad(90), 0)
	else
		p.Size = Vector3.new(0.14, 0.22, 2.4)
		p.Color = Color3.fromRGB(210, 212, 218)
		p.Material = Enum.Material.Metal
		p.CFrame = mano.CFrame * CFrame.new(0, -0.25, -1.1)
	end
	soldarANPC(p, mano, modelo)
end

local function vestirDetallesDune(modelo: Model, def: DefinicionNPC)
	local torso = (modelo:FindFirstChild("UpperTorso", true) or modelo:FindFirstChild("Torso", true)) :: BasePart?
	local cabeza = modelo:FindFirstChild("Head", true) :: BasePart?
	if torso then
		TrajeDune.vestir(modelo, torso, cabeza, def.faccion, {
			torso = def.colorTorso,
			piernas = def.colorPiernas,
			capa = def.colorCapa,
			acento = def.colorAcento,
		}, false)
	end

	if cabeza and def.ojosIbad then
		local azul = Color3.fromRGB(64, 184, 255)
		local escalaCara = cabeza.Size.X / 1.2
		local zCara = -(cabeza.Size.Z / 2 + 0.03)
		for _, lado in { { nombre = "OjoIbadIzq", x = -0.21 }, { nombre = "OjoIbadDer", x = 0.21 } } do
			local ojo = Instance.new("Part")
			ojo.Name = lado.nombre
			ojo.Size = Vector3.new(0.13 * escalaCara, 0.09 * escalaCara, 0.06)
			ojo.Color = azul
			ojo.Material = Enum.Material.Neon
			ojo.Transparency = 0.25
			ojo.CastShadow = false
			ojo.CFrame = cabeza.CFrame * CFrame.new(lado.x * escalaCara, 0.1 * escalaCara, zCara)
			soldarANPC(ojo, cabeza, modelo)
		end
	end

	equiparArmaVisual(modelo, def.arma)
end

local PLANTILLAS_TENIBLES = {
	PersonajeHombreRthro = true,
	SoldadoRthro = true,
	PersonajeMujerR15 = true,
}
local PLANTILLAS_PELO_OSCURO = {
	PersonajeHombreRthro = true,
	SoldadoRthro = true,
}

local function esPelo(acc: Accessory): boolean
	if acc.AccessoryType == Enum.AccessoryType.Hair then
		return true
	end
	local n = string.lower(acc.Name)
	return n:find("hair") ~= nil or n:find("pelo") ~= nil
end

-- Asegura que todas las piezas sueltas del rig (accesorios/armaduras internas) sigan soldadas y desancladas al moverse.
local function prepararFisicaMovimiento(modelo: Model, def: DefinicionNPC, baseCF: CFrame): (Humanoid?, BasePart?, BasePart?)
	local hum = modelo:FindFirstChildOfClass("Humanoid") or modelo:FindFirstChildWhichIsA("Humanoid", true)
	local raiz = (modelo:FindFirstChild("HumanoidRootPart", true) or modelo.PrimaryPart) :: BasePart?
	local torso = (modelo:FindFirstChild("UpperTorso", true) or modelo:FindFirstChild("Torso", true) or raiz) :: BasePart?

	if not (hum and raiz) then
		return nil, nil, nil
	end

	modelo.PrimaryPart = raiz
	hum.MaxHealth = 100
	hum.Health = 100
	hum.WalkSpeed = def.velocidad or 10
	hum.JumpPower = 42
	hum.AutoRotate = true
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.DisplayWhenDamaged
	hum:SetStateEnabled(Enum.HumanoidStateType.Climbing, false)

	-- Calcular HipHeight limpio si viene en 0
	if hum.HipHeight < 0.5 then
		hum.HipHeight = 2.0
	end

	-- Posicionar de pie sobre el suelo ANTES de desanclar
	modelo:PivotTo(baseCF)
	local boxCF, boxSize = modelo:GetBoundingBox()
	local piesY = boxCF.Position.Y - boxSize.Y / 2
	local ajusteY = (baseCF.Position.Y + 0.15) - piesY
	modelo:PivotTo(modelo:GetPivot() + Vector3.new(0, ajusteY, 0))

	vestirDetallesDune(modelo, def)

	-- Desanclar TODAS las piezas para que Humanoid:MoveTo camine libremente sin colisionar contra el jugador
	for _, d in modelo:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = false
			-- HumanoidRootPart sin colision (no empuja al jugador); el Humanoid usa su raycast interno para pisar el suelo
			d.CanCollide = false
		end
	end

	pcall(function()
		raiz:SetNetworkOwner(nil)
	end)

	return hum, raiz, torso
end

local function clonarAvatarHumanoReal(def: DefinicionNPC, baseCF: CFrame): (Model?, Humanoid?, BasePart?, BasePart?)
	local carpeta = ServerStorage:FindFirstChild("Modelos")
	if not carpeta then
		return nil, nil, nil, nil
	end
	local plantilla = carpeta:FindFirstChild(def.plantilla)
	if not (plantilla and plantilla:IsA("Model")) then
		return nil, nil, nil, nil
	end

	local clon = plantilla:Clone()
	clon.Name = def.id

	local tenible = PLANTILLAS_TENIBLES[def.plantilla] == true
	for _, desc in clon:GetDescendants() do
		local enAccesorio = desc:FindFirstAncestorWhichIsA("Accessory") ~= nil
		if desc:IsA("LuaSourceContainer") or desc:IsA("Light") then
			desc:Destroy()
		elseif desc:IsA("SurfaceAppearance") and tenible and not enAccesorio and (def.plantilla == "PersonajeHombreRthro" or not (desc.Parent and desc.Parent.Name == "Head")) then
			desc:Destroy()
		elseif (desc:IsA("Shirt") or desc:IsA("Pants") or desc:IsA("ShirtGraphic")) and tenible then
			desc:Destroy()
		elseif desc:IsA("BasePart") then
			desc.Anchored = true
			desc.CanCollide = false
			if tenible and not enAccesorio then
				local n = desc.Name
				if n:find("Torso") or n:find("Arm") or n:find("Hand") then
					desc.Color = def.colorTorso
					desc.Material = Enum.Material.Fabric
					if desc:IsA("MeshPart") then
						desc.TextureID = ""
					end
				elseif n:find("Leg") or n:find("Foot") then
					desc.Color = def.colorPiernas
					desc.Material = Enum.Material.Fabric
					if desc:IsA("MeshPart") then
						desc.TextureID = ""
					end
				elseif n == "Head" then
					desc.Color = def.colorPiel
				end
			end
		end
	end

	if PLANTILLAS_PELO_OSCURO[def.plantilla] then
		for _, acc in clon:GetDescendants() do
			if acc:IsA("Accessory") and esPelo(acc) then
				local h = acc:FindFirstChild("Handle")
				if h and h:IsA("BasePart") then
					h.Color = Color3.fromRGB(36, 28, 24)
					if h:IsA("MeshPart") then
						h.TextureID = ""
					end
				end
			end
		end
	end

	local hum, raiz, torso = prepararFisicaMovimiento(clon, def, baseCF)
	if not (hum and raiz and torso) then
		clon:Destroy()
		return nil, nil, nil, nil
	end
	return clon, hum, raiz, torso
end

local function construirHumanoideFallback(def: DefinicionNPC, baseCF: CFrame): (Model?, Humanoid?, BasePart?, BasePart?)
	local desc = Instance.new("HumanoidDescription")
	desc.BodyTypeScale = 0.85
	desc.ProportionScale = 0.65
	desc.HeightScale = 1.04
	desc.WidthScale = 0.96
	desc.DepthScale = 0.94
	desc.HeadScale = 0.94
	desc.HeadColor = def.colorPiel
	desc.TorsoColor = def.colorTorso
	desc.LeftArmColor = def.colorTorso
	desc.RightArmColor = def.colorTorso
	desc.LeftLegColor = def.colorPiernas
	desc.RightLegColor = def.colorPiernas

	local ok, modelo = pcall(function()
		return Players:CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R15)
	end)
	if not (ok and modelo and modelo:IsA("Model")) then
		return nil, nil, nil, nil
	end

	modelo.Name = def.id
	for _, d in modelo:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
			d.Material = if d.Name == "Head" then Enum.Material.SmoothPlastic else Enum.Material.Fabric
		end
	end

	local hum, raiz, torso = prepararFisicaMovimiento(modelo, def, baseCF)
	if not (hum and raiz and torso) then
		modelo:Destroy()
		return nil, nil, nil, nil
	end
	return modelo, hum, raiz, torso
end

-- Registra los Motor6D del NPC para animar suavemente piernas y brazos al caminar o trabajar (cero T-pose).
local function registrarAnimacionNPC(modelo: Model, hum: Humanoid, raiz: BasePart): EstadoAnimNPC
	local motores: { [string]: { m: Motor6D, base: CFrame } } = {}
	local buscados = {
		LeftHip = true,
		RightHip = true,
		LeftKnee = true,
		RightKnee = true,
		LeftShoulder = true,
		RightShoulder = true,
		Waist = true,
	}
	for _, d in modelo:GetDescendants() do
		if d:IsA("Motor6D") and buscados[d.Name] then
			motores[d.Name] = { m = d, base = d.C0 }
		end
	end
	local estado: EstadoAnimNPC = {
		modelo = modelo,
		hum = hum,
		raiz = raiz,
		motores = motores,
		fase = math.random() * math.pi * 2,
		accionActual = "vigilar",
		activo = true,
	}
	table.insert(npcsAnimados, estado)
	return estado
end

local function hayJugadorCerca(posicion: Vector3, radio: number): boolean
	for _, jugador in Players:GetPlayers() do
		local ch = jugador.Character
		local r = ch and ch:FindFirstChild("HumanoidRootPart") :: BasePart?
		if r and (r.Position - posicion).Magnitude <= radio then
			return true
		end
	end
	return false
end

local function orientarSuaveHacia(raiz: BasePart, objetivo: Vector3)
	local pos = raiz.Position
	local flat = Vector3.new(objetivo.X, pos.Y, objetivo.Z)
	if (flat - pos).Magnitude > 0.3 then
		raiz.CFrame = CFrame.lookAt(pos, flat)
	end
end

-- Bucle de rutina por faccion (MoveTo + pausa de trabajo + anti-atasco 8 s + ahorro CPU si no hay nadie cerca)
local function iniciarRutinaNPC(
	modelo: Model,
	hum: Humanoid,
	raiz: BasePart,
	centroLugar: Vector3,
	def: DefinicionNPC,
	estadoAnim: EstadoAnimNPC
)
	local paradas = def.rutina
	if #paradas == 0 then
		return
	end

	task.spawn(function()
		-- Desfase inicial para que los NPC no caminen todos sincronizados como robots
		task.wait(math.random() * 2.5)
		local idx = 1

		while modelo.Parent and hum.Health > 0 do
			-- Pausa bucle si todos los jugadores estan lejos (> 230 studs) para mantener FPS altos
			if not hayJugadorCerca(centroLugar, 230) then
				estadoAnim.activo = false
				task.wait(1.8)
				continue
			end
			estadoAnim.activo = true

			local parada = paradas[idx]
			local destino = centroLugar + parada.offset

			-- Si el NPC se cayo fuera de la plataforma por cualquier motivo, reubicarlo limpio
			if raiz.Position.Y < -15 or (raiz.Position - centroLugar).Magnitude > 140 then
				modelo:PivotTo(CFrame.new(destino + Vector3.new(0, 3.2, 0)))
			end

			estadoAnim.accionActual = "caminar"
			hum:MoveTo(destino)

			local inicio = os.clock()
			local llego = false
			while modelo.Parent and hum.Health > 0 do
				local dist = Vector3.new(raiz.Position.X - destino.X, 0, raiz.Position.Z - destino.Z).Magnitude
				if dist <= 2.6 then
					llego = true
					break
				end
				if os.clock() - inicio >= 8 then
					-- Anti-atasco: un salto y pasa al siguiente punto
					hum.Jump = true
					break
				end
				task.wait(0.25)
			end

			if not (modelo.Parent and hum.Health > 0) then
				break
			end

			-- Parada de trabajo mirando el punto correspondiente
			hum:MoveTo(raiz.Position)
			estadoAnim.accionActual = parada.accion or "vigilar"
			if llego and parada.mirar then
				orientarSuaveHacia(raiz, centroLugar + parada.mirar)
			end

			local espera = parada.espera or (3.5 + math.random() * 2.5)
			local finEspera = os.clock() + espera
			while os.clock() < finEspera and modelo.Parent and hum.Health > 0 do
				task.wait(0.4)
			end

			idx = (idx % #paradas) + 1
		end
	end)
end

local function agregarEtiquetaYPrompt(ancla: BasePart, def: DefinicionNPC, dialogoRemote: RemoteEvent, campana: any)
	-- Etiqueta flotante solo para personajes con nombre (misiones); los ambientales son 100 % 3D limpios sin carteles encima
	if not def.esAmbiental then
		local cartel = Instance.new("BillboardGui")
		cartel.Name = "NombreNPC"
		cartel.Size = UDim2.fromOffset(230, 48)
		cartel.StudsOffset = Vector3.new(0, 3.6, 0)
		cartel.MaxDistance = 48
		cartel.AlwaysOnTop = false
		cartel.Parent = ancla

		local marco = Instance.new("Frame")
		marco.Size = UDim2.fromScale(1, 1)
		marco.BackgroundColor3 = Color3.fromRGB(16, 13, 10)
		marco.BackgroundTransparency = 0.22
		marco.Parent = cartel

		local esquinas = Instance.new("UICorner")
		esquinas.CornerRadius = UDim.new(0, 4)
		esquinas.Parent = marco

		local borde = Instance.new("UIStroke")
		borde.Color = def.colorAcento
		borde.Thickness = 1.2
		borde.Transparency = 0.3
		borde.Parent = marco

		local nombreLbl = Instance.new("TextLabel")
		nombreLbl.Position = UDim2.fromOffset(6, 4)
		nombreLbl.Size = UDim2.new(1, -12, 0, 20)
		nombreLbl.BackgroundTransparency = 1
		nombreLbl.TextColor3 = Color3.fromRGB(234, 206, 152)
		nombreLbl.Font = Enum.Font.Michroma
		nombreLbl.TextSize = 11
		nombreLbl.Text = string.upper(def.nombre)
		nombreLbl.Parent = marco

		local subLbl = Instance.new("TextLabel")
		subLbl.Position = UDim2.fromOffset(6, 25)
		subLbl.Size = UDim2.new(1, -12, 0, 18)
		subLbl.BackgroundTransparency = 1
		subLbl.TextColor3 = Color3.fromRGB(190, 176, 154)
		subLbl.Font = Enum.Font.Gotham
		subLbl.TextSize = 11
		subLbl.Text = def.titulo .. " · " .. def.faccion
		subLbl.Parent = marco
	end

	-- Prompt [F] Hablar soldado al torso (funciona incluso con el NPC caminando!)
	if def.dialogo then
		local prompt = Instance.new("ProximityPrompt")
		prompt.Name = "HablarNPC"
		prompt.ActionText = "Hablar"
		prompt.ObjectText = def.nombre
		prompt.KeyboardKeyCode = Enum.KeyCode.F
		prompt.HoldDuration = 0
		prompt.MaxActivationDistance = 16
		prompt.RequiresLineOfSight = false
		prompt.Parent = ancla

		prompt.Triggered:Connect(function(jugador)
			local textoMision = campana.registrarHablado(jugador, def.id)
			dialogoRemote:FireClient(jugador, {
				npcId = def.id,
				nombre = def.nombre,
				faccion = def.faccion,
				texto = textoMision or def.dialogo,
			})
		end)
	end
end

local function instanciarNPC(carpeta: Folder, def: DefinicionNPC, dialogoRemote: RemoteEvent, campana: any): boolean
	local infoLugar = Config.LugaresInfo[def.lugar]
	if not infoLugar then
		return false
	end

	local pos = infoLugar.centro + def.desplazamiento
	local objetivo = infoLugar.centro + def.mirarHacia
	local baseCF = CFrame.lookAt(pos, Vector3.new(objetivo.X, pos.Y, objetivo.Z))

	local modelo, hum, raiz, torso = clonarAvatarHumanoReal(def, baseCF)
	if not (modelo and hum and raiz and torso) then
		modelo, hum, raiz, torso = construirHumanoideFallback(def, baseCF)
	end
	if not (modelo and hum and raiz and torso) then
		return false
	end

	modelo:SetAttribute("EsNPC", true)
	modelo:SetAttribute("Faccion", def.faccion)
	modelo:SetAttribute("NombreNPC", def.nombre)
	CollectionService:AddTag(modelo, "NPCCombate")
	modelo.Parent = carpeta

	agregarEtiquetaYPrompt(torso, def, dialogoRemote, campana)
	local estadoAnim = registrarAnimacionNPC(modelo, hum, raiz)
	iniciarRutinaNPC(modelo, hum, raiz, infoLugar.centro, def, estadoAnim)

	-- Si un NPC muere en combate cuerpo a cuerpo, reaparece limpio en su puesto a los 12 s
	hum.Died:Connect(function()
		estadoAnim.activo = false
		task.delay(12, function()
			if modelo.Parent then
				modelo:Destroy()
			end
			if carpeta.Parent then
				instanciarNPC(carpeta, def, dialogoRemote, campana)
			end
		end)
	end)

	return true
end

function NPCServidor.start(remotes: Folder, campana: any)
	local dialogoRemote = remotes:WaitForChild("DialogoNPC") :: RemoteEvent

	table.clear(npcsAnimados)
	local existente = workspace:FindFirstChild("NPCsDune")
	if existente then
		existente:Destroy()
	end
	local carpeta = Instance.new("Folder")
	carpeta.Name = "NPCsDune"
	carpeta.Parent = workspace

	local creados = 0
	for _, def in LISTA_NPC do
		if creados >= Config.MaxNPC then
			break
		end
		if instanciarNPC(carpeta, def, dialogoRemote, campana) then
			creados += 1
		end
	end
	for _, def in LISTA_AMBIENTALES do
		if creados >= Config.MaxNPC then
			break
		end
		if instanciarNPC(carpeta, def, dialogoRemote, campana) then
			creados += 1
		end
	end

	-- Bucle unico y ligero para animar pasos, balanceo de brazos y gestos de trabajo de los NPC activos
	RunService.Heartbeat:Connect(function(dt)
		local paso = math.min(dt, 0.05)
		local i = #npcsAnimados
		while i >= 1 do
			local st = npcsAnimados[i]
			if not (st.modelo.Parent and st.raiz.Parent and st.hum.Health > 0) then
				table.remove(npcsAnimados, i)
			elseif st.activo then
				local velH = Vector3.new(st.raiz.AssemblyLinearVelocity.X, 0, st.raiz.AssemblyLinearVelocity.Z).Magnitude
				local mot = st.motores
				if velH > 1.2 then
					st.fase += paso * math.clamp(velH * 0.85, 5, 11)
					local osc = math.sin(st.fase)
					local ampPierna = math.rad(28)
					local ampBrazo = math.rad(22)
					if mot.LeftHip then
						mot.LeftHip.m.C0 = mot.LeftHip.base * CFrame.Angles(osc * ampPierna, 0, 0)
					end
					if mot.RightHip then
						mot.RightHip.m.C0 = mot.RightHip.base * CFrame.Angles(-osc * ampPierna, 0, 0)
					end
					if mot.LeftKnee then
						mot.LeftKnee.m.C0 = mot.LeftKnee.base * CFrame.Angles(-math.max(0, -osc) * math.rad(26), 0, 0)
					end
					if mot.RightKnee then
						mot.RightKnee.m.C0 = mot.RightKnee.base * CFrame.Angles(-math.max(0, osc) * math.rad(26), 0, 0)
					end
					if mot.LeftShoulder then
						mot.LeftShoulder.m.C0 = mot.LeftShoulder.base * CFrame.Angles(-osc * ampBrazo, 0, 0)
					end
					if mot.RightShoulder then
						mot.RightShoulder.m.C0 = mot.RightShoulder.base * CFrame.Angles(osc * ampBrazo, 0, 0)
					end
					if mot.Waist then
						mot.Waist.m.C0 = mot.Waist.base
					end
				else
					-- Parado trabajando: gesto sutil segun rutina (cosechar / forja / revisar / vigilar)
					st.fase += paso * 2.2
					local gesto = math.sin(st.fase)
					if mot.LeftHip then mot.LeftHip.m.C0 = mot.LeftHip.base end
					if mot.RightHip then mot.RightHip.m.C0 = mot.RightHip.base end
					if mot.LeftKnee then mot.LeftKnee.m.C0 = mot.LeftKnee.base end
					if mot.RightKnee then mot.RightKnee.m.C0 = mot.RightKnee.base end

					if st.accionActual == "cosechar" or st.accionActual == "forja" then
						if mot.Waist then
							mot.Waist.m.C0 = mot.Waist.base * CFrame.Angles(math.rad(-22) + gesto * math.rad(6), 0, 0)
						end
						if mot.RightShoulder then
							mot.RightShoulder.m.C0 = mot.RightShoulder.base * CFrame.Angles(math.rad(38) + gesto * math.rad(16), 0, 0)
						end
						if mot.LeftShoulder then
							mot.LeftShoulder.m.C0 = mot.LeftShoulder.base * CFrame.Angles(math.rad(22), 0, 0)
						end
					elseif st.accionActual == "revisar" or st.accionActual == "agua" then
						if mot.Waist then
							mot.Waist.m.C0 = mot.Waist.base * CFrame.Angles(math.rad(-6), gesto * math.rad(10), 0)
						end
						if mot.RightShoulder then
							mot.RightShoulder.m.C0 = mot.RightShoulder.base * CFrame.Angles(math.rad(24) + gesto * math.rad(8), 0, 0)
						end
						if mot.LeftShoulder then
							mot.LeftShoulder.m.C0 = mot.LeftShoulder.base
						end
					else
						if mot.Waist then
							mot.Waist.m.C0 = mot.Waist.base * CFrame.Angles(0, gesto * math.rad(8), 0)
						end
						if mot.LeftShoulder then mot.LeftShoulder.m.C0 = mot.LeftShoulder.base end
						if mot.RightShoulder then mot.RightShoulder.m.C0 = mot.RightShoulder.base end
					end
				end
			end
			i -= 1
		end
	end)

	print("[Dune] Personajes humanos vivos cargados (con movimiento, rutinas y vida):", creados)
end

return NPCServidor
