# Kit común

Esta carpeta documenta componentes que podrían reutilizarse entre los cuatro proyectos VR. **No significa que estos componentes estén programados, integrados o probados.** Antes de convertir una propuesta en código compartido, hay que comprobar que encaja con los requisitos de Marvel Experience, Dune Experience, Arcane Experience y HTTYD Experience.

## Criterios para compartir componentes

- Reutilizar infraestructura técnica, no imponer mecánicas o características a todos los juegos.
- Mantener configurables los controles, la interfaz, el audio, el guardado y las opciones de comodidad.
- No asumir que todos los juegos usan las mismas opciones de idioma, movimiento o interacción.
- No incorporar funciones de realidad mixta o escaneo de habitaciones sin aprobación específica para cada juego.
- Documentar por separado lo diseñado, lo implementado y lo probado en visor.

## Componentes candidatos

| Componente | Responsabilidad posible | Consideraciones |
|---|---|---|
| MenuAjustes | Infraestructura reutilizable para presentar y guardar ajustes. | Las opciones deben configurarse por juego. Idiomas, audio, gráficos y comodidad no son idénticos en todos los diseños. |
| MenuPausa | Pausar, reanudar, abrir ajustes y salir de la experiencia. | La navegación y las opciones deben adaptarse a cada juego. |
| ObjetosInteractuables | Base técnica para agarrar, soltar, mover y lanzar objetos con mandos VR. | Cada juego define qué objetos existen y qué interacciones permite. |
| SistemaGuardado | Infraestructura para guardar y recuperar datos de partida. | Los cuatro diseños tienen reglas propias de guardado y progreso; no imponer un único formato de partida o número de ranuras. |
| ConfiguracionXR | Inicialización y configuración común de XR/OpenXR. | Debe comprobarse en Quest 2, Quest 3 y Quest 3S y respetar los requisitos de cada proyecto. |
| GuiaPrimerArranque | Presentar controles e instrucciones iniciales. | El contenido, la posibilidad de repetirla y su ubicación en menús se definen por juego. |

Estos nombres son propuestas de organización, no nombres de scripts o prefabs ya existentes.

## Funciones que no son comunes por defecto

No se incluirán como sistemas universales:

- **Paredes reales o escaneo de habitaciones:** no forman parte de los requisitos confirmados de todos los juegos.
- **Personajes robot:** ninguno de los cuatro proyectos comparte esa premisa.
- **Detección de caminar físicamente:** cada juego tiene su propio esquema de movimiento; no se presupone un detector común.
- **Hand tracking:** la interacción prevista se basa en mandos y manos virtuales; no se debe asumir seguimiento de manos.
- **Micrófono:** no es una función universal y algunos diseños lo descartan expresamente.
- **Anti-mareo y locomoción:** las opciones se configuran según cada juego, no se fuerzan de forma idéntica.

## Uso previsto

Cuando se implemente un componente compartido:

1. Crear y probar el componente en un proyecto de referencia.
2. Verificar que sus dependencias y comportamiento son compatibles con los cuatro proyectos.
3. Integrarlo en cada juego mediante configuración específica y probarlo en los visores objetivo.
4. Actualizar esta documentación indicando qué está implementado y en qué proyectos se ha verificado.

## Código incluido (sin compilar ni probar en visor)

En `KitComun/Runtime/`, namespace `KitComun`. Para usarlo, copiar esa carpeta a `Assets/KitComun/` del proyecto Unity.

| Script | Componente | Por qué es compatible con los cuatro |
|---|---|---|
| `EntradaVR.cs` | ConfiguracionXR | Los cuatro usan mandos de Meta Quest, sin hand tracking. |
| `AlmacenGuardado.cs` | SistemaGuardado | Solo lee/escribe una partida en JSON. Cuándo y desde dónde se guarda lo decide cada juego. |
| `AparecerEnMano.cs` | ObjetosInteractuables | Hace aparecer un objeto cogible delante de la mano. Qué objetos y desde dónde (muñeca, mochila, hechizo) lo decide cada juego. |

Aplazados hasta tener un juego probado: **MenuAjustes**, **MenuPausa** y **GuiaPrimerArranque** (dependen de opciones distintas en cada juego: Dune guarda desde la base y no tiene menú de comodidad; Arcane y Marvel guardan desde Ajustes; Marvel tiene dos idiomas). La detección sentado/de pie tampoco es común: solo Dune la exige automática.

Dune todavía usa sus propias copias (`DuneVR.EntradaVR`, `GestorPartida`, `Arma`); pasarlo al kit queda pendiente hasta que el prototipo esté probado.

## Estado

Por ahora, este documento define una **propuesta de arquitectura compartida**. No afirma que exista código funcional, prefabs, escenas o integración en los juegos.
