-- Cliente de Dune: 100% en 3a persona en PC; Modo VR (1a persona + manos robot) SOLO disponible en Roblox VR (Meta Quest).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")
local VRService = game:GetService("VRService")

local Shared = ReplicatedStorage:WaitForChild("Dune")
local Config = require(Shared:WaitForChild("Config"))
local Remotes = Shared:WaitForChild("Remotes")
local GuardarPartida = Remotes:WaitForChild("GuardarPartida") :: RemoteEvent

local player = Players.LocalPlayer

local function configurarCore(nombre: string, valor: any)
	for _ = 1, 10 do
		if pcall(function()
			StarterGui:SetCore(nombre, valor)
		end) then
			return
		end
		task.wait(0.5)
	end
end

local function aplicarTransparenciaAvatar(valor: number)
	local personaje = player.Character
	if not personaje then
		return
	end
	for _, descendiente in personaje:GetDescendants() do
		if descendiente:IsA("BasePart") then
			descendiente.LocalTransparencyModifier = valor
		end
	end
end

-- Controlador de musica (se activa automaticamente al poner el SoundId en Config.Musica.TemaPrincipalId).
local musicaAmbiente = Instance.new("Sound")
musicaAmbiente.Name = "MusicaArrakis"
musicaAmbiente.Looped = true
musicaAmbiente.Volume = Config.Musica.VolumenInicial
musicaAmbiente.Parent = SoundService
if Config.Musica.TemaPrincipalId ~= "" then
	musicaAmbiente.SoundId = Config.Musica.TemaPrincipalId
	musicaAmbiente:Play()
end

local function cambiarVolumenMusica(volumen: number)
	musicaAmbiente.Volume = math.clamp(volumen, 0, 1)
	if musicaAmbiente.SoundId ~= "" then
		if volumen <= 0 then
			musicaAmbiente:Pause()
		elseif not musicaAmbiente.IsPlaying then
			musicaAmbiente:Play()
		end
	end
end

local ManosRobot = require(script:WaitForChild("ManosRobot"))
local InterfazDune = require(script:WaitForChild("InterfazDune"))

local manos = ManosRobot.new()
local modoVR = false

-- En PC siempre 3a persona. El Modo VR solo se habilita si el jugador entra desde Roblox VR (Meta Quest).
local function aplicarModoVista(activarVR: boolean)
	if activarVR and not VRService.VREnabled then
		activarVR = false
	end
	modoVR = activarVR
	player:SetAttribute("ModoVR", activarVR)
	manos:setModoVR(activarVR)

	if activarVR then
		player.CameraMinZoomDistance = 0.5
		player.CameraMode = Enum.CameraMode.LockFirstPerson
		aplicarTransparenciaAvatar(1)
		task.spawn(configurarCore, "VREnableControllerModels", false)
		task.spawn(configurarCore, "VRLaserPointerMode", 0)
	else
		player.CameraMode = Enum.CameraMode.Classic
		player.CameraMinZoomDistance = 6
		player.CameraMaxZoomDistance = 28
		aplicarTransparenciaAvatar(0)
	end
end

-- Arranque por defecto en 3a persona (tambien al entrar con visor, hasta que el usuario lo active en Ajustes).
aplicarModoVista(false)
InterfazDune.start(manos, {
	esRobloxVR = VRService.VREnabled,
	alCambiarModoVR = aplicarModoVista,
	alCambiarVolumen = cambiarVolumenMusica,
})

local corriendo = false

local function aplicarVelocidad(correr: boolean)
	corriendo = correr
	local personaje = player.Character
	local humanoide = personaje and personaje:FindFirstChildOfClass("Humanoid")
	if humanoide then
		humanoide.WalkSpeed = correr and 18 or 10
	end
end

UserInputService.InputBegan:Connect(function(entrada, procesada)
	if procesada then
		return
	end
	if not (modoVR and VRService.VREnabled) then
		if entrada.KeyCode == Enum.KeyCode.E then
			manos:alternarAgarreEscritorio()
		elseif entrada.KeyCode == Enum.KeyCode.LeftShift then
			aplicarVelocidad(true)
		elseif entrada.KeyCode == Enum.KeyCode.G then
			GuardarPartida:FireServer()
		end
	elseif entrada.KeyCode == Enum.KeyCode.ButtonL3 then
		aplicarVelocidad(true)
	end
end)

UserInputService.InputEnded:Connect(function(entrada)
	if entrada.KeyCode == Enum.KeyCode.LeftShift then
		aplicarVelocidad(false)
	elseif entrada.KeyCode == Enum.KeyCode.ButtonL3 then
		aplicarVelocidad(false)
	end
end)

player.CharacterAdded:Connect(function()
	task.defer(function()
		aplicarVelocidad(corriendo)
		aplicarTransparenciaAvatar(modoVR and 1 or 0)
	end)
end)

RunService:BindToRenderStep("DuneManosRobot", Enum.RenderPriority.Camera.Value + 1, function(dt)
	if modoVR then
		aplicarTransparenciaAvatar(1)
	end
	manos:update(dt)
end)

print("[Dune] Cliente listo (3a persona en PC; Modo VR solo en Roblox VR/Quest). VR detectado:", VRService.VREnabled)
