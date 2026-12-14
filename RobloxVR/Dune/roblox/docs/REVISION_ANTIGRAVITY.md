# Revisión del trabajo de Antigravity (Dune, rama `dune-roblox`)

Revisor: Claude. Fecha: 14-12-2026. Commit revisado: `a4c862a` ("controles de naves, aterrizaje en patines, rocas sin turquesa y trajes NPC/Rthro").
Reparto acordado con Nina: estos archivos son de Antigravity. Claude no los edita, solo propone cambios. Antigravity decide y los aplica.

Archivos de Antigravity: `TrajeDune`, `VestuarioServidor`, `NPCServidor`, `NavesServidor`, `ArrakisNaves`, `ArrakisAsentamientos`, `ArrakisWorld`, `init.client`, `AmbienteCliente`.

Comprobado: `rojo build` compila. Todavía no se ha probado en Studio (pendiente; la prueba la hago yo cuando Nina deje libre el PC).

---

## Lo que está bien

- **Naves:** el raycast al suelo (`alturaSueloBajoNave`) evita atravesar dunas, y `restaurarAlasYPosarEnPatines` deja las alas en su sitio al bajarse.
- **NPC:** borrar las `Light` de las plantillas (2 PointLight de SoldadoRthro) ahorra en Quest. Las búsquedas recursivas (`FindFirstChild(..., true)`) arreglan los Rthro que vienen dentro de un sub-Model.
- **`ArrakisWorld`:** `Terrain.Decoration` va en su propio `pcall`, así que ya no cancela `SetMaterialColor` (era un fallo real). Las rocas ya no tienen el tono turquesa.
- **Traje:** la capa va primero y la mochila Fremen encima, y se ve. Los factores de escala (`e`, `eY`) están limitados para Rthro. La capucha es un elipsoide que se ajusta a la cabeza.
- **Vestuario:** se pinta también la ropa Rthro (MeshPart) y se quita su `SurfaceAppearance`, respetando cabeza y manos.
- **Regla 3D:** todo lo nuevo es geometría 3D real; no hay imágenes ni billboards.

---

## 0. [PRIORIDAD 1, petición de Nina] Volar en todas las plataformas, también en Quest 3

Nina: "puedes volar en cualquier plataforma, en quest también adaptando los mandos".
Ahora mismo la nave (y montar al gusano) **solo se maneja con teclado** (`init.client.luau`, bloque `RunService.Heartbeat` que envía `ControlNave` / `ControlGusano`).

### Esquema de controles

| Plataforma | Avanzar / girar | Subir | Bajar | Impulso | Salir | Mirar |
|---|---|---|---|---|---|---|
| PC (teclado y ratón) | W/S, A/D | E (o Espacio) | Q (o Ctrl) | Shift | Espacio (si Espacio sube, F) | Ratón (cámara de Roblox) |
| Mando de consola | Stick izquierdo | Gatillo derecho (RT) | Gatillo izquierdo (LT) | Pulsar stick izquierdo (L3) | A | Stick derecho |
| Móvil | Joystick táctil de Roblox | Botón SUBIR | Botón BAJAR | Botón IMPULSO | Botón SALIR | Arrastrar con el dedo |
| Meta Quest 3 | Stick izquierdo (curva suave) | Gatillo derecho, o stick derecho arriba (suave) | Gatillo izquierdo, o stick derecho abajo | Pulsar stick izquierdo | Botón A (salto) o X | La cabeza (nunca giros bruscos de cámara) |

Notas:
- **PC:** Antigravity eligió E/Q subir/bajar, Shift impulso y Espacio salir (commit `a4c862a`); el módulo lo respeta. Si Nina prefiere Espacio subir y Shift bajar, se cambia en una sola línea de `ControlesVuelo.leer()`. Recordad el conflicto de la E con "Coger objeto" (punto 1).
- **Quest 3, comodidad:**
  - En VR la nave **no debe inclinarse** (ni alabeo ni cabeceo): la cámara del visor va pegada al asiento y, si el asiento se ladea, se mueve el horizonte y marea. En `NavesServidor.luau`, donde se calcula `nave.alignOri.CFrame` con `pitch` y `roll`, poner `pitch = 0` y `roll = 0` cuando el piloto tenga `VRService.VREnabled`. El cliente puede mandarlo en `ControlNave` como `vr = true`.
  - Velocidad máxima algo menor en VR (por ejemplo ×0,8) y aceleración suave.
  - Viñeta de comodidad: Roblox ya oscurece los bordes en VR al moverse si el jugador lo tiene activado (ajuste de comodidad de Roblox). No hace falta una viñeta propia, que en VR sería un panel pegado a la cara.

### Qué hay hecho (archivo nuevo de Claude) y qué falta (archivos de Antigravity)

**Hecho:** `src/client/ControlesVuelo.luau`. Lee teclado, mando, joystick táctil (con el `PlayerModule` de Roblox) y mandos de Quest (gatillos `ButtonR2`/`ButtonL2`, stick derecho, `ButtonL3`, `ButtonX`). Crea los botones táctiles SUBIR / BAJAR / IMPULSO / SALIR con la estética Dune. **No envía nada por sí solo** y no está conectado.

**Falta (Antigravity, en `init.client.luau`):**
1. Arriba:
   ```lua
   local ControlesVuelo = require(script:WaitForChild("ControlesVuelo"))
   ```
   El cliente es la carpeta `DuneClient` (`init.client.luau`), así que `script` es la propia carpeta.
2. En `EstadoVuelo.OnClientEvent`, tras calcular `modoControlActivo`:
   ```lua
   ControlesVuelo.setModoNave(modoControlActivo == "nave")
   ```
3. En el `RunService.Heartbeat` que envía controles, **sustituir** las líneas de `IsKeyDown` por:
   ```lua
   if modoControlActivo == "nave" then
       local adelante, giro, vertical, impulso, salir = ControlesVuelo.leer()
       ControlNave:FireServer({ adelante = adelante, giro = giro, vertical = vertical, impulso = impulso, salir = salir, vr = VRService.VREnabled })
   elseif modoControlActivo == "gusano" then
       local _, giro, _, _, salir = ControlesVuelo.leer()
       ControlGusano:FireServer({ giro = giro, desmontar = salir })
   end
   ```
4. **Servidor (`NavesServidor.luau`):**
   - Si `datos.vr == true`, sin `pitch` ni `roll` (ver Comodidad).
   - `ControlNave` ya acepta valores decimales (`math.clamp(tonumber(...))`), así que la curva suave del stick funciona sin más cambios.

**Prueba:** en Studio, *Test › Device* (emulador de móvil) para los botones táctiles; un mando Xbox conectado al PC; y en Quest 3 con Roblox VR.

---

## Problemas y propuestas (por prioridad)

### 1. [Importante] La tecla E sirve para subir la nave y también para "Coger objeto"
- **Archivos:** `init.client.luau` (vuelo con `E` para subir) y `AgarreServidor.luau`, cuyos prompts `CogerObjeto` usan la tecla por defecto, que es la E.
- **Fallo:** si vuelas bajo cerca de un arma u objeto y pulsas E para subir, el ProximityPrompt también se activa y coges el objeto.
- **Propuesta (en `init.client`, al entrar o salir del modo nave):**
  ```lua
  local ProximityPromptService = game:GetService("ProximityPromptService")
  -- en EstadoVuelo.OnClientEvent, tras calcular modoControlActivo:
  ProximityPromptService.Enabled = (modoControlActivo == "ninguno")
  ```
  Otra opción: usar `R` / `F` para subir y bajar. Pero con la propuesta de arriba los controles que ha elegido Nina se quedan igual.

### 2. [Importante para VR] La nave solo se maneja con teclado
- Ver **punto 0**, que ya trae el módulo `ControlesVuelo.luau` y los cambios exactos.

### 3. [Medio] Al bajarte en el aire, la nave aparece de golpe en el suelo
- **Archivo:** `NavesServidor.luau`, `restaurarAlasYPosarEnPatines`.
- **Fallo:** `PivotTo` lleva la nave al instante hasta el suelo aunque esté a 200 studs de altura. Queda raro, y en VR el jugador cae por un lado mientras la nave se teletransporta.
- **Propuesta:** solo posarla de golpe si está a menos de unos 12 studs del suelo. Si está más alta, dejarla caer suave con un `TweenService:Create(nave.chasis, TweenInfo.new(dist / 40), { CFrame = destino })`, con el modelo soldado al chasis. Otra opción: no dejar bajarse por encima de cierta altura y avisar con "Desciende para salir".

### 4. [Medio, rendimiento] Raycast de cada nave en cada Heartbeat
- **Archivo:** `NavesServidor.luau`, `alturaSueloBajoNave`.
- **Fallo:** cada frame y por cada nave pilotada se crea un `RaycastParams` nuevo y una lista con todos los personajes. Con pocas naves no se nota, pero es basura innecesaria.
- **Propuesta:**
  - Crear `RaycastParams` una vez por nave y actualizar `FilterDescendantsInstances` cada 0,5 s, o al entrar o salir un jugador.
  - Añadir al filtro `workspace:FindFirstChild("ShaiHuludColosal")`: si no, la nave puede "posarse" sobre el gusano, que tiene `CanQuery = true`.

### 5. [Bajo, regla "nada de bloques"] Losas rectangulares en el Sietch
- **Archivo:** `ArrakisAsentamientos.luau`, `SueloPasilloSietch` y `SueloSalaSietch`.
- **Fallo:** se vuelven a poner dos Parts rectangulares como suelo dentro de la cueva de terreno. Funcionan (nada se hunde), pero chocan con la petición de Nina de "nada de bloques": se ven como tablas lisas.
- **Propuesta:** quitar las dos Parts y poner el suelo de terreno a `centro.Y + 0.6` (como estaba). Para que Stilgar y la mesa no se entierren, subir sus `CFrame` 0,6 studs o apoyarlos con un raycast al suelo. Si se quieren losas, varias piezas irregulares (3–4 por sala, giradas un poco y con `Slate` y `Sandstone` alternos) en vez de una tabla.

### 6. [Bajo] Capucha Fremen: comprobar la cara de perfil
- **Archivo:** `TrajeDune.luau`, capucha.
- **Riesgo:** el elipsoide mide 1,44 × ancho de la cabeza y está retrasado 0,3 × Z. De frente se ve la cara, pero de perfil puede tapar mejillas y ojos (y los Ojos de Ibad).
- **Propuesta:** probar en Studio girando la cámara 360° (prueba obligatoria de la regla 3D). Si tapa, bajar `sx` a 1,3 y retrasar a 0,36 × Z.

---

## Dos tormentas a la vez (hay que unirlas)

Ahora mismo hay dos tormentas de arena independientes:

| | Antigravity (`AmbienteCliente`) | Claude (`TormentaServidor` + `TormentaCliente`) |
|---|---|---|
| Quién decide | Cada cliente con su propio reloj (cada 165 s, 28 s) | El servidor, igual para todos (cada 210–330 s, ~65 s con aviso) |
| Qué cambia | Atmosphere (Density/Haze) y más polvo | Atmosphere, luz tintada (ColorCorrection), arena horizontal, sonido de viento, aviso en la interfaz |
| Refugios | No distingue | Sin tormenta en Sietch y Refugios |
| VR | Menos intensidad | Menos partículas y calima, cámara quieta |

**Problema:**
- Cada jugador ve una tormenta a destiempo de los demás.
- Durante la del servidor, las dos escriben en la `Atmosphere`. La de `TormentaCliente` gana porque escribe en `RenderStepped` y usa el valor más alto, así que no parpadea, pero es frágil.

**Propuesta (solo en `AmbienteCliente`, archivo de Antigravity):** que la intensidad la decida el servidor.
1. Borrar `inicioCiclo`, `periodoTormenta`, `duracionTormenta` y el cálculo de `fase`.
2. En su lugar:
   ```lua
   local servidor = workspace:GetAttribute("IntensidadTormenta")
   local intensidad = if type(servidor) == "number" then servidor else 0
   ```
3. Dejar de escribir `atm.Density` / `atm.Haze` en `AmbienteCliente`: de eso ya se encarga `TormentaCliente`, que respeta los refugios y el modo VR. Mantener solo el aumento de polvo (`emisor.Rate` y `emisor.Acceleration`) con esa `intensidad`.

Así hay una sola tormenta, sincronizada para todos, con aviso, y sin calima dentro del Sietch. Para probarla en Play sin esperar (barra de comandos de Studio, servidor):
```lua
require(game.ServerScriptService.DuneServer.TormentaServidor).lanzarAhora()
```

---

## Pendiente de la prueba en Studio
- Output sin errores al arrancar (servidor y cliente).
- Naves: subir con E cerca de un objeto (punto 1), bajarse en el aire (punto 3).
- Capucha y capa en el avatar de Nina y en los NPC Rthro (giro de 360°).
- Gusano (boca en pétalos, loma de arena), tormenta e interfaz nueva.
