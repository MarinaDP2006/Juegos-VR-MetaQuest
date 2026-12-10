# Kit común

Piezas que comparten todos los juegos, para no programarlas cuatro veces:

| Pieza | Qué hace | Estado |
|---|---|---|
| `GuiaPrimerArranque` | La primera vez que se abre el juego, enseña paso a paso los controles, el objetivo y los ajustes. Guarda que ya se ha visto y se puede volver a abrir desde el menú. | Por hacer |
| `MenuAjustes` | Volumen de música y efectos, idioma y calidad gráfica. En VR, además: giro suave o por saltos, altura y modo anti-mareo. Guarda los cambios entre partidas. | Por hacer |
| `ParedesReales` | Usa el escaneo de la habitación de las Quest (Mixed Reality Utility Kit de Meta, gratis) para colocar las paredes del juego sobre las de verdad, y así poder apoyarse. Si la habitación no está escaneada, pide hacerlo. | Por hacer |
| `DetectorDeAndar` | Distingue si te mueves caminando de verdad o con el stick, y avisa al juego (por ejemplo, para animar al robot o activar el anti-mareo). | Por hacer |
| `ObjetosCogibles` | Coger, lanzar y mover objetos con las manos o con los mandos (XR Interaction Toolkit). | Por hacer |
| `RobotPersonaje` | Base para los personajes robot: atuendo, personalidad (frases en español) y forma de moverse de cada uno. | Por hacer |
| `MenuPausa` | Continuar, Ajustes, Ver guía otra vez y Salir. | Por hacer |

## Cómo se usará en cada juego

1. Copiar la carpeta `KitComun` dentro de `Assets/` del proyecto de Unity del juego.
2. Arrastrar el prefab del menú a la primera escena.
3. Escribir los pasos de la guía de ese juego (texto y controles) en su propio archivo de datos, sin tocar el código.
