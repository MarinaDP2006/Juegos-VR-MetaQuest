--!strict
-- Configuración compartida de HTTYD Experience. Solo datos: nada de IA generativa.
-- Vive en ReplicatedStorage/HTTYD (Rojo). La leen servidor y cliente.
local Config = {}

Config.Titulo = "HTTYD Experience"
Config.Lugares = { "Berk", "IslaMelodia", "IslaDragones" }
Config.MaxNPC = 29 -- límite global de NPC en todo el juego
Config.Estilo = "Semi-realista: vikingos personas, islas tipo Feroe/Irlanda del Norte, dragones como criaturas. Nada de bloques."
Config.Plataformas = { "PC", "MetaQuest3", "MetaQuest3S", "MetaQuest2", "Movil" }

-- Al entrar se elige hombre o mujer. Decide las manos vikingas en VR
-- (ReplicatedStorage.HTTYD.Mallas.ManoHombre / ManoMujer) y el aspecto del avatar.
Config.Generos = { "Hombre", "Mujer" }

-- Manos VR (1 stud ≈ 28 cm). Se ajustan probando en las Quest 3 (hito TestVR 1).
Config.Hand = {
	Reach = 1.3, -- radio de agarre desde la palma (studs)
	PressRadius = 0.18, -- holgura del índice al pulsar botones físicos
	-- Giro de la mano respecto al mando de Quest (grados).
	RollRight = -90,
	RollLeft = 90,
	Pitch = -15,
}

-- Coger en PC (avatar en tercera persona)
Config.PC = {
	GrabReach = 6, -- distancia máxima de la mano del avatar al objeto (studs)
	ThrowSpeed = 45, -- velocidad del lanzamiento con clic izquierdo (studs/s)
}

Config.Server = {
	MaxGrabDistance = 25, -- distancia máxima del personaje al objeto en VR
	RequestCooldown = 0.1, -- segundos mínimos entre peticiones de agarre
	SaveCooldown = 10, -- segundos entre guardados
	DataStoreName = "HTTYDProgress_v1",
}

-- Etiqueta de CollectionService para todo lo que se puede coger
Config.GrabTag = "Grabbable"

return Config
