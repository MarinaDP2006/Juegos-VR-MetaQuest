-- Tormenta de Coriolis en el cliente: lee la intensidad que decide el servidor
-- (workspace "IntensidadTormenta", 0..1) y pinta calima, luz tenida, viento con arena
-- volando en horizontal y sonido. Dentro del Sietch y de los Refugios no hay tormenta.
-- VR (Quest 3): la camara nunca se mueve, menos particulas, nada pegado a la cara.
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local VRService = game:GetService("VRService")

local Shared = ReplicatedStorage:WaitForChild("Dune")
local Config = require(Shared:WaitForChild("Config"))

local TormentaCliente = {}

-- Zonas a cubierto (radio horizontal en studs desde el centro del lugar)
local REFUGIOS = {
	{ lugar = "SietchTabr", radio = 62 },
	{ lugar = "Refugios", radio = 48 },
}

local function aCubierto(pos: Vector3): boolean
	for _, r in REFUGIOS do
		local info = Config.LugaresInfo[r.lugar]
		if info and info.centro then
			local d = Vector3.new(pos.X - info.centro.X, 0, pos.Z - info.centro.Z).Magnitude
			if d < r.radio then
				return true
			end
		end
	end
	return false
end

local function crearViento(): (Part, ParticleEmitter)
	local caja = Instance.new("Part")
	caja.Name = "VientoTormentaLocal"
	caja.Size = Vector3.new(90, 26, 90)
	caja.Transparency = 1
	caja.Anchored = true
	caja.CanCollide = false
	caja.CanQuery = false
	caja.CanTouch = false
	caja.CastShadow = false
	caja.Locked = true

	local p = Instance.new("ParticleEmitter")
	p.Name = "ArenaHorizontal"
	p.Texture = "rbxasset://textures/particles/smoke_main.dds"
	p.Shape = Enum.ParticleEmitterShape.Box
	p.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	p.EmissionDirection = Enum.NormalId.Front -- la caja se orienta con el viento
	p.SpreadAngle = Vector2.new(6, 4)
	p.Speed = NumberRange.new(55, 85)
	p.Lifetime = NumberRange.new(1.2, 2)
	p.Rate = 0
	p.Drag = 0
	p.Rotation = NumberRange.new(0, 360)
	p.RotSpeed = NumberRange.new(-30, 30)
	p.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 3), NumberSequenceKeypoint.new(1, 6) })
	p.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.25, 0.55),
		NumberSequenceKeypoint.new(0.8, 0.65),
		NumberSequenceKeypoint.new(1, 1),
	})
	p.Color = ColorSequence.new(Color3.fromRGB(206, 160, 104), Color3.fromRGB(176, 128, 78))
	p.LightInfluence = 1
	p.Parent = caja
	return caja, p
end

function TormentaCliente.start()
	local camara = workspace.CurrentCamera
	local caja, emisor = crearViento()
	caja.Parent = camara

	local color = Instance.new("ColorCorrectionEffect")
	color.Name = "DuneTormentaColor"
	color.Enabled = false
	color.Parent = Lighting

	local viento = Instance.new("Sound")
	viento.Name = "VientoTormenta"
	viento.SoundId = "rbxasset://sounds/action_falling.ogg"
	viento.Looped = true
	viento.PlaybackSpeed = 0.5
	viento.Volume = 0
	viento.Parent = SoundService
	viento:Play()

	local actual = 0 -- intensidad suavizada que ve este jugador
	local habiaTormenta = false
	local colorCalima: Color3? = nil
	RunService.RenderStepped:Connect(function(dt)
		camara = workspace.CurrentCamera
		if not camara then
			return
		end
		if caja.Parent ~= camara then
			caja.Parent = camara
		end

		local servidor = workspace:GetAttribute("IntensidadTormenta")
		local objetivo = if type(servidor) == "number" then servidor else 0
		local posCam = camara.CFrame.Position
		if aCubierto(posCam) or posCam.Y < -40 then
			objetivo = 0
		end
		actual += math.clamp(objetivo - actual, -dt * 0.5, dt * 0.5)
		local i = actual
		local enVR = VRService.VREnabled

		-- Viento: la caja se coloca contra el viento para que la arena cruce por delante
		local dir = workspace:GetAttribute("VientoTormenta")
		local v = if typeof(dir) == "Vector3" and dir.Magnitude > 0.1 then dir.Unit else Vector3.new(1, 0, 0)
		local centro = posCam - v * 40 + Vector3.new(0, 4, 0)
		caja.CFrame = CFrame.lookAt(centro, centro + v)
		emisor.Rate = i * (if enVR then 40 else 120)
		emisor.Enabled = i > 0.02

		viento.Volume = i * 0.9

		color.Enabled = i > 0.01
		color.TintColor = Color3.new(1, 1, 1):Lerp(Color3.fromRGB(255, 204, 150), i)
		color.Brightness = -0.1 * i
		color.Saturation = -0.12 * i
		color.Contrast = -0.08 * i

		-- Calima espesa: solo se escribe mientras hay tormenta, encima del ambiente normal
		local atm = Lighting:FindFirstChildOfClass("Atmosphere")
		if i > 0.01 then
			if atm then
				if not habiaTormenta then
					colorCalima = atm.Color
				end
				local base = Config.Ambiente
				atm.Density = math.max(atm.Density, base.AtmosferaDensidad + i * (if enVR then 0.25 else 0.4))
				atm.Haze = math.max(atm.Haze, base.AtmosferaHaze + i * (if enVR then 2 else 3.2))
				atm.Color = (colorCalima or atm.Color):Lerp(Color3.fromRGB(206, 150, 92), i)
			end
			habiaTormenta = true
		elseif habiaTormenta then
			-- Al acabar, vuelve el cielo normal
			habiaTormenta = false
			if atm then
				atm.Density = Config.Ambiente.AtmosferaDensidad
				atm.Haze = Config.Ambiente.AtmosferaHaze
				if colorCalima then
					atm.Color = colorCalima
				end
			end
		end
	end)
end

return TormentaCliente
