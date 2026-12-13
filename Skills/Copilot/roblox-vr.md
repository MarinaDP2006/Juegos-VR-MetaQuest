# Roblox VR (Copilot)

Lo técnico que necesita Copilot para su papel.

- Rojo: `default.project.json` del juego; `src/client` → StarterPlayerScripts, `src/server` → ServerScriptService, `src/shared` → ReplicatedStorage.
- VR: `VRService`, `VRService:GetUserCFrame(Enum.UserCFrame.LeftHand/RightHand)`; agarre con `AlignPosition`/`AlignOrientation`; el servidor valida cada agarre.
- Comodidad: movimiento suave con joystick, giro por saltos, viñeta al moverse; sin balanceo de cámara.
- Guardado con `DataStoreService` (reintentos, `BindToClose`). Compras con `MarketplaceService` (`ProcessReceipt` idempotente, validado en el servidor); IDs en `src/shared/PreciosRobux.luau`.
- Rendimiento Quest 3: `StreamingEnabled`, LOD de mallas, pocas `PointLight` con sombra, nada de `Instance.new` en cada frame.
- Siempre: modo normal (ratón y teclado) además de VR, manos VR, agarre físico, NPC < 30, guardado, misiones 10-15 por campaña, rendimiento Quest 3.
