-- Cliente de Marvel VR (TVA): manos, TemPad, pedestales y avatar oculto.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")
local VRService = game:GetService("VRService")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Marvel")
local Config = require(Shared:WaitForChild("Config"))
local Remotes = Shared:WaitForChild("Remotes")
local SelectHero = Remotes:WaitForChild("SelectHero") :: RemoteEvent
local SaveGame = Remotes:WaitForChild("SaveGame") :: RemoteEvent
local SaveResult = Remotes:WaitForChild("SaveResult") :: RemoteEvent

local Hands = require(script:WaitForChild("Hands"))
local TemPad = require(script:WaitForChild("TemPad"))
local Driving = require(script:WaitForChild("Driving"))
local Ambiente = require(script:WaitForChild("Ambiente"))

local player = Players.LocalPlayer
player.CameraMode = Enum.CameraMode.LockFirstPerson

-- Quitar los mandos y el láser por defecto de Roblox VR: queremos nuestras manos.
local function setCore(name: string, value: any)
	for _ = 1, 10 do
		if pcall(function()
			StarterGui:SetCore(name, value)
		end) then
			return
		end
		task.wait(0.5)
	end
end
if VRService.VREnabled then
	task.spawn(setCore, "VREnableControllerModels", false)
	task.spawn(setCore, "VRLaserPointerMode", 0)
end

local hands = Hands.new()
Driving.start(Hands.rumble)
Ambiente.start() -- cielo y luz según la zona (TVA, Nueva York, Wakanda)
local tempad = TemPad.new(hands.folder)

local function refreshHero()
	local hero = Config.HeroById[player:GetAttribute("Hero") or ""]
	tempad:setHero(hero)
	hands:setHero(hero)
end
player:GetAttributeChangedSignal("Hero"):Connect(refreshHero)
refreshHero()

SaveResult.OnClientEvent:Connect(function(ok: boolean, message: string)
	tempad:setStatus(message, ok)
	Hands.rumble("Right", ok and 0.4 or 0.8, 0.1)
end)

-- Avatar invisible para el propio jugador (solo se ven las manos)
local function hideCharacter()
	local char = player.Character
	if not char then
		return
	end
	for _, d in char:GetDescendants() do
		if d:IsA("BasePart") then
			d.LocalTransparencyModifier = 1
		end
	end
end

-- Botones físicos: se pulsan tocándolos con la punta del índice
local pressCooldown: { [Instance]: number } = {}
local function touching(part: BasePart, point: Vector3): boolean
	local p = part.CFrame:PointToObjectSpace(point)
	local h = part.Size / 2 + Vector3.one * Config.Hand.PressRadius
	return math.abs(p.X) <= h.X and math.abs(p.Y) <= h.Y and math.abs(p.Z) <= h.Z
end

local function press(button: BasePart, side: string)
	local now = os.clock()
	if (pressCooldown[button] or 0) > now - 1 then
		return
	end
	pressCooldown[button] = now
	Hands.rumble(side, 0.6, 0.08)
	if button == tempad.saveButton then
		tempad:setStatus("Guardando…", true)
		SaveGame:FireServer()
	else
		local heroId = button:GetAttribute("HeroId")
		if heroId then
			SelectHero:FireServer(heroId)
		end
	end
end

local function checkPresses()
	local tips = { { hands.right.indexTip, "Right" }, { hands.left.indexTip, "Left" } }
	for _, button in CollectionService:GetTagged("HeroButton") do
		for _, tip in tips do
			if touching(button, tip[1]) then
				press(button, tip[2])
			end
		end
	end
	-- El botón Guardar está en la muñeca izquierda: solo lo pulsa la derecha
	if tempad.visible and touching(tempad.saveButton, hands.right.indexTip) then
		press(tempad.saveButton, "Right")
	end
end

-- Controles: VR (Y = TemPad) y escritorio para probar en Studio sin visor
-- (clic en un pedestal = elegir, E = coger/soltar, Tab = TemPad, G = guardar).
local mouse = player:GetMouse()
UserInputService.InputBegan:Connect(function(input, processed)
	if processed then
		return
	end
	if input.KeyCode == Enum.KeyCode.ButtonY or input.KeyCode == Enum.KeyCode.Tab then
		tempad:toggle()
	elseif not VRService.VREnabled then
		if input.KeyCode == Enum.KeyCode.E then
			hands.desktopGrab = not hands.desktopGrab
		elseif input.KeyCode == Enum.KeyCode.G then
			press(tempad.saveButton, "Right")
		elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
			local target = mouse.Target
			if target and CollectionService:HasTag(target, "HeroButton") then
				press(target, "Right")
			end
		end
	end
end)

RunService:BindToRenderStep("MarvelHands", Enum.RenderPriority.Camera.Value + 1, function(dt)
	hideCharacter()
	hands:update(dt)
	local leftCF = hands.left.cframe
	if not VRService.VREnabled then
		leftCF = leftCF * CFrame.new(0.2, 0.25, 0) * CFrame.Angles(math.rad(65), 0, 0)
	end
	tempad:update(leftCF)
	checkPresses()
end)

print("[Marvel] TVA lista. VR:", VRService.VREnabled)
