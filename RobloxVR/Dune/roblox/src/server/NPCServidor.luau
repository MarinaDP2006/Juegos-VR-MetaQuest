-- Personajes humanos realistas de Dune (cero robots): avatares vestidos con ropa, pelo, arma personal y dialogos dinamicos de mision.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Shared = ReplicatedStorage:WaitForChild("Dune")
local Config = require(Shared:WaitForChild("Config"))

local NPCServidor = {}

type DefinicionNPC = {
	id: string,
	nombre: string,
	titulo: string,
	faccion: string,
	lugar: string,
	desplazamiento: Vector3,
	mirarHacia: Vector3,
	plantilla: string, -- "PersonajeHombreRthro" | "PersonajeMujerR15" | "SoldadoRthro"
	arma: string, -- "EspadaAtreides" | "Crysknife" | "PistolaMaula" | "GanchosMontador"
	colorPiel: Color3,
	colorTorso: Color3,
	colorPiernas: Color3,
	colorCapa: Color3,
	colorAcento: Color3,
	ojosIbad: boolean,
	dialogo: string,
}

local LISTA_NPC: { DefinicionNPC } = {
	{
		id = "PaulAtreides",
		nombre = "Paul Atreides",
		titulo = "Heredero de la Casa Atreides",
		faccion = "Atreides",
		lugar = "Arrakeen",
		desplazamiento = Vector3.new(5, 0.95, -18),
		mirarHacia = Vector3.new(0, 0.95, 14),
		plantilla = "PersonajeHombreRthro",
		arma = "EspadaAtreides",
		colorPiel = Color3.fromRGB(224, 186, 158),
		colorTorso = Color3.fromRGB(48, 72, 56),
		colorPiernas = Color3.fromRGB(32, 38, 34),
		colorCapa = Color3.fromRGB(36, 56, 44),
		colorAcento = Color3.fromRGB(224, 186, 104),
		ojosIbad = false,
		dialogo = "El miedo mata la mente. Explora el Palacio de Arrakeen, recoge tu equipo con Gurney y sobrevuela el desierto en ornitoptero.",
	},
	{
		id = "GurneyHalleck",
		nombre = "Gurney Halleck",
		titulo = "Maestro de Armas Atreides",
		faccion = "Atreides",
		lugar = "Arrakeen",
		desplazamiento = Vector3.new(-13, 0.95, 8.5),
		mirarHacia = Vector3.new(-13, 0.95, 4),
		plantilla = "SoldadoRthro",
		arma = "EspadaAtreides",
		colorPiel = Color3.fromRGB(206, 164, 132),
		colorTorso = Color3.fromRGB(64, 76, 66),
		colorPiernas = Color3.fromRGB(40, 44, 40),
		colorCapa = Color3.fromRGB(54, 62, 54),
		colorAcento = Color3.fromRGB(204, 162, 86),
		ojosIbad = false,
		dialogo = "La lucha no es cuestion de humor, muchacho. Acercate a la mesa y pulsa E para equipar tu Espada Atreides, Cantimplora, Pistola Maula o Martilleador.",
	},
	{
		id = "DuncanIdaho",
		nombre = "Duncan Idaho",
		titulo = "Maestro de Espadas y Piloto",
		faccion = "Atreides",
		lugar = "ZonaAterrizaje",
		desplazamiento = Vector3.new(-8, 1.6, 5),
		mirarHacia = Vector3.new(-12, 1.6, 14),
		plantilla = "SoldadoRthro",
		arma = "EspadaAtreides",
		colorPiel = Color3.fromRGB(204, 158, 124),
		colorTorso = Color3.fromRGB(68, 78, 70),
		colorPiernas = Color3.fromRGB(42, 46, 42),
		colorCapa = Color3.fromRGB(78, 74, 60),
		colorAcento = Color3.fromRGB(214, 178, 94),
		ojosIbad = false,
		dialogo = "Los ornitopteros y el VTOL estan listos en pista. Pulsa F junto a cualquier nave para sentarte y volar libremente por todo Arrakis.",
	},
	{
		id = "LietKynes",
		nombre = "Dra. Liet-Kynes",
		titulo = "Planetologa Imperial",
		faccion = "Fremen",
		lugar = "Refugios",
		desplazamiento = Vector3.new(7, 0.6, 10),
		mirarHacia = Vector3.new(0, 0.6, 17),
		plantilla = "PersonajeMujerR15",
		arma = "PistolaMaula",
		colorPiel = Color3.fromRGB(168, 122, 88),
		colorTorso = Color3.fromRGB(98, 82, 62),
		colorPiernas = Color3.fromRGB(56, 48, 38),
		colorCapa = Color3.fromRGB(134, 108, 76),
		colorAcento = Color3.fromRGB(78, 182, 245),
		ojosIbad = true,
		dialogo = "Arrakis podria ser un paraiso si entendemos el ciclo del gusano y el agua. Lleva siempre tu destiltraje antes de entrar en el Erg Profundo.",
	},
	{
		id = "ExploradorCanones",
		nombre = "Fedaykin de la Muralla",
		titulo = "Vigia de la Cuenca Hagga",
		faccion = "Fremen",
		lugar = "Canyones",
		desplazamiento = Vector3.new(-32, 0.5, -3),
		mirarHacia = Vector3.new(-10, 0.5, 0),
		plantilla = "PersonajeHombreRthro",
		arma = "Crysknife",
		colorPiel = Color3.fromRGB(174, 128, 94),
		colorTorso = Color3.fromRGB(102, 82, 58),
		colorPiernas = Color3.fromRGB(58, 48, 36),
		colorCapa = Color3.fromRGB(154, 124, 84),
		colorAcento = Color3.fromRGB(78, 182, 245),
		ojosIbad = true,
		dialogo = "La roca de la Muralla Escudo detiene a Shai-Hulud. Al oeste se oculta Sietch Tabr; al este, el Mar de Dunas devora a quien corre con ritmo.",
	},
	{
		id = "Stilgar",
		nombre = "Stilgar",
		titulo = "Naib de Sietch Tabr",
		faccion = "Fremen",
		lugar = "SietchTabr",
		desplazamiento = Vector3.new(5, 0.6, 4),
		mirarHacia = Vector3.new(0, 0.6, -18),
		plantilla = "PersonajeHombreRthro",
		arma = "Crysknife",
		colorPiel = Color3.fromRGB(178, 134, 100),
		colorTorso = Color3.fromRGB(76, 62, 48),
		colorPiernas = Color3.fromRGB(46, 38, 32),
		colorCapa = Color3.fromRGB(118, 94, 66),
		colorAcento = Color3.fromRGB(84, 186, 255),
		ojosIbad = true,
		dialogo = "El agua de Sietch Tabr pertenece a la tribu. Toma un Crysknife, Ganchos de Montador y un Martilleador: solo un Fremen puede cabalgar a Shai-Hulud.",
	},
	{
		id = "Chani",
		nombre = "Chani",
		titulo = "Guerrera Fremen",
		faccion = "Fremen",
		lugar = "CamposEspecia",
		desplazamiento = Vector3.new(-6, 0.2, 14),
		mirarHacia = Vector3.new(-16, 0.2, 22),
		plantilla = "PersonajeMujerR15",
		arma = "Crysknife",
		colorPiel = Color3.fromRGB(184, 138, 102),
		colorTorso = Color3.fromRGB(92, 74, 54),
		colorPiernas = Color3.fromRGB(54, 44, 34),
		colorCapa = Color3.fromRGB(142, 112, 76),
		colorAcento = Color3.fromRGB(84, 186, 255),
		ojosIbad = true,
		dialogo = "Escucha el desierto. Si corres sobre la arena abierta, Shai-Hulud sentira tu ritmo, emergera tras de ti y no tendra piedad. Camina despacio.",
	},
	{
		id = "RabbanHarkonnen",
		nombre = "Comandante Rabban",
		titulo = "Senor de Carthag",
		faccion = "Harkonnen",
		lugar = "InstalacionesHarkonnen",
		desplazamiento = Vector3.new(-3, 0.8, 16),
		mirarHacia = Vector3.new(-8, 0.8, 22),
		plantilla = "SoldadoRthro",
		arma = "PistolaMaula",
		colorPiel = Color3.fromRGB(228, 224, 222),
		colorTorso = Color3.fromRGB(32, 30, 32),
		colorPiernas = Color3.fromRGB(22, 20, 22),
		colorCapa = Color3.fromRGB(48, 24, 22),
		colorAcento = Color3.fromRGB(238, 126, 52),
		ojosIbad = false,
		dialogo = "Carthag exprime cada gramo de melange de este planeta. Entra a la fundicion o toma nuestro transporte blindado en la plataforma.",
	},
}

-- Suelda una pieza decorativa (arma, capa, insignia, ojos) a una parte del NPC: asi se mueve con el aunque camine o se recoloque.
local function soldarANPC(pieza: BasePart, padre: BasePart, modelo: Model)
	pieza.Anchored = false
	pieza.CanCollide = false
	pieza.CanQuery = false
	pieza.CanTouch = false
	pieza.Massless = true
	pieza.Parent = modelo
	local w = Instance.new("WeldConstraint")
	w.Part0 = padre
	w.Part1 = pieza
	w.Parent = pieza
end

-- Coloca un arma personal visible en la mano derecha del personaje (Espada PBR, Crysknife PBR, Pistola Maula o Ganchos).
local function equiparArmaVisual(modelo: Model, tipoArma: string)
	local mano = (modelo:FindFirstChild("RightHand") or modelo:FindFirstChild("Right Arm") or modelo:FindFirstChild("UpperTorso")) :: BasePart?
	if not mano then
		return
	end
	local modelos = ServerStorage:FindFirstChild("Modelos")

	if tipoArma == "EspadaAtreides" then
		local espadaPBR = modelos and modelos:FindFirstChild("EspadaAtreidesPBR")
		local mesh = espadaPBR and espadaPBR:FindFirstChildWhichIsA("MeshPart", true)
		if mesh then
			local clon = mesh:Clone()
			clon.Name = "ArmaPersonal"
			clon.Size = Vector3.new(0.22, 3.2, 0.42)
			clon.CFrame = mano.CFrame * CFrame.new(0, -0.35, -1.2) * CFrame.Angles(math.rad(-82), 0, 0)
			soldarANPC(clon, mano, modelo)
			return
		end
	elseif tipoArma == "Crysknife" then
		local cuchilloPBR = modelos and modelos:FindFirstChild("CuchilloPBR")
		local mesh = cuchilloPBR and cuchilloPBR:FindFirstChildWhichIsA("MeshPart", true)
		if mesh then
			local clon = mesh:Clone()
			clon.Name = "ArmaPersonal"
			clon.Size = Vector3.new(0.18, 1.85, 0.36)
			clon.Color = Color3.fromRGB(236, 228, 208)
			clon.CFrame = mano.CFrame * CFrame.new(0, -0.25, -0.85) * CFrame.Angles(math.rad(-85), 0, 0)
			soldarANPC(clon, mano, modelo)
			return
		end
	end

	-- Fallback limpio para Pistola Maula / Ganchos / arma si no existe MeshPart
	local p = Instance.new("Part")
	p.Name = "ArmaPersonal"
	if tipoArma == "PistolaMaula" then
		p.Size = Vector3.new(0.22, 0.52, 1.15)
		p.Color = Color3.fromRGB(44, 42, 46)
		p.Material = Enum.Material.Metal
		p.CFrame = mano.CFrame * CFrame.new(0, -0.15, -0.55)
	else
		p.Size = Vector3.new(0.14, 0.22, 2.4)
		p.Color = Color3.fromRGB(210, 212, 218)
		p.Material = Enum.Material.Metal
		p.CFrame = mano.CFrame * CFrame.new(0, -0.25, -1.1)
	end
	soldarANPC(p, mano, modelo)
end

-- Agrega detalles de Dune al avatar humano (capa de faccion, insignia y Ojos de Ibad si es Fremen).
-- Medidas segun el tamano real del torso y la cabeza, igual que en VestuarioServidor, para que nada flote ni se hunda.
local function vestirDetallesDune(modelo: Model, def: DefinicionNPC)
	local torso = (modelo:FindFirstChild("UpperTorso") or modelo:FindFirstChild("Torso")) :: BasePart?
	if torso then
		local escala = torso.Size.X / 2
		local zEspalda = torso.Size.Z / 2

		local capa = Instance.new("Part")
		capa.Name = "CapaDune"
		capa.Size = Vector3.new(1.55 * escala, 2.2 * escala, 0.06)
		capa.Color = def.colorCapa
		capa.Material = Enum.Material.Fabric
		capa.CastShadow = true
		capa.CFrame = torso.CFrame * CFrame.new(0, -0.55 * escala, zEspalda + 0.08) * CFrame.Angles(math.rad(5), 0, 0)
		soldarANPC(capa, torso, modelo)

		local insignia = Instance.new("Part")
		insignia.Name = "InsigniaFaccion"
		insignia.Size = Vector3.new(0.36, 0.36, 0.08) * escala
		insignia.Color = def.colorAcento
		insignia.Material = Enum.Material.Metal
		insignia.CFrame = torso.CFrame * CFrame.new(0.28 * escala, 0.25 * escala, -(zEspalda + 0.05))
		soldarANPC(insignia, torso, modelo)
	end

	local cabeza = modelo:FindFirstChild("Head") :: BasePart?
	if cabeza and def.ojosIbad then
		local azul = Color3.fromRGB(64, 184, 255)
		local escalaCara = cabeza.Size.X / 1.2
		local zCara = -(cabeza.Size.Z / 2 + 0.03)
		for _, lado in { { nombre = "OjoIbadIzq", x = -0.21 }, { nombre = "OjoIbadDer", x = 0.21 } } do
			local ojo = Instance.new("Part")
			ojo.Name = lado.nombre
			ojo.Size = Vector3.new(0.13 * escalaCara, 0.09 * escalaCara, 0.06)
			ojo.Color = azul
			ojo.Material = Enum.Material.Neon
			ojo.Transparency = 0.25
			ojo.CastShadow = false
			ojo.CFrame = cabeza.CFrame * CFrame.new(lado.x * escalaCara, 0.1 * escalaCara, zCara)
			soldarANPC(ojo, cabeza, modelo)
		end
	end

	equiparArmaVisual(modelo, def.arma)
end

-- Las tres plantillas (hombre Rthro, soldado Rthro y mujer R15) se visten con los colores de su faccion.
local PLANTILLAS_TENIBLES = {
	PersonajeHombreRthro = true,
	SoldadoRthro = true,
	PersonajeMujerR15 = true,
}
-- Solo a los hombres Rthro se les oscurece el pelo (Paul, Stilgar...); Chani y Kynes conservan el suyo.
local PLANTILLAS_PELO_OSCURO = {
	PersonajeHombreRthro = true,
	SoldadoRthro = true,
}

local function esPelo(acc: Accessory): boolean
	if acc.AccessoryType == Enum.AccessoryType.Hair then
		return true
	end
	local n = string.lower(acc.Name)
	return n:find("hair") ~= nil or n:find("pelo") ~= nil
end

-- Clona un avatar humano real revisado de ServerStorage/Modelos (con ropa, pelo y rostro) y lo apoya exactamente sobre la plaza.
local function clonarAvatarHumanoReal(def: DefinicionNPC, baseCF: CFrame): (Model?, BasePart?)
	local carpeta = ServerStorage:FindFirstChild("Modelos")
	if not carpeta then
		return nil, nil
	end
	local plantilla = carpeta:FindFirstChild(def.plantilla)
	if not (plantilla and plantilla:IsA("Model")) then
		return nil, nil
	end

	local clon = plantilla:Clone()
	clon.Name = def.id

	local tenible = PLANTILLAS_TENIBLES[def.plantilla] == true
	for _, desc in clon:GetDescendants() do
		local enAccesorio = desc:FindFirstAncestorWhichIsA("Accessory") ~= nil
		if desc:IsA("LuaSourceContainer") then
			desc:Destroy()
		elseif desc:IsA("SurfaceAppearance") and tenible and not enAccesorio and not (desc.Parent and desc.Parent.Name == "Head") then
			-- Fuera la textura de ropa del cuerpo; se conservan las del pelo y la cara
			desc:Destroy()
		elseif (desc:IsA("Shirt") or desc:IsA("Pants") or desc:IsA("ShirtGraphic")) and tenible then
			desc:Destroy()
		elseif desc:IsA("BasePart") then
			desc.Anchored = true
			-- Sin colision: nada de bloque invisible que empuje al jugador (el ProximityPrompt no la necesita)
			desc.CanCollide = false
			if tenible and not enAccesorio then
				local n = desc.Name
				if n:find("Torso") or n:find("Arm") or n:find("Hand") then
					desc.Color = def.colorTorso
					desc.Material = Enum.Material.Fabric
					if desc:IsA("MeshPart") then
						desc.TextureID = ""
					end
				elseif n:find("Leg") or n:find("Foot") then
					desc.Color = def.colorPiernas
					desc.Material = Enum.Material.Fabric
					if desc:IsA("MeshPart") then
						desc.TextureID = ""
					end
				elseif n == "Head" then
					desc.Color = def.colorPiel
				end
			end
		elseif desc:IsA("Humanoid") then
			desc.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
			desc.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
		end
	end
	if PLANTILLAS_PELO_OSCURO[def.plantilla] then
		-- Tine solo el pelo (no sombreros ni gafas) a tono oscuro fiel a Paul Atreides y Stilgar
		for _, acc in clon:GetChildren() do
			if acc:IsA("Accessory") and esPelo(acc) then
				local h = acc:FindFirstChild("Handle")
				if h and h:IsA("BasePart") then
					h.Color = Color3.fromRGB(36, 28, 24)
					if h:IsA("MeshPart") then
						h.TextureID = ""
					end
				end
			end
		end
	end

	-- Alinea la orientacion y apoya la suela de los pies exactamente en baseCF.Position.Y
	clon:PivotTo(baseCF)
	local boxCF, boxSize = clon:GetBoundingBox()
	local piesY = boxCF.Position.Y - boxSize.Y / 2
	local ajusteY = baseCF.Position.Y - piesY
	clon:PivotTo(clon:GetPivot() + Vector3.new(0, ajusteY, 0))

	vestirDetallesDune(clon, def)

	local ancla = (clon:FindFirstChild("UpperTorso") or clon:FindFirstChild("HumanoidRootPart") or clon.PrimaryPart or clon:FindFirstChildWhichIsA("BasePart", true)) :: BasePart?
	return clon, ancla
end

-- Fallback humano R15 proporcionado (nunca robot) si se ejecuta fuera de Dune.rbxlx sin ServerStorage/Modelos.
local function construirHumanoideFallback(def: DefinicionNPC, baseCF: CFrame): (Model?, BasePart?)
	local desc = Instance.new("HumanoidDescription")
	desc.BodyTypeScale = 0.85
	desc.ProportionScale = 0.65
	desc.HeightScale = 1.04
	desc.WidthScale = 0.96
	desc.DepthScale = 0.94
	desc.HeadScale = 0.94
	desc.HeadColor = def.colorPiel
	desc.TorsoColor = def.colorTorso
	desc.LeftArmColor = def.colorTorso
	desc.RightArmColor = def.colorTorso
	desc.LeftLegColor = def.colorPiernas
	desc.RightLegColor = def.colorPiernas

	local ok, modelo = pcall(function()
		return Players:CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R15)
	end)
	if not (ok and modelo and modelo:IsA("Model")) then
		return nil, nil
	end

	modelo.Name = def.id
	local hum = modelo:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	end
	for _, d in modelo:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
			d.Material = if d.Name == "Head" then Enum.Material.SmoothPlastic else Enum.Material.Fabric
		end
	end

	local raiz = modelo:FindFirstChild("HumanoidRootPart") :: BasePart?
	if raiz then
		modelo.PrimaryPart = raiz
		modelo:PivotTo(baseCF * CFrame.new(0, 3.15, 0))
	end

	vestirDetallesDune(modelo, def)
	local ancla = (modelo:FindFirstChild("UpperTorso") or raiz) :: BasePart?
	return modelo, ancla
end

local function agregarEtiquetaYPrompt(ancla: BasePart, def: DefinicionNPC, dialogoRemote: RemoteEvent, campana: any)
	local cartel = Instance.new("BillboardGui")
	cartel.Name = "NombreNPC"
	cartel.Size = UDim2.fromOffset(235, 50)
	cartel.StudsOffset = Vector3.new(0, 3.6, 0)
	cartel.MaxDistance = 54
	cartel.AlwaysOnTop = false
	cartel.Parent = ancla

	local marco = Instance.new("Frame")
	marco.Size = UDim2.fromScale(1, 1)
	marco.BackgroundColor3 = Color3.fromRGB(20, 16, 12)
	marco.BackgroundTransparency = 0.22
	marco.Parent = cartel

	local esquinas = Instance.new("UICorner")
	esquinas.CornerRadius = UDim.new(0, 8)
	esquinas.Parent = marco

	local borde = Instance.new("UIStroke")
	borde.Color = def.colorAcento
	borde.Thickness = 1.3
	borde.Transparency = 0.28
	borde.Parent = marco

	local nombreLbl = Instance.new("TextLabel")
	nombreLbl.Position = UDim2.fromOffset(6, 4)
	nombreLbl.Size = UDim2.new(1, -12, 0, 22)
	nombreLbl.BackgroundTransparency = 1
	nombreLbl.TextColor3 = Color3.fromRGB(246, 216, 154)
	nombreLbl.Font = Enum.Font.Michroma
	nombreLbl.TextSize = 12
	nombreLbl.Text = string.upper(def.nombre)
	nombreLbl.Parent = marco

	local subLbl = Instance.new("TextLabel")
	subLbl.Position = UDim2.fromOffset(6, 26)
	subLbl.Size = UDim2.new(1, -12, 0, 18)
	subLbl.BackgroundTransparency = 1
	subLbl.TextColor3 = Color3.fromRGB(204, 190, 168)
	subLbl.Font = Enum.Font.Jura
	subLbl.TextSize = 12
	subLbl.Text = def.titulo .. " · " .. def.faccion
	subLbl.Parent = marco

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "HablarNPC"
	prompt.ActionText = "Hablar"
	prompt.ObjectText = def.nombre
	prompt.KeyboardKeyCode = Enum.KeyCode.F
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 16
	prompt.RequiresLineOfSight = false
	prompt.Parent = ancla

	prompt.Triggered:Connect(function(jugador)
		local textoMision = campana.registrarHablado(jugador, def.id)
		dialogoRemote:FireClient(jugador, {
			npcId = def.id,
			nombre = def.nombre,
			faccion = def.faccion,
			texto = textoMision or def.dialogo,
		})
	end)
end

function NPCServidor.start(remotes: Folder, campana: any)
	local dialogoRemote = remotes:WaitForChild("DialogoNPC") :: RemoteEvent

	local existente = workspace:FindFirstChild("NPCsDune")
	if existente then
		existente:Destroy()
	end
	local carpeta = Instance.new("Folder")
	carpeta.Name = "NPCsDune"
	carpeta.Parent = workspace

	local creados = 0
	for _, def in LISTA_NPC do
		if creados >= Config.MaxNPC then
			break
		end
		local infoLugar = Config.LugaresInfo[def.lugar]
		if infoLugar then
			local pos = infoLugar.centro + def.desplazamiento
			local objetivo = infoLugar.centro + def.mirarHacia
			local baseCF = CFrame.lookAt(pos, Vector3.new(objetivo.X, pos.Y, objetivo.Z))

			local modelo, ancla = clonarAvatarHumanoReal(def, baseCF)
			if not (modelo and ancla) then
				modelo, ancla = construirHumanoideFallback(def, baseCF)
			end

			if modelo and ancla then
				modelo.Parent = carpeta
				agregarEtiquetaYPrompt(ancla, def, dialogoRemote, campana)
				creados += 1
			end
		end
	end

	print("[Dune] Personajes humanos de Dune cargados:", creados)
end

return NPCServidor
