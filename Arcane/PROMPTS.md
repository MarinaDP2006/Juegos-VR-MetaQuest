# Apoyo al desarrollo · Arcane Experience

Este documento contiene ejemplos de encargos técnicos que pueden utilizarse con herramientas de asistencia al desarrollo. Se refieren exclusivamente a la creación y mantenimiento del proyecto en Unity.

**No describen funciones de inteligencia artificial dentro del videojuego.** Arcane Experience no tendrá chatbots, diálogos generados, personajes conversacionales basados en IA ni generación automática de misiones. Los diálogos, respuestas, misiones y reacciones estarán escritos y programados previamente.

Antes de utilizar cualquiera de estas pautas, consulta el [README](README.md) y la [guía de desarrollo](GUIA.md). No se deben ejecutar cambios que contradigan las decisiones confirmadas.

## Revisión del proyecto

- «Revisa la estructura actual del proyecto Unity y enumera las escenas, scripts, recursos y sistemas que existen. No modifiques archivos ni supongas que algo está implementado si no puedes verificarlo».
- «Compara esta implementación con el README de Arcane Experience. Señala diferencias y funciones pendientes sin añadir mecánicas nuevas».
- «Analiza este error de compilación de Unity. Explica la causa y propone la corrección mínima sin cambiar el diseño del juego».

## Sistemas y programación

- «Implementa este comportamiento de NPC mediante una máquina de estados y condiciones programadas. Utiliza únicamente estados, animaciones y reacciones descritos en el diseño. No uses modelos generativos ni servicios de IA».
- «Organiza los diálogos predeterminados en recursos de datos y selecciónalos mediante condiciones explícitas de campaña, personaje y acontecimientos».
- «Revisa el sistema de guardado para que respete una única partida y el guardado manual desde Ajustes. No añadas ranuras».
- «Comprueba que las interacciones con objetos y máquinas utilicen los mandos de Meta Quest y XR Interaction Toolkit, sin hand tracking».

## Entornos y rendimiento

- «Revisa la escena de Piltover y señala mejoras de rendimiento compatibles con Meta Quest. No alteres su identidad visual ni añadas localizaciones no aprobadas».
- «Revisa la escena de Zaun y comprueba iluminación, materiales, geometría y rendimiento en el visor».
- «Analiza el rendimiento de las escenas para Quest 2, Quest 3 y Quest 3S. Distingue problemas medidos de recomendaciones pendientes de probar».

## Regla de seguridad del diseño

Las herramientas de asistencia pueden ayudar a escribir o revisar código durante el desarrollo. Eso no significa que se integren en el producto. **El videojuego final utilizará lógica programada y contenido predeterminado, no inteligencia artificial generativa.**
