# DUNE VR

Experiencia de realidad virtual nativa para Meta Quest ambientada en el universo cinematográfico de *Dune* de Denis Villeneuve. El juego se centra en explorar Arrakis, sobrevivir en el desierto, conocer sus facciones e interactuar físicamente con personajes, objetos, tecnología y vehículos.

Este documento recoge el **diseño acordado**. No afirma que las funciones descritas estén ya implementadas o probadas.

## Concepto general

El jugador crea un personaje propio y elige una de tres facciones: **Fremen, Casa Atreides o Casa Harkonnen**. La elección determina la campaña, la base, la ocupación, el equipamiento, las habilidades y la perspectiva desde la que se viven los acontecimientos.

Habrá tres campañas diferentes, conectadas por acontecimientos compartidos del universo de las películas, pero con objetivos, experiencias y finales propios para cada facción.

El juego no será un MMO ni tendrá cooperativo online. Se desarrollará en zonas delimitadas y detalladas de Arrakis, no como una recreación gigantesca de mundo abierto.

## 1. Arrakis y sus localizaciones

La dirección visual y ambiental tomará como referencia las películas *Dune* (2021) y *Dune: Parte Dos* (2024).

Se contemplan ocho grandes zonas:

1. **Arrakeen:** ciudad, espacios de gobierno y zonas vinculadas a las distintas Casas.
2. **Sietch Tabr:** asentamiento Fremen y sus espacios comunitarios y funcionales.
3. **Cañones rocosos:** rutas, escondites y pasos entre formaciones rocosas.
4. **Mar de dunas:** desierto abierto, desplazamientos a pie y encuentros con gusanos.
5. **Campos de especia:** zonas de recolección y operaciones de extracción.
6. **Instalaciones Harkonnen:** puestos de control, maquinaria y zonas de explotación de especia.
7. **Refugios del desierto:** cuevas y refugios naturales.
8. **Zona de aterrizaje:** llegada y salida de transportes y ornithópteros.

No todas las zonas estarán disponibles de la misma manera en cada campaña. El acceso dependerá de la facción y de los acontecimientos del juego.

### Colocación de las zonas sobre el mapa de Arrakis

Las zonas se sitúan según un mapa de Arrakis usado como **plano de situación** (no se recrea el planeta entero ni se hace mundo abierto). Cada zona es un terreno propio hecho con **Unity Terrain**, con aspecto realista: relieve, capas de textura de arena y roca, niebla y luz del desierto. Se viaja entre zonas desde la base o en ornitóptero.

- Sietch Tabr, Depresión del Tuono y Cañones rocosos: en la Muralla Escudo, al oeste.
- Arrakeen (bases Atreides y Harkonnen) y Zona de aterrizaje: al norte de la Muralla Escudo, junto a la Depresión Imperial.
- Instalaciones Harkonnen: Carthag, en la Depresión Hagga.
- Mar de dunas, Campos de especia y Refugios del desierto: fuera de la Muralla Escudo (Erg Menor y la gran extensión).

Los mapas y artes usados como referencia no se suben al repositorio; terrenos, texturas y modelos serán originales.

### Bases de las facciones

Cada facción tendrá **una única base propia**. No habrá una base común entre campañas.

- **Fremen:** Sietch Tabr.
- **Casa Atreides:** instalaciones de la Casa en Arrakeen.
- **Casa Harkonnen:** fortaleza e instalaciones de control en Arrakeen.

Desde la base correspondiente se podrán consultar y gestionar las misiones, el equipamiento, los mapas y los viajes entre zonas. También se podrá practicar con armas, guardar manualmente y repetir misiones.

## 2. Facciones y campañas

Las tres facciones seleccionables serán:

- **Fremen.**
- **Casa Atreides.**
- **Casa Harkonnen.**

Cada facción tendrá una campaña propia de **entre 10 y 15 misiones**. La cantidad concreta podrá variar entre Fremen, Casa Atreides y Casa Harkonnen.

Las campañas compartirán algún acontecimiento, pero tendrán misiones, objetivos, personajes, bases y experiencias diferenciadas según la facción. Cada una presentará los acontecimientos desde su propia perspectiva y tendrá un final distinto.

### Estructura de las misiones

- Entre 10 y 15 misiones por facción.
- Duración prevista de 30 a 45 minutos por misión.
- Cada misión tendrá varios objetivos; no se diseñará como una lista de tareas repetitivas.
- Algunas misiones permitirán explorar libremente antes de cumplir sus objetivos.
- La dificultad será fija y fácil.
- Las misiones completadas podrán repetirse desde la base.
- La exploración y la supervivencia serán el centro de la experiencia: reconocer territorios, encontrar rutas y atravesar o protegerse de zonas peligrosas.
- El combate será poco frecuente y solo aparecerá cuando la situación lo requiera.
- Las campañas podrán tener cantidades diferentes de misiones, siempre dentro del intervalo de 10 a 15.
- Los finales serán distintos, aunque compartirán algún acontecimiento.
- Las misiones tendrán sus propios resultados, pero no provocarán cambios permanentes en el estado general de Arrakis ni modificarán de forma persistente sus zonas o instalaciones.

El contenido y los objetivos concretos de las misiones todavía deberán diseñarse. Este README no inventa ni presenta esos detalles como decisiones ya tomadas.

## 3. Personaje del jugador

El jugador creará su propio personaje. La personalización incluirá:

- Rostro.
- Cuerpo.
- Pelo.
- Edad.

No habrá selección ni grabación de voz y el juego no necesitará acceso al micrófono. La vestimenta dependerá de la facción elegida. Durante la experiencia VR, la representación visible del jugador se centrará en sus manos.

### Ocupaciones

Se podrá elegir una de estas tres ocupaciones:

- **Explorador.**
- **Piloto.**
- **Guerrero.**

La ocupación proporcionará ventajas prácticas en actividades relacionadas con su especialidad, sin modificar estadísticas ni bloquear las acciones básicas de las demás ocupaciones:
- **Explorador:** tendrá ventajas al reconocer territorios y encontrar rutas.
- **Piloto:** tendrá ventajas al manejar ornithópteros y otros desplazamientos vehiculares disponibles.
- **Guerrero:** tendrá ventajas al utilizar armas.

Todas las habilidades y capacidades estarán disponibles desde el inicio. No habrá niveles, progresión de estadísticas ni mejoras de habilidades durante las campañas.

## 4. Personajes no jugables (NPC)

El jugador no controlará a Paul, Chani ni a otros personajes de las películas. El único personaje controlado directamente será el creado por el usuario.

Habrá **menos de 30 NPC en total**. La selección inicial de personajes conocidos incluye:

- **Casa Atreides:** Paul Atreides, Jessica, Duke Leto, Gurney Halleck, Duncan Idaho, Thufir Hawat y Dr. Yueh.
- **Fremen:** Chani, Stilgar, Liet-Kynes, Jamis, Shishakli y Reverend Mother Ramallo.
- **Casa Harkonnen:** Barón Harkonnen, Feyd-Rautha, Glossu Rabban y Piter de Vries.
- **Imperio:** Shaddam IV, Irulan y Reverend Mother Mohiam.
- **Bene Gesserit:** Lady Margot Fenring.

También habrá habitantes, trabajadores de especia, soldados y personal de las instalaciones, siempre dentro del límite total de menos de 30 NPC.

**Todos los personajes son robots**, el jugador incluido. Cada uno va vestido de forma característica como su personaje de las películas. Los NPC y la vista previa se muestran de cintura hacia arriba, siguiendo la presentación visual de First Hand sin copiar sus modelos. El jugador ve en primera persona solo sus dos manos robot, que se animan con los mandos.

Los personajes tendrán rutinas programadas, como caminar, trabajar, entrenar y conversar entre ellos. Los diálogos serán predeterminados; no habrá generación libre de conversaciones. La interacción con NPC incluirá algunas acciones físicas contextuales, como entregar objetos, además de los diálogos establecidos.

En determinadas misiones, algunos NPC podrán acompañar al jugador. Mantendrán cierta distancia y actuarán mediante comportamientos predeterminados, sin mantener conversaciones libres con el jugador durante el acompañamiento.

Las apariencias y vestimentas tomarán como referencia las películas. Las voces serán originales y no imitarán directamente las voces de los actores.

## 5. Supervivencia en Arrakis

La supervivencia ambiental formará parte de la exploración y las misiones.

- **Agua:** estará disponible por defecto. No habrá sistema de obtención, consumo ni gestión de agua.
- **Traje destilador:** estará disponible y no necesitará mantenimiento. Si recibe daños durante un ataque, se reparará automáticamente al cabo de unos segundos.
- **Calor:** el jugador deberá tener en cuenta las condiciones del desierto y buscar protección cuando corresponda.
- **Tormentas de arena:** serán acontecimientos ambientales que afectarán a la exploración.
- **Especia:** podrá encontrarse y recolectarse en las zonas correspondientes durante la exploración. La recolección no se establece como objetivo principal de las misiones.
- **Refugios:** se podrán utilizar refugios naturales y espacios protegidos.
- **Gusanos de arena:** habrá encuentros programados en misiones y encuentros aleatorios.

### Gusanos de arena

Los encuentros aleatorios dependerán de cómo se pise la arena y de la intensidad de las pisadas. El jugador tendrá que aprender el movimiento rítmico que le enseñen personajes como Paul o Chani para desplazarse por las dunas con cuidado.

Según la facción, el jugador aprenderá a evitar los gusanos o tendrá la posibilidad de montarlos. Habrá una experiencia específica para aprender la opción que corresponda a su facción.

- **Fremen:** montan los gusanos. Es su transporte por el desierto.
- **Cómo se llama al gusano:** con un **martilleador** clavado en la arena. Sus golpes rítmicos atraen al gusano para montarlo.
- **Casa Atreides y Casa Harkonnen:** aprenden a evitarlos.

**Aspecto del gusano:** un solo cuerpo continuo, sin segmentos separados. Superficie anillada con placas y vetas onduladas, color arena pálido y mate. Boca circular al frente con láminas radiales finas hacia un centro oscuro, rodeada de grandes placas curvas que se abren como mandíbulas. Escala monumental.

## 6. Actividades, vehículos y movimiento

La experiencia incluirá:

- Explorar Arrakis a pie y reconocer territorios y rutas.
- Atravesar o protegerse de zonas peligrosas.
- Explorar e interactuar con NPC e instalaciones mediante diálogos predeterminados y algunas acciones físicas contextuales, como entregar objetos.
- Caminar y correr; el desplazamiento mediante joystick permitirá correr.
- Trepar y escalar.
- Recolectar especia.
- Explorar asentamientos y zonas naturales.
- Pilotar ornithópteros.
- Montar gusanos de arena cuando corresponda a la facción.

Los ornithópteros y los gusanos de arena podrán utilizarse cuando la facción tenga acceso a ellos. Los ornithópteros no requerirán desbloqueos mediante misiones específicas cuando estén disponibles para esa facción. No habrá otros vehículos terrestres definidos.

## 7. Armas y equipamiento

El equipamiento se podrá cambiar libremente desde la base de la facción.

Las armas previstas incluyen:

- Cuchillos crys.
- Espadas.
- Armas de proyectiles.
- Armamento Harkonnen.

La disponibilidad y presentación del equipamiento respetarán la facción elegida y el contexto de la campaña.

## 8. Interacción física en VR e inventario

La interacción se realizará mediante los mandos de Meta Quest. Los objetos se podrán:

- Recoger y agarrar.
- Soltar.
- Lanzar.
- Manipular físicamente.

El inventario utilizará una mochila o un dispositivo situado en la muñeca. Desde ahí se podrán seleccionar armas, herramientas y objetos para hacerlos aparecer en las manos del jugador.

También se manipularán físicamente los controles de los vehículos, los mecanismos, las puertas y los objetos que formen parte de las actividades.

## 9. Guardado

Habrá un único sistema de guardado dentro del propio juego, sin varios espacios independientes para crear partidas separadas por facción.

- **Guardado automático:** al completar objetivos y misiones.
- **Guardado manual:** desde la base de la facción.

El sistema conservará el progreso de la partida en curso.

## 10. Audio e idioma

- Audio espacial.
- Música ambiental diferente según la zona.
- Idioma del juego: español.

No se prevé acceso al micrófono ni uso de voz del jugador.

## 11. Posición y comodidad en VR

El juego detectará automáticamente si el usuario está sentado o de pie y ajustará la experiencia a esa posición. La altura se adaptará a los ajustes del visor.

No se ha previsto un menú adicional de opciones de comodidad o accesibilidad para movimiento, altura o mareo.

## Plataforma objetivo

- **Solo Meta Quest 3** (decisión del 12-12-2026). Quest 2 y Quest 3S quedan fuera; el presupuesto de rendimiento se calcula para Quest 3.

Será una experiencia VR nativa, no un modo tradicional de pantalla plana.

## Tecnología prevista

- Unity 6 LTS.
- Universal Render Pipeline (URP), configurado para Quest.
- OpenXR.

### Abrir el prototipo

La carpeta `Dune/` es el proyecto Unity; el código está en `Dune/Assets/DuneVR/`.

1. Abre `Dune/` con Unity Hub.
2. Window › TextMeshPro › Import TMP Essential Resources.
3. Dune VR › Configurar URP para Quest.
4. Dune VR › Construir prototipo.

OpenXR (perfil Meta Quest, foveated rendering) se activa a mano en Project Settings › XR Plug-in Management.

La implementación concreta de físicas, rendimiento, comportamientos y rutinas programadas de NPC, interacción, guardado y compatibilidad deberá probarse en los dispositivos objetivo. Los diálogos y reacciones serán predeterminados; no habrá conversaciones generadas por IA ni integración de IA generativa en el videojuego.

## Estado del proyecto

Este documento describe el **diseño acordado** de DUNE VR. No significa que los escenarios, personajes, campañas, sistemas de supervivencia, vehículos o interacciones estén implementados.

Queda pendiente diseñar en detalle los objetivos y acontecimientos de las campañas, además de desarrollar y probar los sistemas descritos. Las características se marcarán como completadas únicamente después de su implementación y verificación en los visores.

## Consideraciones sobre propiedad intelectual

*Dune*, sus personajes, nombres, diseños, escenarios y otros elementos protegidos pertenecen a sus respectivos titulares. La distribución pública de un juego que utilice propiedad intelectual protegida requiere las autorizaciones y licencias correspondientes. Las voces originales no eliminan la necesidad de obtener permisos sobre los elementos protegidos que se utilicen.

## Instalación

Consulta **[Releases](../../../releases)** para comprobar si existe una versión instalable. No se afirma que haya un APK publicado mientras no exista una Release verificable.
