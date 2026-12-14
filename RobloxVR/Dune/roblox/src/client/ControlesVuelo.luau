-- Lectura de controles de vuelo para TODAS las plataformas (PC, mando, movil y Meta Quest 3).
-- No envia nada por si solo: init.client llama a ControlesVuelo.leer() y manda el resultado
-- con ControlNave / ControlGusano como ya hace hoy (ver docs/REVISION_ANTIGRAVITY.md, punto 0).
--
--   PC ............ W/S avanzar, A/D girar, E subir, Q bajar, Shift impulso, Espacio salir
--   Mando ......... stick izq avanzar/girar, RT subir, LT bajar, pulsar stick izq impulso, A salir
--   Movil ......... joystick tactil avanzar/girar + botones en pantalla SUBIR / BAJAR / IMPULSO / SALIR
--   Quest 3 ....... stick izq avanzar/girar, stick der arriba/abajo = subir/bajar suave,
--                   gatillo der subir, gatillo izq bajar, pulsar stick izq impulso, A o X salir
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local VRService = game:GetService("VRService")

local ControlesVuelo = {}

local jugador = Players.LocalPlayer
local controlesJugador: any = nil
local tactil = { subir = false, bajar = false, impulso = false }
local salirPedido = false

local ZONA_MUERTA = 0.18

local function controles(): any
	if controlesJugador then
		return controlesJugador
	end
	local ok, modulo = pcall(function()
		local scripts = jugador:WaitForChild("PlayerScripts")
		return require(scripts:WaitForChild("PlayerModule") :: ModuleScript)
	end)
	if ok and modulo then
		controlesJugador = modulo:GetControls()
	end
	return controlesJugador
end

local function suave(v: number): number
	if math.abs(v) < ZONA_MUERTA then
		return 0
	end
	-- Curva suave: mas precision en movimientos pequenos (menos mareo en VR)
	local s = (math.abs(v) - ZONA_MUERTA) / (1 - ZONA_MUERTA)
	return math.sign(v) * s * s
end

local function boton(b: Enum.KeyCode): boolean
	return UserInputService:IsGamepadButtonDown(Enum.UserInputType.Gamepad1, b)
end

local function gatillo(b: Enum.KeyCode): number
	for _, estado in UserInputService:GetGamepadState(Enum.UserInputType.Gamepad1) do
		if estado.KeyCode == b then
			return estado.Position.Z
		end
	end
	return 0
end

local function stickDerecho(): Vector3
	for _, estado in UserInputService:GetGamepadState(Enum.UserInputType.Gamepad1) do
		if estado.KeyCode == Enum.KeyCode.Thumbstick2 then
			return estado.Position
		end
	end
	return Vector3.zero
end

-- Devuelve adelante, giro, vertical (-1..1), impulso y si se ha pedido salir (solo una vez).
function ControlesVuelo.leer(): (number, number, number, boolean, boolean)
	local tecla = function(k: Enum.KeyCode): number
		return if UserInputService:IsKeyDown(k) then 1 else 0
	end

	-- Teclado
	local adelante = tecla(Enum.KeyCode.W) - tecla(Enum.KeyCode.S)
	local giro = tecla(Enum.KeyCode.D) - tecla(Enum.KeyCode.A)
	local vertical = tecla(Enum.KeyCode.E) - tecla(Enum.KeyCode.Q)
	local impulso = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.RightShift)

	-- Joystick (mando, stick de Quest y joystick tactil) a traves del PlayerModule de Roblox
	local c = controles()
	if c and adelante == 0 and giro == 0 then
		local mv: Vector3 = c:GetMoveVector()
		adelante = suave(-mv.Z)
		giro = suave(mv.X)
	end

	-- Gatillos y stick derecho (mando y Quest)
	if UserInputService.GamepadEnabled or VRService.VREnabled then
		local sube = gatillo(Enum.KeyCode.ButtonR2)
		local baja = gatillo(Enum.KeyCode.ButtonL2)
		if boton(Enum.KeyCode.ButtonR2) then
			sube = math.max(sube, 1)
		end
		if boton(Enum.KeyCode.ButtonL2) then
			baja = math.max(baja, 1)
		end
		local v = sube - baja
		if math.abs(v) < 0.05 and VRService.VREnabled then
			v = suave(stickDerecho().Y) * 0.6 -- subir/bajar suave con el stick derecho en Quest
		end
		if math.abs(v) > math.abs(vertical) then
			vertical = v
		end
		impulso = impulso or boton(Enum.KeyCode.ButtonL3)
		if boton(Enum.KeyCode.ButtonX) then
			salirPedido = true
		end
	end

	-- Botones tactiles
	if tactil.subir then
		vertical = 1
	elseif tactil.bajar then
		vertical = -1
	end
	impulso = impulso or tactil.impulso

	local salir = salirPedido
	salirPedido = false
	return math.clamp(adelante, -1, 1), math.clamp(giro, -1, 1), math.clamp(vertical, -1, 1), impulso, salir
end

-- Botones en pantalla para movil (solo se ven con pantalla tactil y en modo nave).
local panelTactil: Frame? = nil

local function crearBotonesTactiles()
	if panelTactil or not UserInputService.TouchEnabled or VRService.VREnabled then
		return
	end
	local gui = Instance.new("ScreenGui")
	gui.Name = "ControlesVueloTactil"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 12
	gui.Parent = jugador:WaitForChild("PlayerGui")

	local panel = Instance.new("Frame")
	panel.AnchorPoint = Vector2.new(1, 1)
	panel.Position = UDim2.new(1, -24, 1, -150)
	panel.Size = UDim2.fromOffset(196, 196)
	panel.BackgroundTransparency = 1
	panel.Visible = false
	panel.Parent = gui
	panelTactil = panel

	local function crear(nombre: string, texto: string, pos: UDim2, alPulsar: (boolean) -> ())
		local b = Instance.new("TextButton")
		b.Name = nombre
		b.Size = UDim2.fromOffset(92, 92)
		b.Position = pos
		b.BackgroundColor3 = Color3.fromRGB(13, 11, 9)
		b.BackgroundTransparency = 0.3
		b.TextColor3 = Color3.fromRGB(212, 184, 140)
		b.Font = Enum.Font.Michroma
		b.TextSize = 11
		b.Text = texto
		b.AutoButtonColor = false
		b.Parent = panel
		local trazo = Instance.new("UIStroke")
		trazo.Color = Color3.fromRGB(138, 104, 66)
		trazo.Thickness = 1
		trazo.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		trazo.Parent = b
		b.InputBegan:Connect(function(e)
			if e.UserInputType == Enum.UserInputType.Touch or e.UserInputType == Enum.UserInputType.MouseButton1 then
				alPulsar(true)
				trazo.Color = Color3.fromRGB(212, 184, 140)
			end
		end)
		b.InputEnded:Connect(function(e)
			if e.UserInputType == Enum.UserInputType.Touch or e.UserInputType == Enum.UserInputType.MouseButton1 then
				alPulsar(false)
				trazo.Color = Color3.fromRGB(138, 104, 66)
			end
		end)
	end

	crear("Subir", "SUBIR", UDim2.fromOffset(104, 0), function(p)
		tactil.subir = p
	end)
	crear("Bajar", "BAJAR", UDim2.fromOffset(104, 104), function(p)
		tactil.bajar = p
	end)
	crear("Impulso", "IMPULSO", UDim2.fromOffset(0, 0), function(p)
		tactil.impulso = p
	end)
	crear("Salir", "SALIR", UDim2.fromOffset(0, 104), function(p)
		if p then
			salirPedido = true
		end
	end)
end

-- Muestra u oculta los botones tactiles (llamar al entrar/salir de una nave).
function ControlesVuelo.setModoNave(activo: boolean)
	crearBotonesTactiles()
	if panelTactil then
		panelTactil.Visible = activo
	end
	if not activo then
		tactil.subir, tactil.bajar, tactil.impulso = false, false, false
		salirPedido = false
	end
end

return ControlesVuelo
