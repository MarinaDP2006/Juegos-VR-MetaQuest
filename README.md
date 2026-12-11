# Juegos VR · Meta Quest

Juegos de realidad virtual de mis fandoms favoritos, creados con Unity y VS Code para jugar con mis amigos en las Meta Quest.

| Juego | Fandom | Plataforma | Estado |
|---|---|---|---|
| [Arcane](Arcane/) | Arcane (League of Legends) | Meta Quest (VR) | En desarrollo |
| [Marvel](Marvel/) | Marvel (MCU) | Meta Quest (VR) | Sin empezar |
| [Star Trek](StarTrek/) | Star Trek | Meta Quest (VR) | Sin empezar |
| [HTTYD](HTTYD/) | Cómo entrenar a tu dragón | Meta Quest (VR) | Sin empezar |
| [Dune](Dune/) | Dune (películas) | Meta Quest (VR) | Sin empezar |

## Cómo está organizado

```text
Juegos-VR-MetaQuest/
├── README.md        Este índice
├── KitComun/        Lo que comparten todos los juegos: menú de ajustes y guía del primer arranque
├── Arcane/
│   ├── README.md    Qué es, cómo instalarlo, controles y ajustes
│   ├── GUIA.md      Guía completa: crear el proyecto, construirlo y compartirlo
│   └── ...          Scripts y proyecto de Unity
├── Marvel/
├── StarTrek/
├── HTTYD/
└── Dune/
```

Cada carpeta de juego tiene la misma estructura, así que todos se instalan y se juegan igual.

## Descargar y jugar

Los juegos ya compilados (`.apk` para Meta Quest) se publican en **[Releases](../../releases)**, no dentro del repositorio, porque pesan demasiado para Git.

1. Entra en **Releases** y abre la versión más reciente.
2. Descarga el archivo de tu plataforma.
3. Sigue los pasos de **Instalar** del README de ese juego.

## Todos los juegos tienen

- **Todo en español:** textos, menús, guías y voces.
- **Personajes robot:** cada personaje del fandom es un robot con su ropa, su personalidad y su forma de moverse.
- **Paredes de verdad:** las gafas detectan las paredes de tu habitación y el juego coloca sus paredes encima, así que puedes apoyarte sin miedo. Además, las paredes del juego no se atraviesan.
- **Coger y mover objetos** con las manos o con los mandos.
- **Detecta si andas de verdad o con el stick:** si caminas por la habitación, el juego te sigue; si usas el stick, puede activar el modo anti-mareo.
- **Controles y movimientos propios:** cada juego se juega distinto (volar en dragón, pilotar una nave, poderes...).

- **Guía del primer arranque:** la primera vez que abres el juego te enseña los controles, el objetivo y los ajustes. Puedes volver a verla desde el menú.
- **Ajustes de comodidad:**
  - volumen de música y efectos;
  - idioma;
  - calidad gráfica;
  - en VR, además: giro suave o por saltos, altura y modo anti-mareo.

## Skills para las IA

El repo trae 31 skills de desarrollo de videojuegos de [awesome-gamedev-agent-skills](https://github.com/gamedev-skills/awesome-gamedev-agent-skills) (licencia Apache 2.0). Son manuales que las IA leen solas cuando les pides algo de juegos, y un **router** elige cuáles tocan.

| Carpeta | La usan |
|---|---|
| `.claude/skills/` | Claude Code y GitHub Copilot (VS Code) |
| `.agents/skills/` | Codex (ChatGPT) |

Qué hay:
- **Router:** detecta que el proyecto es de Unity y elige las skills.
- **Unity:** C#, físicas, animación, Input System, NavMesh, ScriptableObjects, compilación y tamaño del `.apk`.
- **Disciplinas:**
  - sensación de juego (*game feel*), diseño de niveles, IA de enemigos y aliados;
  - diálogos, cámara, controles, físicas, audio, interfaz y guardado;
  - generación procedural, shaders, rendimiento y creación de assets.
- **Géneros:** shooter, RPG, puzles y supervivencia.
- **Flujo de trabajo:** prototipo rápido y documentación del juego.

No hace falta llamarlas: pide lo que quieras («haz que el robot de Jinx camine con su estilo») y la IA carga la skill adecuada. **Son generales de videojuegos, no de VR**: para las paredes reales, las manos y el anti-mareo está el `KitComun`.

## Herramientas

- **Unity 6 LTS** con Android Build Support (para Meta Quest)
- **VS Code** con GitHub Copilot
- **Claude** y **ChatGPT** para el código, las guías, las ideas y el lore

## Crear un juego nuevo

1. Copia la carpeta de un juego que no hayas empezado (por ejemplo `Marvel/`) y cámbiale el nombre.
2. Rellena su `README.md` siguiendo la plantilla que ya trae.
3. Crea el proyecto de Unity dentro y añade el `KitComun`.
4. Añade una fila a la tabla de arriba.

---

Proyecto personal y sin ánimo de lucro, hecho por fans. Los personajes y universos pertenecen a sus dueños.
