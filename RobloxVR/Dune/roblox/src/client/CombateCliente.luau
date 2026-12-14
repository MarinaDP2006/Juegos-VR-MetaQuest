-- Controlador cliente de combate cinematografico de Dune:
-- Combo 3 golpes (clic rapido), golpe lento penetrante de escudo (mantener clic / R),
-- bloqueo y parada perfecta (clic der / B), esquiva (Q / C a pie) y Escudo Personal Holtzman (X).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local UserInputService = game:GetService("UserInputService")
local VRService = game:GetService("VRService")

local Shared = ReplicatedStorage:WaitForChild("Dune")
local Remotes = Shared:WaitForChild("Remotes")

local CombateCliente = {}

local jugador = Players.LocalPlayer
local enVehiculo = false
local sacudida = 0

type PoseCombate = {
	tipo: string, -- "ninguno" | "combo1" | "combo2" | "combo3" | "lento_carga" | "lento_golpe" | "bloqueo" | "esquiva"
	inicio: number,
	duracion: number,
}

local poseActual: PoseCombate = { tipo = "ninguno", inicio = 0, duracion = 0 }
type ArticulacionAnimable = Motor6D | AnimationConstraint

local pesoPose = 0
local manteniendoAtaque = false
local inicioPulsacionAtaque = 0
local lentoDisparadoEnPulsacion = false
local bloqueandoLocal = false
local comboVisual = 0
local ultimoComboMomento = 0

local hudCombate: Frame? = nil
local lblEscudo: TextLabel? = nil
local lblCombo: TextLabel? = nil
local lblEstado: TextLabel? = nil

-- Sonidos de combate seguros (no tocan MusicaArrakis en absoluto).
local SONIDOS_ID = {
	swing = "rbxasset://sounds/swordslash.wav",
	choque = "rbxasset://sounds/metal_clang.wav",
	parada = "rbxasset://sounds/metal_clang.wav",
	escudo_azul = "rbxasset://sounds/electronicpingshort.wav",
	penetracion_escudo = "rbxasset://sounds/bass.wav",
	impacto = "rbxasset://sounds/swordlunge.wav",
	esquiva = "rbxasset://sounds/action_footsteps_plastic.mp3",
}

local function reproducirSonido(tipo: string, posicion: Vector3?, volumen: number?, velocidad: number?)
	local id = SONIDOS_ID[tipo]
	if not id then
		return
	end
	pcall(function()
		local s = Instance.new("Sound")
		s.Name = "SfxCombate_" .. tipo
		s.SoundId = id
		s.Volume = volumen or 0.28
		s.PlaybackSpeed = velocidad or 1
		if posicion then
			local ancla = Instance.new("Part")
			ancla.Anchored = true
			ancla.CanCollide = false
			ancla.CanQuery = false
			ancla.CanTouch = false
			ancla.Transparency = 1
			ancla.Size = Vector3.one * 0.2
			ancla.Position = posicion
			ancla.Parent = workspace
			s.RollOffMaxDistance = 85
			s.Parent = ancla
			s:Play()
			s.Ended:Connect(function()
				ancla:Destroy()
			end)
			task.delay(2, function()
				if ancla.Parent then
					ancla:Destroy()
				end
			end)
		else
			s.Parent = SoundService
			s:Play()
			s.Ended:Connect(function()
				s:Destroy()
			end)
			task.delay(2, function()
				if s.Parent then
					s:Destroy()
				end
			end)
		end
	end)
end

local function obtenerArmaEquipada(): Tool?
	local personaje = jugador.Character
	if not personaje then
		return nil
	end
	for _, h in personaje:GetChildren() do
		if h:IsA("Tool") and h:GetAttribute("EsArmaCuerpoACuerpo") == true then
			return h
		end
	end
	return nil
end

local function activarEstelaArma(personaje: Model?, activar: boolean, color: Color3?)
	if not personaje then
		return
	end
	for _, d in personaje:GetDescendants() do
		if d:IsA("Trail") and d.Name == "EstelaHojaDune" then
			if color then
				d.Color = ColorSequence.new(color, Color3.new(1, 1, 1))
			end
			d.Enabled = activar
		end
	end
end

local function fijarPose(tipo: string, duracion: number)
	poseActual.tipo = tipo
	poseActual.inicio = os.clock()
	poseActual.duracion = duracion
end

local function crearMicroHUD()
	local playerGui = jugador:WaitForChild("PlayerGui")
	local existente = playerGui:FindFirstChild("HudCombateDune")
	if existente then
		existente:Destroy()
	end

	local gui = Instance.new("ScreenGui")
	gui.Name = "HudCombateDune"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 9
	gui.Parent = playerGui

	local marco = Instance.new("Frame")
	marco.Name = "BarraCombate"
	marco.AnchorPoint = Vector2.new(0.5, 1)
	marco.Position = UDim2.new(0.5, 0, 1, -46)
	marco.Size = UDim2.fromOffset(620, 44)
	marco.BackgroundColor3 = Color3.fromRGB(14, 11, 9)
	marco.BackgroundTransparency = 0.24
	marco.Visible = false
	marco.Parent = gui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 4)
	corner.Parent = marco

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(168, 132, 82)
	stroke.Thickness = 1.2
	stroke.Transparency = 0.35
	stroke.Parent = marco

	local escudoLbl = Instance.new("TextLabel")
	escudoLbl.Position = UDim2.fromOffset(12, 5)
	escudoLbl.Size = UDim2.fromOffset(210, 18)
	escudoLbl.BackgroundTransparency = 1
	escudoLbl.TextXAlignment = Enum.TextXAlignment.Left
	escudoLbl.Font = Enum.Font.Michroma
	escudoLbl.TextSize = 10
	escudoLbl.TextColor3 = Color3.fromRGB(110, 198, 255)
	escudoLbl.Text = "ESCUDO HOLTZMAN [X]"
	escudoLbl.Parent = marco

	local comboLbl = Instance.new("TextLabel")
	comboLbl.AnchorPoint = Vector2.new(0.5, 0)
	comboLbl.Position = UDim2.new(0.5, 0, 0, 5)
	comboLbl.Size = UDim2.fromOffset(140, 18)
	comboLbl.BackgroundTransparency = 1
	comboLbl.Font = Enum.Font.Michroma
	comboLbl.TextSize = 10
	comboLbl.TextColor3 = Color3.fromRGB(224, 192, 132)
	comboLbl.Text = "DUELO LISTO"
	comboLbl.Parent = marco

	local estadoLbl = Instance.new("TextLabel")
	estadoLbl.AnchorPoint = Vector2.new(1, 0)
	estadoLbl.Position = UDim2.new(1, -12, 0, 5)
	estadoLbl.Size = UDim2.fromOffset(180, 18)
	estadoLbl.BackgroundTransparency = 1
	estadoLbl.TextXAlignment = Enum.TextXAlignment.Right
	estadoLbl.Font = Enum.Font.Michroma
	estadoLbl.TextSize = 10
	estadoLbl.TextColor3 = Color3.fromRGB(230, 220, 202)
	estadoLbl.Text = ""
	estadoLbl.Parent = marco

	local ayuda = Instance.new("TextLabel")
	ayuda.Position = UDim2.fromOffset(12, 23)
	ayuda.Size = UDim2.new(1, -24, 0, 16)
	ayuda.BackgroundTransparency = 1
	ayuda.Font = Enum.Font.Gotham
	ayuda.TextSize = 11
	ayuda.TextColor3 = Color3.fromRGB(196, 184, 164)
	ayuda.Text = "Clic: Combo 3 golpes  |  Mantener Clic o [R]: Golpe lento (penetra escudo)  |  Clic Der/[B]: Bloqueo  |  [Q/C]: Esquiva"
	ayuda.Parent = marco

	hudCombate = marco
	lblEscudo = escudoLbl
	lblCombo = comboLbl
	lblEstado = estadoLbl
end

local function actualizarHUD()
	if not (hudCombate and lblEscudo and lblCombo and lblEstado) then
		return
	end
	local personaje = jugador.Character
	local arma = obtenerArmaEquipada()
	local escudoActivo = personaje ~= nil and personaje:GetAttribute("EscudoHoltzmanActivo") == true
	local visible = (not enVehiculo) and (arma ~= nil or escudoActivo)
	hudCombate.Visible = visible
	if not visible then
		return
	end

	lblEscudo.Text = if escudoActivo then "ESCUDO HOLTZMAN [X]: ACTIVO" else "ESCUDO HOLTZMAN [X]: APAGADO"
	lblEscudo.TextColor3 = if escudoActivo then Color3.fromRGB(98, 198, 255) else Color3.fromRGB(142, 134, 122)

	if os.clock() - ultimoComboMomento > 1.1 then
		comboVisual = 0
	end
	if bloqueandoLocal then
		lblCombo.Text = "GUARDIA / BLOQUEO"
		lblCombo.TextColor3 = Color3.fromRGB(255, 220, 126)
	elseif comboVisual > 0 then
		lblCombo.Text = string.format("COMBO %d/3", comboVisual)
		lblCombo.TextColor3 = Color3.fromRGB(255, 206, 118)
	else
		lblCombo.Text = if arma then string.upper(arma.Name) else "SIN ARMA EN MANO"
		lblCombo.TextColor3 = Color3.fromRGB(212, 184, 140)
	end

	if poseActual.tipo == "lento_carga" or poseActual.tipo == "lento_golpe" then
		lblEstado.Text = "HOJA LENTA PENETRANTE"
		lblEstado.TextColor3 = Color3.fromRGB(255, 110, 68)
	else
		lblEstado.Text = ""
	end
end

local function offsetsPose(tipo: string, alpha: number): (CFrame, CFrame, CFrame, CFrame)
	-- Devuelve (RightShoulder, RightElbow, LeftShoulder, Waist)
	if tipo == "bloqueo" then
		return CFrame.Angles(math.rad(56), math.rad(30), math.rad(-26)),
			CFrame.Angles(math.rad(62), 0, 0),
			CFrame.Angles(math.rad(42), math.rad(-22), math.rad(20)),
			CFrame.Angles(0, math.rad(16), 0)
	elseif tipo == "combo1" then
		local arco = math.sin(alpha * math.pi)
		return CFrame.Angles(math.rad(76 - 42 * alpha), math.rad(-26 + 72 * alpha), math.rad(34 - 84 * alpha)),
			CFrame.Angles(math.rad(28 + 18 * arco), 0, 0),
			CFrame.Angles(math.rad(18), math.rad(-10), math.rad(12)),
			CFrame.Angles(math.rad(-8 * arco), math.rad(-18 + 44 * alpha), 0)
	elseif tipo == "combo2" then
		local arco = math.sin(alpha * math.pi)
		return CFrame.Angles(math.rad(38 + 56 * alpha), math.rad(48 - 76 * alpha), math.rad(-46 + 82 * alpha)),
			CFrame.Angles(math.rad(32 + 12 * arco), 0, 0),
			CFrame.Angles(math.rad(24), math.rad(-12), math.rad(16)),
			CFrame.Angles(math.rad(-8 * arco), math.rad(24 - 48 * alpha), 0)
	elseif tipo == "combo3" then
		local estocada = math.sin(alpha * math.pi)
		return CFrame.Angles(math.rad(88 * estocada), math.rad(8), math.rad(-8)),
			CFrame.Angles(math.rad(12), 0, 0),
			CFrame.Angles(math.rad(-16 * estocada), 0, math.rad(22)),
			CFrame.Angles(math.rad(-18 * estocada), math.rad(24 * estocada), 0)
	elseif tipo == "lento_carga" then
		return CFrame.Angles(math.rad(22), math.rad(-22), math.rad(24)),
			CFrame.Angles(math.rad(48), 0, 0),
			CFrame.Angles(math.rad(26), math.rad(-14), math.rad(12)),
			CFrame.Angles(math.rad(8), math.rad(-24), 0)
	elseif tipo == "lento_golpe" then
		local avance = math.sin(math.clamp(alpha, 0, 1) * math.pi * 0.85)
		return CFrame.Angles(math.rad(88 * avance), math.rad(4), 0),
			CFrame.Angles(math.rad(8), 0, 0),
			CFrame.Angles(math.rad(-12 * avance), 0, math.rad(18)),
			CFrame.Angles(math.rad(-16 * avance), math.rad(18 * avance), 0)
	elseif tipo == "esquiva" then
		local curva = math.sin(alpha * math.pi)
		return CFrame.Angles(math.rad(34 * curva), 0, math.rad(-18 * curva)),
			CFrame.Angles(math.rad(45 * curva), 0, 0),
			CFrame.Angles(math.rad(34 * curva), 0, math.rad(18 * curva)),
			CFrame.Angles(math.rad(-22 * curva), 0, 0)
	end
	return CFrame.new(), CFrame.new(), CFrame.new(), CFrame.new()
end

local function obtenerArticulacion(personaje: Model, nombre: string): ArticulacionAnimable?
	local articulacion = personaje:FindFirstChild(nombre, true)
	if articulacion and (articulacion:IsA("AnimationConstraint") or articulacion:IsA("Motor6D")) then
		return articulacion
	end
	return nil
end

local function aplicarTransformacion(articulacion: ArticulacionAnimable?, offset: CFrame, peso: number)
	if articulacion then
		articulacion.Transform = CFrame.new():Lerp(offset, peso) * articulacion.Transform
	end
end

local function actualizarAnimacionRig(dt: number)
	local personaje = jugador.Character
	if not personaje then
		return
	end
	local animator = personaje:FindFirstChildWhichIsA("Animator", true)
	if not animator or animator.EvaluationThrottled then
		return
	end

	local rShoulder = obtenerArticulacion(personaje, "RightShoulder")
	local rElbow = obtenerArticulacion(personaje, "RightElbow")
	local lShoulder = obtenerArticulacion(personaje, "LeftShoulder")
	local lElbow = obtenerArticulacion(personaje, "LeftElbow")
	local waist = obtenerArticulacion(personaje, "Waist")
	local lHip = obtenerArticulacion(personaje, "LeftHip")
	local rHip = obtenerArticulacion(personaje, "RightHip")
	local lKnee = obtenerArticulacion(personaje, "LeftKnee")
	local rKnee = obtenerArticulacion(personaje, "RightKnee")

	local montandoGusano = personaje:GetAttribute("MontandoGusano") == true
	if montandoGusano then
		local giro = tonumber(personaje:GetAttribute("GiroGusano")) or 0
		local incl = math.rad(-giro * 18)
		pesoPose += (1 - pesoPose) * math.clamp(dt * 12, 0, 1)
		local posesMonta = {
			{ m = waist, off = CFrame.Angles(math.rad(-26), math.rad(14), incl) },
			{ m = rShoulder, off = CFrame.Angles(math.rad(66), math.rad(-10), math.rad(-14)) },
			{ m = lShoulder, off = CFrame.Angles(math.rad(66), math.rad(10), math.rad(14)) },
			{ m = rElbow, off = CFrame.Angles(math.rad(38), 0, 0) },
			{ m = lElbow, off = CFrame.Angles(math.rad(38), 0, 0) },
			{ m = lHip, off = CFrame.Angles(math.rad(36), 0, 0) },
			{ m = rHip, off = CFrame.Angles(math.rad(18), 0, 0) },
			{ m = lKnee, off = CFrame.Angles(math.rad(-42), 0, 0) },
			{ m = rKnee, off = CFrame.Angles(math.rad(-26), 0, 0) },
		}
		for _, par in posesMonta do
			aplicarTransformacion(par.m, par.off, pesoPose)
		end
		return
	end

	local ahora = os.clock()
	if poseActual.tipo ~= "ninguno" and poseActual.duracion > 0 and (ahora - poseActual.inicio) >= poseActual.duracion then
		poseActual.tipo = if bloqueandoLocal then "bloqueo" else "ninguno"
	elseif poseActual.tipo == "ninguno" and bloqueandoLocal then
		poseActual.tipo = "bloqueo"
	end

	local tipo = poseActual.tipo
	local alpha = if poseActual.duracion > 0 then math.clamp((ahora - poseActual.inicio) / poseActual.duracion, 0, 1) else 1
	local offRS, offRE, offLS, offW = offsetsPose(tipo, alpha)
	local pesoObjetivo = if tipo == "ninguno" then 0 else 1
	pesoPose += (pesoObjetivo - pesoPose) * math.clamp(dt * (if pesoObjetivo == 0 then 14 else 22), 0, 1)

	local pares = {
		{ m = rShoulder, off = offRS },
		{ m = rElbow, off = offRE },
		{ m = lShoulder, off = offLS },
		{ m = lElbow, off = CFrame.new() },
		{ m = waist, off = offW },
		{ m = lHip, off = CFrame.new() },
		{ m = rHip, off = CFrame.new() },
		{ m = lKnee, off = CFrame.new() },
		{ m = rKnee, off = CFrame.new() },
	}
	for _, par in pares do
		aplicarTransformacion(par.m, par.off, pesoPose)
	end
end

local function obtenerDireccionEsquiva(): Vector3
	local cam = workspace.CurrentCamera
	local personaje = jugador.Character
	local raiz = personaje and personaje:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not (cam and raiz) then
		return Vector3.new(0, 0, -1)
	end
	local forward = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
	if forward.Magnitude < 0.05 then
		forward = Vector3.new(raiz.CFrame.LookVector.X, 0, raiz.CFrame.LookVector.Z)
	end
	forward = forward.Unit
	local right = Vector3.new(-forward.Z, 0, forward.X)

	local v = Vector3.zero
	if UserInputService:IsKeyDown(Enum.KeyCode.W) then v += forward end
	if UserInputService:IsKeyDown(Enum.KeyCode.S) then v -= forward end
	if UserInputService:IsKeyDown(Enum.KeyCode.D) then v += right end
	if UserInputService:IsKeyDown(Enum.KeyCode.A) then v -= right end
	if v.Magnitude < 0.05 then
		return -Vector3.new(raiz.CFrame.LookVector.X, 0, raiz.CFrame.LookVector.Z).Unit
	end
	return v.Unit
end

function CombateCliente.setEnVehiculo(activo: boolean)
	enVehiculo = activo
	if activo and bloqueandoLocal then
		bloqueandoLocal = false
		local accionRemote = Remotes:FindFirstChild("AccionCombate") :: RemoteEvent?
		if accionRemote then
			accionRemote:FireServer({ accion = "bloqueo", activo = false })
		end
	end
end

function CombateCliente.start()
	local accionCombate = Remotes:WaitForChild("AccionCombate") :: RemoteEvent
	local eventoCombate = Remotes:WaitForChild("EventoCombate") :: RemoteEvent

	crearMicroHUD()

	local function dispararAtaque(esLento: boolean)
		if enVehiculo or not obtenerArmaEquipada() then
			return
		end
		if bloqueandoLocal then
			bloqueandoLocal = false
			accionCombate:FireServer({ accion = "bloqueo", activo = false })
		end
		if esLento then
			fijarPose("lento_carga", 0.28)
			task.delay(0.24, function()
				if poseActual.tipo == "lento_carga" then
					fijarPose("lento_golpe", 0.42)
				end
			end)
			accionCombate:FireServer({ accion = "ataque_lento" })
		else
			local ahora = os.clock()
			comboVisual = if (ahora - ultimoComboMomento) <= 0.95 then ((comboVisual % 3) + 1) else 1
			ultimoComboMomento = ahora
			fijarPose("combo" .. tostring(comboVisual), 0.30)
			accionCombate:FireServer({ accion = "ataque_rapido" })
		end
	end

	local function fijarBloqueo(activo: boolean)
		if activo and (enVehiculo or not obtenerArmaEquipada()) then
			return
		end
		if bloqueandoLocal == activo then
			return
		end
		bloqueandoLocal = activo
		if activo then
			fijarPose("bloqueo", 0)
		elseif poseActual.tipo == "bloqueo" then
			poseActual.tipo = "ninguno"
		end
		accionCombate:FireServer({ accion = "bloqueo", activo = activo })
	end

	UserInputService.InputBegan:Connect(function(entrada, procesada)
		if procesada then
			return
		end
		if entrada.KeyCode == Enum.KeyCode.X then
			if not enVehiculo then
				accionCombate:FireServer({ accion = "alternar_escudo" })
			end
			return
		end

		if enVehiculo then
			return
		end

		if entrada.KeyCode == Enum.KeyCode.Q or entrada.KeyCode == Enum.KeyCode.C then
			fijarBloqueo(false)
			fijarPose("esquiva", 0.30)
			accionCombate:FireServer({ accion = "esquiva", direccion = obtenerDireccionEsquiva() })
			return
		end

		if not obtenerArmaEquipada() then
			return
		end

		if entrada.UserInputType == Enum.UserInputType.MouseButton1 or entrada.KeyCode == Enum.KeyCode.ButtonR2 then
			manteniendoAtaque = true
			inicioPulsacionAtaque = os.clock()
			lentoDisparadoEnPulsacion = false
			-- Si mantiene pulsado >= 0.28s, ejecuta automaticamente el golpe lento penetrante
			task.delay(0.28, function()
				if manteniendoAtaque and not lentoDisparadoEnPulsacion and (os.clock() - inicioPulsacionAtaque) >= 0.26 then
					lentoDisparadoEnPulsacion = true
					dispararAtaque(true)
				end
			end)
		elseif entrada.KeyCode == Enum.KeyCode.R then
			dispararAtaque(true)
		elseif entrada.UserInputType == Enum.UserInputType.MouseButton2 or entrada.KeyCode == Enum.KeyCode.B or entrada.KeyCode == Enum.KeyCode.ButtonL2 then
			fijarBloqueo(true)
		end
	end)

	UserInputService.InputEnded:Connect(function(entrada)
		if entrada.UserInputType == Enum.UserInputType.MouseButton1 or entrada.KeyCode == Enum.KeyCode.ButtonR2 then
			if manteniendoAtaque and not lentoDisparadoEnPulsacion then
				dispararAtaque(false)
			end
			manteniendoAtaque = false
		elseif entrada.UserInputType == Enum.UserInputType.MouseButton2 or entrada.KeyCode == Enum.KeyCode.B or entrada.KeyCode == Enum.KeyCode.ButtonL2 then
			fijarBloqueo(false)
		end
	end)

	-- Eventos visuales y sonoros enviados por el servidor
	eventoCombate.OnClientEvent:Connect(function(datos)
		if type(datos) ~= "table" then
			return
		end
		local tipo = tostring(datos.tipo or "")
		local pos = if typeof(datos.posicion) == "Vector3" then datos.posicion else nil
		local atacante = if typeof(datos.atacante) == "Instance" and datos.atacante:IsA("Model") then datos.atacante else nil

		if tipo == "swing" then
			local esLento = datos.esLento == true
			local colorEstela = if esLento then Color3.fromRGB(255, 112, 56) else Color3.fromRGB(218, 232, 255)
			activarEstelaArma(atacante, true, colorEstela)
			reproducirSonido("swing", pos, 0.24, if esLento then 0.72 else 1.15)
			task.delay(if esLento then 0.45 else 0.28, function()
				activarEstelaArma(atacante, false)
			end)
		elseif tipo == "choque" then
			reproducirSonido("choque", pos, 0.34, 1.05)
			sacudida = math.max(sacudida, 0.32)
		elseif tipo == "parada" then
			reproducirSonido("parada", pos, 0.38, 1.3)
			sacudida = math.max(sacudida, 0.55)
		elseif tipo == "escudo_azul" then
			reproducirSonido("escudo_azul", pos, 0.32, 1.35)
			sacudida = math.max(sacudida, 0.24)
		elseif tipo == "penetracion_escudo" then
			reproducirSonido("penetracion_escudo", pos, 0.36, 0.65)
			sacudida = math.max(sacudida, 0.62)
		elseif tipo == "impacto" then
			reproducirSonido("impacto", pos, 0.30, 1.0)
			sacudida = math.max(sacudida, 0.28)
		elseif tipo == "esquiva" then
			reproducirSonido("esquiva", pos, 0.24, 1.25)
		end
	end)

	jugador.CharacterAdded:Connect(function()
		pesoPose = 0
		bloqueandoLocal = false
		manteniendoAtaque = false
		poseActual.tipo = "ninguno"
	end)

	RunService.PreSimulation:Connect(function(dt)
		actualizarAnimacionRig(dt)
	end)

	RunService.RenderStepped:Connect(function(dt)
		actualizarHUD()

		-- Micro-sacudida cinematografica solo en PC (nunca en Quest VR para evitar mareo)
		if sacudida > 0.01 then
			local cam = workspace.CurrentCamera
			if cam and not VRService.VREnabled then
				local rx = (math.random() - 0.5) * sacudida * 0.35
				local ry = (math.random() - 0.5) * sacudida * 0.35
				cam.CFrame = cam.CFrame * CFrame.new(rx, ry, 0)
			end
			sacudida = math.max(0, sacudida - dt * 2.4)
		end
	end)
end

return CombateCliente
