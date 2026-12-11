# Kit común

Esta carpeta documenta componentes que podrían reutilizarse entre los cuatro proyectos VR. **No significa que estos componentes estén programados, integrados o probados.** Antes de convertir una propuesta en código compartido, hay que comprobar que encaja con los requisitos de Marvel Experience, Dune Experience, Arcane Experience y HTTYD Experience.

## Cómo quiero que sean los juegos

- Inspiración: **First Hand, de Meta**, para cómo se siente interactuar en VR.
- Qué coger de First Hand: andar, tocar, agarrar objetos con las manos, interactuar, física y visión en primera persona.
- Qué NO hacer: no copiar First Hand, no hacer un First Hand de cada juego. Cada juego es su propio mundo, con su historia, sus personajes y su estilo.
- Parecido, no igual: que al interactuar se sienta parecido, pero que cada juego se vea y se juegue como él mismo. Arcane y Marvel, animación estilo Arcane; Dune y HTTYD, visualización como First Hand.
- Los robots de First Hand son la referencia para interactuar y agarrar, no una regla de que todos los personajes sean robots.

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
- **Personajes robot:** ninguno de los cuatro proyectos comparte esa premisa como personajes. Los robots de First Hand solo son referencia de cómo interactuar y agarrar, no para convertir a los personajes en robots.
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

En `KitComun/Runtime/`, namespace `KitComun`, ensamblado `KitComun`.

### Cómo se usa: un solo kit para los cuatro juegos

`KitComun` es un **paquete local de Unity** (`com.marinadp.kitcomun`). Vive solo aquí, en la raíz del repo, y cada juego lo enlaza; **no se copia dentro de ningún juego**. Si se cambia algo del kit, lo ven los cuatro.

Para enlazarlo en un juego (por ejemplo `Dune/`), añadir esta línea a `dependencies` en `<Juego>/Packages/manifest.json`:

```json
"com.marinadp.kitcomun": "file:../../KitComun"
```

La ruta es relativa a la carpeta `Packages/` del juego. También vale *Window › Package Manager › + › Install package from disk…* y elegir `KitComun/package.json`, pero así Unity guarda la ruta absoluta del ordenador: conviene cambiarla luego a la relativa de arriba.

Los scripts del juego que no tengan `.asmdef` propio ven el kit sin hacer nada (`autoReferenced`). Si el juego tiene su propio `.asmdef`, hay que añadir `KitComun` a sus `references`.

`DuneVR.EntradaVR` y `KitComun.EntradaVR` se llaman igual: un mismo script no debe tener `using DuneVR;` y `using KitComun;` a la vez sin cualificar el nombre.

| Script | Componente | Por qué es compatible con los cuatro |
|---|---|---|
| `EntradaVR.cs` | ConfiguracionXR | Los cuatro usan mandos de Meta Quest, sin hand tracking. |
| `AlmacenGuardado.cs` | SistemaGuardado | Solo lee/escribe una partida en JSON. Cuándo y desde dónde se guarda lo decide cada juego. |
| `AparecerEnMano.cs` | ObjetosInteractuables | Hace aparecer un objeto cogible delante de la mano. Qué objetos y desde dónde (muñeca, mochila, hechizo) lo decide cada juego. |

Aplazados hasta tener un juego probado: **MenuAjustes**, **MenuPausa** y **GuiaPrimerArranque** (dependen de opciones distintas en cada juego: Dune guarda desde la base y no tiene menú de comodidad; Arcane y Marvel guardan desde Ajustes; Marvel tiene dos idiomas). La detección sentado/de pie tampoco es común: solo Dune la exige automática.

Dune ya enlaza el paquete (ver `Dune/Packages/manifest.json`), pero todavía usa sus propias copias (`DuneVR.EntradaVR`, `GestorPartida`, `Arma`); pasarlo al kit queda pendiente hasta que el prototipo esté probado.

## Estado

Por ahora, este documento define una **propuesta de arquitectura compartida**. No afirma que exista código funcional, prefabs, escenas o integración en los juegos.
