-- Shai-Hulud colosal unico (singleton estricto):
-- Cuerpo segmentado con 5 placas acorazadas por anillo, boca HUECA de 3 petalos con 36 dientes marfil hacia dentro,
-- chorro denso de arena al emerger, patrulla, persecucion y monta Fremen con 2 Ganchos y cuerdas 3D tensas.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Dune")
local Config = require(Shared:WaitForChild("Config"))

local GusanoServidor = {}

local NUM_SEGMENTOS = 28
local ESPACIADO = 5.2
local ANGULOS_PLACAS = { math.rad(-100), math.rad(-50), 0, math.rad(50), math.rad(100) }

local gusanoActual: {
	modelo: Model,
	segmentos: { Part },
	anillos: { [number]: Part },
	placasPorSeg: { [number]: { WedgePart } },
	labioAnillo: { Part },
	dientesAnillo: { Part },
	boca: Part,
	garganta: Part,
	petalos: { Part },
	dientesPorPetalo: { { Part } },
	monticulo: BasePart,
	chorroEmerger: BasePart,
	ganchos: { Part },
	cuerdas: { Part },
	apertura: number,
	modo: string, -- "perseguir" | "montar" | "emerge" | "sumergir" | "patrulla"
	objetivo: Player?,
	jinete: Player?,
	posicionCabeza: Vector3,
	yaw: number,
	giroInput: number,
	historial: { Vector3 },
	inicio: number,
	desmontarSolicitado: boolean,
}? = nil

local notificacionRemote: RemoteEvent? = nil
local estadoVueloRemote: RemoteEvent? = nil
local detectarArenaAbiertaFn: ((Vector3) -> boolean)? = nil

local rayParamsTerrain = RaycastParams.new()
rayParamsTerrain.FilterType = Enum.RaycastFilterType.Include
rayParamsTerrain.FilterDescendantsInstances = { workspace.Terrain }

local function alturaTerrenoReal(x: number, z: number): number
	local hit = workspace:Raycast(Vector3.new(x, 120, z), Vector3.new(0, -180, 0), rayParamsTerrain)
	if hit then
		return hit.Position.Y
	end
	local onda = math.noise(x / 180, z / 180, 1.7) * 14 + math.noise(x / 68, z / 68, 4.2) * 4.5
	return math.clamp(onda + 4, 1, 18)
end

local function limpiarTodosLosGusanosEnWorkspace()
	for _, hijo in workspace:GetChildren() do
		local nombre = string.lower(hijo.Name)
		if nombre:find("shaihulud") or nombre:find("gusano") or nombre:find("sandworm") then
			hijo:Destroy()
		end
	end
end

local function crearParteAnclada(modelo: Model, nombre: string, forma: Enum.PartType?, tam: Vector3, color: Color3, mat: Enum.Material, sombra: boolean): Part
	local p = Instance.new("Part")
	p.Name = nombre
	if forma then
		p.Shape = forma
	end
	p.Size = tam
	p.Color = color
	p.Material = mat
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = sombra
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = modelo
	if not forma then
		local m = Instance.new("SpecialMesh")
		m.MeshType = Enum.MeshType.Sphere
		m.Parent = p
	end
	return p
end

local function crearEmisorArena(padre: BasePart, tamano: number, tasa: number, velMin: number?, velMax: number?): ParticleEmitter
	local p = Instance.new("ParticleEmitter")
	p.Name = "TormentaArenaGusano"
	p.Color = ColorSequence.new(Color3.fromRGB(218, 178, 122), Color3.fromRGB(168, 128, 78))
	p.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, tamano * 0.55),
		NumberSequenceKeypoint.new(0.5, tamano * 1.4),
		NumberSequenceKeypoint.new(1, tamano * 2.1),
	})
	p.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.30),
		NumberSequenceKeypoint.new(0.6, 0.55),
		NumberSequenceKeypoint.new(1, 1),
	})
	p.Lifetime = NumberRange.new(1.0, 2.0)
	p.Rate = tasa
	p.Speed = NumberRange.new(velMin or 14, velMax or 34)
	p.SpreadAngle = Vector2.new(65, 65)
	p.Acceleration = Vector3.new(0, -34, 0)
	p.RotSpeed = NumberRange.new(-45, 45)
	p.Parent = padre
	return p
end

-- Coloca la boca hueca de 12 segmentos anulares + 12 dientes internos + 3 petalos abiertos con 24 dientes marfil hacia dentro.
local function colocarBocaYPetalos(g: any)
	local boca = g.boca :: Part
	local cfBoca = boca.CFrame
	local radioBorde = (boca.Size.Y / 2) * 0.84

	-- Anillo hueco frontal (12 segmentos alrededor del tunel vacio) y 12 dientes de la corona interna
	for k = 1, 12 do
		local ang = math.rad((k - 1) * 30)
		local segLabio = g.labioAnillo[k]
		if segLabio then
			segLabio.CFrame = cfBoca * CFrame.Angles(ang, 0, 0) * CFrame.new(2.2, radioBorde, 0)
		end
		local dienteAnillo = g.dientesAnillo[k]
		if dienteAnillo then
			local largoD = dienteAnillo.Size.Y
			dienteAnillo.CFrame = cfBoca
				* CFrame.Angles(ang + math.rad(15), 0, 0)
				* CFrame.new(4.2, radioBorde - largoD * 0.36, 0)
				* CFrame.Angles(0, 0, math.rad(-22))
		end
	end

	-- Fondo negro mate de la garganta al fondo del tunel hueco (cero masa naranja)
	g.garganta.CFrame = cfBoca * CFrame.new(-4.8, 0, 0)

	-- 3 petalos tri-radiales articulados desde el borde frontal del anillo hueco + 24 dientes largos (8 por petalo)
	local theta = math.rad(-26 + 76 * g.apertura)
	for pIdx, petalo in g.petalos do
		local ang = petalo:GetAttribute("Angulo") or 0
		local bisagra = cfBoca * CFrame.new(5.8, 0, 0) * CFrame.Angles(ang, 0, 0) * CFrame.new(0, radioBorde * 0.94, 0)
		local cfPetalo = bisagra * CFrame.Angles(0, 0, theta) * CFrame.new(petalo.Size.X * 0.44, 0, 0)
		petalo.CFrame = cfPetalo

		local lista = g.dientesPorPetalo[pIdx]
		if lista then
			for k, diente in lista do
				local esFilaInterna = k > 4
				local col = ((k - 1) % 4) + 1
				local largo = diente.Size.Y
				local x = petalo.Size.X * (if esFilaInterna then -0.18 + col * 0.14 else -0.04 + col * 0.14)
				local z = (col - 2.5) * (petalo.Size.Z * 0.21)
				diente.CFrame = cfPetalo * CFrame.new(x, -(largo * 0.42), z) * CFrame.Angles(0, 0, math.rad(-22))
			end
		end
	end
end

local function construirShaiHulud(posInicial: Vector3)
	limpiarTodosLosGusanosEnWorkspace()

	local modelo = Instance.new("Model")
	modelo.Name = "ShaiHuludColosal"
	modelo.Parent = workspace

	local segmentos: { Part } = {}
	local anillos: { [number]: Part } = {}
	local placasPorSeg: { [number]: { WedgePart } } = {}
	local labioAnillo: { Part } = {}
	local dientesAnillo: { Part } = {}
	local tonos = {
		Color3.fromRGB(142, 110, 78),
		Color3.fromRGB(126, 98, 68),
		Color3.fromRGB(152, 118, 84),
		Color3.fromRGB(114, 88, 62),
	}

	local bocaPart: Part = nil :: any
	local gargantaPart: Part = nil :: any
	local petalos: { Part } = {}
	local dientesPorPetalo: { { Part } } = {}
	local diametroBoca = 29

	for i = 1, NUM_SEGMENTOS do
		local t = (i - 1) / (NUM_SEGMENTOS - 1)
		local diametro = diametroBoca * (1 - t * 0.72)
		local largoSegmento = if i == 1 then 12.4 else 12.0

		local mat = if i % 3 == 0 then Enum.Material.Basalt elseif i % 2 == 0 then Enum.Material.Limestone else Enum.Material.Slate
		local seg = crearParteAnclada(
			modelo,
			"Segmento_" .. i,
			nil,
			Vector3.new(largoSegmento, diametro * 0.94, diametro * 1.04),
			tonos[((i - 1) % #tonos) + 1],
			mat,
			i ~= 1
		)
		seg.CanCollide = (i >= 2 and i <= 6) -- Lomo solido para cabalgar al gusano
		seg.CFrame = CFrame.new(posInicial - Vector3.new(0, 26, i * ESPACIADO))

		if i == 1 then
			-- Nucleo invisible del segmento 1 para que la boca real sea HUECA por delante
			seg.Transparency = 1
			bocaPart = seg

			for k = 1, 12 do
				local labio = crearParteAnclada(
					modelo,
					"LabioAnillo_" .. k,
					nil,
					Vector3.new(11.6, 5.2, 8.2),
					Color3.fromRGB(122, 92, 66),
					Enum.Material.Slate,
					true
				)
				table.insert(labioAnillo, labio)

				local dInt = crearParteAnclada(
					modelo,
					"DienteAnillo_" .. k,
					nil,
					Vector3.new(0.42, 4.4, 0.42),
					Color3.fromRGB(242, 236, 220),
					Enum.Material.SmoothPlastic,
					false
				)
				table.insert(dientesAnillo, dInt)
			end

			-- Garganta abisal mate negro carbon al fondo del tunel hueco (cero luz naranja cegadora)
			gargantaPart = crearParteAnclada(
				modelo,
				"GargantaAbisal",
				nil,
				Vector3.new(3.2, diametro * 0.72, diametro * 0.72),
				Color3.fromRGB(10, 6, 5),
				Enum.Material.Basalt,
				false
			)

			-- 3 petalos monumentales + 24 dientes marfil largos apuntando hacia dentro
			local radio = diametro / 2
			for p = 1, 3 do
				local ang = math.rad(90 + (p - 1) * 120)
				local petalo = crearParteAnclada(
					modelo,
					"Petalo_" .. p,
					nil,
					Vector3.new(radio * 1.18, 2.2, radio * 1.30),
					Color3.fromRGB(130, 98, 72),
					Enum.Material.Slate,
					false
				)
				petalo:SetAttribute("Angulo", ang)
				table.insert(petalos, petalo)

				local dientes: { Part } = {}
				for k = 1, 8 do
					local largoD = if k > 4 then 5.0 else 3.8
					local d = crearParteAnclada(
						modelo,
						"Diente_" .. p .. "_" .. k,
						nil,
						Vector3.new(0.42, largoD, 0.42),
						Color3.fromRGB(242, 236, 220),
						Enum.Material.SmoothPlastic,
						false
					)
					table.insert(dientes, d)
				end
				dientesPorPetalo[p] = dientes
			end

			crearEmisorArena(seg, 12, 68, 18, 38)

			local rugido = Instance.new("Sound")
			rugido.Name = "RugidoShaiHulud"
			rugido.SoundId = "rbxasset://sounds/impact_explosion_03.mp3"
			rugido.Looped = true
			rugido.PlaybackSpeed = 0.22
			rugido.Volume = 1.4
			rugido.RollOffMode = Enum.RollOffMode.InverseTapered
			rugido.RollOffMinDistance = 30
			rugido.RollOffMaxDistance = 320
			rugido.Parent = seg
			rugido:Play()
		else
			if i <= NUM_SEGMENTOS - 2 then
				anillos[i] = crearParteAnclada(
					modelo,
					"Anillo_" .. i,
					nil,
					Vector3.new(2.4, diametro * 1.03, diametro * 1.09),
					Color3.fromRGB(92, 70, 50):Lerp(seg.Color, 0.25),
					Enum.Material.Slate,
					false
				)
			end
			if i <= 22 then
				local listaPlacas: { WedgePart } = {}
				for idxP = 1, #ANGULOS_PLACAS do
					local wp = Instance.new("WedgePart")
					wp.Name = "Placa_" .. i .. "_" .. idxP
					wp.Size = Vector3.new(diametro * 0.34, 2.2, 6.2)
					wp.Color = Color3.fromRGB(88, 68, 48):Lerp(seg.Color, 0.30)
					wp.Material = if idxP % 2 == 0 then Enum.Material.Basalt else Enum.Material.Slate
					wp.Anchored = true
					wp.CanCollide = (i >= 2 and i <= 6 and idxP == 3)
					wp.CanQuery = false
					wp.CanTouch = false
					wp.CastShadow = false
					wp.TopSurface = Enum.SurfaceType.Smooth
					wp.BottomSurface = Enum.SurfaceType.Smooth
					wp.Parent = modelo
					table.insert(listaPlacas, wp)
				end
				placasPorSeg[i] = listaPlacas
			end
			if i == 4 or i == 9 or i == 15 or i == 21 then
				crearEmisorArena(seg, 8, 32)
			end
		end

		table.insert(segmentos, seg)
	end

	-- Monticulo de arena 3D desplazada y chorro dedicado donde el gusano rompe la superficie
	local monticulo = crearParteAnclada(modelo, "MonticuloArena", nil, Vector3.new(48, 15, 48), Color3.fromRGB(204, 158, 98), Enum.Material.Sand, false)
	monticulo.Transparency = 1
	local ola = crearEmisorArena(monticulo, 5.5, 0, 12, 26)
	ola.Name = "OlaArena"
	ola.EmissionDirection = Enum.NormalId.Top

	local chorroEmerger = crearParteAnclada(modelo, "ChorroEmerger", Enum.PartType.Block, Vector3.new(10, 2, 10), Color3.fromRGB(204, 158, 98), Enum.Material.Sand, false)
	chorroEmerger.Transparency = 1
	local emEmerger = crearEmisorArena(chorroEmerger, 7.5, 0, 24, 46)
	emEmerger.Name = "ArenaEmerger"
	emEmerger.EmissionDirection = Enum.NormalId.Top

	-- 2 Ganchos de Montador 3D y 2 cuerdas tensas visibles solo durante la monta Fremen
	local ganchos: { Part } = {}
	local cuerdas: { Part } = {}
	for i = 1, 2 do
		local gPart = crearParteAnclada(modelo, "GanchoMonta_" .. i, Enum.PartType.Cylinder, Vector3.new(3.4, 0.34, 0.34), Color3.fromRGB(162, 130, 88), Enum.Material.Metal, false)
		gPart.Transparency = 1
		table.insert(ganchos, gPart)

		local cPart = crearParteAnclada(modelo, "CuerdaGancho_" .. i, Enum.PartType.Cylinder, Vector3.new(4, 0.14, 0.14), Color3.fromRGB(168, 134, 88), Enum.Material.Fabric, false)
		cPart.Transparency = 1
		table.insert(cuerdas, cPart)
	end

	modelo.PrimaryPart = bocaPart
	return {
		modelo = modelo,
		segmentos = segmentos,
		anillos = anillos,
		placasPorSeg = placasPorSeg,
		labioAnillo = labioAnillo,
		dientesAnillo = dientesAnillo,
		boca = bocaPart,
		garganta = gargantaPart,
		petalos = petalos,
		dientesPorPetalo = dientesPorPetalo,
		monticulo = monticulo,
		chorroEmerger = chorroEmerger,
		ganchos = ganchos,
		cuerdas = cuerdas,
	}
end

local function actualizarSegmentos(estado: any)
	local hist = estado.historial
	local segs = estado.segmentos

	for i = 1, #segs do
		local idx = math.min(#hist, 1 + (i - 1) * 3)
		local pos = hist[idx] or estado.posicionCabeza
		local posSiguiente = hist[math.max(1, idx - 3)] or (pos + Vector3.new(0, 0, -1))
		local dir = posSiguiente - pos
		if dir.Magnitude < 0.05 then
			dir = Vector3.new(-math.sin(estado.yaw), 0, -math.cos(estado.yaw))
		end
		local cf = CFrame.lookAt(pos, pos + dir) * CFrame.Angles(0, math.rad(90), 0)
		segs[i].CFrame = cf

		local anillo = estado.anillos[i]
		if anillo then
			anillo.CFrame = cf * CFrame.new(1.5, 0, 0)
		end

		local placas = estado.placasPorSeg[i]
		if placas then
			local radio = (segs[i].Size.Y / 2) * 0.90
			for pIdx, wp in placas do
				local ang = ANGULOS_PLACAS[pIdx]
				wp.CFrame = cf * CFrame.Angles(ang, 0, 0) * CFrame.new(1.2, radio, 0) * CFrame.Angles(0, math.rad(-90), 0)
			end
		end
	end
end

local function actualizarBocaYArena(g: any, paso: number)
	local objetivo = 0.72
	if g.modo == "perseguir" then
		local personaje = g.objetivo and g.objetivo.Character
		local raiz = personaje and personaje:FindFirstChild("HumanoidRootPart") :: BasePart?
		if raiz then
			local d = (raiz.Position - g.posicionCabeza).Magnitude
			objetivo = math.clamp(1 - (d - 22) / 65, 0.72, 1.0)
		else
			objetivo = 0.85
		end
	elseif g.modo == "emerge" then
		objetivo = math.clamp(0.65 + math.sin(math.min((os.clock() - g.inicio) / 3.8, 1) * math.pi) * 0.35, 0.65, 1.0)
	elseif g.modo == "patrulla" then
		local cab = g.posicionCabeza
		local sup = alturaTerrenoReal(cab.X, cab.Z)
		objetivo = if cab.Y > sup + 2 then 0.80 else 0.42
	elseif g.modo == "montar" then
		objetivo = 0.45
	end

	local dif = objetivo - g.apertura
	g.apertura += math.clamp(dif, -2.0 * paso, 2.0 * paso)
	colocarBocaYPetalos(g)

	local cab = g.posicionCabeza
	local superficie = alturaTerrenoReal(cab.X, cab.Z)
	local bajoArena = cab.Y < superficie + 4 and g.modo ~= "montar"
	local rompiendoSuperficie = math.abs(cab.Y - superficie) <= 18
	local frente = Vector3.new(-math.sin(g.yaw), 0, -math.cos(g.yaw))

	local m = g.monticulo
	local posM = Vector3.new(cab.X, superficie - m.Size.Y * 0.28, cab.Z) + frente * 8
	m.CFrame = CFrame.lookAt(posM, posM + frente)
	m.Transparency = if bajoArena then 0 else 1
	local ola = m:FindFirstChild("OlaArena") :: ParticleEmitter?
	if ola then
		ola.Rate = if bajoArena then 36 elseif cab.Y < superficie + 12 then 16 else 0
	end

	local chorro = g.chorroEmerger
	chorro.CFrame = CFrame.new(cab.X, superficie + 1.2, cab.Z)
	local emEmerger = chorro:FindFirstChild("ArenaEmerger") :: ParticleEmitter?
	if emEmerger then
		emEmerger.Rate = if rompiendoSuperficie then 95 else 0
	end
end

local function actualizarGanchosYCuerdas(g: any, personaje: Model?, segLomo: Part?, activo: boolean)
	for i = 1, 2 do
		g.ganchos[i].Transparency = if activo then 0 else 1
		g.cuerdas[i].Transparency = if activo then 0 else 1
	end
	if not (activo and personaje and segLomo) then
		return
	end

	local manoI = (personaje:FindFirstChild("LeftHand", true) or personaje:FindFirstChild("Left Arm", true)) :: BasePart?
	local manoD = (personaje:FindFirstChild("RightHand", true) or personaje:FindFirstChild("Right Arm", true)) :: BasePart?
	local manos = { manoI, manoD }
	local radio = segLomo.Size.Y * 0.46

	for i, lado in { -1, 1 } do
		local hookPos = (segLomo.CFrame * CFrame.new(1.8, radio, lado * 3.0)).Position
		g.ganchos[i].CFrame = CFrame.lookAt(hookPos, segLomo.Position) * CFrame.Angles(0, math.rad(90), 0)

		local mano = manos[i]
		local posMano = if mano then mano.Position else hookPos + Vector3.new(0, 3.2, 0)
		local largo = math.max(0.2, (posMano - hookPos).Magnitude)
		g.cuerdas[i].Size = Vector3.new(largo, 0.14, 0.14)
		g.cuerdas[i].CFrame = CFrame.lookAt((hookPos + posMano) / 2, posMano) * CFrame.Angles(0, math.rad(90), 0)
	end
end

local function limpiarGusano()
	if gusanoActual then
		local jinete = gusanoActual.jinete
		if jinete then
			if jinete.Character then
				jinete.Character:SetAttribute("MontandoGusano", false)
			end
			if estadoVueloRemote then
				estadoVueloRemote:FireClient(jinete, { activo = false, modo = "ninguno" })
			end
		end
		if gusanoActual.modelo and gusanoActual.modelo.Parent then
			gusanoActual.modelo:Destroy()
		end
		gusanoActual = nil
	end
	limpiarTodosLosGusanosEnWorkspace()
end

local function crearEstadoGusano(posInicio: Vector3, yaw: number, modo: string, objetivo: Player?, jinete: Player?)
	limpiarGusano()
	local base = construirShaiHulud(posInicio)
	local dirAtras = Vector3.new(math.sin(yaw), 0, math.cos(yaw))
	local historial: { Vector3 } = {}
	for k = 1, NUM_SEGMENTOS * 3 + 12 do
		table.insert(historial, posInicio + dirAtras * (k * (ESPACIADO / 3)) - Vector3.new(0, k * 0.40, 0))
	end

	gusanoActual = {
		modelo = base.modelo,
		segmentos = base.segmentos,
		anillos = base.anillos,
		placasPorSeg = base.placasPorSeg,
		labioAnillo = base.labioAnillo,
		dientesAnillo = base.dientesAnillo,
		boca = base.boca,
		garganta = base.garganta,
		petalos = base.petalos,
		dientesPorPetalo = base.dientesPorPetalo,
		monticulo = base.monticulo,
		chorroEmerger = base.chorroEmerger,
		ganchos = base.ganchos,
		cuerdas = base.cuerdas,
		apertura = if modo == "perseguir" or modo == "emerge" then 0.85 else 0.55,
		modo = modo,
		objetivo = objetivo,
		jinete = jinete,
		posicionCabeza = posInicio,
		yaw = yaw,
		giroInput = 0,
		historial = historial,
		inicio = os.clock(),
		desmontarSolicitado = false,
	}
	actualizarSegmentos(gusanoActual)
	actualizarBocaYArena(gusanoActual, 0)
end

function GusanoServidor.perseguirJugador(jugador: Player)
	if gusanoActual then
		if gusanoActual.modo == "perseguir" and gusanoActual.objetivo == jugador then
			return
		end
		if gusanoActual.modo == "montar" then
			return
		end
	end

	local personaje = jugador.Character
	local raiz = personaje and personaje:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not raiz then
		return
	end

	local dirDetras = -raiz.CFrame.LookVector
	local planoDetras = Vector3.new(dirDetras.X, 0, dirDetras.Z)
	if planoDetras.Magnitude < 0.1 then
		planoDetras = Vector3.new(0, 0, 1)
	else
		planoDetras = planoDetras.Unit
	end

	local posInicio = raiz.Position + planoDetras * 88
	posInicio = Vector3.new(posInicio.X, alturaTerrenoReal(posInicio.X, posInicio.Z) - 18, posInicio.Z)
	local dirHaciaJugador = (raiz.Position - posInicio)
	local yaw = math.atan2(-dirHaciaJugador.X, -dirHaciaJugador.Z)

	crearEstadoGusano(posInicio, yaw, "perseguir", jugador, nil)

	if notificacionRemote then
		notificacionRemote:FireClient(jugador, {
			tipo = "gusano",
			titulo = "¡SHAI-HULUD EMERGE!",
			texto = "Un gusano gigante te persigue por las dunas. ¡Llega a zona rocosa o sube a una nave antes de que te alcance!",
		})
	end
end

function GusanoServidor.invocarConMartilleador(jugador: Player, posicion: Vector3, esFremen: boolean)
	local personaje = jugador.Character
	local raiz = personaje and personaje:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not (personaje and raiz) then
		return
	end

	local frente = raiz.CFrame.LookVector
	local dirPlano = Vector3.new(frente.X, 0, frente.Z)
	if dirPlano.Magnitude < 0.1 then
		dirPlano = Vector3.new(0, 0, -1)
	else
		dirPlano = dirPlano.Unit
	end

	local posInicio = posicion + dirPlano * 36
	posInicio = Vector3.new(posInicio.X, alturaTerrenoReal(posInicio.X, posInicio.Z) - 12, posInicio.Z)
	local yaw = math.atan2(-dirPlano.X, -dirPlano.Z)

	if esFremen then
		personaje:SetAttribute("MontandoGusano", true)
		personaje:SetAttribute("GiroGusano", 0)
		crearEstadoGusano(posInicio, yaw, "montar", nil, jugador)
		if notificacionRemote then
			notificacionRemote:FireClient(jugador, {
				tipo = "gusano",
				titulo = "Shai-Hulud acude al Martilleador",
				texto = "Clavas los Ganchos de Montador en las placas del gusano. Dirige con A / D y pulsa Espacio para saltar.",
			})
		end
		if estadoVueloRemote then
			estadoVueloRemote:FireClient(jugador, {
				activo = true,
				modo = "gusano",
				texto = "CABALGANDO A SHAI-HULUD  |  A / D: Girar  |  Espacio: Saltar",
			})
		end
	else
		crearEstadoGusano(posInicio, yaw, "emerge", jugador, nil)
		if notificacionRemote then
			notificacionRemote:FireClient(jugador, {
				tipo = "gusano",
				titulo = "¡Shai-Hulud devora el Martilleador!",
				texto = "Solo los Fremen pueden montarlo con Ganchos. ¡Aléjate de la arena abierta o te perseguirá!",
			})
		end
	end
end

function GusanoServidor.estaMontando(jugador: Player): boolean
	return gusanoActual ~= nil and gusanoActual.modo == "montar" and gusanoActual.jinete == jugador
end

function GusanoServidor.start(remotes: Folder, detectarArenaAbierta: (Vector3) -> boolean)
	limpiarTodosLosGusanosEnWorkspace()
	notificacionRemote = remotes:WaitForChild("NotificacionDune") :: RemoteEvent
	estadoVueloRemote = remotes:WaitForChild("EstadoVuelo") :: RemoteEvent
	local controlGusano = remotes:WaitForChild("ControlGusano") :: RemoteEvent
	detectarArenaAbiertaFn = detectarArenaAbierta

	controlGusano.OnServerEvent:Connect(function(jugador, datos)
		if not (gusanoActual and gusanoActual.modo == "montar" and gusanoActual.jinete == jugador) then
			return
		end
		if type(datos) ~= "table" then
			return
		end
		if type(datos.giro) == "number" then
			local gVal = math.clamp(datos.giro, -1, 1)
			gusanoActual.giroInput = gVal
			if jugador.Character then
				jugador.Character:SetAttribute("GiroGusano", gVal)
			end
		end
		if datos.desmontar == true then
			gusanoActual.desmontarSolicitado = true
		end
	end)

	Players.PlayerRemoving:Connect(function(jugador)
		if gusanoActual and (gusanoActual.objetivo == jugador or gusanoActual.jinete == jugador) then
			limpiarGusano()
		end
	end)

	RunService.Heartbeat:Connect(function(dt)
		local g = gusanoActual
		if not g then
			return
		end

		local paso = math.min(dt, 0.05)
		local transcurrido = os.clock() - g.inicio

		if g.modo == "perseguir" then
			actualizarGanchosYCuerdas(g, nil, nil, false)
			local jugador = g.objetivo
			local personaje = jugador and jugador.Character
			local raiz = personaje and personaje:FindFirstChild("HumanoidRootPart") :: BasePart?
			local hum = personaje and personaje:FindFirstChildOfClass("Humanoid")

			if not (jugador and raiz and hum and hum.Health > 0) then
				g.modo = "sumergir"
				g.inicio = os.clock()
				return
			end

			local enArena = if detectarArenaAbiertaFn then detectarArenaAbiertaFn(raiz.Position) else true
			local dist = (Vector3.new(raiz.Position.X, 0, raiz.Position.Z) - Vector3.new(g.posicionCabeza.X, 0, g.posicionCabeza.Z)).Magnitude
			if (not enArena) or hum.SeatPart ~= nil or dist > 270 or transcurrido > 26 then
				if not enArena and notificacionRemote then
					notificacionRemote:FireClient(jugador, {
						tipo = "aviso",
						titulo = "A salvo en roca firme",
						texto = "Shai-Hulud se sumerge de nuevo en las profundidades de la arena.",
					})
				end
				g.modo = "sumergir"
				g.inicio = os.clock()
				return
			end

			local delta = Vector3.new(raiz.Position.X - g.posicionCabeza.X, 0, raiz.Position.Z - g.posicionCabeza.Z)
			if delta.Magnitude > 0.5 then
				local yawObjetivo = math.atan2(-delta.X, -delta.Z)
				local dif = ((yawObjetivo - g.yaw + math.pi) % (math.pi * 2)) - math.pi
				g.yaw += math.clamp(dif, -2.6 * paso, 2.6 * paso)
			end

			local vel = Config.Desierto.VelocidadPersecucionGusano
			local avance = Vector3.new(-math.sin(g.yaw), 0, -math.cos(g.yaw)) * (vel * paso)
			local nuevaX = math.clamp(g.posicionCabeza.X + avance.X, -730, 730)
			local nuevaZ = math.clamp(g.posicionCabeza.Z + avance.Z, -730, 730)
			local superficieY = alturaTerrenoReal(nuevaX, nuevaZ)
			local ondulacion = math.sin(transcurrido * 2.8) * 4.5 + 8.5
			local emergeFactor = math.clamp(transcurrido / 1.4, 0, 1)
			local nuevaY = superficieY + ondulacion * emergeFactor - (1 - emergeFactor) * 16

			g.posicionCabeza = Vector3.new(nuevaX, nuevaY, nuevaZ)

			if (raiz.Position - g.posicionCabeza).Magnitude <= Config.Desierto.DistanciaAtaqueGusano and transcurrido > 1.2 then
				if notificacionRemote then
					notificacionRemote:FireClient(jugador, {
						tipo = "gusano",
						titulo = "Devorado por Shai-Hulud",
						texto = "El gusano de arena te ha alcanzado. Camina despacio sin ritmo o usa roca firme.",
					})
				end
				hum.Health = 0
				g.modo = "sumergir"
				g.inicio = os.clock()
				return
			end
		elseif g.modo == "montar" then
			local jinete = g.jinete
			local personaje = jinete and jinete.Character
			local raiz = personaje and personaje:FindFirstChild("HumanoidRootPart") :: BasePart?
			local hum = personaje and personaje:FindFirstChildOfClass("Humanoid")

			if not (jinete and raiz and hum and hum.Health > 0) or g.desmontarSolicitado or transcurrido > 36 then
				actualizarGanchosYCuerdas(g, nil, nil, false)
				if personaje then
					personaje:SetAttribute("MontandoGusano", false)
					personaje:SetAttribute("GiroGusano", 0)
				end
				if jinete and estadoVueloRemote then
					estadoVueloRemote:FireClient(jinete, { activo = false, modo = "ninguno" })
				end
				if personaje and raiz then
					personaje:PivotTo(CFrame.new(raiz.Position + Vector3.new(12, 8, 0)))
				end
				if jinete and notificacionRemote then
					notificacionRemote:FireClient(jinete, {
						tipo = "gusano",
						titulo = "Descenso de Shai-Hulud",
						texto = "Has soltado los Ganchos de Montador y aterrizado en las dunas.",
					})
				end
				g.jinete = nil
				g.modo = "sumergir"
				g.inicio = os.clock()
				return
			end

			g.yaw += -g.giroInput * 1.45 * paso
			local vel = Config.Desierto.VelocidadMontaGusano
			local avance = Vector3.new(-math.sin(g.yaw), 0, -math.cos(g.yaw)) * (vel * paso)
			local nuevaX = math.clamp(g.posicionCabeza.X + avance.X, -710, 710)
			local nuevaZ = math.clamp(g.posicionCabeza.Z + avance.Z, -710, 710)
			local superficieY = alturaTerrenoReal(nuevaX, nuevaZ)
			local ondulacion = math.sin(transcurrido * 2.2) * 3.0 + 9.5
			g.posicionCabeza = Vector3.new(nuevaX, superficieY + ondulacion, nuevaZ)

			local segLomo = g.segmentos[3]
			if segLomo then
				personaje:SetAttribute("MontandoGusano", true)
				local dirFrente = Vector3.new(-math.sin(g.yaw), 0, -math.cos(g.yaw))
				local posLomo = segLomo.Position + Vector3.new(0, segLomo.Size.Y * 0.5 + 3.0, 0)
				personaje:PivotTo(CFrame.lookAt(posLomo, posLomo + dirFrente))
				raiz.AssemblyLinearVelocity = Vector3.zero
				actualizarGanchosYCuerdas(g, personaje, segLomo, true)
			end
		elseif g.modo == "emerge" then
			actualizarGanchosYCuerdas(g, nil, nil, false)
			local vel = 24
			local avance = Vector3.new(-math.sin(g.yaw), 0, -math.cos(g.yaw)) * (vel * paso)
			local nuevaX = math.clamp(g.posicionCabeza.X + avance.X, -720, 720)
			local nuevaZ = math.clamp(g.posicionCabeza.Z + avance.Z, -720, 720)
			local arcoY = alturaTerrenoReal(nuevaX, nuevaZ) + math.sin(math.min(transcurrido / 3.8, 1) * math.pi) * 24 - 4
			g.posicionCabeza = Vector3.new(nuevaX, arcoY, nuevaZ)

			if transcurrido >= 3.8 then
				local obj = g.objetivo
				local pObj = obj and obj.Character
				local rObj = pObj and pObj:FindFirstChild("HumanoidRootPart") :: BasePart?
				local sigueEnArena = rObj ~= nil and (not detectarArenaAbiertaFn or detectarArenaAbiertaFn(rObj.Position))
				if obj and rObj and sigueEnArena and (rObj.Position - g.posicionCabeza).Magnitude < 160 then
					g.modo = "perseguir"
					g.inicio = os.clock()
					if notificacionRemote then
						notificacionRemote:FireClient(obj, {
							tipo = "gusano",
							titulo = "¡Shai-Hulud se vuelve contra ti!",
							texto = "¡Huye a terreno rocoso inmediatamente!",
						})
					end
				else
					g.modo = "sumergir"
					g.inicio = os.clock()
				end
			end
		elseif g.modo == "patrulla" then
			actualizarGanchosYCuerdas(g, nil, nil, false)
			local centroPatrulla = Vector3.new(390, 0, 170)
			local radioX, radioZ = 185, 225
			local angulo = transcurrido * 0.14
			local nuevaX = centroPatrulla.X + math.cos(angulo) * radioX
			local nuevaZ = centroPatrulla.Z + math.sin(angulo) * radioZ
			local dx = -math.sin(angulo) * radioX
			local dz = math.cos(angulo) * radioZ
			g.yaw = math.atan2(-dx, -dz)
			local superficieY = alturaTerrenoReal(nuevaX, nuevaZ)
			local ondaEmerger = math.sin(transcurrido * 0.28)
			local yRel = if ondaEmerger > 0.15 then (ondaEmerger * 22) else (-6 + ondaEmerger * 6)
			g.posicionCabeza = Vector3.new(nuevaX, superficieY + yRel, nuevaZ)
		elseif g.modo == "sumergir" then
			actualizarGanchosYCuerdas(g, nil, nil, false)
			local avance = Vector3.new(-math.sin(g.yaw), -0.9, -math.cos(g.yaw)) * (36 * paso)
			g.posicionCabeza += avance
			if transcurrido > 3.6 then
				limpiarGusano()
				task.delay(8, function()
					if not gusanoActual then
						local posP = Vector3.new(575, alturaTerrenoReal(575, 170) - 6, 170)
						crearEstadoGusano(posP, 0, "patrulla", nil, nil)
					end
				end)
				return
			end
		end

		local ultimo = g.historial[1]
		if not ultimo or (g.posicionCabeza - ultimo).Magnitude >= (ESPACIADO / 3) then
			table.insert(g.historial, 1, g.posicionCabeza)
			local maxPts = NUM_SEGMENTOS * 3 + 12
			while #g.historial > maxPts do
				table.remove(g.historial)
			end
		end

		actualizarSegmentos(g)
		actualizarBocaYArena(g, paso)
	end)

	task.delay(5, function()
		if not gusanoActual then
			local posP = Vector3.new(575, alturaTerrenoReal(575, 170) - 6, 170)
			crearEstadoGusano(posP, 0, "patrulla", nil, nil)
		end
	end)
end

return GusanoServidor
