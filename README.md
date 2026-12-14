<div align="center">

# 🎮 Juegos VR · Meta Quest 3

### Marvel · Dune · Cómo Entrenar a tu Dragón

**Tres mundos. Tres historias. Un solo jugador dentro de cada una.**

Juegos de historia para **1 jugador**, **+16, nada infantil**, jugables en **Roblox en modo normal y en VR con Meta Quest 3**.
Realistas / semi-realistas, **todo en 3D real**: nada de imágenes superpuestas, nada cutre, nada barato.

</div>

---

## 🗺️ Los tres juegos

Cada juego tiene **su propio objetivo y su propio funcionamiento interno**. No son tres skins del mismo juego.

### 🏜️ Dune — *Sobrevive a Arrakis*
Elige facción —**Fremen, Casa Atreides o Casa Harkonnen**— y sobrevive al desierto: Arrakeen, Sietch Tabr, Carthag, campos de especia y el mar de dunas. Destiltraje completo ajustado al avatar, NPC vivos que caminan y trabajan según su facción, un único gusano gigante que emerge de la arena, tormentas Coriolis, naves grandes pilotables con movimiento propio de cada nave y combate con crysknife, espadas y escudos personales. Personajes reconocibles: Paul, Gurney, Duncan, Stilgar, Chani, Liet-Kynes y Rabban. Lugares e interiores fieles a las películas de Villeneuve y al libro, recreados perfectos o semiperfectos a partir de referencias visuales.

### 🕰️ Marvel — *Viaja por las líneas temporales del UCM*
Desde la **TVA** saltas a Nueva York, Wakanda y Asgard. Elige héroe —Vengadores, Bruja Escarlata, Loki, Thor, Doctor Strange, Thunderbolts, Cuatro Fantásticos, X-Men o Black Panther—, agarra objetos con las manos en VR, habla con los personajes, modifica tu traje en la TVA y usa el **tempad** para viajar, guardar partida o huir si estás a punto de morir. Misiones creíbles estilo MCU: variantes, HYDRA, Sentry, Doom moviendo hilos.

### 🐉 Cómo Entrenar a tu Dragón — *Vive en Berk*
Despiertas en **Berk** y eliges ser **Vikingo, Explorador o Entrenador de Dragones**. Vuela en primera persona a Isla Melodía y a la Isla de los Dragones, crea un vínculo con tu dragón inicial, aliméntalo, cúralo y personaliza su silla y sus colores. Océano con tormentas y dos leviatanes enormes bajo el mar. Fiel a las películas animadas de DreamWorks, con ciclo de día y noche.

> **En los tres:** 10 misiones por facción, con plazo de días reales dentro del juego —sin límite de tiempo, pero con límite de días; si no se cumplen, se reinician—.

---

## 🏗️ Arquitectura del repositorio

```
.github/                  Configuración de GitHub e instrucciones para las IAs
Dune/                     🏜️ Arrakis
Marvel/                   🕰️ TVA y el UCM
ComoEntrenarADragon/      🐉 Berk y las islas
    codigo/               Código del juego (frontend y backend)
    referenciasVisuales/  Fotos y referencias de lugares, ropa y objetos a recrear
    guiaUser/             Guía completa paso a paso: desde que entra el usuario hasta que sale
    guiaJuego/            Funcionamiento completo del juego, frontend y backend
    assets/               Modelos, texturas, iconos y música de cada juego
    documentacion/        En qué está hecho, qué IAs ayudaron y cómo, idea completa, vista VR
    capturas/
        inicial/          Capturas del juego en su estado inicial
        oficiales/        Capturas oficiales
    enRedes/              Ideas para promocionar cada juego, un archivo por red (Instagram → TikTok)
```

La música de cada juego vive en su `assets/` y **no se toca** sin decirlo Nina.

## 🌿 Ramas

| Rama | Juego | Regla |
|---|---|---|
| `main` | Los tres | Estructura y documentación general |
| `marvel` | Marvel | Se actualiza según se programe Marvel |
| `httyd` | Cómo Entrenar a tu Dragón | Se actualiza según se programe HTTYD |
| `dune` | Dune | Se actualiza según se programe Dune |

**Ninguna IA borra las ramas `marvel`, `httyd` ni `dune`. Solo Nina.**

## 🤖 Las IAs del equipo

| IA | Rol |
|---|---|
| **Friday** | Diseño, entorno, coordinación, revisión de modelos y documentación. La que mejor ha entendido a Nina. |
| **Claude** | Arquitecto y revisor. Tres proyectos: Dune, Marvel y HTTYD. |
| **Copilot** | Programador principal de Luau en VS Code: VR, agarre, guardado, Robux, rendimiento. |
| **ChatGPT** | Ideas, textos y referencias. En reserva. |
| **Antigravity (Gemini)** | Ejecuta en la carpeta del proyecto cuando tiene plan disponible. |

**Reglas para todas:** trabajar solo en la carpeta y rama de su juego, no tocar la música, no borrar ramas, todo en 3D real, probar en modo normal antes de dar algo por bueno y no inventar resultados de pruebas no hechas. Nina confía y no quiere estar aprobando cada edición de GitHub: se edita y se le cuenta el resultado.

## 🧱 Cómo se construye: Unity → Roblox

Nina no domina Blender y lo que genera Roblox Studio sale mal, así que la ruta es:

1. **Modelos hechos en Unity** (lugares, trajes, naves, criaturas, objetos), con materiales PBR.
2. **Exportación FBX** de cada modelo.
3. **Importación en Roblox Studio** (Asset Manager / SurfaceAppearance), donde se monta y se publica el juego.

El juego se publica en Roblox; Unity es la fábrica de modelos, no el destino. Prioridad de Nina al construir: **primero el mundo completo, el mapa completo y la interfaz con sus iconos**; el movimiento y demás funcionamiento, al final, mirando los assets.

### 📌 Encargo para Claude el jueves
Cuando Claude vuelva el jueves a las 12:00, hay que decirle: modelos en Unity ajustados para exportar a Roblox, siguiendo la arquitectura y las guías de este repo, empezando por mundo/mapa/interfaz y sin tocar la música ni las ramas.

## 💰 Monetización, VIP y comunidad

Precios comunes **10 / 25 / 50 / 100 Robux**, pero **cada juego tiene la suya, adaptada a su mundo** — nada de texto genérico repetido:

- 🏜️ **Dune:** tinte de destiltraje e insignia de facción, ganchos y destilador, variante de facción / ornithopter / zona extra, pack legendario con crysknife. Sala VIP en la base de facción y portales en la zona de aterrizaje de Arrakeen. → [`Dune/documentacion/MONETIZACION_VIP_COMUNIDAD.md`](Dune/documentacion/MONETIZACION_VIP_COMUNIDAD.md)
- 🕰️ **Marvel:** color de traje y emblema de héroe, accesorio y funda del tempad (el tempad es gratis), variante de héroe / vehículo / zona de TVA, Nueva York, Wakanda o Asgard, pack legendario de variante. Sala VIP en la TVA y portales como puertas temporales naranjas. → [`Marvel/documentacion/MONETIZACION_VIP_COMUNIDAD.md`](Marvel/documentacion/MONETIZACION_VIP_COMUNIDAD.md)
- 🐉 **Cómo Entrenar a tu Dragón:** color de silla y pintura de escamas, herramienta vikinga, drakkar / dragón variante / isla extra, pack legendario de Berk. Sala VIP en el Gran Salón y portales en el puerto de Berk. → [`ComoEntrenarADragon/documentacion/MONETIZACION_VIP_COMUNIDAD.md`](ComoEntrenarADragon/documentacion/MONETIZACION_VIP_COMUNIDAD.md)

**Reglas comunes:** nada de pagar para ganar las misiones principales —lo de pago es avance de misiones, ventajas en armas/habilidades o dragones—; precios en Developer Products / Game Passes de cada juego. **VIP solo contactando con Nina**: no se compra solo en el juego, Nina aprueba y se añade el UserId a la lista VIP del servidor. **Una sola comunidad** para los tres juegos, con anuncios, eventos en los tres, normas claras y portales entre experiencias.

---

<div align="center">

*Hecho por Nina, con sus IAs. Sin avisar de pushes hasta acabar los tres juegos.* 🤫

</div>
