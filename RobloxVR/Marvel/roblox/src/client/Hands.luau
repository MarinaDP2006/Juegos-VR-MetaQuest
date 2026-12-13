-- Manos articuladas en primera persona (estilo First Hand), sin avatar de Roblox.
-- VR: siguen a los mandos de Quest; gatillo dobla el índice, empuñadura el resto.
-- Escritorio (probar en Studio sin visor): las manos van delante de la cámara.
local VRService = game:GetService("VRService")
local UserInputService = game:GetService("UserInputService")
local HapticService = game:GetService("HapticService")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Marvel")
local Config = require(Shared:WaitForChild("Config"))
local Remotes = Shared:WaitForChild("Remotes")
local RequestGrab = Remotes:WaitForChild("RequestGrab") :: RemoteEvent
local Release = Remotes:WaitForChild("Release") :: RemoteEvent

local Hands = {}
Hands.__index = Hands

-- Medidas de la mano en studs (≈ mano adulta a escala de Roblox)
local PALM = Vector3.new(0.34, 0.11, 0.36)
local FINGER_W = 0.075
local FINGERS = {
	-- desplazamiento X desde el centro de la palma, longitudes de las 3 falanges
	{ name = "Indice", x = 0.12, lens = { 0.15, 0.1, 0.08 } },
	{ name = "Corazon", x = 0.04, lens = { 0.17, 0.11, 0.08 } },
	{ name = "Anular", x = -0.04, lens = { 0.16, 0.1, 0.08 } },
	{ name = "Menique", x = -0.12, lens = { 0.12, 0.08, 0.07 } },
}
local CURL_ANGLES = { math.rad(70), math.rad(90), math.rad(60) }

local function newPart(name: string, size: Vector3, color: Color3, parent: Instance): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.Color = color
	p.Material = Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Parent = parent
	return p
end

local function rumble(side: string, strength: number, duration: number)
	local motor = side == "Right" and Enum.VibrationMotor.RightHand or Enum.VibrationMotor.LeftHand
	local ok, supported = pcall(function()
		return HapticService:IsMotorSupported(Enum.UserInputType.Gamepad1, motor)
	end)
	if not (ok and supported) then
		return
	end
	HapticService:SetMotor(Enum.UserInputType.Gamepad1, motor, strength)
	task.delay(duration, function()
		HapticService:SetMotor(Enum.UserInputType.Gamepad1, motor, 0)
	end)
end
Hands.rumble = rumble

type Hand = {
	side: string,
	sign: number,
	model: Model,
	palm: Part,
	segments: { { part: Part, finger: number, index: number } },
	thumb: { Part },
	curlIndex: number,
	curlGrip: number,
	gripDown: boolean,
	cframe: CFrame,
	lastPos: Vector3,
	velocity: Vector3,
	held: BasePart?,
	holdOffset: CFrame?,
	align: { Instance }?,
	indexTip: Vector3,
}

local function buildHand(side: string, folder: Instance): Hand
	local sign = side == "Right" and 1 or -1
	local model = Instance.new("Model")
	model.Name = "Mano" .. side
	model.Parent = folder
	local color = Config.Hand.GloveColor
	local palm = newPart("Palma", PALM, color, model)
	local segments = {}
	for fi, f in FINGERS do
		for si, len in f.lens do
			local seg = newPart(f.name .. si, Vector3.new(FINGER_W, FINGER_W, len), color, model)
			table.insert(segments, { part = seg, finger = fi, index = si })
		end
	end
	local thumb = {
		newPart("Pulgar1", Vector3.new(0.085, 0.085, 0.13), color, model),
		newPart("Pulgar2", Vector3.new(0.08, 0.08, 0.1), color, model),
	}
	-- Detalle: banda de color en la muñeca (se tiñe con el color del héroe)
	local band = newPart("Muneca", Vector3.new(PALM.X - 0.02, PALM.Y + 0.01, 0.05), Color3.fromRGB(200, 150, 60), model)
	band.Material = Enum.Material.Metal
	-- Línea de energía en los nudillos (solo héroes con poderes)
	local knuckles = newPart("Nudillos", Vector3.new(PALM.X - 0.04, 0.02, 0.03), Color3.new(1, 1, 1), model)
	knuckles.Material = Enum.Material.Neon
	knuckles.Transparency = 1
	return {
		side = side,
		sign = sign,
		model = model,
		palm = palm,
		segments = segments,
		thumb = thumb,
		curlIndex = 0,
		curlGrip = 0,
		gripDown = false,
		cframe = CFrame.new(),
		lastPos = Vector3.zero,
		velocity = Vector3.zero,
		held = nil,
		holdOffset = nil,
		align = nil,
		indexTip = Vector3.zero,
	}
end

function Hands.new()
	local self = setmetatable({}, Hands)
	local folder = Instance.new("Folder")
	folder.Name = "ManosLocales"
	folder.Parent = workspace.CurrentCamera
	self.folder = folder
	self.right = buildHand("Right", folder)
	self.left = buildHand("Left", folder)
	self.vr = VRService.VREnabled
	self.desktopGrab = false
	return self
end

-- Aplica el estilo de guante del héroe: color y material del guante, muñequera
-- de acento y, si tiene poderes, una línea brillante en los nudillos.
function Hands:setHero(hero: any?)
	local glove = hero and hero.glove
	for _, hand in { self.right, self.left } do
		for _, p in hand.model:GetChildren() do
			if p:IsA("BasePart") then
				if p.Name == "Muneca" then
					p.Color = glove and glove.accent or Color3.fromRGB(200, 150, 60)
					p.Material = glove and glove.accentMaterial or Enum.Material.Metal
				elseif p.Name == "Nudillos" then
					p.Transparency = (glove and glove.glow) and 0 or 1
					p.Color = glove and glove.glow or Color3.new(1, 1, 1)
				else
					p.Color = glove and glove.color or Config.Hand.GloveColor
					p.Material = glove and glove.material or Enum.Material.SmoothPlastic
				end
			end
		end
	end
end

-- Lee gatillo (analógico) y empuñadura de un mando de Quest.
local function readController(side: string): (number, boolean)
	local triggerKey = side == "Right" and Enum.KeyCode.ButtonR2 or Enum.KeyCode.ButtonL2
	local gripKey = side == "Right" and Enum.KeyCode.ButtonR1 or Enum.KeyCode.ButtonL1
	local trigger, grip = 0, false
	for _, input in UserInputService:GetGamepadState(Enum.UserInputType.Gamepad1) do
		if input.KeyCode == triggerKey then
			trigger = math.clamp(input.Position.Z, 0, 1)
		elseif input.KeyCode == gripKey then
			grip = input.UserInputState == Enum.UserInputState.Begin or input.Position.Z > 0.5
		end
	end
	return trigger, grip
end

-- Posición de la mano en el mundo
function Hands:_handCFrame(hand: Hand): CFrame
	local camera = workspace.CurrentCamera
	if self.vr then
		local uc = hand.side == "Right" and Enum.UserCFrame.RightHand or Enum.UserCFrame.LeftHand
		local raw = VRService:GetUserCFrame(uc)
		local scaled = raw.Rotation + raw.Position * camera.HeadScale
		local roll = hand.side == "Right" and Config.Hand.RollRight or Config.Hand.RollLeft
		return camera.CFrame * scaled * CFrame.Angles(math.rad(Config.Hand.Pitch), 0, math.rad(roll))
	end
	-- Escritorio: manos delante de la cámara, palmas hacia abajo
	local offset = hand.side == "Right" and Vector3.new(0.6, -0.6, -2.1) or Vector3.new(-0.6, -0.6, -2.1)
	return camera.CFrame * CFrame.new(offset) * CFrame.Angles(math.rad(-10), 0, 0)
end

local function pose(hand: Hand, base: CFrame)
	local parts, cfs = {}, {}
	local function put(p: BasePart, cf: CFrame)
		table.insert(parts, p)
		table.insert(cfs, cf)
	end
	put(hand.palm, base)
	put(hand.model:FindFirstChild("Muneca") :: BasePart, base * CFrame.new(0, 0, PALM.Z / 2 + 0.05))
	put(hand.model:FindFirstChild("Nudillos") :: BasePart, base * CFrame.new(0, PALM.Y / 2 + 0.005, -PALM.Z / 2 + 0.03))
	-- Dedos: cadena de 3 falanges; el ángulo de cada una depende del curl
	local joints = {}
	for fi, f in FINGERS do
		-- Mano derecha con la palma hacia abajo: el índice y el pulgar quedan hacia -X
		joints[fi] = base * CFrame.new(-f.x * hand.sign, 0, -PALM.Z / 2)
	end
	for _, s in hand.segments do
		local curl = s.finger == 1 and hand.curlIndex or hand.curlGrip
		local len = FINGERS[s.finger].lens[s.index]
		local j = joints[s.finger] * CFrame.Angles(-curl * CURL_ANGLES[s.index], 0, 0)
		put(s.part, j * CFrame.new(0, 0, -len / 2))
		joints[s.finger] = j * CFrame.new(0, 0, -len)
		if s.finger == 1 and s.index == 3 then
			hand.indexTip = joints[1].Position
		end
	end
	-- Pulgar: sale del lateral de la palma y se cierra hacia ella
	local thumbCurl = math.max(hand.curlIndex, hand.curlGrip) * 0.8
	local tj = base * CFrame.new(-PALM.X / 2 * hand.sign, -0.02, 0.04) * CFrame.Angles(0, math.rad(35) * hand.sign, 0)
	tj = tj * CFrame.Angles(-thumbCurl * math.rad(30), -thumbCurl * math.rad(45) * hand.sign, 0)
	put(hand.thumb[1], tj * CFrame.new(0, 0, -0.065))
	tj = tj * CFrame.new(0, 0, -0.13) * CFrame.Angles(0, -thumbCurl * math.rad(40) * hand.sign, 0)
	put(hand.thumb[2], tj * CFrame.new(0, 0, -0.05))
	workspace:BulkMoveTo(parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
end

-- ===== Agarrar y soltar =====
local function nearestGrabbable(pos: Vector3, reach: number): BasePart?
	local best, bestDist = nil, reach
	for _, obj in CollectionService:GetTagged("Grabbable") do
		if obj:IsA("BasePart") and not obj.Anchored and obj:IsDescendantOf(workspace) then
			local localPos = obj.CFrame:PointToObjectSpace(pos)
			local half = obj.Size / 2
			local clamped = Vector3.new(
				math.clamp(localPos.X, -half.X, half.X),
				math.clamp(localPos.Y, -half.Y, half.Y),
				math.clamp(localPos.Z, -half.Z, half.Z)
			)
			local d = (localPos - clamped).Magnitude -- distancia a la superficie, no al centro
			local holder = obj:GetAttribute("HeldBy")
			if d < bestDist and (holder == nil or holder == game:GetService("Players").LocalPlayer.UserId) then
				best, bestDist = obj, d
			end
		end
	end
	return best
end

function Hands:_grab(hand: Hand)
	local reach = self.vr and Config.Hand.Reach or Config.Hand.DesktopReach
	local target = nearestGrabbable(hand.cframe.Position, reach)
	if not target then
		return
	end
	-- Si la otra mano lo tenía, lo suelta (pasar objetos de una mano a otra)
	for _, other in { self.right, self.left } do
		if other ~= hand and other.held == target then
			self:_release(other, false)
		end
	end
	RequestGrab:FireServer(target)
	hand.held = target
	hand.holdOffset = if self.vr then hand.cframe:ToObjectSpace(target.CFrame) else CFrame.new(0, -0.25, -0.4)
	local att = Instance.new("Attachment")
	att.Name = "AgarreMano"
	att.Parent = target
	local ap = Instance.new("AlignPosition")
	ap.Mode = Enum.PositionAlignmentMode.OneAttachment
	ap.Attachment0 = att
	ap.Responsiveness = 200
	ap.MaxForce = 1e6
	ap.MaxVelocity = 200
	ap.Position = target.Position
	ap.Parent = target
	local ao = Instance.new("AlignOrientation")
	ao.Mode = Enum.OrientationAlignmentMode.OneAttachment
	ao.Attachment0 = att
	ao.Responsiveness = 200
	ao.MaxTorque = 1e6
	ao.CFrame = target.CFrame.Rotation
	ao.Parent = target
	hand.align = { att, ap, ao }
	rumble(hand.side, 0.5, 0.06)
end

function Hands:_release(hand: Hand, throw: boolean)
	local obj = hand.held
	if not obj then
		return
	end
	if hand.align then
		for _, inst in hand.align do
			inst:Destroy()
		end
	end
	hand.align = nil
	hand.held = nil
	hand.holdOffset = nil
	if throw then
		obj.AssemblyLinearVelocity = hand.velocity
	end
	Release:FireServer(obj)
	rumble(hand.side, 0.2, 0.04)
end

function Hands:_updateHeld(hand: Hand)
	local obj = hand.held
	if not obj or not hand.align or not hand.holdOffset then
		return
	end
	if not obj:IsDescendantOf(workspace) then
		self:_release(hand, false)
		return
	end
	local target = hand.cframe * hand.holdOffset
	local ap = hand.align[2] :: AlignPosition
	local ao = hand.align[3] :: AlignOrientation
	ap.Position = target.Position
	ao.CFrame = target.Rotation
end

-- Llamado en cada frame desde el script principal
function Hands:update(dt: number)
	for _, hand in { self.right, self.left } do
		local cf = self:_handCFrame(hand)
		hand.cframe = cf
		hand.velocity = hand.velocity:Lerp((cf.Position - hand.lastPos) / math.max(dt, 1 / 120), 0.5)
		hand.lastPos = cf.Position

		local trigger, grip
		if self.vr then
			trigger, grip = readController(hand.side)
		else
			trigger = (hand.side == "Right" and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)) and 1 or 0
			grip = hand.side == "Right" and self.desktopGrab
		end
		-- Cerrar con agarre suave; con un objeto en la mano, los dedos lo rodean
		local gripTarget = grip and 1 or 0
		if hand.held then
			gripTarget = math.max(gripTarget, 0.65)
		end
		hand.curlIndex += (math.max(trigger, hand.held and 0.6 or 0) - hand.curlIndex) * math.min(1, dt * 18)
		hand.curlGrip += (gripTarget - hand.curlGrip) * math.min(1, dt * 18)

		if grip and not hand.gripDown then
			self:_grab(hand)
		elseif not grip and hand.gripDown then
			self:_release(hand, true)
		end
		hand.gripDown = grip

		pose(hand, cf)
		self:_updateHeld(hand)
	end
end

function Hands:destroy()
	self:_release(self.right, false)
	self:_release(self.left, false)
	self.folder:Destroy()
end

return Hands
