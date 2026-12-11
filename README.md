# Juegos VR · Meta Quest
Repositorio de diseño y desarrollo de cuatro experiencias de realidad virtual nativas para Meta Quest, basadas en universos existentes. Este repositorio es, sobre todo, **documentación de diseño**. No son cuatro juegos terminados ni jugables. Cada carpeta recoge el concepto, los sistemas acordados, las decisiones pendientes y la tecnología prevista para ese juego.

## Proyectos

| Juego | Universo | Plataforma objetivo | Estado en `main` |
| --- | --- | --- | --- |
| Marvel Experience | Marvel Cinematic Universe | Meta Quest 2, 3 y 3S | Diseño documentado |
| Dune Experience | Películas *Dune* de Denis Villeneuve | Meta Quest 2, 3 y 3S | Diseño documentado |
| Arcane Experience | Serie *Arcane* | Meta Quest 2, 3 y 3S | Diseño documentado |
| HTTYD Experience | Películas animadas *Cómo entrenar a tu dragón* | Meta Quest 2, 3 y 3S | Diseño documentado |

Cada README individual recoge el concepto, los sistemas acordados, las decisiones pendientes y la tecnología prevista para ese juego.

## Qué hay y qué no hay
**Sí hay, en `main`:**

- Diseño documentado de los cuatro juegos.
- Bibliotecas de referencias visuales en los cuatro juegos: `REFERENCIAS_VISUALES.md`.
- Iconos de cada proyecto en `assets/icon.webp`.
- Código de prototipo en Arcane (`Arcane/ArcaneVR/`) y en Dune (`Dune/Assets/DuneVR/`, proyecto Unity con URP).
- 31 skills de desarrollo de juegos en `.agents/skills/` y una copia idéntica en `.claude/skills/`.

**No hay, en `main`:**
- No hay versiones jugables de los cuatro juegos.
- No hay APK publicados.
- No hay código Unity en Marvel ni HTTYD.
- No hay `GUIA.md` ni `PROMPTS.md` en Marvel, Dune ni HTTYD. Solo existen en Arcane.

## Estructura del repositorio
Árbol verificado en `main` el 11 de diciembre de 2026:

```
Juegos-VR-MetaQuest/
├── .gitignore
├── README.md
├── .agents/
│   └── skills/            # 31 skills de desarrollo de juegos
├── .claude/
│   └── skills/            # Copia idéntica de .agents/skills/
├── KitComun/
│   └── README.md
├── Marvel/
│   ├── README.md
│   ├── REFERENCIAS_VISUALES.md
│   └── assets/icon.webp
├── Dune/
│   ├── README.md
│   ├── REFERENCIAS_VISUALES.md
│   └── assets/icon.webp
├── Arcane/
│   ├── README.md
│   ├── GUIA.md
│   ├── PROMPTS.md
│   ├── REFERENCIAS_VISUALES.md
│   ├── assets/icon.webp
│   └── ArcaneVR/
│       ├── Editor/ConstructorArcaneVR.cs
│       └── Scripts/
│           ├── AmbienteZona.cs
│           ├── Ascensor.cs
│           ├── Flotar.cs
│           ├── Girar.cs
│           └── Parpadeo.cs
└── HTTYD/
    ├── README.md
    ├── REFERENCIAS_VISUALES.md
    └── assets/icon.webp
```

La estructura puede ampliarse a medida que se incorporen proyectos Unity, recursos, documentación técnica y compilaciones.

### Sobre `.agents/skills/` y `.claude/skills/`
Las dos carpetas contienen los mismos 31 skills, con los mismos archivos `SKILL.md`, `references/`, `agents/` y `scripts/` en cada skill, además de `LICENSE-gamedev-skills` y `NOTICE-gamedev-skills`. Son copias idénticas. Si se actualiza un skill, hay que actualizarlo en las dos carpetas o documentar cuál es la copia de referencia, para que no se desincronicen.

## Criterios comunes de alcance
- **Campañas:** cuando el juego se organiza en campañas, el objetivo general es de 10 a 15 misiones por campaña.
- **NPC:** menos de 30 personajes no jugadores en total por juego. Las criaturas no se cuentan automáticamente como NPC.
- **Plataforma:** Meta Quest 2, Meta Quest 3 y Meta Quest 3S.
- **Realidad virtual:** experiencias diseñadas como juegos VR nativos, no como adaptaciones de pantalla plana.
- **Estado:** los documentos distinguen entre diseño acordado, trabajo pendiente e implementación comprobada.

Las reglas comunes son límites de planificación, no prueba de que los sistemas estén construidos.

## Tecnologías previstas
Los proyectos utilizan como base prevista Unity 6 LTS, C#, OpenXR y XR Interaction Toolkit. La configuración y los sistemas concretos pueden variar según las necesidades de cada juego. Consulta el README individual antes de asumir que una función, paquete o ajuste es compartido. La interacción prevista se basa en los mandos de Meta Quest y manos virtuales. No se presupone hand tracking ni micrófono como funciones comunes.

## Estilo de interacción y visualización

Referencia principal para interactuar en VR: **First Hand, de Meta**.

- Es inspiración de interacción, física y visión, no una copia de su funcionamiento.
- Andar, tocar, coger objetos con las manos e interactuar con robots como los de First Hand.
- No se busca aspecto de personas reales ni estilo Roblox barato.
- Estilo visual: Arcane y Marvel, animación estilo Arcane (Marvel también estilo Marvel Rivals); Dune y HTTYD, visualización como First Hand.
- Personajes: en **Dune y HTTYD todos los personajes son robots**, el jugador incluido, vestidos de forma característica como su personaje. En Arcane y Marvel no son robots.
- Los cuatro juegos comparten esa forma de interactuar y de verse en VR, como el tutorial First Hand, pero son juegos, no un tutorial.

## Kit común
La carpeta `KitComun/` documenta posibles componentes reutilizables. Solo se incorporarán como sistemas comunes aquellos que sean compatibles con los cuatro diseños. No se presupone que estén implementados ni que todos los juegos necesiten las mismas opciones. `KitComun/` es un paquete local de Unity que cada juego enlaza desde su `Packages/manifest.json` (`"com.marinadp.kitcomun": "file:../../KitComun"`), sin copiarlo dentro del juego. Dune ya lo enlaza; su código está sin probar en visor.

## Compilaciones
Cuando exista una versión instalable, se podrá publicar en Releases. La documentación de diseño no garantiza que haya APK disponibles. Consulta Releases para comprobar si existe una versión instalable. No se afirma que haya un APK publicado mientras no exista una Release verificable.
