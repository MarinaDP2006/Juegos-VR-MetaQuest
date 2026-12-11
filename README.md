# Juegos VR · Meta Quest

Repositorio de cuatro proyectos de realidad virtual inspirados en universos cinematográficos y de animación. Los diseños están documentados para Meta Quest; la documentación de diseño no implica que los juegos estén implementados o compilados.

## Proyectos

| Juego | Universo | Plataforma objetivo | Estado documentado |
|---|---|---|---|
| [Marvel Experience](Marvel/README.md) | Marvel Cinematic Universe | Meta Quest 2, 3 y 3S | Diseño documentado |
| [Dune Experience](Dune/README.md) | Películas *Dune* de Denis Villeneuve | Meta Quest 2, 3 y 3S | Diseño documentado |
| [Arcane Experience](Arcane/README.md) | Serie *Arcane* | Meta Quest 2, 3 y 3S | Diseño documentado |
| [HTTYD Experience](HTTYD/README.md) | Películas animadas *Cómo entrenar a tu dragón* | Meta Quest 2, 3 y 3S | Diseño documentado |

Cada README individual recoge el concepto, los sistemas acordados, las decisiones pendientes y la tecnología prevista para ese juego.

## Estructura del repositorio

    Juegos-VR-MetaQuest/
    ├── README.md
    ├── KitComun/
    │   └── README.md
    ├── Marvel/
    │   ├── README.md
    │   └── assets/icon.webp
    ├── Dune/
    │   ├── README.md
    │   └── assets/icon.webp
    ├── Arcane/
    │   ├── README.md
    │   └── assets/icon.webp
    └── HTTYD/
        ├── README.md
        └── assets/icon.webp

La estructura puede ampliarse a medida que se incorporen proyectos Unity, recursos, documentación técnica y compilaciones. Los iconos identifican cada proyecto; su presencia no significa que exista una versión jugable.

## Criterios comunes de alcance

- **Campañas:** cuando el juego se organiza en campañas, el objetivo general es de 10 a 15 misiones por campaña.
- **NPC:** menos de 30 personajes no jugadores en total por juego. Las criaturas no se cuentan automáticamente como NPC.
- **Plataforma:** Meta Quest 2, Meta Quest 3 y Meta Quest 3S.
- **Realidad virtual:** experiencias diseñadas como juegos VR nativos, no como adaptaciones de pantalla plana.
- **Estado:** los documentos distinguen entre diseño acordado, trabajo pendiente e implementación comprobada.

Las reglas comunes son límites de planificación, no prueba de que los sistemas estén construidos.

## Tecnologías previstas

Los proyectos utilizan como base prevista Unity 6 LTS, C#, OpenXR y XR Interaction Toolkit. La configuración y los sistemas concretos pueden variar según las necesidades de cada juego. Consulta el README individual antes de asumir que una función, paquete o ajuste es compartido.

## Kit común

La carpeta [KitComun](KitComun/README.md) documenta posibles componentes reutilizables. Solo se incorporarán como sistemas comunes aquellos que sean compatibles con los cuatro diseños. No se presupone que estén implementados ni que todos los juegos necesiten las mismas opciones.

## Compilaciones

Cuando exista una versión instalable, se podrá publicar en [Releases](../../releases). La documentación de diseño no garantiza que haya APK disponibles.

## Recursos de desarrollo

El repositorio puede incluir guías, prompts, skills y documentación de apoyo. Su presencia sirve como material de referencia para el desarrollo y no acredita que una característica esté implementada.

## Propiedad intelectual

Marvel, *Dune*, *Arcane* y *Cómo entrenar a tu dragón*, junto con sus personajes, mundos, criaturas y elementos reconocibles, pertenecen a sus respectivos titulares. Estos proyectos son iniciativas de referencia no oficiales. Cualquier distribución pública o comercial requiere revisar los derechos, licencias y permisos aplicables.
