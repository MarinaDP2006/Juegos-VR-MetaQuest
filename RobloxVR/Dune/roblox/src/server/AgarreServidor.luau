-- Agarre y manipulacion de armas 3D reales y equipo de Dune:
-- Crysknife, Espada Atreides, Espada Harkonnen, Pistola Maula (con rebote Holtzman), Ganchos, Cantimplora, Especia y Martilleador.
local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Shared = ReplicatedStorage:WaitForChild("Dune")
local Config = require(Shared:WaitForChild("Config"))

local AgarreServidor = {}

local ultimaPeticion: { [Player]: number } = {}
local combateRef: any = nil
local notificacionRef: RemoteEvent? = nil
local alUsarMartilleadorRef: ((Player) -> ())? = nil

local INFO_TOOL = {
	Crysknife = {
		nombre = "Crysknife",
		esMelee = true,
		mensajeCoger = "Has empunado el Crysknife sagrado Fremen. Clic: combo · Mantener/R: golpe lento · Clic Der: bloqueo.",
		mensajeUso = "El filo tallado de un diente de Shai-Hulud corta el aire del desierto.",
	},
	EspadaAtreides = {
		nombre = "EspadaAtreides",
		esMelee = true,
		mensajeCoger = "Has empunado la Espada Ceremonial Atreides. Clic: combo · Mantener/R: golpe lento · Clic Der: bloqueo.",
		mensajeUso = "Ejecutas una estocada precisa segun la escuela de Duncan Idaho y Gurney Halleck.",
	},
	EspadaHarkonnen = {
		nombre = "EspadaHarkonnen",
		esMelee = true,
		mensajeCoger = "Has empunado la Hoja Pesada Harkonnen. Clic: combo · Mantener/R: golpe lento · Clic Der: bloqueo.",
		mensajeUso = "El acero oscuro de Carthag hiende la arena.",
	},
	PistolaMaula = {
		nombre = "PistolaMaula",
		esMelee = false,
		mensajeCoger = "Has equipado la Pistola Maula. Haz clic para disparar dardos de resorte.",
		mensajeUso = "Disparas un dardo silencioso de Pistola Maula.",
	},
	GanchosMontador = {
		nombre = "GanchosMontador",
		esMelee = false,
		mensajeCoger = "Has recogido los Ganchos de Montador Fremen. Usalos con un Martilleador en el Mar de Dunas.",
		mensajeUso = "Preparas los Ganchos de Montador para abrir los anillos de Shai-Hulud.",
	},
	CantimploraDestiltraje = {
		nombre = "Cantimplora",
		esMelee = false,
		mensajeCoger = "Has recogido la Cantimplora del Destiltraje. Haz clic para beber agua.",
		mensajeUso = "Recuperas vitalidad bebiendo agua filtrada de tu destiltraje.",
	},
	FrascoEspecia = {
		nombre = "FrascoEspecia",
		esMelee = false,
		mensajeCoger = "Has recogido el Frasco de Especia Melange. Haz clic para inspeccionarlo.",
		mensajeUso = "El aroma a canela y el destello dorado de la melange inundan tus sentidos.",
	},
	Martilleador = {
		nombre = "Martilleador",
		esMelee = false,
		mensajeCoger = "Has recogido el Martilleador. Llevalo al Mar de Dunas y haz clic para convocar a Shai-Hulud.",
		mensajeUso = "El martilleador golpea la arena con ritmo profundo...",
	},
}

local function soldarPiezaArma(padre: BasePart, pieza: BasePart, offsetLocal: CFrame)
	pieza.Anchored = false
	pieza.CanCollide = false
	pieza.CanQuery = false
	pieza.CanTouch = false
	pieza.Massless = true
	pieza.CFrame = padre.CFrame * offsetLocal
	pieza.Parent = padre.Parent
	local w = Instance.new("WeldConstraint")
	w.Part0 = padre
	w.Part1 = pieza
	w.Parent = pieza
end

local function agregarEstelaHoja(handle: BasePart, zBase: number, zPunta: number, colorDefecto: Color3)
	local a0 = Instance.new("Attachment")
	a0.Name = "EstelaBase"
	a0.Position = Vector3.new(0, 0, zBase)
	a0.Parent = handle

	local a1 = Instance.new("Attachment")
	a1.Name = "EstelaPunta"
	a1.Position = Vector3.new(0, 0, zPunta)
	a1.Parent = handle

	local trail = Instance.new("Trail")
	trail.Name = "EstelaHojaDune"
	trail.Attachment0 = a0
	trail.Attachment1 = a1
	trail.Color = ColorSequence.new(colorDefecto, Color3.new(1, 1, 1))
	trail.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.15),
		NumberSequenceKeypoint.new(1, 1),
	})
	trail.Lifetime = 0.20
	trail.MinLength = 0.08
	trail.LightEmission = 0.7
	trail.Enabled = false
	trail.Parent = handle
end

local function parteVisual(nombre: string, tam: Vector3, color: Color3, material: Enum.Material, forma: Enum.PartType?): Part
	local p = Instance.new("Part")
	p.Name = nombre
	p.Shape = forma or Enum.PartType.Block
	p.Size = tam
	p.Color = color
	p.Material = material
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	return p
end

local function cunaVisual(nombre: string, tam: Vector3, color: Color3, material: Enum.Material): WedgePart
	local w = Instance.new("WedgePart")
	w.Name = nombre
	w.Size = tam
	w.Color = color
	w.Material = material
	w.TopSurface = Enum.SurfaceType.Smooth
	w.BottomSurface = Enum.SurfaceType.Smooth
	return w
end

-- Construye armas 3D multipieza orientadas en -Z (punta hacia adelante al equipar) y soldadas a Handle.
function AgarreServidor.construirGeometriaArma3D(tipoObjeto: string, padreContainer: Instance, anclaGrip: BasePart, usarMeshPBR: boolean)
	local modelos = ServerStorage:FindFirstChild("Modelos")
	local oscuro = Color3.fromRGB(34, 30, 28)
	local oro = Color3.fromRGB(214, 178, 94)
	local hueso = Color3.fromRGB(234, 228, 208)

	if tipoObjeto == "Crysknife" then
		local cuchilloPBR = usarMeshPBR and modelos and modelos:FindFirstChild("CuchilloPBR")
		local meshOrigen = cuchilloPBR and cuchilloPBR:FindFirstChildWhichIsA("MeshPart", true)
		if meshOrigen then
			local clon = meshOrigen:Clone()
			clon.Name = "HojaCrysknifePBR"
			clon.Size = Vector3.new(0.20, 2.05, 0.36)
			clon.Color = hueso
			soldarPiezaArma(anclaGrip, clon, CFrame.new(0, 0.04, -0.95) * CFrame.Angles(math.rad(-90), 0, 0))
		else
			-- Hoja lechosa curva de diente de gusano + guarda osea + empunadura
			soldarPiezaArma(anclaGrip, parteVisual("HojaCrysknife", Vector3.new(0.08, 0.24, 1.35), hueso, Enum.Material.SmoothPlastic), CFrame.new(0, 0.02, -0.92))
			soldarPiezaArma(anclaGrip, cunaVisual("PuntaCrysknife", Vector3.new(0.08, 0.24, 0.65), hueso, Enum.Material.SmoothPlastic), CFrame.new(0, 0.02, -1.92) * CFrame.Angles(0, math.rad(180), math.rad(180)))
		end
		soldarPiezaArma(anclaGrip, parteVisual("GuardaCrysknife", Vector3.new(0.44, 0.14, 0.16), Color3.fromRGB(168, 146, 114), Enum.Material.Marble), CFrame.new(0, 0, -0.24))
		soldarPiezaArma(anclaGrip, parteVisual("EmpunaduraCrysknife", Vector3.new(0.54, 0.16, 0.16), Color3.fromRGB(68, 50, 36), Enum.Material.Leather, Enum.PartType.Cylinder), CFrame.new(0, 0, 0.08) * CFrame.Angles(0, math.rad(90), 0))
		soldarPiezaArma(anclaGrip, parteVisual("PomoCrysknife", Vector3.new(0.18, 0.18, 0.18), oro, Enum.Material.Metal, Enum.PartType.Ball), CFrame.new(0, 0, 0.38))
		return -0.35, -2.25, Color3.fromRGB(112, 206, 255)
	elseif tipoObjeto == "EspadaAtreides" then
		local espadaPBR = usarMeshPBR and modelos and modelos:FindFirstChild("EspadaAtreidesPBR")
		local meshOrigen = espadaPBR and espadaPBR:FindFirstChildWhichIsA("MeshPart", true)
		if meshOrigen then
			local clon = meshOrigen:Clone()
			clon.Name = "HojaAtreidesPBR"
			clon.Size = Vector3.new(0.24, 3.25, 0.44)
			soldarPiezaArma(anclaGrip, clon, CFrame.new(0, 0.04, -1.55) * CFrame.Angles(math.rad(-90), 0, 0))
		else
			local acero = Color3.fromRGB(204, 208, 214)
			soldarPiezaArma(anclaGrip, parteVisual("HojaAtreides", Vector3.new(0.08, 0.22, 2.35), acero, Enum.Material.Metal), CFrame.new(0, 0, -1.52))
			soldarPiezaArma(anclaGrip, parteVisual("AcanaladuraAtreides", Vector3.new(0.10, 0.07, 1.85), oro, Enum.Material.Metal), CFrame.new(0, 0, -1.35))
			soldarPiezaArma(anclaGrip, cunaVisual("PuntaAtreides", Vector3.new(0.08, 0.22, 0.55), acero, Enum.Material.Metal), CFrame.new(0, 0, -2.97) * CFrame.Angles(0, math.rad(180), math.rad(180)))
		end
		-- Guarda en alas de halcon dorado y empunadura verde Atreides
		soldarPiezaArma(anclaGrip, parteVisual("GuardaCentroAtreides", Vector3.new(0.68, 0.14, 0.14), oro, Enum.Material.Metal), CFrame.new(0, 0, -0.30))
		soldarPiezaArma(anclaGrip, parteVisual("GuardaAlaIzq", Vector3.new(0.28, 0.09, 0.12), oro, Enum.Material.Metal), CFrame.new(-0.36, 0.05, -0.38) * CFrame.Angles(0, math.rad(-25), 0))
		soldarPiezaArma(anclaGrip, parteVisual("GuardaAlaDer", Vector3.new(0.28, 0.09, 0.12), oro, Enum.Material.Metal), CFrame.new(0.36, 0.05, -0.38) * CFrame.Angles(0, math.rad(25), 0))
		soldarPiezaArma(anclaGrip, parteVisual("EmpunaduraAtreides", Vector3.new(0.66, 0.16, 0.16), Color3.fromRGB(46, 72, 54), Enum.Material.Leather, Enum.PartType.Cylinder), CFrame.new(0, 0, 0.06) * CFrame.Angles(0, math.rad(90), 0))
		soldarPiezaArma(anclaGrip, parteVisual("PomoAtreides", Vector3.new(0.20, 0.20, 0.20), oro, Enum.Material.Metal, Enum.PartType.Ball), CFrame.new(0, 0, 0.42))
		return -0.45, -3.25, Color3.fromRGB(255, 206, 108)
	elseif tipoObjeto == "EspadaHarkonnen" then
		local negroAcero = Color3.fromRGB(30, 30, 34)
		local filo = Color3.fromRGB(168, 172, 180)
		local ambar = Color3.fromRGB(238, 124, 48)
		soldarPiezaArma(anclaGrip, parteVisual("LomoHarkonnen", Vector3.new(0.11, 0.28, 2.25), negroAcero, Enum.Material.Basalt), CFrame.new(0, 0, -1.48))
		soldarPiezaArma(anclaGrip, parteVisual("FiloHarkonnen", Vector3.new(0.05, 0.34, 2.20), filo, Enum.Material.Metal), CFrame.new(0, -0.02, -1.50))
		soldarPiezaArma(anclaGrip, parteVisual("RanuraHarkonnen", Vector3.new(0.13, 0.06, 1.55), ambar, Enum.Material.Neon), CFrame.new(0, 0.04, -1.25))
		soldarPiezaArma(anclaGrip, cunaVisual("PuntaHarkonnen", Vector3.new(0.09, 0.32, 0.62), filo, Enum.Material.Metal), CFrame.new(0, -0.01, -2.90) * CFrame.Angles(0, math.rad(180), math.rad(180)))
		soldarPiezaArma(anclaGrip, parteVisual("GuardaHarkonnen", Vector3.new(0.72, 0.16, 0.20), negroAcero, Enum.Material.Metal), CFrame.new(0, 0, -0.32))
		soldarPiezaArma(anclaGrip, parteVisual("EmpunaduraHarkonnen", Vector3.new(0.68, 0.18, 0.18), oscuro, Enum.Material.Leather, Enum.PartType.Cylinder), CFrame.new(0, 0, 0.08) * CFrame.Angles(0, math.rad(90), 0))
		soldarPiezaArma(anclaGrip, parteVisual("PomoHarkonnen", Vector3.new(0.22, 0.22, 0.22), ambar, Enum.Material.Metal), CFrame.new(0, 0, 0.44))
		return -0.45, -3.20, Color3.fromRGB(255, 134, 62)
	end

	return -0.3, -1.5, Color3.fromRGB(230, 230, 230)
end

local function crearChispasImpactoSimple(posicion: Vector3, colorChispa: Color3)
	if combateRef and combateRef.crearChispas3D then
		combateRef.crearChispas3D(posicion, "impacto")
		return
	end
	local ancla = Instance.new("Part")
	ancla.Name = "ChispasCombate3D"
	ancla.Size = Vector3.new(0.4, 0.4, 0.4)
	ancla.Transparency = 1
	ancla.Anchored = true
	ancla.CanCollide = false
	ancla.CanQuery = false
	ancla.CanTouch = false
	ancla.Position = posicion
	ancla.Parent = workspace

	local chispas = Instance.new("ParticleEmitter")
	chispas.Color = ColorSequence.new(colorChispa, Color3.fromRGB(255, 240, 185))
	chispas.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 0.04) })
	chispas.LightEmission = 1
	chispas.Lifetime = NumberRange.new(0.2, 0.45)
	chispas.Speed = NumberRange.new(12, 26)
	chispas.SpreadAngle = Vector2.new(180, 180)
	chispas.Rate = 0
	chispas.Parent = ancla
	chispas:Emit(20)
	Debris:AddItem(ancla, 0.6)
end

local function dispararDardoMaula(jugador: Player, handle: BasePart)
	local personaje = jugador.Character
	local raiz = personaje and personaje:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not (personaje and raiz) then
		return
	end
	local dir = raiz.CFrame.LookVector
	local origen = handle.Position + dir * 1.6
	local dardo = Instance.new("Part")
	dardo.Name = "DardoMaula"
	dardo.Size = Vector3.new(0.16, 0.16, 1.4)
	dardo.Color = Color3.fromRGB(242, 188, 92)
	dardo.Material = Enum.Material.Neon
	dardo.CanCollide = false
	dardo.CanQuery = false
	dardo.Anchored = false
	dardo.CFrame = CFrame.lookAt(origen, origen + dir * 20)
	dardo.Parent = workspace
	dardo.AssemblyLinearVelocity = dir * 140

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { personaje, dardo }
	local hit = workspace:Raycast(origen, dir * 110, params)
	if hit and hit.Instance then
		local modeloHit = hit.Instance:FindFirstAncestorOfClass("Model")
		local hum = modeloHit and (modeloHit:FindFirstChildOfClass("Humanoid") or modeloHit:FindFirstChildWhichIsA("Humanoid", true))
		if hum and hum.Health > 0 and modeloHit then
			local distancia = (hit.Position - origen).Magnitude
			task.delay(math.clamp(distancia / 140, 0.03, 0.8), function()
				if hum.Parent and hum.Health > 0 then
					if combateRef and combateRef.esImpactoMaula then
						combateRef.esImpactoMaula(personaje, modeloHit, hit.Position, 22)
					else
						hum:TakeDamage(22)
						crearChispasImpactoSimple(hit.Position, Color3.fromRGB(255, 178, 72))
					end
				end
			end)
		end
	end

	Debris:AddItem(dardo, 1.4)
end

local function crearToolObjeto(tipoObjeto: string, notificacionRemote: RemoteEvent?, alUsarMartilleador: ((Player) -> ())?): Tool
	local info = INFO_TOOL[tipoObjeto] or { nombre = tipoObjeto, esMelee = false, mensajeUso = "Objeto usado." }
	local tool = Instance.new("Tool")
	tool.Name = info.nombre
	tool.CanBeDropped = true
	tool.RequiresHandle = true
	tool:SetAttribute("TipoObjeto", tipoObjeto)
	tool:SetAttribute("EsArmaCuerpoACuerpo", info.esMelee == true)

	local handle: BasePart

	if info.esMelee then
		local grip = Instance.new("Part")
		grip.Name = "Handle"
		grip.Size = Vector3.new(0.22, 0.24, 0.72)
		grip.Transparency = 1
		grip.CanCollide = false
		grip.CanQuery = false
		grip.CanTouch = false
		grip.Massless = true
		grip.Parent = tool
		handle = grip
		tool.Grip = CFrame.new(0, -0.04, 0.14)

		local zBase, zPunta, colorEstela = AgarreServidor.construirGeometriaArma3D(tipoObjeto, tool, handle, true)
		agregarEstelaHoja(handle, zBase, zPunta, colorEstela)
	elseif tipoObjeto == "PistolaMaula" then
		local grip = Instance.new("Part")
		grip.Name = "Handle"
		grip.Size = Vector3.new(0.22, 0.34, 0.34)
		grip.Color = Color3.fromRGB(48, 46, 50)
		grip.Material = Enum.Material.Metal
		grip.CanCollide = false
		grip.Parent = tool
		handle = grip
		tool.Grip = CFrame.new(0, -0.06, 0.18)

		soldarPiezaArma(handle, parteVisual("CanonMaula", Vector3.new(0.18, 0.24, 1.25), Color3.fromRGB(58, 56, 62), Enum.Material.Metal), CFrame.new(0, 0.16, -0.45))
		soldarPiezaArma(handle, parteVisual("MiraMaula", Vector3.new(0.08, 0.08, 0.22), Color3.fromRGB(238, 168, 56), Enum.Material.Neon), CFrame.new(0, 0.30, -0.85))
	elseif tipoObjeto == "GanchosMontador" then
		local p = Instance.new("Part")
		p.Name = "Handle"
		p.Shape = Enum.PartType.Cylinder
		p.Size = Vector3.new(2.2, 0.22, 0.22)
		p.Color = Color3.fromRGB(154, 122, 84)
		p.Material = Enum.Material.Metal
		p.CanCollide = false
		p.Parent = tool
		handle = p
	elseif tipoObjeto == "CantimploraDestiltraje" then
		local p = Instance.new("Part")
		p.Name = "Handle"
		p.Shape = Enum.PartType.Cylinder
		p.Size = Vector3.new(1.05, 0.72, 0.72)
		p.Color = Color3.fromRGB(78, 60, 44)
		p.Material = Enum.Material.Metal
		p.CanCollide = false
		p.Parent = tool
		handle = p
	elseif tipoObjeto == "FrascoEspecia" then
		local p = Instance.new("Part")
		p.Name = "Handle"
		p.Shape = Enum.PartType.Cylinder
		p.Size = Vector3.new(0.95, 0.56, 0.56)
		p.Color = Color3.fromRGB(234, 162, 54)
		p.Material = Enum.Material.Glass
		p.CanCollide = false
		p.Parent = tool
		local luz = Instance.new("PointLight")
		luz.Color = Color3.fromRGB(234, 162, 54)
		luz.Brightness = 0.9
		luz.Range = 8
		luz.Parent = p
		handle = p
	else
		local p = Instance.new("Part")
		p.Name = "Handle"
		p.Shape = Enum.PartType.Cylinder
		p.Size = Vector3.new(1.95, 0.3, 0.3)
		p.Color = Color3.fromRGB(118, 82, 50)
		p.Material = Enum.Material.Wood
		p.CanCollide = false
		p.Parent = tool
		handle = p
	end

	local ultimoUso = 0
	tool.Activated:Connect(function()
		-- Las armas cuerpo a cuerpo se controlan desde CombateCliente + AccionCombate (evita golpes dobles)
		if info.esMelee then
			return
		end
		local ahora = os.clock()
		local espera = if tipoObjeto == "PistolaMaula" then 0.45 else 1.1
		if ahora - ultimoUso < espera then
			return
		end
		ultimoUso = ahora
		local personaje = tool.Parent
		local jugador = personaje and Players:GetPlayerFromCharacter(personaje)
		if not jugador then
			return
		end

		if tipoObjeto == "Martilleador" and alUsarMartilleador then
			alUsarMartilleador(jugador)
		elseif tipoObjeto == "PistolaMaula" then
			dispararDardoMaula(jugador, handle)
		elseif tipoObjeto == "CantimploraDestiltraje" then
			local hum = personaje and personaje:FindFirstChildOfClass("Humanoid")
			if hum and hum.Health > 0 then
				hum.Health = math.min(hum.MaxHealth, hum.Health + 25)
			end
			if notificacionRemote then
				notificacionRemote:FireClient(jugador, {
					tipo = "objeto",
					titulo = info.nombre,
					texto = info.mensajeUso,
				})
			end
		else
			if notificacionRemote then
				notificacionRemote:FireClient(jugador, {
					tipo = "objeto",
					titulo = info.nombre,
					texto = info.mensajeUso,
				})
			end
		end
	end)

	return tool
end

-- Entrega automaticamente el arma cuerpo a cuerpo de la faccion al elegir casa o reaparecer.
function AgarreServidor.entregarArmaFaccion(jugador: Player, faccionId: string)
	local tipoArma = if faccionId == "Fremen"
		then "Crysknife"
		elseif faccionId == "Harkonnen" then "EspadaHarkonnen"
		else "EspadaAtreides"

	local backpack = jugador:FindFirstChildOfClass("Backpack")
	local personaje = jugador.Character
	if not backpack then
		return
	end

	-- Retira armas de otra faccion si cambio de bando
	for _, contenedor in { backpack, personaje } do
		if contenedor then
			for _, hijo in contenedor:GetChildren() do
				if hijo:IsA("Tool") and hijo:GetAttribute("EsArmaCuerpoACuerpo") == true and hijo:GetAttribute("TipoObjeto") ~= tipoArma then
					hijo:Destroy()
				end
			end
		end
	end

	local existente = (personaje and personaje:FindFirstChild(tipoArma)) or backpack:FindFirstChild(tipoArma)
	if not existente then
		local tool = crearToolObjeto(tipoArma, notificacionRef, alUsarMartilleadorRef)
		tool.Parent = backpack
		local hum = personaje and personaje:FindFirstChildOfClass("Humanoid")
		if hum and hum.Health > 0 then
			hum:EquipTool(tool)
		end
	end
end

local function validoFisico(objeto: any): boolean
	return typeof(objeto) == "Instance"
		and objeto:IsA("BasePart")
		and objeto:IsDescendantOf(workspace)
		and CollectionService:HasTag(objeto, Config.Servidor.EtiquetaAgarrable)
		and not objeto.Anchored
end

local function cercaDelJugador(jugador: Player, objeto: BasePart): boolean
	local personaje = jugador.Character
	local raiz = personaje and personaje:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not raiz then
		return false
	end
	return (raiz.Position - objeto.Position).Magnitude <= Config.Servidor.MaxDistanciaAgarre
end

local function liberarObjeto(objeto: BasePart)
	objeto:SetAttribute("HeldBy", nil)
	pcall(function()
		objeto:SetNetworkOwnershipAuto()
	end)
end

function AgarreServidor.start(remotes: Folder, alAgarrar: ((Player, BasePart) -> ())?, alUsarMartilleador: ((Player) -> ())?, combate: any?)
	combateRef = combate
	alUsarMartilleadorRef = alUsarMartilleador
	local pedir = remotes:WaitForChild("PedirAgarre") :: RemoteEvent
	local soltar = remotes:WaitForChild("Soltar") :: RemoteEvent
	local notificacion = remotes:WaitForChild("NotificacionDune") :: RemoteEvent
	notificacionRef = notificacion

	-- 1) Recogida directa con [E] (ProximityPrompt) -> equipa Tool 3D real en la mano del jugador
	local function conectarObjeto(objeto: Instance)
		if not objeto:IsA("BasePart") then
			return
		end
		local prompt = objeto:FindFirstChild("CogerObjeto") :: ProximityPrompt?
		if not prompt then
			return
		end
		prompt.Triggered:Connect(function(jugador)
			local tipoObjeto = tostring(objeto:GetAttribute("TipoObjeto") or objeto.Name)
			local info = INFO_TOOL[tipoObjeto]
			local nombreTool = info and info.nombre or tipoObjeto

			local backpack = jugador:FindFirstChildOfClass("Backpack")
			local personaje = jugador.Character
			local hum = personaje and personaje:FindFirstChildOfClass("Humanoid")

			local existente = (personaje and personaje:FindFirstChild(nombreTool)) or (backpack and backpack:FindFirstChild(nombreTool))
			if existente and existente:IsA("Tool") then
				if hum then
					hum:EquipTool(existente)
				end
			else
				local tool = crearToolObjeto(tipoObjeto, notificacion, alUsarMartilleador)
				if backpack then
					tool.Parent = backpack
				end
				if hum then
					hum:EquipTool(tool)
				end
			end

			if alAgarrar then
				alAgarrar(jugador, objeto)
			end
			notificacion:FireClient(jugador, {
				tipo = "objeto",
				titulo = nombreTool,
				texto = info and info.mensajeCoger or ("Has recogido " .. nombreTool .. "."),
			})
		end)
	end

	for _, obj in CollectionService:GetTagged(Config.Servidor.EtiquetaAgarrable) do
		conectarObjeto(obj)
	end
	CollectionService:GetInstanceAddedSignal(Config.Servidor.EtiquetaAgarrable):Connect(conectarObjeto)

	-- 2) Agarre fisico por red para VR (Meta Quest)
	pedir.OnServerEvent:Connect(function(jugador, objeto)
		local ahora = os.clock()
		if (ultimaPeticion[jugador] or 0) > ahora - 0.1 then
			return
		end
		ultimaPeticion[jugador] = ahora
		if not validoFisico(objeto) or not cercaDelJugador(jugador, objeto) then
			return
		end

		local duenio = objeto:GetAttribute("HeldBy")
		if duenio and duenio ~= jugador.UserId then
			return
		end

		local ok = pcall(function()
			objeto:SetNetworkOwner(jugador)
		end)
		if ok then
			objeto:SetAttribute("HeldBy", jugador.UserId)
			if alAgarrar then
				alAgarrar(jugador, objeto)
			end
		end
	end)

	soltar.OnServerEvent:Connect(function(jugador, objeto)
		if not validoFisico(objeto) or objeto:GetAttribute("HeldBy") ~= jugador.UserId then
			return
		end
		objeto:SetAttribute("HeldBy", nil)
		task.delay(3, function()
			if objeto.Parent and objeto:GetAttribute("HeldBy") == nil then
				pcall(function()
					objeto:SetNetworkOwnershipAuto()
				end)
			end
		end)
	end)

	local function liberarObjetosDelJugador(jugador: Player)
		for _, objeto in CollectionService:GetTagged(Config.Servidor.EtiquetaAgarrable) do
			if objeto:IsA("BasePart") and objeto:GetAttribute("HeldBy") == jugador.UserId then
				liberarObjeto(objeto)
			end
		end
	end

	local function conectarPersonaje(jugador: Player, personaje: Model)
		local humanoide = personaje:FindFirstChildOfClass("Humanoid")
		if humanoide then
			humanoide.Died:Connect(function()
				liberarObjetosDelJugador(jugador)
			end)
		end
		task.defer(function()
			if jugador:GetAttribute("FaccionConfirmada") == true then
				AgarreServidor.entregarArmaFaccion(jugador, tostring(jugador:GetAttribute("Faccion") or "Atreides"))
			end
		end)
	end

	local function conectarJugador(jugador: Player)
		jugador.CharacterAdded:Connect(function(personaje)
			conectarPersonaje(jugador, personaje)
		end)
		jugador.CharacterRemoving:Connect(function()
			liberarObjetosDelJugador(jugador)
		end)
		if jugador.Character then
			conectarPersonaje(jugador, jugador.Character)
		end
	end

	for _, jugador in Players:GetPlayers() do
		conectarJugador(jugador)
	end
	Players.PlayerAdded:Connect(conectarJugador)
	Players.PlayerRemoving:Connect(function(jugador)
		ultimaPeticion[jugador] = nil
		liberarObjetosDelJugador(jugador)
	end)

	task.spawn(function()
		while true do
			task.wait(0.5)
			for _, objeto in CollectionService:GetTagged(Config.Servidor.EtiquetaAgarrable) do
				if objeto:IsA("BasePart") then
					local heldBy = objeto:GetAttribute("HeldBy")
					if heldBy ~= nil then
						local dueno = if typeof(heldBy) == "number" then Players:GetPlayerByUserId(heldBy) else nil
						local personaje = dueno and dueno.Character
						local raiz = personaje and personaje:FindFirstChild("HumanoidRootPart") :: BasePart?
						if not raiz or (raiz.Position - objeto.Position).Magnitude > Config.Servidor.MaxDistanciaAgarre * 2 then
							liberarObjeto(objeto)
						end
					end
				end
			end
		end
	end)
end

return AgarreServidor
