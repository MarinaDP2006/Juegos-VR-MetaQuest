-- Cliente de Dune VR: manos robot, agarre, interfaz de campana y movimiento normal/VR.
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
player.CameraMode = Enum.CameraMode.LockFirstPerson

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

if VRService.VREnabled then
	task.spawn(configurarCore, "VREnableControllerModels", false)
	task.spawn(configurarCore, "VRLaserPointerMode", 0)
end

local ManosRobot = require(script:WaitForChild("ManosRobot"))
local InterfazDune = require(script:WaitForChild("InterfazDune"))

local manos = ManosRobot.new()
InterfazDune.start(manos)

local function ocultarAvatar()
	local personaje = player.Character
	if not personaje then
		return
	end
	for _, descendiente in personaje:GetDescendants() do
		if descendiente:IsA("BasePart") then
			descendiente.LocalTransparencyModifier = 1
		end
	end
end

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
	if not VRService.VREnabled then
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
	end)
end)

RunService:BindToRenderStep("DuneManosRobot", Enum.RenderPriority.Camera.Value + 1, function(dt)
	ocultarAvatar()
	manos:update(dt)
end)

print("[Dune] Cliente listo (manos robot, interfaz y campana). VR:", VRService.VREnabled)
