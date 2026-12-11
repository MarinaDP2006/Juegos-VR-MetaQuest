# Guía de desarrollo · Arcane Experience

Esta guía acompaña al documento de diseño de Arcane Experience. **No describe una versión jugable ya construida ni autoriza a añadir mecánicas que no estén aprobadas.**

## Documento de referencia

Antes de crear escenas, scripts, modelos, interfaces o sistemas, consulta el [README de Arcane Experience](README.md). Ese documento contiene las decisiones vigentes sobre:
- Personaje humano personalizable y ocupaciones.
- Campañas de Piltover y Zaun.
- Personajes, NPC y límite total.
- Misiones, interacción mediante mandos y guardado.
- Dirección visual, audio y tecnología prevista.

Si esta guía y el README discrepan, prevalece el README y las decisiones más recientes confirmadas por la usuaria.

## Base técnica prevista

- Unity 6 LTS.
- C#.
- OpenXR.
- XR Interaction Toolkit.
- Meta Quest 2, Meta Quest 3 y Meta Quest 3S.

La configuración concreta deberá validarse en el proyecto Unity y en los visores. No se debe asumir que una plantilla, paquete, escena o script está instalado por el mero hecho de aparecer en documentación.

## Criterios de implementación

1. Implementar únicamente sistemas descritos en el README o aprobados expresamente.
2. Mantener Piltover y Zaun como campañas y entornos diferenciados.
3. Utilizar diálogos escritos y respuestas predeterminadas. No integrar chatbots, modelos generativos ni generación automática de conversaciones.
4. Programar las rutinas y reacciones de NPC mediante lógica convencional, estados, eventos y condiciones definidas para el juego.
5. Utilizar los mandos de Meta Quest; el diseño no contempla hand tracking.
6. Respetar el límite de menos de 30 NPC en total.
7. No añadir multijugador, misiones secundarias, herramientas genéricas, objetos o zonas que no estén aprobados.
8. Registrar por separado lo diseñado, lo implementado y lo probado en visor.

## Flujo de trabajo

- Revisar primero el README y el estado real del proyecto.
- Identificar la escena, scripts y recursos que existen antes de modificarlos.
- Realizar cambios pequeños y verificables.
- Comprobar errores de compilación en Unity.
- Probar la interacción y el rendimiento en los dispositivos objetivo.
- Actualizar la documentación solo cuando el cambio esté confirmado.

Esta guía es una referencia de desarrollo. No certifica que exista una compilación funcional ni que las características enumeradas estén implementadas.
