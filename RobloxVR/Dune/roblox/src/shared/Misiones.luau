-- Campana de 10 misiones fiel a Dune (peliculas de Denis Villeneuve y novela de Frank Herbert).
local Misiones = {}

export type Mision = {
	id: string,
	numero: number,
	titulo: string,
	lugar: string,
	tipo: string, -- "hablar", "agarrar", "visitar", "martilleador", "montar_gusano", "pilotar"
	objetivo: string,
	descripcion: string,
	dialogoInicio: string,
	dialogoFin: string,
}

Misiones.Lista = {
	{
		id = "m1_llegada_arrakeen",
		numero = 1,
		titulo = "Audiencia en Arrakeen",
		lugar = "Arrakeen",
		tipo = "hablar",
		objetivo = "PaulAtreides",
		descripcion = "Habla con Paul Atreides frente al Palacio de la Residencia en Arrakeen.",
		dialogoInicio = "Arrakis es tan hermoso como implacable. Antes de adentrarte en el erg, prepara tu equipo con Gurney.",
		dialogoFin = "Bien. Recoge la cantimplora del destiltraje en la mesa de suministros de la plaza.",
	},
	{
		id = "m2_equipo_destiltraje",
		numero = 2,
		titulo = "Disciplina del agua",
		lugar = "Arrakeen",
		tipo = "agarrar",
		objetivo = "CantimploraDestiltraje",
		descripcion = "Recoge la Cantimplora del Destiltraje (tecla E) en la mesa de suministros de Arrakeen.",
		dialogoInicio = "El agua es la vida misma en Dune. Nunca cruces la Muralla Escudo sin tu destiltraje listo.",
		dialogoFin = "Cantimplora asegurada. Ahora dirigete a la Zona de Aterrizaje Central o pilota un ornitoptero.",
	},
	{
		id = "m3_vuelo_ornitoptero",
		numero = 3,
		titulo = "Alas sobre el desierto",
		lugar = "ZonaAterrizaje",
		tipo = "hablar",
		objetivo = "DuncanIdaho",
		descripcion = "Llega a la Zona de Aterrizaje Central y habla con Duncan Idaho junto a los ornitopteros.",
		dialogoInicio = "Los ornitopteros son la forma mas rapida de cruzar el desierto sin despertar a Shai-Hulud.",
		dialogoFin = "Puedes sentarte en cualquier ornitoptero o VTOL para pilotarlo libremente por todo Arrakis.",
	},
	{
		id = "m4_estacion_kynes",
		numero = 4,
		titulo = "El sueno de Liet-Kynes",
		lugar = "Refugios",
		tipo = "hablar",
		objetivo = "LietKynes",
		descripcion = "Visita la Estacion Imperial y los Refugios para hablar con la Dra. Liet-Kynes.",
		dialogoInicio = "Bajo la arena duerme un oceano oculto. Estudio la ecologia del gusano y la especia.",
		dialogoFin = "Sigue hacia el sur y cruza los canones rocosos de la Muralla Escudo hacia Sietch Tabr.",
	},
	{
		id = "m5_muralla_escudo",
		numero = 5,
		titulo = "Paso de la Cuenca Hagga",
		lugar = "Canyones",
		tipo = "visitar",
		objetivo = "Canyones",
		descripcion = "Cruza los canones de la Muralla Escudo donde la roca frena a los gusanos.",
		dialogoInicio = "Ningun gusano de arena puede atravesar esta barrera de arenisca milenaria.",
		dialogoFin = "Has atravesado la Muralla Escudo. Sietch Tabr te aguarda excavado en la roca al oeste.",
	},
	{
		id = "m6_sietch_tabr",
		numero = 6,
		titulo = "El agua de Sietch Tabr",
		lugar = "SietchTabr",
		tipo = "hablar",
		objetivo = "Stilgar",
		descripcion = "Entra en las cavernas de Sietch Tabr y habla con Stilgar junto a los depositos de agua.",
		dialogoInicio = "Entras en Sietch Tabr. Respeta el agua de la tribu y escucha a Chani si buscas el camino del desierto.",
		dialogoFin = "El Sietch te abre sus puertas. Empuna un Crysknife sagrado en nuestra armeria.",
	},
	{
		id = "m7_filo_crys",
		numero = 7,
		titulo = "El diente de Shai-Hulud",
		lugar = "SietchTabr",
		tipo = "agarrar",
		objetivo = "Crysknife",
		descripcion = "Coge un Crysknife sagrado (tecla E) en la sala comun de Sietch Tabr.",
		dialogoInicio = "Un Crysknife nunca debe volver a su vaina sin honor. Tallado del diente de un gran hacedor.",
		dialogoFin = "Has ganado el respeto de Sietch Tabr. Ahora vigila la cosecha de especia al este.",
	},
	{
		id = "m8_campos_especia",
		numero = 8,
		titulo = "Cosecha de melange",
		lugar = "CamposEspecia",
		tipo = "hablar",
		objetivo = "Chani",
		descripcion = "Inspecciona los Campos de Especia y habla con Chani cerca de la cosechadora.",
		dialogoInicio = "Las cosechadoras saquean el desierto y enfurecen a Shai-Hulud. No corras sin parar sobre la arena.",
		dialogoFin = "Ten cuidado: si corres con ritmo en arena abierta, el gusano te perseguira y te devorara.",
	},
	{
		id = "m9_sombras_carthag",
		numero = 9,
		titulo = "La sombra de Carthag",
		lugar = "InstalacionesHarkonnen",
		tipo = "hablar",
		objetivo = "RabbanHarkonnen",
		descripcion = "Explora la fortaleza industrial de Carthag y enfrentate en palabras al Comandante Rabban.",
		dialogoInicio = "Quien controla la especia controla el universo. Carthag jamas detendra sus fundiciones.",
		dialogoFin = "Has reconocido todos los dominios de Arrakis. Solo resta la prueba suprema en el Erg Profundo.",
	},
	{
		id = "m10_jinete_arena",
		numero = 10,
		titulo = "Llamada de Shai-Hulud",
		lugar = "MarDeDunas",
		tipo = "martilleador",
		objetivo = "Martilleador",
		descripcion = "Coge un Martilleador y activalo en el Mar de Dunas para convocar a Shai-Hulud (los Fremen pueden montarlo).",
		dialogoInicio = "Planta el martilleador en las dunas profundas. Si eres Fremen, sube con tus ganchos y domina al coloso.",
		dialogoFin = "Has completado la campana de Arrakis. El desierto, las naves y Shai-Hulud son tuyos.",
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
