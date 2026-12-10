# Arcane VR · Meta Quest (Unity)

Un Arcane para las gafas, para ti y tus amigos. Tiene:

- **Piltover**: una plaza dorada al atardecer, con fachadas blancas, cúpulas de cobre, la torre del reloj, farolas hextech y un cristal flotando sobre la fuente.
- **El taller hextech**: engranajes girando, planos, la pizarra y el núcleo azul en su anillo.
- **El ascensor**: te subes, esperas y bajas a Zaun. Mientras bajas, la luz dorada se convierte en niebla verde.
- **Zaun**: casas torcidas, tuberías, tanques de química brillando, neones que parpadean y grafitis.

Puedes coger cristales hextech, herramientas y botes de pintura. Andas, giras y te teletransportas como en cualquier juego de Quest.

Todo se construye con un botón desde Unity, sin descargar modelos.

---

## Plan para tus 3 horas y media

| Tiempo | Qué haces |
|---|---|
| 0:00 – 0:40 | Preparar Unity y las gafas (pasos 1 a 3) |
| 0:40 – 1:00 | **Probar que la plantilla VR abre en las gafas** (paso 4). Si esto funciona, todo lo demás también |
| 1:00 – 1:20 | Meter la carpeta `ArcaneVR` y construir el mundo (paso 5) |
| 1:20 – 1:40 | Primera prueba en las gafas: Piltover, taller, ascensor y Zaun |
| 1:40 – 3:00 | Mejorarlo con ChatGPT, Copilot y Claude (ideas en `PROMPTS.md`) |
| 3:00 – 3:30 | Generar el `.apk` final y pasarlo a las gafas de tus amigos (paso 7) |

---

## 1. Unity

1. En **Unity Hub**, instala **Unity 6 LTS** (6000.0.x). Marca el módulo **Android Build Support** con sus dos submódulos, **OpenJDK** y **Android SDK & NDK Tools**.
2. Crea un proyecto nuevo con la plantilla **VR** (la de Unity, la que trae *XR Interaction Toolkit*). Llámalo `ArcaneVR`.

## 2. Configurarlo para Meta Quest

1. Ve a **File › Build Profiles**, elige **Android** y pulsa **Switch Platform**.
2. Ve a **Edit › Project Settings › XR Plug-in Management**. En la pestaña de **Android**, marca **OpenXR** y, debajo, **Meta Quest feature group**.
3. En **XR Plug-in Management › OpenXR** (pestaña Android), comprueba que en **Interaction Profiles** está **Oculus Touch Controller Profile**. Si no está, añádelo con el **+**. Si aparece algún aviso amarillo o rojo, pulsa **Fix All**.
4. En **Player › Other Settings**:
   - Minimum API Level: **Android 10 (API 29)** o superior.
   - Scripting Backend: **IL2CPP**.
   - Target Architectures: solo **ARM64**.
   - Texture compression (en Build Profiles): **ASTC**.

## 3. Las gafas

1. Activa el **modo desarrollador** (solo una vez): en la app **Meta Horizon** del móvil, ve a **Dispositivos**, luego a tus gafas, **Ajustes del visor** y **Modo de desarrollador**.
2. Conecta las gafas al PC por cable USB-C y acepta **Permitir depuración USB** dentro de las gafas.

## 4. La prueba que lo decide todo

Antes de meter nada de Arcane, en **Build Profiles** elige tus gafas en **Run Device** y pulsa **Build And Run**. Debe abrirse la escena de ejemplo de la plantilla en las gafas.

- **Si se abre:** perfecto, pasa al paso 5.
- **Si se cierra:** el problema está en la configuración del paso 2, no en Arcane. Pídele a Claude, en tu PC, que lo revise con el registro de errores: **Window › Analysis › Android Logcat**, o `adb logcat`.

## 5. Construir Arcane

1. Copia la carpeta `ArcaneVR` dentro de la carpeta `Assets` de tu proyecto.
2. Espera a que Unity compile. Si sale algún error en rojo en la consola, cópialo a Claude o a Copilot.
3. En el menú de arriba, pulsa **Arcane VR › Construir el mundo**.
4. Se crea y se abre `Assets/ArcaneVR/Escenas/ArcaneVR.unity`, que ya queda como primera escena del juego.
5. Pulsa **Play** para verlo en el PC (con el simulador de la plantilla) o **Build And Run** para verlo en las gafas.

## 6. Controles en las gafas

| Mando | Qué hace |
|---|---|
| Stick izquierdo | Andar |
| Stick derecho | Girar a izquierda o derecha. Empujado hacia delante: apuntar y soltar para teletransportarte |
| Gatillo o botón lateral (grip) | Coger cristales, herramientas y botes de pintura |
| Ascensor | Súbete a la plataforma de hierro y quédate quieto un segundo y medio |

## 7. Pasarlo a las gafas de tus amigos

1. En **Build Profiles**, pulsa **Build**. Unity te pide dónde guardar el `.apk`: llámalo `ArcaneVR.apk`.
2. En las gafas de tu amigo:
   - activa el modo desarrollador (paso 3);
   - conéctalas al PC;
   - arrastra el `.apk` a **Meta Quest Developer Hub** (pestaña **Device Manager**, zona **Apps**) o instálalo con **SideQuest**.
3. En las gafas aparece en **Biblioteca de apps**: elige **Orígenes desconocidos** en el desplegable de arriba a la derecha.

---

## Qué hay en la carpeta

```text
ArcaneVR/
├── Editor/ConstructorArcaneVR.cs   El botón «Arcane VR › Construir el mundo»
└── Scripts/
    ├── Ascensor.cs                 La plataforma entre Piltover y Zaun (te lleva con ella)
    ├── AmbienteZona.cs             Cambia la niebla y la luz según la altura (dorado arriba, verde abajo)
    ├── Girar.cs                    Engranajes, agujas del reloj y anillos hextech
    ├── Flotar.cs                   Cristales y núcleos que flotan
    └── Parpadeo.cs                 Neones de Zaun que fallan y vuelven
```

**Nota:** los scripts no se han podido compilar fuera de Unity. Si Unity marca algo en rojo al importarlos, suele ser una línea fácil de corregir. Pásale el error a Claude o a Copilot.
