-- Shai-Hulud colosal: persecucion letal en arena abierta + invocacion con Martilleador y monta Fremen con Ganchos.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Dune")
local Config = require(Shared:WaitForChild("Config"))

local GusanoServidor = {}

local NUM_SEGMENTOS = 22
local ESPACIADO = 8.6

local gusanoActual: {
	modelo: Model,
	segmentos: { Part },
	boca: Part,
	modo: string, -- "perseguir" | "montar" | "emerge" | "sumergir"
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

local function alturaArenaAprox(x: number, z: number): number
	-- Aproxima la superficie de las dunas (0 a 16 studs) para que el gusano surque la arena con realismo
	local onda = math.noise(x / 180, z / 180, 1.7) * 14 + math.noise(x / 68, z / 68, 4.2) * 4.5
	return math.clamp(onda + 4, 1, 18)
end

local function crearEmisorArena(padre: BasePart, tamano: number, tasa: number)
	local p = Instance.new("ParticleEmitter")
	p.Name = "TormentaArenaGusano"
	p.Color = ColorSequence.new(Color3.fromRGB(218, 178, 122), Color3.fromRGB(168, 128, 78))
	p.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, tamano * 0.6),
		NumberSequenceKeypoint.new(0.5, tamano * 1.4),
		NumberSequenceKeypoint.new(1, tamano * 2.1),
	})
	p.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.35),
		NumberSequenceKeypoint.new(0.6, 0.55),
		NumberSequenceKeypoint.new(1, 1),
	})
	p.Lifetime = NumberRange.new(1.1, 2.2)
	p.Rate = tasa
	p.Speed = NumberRange.new(14, 34)
	p.SpreadAngle = Vector2.new(65, 65)
	p.RotSpeed = NumberRange.new(-45, 45)
	p.Parent = padre
end

-- Construye el modelo colosal de Shai-Hulud (~200 studs de largo, fauces circulares con 18 dientes cristalinos).
local function construirShaiHulud(posInicial: Vector3): (Model, { Part }, Part)
	local existente = workspace:FindFirstChild("ShaiHuludColosal")
	if existente then
		existente:Destroy()
	end

	local modelo = Instance.new("Model")
	modelo.Name = "ShaiHuludColosal"
	modelo.Parent = workspace

	local segmentos: { Part } = {}
	local tonos = {
		Color3.fromRGB(122, 98, 74),
		Color3.fromRGB(108, 86, 66),
		Color3.fromRGB(134, 108, 80),
		Color3.fromRGB(94, 76, 58),
	}

	local bocaPart: Part = nil :: any

	for i = 1, NUM_SEGMENTOS do
		local t = (i - 1) / (NUM_SEGMENTOS - 1)
		-- Diametro colosal: 29 studs en las fauces, ahusandose suavemente hasta 10 studs en la cola
		local diametro = 29 * (1 - t * 0.64)
		local largoAnillo = if i == 1 then 10.5 else 10.2

		local seg = Instance.new("Part")
		seg.Name = "Segmento_" .. i
		seg.Shape = Enum.PartType.Cylinder
		seg.Size = Vector3.new(largoAnillo, diametro, diametro)
		seg.Color = tonos[((i - 1) % #tonos) + 1]
		seg.Material = if i % 2 == 0 then Enum.Material.Sandstone else Enum.Material.Basalt
		seg.Anchored = true
		seg.CanCollide = (i >= 2 and i <= 6) -- Lomo solido para montar al gusano
		seg.CastShadow = true
		seg.TopSurface = Enum.SurfaceType.Smooth
		seg.BottomSurface = Enum.SurfaceType.Smooth
		seg.CFrame = CFrame.new(posInicial - Vector3.new(0, 26, i * ESPACIADO))
		seg.Parent = modelo

		-- Anillo quitinoso ligeramente mas grueso en cada articulacion para textura organica real
		if i > 1 and i < NUM_SEGMENTOS then
			local cresta = Instance.new("Part")
			cresta.Name = "Cresta_" .. i
			cresta.Shape = Enum.PartType.Cylinder
			cresta.Size = Vector3.new(2.2, diametro + 1.8, diametro + 1.8)
			cresta.Color = Color3.fromRGB(82, 66, 50)
			cresta.Material = Enum.Material.Limestone
			cresta.Anchored = true
			cresta.CanCollide = false
			cresta.CastShadow = false
			cresta.Parent = seg
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = seg
			weld.Part1 = cresta
			weld.Parent = cresta
			cresta.CFrame = seg.CFrame
		end

		if i == 1 then
			bocaPart = seg
			-- Garganta abisal oscura con resplandor interno de especia
			local garganta = Instance.new("Part")
			garganta.Name = "GargantaAbisal"
			garganta.Shape = Enum.PartType.Cylinder
			garganta.Size = Vector3.new(2.4, diametro * 0.78, diametro * 0.78)
			garganta.Color = Color3.fromRGB(28, 16, 12)
			garganta.Material = Enum.Material.Basalt
			garganta.Anchored = false
			garganta.CanCollide = false
			garganta.CFrame = seg.CFrame * CFrame.new(largoAnillo * 0.44, 0, 0)
			garganta.Parent = seg
			local wG = Instance.new("WeldConstraint")
			wG.Part0 = seg
			wG.Part1 = garganta
			wG.Parent = garganta

			local nucleo = Instance.new("Part")
			nucleo.Name = "BrilloGarganta"
			nucleo.Shape = Enum.PartType.Ball
			nucleo.Size = Vector3.new(11, 11, 11)
			nucleo.Color = Color3.fromRGB(214, 112, 34)
			nucleo.Material = Enum.Material.Neon
			nucleo.Transparency = 0.45
			nucleo.Anchored = false
			nucleo.CanCollide = false
			nucleo.CFrame = seg.CFrame * CFrame.new(largoAnillo * 0.25, 0, 0)
			nucleo.Parent = seg
			local wN = Instance.new("WeldConstraint")
			wN.Part0 = seg
			wN.Part1 = nucleo
			wN.Parent = nucleo

			local luzBoca = Instance.new("PointLight")
			luzBoca.Color = Color3.fromRGB(238, 134, 48)
			luzBoca.Brightness = 2.2
			luzBoca.Range = 45
			luzBoca.Parent = nucleo

			-- 18 dientes cristalinos radiales (origen del Crysknife) apuntando hacia el centro de la boca
			local radioAnillo = diametro * 0.41
			for d = 1, 18 do
				local ang = (d / 18) * math.pi * 2
				local diente = Instance.new("WedgePart")
				diente.Name = "Diente_" .. d
				diente.Size = Vector3.new(1.3, 6.2, 1.5)
				diente.Color = Color3.fromRGB(238, 230, 208)
				diente.Material = Enum.Material.SmoothPlastic
				diente.Anchored = false
				diente.CanCollide = false
				diente.CastShadow = false
				-- En el cilindro de Roblox, el eje local X apunta hacia delante (boca)
				local posLocal = CFrame.new(largoAnillo * 0.46, math.cos(ang) * radioAnillo, math.sin(ang) * radioAnillo)
				local rotRadial = CFrame.Angles(ang, 0, 0) * CFrame.Angles(0, 0, math.rad(152))
				diente.CFrame = seg.CFrame * posLocal * rotRadial
				diente.Parent = seg
				local wD = Instance.new("WeldConstraint")
				wD.Part0 = seg
				wD.Part1 = diente
				wD.Parent = diente
			end

			crearEmisorArena(seg, 11, 55)
		elseif i == 4 or i == 9 or i == 15 then
			crearEmisorArena(seg, 7, 25)
		end

		table.insert(segmentos, seg)
	end

	-- Soldar crestas con un CFrame limpio (las crestas no deben quedar ancladas para seguir al segmento)
	for i = 2, NUM_SEGMENTOS - 1 do
		local seg = segmentos[i]
		local cresta = seg:FindFirstChild("Cresta_" .. i)
		if cresta and cresta:IsA("BasePart") then
			cresta.Anchored = false
		end
	end

	modelo.PrimaryPart = bocaPart
	return modelo, segmentos, bocaPart
end

local function limpiarGusano()
	if not gusanoActual then
		return
	end
	local jinete = gusanoActual.jinete
	if jinete and estadoVueloRemote then
		estadoVueloRemote:FireClient(jinete, { activo = false, modo = "ninguno" })
	end
	if gusanoActual.modelo and gusanoActual.modelo.Parent then
		gusanoActual.modelo:Destroy()
	end
	gusanoActual = nil
end

local function actualizarSegmentos(estado: any)
	local hist = estado.historial
	local segs = estado.segmentos
	for i = 1, #segs do
		local idx = math.min(#hist, 1 + (i - 1) * 4)
		local pos = hist[idx] or estado.posicionCabeza
		local posSiguiente = hist[math.max(1, idx - 3)] or (pos + Vector3.new(0, 0, -1))
		local dir = posSiguiente - pos
		if dir.Magnitude < 0.05 then
			dir = Vector3.new(-math.sin(estado.yaw), 0, -math.cos(estado.yaw))
		end
		-- lookAt apunta -Z hacia adelante; rotamos -90° en Y para que el eje +X del Cylinder mire hacia adelante
		local cf = CFrame.lookAt(pos, pos + dir) * CFrame.Angles(0, math.rad(90), 0)
		segs[i].CFrame = cf
	end
end

local function crearEstadoGusano(posInicio: Vector3, yaw: number, modo: string, objetivo: Player?, jinete: Player?)
	limpiarGusano()
	local modelo, segmentos, boca = construirShaiHulud(posInicio)
	local dirAtras = Vector3.new(math.sin(yaw), 0, math.cos(yaw))
	local historial: { Vector3 } = {}
	for k = 1, NUM_SEGMENTOS * 4 + 8 do
		table.insert(historial, posInicio + dirAtras * (k * (ESPACIADO / 4)) - Vector3.new(0, k * 0.45, 0))
	end

	gusanoActual = {
		modelo = modelo,
		segmentos = segmentos,
		boca = boca,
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
end

-- Inicia una persecucion letal real de Shai-Hulud contra un jugador que corre en arena abierta.
function GusanoServidor.perseguirJugador(jugador: Player)
	if gusanoActual then
		-- Si ya esta persiguiendo a este mismo jugador, no reiniciar
		if gusanoActual.modo == "perseguir" and gusanoActual.objetivo == jugador then
			return
		end
		-- Si un Fremen lo esta montando, no interrumpir la monta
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
	posInicio = Vector3.new(posInicio.X, alturaArenaAprox(posInicio.X, posInicio.Z) - 18, posInicio.Z)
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

-- Invoca a Shai-Hulud mediante un Martilleador: los Fremen pueden montarlo y dirigirlo; los demas corren peligro.
function GusanoServidor.invocarConMartilleador(jugador: Player, posicion: Vector3, esFremen: boolean)
	local personaje = jugador.Character
	local raiz = personaje and personaje:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not raiz then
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
	posInicio = Vector3.new(posInicio.X, alturaArenaAprox(posInicio.X, posInicio.Z) - 12, posInicio.Z)
	local yaw = math.atan2(-dirPlano.X, -dirPlano.Z)

	if esFremen then
		crearEstadoGusano(posInicio, yaw, "montar", nil, jugador)
		if notificacionRemote then
			notificacionRemote:FireClient(jugador, {
				tipo = "gusano",
				titulo = "Shai-Hulud acude al Martilleador",
				texto = "Clavas los Ganchos de Montador en los anillos del gusano. Dirige con A / D y pulsa Espacio para saltar.",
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
			gusanoActual.giroInput = math.clamp(datos.giro, -1, 1)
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

	-- Bucle de simulacion del gusano colosal (30-60 Hz fluido)
	RunService.Heartbeat:Connect(function(dt)
		local g = gusanoActual
		if not g then
			return
		end

		local paso = math.min(dt, 0.05)
		local transcurrido = os.clock() - g.inicio

		if g.modo == "perseguir" then
			local jugador = g.objetivo
			local personaje = jugador and jugador.Character
			local raiz = personaje and personaje:FindFirstChild("HumanoidRootPart") :: BasePart?
			local hum = personaje and personaje:FindFirstChildOfClass("Humanoid")

			if not (jugador and raiz and hum and hum.Health > 0) then
				g.modo = "sumergir"
				g.inicio = os.clock()
				return
			end

			-- Si el jugador subio a una nave, salio de la arena abierta o se teletransporto lejos, el gusano se sumerge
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

			-- Orientar hacia el jugador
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
			local superficieY = alturaArenaAprox(nuevaX, nuevaZ)
			local ondulacion = math.sin(transcurrido * 2.8) * 4.5 + 8.5
			local emergeFactor = math.clamp(transcurrido / 1.4, 0, 1)
			local nuevaY = superficieY + ondulacion * emergeFactor - (1 - emergeFactor) * 16

			g.posicionCabeza = Vector3.new(nuevaX, nuevaY, nuevaZ)

			-- Si las fauces alcanzan al jugador en arena abierta -> MUERTE REAL!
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
				if jinete and estadoVueloRemote then
					estadoVueloRemote:FireClient(jinete, { activo = false, modo = "ninguno" })
				end
				if personaje and raiz then
					-- Salto seguro hacia un lado al desmontar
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

			-- Giro suave controlado por A/D
			g.yaw += -g.giroInput * 1.45 * paso
			local vel = Config.Desierto.VelocidadMontaGusano
			local avance = Vector3.new(-math.sin(g.yaw), 0, -math.cos(g.yaw)) * (vel * paso)
			local nuevaX = math.clamp(g.posicionCabeza.X + avance.X, -710, 710)
			local nuevaZ = math.clamp(g.posicionCabeza.Z + avance.Z, -710, 710)
			local superficieY = alturaArenaAprox(nuevaX, nuevaZ)
			local ondulacion = math.sin(transcurrido * 2.2) * 3.0 + 9.5
			g.posicionCabeza = Vector3.new(nuevaX, superficieY + ondulacion, nuevaZ)

			-- Mantener al jinete Fremen de pie sobre el lomo del 3er segmento mirando al frente
			local segLomo = g.segmentos[3]
			if segLomo then
				local dirFrente = Vector3.new(-math.sin(g.yaw), 0, -math.cos(g.yaw))
				local posLomo = segLomo.Position + Vector3.new(0, 15.8, 0)
				personaje:PivotTo(CFrame.lookAt(posLomo, posLomo + dirFrente))
				raiz.AssemblyLinearVelocity = Vector3.zero
			end
		elseif g.modo == "emerge" then
			-- Arco dramatico sobre el martilleador para no-Fremen; tras 3.8s, si siguen en arena, los persigue!
			local vel = 24
			local avance = Vector3.new(-math.sin(g.yaw), 0, -math.cos(g.yaw)) * (vel * paso)
			local nuevaX = math.clamp(g.posicionCabeza.X + avance.X, -720, 720)
			local nuevaZ = math.clamp(g.posicionCabeza.Z + avance.Z, -720, 720)
			local arcoY = alturaArenaAprox(nuevaX, nuevaZ) + math.sin(math.min(transcurrido / 3.8, 1) * math.pi) * 24 - 4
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
		elseif g.modo == "sumergir" then
			local avance = Vector3.new(-math.sin(g.yaw), -0.9, -math.cos(g.yaw)) * (36 * paso)
			g.posicionCabeza += avance
			if transcurrido > 3.6 then
				limpiarGusano()
				return
			end
		end

		-- Insertar punto nuevo en el historial solo cuando avanzo lo suficiente para mantener espaciado perfecto
		local ultimo = g.historial[1]
		if not ultimo or (g.posicionCabeza - ultimo).Magnitude >= (ESPACIADO / 4) then
			table.insert(g.historial, 1, g.posicionCabeza)
			local maxPts = NUM_SEGMENTOS * 4 + 10
			while #g.historial > maxPts do
				table.remove(g.historial)
			end
		end

		actualizarSegmentos(g)
	end)
end

return GusanoServidor
