# Arcane Experience

Experiencia de realidad virtual para Meta Quest ambientada en el universo de la serie *Arcane*, que reúne elementos de sus dos temporadas y recrea zonas delimitadas de Piltover y Zaun.

Este README distingue el **diseño acordado** del estado real de implementación. Las cantidades y características descritas son objetivos de diseño, no funciones que deban darse por terminadas sin pruebas en el visor.

## Concepto general

El jugador crea un personaje humano propio, elige una ciudad y vive una campaña diseñada para esa elección. Piltover y Zaun tendrán identidades visuales, sociales y tecnológicas distintas, con zonas explorables limitadas y seleccionadas en lugar de recrear las ciudades completas.

Las campañas serán independientes: cada una tendrá sus propios acontecimientos, misiones, objetivos, personajes y desenlace. La ambientación combinará elementos de las dos temporadas de *Arcane*, manteniendo la coherencia con el universo de la serie.

## 1. Ciudades y ambientación

### Piltover
Recreación de zonas seleccionadas de la ciudad alta, con su arquitectura, calles, interiores y espacios representativos. Su ambientación reflejará su carácter avanzado, acomodado e industrial, así como la tecnología hextech.

### Zaun
Recreación de zonas seleccionadas de la ciudad subterránea, con sus calles, pasajes, interiores y espacios representativos. Su ambientación reflejará su identidad industrial, sus condiciones de vida y la tecnología quimtech.

No se pretende construir una ciudad abierta completa. La selección de zonas se limitará a los espacios necesarios para las campañas, la exploración y las misiones. Los interiores explorables se limitarán a algunos espacios importantes para las misiones, no a todos los edificios de las ciudades.

## 2. Personaje del jugador

Antes de comenzar, el jugador podrá crear un **personaje humano personalizable**. Después elegirá:

1. **Ciudad:** Piltover o Zaun.
2. **Ocupación:** una de las seis profesiones disponibles.

La ciudad elegida determina la campaña que se jugará. Las ocupaciones definen el perfil práctico del personaje dentro de esa ciudad; no constituyen campañas adicionales ni bloquean las acciones generales del jugador.

### Ocupaciones de Piltover
- **Agente de los Ejecutores:** tendrá ventajas prácticas en actividades propias de la investigación y el trabajo policial.
- **Inventor hextech:** tendrá ventajas al manipular máquinas y mecanismos tecnológicos.
- **Investigador:** tendrá ventajas al examinar lugares, objetos y pistas.

### Ocupaciones de Zaun
- **Habitante de los Suburbios:** tendrá ventajas prácticas al orientarse y desenvolverse por las calles y zonas de Zaun.
- **Técnico quimtech:** tendrá ventajas al manipular maquinaria y dispositivos quimtech.
- **Miembro de los Firelights:** tendrá ventajas prácticas relacionadas con la movilidad y el equipamiento de su grupo.

Las ventajas serán prácticas y no consistirán en estadísticas que suben de nivel. No habrá progresión de habilidades ni acciones generales exclusivas de una ocupación.

## 3. Campañas y misiones

Habrá dos campañas principales:

- **Campaña de Piltover.**
- **Campaña de Zaun.**

Cada campaña tendrá entre **10 y 15 misiones**, con objetivos propios y un final diferente. Las misiones serán predeterminadas. La ciudad elegida determinará la campaña disponible y la experiencia del jugador.

Las campañas serán independientes: no compartirán acontecimientos como una misma secuencia jugable ni las acciones de una campaña modificarán la otra. Cada una tendrá sus propios acontecimientos y desenlace.

La exploración será limitada a las zonas diseñadas para cada ciudad y campaña. El combate aparecerá cuando corresponda a las misiones o a las situaciones previstas; no será obligatorio convertir toda la exploración en combate.

Los argumentos, la secuencia y los objetivos concretos de cada misión se definirán en el diseño detallado. No se consideran cerrados hasta que se documenten expresamente.

## 4. Personajes conocidos y NPC

Se incluirán personajes relevantes de las dos temporadas, entre ellos:

- Jinx.
- Vi.
- Caitlyn.
- Ekko.
- Viktor.
- Jayce.
- Mel.
- Heimerdinger.
- Sevika.
- Vander.
- Singed.

La selección y presencia de cada personaje se ajustará a la ciudad, la campaña y los acontecimientos representados.

El juego tendrá **menos de 30 NPC en total**, contando tanto a los personajes conocidos como a los habitantes secundarios. No se superará ese límite añadiendo multitudes de personajes individuales.

Los personajes tendrán rutinas autónomas sencillas, como caminar, trabajar, entrenar y conversar entre ellos. Los diálogos serán predeterminados; no habrá conversaciones generadas libremente. Las interacciones y respuestas estarán preparadas para las situaciones previstas en el juego.

Los personajes tendrán apariencia humana, con diseños inspirados en la serie y adaptados a las posibilidades de producción del proyecto. Las voces serán originales y no imitarán directamente las voces de los actores.

## 5. Jugabilidad

Las actividades confirmadas son:

- Explorar las zonas habilitadas de Piltover y Zaun.
- Completar misiones predeterminadas.
- Interactuar con los personajes mediante diálogos e interacciones físicas previstas.
- Utilizar máquinas y tecnología del entorno.
- Participar en combates cuando la situación o misión lo requiera.
- Utilizar armas de fuego, armas cuerpo a cuerpo y armas o dispositivos tecnológicos.

El combate no será el centro constante de la experiencia. Se utilizará cuando corresponda a la misión o situación diseñada.

El jugador solo podrá utilizar la tecnología propia de la ciudad de su campaña: tecnología hextech en Piltover y quimtech en Zaun. No se contempla que pueda utilizar libremente la tecnología de la otra ciudad.

Las ocupaciones ofrecerán ventajas prácticas en actividades relacionadas con su especialidad, pero no impedirán que el jugador realice las acciones generales del juego. No habrá progresión de estadísticas ni desbloqueos de equipamiento: las armas y el equipamiento previstos estarán disponibles desde el principio.

## 6. Interacción en realidad virtual

La experiencia se controlará **exclusivamente mediante los mandos de Meta Quest**. No se implementará seguimiento de manos.

El avatar tendrá manos virtuales controladas mediante los mandos para realizar las interacciones físicas previstas, como:

- Agarrar, soltar y manipular objetos interactivos.
- Tocar y señalar.
- Abrir y cerrar puertas.
- Interactuar con máquinas y dispositivos.
- Sujetar y utilizar armas.
- Realizar interacciones físicas diseñadas para los personajes, como entregar objetos.

Las interacciones se implementarán según las necesidades de cada objeto, mecanismo o situación. No se presupone que todos los elementos del escenario sean manipulables.

## 7. Equipamiento y progresión

Las armas y el equipamiento previstos estarán disponibles desde el principio. No habrá desbloqueo progresivo de armas, ropa, herramientas o habilidades.

El catálogo incluirá armas de fuego, armas cuerpo a cuerpo y armas o dispositivos tecnológicos. Su selección y uso concreto en cada campaña se definirán durante el diseño detallado, respetando la tecnología disponible en cada ciudad.

## 8. Dirección audiovisual

La dirección visual buscará una recreación **realista y cinematográfica**, conservando la identidad artística, arquitectónica y ambiental de *Arcane*.

Cada ciudad tendrá iluminación, sonido y ambiente propios. Se utilizarán voces originales creadas para el juego, música ambiental y efectos sonoros diferenciados para Piltover y Zaun.

## 9. Guardado

El juego tendrá **una única partida guardada**. El jugador podrá guardar manualmente desde el apartado **Ajustes**. No se contemplan varias ranuras de guardado.

## Plataforma objetivo

- Meta Quest 2.
- Meta Quest 3.
- Meta Quest 3S.

El objetivo es una experiencia VR nativa, no una adaptación de pantalla plana.

## Tecnología prevista

- Unity 6 LTS.
- C#.
- OpenXR.
- XR Interaction Toolkit.

La configuración concreta de físicas, animaciones, rendimiento e interacción se determinará durante la implementación y las pruebas en los visores.

## Estado del diseño y del desarrollo

El diseño general recogido en este documento refleja las decisiones acordadas. Quedan por concretar los espacios exactos de cada ciudad, el reparto definitivo de NPC por campaña, el catálogo detallado de armas y el contenido individual de las misiones.

La existencia de una característica en este README **no significa que ya esté implementada**. El estado de cada sistema deberá verificarse en el proyecto y probarse en los dispositivos objetivo antes de marcarlo como terminado.

## Propiedad intelectual

*Arcane* y sus personajes, lugares y elementos reconocibles pertenecen a sus respectivos titulares. Una distribución pública o comercial que utilice esos elementos puede requerir las licencias y autorizaciones correspondientes. Las voces y recursos originales del proyecto no deberán imitar directamente a los actores.

## Instalación (si hay una versión publicada)

1. Consulta [Releases](../../../releases) para comprobar si existe una versión instalable.
2. Si hay un APK publicado, sigue las instrucciones de instalación indicadas para esa versión y dispositivo.

## Desarrollo

- **[GUIA.md](GUIA.md):** guía de creación y configuración del proyecto.
- **[PROMPTS.md](PROMPTS.md):** prompts de apoyo para ampliar el proyecto.

Estructura de referencia:

```text
Arcane/
├── assets/
│   └── icon.webp
├── ArcaneVR/
│   ├── Editor/ConstructorArcaneVR.cs
│   └── Scripts/
├── GUIA.md
├── PROMPTS.md
└── README.md
```
