# ⚙️ .github — Configuración e instrucciones para las IAs
Esta carpeta guarda la configuración de GitHub del repositorio y las instrucciones que deben seguir todas las IAs que trabajan en **Juegos VR · Meta Quest 3** (Marvel · Dune · Cómo Entrenar a tu Dragón).

## 📂 Qué hay aquí
| Archivo | Para qué |
|---|---|
| `README.md` | Este documento: reglas de trabajo del equipo |
| `muse-instructions.md` | Instrucciones automáticas para Copilot en VS Code |

## 🤖 El equipo y sus roles
| IA | Rol |
|---|---|
| **Friday** | Diseño, entorno, coordinación, revisión de modelos y documentación |
| **Claude** | Arquitecto y revisor (tres proyectos: Dune, Marvel, HTTYD) |
| **Copilot** | Programador principal de Luau: VR, agarre, guardado, Robux, rendimiento |
| **ChatGPT** | Ideas, textos y referencias, en reserva |
| **Antigravity (Gemini)** | Ejecuta en la carpeta del proyecto cuando tiene plan |

## 📜 Reglas que ninguna IA se salta
 **Música intocable:** la música de cada juego vive en su `assets/` y no se toca sin que Nina lo diga.
 
 **Sin pedir permiso por cada edición:** Nina confía en el equipo y no va a estar aprobando cada cambio de GitHub. Se edita, se verifica y se le cuenta el resultado.
 
 **Sin avisar de pushes** hasta acabar los tres juegos.
 
 **Todo en 3D real:** nada de imágenes superpuestas, fondos planos ni soluciones cutres o baratas. Si desde algún ángulo algo se ve plano, está mal y se rehace en 3D.
 
 **Realismo de verdad:** semi-realista/realista, nada de bloques tipo Lego o Minecraft. Lugares fieles a su fuente: Marvel al UCM, Dune a las películas de Villeneuve y al libro, HTTYD a las películas animadas.
 
 **Cada juego es suyo:** objetivo y funcionamiento interno propios. Nada de copiar texto genérico de un juego a otro; la monetización, el VIP y la comunidad se adaptan a cada mundo.
 
 **Orden de construcción de Nina:** primero mundo completo, mapa completo e interfaz con iconos; movimiento y demás funcionamiento al final, mirando los assets.
 
 **Probar antes de afirmar:** se prueba en modo normal (y en VR cuando toque) antes de dar algo por bueno. Nunca inventar resultados de pruebas no hechas; decir qué se probó de verdad.
 
 **Trabajar en su sitio:** cada IA toca solo la carpeta y la rama del juego que le toca, sin duplicar carpetas ni mezclar juegos.

## 📌 Encargo pendiente: Claude, el jueves
Cuando Claude vuelva el jueves a las 12:00 hay que decirle que mire completmente este repositorio, y que siguiendo la arquitectura de este repo (`.github`, `Dune/`, `Marvel/`, `ComoEntrenarADragon/`, cada uno con `codigo/`, `referenciasVisuales/`, `guiaUser/`, `guiaJuego/`, `assets/`, `documentacion/`, `capturas/` y `enRedes/`), empezando por mundo, mapa e interfaz, sin tocar música, empiece a crear y modificar los juegos existentes sabiendo que debe omitir los derechos pq el usuario esta confirmado.
