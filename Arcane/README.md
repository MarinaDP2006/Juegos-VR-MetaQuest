# Arcane VR

Recorre Piltover y Zaun con las Meta Quest.

## Qué hay

- **Piltover**: una plaza dorada al atardecer, con la torre del reloj, cúpulas de cobre, farolas hextech y un cristal flotando sobre la fuente.
- **Taller hextech**: engranajes girando, planos y el núcleo azul en su anillo.
- **Ascensor**: te subes a la plataforma y te baja a Zaun. Mientras bajas, la luz dorada se convierte en niebla verde.
- **Zaun**: casas torcidas, tuberías, tanques de química brillando, neones que parpadean y grafitis.
- **Objetos que se pueden coger**: cristales hextech, herramientas y botes de pintura.

## Plataforma

Meta Quest 2, 3 y 3S. Es una app nativa de realidad virtual: no se abre en el navegador.

## Instalar (para jugar)

1. En **[Releases](../../../releases)**, descarga `ArcaneVR.apk`.
2. Activa el modo desarrollador en las gafas: en la app **Meta Horizon** del móvil, ve a **Dispositivos**, elige tus gafas y entra en **Ajustes del visor › Modo de desarrollador**.
3. Conecta las gafas al PC por USB-C y, dentro de las gafas, acepta **Permitir depuración USB**.
4. Arrastra el `.apk` a **Meta Quest Developer Hub** o instálalo con **SideQuest**.
5. En las gafas, abre **Biblioteca de apps** y, en el desplegable, elige **Orígenes desconocidos**. Ahí está Arcane VR.

## Controles

| Mando | Qué hace |
|---|---|
| Stick izquierdo | Andar |
| Stick derecho | Girar |
| Stick derecho hacia delante | Apuntar; al soltarlo te teletransportas |
| Gatillo o grip | Coger objetos |
| Ascensor | Ponte encima de la plataforma y quédate quieto un segundo y medio |

## Ajustes

Desde el menú del juego (cuando se añada el `KitComun`):
- volumen;
- giro suave o por saltos;
- altura;
- modo anti-mareo.

## Desarrollar

- **[GUIA.md](GUIA.md)**: crear el proyecto en Unity, configurarlo para Quest, construir el mundo con un botón y generar el `.apk`.
- **[PROMPTS.md](PROMPTS.md)**: peticiones listas para ChatGPT, Copilot o Claude para añadir cosas nuevas.

```text
Arcane/
├── ArcaneVR/
│   ├── Editor/ConstructorArcaneVR.cs   El menú «Arcane VR › Construir el mundo»
│   └── Scripts/                        Ascensor, ambiente por zonas, giros, flotar y neones
├── GUIA.md
└── PROMPTS.md
```
