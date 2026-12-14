-- Tormenta de Coriolis en el cliente. El servidor decide la fase y la intensidad
-- (TormentaServidor); aqui se pinta todo en local:
--   aviso   -> un muro de arena en 3D (nube de particulas con profundidad, no una imagen) avanza por
--              el horizonte, el cielo se oscurece y el viento empieza a soplar
--   activa  -> visibilidad de pocos studs, luz naranja-marron, el sol desaparece, rafagas variables,
--              arena horizontal y arena rasante por el suelo, sonido que sube con las rafagas y
--              descargas estaticas ocasionales
--   amaina  -> todo vuelve poco a poco
-- Sin tormenta dentro del Sietch ni de los Refugios.
-- VR (Quest 3): la camara nunca se mueve, la arena pasa por debajo de los ojos (nada pegado a la cara),
-- menos particulas, destellos mas suaves y calima algo menos densa.
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local VRService = game:GetService("VRService")

local Shared = ReplicatedStorage:WaitForChild("Dune")
local Config = require(Shared:WaitForChild("Config"))

local TormentaCliente = {}

local REFUGIOS = {
	{ lugar = "SietchTabr", radio = 68 },
	{ lugar = "Refugios", radio = 52 },
}

local COLOR_ARENA = Color3.fromRGB(204, 134, 68)
local COLOR_ARENA_OSCURA = Color3.fromRGB(132, 74, 34)
local TEXTURA_HUMO = "rbxasset://textures/particles/smoke_main.dds"

local function aCubierto(pos: Vector3, personaje: Model?): boolean
	for _, r in REFUGIOS do
		local info = Config.LugaresInfo[r.lugar]
		if info and info.centro then
			if Vector3.new(pos.X - info.centro.X, 0, pos.Z - info.centro.Z).Magnitude < r.radio then
				return true
			end
		end
	end
	if pos.Y < -40 then
		return true
	end
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	local excluir: { Instance } = {}
	if personaje then
		table.insert(excluir, personaje)
	end
	rp.FilterDescendantsInstances = excluir
	local hit = workspace:Raycast(pos + Vector3.new(0, 2.2, 0), Vector3.new(0, 42, 0), rp)
	if hit and hit.Instance and hit.Instance ~= workspace.Terrain and hit.Instance.Transparency < 0.7 then
		return true
	end
	return false
end

local function cajaInvisible(nombre: string, tam: Vector3): Part
	local caja = Instance.new("Part")
	caja.Name = nombre
	caja.Size = tam
	caja.Transparency = 1
	caja.Anchored = true
	caja.CanCollide = false
	caja.CanQuery = false
	caja.CanTouch = false
	caja.CastShadow = false
	caja.Locked = true
	return caja
end

local function emisor(padre: Instance, nombre: string, datos: { [string]: any }): ParticleEmitter
	local p = Instance.new("ParticleEmitter")
	p.Name = nombre
	p.Texture = TEXTURA_HUMO
	p.Shape = Enum.ParticleEmitterShape.Box
	p.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	p.EmissionDirection = Enum.NormalId.Front -- las cajas se orientan con el viento
	p.Rate = 0
	p.LightInfluence = 1
	p.Rotation = NumberRange.new(0, 360)
	p.RotSpeed = NumberRange.new(-25, 25)
	for k, v in datos do
		(p :: any)[k] = v
	end
	p.Parent = padre
	return p
end

-- Descarga estatica: rayo 3D de 6 tramos de neon en zigzag, muy breve.
local function rayoEstatico(origen: Vector3, enVR: boolean, carpeta: Instance)
	local modelo = Instance.new("Model")
	modelo.Name = "RayoEstatico"
	local arriba = origen + Vector3.new(0, 70 + math.random() * 30, 0)
	local anterior = arriba
	local ultimo: Part? = nil
	for k = 1, 6 do
		local t = k / 6
		local siguiente = arriba:Lerp(origen, t) + Vector3.new((math.random() - 0.5) * 14, 0, (math.random() - 0.5) * 14) * (1 - t * 0.6)
		local largo = (siguiente - anterior).Magnitude
		local tramo = cajaInvisible("Tramo" .. k, Vector3.new(largo, 0.45, 0.45))
		tramo.Shape = Enum.PartType.Cylinder
		tramo.Transparency = 0.1
		tramo.Material = Enum.Material.Neon
		tramo.Color = Color3.fromRGB(214, 226, 255)
		tramo.CFrame = CFrame.lookAt((anterior + siguiente) / 2, siguiente) * CFrame.Angles(0, math.rad(90), 0)
		tramo.Parent = modelo
		anterior = siguiente
		ultimo = tramo
	end
	if ultimo then
		local luz = Instance.new("PointLight")
		luz.Color = Color3.fromRGB(200, 214, 255)
		luz.Brightness = if enVR then 2 else 5
		luz.Range = 60
		luz.Parent = ultimo
	end
	modelo.Parent = carpeta

	local trueno = Instance.new("Sound")
	trueno.SoundId = "rbxasset://sounds/impact_explosion_03.mp3"
	trueno.PlaybackSpeed = 1.4 + math.random() * 0.4
	trueno.Volume = 0.35
	trueno.Parent = SoundService
	trueno:Play()

	task.delay(0.16, function()
		modelo:Destroy()
	end)
	task.delay(3, function()
		trueno:Destroy()
	end)
end

function TormentaCliente.start()
	local camara = workspace.CurrentCamera
	local carpeta = Instance.new("Folder")
	carpeta.Name = "TormentaLocal"
	carpeta.Parent = camara

	-- 1) Muro de arena que avanza por el horizonte durante el aviso
	local muro = cajaInvisible("MuroArena", Vector3.new(720, 170, 140))
	muro.Parent = carpeta
	local muroNube = emisor(muro, "NubeMuro", {
		Speed = NumberRange.new(6, 12),
		Lifetime = NumberRange.new(7, 10),
		SpreadAngle = Vector2.new(20, 10),
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 38), NumberSequenceKeypoint.new(1, 75) }),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.2, 0.3),
			NumberSequenceKeypoint.new(0.8, 0.4),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Color = ColorSequence.new(COLOR_ARENA, COLOR_ARENA_OSCURA),
	})

	-- 2) Arena que vuela en horizontal (dentro de la tormenta)
	local cajaViento = cajaInvisible("VientoTormentaLocal", Vector3.new(90, 26, 90))
	cajaViento.Parent = carpeta
	local arenaViento = emisor(cajaViento, "ArenaHorizontal", {
		SpreadAngle = Vector2.new(6, 4),
		Speed = NumberRange.new(55, 90),
		Lifetime = NumberRange.new(1.1, 1.8),
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 3), NumberSequenceKeypoint.new(1, 6) }),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.25, 0.5),
			NumberSequenceKeypoint.new(0.8, 0.62),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Color = ColorSequence.new(COLOR_ARENA, COLOR_ARENA_OSCURA),
	})

	-- 3) Arena rasante: corre pegada al suelo, por debajo de la vista
	local cajaSuelo = cajaInvisible("ArenaRasanteLocal", Vector3.new(80, 2.5, 80))
	cajaSuelo.Parent = carpeta
	local arenaSuelo = emisor(cajaSuelo, "ArenaRasante", {
		SpreadAngle = Vector2.new(4, 1),
		Speed = NumberRange.new(35, 55),
		Lifetime = NumberRange.new(1, 1.6),
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.7), NumberSequenceKeypoint.new(1, 1.8) }),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.2, 0.35),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Color = ColorSequence.new(Color3.fromRGB(212, 166, 110)),
	})

	-- 4) Luz, color y sonido
	local color = Instance.new("ColorCorrectionEffect")
	color.Name = "DuneTormentaColor"
	color.Enabled = false
	color.Parent = Lighting

	local viento = Instance.new("Sound")
	viento.Name = "VientoTormenta"
	viento.SoundId = "rbxasset://sounds/action_falling.ogg"
	viento.Looped = true
	viento.Volume = 0
	viento.Parent = SoundService
	viento:Play()

	-- Valores originales para devolver el cielo como estaba al acabar
	local guardado: any = nil
	local function guardarCielo()
		if guardado then
			return
		end
		local atm = Lighting:FindFirstChildOfClass("Atmosphere")
		local rayos = Lighting:FindFirstChildOfClass("SunRaysEffect")
		guardado = {
			color = atm and atm.Color,
			decay = atm and atm.Decay,
			glare = atm and atm.Glare,
			rayos = rayos and rayos.Intensity,
			exposicion = Lighting.ExposureCompensation,
		}
	end
	local function restaurarCielo()
		local g = guardado
		if not g then
			return
		end
		local atm = Lighting:FindFirstChildOfClass("Atmosphere")
		if atm then
			atm.Density = Config.Ambiente.AtmosferaDensidad
			atm.Haze = Config.Ambiente.AtmosferaHaze
			atm.Color = g.color or atm.Color
			atm.Decay = g.decay or atm.Decay
			atm.Glare = g.glare or atm.Glare
		end
		local rayos = Lighting:FindFirstChildOfClass("SunRaysEffect")
		if rayos and g.rayos then
			rayos.Intensity = g.rayos
		end
		Lighting.ExposureCompensation = g.exposicion
		guardado = nil
	end

	local actual = 0 -- intensidad suavizada que ve este jugador (0..1)
	local proximoRayo = 0

	RunService.RenderStepped:Connect(function(dt)
		camara = workspace.CurrentCamera
		if not camara then
			return
		end
		if carpeta.Parent ~= camara then
			carpeta.Parent = camara
		end
		local enVR = VRService.VREnabled
		local posCam = camara.CFrame.Position
		local jugadorLocal = Players.LocalPlayer
		local personaje = jugadorLocal and jugadorLocal.Character
		local raizJug = personaje and personaje:FindFirstChild("HumanoidRootPart") :: BasePart?
		local humJug = personaje and personaje:FindFirstChildOfClass("Humanoid")
		local posRef = if raizJug then raizJug.Position else posCam
		local cubierto = aCubierto(posRef, personaje)
		if jugadorLocal then
			jugadorLocal:SetAttribute("TormentaCubierto", cubierto)
		end

		local faseActual = workspace:GetAttribute("FaseTormenta") or "calma"
		local inicio = workspace:GetAttribute("InicioFase") or 0
		local duracion = math.max(workspace:GetAttribute("DuracionFase") or 1, 0.1)
		local progreso = math.clamp((workspace:GetServerTimeNow() - inicio) / duracion, 0, 1)
		local servidor = workspace:GetAttribute("IntensidadTormenta")
		local intensidadServidor = if type(servidor) == "number" then servidor else 0

		local dirAttr = workspace:GetAttribute("VientoTormenta")
		local v = if typeof(dirAttr) == "Vector3" and dirAttr.Magnitude > 0.1 then dirAttr.Unit else Vector3.new(1, 0, 0)

		-- Muro en el horizonte: avanza durante el aviso y envuelve al jugador al entrar en activa (no desaparece de golpe)
		if faseActual == "aviso" then
			local distancia = 470 * (1 - progreso) + 36
			local centro = Vector3.new(posCam.X, 72, posCam.Z) - v * distancia
			muro.CFrame = CFrame.lookAt(centro, centro + v)
			muroNube.Rate = if enVR then 24 else 78
			muroNube.Enabled = true
		elseif faseActual == "activa" and not cubierto then
			local centro = Vector3.new(posCam.X, 55, posCam.Z) - v * 58
			muro.CFrame = CFrame.lookAt(centro, centro + v)
			muroNube.Rate = if enVR then 16 else 44
			muroNube.Enabled = true
		else
			muroNube.Enabled = false
		end

		-- Intensidad objetivo: el aviso ya oscurece un poco y levanta viento
		local objetivo = intensidadServidor
		if faseActual == "aviso" then
			objetivo = math.max(objetivo, 0.25 * progreso)
		end
		if cubierto then
			objetivo = 0
		end
		actual += math.clamp(objetivo - actual, -dt * 0.4, dt * 0.6)
		local i = actual

		-- Rafagas: el viento sube y baja de forma irregular
		local t = os.clock()
		local pico = if math.noise(t * 0.9, 7.1) > 0.35 then 0.3 else 0
		local rafaga = math.clamp(0.7 + 0.6 * math.noise(t * 0.35, 1.3) + pico, 0.4, 1.3)
		local fuerza = i * rafaga

		-- Arena horizontal: en VR la caja va por debajo de los ojos
		cajaViento.Size = if enVR then Vector3.new(90, 8, 90) else Vector3.new(90, 26, 90)
		local cV = posCam - v * 40 + Vector3.new(0, if enVR then -7 else 4, 0)
		cajaViento.CFrame = CFrame.lookAt(cV, cV + v)
		arenaViento.Rate = fuerza * (if enVR then 35 else 130)
		arenaViento.Enabled = fuerza > 0.03

		local cS = posCam - v * 35 + Vector3.new(0, if enVR then -9 else -5, 0)
		cajaSuelo.CFrame = CFrame.lookAt(cS, cS + v)
		arenaSuelo.Rate = fuerza * (if enVR then 40 else 110)
		arenaSuelo.Enabled = fuerza > 0.03

		-- Empuje fisico del viento de Coriolis en exteriores (suave y realista, desactivado en VR o sentado)
		if not enVR and not cubierto and fuerza > 0.25 and raizJug and humJug and humJug.Health > 0 and humJug.SeatPart == nil then
			local empuje = v * (fuerza * 18 * dt)
			raizJug.AssemblyLinearVelocity = raizJug.AssemblyLinearVelocity + Vector3.new(empuje.X, 0, empuje.Z)
		end

		-- Sonido: sube con las rafagas
		viento.Volume = math.clamp(fuerza * 1.1, 0, 1.2)
		viento.PlaybackSpeed = 0.42 + 0.3 * rafaga * i

		-- Luz naranja-marron, el sol desaparece
		color.Enabled = i > 0.01
		color.TintColor = Color3.new(1, 1, 1):Lerp(Color3.fromRGB(255, 190, 130), i)
		color.Brightness = -0.12 * i
		color.Saturation = -0.1 * i
		color.Contrast = -0.12 * i

		local atm = Lighting:FindFirstChildOfClass("Atmosphere")
		if i > 0.01 then
			guardarCielo()
			local g = guardado
			if atm then
				local base = Config.Ambiente.AtmosferaDensidad
				local densidadMax = if enVR then 0.6 else 0.8
				atm.Density = base + math.max(densidadMax - base, 0) * i * (0.9 + 0.1 * rafaga)
				atm.Haze = Config.Ambiente.AtmosferaHaze + i * (if enVR then 4 else 6)
				atm.Color = (g.color or atm.Color):Lerp(Color3.fromRGB(176, 118, 66), i)
				atm.Decay = (g.decay or atm.Decay):Lerp(Color3.fromRGB(120, 76, 42), i)
				atm.Glare = (g.glare or 0) * (1 - i)
			end
			local rayos = Lighting:FindFirstChildOfClass("SunRaysEffect")
			if rayos and g.rayos then
				rayos.Intensity = g.rayos * (1 - i)
			end
			Lighting.ExposureCompensation = (g.exposicion or 0) - 0.45 * i
		elseif guardado then
			restaurarCielo()
		end

		-- Descargas estaticas dentro de la tormenta
		if i > 0.6 and t >= proximoRayo then
			proximoRayo = t + 6 + math.random() * 8
			local ang = math.random() * math.pi * 2
			local dist = (if enVR then 90 else 60) + math.random() * 80
			local punto = Vector3.new(posCam.X + math.cos(ang) * dist, posCam.Y - 6, posCam.Z + math.sin(ang) * dist)
			rayoEstatico(punto, enVR, carpeta)
			color.Brightness += if enVR then 0.06 else 0.22
		elseif i <= 0.6 then
			proximoRayo = math.max(proximoRayo, t + 3)
		end
	end)
end

return TormentaCliente
