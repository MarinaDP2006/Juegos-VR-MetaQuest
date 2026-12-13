# Instrucciones para Antigravity IDE — Juegos Roblox VR

## Contexto y reglas

- Este repositorio contiene experiencias de Roblox Studio desarrolladas en Luau. No uses Unity, APK ni la tienda de Meta para estos juegos.
- Lee antes de trabajar `Skills/Copilot/SKILL.md`, `RobloxVR/TRABAJO_IA_VSCODE.md`, `RobloxVR/MONETIZACION_Y_VIP.md` y el README del juego que vayas a tocar.
- No uses Roblox Studio Assistant para generar código o modelos.
- Escribe comentarios y documentación en español. Mantén cada cambio pequeño, respeta la estructura Rojo y no mezcles archivos de juegos distintos.
- Comprueba la salida de Roblox Studio en Play durante el desarrollo. Nina probará Quest 3 cuando el juego esté terminado; no presentes una prueba de Studio como prueba de Quest.
- No hagas push ni abras PR sin una petición explícita de Nina para esa publicación.

## Prioridad de trabajo

1. Termina Dune en `RobloxVR/Dune/roblox/`, en la rama `dune/manos-agarre`. Conserva las decisiones de los documentos de Dune y completa el mapa de Arrakis lugar por lugar, además de manos/agarre, NPC, campaña y guardado. Comprueba en Studio cada etapa disponible antes de avanzar.
2. El mapa generado actualmente es una base inicial: revisa sus colisiones y recorrido en Studio. Integra MeshParts PBR solo después de comprobar y aprobar los modelos de la Tienda de creadores; elimina sus scripts y registra los créditos.
3. Cuando Dune esté terminado, o una parte difícil impida avanzar, inspecciona el estado de HTTYD y Marvel y elige cuál es más sencillo de continuar. Puedes trabajar ambos en paralelo únicamente si son tareas independientes, cada juego usa su propia rama/worktree y no se mezclan sus archivos.
4. No borres documentación, assets ni cambios existentes por considerarlos irrelevantes sin revisar su uso o pedir confirmación a Nina.

## Monetización que debe respetarse

- No vendas ventajas que permitan pagar para ganar las misiones principales. Los Robux se reservan para cosméticos, comodidad o extras dentro de los precios aprobados en `RobloxVR/MONETIZACION_Y_VIP.md`.
- VIP no se vende automáticamente: Nina debe aprobar a cada usuario y autorizar su UserId en el módulo de servidor correspondiente.
- Nunca prometas Robux gratis ni vendas fuera de Roblox.

## Abrir y probar un proyecto Roblox en Studio

Roblox Studio no abre una carpeta de código fuente como si fuera un archivo de lugar. Los scripts se sincronizan con Rojo usando `default.project.json`.

### Opción recomendada: Rojo en vivo

1. Abre en Antigravity la carpeta raíz del repositorio.
2. Instala Rojo CLI y el plugin oficial de Rojo para Roblox Studio siguiendo sus instrucciones oficiales. No guardes binarios instalados dentro del repositorio.
3. Abre una terminal en la raíz y ejecuta el comando del juego que vas a probar:

   **Dune**

   ```powershell
   rojo serve RobloxVR\Dune\roblox\default.project.json
   ```

   **HTTYD**

   ```powershell
   rojo serve RobloxVR\HTTYD\roblox\default.project.json
   ```

   **Marvel**

   ```powershell
   rojo serve RobloxVR\Marvel\roblox\default.project.json
   ```

4. Abre Roblox Studio y crea un lugar de pruebas con Baseplate o abre el lugar de Roblox que corresponda. En Studio, usa el plugin Rojo y pulsa **Connect** para conectar al servidor local.
5. Espera a que termine la sincronización y comprueba en Explorer que los scripts están en ReplicatedStorage, ServerScriptService y StarterPlayerScripts según la configuración del juego.
6. Pulsa **Play** y revisa Output. No uses Play en un lugar publicado ni guardes cambios de código desde Studio que deban pertenecer a los archivos fuente: Antigravity/Rojo es la fuente de verdad.
7. Para detener la sincronización, para `rojo serve` en su terminal. No conectes dos proyectos Rojo al mismo lugar de Studio a la vez.

### Alternativa: generar un archivo de lugar

Desde la raíz, genera un `.rbxlx` temporal y ábrelo con **File > Open from File** en Studio:

```powershell
rojo build RobloxVR\Dune\roblox\default.project.json -o $env:TEMP\Dune.rbxlx
```

Reemplaza `Dune` por `HTTYD` o `Marvel` y usa el `default.project.json` correspondiente. El archivo temporal es para probar; no lo añadas al repositorio salvo que Nina lo pida.

## Antes de entregar una etapa

- Resume archivos modificados, cambios funcionales, pruebas realizadas y las pendientes.
- Si Roblox Studio no tiene el lugar correcto abierto, no afirmes que la etapa pasó Play: explica el bloqueo y deja una lista concreta de pruebas para Nina.
- Respeta los modelos, la música, los créditos y las notas de inspiración de cada juego.
