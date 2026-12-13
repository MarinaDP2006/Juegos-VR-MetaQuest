-- Cliente de Dune: por defecto 100% en 3a persona en PC; modo VR (1a persona + manos robot) activable en Ajustes.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")
local VRService = game:GetService("VRService")

local Shared = ReplicatedStorage:WaitForChild("Dune")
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

local ManosRobot = require(script:WaitForChild("ManosRobot"))
local InterfazDune = require(script:WaitForChild("InterfazDune"))

local manos = ManosRobot.new()
local modoVR = false

-- Cambia entre 3a persona (por defecto en PC) y Modo VR en 1a persona con manos robot.
local function aplicarModoVista(activarVR: boolean)
	modoVR = activarVR
	player:SetAttribute("ModoVR", activarVR)
	manos:setModoVR(activarVR)

	if activarVR then
		player.CameraMinZoomDistance = 0.5
		player.CameraMode = Enum.CameraMode.LockFirstPerson
		aplicarTransparenciaAvatar(1)
		if VRService.VREnabled then
			task.spawn(configurarCore, "VREnableControllerModels", false)
			task.spawn(configurarCore, "VRLaserPointerMode", 0)
		end
	else
		player.CameraMode = Enum.CameraMode.Classic
		player.CameraMinZoomDistance = 6
		player.CameraMaxZoomDistance = 28
		aplicarTransparenciaAvatar(0)
	end
end

-- Arranque por defecto en 3a persona (no en VR hasta que se active en Ajustes).
aplicarModoVista(false)
InterfazDune.start(manos, aplicarModoVista)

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

print("[Dune] Cliente listo (3a persona por defecto; Modo VR disponible en Ajustes). Visor detectado:", VRService.VREnabled)
