# Arcane VR

Experiencia de realidad virtual para Meta Quest ambientada en el universo de *Arcane*, con dos ciudades explorables, personajes robóticos interactivos y un protagonista personalizable.

> **Estado del diseño:** este documento recoge las decisiones de concepto acordadas hasta el 11 de diciembre de 2026. No significa que todas estas funciones estén implementadas todavía en el prototipo.

## Concepto acordado

El objetivo es recrear **Piltover y Zaun** como entornos que el usuario pueda explorar e investigar en realidad virtual. Las ciudades tendrán identidad visual, cultural y tecnológica propia.

### 1. Recreación de Piltover y Zaun

La dirección visual parte de referencias 2D: fotografías, vídeos y otros materiales visuales de las ciudades. Esas referencias servirán para estudiar y recrear sus espacios, arquitectura, objetos y ambientación dentro de una experiencia VR.

La recreación contemplará, según corresponda a cada ciudad:

- Arquitectura, calles, edificios, interiores y establecimientos.
- Objetos cotidianos, decoración y elementos propios de sus habitantes.
- Robots y otros personajes que viven en las ciudades.
- Cultura, vestimenta y costumbres.
- Tecnología, maquinaria y dispositivos.
- Transportes.
- Armas y herramientas.
- Iluminación, sonidos y ambiente característicos.

**Piltover y Zaun deberán sentirse como lugares distintos**, no como una misma ciudad con cambios superficiales de color o iluminación.

### 2. Personaje del jugador

Antes de entrar al mundo, el usuario podrá crear su propio **personaje robot** mediante un creador de personajes.

Al terminar la creación tendrá que decidir:

1. **Ciudad de pertenencia:** Piltover o Zaun.
2. **Ocupación o dedicación:** la actividad que desempeñará dentro de esa ciudad.

Estas elecciones influirán en la experiencia disponible: campaña, actividades, acceso a armas o herramientas e interacciones con los personajes de la ciudad elegida. Los detalles de las ocupaciones y sus consecuencias todavía están por definir.

### 3. Campañas e interacciones según la ciudad

Piltover y Zaun tendrán campañas diferenciadas. La ciudad elegida y la ocupación del personaje condicionarán la experiencia del jugador.

La elección también determinará qué personajes de esa ciudad podrá encontrar y con cuáles podrá interactuar, así como los recursos y equipamiento que tendrá disponibles.

No se han definido todavía los argumentos, misiones, objetivos ni el desarrollo concreto de cada campaña.

### 4. Personajes robóticos interactivos

Los personajes principales aparecerán recreados en versiones robóticas y podrán interactuar con el jugador.

Cada uno deberá conservar una identidad reconocible mediante:

- Personalidad y forma de comportarse diferenciadas.
- Vestimenta y apariencia inspiradas en el personaje correspondiente.
- Voz original creada para el juego, con una caracterización propia que evoque su personalidad sin copiar ni imitar directamente la voz de los actores.
- Respuestas y animaciones acordes con su personalidad.

No serán únicamente modelos de fondo: el usuario podrá acercarse e interactuar con ellos.

### 5. Interacción física con manos

La interacción será una parte central de la experiencia. El jugador controlará las manos robóticas de su avatar mediante seguimiento de manos y/o los controles compatibles de Meta Quest.

Se busca que pueda:

- Abrir y cerrar las manos, señalar, tocar, agarrar y soltar.
- Coger, mover, examinar y dejar objetos.
- Abrir y cerrar puertas.
- Manipular herramientas, mecanismos, máquinas y dispositivos.
- Recoger, equipar y utilizar armas cuando su personaje y actividad lo permitan.
- Tocar e interactuar físicamente con los personajes mediante gestos y acciones diseñadas para ello.

Los objetos, puertas, armas y personajes deberán ofrecer respuestas físicas y animaciones coherentes. Las interacciones concretas dependerán de cada elemento del entorno.

### 6. Referencias de estilo e interacción

Se han señalado estas referencias para orientar el diseño de la experiencia:

- **Fist Hand:** referencia para las manos y la interacción física.
- **Rampage Agents:** referencia para el estilo de interacción y combate en VR.
- **VRChat:** referencia para avatares, gestos y comunicación/interacción con otros personajes.

Son referencias de estilo y experiencia de uso; no implican copiar sus recursos, diseños ni sistemas.

## Plataforma objetivo

- Meta Quest 2.
- Meta Quest 3.
- Meta Quest 3S.

La intención es desarrollar una aplicación nativa de realidad virtual, no una experiencia de navegador.

## Tecnología prevista

El repositorio plantea trabajar con:

- Unity 6 LTS.
- C#.
- OpenXR.
- XR Interaction Toolkit.

La selección y configuración final de los sistemas de seguimiento de manos, físicas, animaciones e interacción se concretará durante el desarrollo.

## Estado del repositorio

El código y los documentos técnicos existentes constituyen una base/prototipo inicial. El concepto descrito arriba recoge el diseño acordado, pero **no debe interpretarse como una lista de funciones ya terminadas o verificadas en el juego**.

Antes de considerar una función completada habrá que implementarla, probarla en las gafas y documentar su estado.

## Instalación (si hay una versión publicada)

1. Consulta **[Releases](../../../releases)** para comprobar si existe una versión instalable.
2. Si hay un APK publicado, sigue las instrucciones de instalación indicadas para esa versión y dispositivo.

## Desarrollo

- **[GUIA.md](GUIA.md):** guía de creación y configuración del proyecto.
- **[PROMPTS.md](PROMPTS.md):** prompts de apoyo para ampliar el proyecto.

Estructura de referencia actual:

```text
Arcane/
├── ArcaneVR/
│   ├── Editor/ConstructorArcaneVR.cs
│   └── Scripts/
├── GUIA.md
├── PROMPTS.md
└── README.md
```

## Nota sobre propiedad intelectual

*Arcane* y sus personajes, diseños y elementos reconocibles pertenecen a sus respectivos titulares. Las referencias visuales y conceptuales sirven para definir el diseño; la publicación o distribución de una recreación que utilice elementos protegidos requeriría las autorizaciones o licencias correspondientes. Los recursos y voces creados para el proyecto deberán ser originales y no presentarse como grabaciones oficiales ni como imitaciones de los actores.
