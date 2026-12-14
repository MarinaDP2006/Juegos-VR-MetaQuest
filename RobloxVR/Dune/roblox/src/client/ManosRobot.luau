-- Manos robot de primera persona para Dune VR y modo de escritorio.
local VRService = game:GetService("VRService")
local UserInputService = game:GetService("UserInputService")
local HapticService = game:GetService("HapticService")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Shared = ReplicatedStorage:WaitForChild("Dune")
local Config = require(Shared:WaitForChild("Config"))
local Remotes = Shared:WaitForChild("Remotes")
local PedirAgarre = Remotes:WaitForChild("PedirAgarre") :: RemoteEvent
local Soltar = Remotes:WaitForChild("Soltar") :: RemoteEvent

local ManosRobot = {}
ManosRobot.__index = ManosRobot

local PALMA = Vector3.new(0.34, 0.11, 0.36)
local ANCHO_FALANGE = 0.075
local DEDOS = {
	{ nombre = "Indice", x = 0.12, largos = { 0.15, 0.1, 0.08 } },
	{ nombre = "Corazon", x = 0.04, largos = { 0.17, 0.11, 0.08 } },
	{ nombre = "Anular", x = -0.04, largos = { 0.16, 0.1, 0.08 } },
	{ nombre = "Menique", x = -0.12, largos = { 0.12, 0.08, 0.07 } },
}
local ANGULOS_CIERRE = { math.rad(70), math.rad(90), math.rad(60) }

local function crearPieza(nombre: string, tamano: Vector3, color: Color3, padre: Instance): Part
	local pieza = Instance.new("Part")
	pieza.Name = nombre
	pieza.Size = tamano
	pieza.Color = color
	pieza.Material = Enum.Material.Metal
	pieza.Anchored = true
	pieza.CanCollide = false
	pieza.CanQuery = false
	pieza.CanTouch = false
	pieza.CastShadow = false
	pieza.Parent = padre
	return pieza
end

local function vibrar(lado: string, fuerza: number, duracion: number)
	local motor = lado == "Right" and Enum.VibrationMotor.RightHand or Enum.VibrationMotor.LeftHand
	local ok, soportado = pcall(function()
		return HapticService:IsMotorSupported(Enum.UserInputType.Gamepad1, motor)
	end)
	if not (ok and soportado) then
		return
	end
	HapticService:SetMotor(Enum.UserInputType.Gamepad1, motor, fuerza)
	task.delay(duracion, function()
		HapticService:SetMotor(Enum.UserInputType.Gamepad1, motor, 0)
	end)
end
ManosRobot.vibrar = vibrar

type Mano = {
	lado: string,
	signo: number,
	modelo: Model,
	palma: Part,
	manga: Part,
	anillos: { Part },
	segmentos: { { pieza: Part, dedo: number, falange: number } },
	juntas: { Part },
	puntas: { Part },
	pulgar: { Part },
	juntasPulgar: { Part },
	cerrarIndice: number,
	cerrarAgarrar: number,
	cerrarPulgar: number,
	agarrarPresionado: boolean,
	cframe: CFrame,
	ultimaPosicion: Vector3,
	velocidad: Vector3,
	agarrado: BasePart?,
	desplazamientoAgarre: CFrame?,
	restricciones: { Instance }?,
	tipIndice: Vector3,
}

local function construirMano(lado: string, carpeta: Instance): Mano
	local signo = lado == "Right" and 1 or -1
	local modelo = Instance.new("Model")
	modelo.Name = "Mano" .. lado
	modelo.Parent = carpeta

	local palma = crearPieza("Palma", PALMA, Config.Mano.Palma, modelo)
	palma.Material = Enum.Material.Metal

	-- En Roblox Cylinder usa X como longitud y Y/Z como diametro (rotado 90 grados en Y queda hacia el codo).
	local manga = crearPieza("MangaDestiltraje", Vector3.new(0.42, 0.26, 0.26), Config.Mano.Manga, modelo)
	manga.Shape = Enum.PartType.Cylinder
	manga.Material = Enum.Material.SmoothPlastic

	local anillos = {}
	for i = 1, 4 do
		local anillo = crearPieza("Nervadura" .. i, Vector3.new(0.025, 0.285, 0.285), Config.Mano.MangaAnillos, modelo)
		anillo.Shape = Enum.PartType.Cylinder
		anillo.Material = Enum.Material.Metal
		table.insert(anillos, anillo)
	end

	local segmentos = {}
	local juntas = {}
	local puntas = {}
	for numeroDedo, dedo in DEDOS do
		for numeroFalange, largo in dedo.largos do
			local pieza = crearPieza(dedo.nombre .. numeroFalange, Vector3.new(ANCHO_FALANGE, ANCHO_FALANGE, largo), Config.Mano.Palma, modelo)
			pieza.Material = Enum.Material.Metal
			table.insert(segmentos, { pieza = pieza, dedo = numeroDedo, falange = numeroFalange })

			local junta = crearPieza(dedo.nombre .. "Junta" .. numeroFalange, Vector3.new(0.082, 0.082, 0.082), Config.Mano.Juntas, modelo)
			junta.Shape = Enum.PartType.Ball
			junta.Material = Enum.Material.SmoothPlastic
			table.insert(juntas, junta)

			if numeroFalange == 3 then
				local punta = crearPieza(dedo.nombre .. "Luz", Vector3.new(0.058, 0.058, 0.058), Config.Mano.LuzDedos, modelo)
				punta.Shape = Enum.PartType.Ball
				punta.Material = Enum.Material.Neon
				table.insert(puntas, punta)
			end
		end
	end

	-- Pulgar cobrizo con dos falanges alargadas y juntas negras en bola.
	local pulgar = {
		crearPieza("Pulgar1", Vector3.new(0.085, 0.085, 0.13), Config.Mano.Pulgar, modelo),
		crearPieza("Pulgar2", Vector3.new(0.08, 0.08, 0.1), Config.Mano.Pulgar, modelo),
	}
	local juntasPulgar = {
		crearPieza("PulgarJunta1", Vector3.new(0.09, 0.09, 0.09), Config.Mano.Juntas, modelo),
		crearPieza("PulgarJunta2", Vector3.new(0.086, 0.086, 0.086), Config.Mano.Juntas, modelo),
	}
	juntasPulgar[1].Shape = Enum.PartType.Ball
	juntasPulgar[1].Material = Enum.Material.SmoothPlastic
	juntasPulgar[2].Shape = Enum.PartType.Ball
	juntasPulgar[2].Material = Enum.Material.SmoothPlastic

	return {
		lado = lado,
		signo = signo,
		modelo = modelo,
		palma = palma,
		manga = manga,
		anillos = anillos,
		segmentos = segmentos,
		juntas = juntas,
		puntas = puntas,
		pulgar = pulgar,
		juntasPulgar = juntasPulgar,
		cerrarIndice = 0,
		cerrarAgarrar = 0,
		cerrarPulgar = 0,
		agarrarPresionado = false,
		cframe = CFrame.new(),
		ultimaPosicion = Vector3.zero,
		velocidad = Vector3.zero,
		agarrado = nil,
		desplazamientoAgarre = nil,
		restricciones = nil,
		tipIndice = Vector3.zero,
	}
end

function ManosRobot.new()
	local self = setmetatable({}, ManosRobot)
	local carpeta = Instance.new("Folder")
	carpeta.Name = "ManosRobotLocal"
	carpeta.Parent = workspace.CurrentCamera
	self.carpeta = carpeta
	self.derecha = construirMano("Right", carpeta)
	self.izquierda = construirMano("Left", carpeta)
	self.esVR = VRService.VREnabled
	self.modoVR = false
	self.agarrarEscritorio = false
	self:setModoVR(false)
	return self
end

-- Muestra las manos robot solo cuando el modo VR (1a persona) esta activado en Ajustes.
function ManosRobot:setModoVR(activo: boolean)
	self.modoVR = activo
	for _, pieza in self.carpeta:GetDescendants() do
		if pieza:IsA("BasePart") then
			pieza.Transparency = activo and 0 or 1
		end
	end
end

local function leerMando(lado: string): (number, boolean, boolean)
	local gatillo = lado == "Right" and Enum.KeyCode.ButtonR2 or Enum.KeyCode.ButtonL2
	local empunadura = lado == "Right" and Enum.KeyCode.ButtonR1 or Enum.KeyCode.ButtonL1
	local abajoA = lado == "Right" and Enum.KeyCode.ButtonA or Enum.KeyCode.ButtonX
	local abajoB = lado == "Right" and Enum.KeyCode.ButtonB or Enum.KeyCode.ButtonY
	local disparador, agarre = 0, false
	local pulgarAbajo = false
	for _, entrada in UserInputService:GetGamepadState(Enum.UserInputType.Gamepad1) do
		if entrada.KeyCode == gatillo then
			disparador = math.clamp(entrada.Position.Z, 0, 1)
		elseif entrada.KeyCode == empunadura then
			agarre = entrada.UserInputState == Enum.UserInputState.Begin or entrada.Position.Z > 0.5
		elseif entrada.KeyCode == abajoA or entrada.KeyCode == abajoB then
			if entrada.UserInputState == Enum.UserInputState.Begin or entrada.Position.Z > 0.5 then
				pulgarAbajo = true
			end
		end
	end
	return disparador, agarre, pulgarAbajo
end

function ManosRobot:_cframeMano(mano: Mano): CFrame
	local camara = workspace.CurrentCamera
	if not camara then
		return CFrame.new()
	end
	if self.modoVR and self.esVR then
		local cframeUsuario = mano.lado == "Right" and Enum.UserCFrame.RightHand or Enum.UserCFrame.LeftHand
		local mando = VRService:GetUserCFrame(cframeUsuario)
		local escalado = mando.Rotation + mando.Position * camara.HeadScale
		local roll = mano.lado == "Right" and Config.Mano.RollRight or Config.Mano.RollLeft
		return camara.CFrame * escalado * CFrame.Angles(math.rad(Config.Mano.Pitch), 0, math.rad(roll))
	end
	if self.modoVR then
		local desplazamiento = mano.lado == "Right" and Vector3.new(0.6, -0.6, -2.1) or Vector3.new(-0.6, -0.6, -2.1)
		return camara.CFrame * CFrame.new(desplazamiento) * CFrame.Angles(math.rad(-10), 0, 0)
	end
	-- Modo PC en 3a persona: el punto de agarre va delante del personaje, no de la camara.
	local personaje = Players.LocalPlayer.Character
	local raiz = personaje and personaje:FindFirstChild("HumanoidRootPart") :: BasePart?
	if raiz then
		return raiz.CFrame * CFrame.new(0.85 * mano.signo, 0.35, -2.4)
	end
	return camara.CFrame * CFrame.new(0.6 * mano.signo, -0.6, -2.1)
end

local function colocar(mano: Mano, cf: CFrame)
	local partes = {}
	local posiciones = {}
	table.insert(partes, mano.palma)
	table.insert(posiciones, cf)

	for i, anillo in mano.anillos do
		local z = 0.22 + (i - 1) * 0.085
		table.insert(partes, anillo)
		table.insert(posiciones, cf * CFrame.new(0, 0, z) * CFrame.Angles(0, math.rad(90), 0))
	end

	table.insert(partes, mano.manga)
	table.insert(posiciones, cf * CFrame.new(0, 0, 0.39) * CFrame.Angles(0, math.rad(90), 0))

	local articulaciones = {}
	for numeroDedo, dedo in DEDOS do
		articulaciones[numeroDedo] = cf * CFrame.new(-dedo.x * mano.signo, 0, -PALMA.Z / 2)
	end

	local indiceSegmento = 1
	for _, dato in mano.segmentos do
		local dedo = DEDOS[dato.dedo]
		local largo = dedo.largos[dato.falange]
		local cierre = dato.dedo == 1 and mano.cerrarIndice or mano.cerrarAgarrar
		local orientacion = articulaciones[dato.dedo] * CFrame.Angles(-cierre * ANGULOS_CIERRE[dato.falange], 0, 0)
		local posicion = orientacion * CFrame.new(0, 0, -largo / 2)
		table.insert(partes, dato.pieza)
		table.insert(posiciones, posicion)

		local junta = mano.juntas[indiceSegmento]
		table.insert(partes, junta)
		table.insert(posiciones, orientacion)
		indiceSegmento += 1

		articulaciones[dato.dedo] = orientacion * CFrame.new(0, 0, -largo)
		if dato.dedo == 1 and dato.falange == 3 then
			mano.tipIndice = articulaciones[dato.dedo].Position
		end
	end

	for numeroPunta, punta in mano.puntas do
		local numeroDed = math.clamp(numeroPunta, 1, 4)
		local base = articulaciones[numeroDed] * CFrame.new(0, 0, -0.02)
		table.insert(partes, punta)
		table.insert(posiciones, base)
	end

	local pulgarCierre = mano.cerrarPulgar
	local basePulgar = cf * CFrame.new(-PALMA.X / 2 * mano.signo, -0.02, 0.04)
	basePulgar = basePulgar * CFrame.Angles(0, math.rad(35) * mano.signo, 0)
	basePulgar = basePulgar * CFrame.Angles(-pulgarCierre * math.rad(30), -pulgarCierre * math.rad(45) * mano.signo, 0)
	table.insert(partes, mano.juntasPulgar[1])
	table.insert(posiciones, basePulgar)
	table.insert(partes, mano.pulgar[1])
	table.insert(posiciones, basePulgar * CFrame.new(0, 0, -0.065))

	basePulgar = basePulgar * CFrame.new(0, 0, -0.13) * CFrame.Angles(0, -pulgarCierre * math.rad(40) * mano.signo, 0)
	table.insert(partes, mano.juntasPulgar[2])
	table.insert(posiciones, basePulgar)
	table.insert(partes, mano.pulgar[2])
	table.insert(posiciones, basePulgar * CFrame.new(0, 0, -0.05))

	workspace:BulkMoveTo(partes, posiciones, Enum.BulkMoveMode.FireCFrameChanged)
end

local function objetoMasCercano(posicion: Vector3, alcance: number, esVRReal: boolean): BasePart?
	local mejor: BasePart? = nil
	local mejorDistancia = alcance
	local jugador = Players.LocalPlayer
	for _, objeto in CollectionService:GetTagged(Config.Servidor.EtiquetaAgarrable) do
		local tienePrompt = objeto:FindFirstChild("CogerObjeto") ~= nil
		if objeto:IsA("BasePart") and not objeto.Anchored and objeto:IsDescendantOf(workspace) and (esVRReal or not tienePrompt) then
			local posicionLocal = objeto.CFrame:PointToObjectSpace(posicion)
			local mitad = objeto.Size / 2
			local dentro = Vector3.new(
				math.clamp(posicionLocal.X, -mitad.X, mitad.X),
				math.clamp(posicionLocal.Y, -mitad.Y, mitad.Y),
				math.clamp(posicionLocal.Z, -mitad.Z, mitad.Z)
			)
			local distancia = (posicionLocal - dentro).Magnitude
			local duenio = objeto:GetAttribute("HeldBy")
			if distancia < mejorDistancia and (duenio == nil or duenio == jugador.UserId) then
				mejor = objeto
				mejorDistancia = distancia
			end
		end
	end
	return mejor
end

function ManosRobot:_agarrar(mano: Mano): boolean
	local esVRReal = self.modoVR and self.esVR
	local alcance = esVRReal and Config.Mano.Alcance or Config.Mano.AlcanceEscritorio
	local objetivo = objetoMasCercano(mano.cframe.Position, alcance, esVRReal)
	if not objetivo then
		return false
	end
	for _, otra in { self.derecha, self.izquierda } do
		if otra ~= mano and otra.agarrado == objetivo then
			self:_soltar(otra, false)
		end
	end

	PedirAgarre:FireServer(objetivo)
	mano.agarrado = objetivo
	mano.desplazamientoAgarre = if (self.modoVR and self.esVR)
		then mano.cframe:ToObjectSpace(objetivo.CFrame)
		elseif self.modoVR then CFrame.new(0, -0.25, -0.4)
		else CFrame.new(0, 0, 0)

	local atache = Instance.new("Attachment")
	atache.Name = "AgarreMano"
	atache.Parent = objetivo
	local posicion = Instance.new("AlignPosition")
	posicion.Mode = Enum.PositionAlignmentMode.OneAttachment
	posicion.Attachment0 = atache
	posicion.Responsiveness = 200
	posicion.MaxForce = 1e6
	posicion.MaxVelocity = 200
	posicion.Position = objetivo.Position
	posicion.Parent = objetivo
	local orientacion = Instance.new("AlignOrientation")
	orientacion.Mode = Enum.OrientationAlignmentMode.OneAttachment
	orientacion.Attachment0 = atache
	orientacion.Responsiveness = 200
	orientacion.MaxTorque = 1e6
	orientacion.CFrame = objetivo.CFrame.Rotation
	orientacion.Parent = objetivo
	mano.restricciones = { atache, posicion, orientacion }
	vibrar(mano.lado, 0.5, 0.06)
	return true
end

function ManosRobot:_soltar(mano: Mano, lanzar: boolean)
	local objeto = mano.agarrado
	if not objeto then
		return
	end
	if mano.restricciones then
		for _, restriccion in mano.restricciones do
			restriccion:Destroy()
		end
	end
	mano.restricciones = nil
	mano.agarrado = nil
	mano.desplazamientoAgarre = nil
	if lanzar then
		objeto.AssemblyLinearVelocity = mano.velocidad
	end
	Soltar:FireServer(objeto)
	vibrar(mano.lado, 0.2, 0.04)
end

function ManosRobot:_actualizarAgarre(mano: Mano)
	local objeto = mano.agarrado
	if not objeto or not mano.restricciones or not mano.desplazamientoAgarre then
		return
	end
	if not objeto:IsDescendantOf(workspace) then
		self:_soltar(mano, false)
		return
	end
	local destino = mano.cframe * mano.desplazamientoAgarre
	local posicion = mano.restricciones[2] :: AlignPosition
	local orientacion = mano.restricciones[3] :: AlignOrientation
	posicion.Position = destino.Position
	orientacion.CFrame = destino.Rotation
end

-- En escritorio evita quedar atascado en "agarrando" si se pulsa E sin un objeto cerca.
function ManosRobot:alternarAgarreEscritorio()
	if self.derecha.agarrado then
		self.agarrarEscritorio = false
		self:_soltar(self.derecha, true)
		self.derecha.agarrarPresionado = false
		return
	end
	if self:_agarrar(self.derecha) then
		self.agarrarEscritorio = true
		self.derecha.agarrarPresionado = true
	else
		self.agarrarEscritorio = false
	end
end

function ManosRobot:update(dt: number)
	if self.carpeta.Parent ~= workspace.CurrentCamera and workspace.CurrentCamera then
		self.carpeta.Parent = workspace.CurrentCamera
	end

	for _, mano in { self.derecha, self.izquierda } do
		local cf = self:_cframeMano(mano)
		mano.cframe = cf
		mano.velocidad = mano.velocidad:Lerp((cf.Position - mano.ultimaPosicion) / math.max(dt, 1 / 120), 0.5)
		mano.ultimaPosicion = cf.Position

		local disparador, empunadura, pulgarAbajo
		if self.modoVR and self.esVR then
			disparador, empunadura, pulgarAbajo = leerMando(mano.lado)
		else
			disparador = mano.lado == "Right" and (UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) and 1 or 0) or 0
			empunadura = mano.lado == "Right" and self.agarrarEscritorio
			pulgarAbajo = false
		end

		local cierreAgarrar = empunadura and 1 or 0
		if mano.agarrado then
			cierreAgarrar = math.max(cierreAgarrar, 0.65)
		end
		local objetivoIndice = math.max(disparador, mano.agarrado and 0.6 or 0)
		mano.cerrarIndice += (objetivoIndice - mano.cerrarIndice) * math.min(1, dt * 18)
		mano.cerrarAgarrar += (cierreAgarrar - mano.cerrarAgarrar) * math.min(1, dt * 18)
		local pulgarObjetivo = pulgarAbajo and 1 or 0
		mano.cerrarPulgar += (pulgarObjetivo - mano.cerrarPulgar) * math.min(1, dt * 18)

		if empunadura and not mano.agarrarPresionado then
			self:_agarrar(mano)
		elseif not empunadura and mano.agarrarPresionado then
			self:_soltar(mano, true)
		end
		mano.agarrarPresionado = empunadura

		if self.modoVR then
			colocar(mano, cf)
		end
		self:_actualizarAgarre(mano)
	end
end

function ManosRobot:destroy()
	self:_soltar(self.derecha, false)
	self:_soltar(self.izquierda, false)
	self.carpeta:Destroy()
end

return ManosRobot
