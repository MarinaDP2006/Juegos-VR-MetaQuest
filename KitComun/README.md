# Kit común

Esta carpeta documenta y contiene componentes reutilizables de Unity (`com.marinadp.kitcomun`) pensados para los proyectos Unity VR del repositorio (**Dune Experience** y **HTTYD Experience**). **Marvel Experience** pasa a desarrollarse en **Roblox Studio VR (Luau)** (decisión del 11-12-2026), por lo que no usa código C# de `KitComun`, aunque comparte los criterios de interacción con mandos de Meta Quest y manos en primera persona. **No significa que todos estos componentes estén probados en visor.**

## Cómo quiero que sean los juegos

- Inspiración: **First Hand, de Meta**, para cómo se siente interactuar en VR.
- Qué coger de First Hand: andar, tocar, agarrar objetos con las manos, interactuar, física y visión en primera persona.
- Qué NO hacer: no copiar First Hand, no hacer un First Hand de cada juego. Cada juego es su propio mundo, con su historia, sus personajes y su estilo.
- Parecido, no igual: que al interactuar se sienta parecido, pero que cada juego se vea y se juegue como él mismo. Arcane y Marvel, animación estilo Arcane; Dune y HTTYD, visualización como First Hand.
- Los robots de First Hand son la referencia para interactuar y agarrar. Además, en **Dune y HTTYD** todos los personajes son robots vestidos como su personaje; en Arcane y Marvel, no.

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
- **Personajes robot:** no son universales. Los usan Dune y HTTYD; Arcane y Marvel no. Por eso el robot es un componente que cada juego elige, no algo que el kit imponga.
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

### Manos y personajes robot (decisión del 11 de diciembre de 2026)

En **Dune y HTTYD todos los personajes son robots**, el jugador incluido, vestidos de forma característica como su personaje. Arcane y Marvel no usan robots: tendrán su propio estilo de animación Arcane. Las **manos en primera persona** sí son iguales en los cuatro juegos. Todo se genera por código, sin modelos 3D externos. Así no depende de descargas ni de licencias de terceros.

| Script | Qué hace | Por qué es común a los cuatro |
|---|---|---|
| `Manos/ManoRobot.cs` | Mano robot de cinco dedos con tres falanges y la manga del traje. El gatillo mueve el índice, la empuñadura mueve el corazón, el anular y el meñique, y el pulgar se baja al tocar A/B o el joystick. Así salen el puño, apuntar, la pinza y el pulgar arriba. `Forzar()` fija una pose al agarrar algo. | Los cuatro usan mandos de Quest y manos virtuales, sin hand tracking. Cada juego elige los colores y la manga. |
| `Personajes/RobotHumanoide.cs` | Robot base humanoide de 19 huesos con visor luminoso. Se ve también en el editor, sin darle a Play. Puede mostrarse de cuerpo completo o solo de cintura hacia arriba; todo el modelo, ropa incluida, es **un solo SkinnedMeshRenderer** con pocos materiales, lo que deja pocas llamadas de dibujo en Quest. | Lo comparten Dune y HTTYD; cada juego elige la silueta. |
| `Personajes/Vestuario.cs` | Asset con la altura, la complexión, la silueta, lo encorvado, la pintura del chasis, el color de los ojos y las piezas de ropa (capucha, turbante, pelo, máscara, tubos nasales, bufanda, capa, túnica, cinturón, bandolera, nervaduras, hombreras, pechera, brazales, botas, mochila, funda y placas). | El kit solo trae las piezas genéricas. Los vestuarios concretos (Stilgar, Jinx, Hipo…) son de cada juego. |
| `Personajes/AnimadorRobot.cs` | Animación por código: andar, al ritmo de la velocidad real y sin patinar, además de reposo, trabajar, entrenar, conversar, saludar y mirar a alguien. | Son las rutinas de NPC que piden los cuatro README. |
| `Mallas/GeneradorMallas.cs`, `Mallas/MallaArticulada.cs`, `Personajes/MaterialesRobot.cs` | Formas suaves (tornos, cápsulas, cajas biseladas), unión de piezas en una malla con esqueleto y materiales URP compartidos. | Es infraestructura. |

`EntradaVR` añade `Gatillo()`, `Empunadura()` (0-1) y `PulgarApoyado()`.

Dune es el juego de referencia: `Dune/Assets/DuneVR/Editor/VestuariosDune.cs`. Para HTTYD falta crear sus vestuarios igual, cuando tenga proyecto Unity.

Aplazados hasta tener un juego probado: **MenuAjustes**, **MenuPausa** y **GuiaPrimerArranque** (dependen de opciones distintas en cada juego: Dune guarda desde la base y no tiene menú de comodidad; Arcane y Marvel guardan desde Ajustes; Marvel tiene dos idiomas). La detección sentado/de pie tampoco es común: solo Dune la exige automática.

Dune ya enlaza el paquete (ver `Dune/Packages/manifest.json`), pero todavía usa sus propias copias (`DuneVR.EntradaVR`, `GestorPartida`, `Arma`); pasarlo al kit queda pendiente hasta que el prototipo esté probado.

## Estado

Las manos y los robots se integran en Dune, pero todavía **no se han probado en el visor**. El resto de este documento sigue siendo una propuesta de arquitectura compartida.
