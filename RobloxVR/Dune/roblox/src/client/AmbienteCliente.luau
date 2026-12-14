-- Ambiente local de Arrakis: polvo en el aire alrededor de la camara y ajustes de luz para VR.
-- Todo es local (solo lo ve este jugador) y ligero para Meta Quest 3.
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local VRService = game:GetService("VRService")

local Shared = ReplicatedStorage:WaitForChild("Dune")
local Config = require(Shared:WaitForChild("Config"))

local AmbienteCliente = {}

local CADA_CUANTO_MOVER = 0.25 -- segundos entre cada recolocacion de la caja de polvo

local cajaPolvo: Part? = nil
local emisor: ParticleEmitter? = nil
local modoVR = false

-- Crea una caja invisible con un emisor de motas de arena. Se crea una sola vez.
local function crearPolvo()
	local polvoCfg = Config.Ambiente.Polvo
	local caja = Instance.new("Part")
	caja.Name = "PolvoArrakisLocal"
	caja.Size = polvoCfg.Caja
	caja.Transparency = 1
	caja.Anchored = true
	caja.CanCollide = false
	caja.CanQuery = false
	caja.CanTouch = false
	caja.CastShadow = false
	caja.Locked = true

	local p = Instance.new("ParticleEmitter")
	p.Name = "MotasArena"
	p.Texture = "rbxasset://textures/particles/smoke_main.dds"
	p.Shape = Enum.ParticleEmitterShape.Box
	p.ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward
	p.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	p.Rate = polvoCfg.Ritmo
	p.Lifetime = NumberRange.new(6, 9)
	p.Speed = NumberRange.new(0.2, 0.8)
	p.Acceleration = polvoCfg.Viento
	p.Drag = 0.4
	p.RotSpeed = NumberRange.new(-20, 20)
	p.Rotation = NumberRange.new(0, 360)
	p.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.12),
		NumberSequenceKeypoint.new(0.5, 0.3),
		NumberSequenceKeypoint.new(1, 0.18),
	})
	-- Nace y muere transparente para que no "salte" a la vista.
	p.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.2, 0.72),
		NumberSequenceKeypoint.new(0.8, 0.78),
		NumberSequenceKeypoint.new(1, 1),
	})
	p.Color = ColorSequence.new(polvoCfg.Color)
	p.LightInfluence = 1 -- el sol la ilumina igual que a la arena
	p.LightEmission = 0
	p.LockedToPart = false -- las motas se quedan en el mundo al moverte
	p.Parent = caja

	caja.Parent = workspace.CurrentCamera
	cajaPolvo = caja
	emisor = p
end

-- En el visor el desenfoque y el brillo fuerte marean: se quitan solo en este cliente.
local function aplicarLuzSegunModo()
	local dof = Lighting:FindFirstChild("DuneDepthOfField")
	if dof and dof:IsA("DepthOfFieldEffect") then
		dof.Enabled = not modoVR
	end
	local bloom = Lighting:FindFirstChild("DuneBloom")
	if bloom and bloom:IsA("BloomEffect") then
		bloom.Intensity = if modoVR then Config.Ambiente.BloomVR else Config.Ambiente.BloomNormal
	end
	if emisor then
		emisor.Rate = if modoVR then Config.Ambiente.Polvo.RitmoVR else Config.Ambiente.Polvo.Ritmo
	end
end

function AmbienteCliente.setModoVR(activo: boolean)
	-- Con el visor puesto siempre cuenta como VR, aunque el modo VR del menu aun no este activado.
	modoVR = activo or VRService.VREnabled
	aplicarLuzSegunModo()
end

function AmbienteCliente.start(vrInicial: boolean)
	modoVR = vrInicial or VRService.VREnabled
	if Config.Ambiente.Polvo.Activo then
		crearPolvo()
	end
	aplicarLuzSegunModo()

	-- Los efectos los crea el servidor; si llegan despues, se ajustan al aparecer.
	Lighting.ChildAdded:Connect(function(hijo)
		if hijo.Name == "DuneDepthOfField" or hijo.Name == "DuneBloom" then
			task.defer(aplicarLuzSegunModo)
		end
	end)

	local acumulado = 0
	RunService.Heartbeat:Connect(function(dt)
		acumulado += dt
		if acumulado < CADA_CUANTO_MOVER then
			return
		end
		acumulado = 0
		local camara = workspace.CurrentCamera
		local caja = cajaPolvo
		if not (camara and caja) then
			return
		end
		if caja.Parent ~= camara then
			caja.Parent = camara
		end
		caja.CFrame = CFrame.new(camara.CFrame.Position)
		-- Dentro de cuevas muy profundas se apaga el polvo; intensidad sincronizada con la tormenta del servidor (sin pisar Atmosphere)
		if emisor then
			emisor.Enabled = camara.CFrame.Position.Y > -50
			local servidor = workspace:GetAttribute("IntensidadTormenta")
			local intensidad = if type(servidor) == "number" then math.clamp(servidor, 0, 1) else 0
			local baseRate = if modoVR then Config.Ambiente.Polvo.RitmoVR else Config.Ambiente.Polvo.Ritmo
			local extraRate = if modoVR then 10 else 28
			emisor.Rate = baseRate + intensidad * extraRate
			emisor.Acceleration = Config.Ambiente.Polvo.Viento * (1 + intensidad * 2.5)
		end
	end)
end

return AmbienteCliente
