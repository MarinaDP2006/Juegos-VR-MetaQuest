# Juegos VR · Meta Quest
Repositorio de diseño y desarrollo de cuatro experiencias de realidad virtual nativas para Meta Quest, basadas en universos existentes. Este repositorio es, sobre todo, **documentación de diseño**. No son cuatro juegos terminados ni jugables. Cada carpeta recoge el concepto, los sistemas acordados, las decisiones pendientes y la tecnología prevista para ese juego.

## Proyectos

| Juego | Universo | Plataforma objetivo | Estado en `main` |
| --- | --- | --- | --- |
| Marvel Experience | Marvel Cinematic Universe | Roblox Studio VR (Meta Quest) | Diseño documentado |
| Dune Experience | Películas *Dune* de Denis Villeneuve | Meta Quest 2, 3 y 3S | Diseño documentado |
| HTTYD Experience | Películas animadas *Cómo entrenar a tu dragón* | Meta Quest 2, 3 y 3S | Diseño documentado |

Cada README individual recoge el concepto, los sistemas acordados, las decisiones pendientes y la tecnología prevista para ese juego.

**Plataforma de Marvel (decisión del 11-12-2026):** Marvel Experience se desarrolla en **Roblox Studio con VR**, no en Unity para Meta Quest. Motivo: Nina no puede instalar en su Meta Quest. Dune y HTTYD siguen en Unity para Meta Quest. Marvel no usa el KitComun de Unity.

## Qué hay y qué no hay
**Sí hay, en `main`:**

- Diseño documentado de los cuatro juegos.
- Bibliotecas de referencias visuales en los cuatro juegos: `REFERENCIAS_VISUALES.md`.
- Iconos de cada proyecto en `assets/icon.webp`.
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
- **Dune y HTTYD (Meta Quest nativo):** Unity 6 LTS, C#, OpenXR y XR Interaction Toolkit, compilados como `.apk`.
- **Marvel (Roblox VR):** Roblox Studio, Luau y API VR de Roblox (`VRService`), jugable desde la app oficial de Roblox en Meta Quest 2, 3 y 3S sin instalar `.apk`.

La configuración y los sistemas concretos pueden variar según las necesidades de cada juego. Consulta el README individual antes de asumir que una función, paquete o ajuste es compartido. La interacción prevista se basa en los mandos de Meta Quest y manos virtuales. No se presupone hand tracking ni micrófono como funciones comunes.

## Estilo de interacción y visualización

Referencia principal para interactuar en VR: **First Hand, de Meta**.

- Es inspiración de interacción, física y visión, no una copia de su funcionamiento.
- Andar, tocar, coger objetos con las manos e interactuar con robots como los de First Hand.
- No se busca aspecto de personas reales ni estilo Roblox barato.
- Estilo visual: Arcane y Marvel, animación estilo Arcane (Marvel también estilo Marvel Rivals); Dune y HTTYD, visualización como First Hand.
- Personajes: en **Dune y HTTYD todos los personajes son robots**, el jugador incluido, vestidos de forma característica como su personaje. En Arcane y Marvel no son robots.
- Los cuatro juegos comparten esa forma de interactuar y de verse en VR, como el tutorial First Hand, pero son juegos, no un tutorial.

## Kit común
La carpeta `KitComun/` documenta y reúne componentes reutilizables de Unity/C# para **Dune** y **HTTYD** (`"com.marinadp.kitcomun": "file:../../KitComun"` en `Packages/manifest.json`). **Marvel** se desarrolla en Roblox Studio VR (Luau), por lo que no usa `KitComun`, aunque comparte la filosofía de interacción con mandos de Quest y manos en primera persona. Dune ya enlaza `KitComun`; su código está sin probar en visor.

## Compilaciones
- **Dune y HTTYD:** cuando exista una versión instalable (`.apk`), se podrá publicar en Releases. Consulta Releases para comprobar si existe una versión instalable; no se afirma que haya un APK publicado mientras no exista una Release verificable.
- **Marvel:** se publica como experiencia para **Roblox VR** desde Roblox Studio, sin archivo `.apk`. Consulta [`Marvel/ROBLOX_VR.md`](Marvel/ROBLOX_VR.md).
