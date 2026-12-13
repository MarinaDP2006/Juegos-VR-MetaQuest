-- Campana de 10 misiones de Dune Experience VR (fiel a Dune 2021 y Parte Dos 2024).
-- Dialogos escritos a mano en espanol, sin IA generativa en el juego.
local Misiones = {}

export type Mision = {
	id: string,
	numero: number,
	titulo: string,
	lugar: string,
	tipo: string, -- "hablar", "agarrar", "visitar", "martilleador", "ornitoptero"
	objetivo: string,
	descripcion: string,
	dialogoInicio: string,
	dialogoFin: string,
}

Misiones.Lista = {
	{
		id = "m1_llegada_arrakeen",
		numero = 1,
		titulo = "Llegada a Arrakeen",
		lugar = "Arrakeen",
		tipo = "hablar",
		objetivo = "OficialAtreides",
		descripcion = "Habla con el oficial Atreides en la plaza frente al Palacio de Arrakeen.",
		dialogoInicio = "Bienvenido a Arrakis. El calor no perdona: revisa tu equipo antes de salir de la ciudad.",
		dialogoFin = "Bien. Recoge tu equipo del destiltraje en la mesa de suministros.",
	},
	{
		id = "m2_equipo_destiltraje",
		numero = 2,
		titulo = "Equipo del desierto",
		lugar = "Arrakeen",
		tipo = "agarrar",
		objetivo = "CantimploraDestiltraje",
		descripcion = "Coge la Cantimplora del destiltraje en la mesa de suministros de Arrakeen.",
		dialogoInicio = "Sin agua no sobreviviras fuera de la Muralla Escudo. Coge la cantimplora.",
		dialogoFin = "Cantimplora asegurada. Ahora dirigete a la Zona de Aterrizaje central.",
	},
	{
		id = "m3_zona_aterrizaje",
		numero = 3,
		titulo = "Plataforma de ornitopteros",
		lugar = "ZonaAterrizaje",
		tipo = "hablar",
		objetivo = "PilotoOrnitoptero",
		descripcion = "Llega a la Zona de Aterrizaje y habla con el piloto de ornitopteros.",
		dialogoInicio = "Los ornitopteros conectan Arrakeen con el desierto profundo.",
		dialogoFin = "Ruta registrada. Puedes usar los paneles de ornitoptero cuando necesites volar.",
	},
	{
		id = "m4_refugios_desierto",
		numero = 4,
		titulo = "Puesto de los Refugios",
		lugar = "Refugios",
		tipo = "hablar",
		objetivo = "VigiliaRefugio",
		descripcion = "Visita los Refugios del Desierto y comprueba las reservas con el vigia.",
		dialogoInicio = "Las tormentas de Coriolis barren esta zona al caer la tarde.",
		dialogoFin = "El refugio resiste. Sigue hacia el sur para cruzar los canones de la Muralla Escudo.",
	},
	{
		id = "m5_muralla_escudo",
		numero = 5,
		titulo = "Canones de la Muralla Escudo",
		lugar = "Canyones",
		tipo = "visitar",
		objetivo = "Canyones",
		descripcion = "Atraviesa el paso rocoso de los Canones de la Muralla Escudo.",
		dialogoInicio = "La roca protege el paso: ningun gusano puede cruzar la Muralla Escudo.",
		dialogoFin = "Has cruzado el paso rocoso. Sietch Tabr te espera al oeste.",
	},
	{
		id = "m6_sietch_tabr",
		numero = 6,
		titulo = "El agua de Sietch Tabr",
		lugar = "SietchTabr",
		tipo = "hablar",
		objetivo = "GuiaFremen",
		descripcion = "Entra en las cuevas de Sietch Tabr y habla con el guia Fremen junto a los depositos de agua.",
		dialogoInicio = "El agua pertenece a la tribu. Entra en la cueva con respeto.",
		dialogoFin = "Conoces la sala comun y las reservas. Toma un crys o un martilleador si vas al erg.",
	},
	{
		id = "m7_prueba_crys",
		numero = 7,
		titulo = "El filo de Shai-Hulud",
		lugar = "SietchTabr",
		tipo = "agarrar",
		objetivo = "Crysknife",
		descripcion = "Empuna el Crysknife en la sala comun de Sietch Tabr.",
		dialogoInicio = "Un cuchillo crys tallado del diente de un gusano es sagrado entre los Fremen.",
		dialogoFin = "Buen agarre. Ahora inspecciona los Campos de Especia al este.",
	},
	{
		id = "m8_campos_especia",
		numero = 8,
		titulo = "Cosecha en los Campos de Especia",
		lugar = "CamposEspecia",
		tipo = "hablar",
		objetivo = "OteadorEspecia",
		descripcion = "Acercate a la cosechadora en los Campos de Especia y habla con el oteador.",
		dialogoInicio = "La cosechadora atrae senales de gusano: vigila el ritmo sobre la arena.",
		dialogoFin = "Lectura completada. Lleva el informe hacia Carthag o adentrate en el Mar de Dunas.",
	},
	{
		id = "m9_instalaciones_carthag",
		numero = 9,
		titulo = "Sombras sobre Carthag",
		lugar = "InstalacionesHarkonnen",
		tipo = "visitar",
		objetivo = "InstalacionesHarkonnen",
		descripcion = "Reconoce las Instalaciones Harkonnen en Carthag sin perder tu equipo.",
		dialogoInicio = "El humo oscuro marca la industria Harkonnen al norte del desierto.",
		dialogoFin = "Reconocimiento completo. Solo queda la prueba final en el Mar de Dunas.",
	},
	{
		id = "m10_llamada_gusano",
		numero = 10,
		titulo = "Llamada de Shai-Hulud",
		lugar = "MarDeDunas",
		tipo = "martilleador",
		objetivo = "Martilleador",
		descripcion = "Activa un Martilleador en el Mar de Dunas o los Campos de Especia para llamar al gusano.",
		dialogoInicio = "En la arena abierta, el martilleador convoca a Shai-Hulud. Si eres Fremen, podras montarlo.",
		dialogoFin = "Has completado la campana inicial de Arrakis. El desierto entero es tuyo para explorar.",
	},
}

Misiones.PorId = {}
for _, mision in Misiones.Lista do
	Misiones.PorId[mision.id] = mision
end

function Misiones.porNumero(numero: number): Mision?
	return Misiones.Lista[numero]
end

return Misiones
