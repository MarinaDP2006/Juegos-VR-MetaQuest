-- Sistema central de combate cuerpo a cuerpo de Dune:
-- Escudos personales Holtzman 3D (azul ante golpe rapido, rojo penetrado ante golpe lento),
-- combos de 3 golpes, bloqueo y parada perfecta con chispas, esquiva y alertas para aliados NPC.
local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local CombateServidor = {}

type EstadoCombateActor = {
	comboPaso: number,
	ultimoAtaque: number,
	cooldownHasta: number,
	aturdidoHasta: number,
	invulnerableHasta: number,
	ultimoBloqueo: number,
	ultimaEsquiva: number,
	tokenAtaque: number,
	walkSpeedBase: number?,
}

type AlertaCombate = {
	atacante: Model,
	objetivo: Model,
	faccionVictima: string,
	momento: number,
}

local estadosActor: { [Model]: EstadoCombateActor } = {}
local alertasActivas: { AlertaCombate } = {}
local eventoCombateRemote: RemoteEvent? = nil
local notificacionRemote: RemoteEvent? = nil
local guardadoRef: any = nil

local COLOR_ESCUDO_REPOSO = Color3.fromRGB(90, 175, 255)
local COLOR_ESCUDO_AZUL = Color3.fromRGB(64, 185, 255)
local COLOR_ESCUDO_ROJO = Color3.fromRGB(255, 62, 24)
local COLOR_CHISPA_CHOQUE = Color3.fromRGB(255, 226, 138)
local COLOR_CHISPA_PARADA = Color3.fromRGB(255, 245, 195)
local COLOR_POLVO_ARENA = Color3.fromRGB(212, 176, 126)

local function obtenerEstadoActor(modelo: Model): EstadoCombateActor
	local st = estadosActor[modelo]
	if not st then
		st = {
			comboPaso = 0,
			ultimoAtaque = 0,
			cooldownHasta = 0,
			aturdidoHasta = 0,
			invulnerableHasta = 0,
			ultimoBloqueo = 0,
			ultimaEsquiva = 0,
			tokenAtaque = 0,
			walkSpeedBase = nil,
		}
		estadosActor[modelo] = st
	end
	return st
end

local function obtenerRaiz(modelo: Model): BasePart?
	return (modelo:FindFirstChild("HumanoidRootPart", true) or modelo.PrimaryPart) :: BasePart?
end

local function obtenerHumanoide(modelo: Model): Humanoid?
	return modelo:FindFirstChildOfClass("Humanoid") or modelo:FindFirstChildWhichIsA("Humanoid", true)
end

local function obtenerFaccion(modelo: Model): string
	local jugador = Players:GetPlayerFromCharacter(modelo)
	if jugador then
		return tostring(jugador:GetAttribute("Faccion") or "Atreides")
	end
	return tostring(modelo:GetAttribute("Faccion") or "Neutral")
end

-- Atreides y Fremen son aliados; Harkonnen es enemigo de ambos.
function CombateServidor.sonEnemigos(faccionA: string, faccionB: string): boolean
	if faccionA == faccionB or faccionA == "Neutral" or faccionB == "Neutral" then
		return false
	end
	return faccionA == "Harkonnen" or faccionB == "Harkonnen"
end

function CombateServidor.sonAliados(faccionA: string, faccionB: string): boolean
	if faccionA == "Neutral" or faccionB == "Neutral" then
		return false
	end
	return not CombateServidor.sonEnemigos(faccionA, faccionB)
end

local function notificarClientesCombate(posicion: Vector3, tipo: string, extra: { [string]: any }?)
	if not eventoCombateRemote then
		return
	end
	local payload: { [string]: any } = {
		tipo = tipo,
		posicion = posicion,
	}
	if extra then
		for k, v in extra do
			payload[k] = v
		end
	end
	for _, jugador in Players:GetPlayers() do
		local ch = jugador.Character
		local r = ch and obtenerRaiz(ch)
		if not r or (r.Position - posicion).Magnitude <= 170 then
			eventoCombateRemote:FireClient(jugador, payload)
		end
	end
end

-- Efecto 3D real: particulas incandescentes, anillo expansivo 3D y luz efimera.
function CombateServidor.crearChispas3D(posicion: Vector3, tipo: string, normal: Vector3?)
	local ancla = Instance.new("Part")
	ancla.Name = "EfectoCombate3D"
	ancla.Size = Vector3.new(0.3, 0.3, 0.3)
	ancla.Transparency = 1
	ancla.Anchored = true
	ancla.CanCollide = false
	ancla.CanQuery = false
	ancla.CanTouch = false
	ancla.Position = posicion
	ancla.Parent = workspace

	local esPolvo = tipo == "esquiva"
	local colorIni = COLOR_CHISPA_CHOQUE
	local colorFin = Color3.fromRGB(255, 250, 220)
	local cantidad = 22
	local velocidadMax = 28

	if tipo == "escudo_azul" then
		colorIni = COLOR_ESCUDO_AZUL
		colorFin = Color3.fromRGB(190, 238, 255)
		cantidad = 24
	elseif tipo == "penetracion_escudo" then
		colorIni = COLOR_ESCUDO_ROJO
		colorFin = Color3.fromRGB(255, 178, 72)
		cantidad = 32
		velocidadMax = 32
	elseif tipo == "parada" then
		colorIni = COLOR_CHISPA_PARADA
		colorFin = COLOR_CHISPA_CHOQUE
		cantidad = 36
		velocidadMax = 36
	elseif esPolvo then
		colorIni = COLOR_POLVO_ARENA
		colorFin = Color3.fromRGB(162, 130, 88)
		cantidad = 18
		velocidadMax = 14
	end

	local emisor = Instance.new("ParticleEmitter")
	emisor.Color = ColorSequence.new(colorIni, colorFin)
	emisor.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, if esPolvo then 1.1 else 0.42),
		NumberSequenceKeypoint.new(1, if esPolvo then 2.2 else 0.04),
	})
	emisor.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, if esPolvo then 0.35 else 0),
		NumberSequenceKeypoint.new(1, 1),
	})
	emisor.LightEmission = if esPolvo then 0.05 else 1
	emisor.Lifetime = NumberRange.new(if esPolvo then 0.35 else 0.18, if esPolvo then 0.6 else 0.44)
	emisor.Speed = NumberRange.new(if esPolvo then 5 else 11, velocidadMax)
	emisor.SpreadAngle = Vector2.new(180, 180)
	emisor.Acceleration = Vector3.new(0, if esPolvo then 2 else -34, 0)
	emisor.Rate = 0
	emisor.Parent = ancla
	emisor:Emit(cantidad)

	if not esPolvo then
		local luz = Instance.new("PointLight")
		luz.Color = colorIni
		luz.Brightness = if tipo == "parada" then 4.5 else 3.2
		luz.Range = 14
		luz.Parent = ancla
		Debris:AddItem(luz, 0.16)

		-- Anillo de onda 3D orientado en el impacto
		local anillo = Instance.new("Part")
		anillo.Name = "OndaCombate3D"
		anillo.Shape = Enum.PartType.Cylinder
		anillo.Size = Vector3.new(0.12, 0.8, 0.8)
		anillo.Color = colorIni
		anillo.Material = Enum.Material.Neon
		anillo.Transparency = 0.25
		anillo.Anchored = true
		anillo.CanCollide = false
		anillo.CanQuery = false
		anillo.CanTouch = false
		local dirNormal = if normal and normal.Magnitude > 0.05 then normal.Unit else Vector3.new(0, 1, 0)
		anillo.CFrame = CFrame.lookAt(posicion, posicion + dirNormal) * CFrame.Angles(0, math.rad(90), 0)
		anillo.Parent = workspace

		local radioFinal = if tipo == "parada" then 6.2 elseif tipo == "penetracion_escudo" then 5.4 else 3.8
		local tw = TweenService:Create(
			anillo,
			TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Size = Vector3.new(0.06, radioFinal, radioFinal), Transparency = 1 }
		)
		tw:Play()
		Debris:AddItem(anillo, 0.28)
	end

	Debris:AddItem(ancla, 0.75)
end

-- Crea o actualiza la envolvente 3D del Escudo Holtzman sobre el personaje.
function CombateServidor.configurarEscudo(modelo: Model, activo: boolean)
	modelo:SetAttribute("EscudoHoltzmanActivo", activo)
	local raiz = obtenerRaiz(modelo) or (modelo:FindFirstChild("UpperTorso", true) :: BasePart?)
	if not raiz then
		return
	end

	local esfera = modelo:FindFirstChild("EscudoHoltzman3D") :: Part?
	local brillo = modelo:FindFirstChild("BrilloEscudoHoltzman") :: Highlight?

	if not activo then
		if esfera then
			esfera.Transparency = 1
		end
		if brillo then
			brillo.Enabled = false
		end
		return
	end

	if not esfera then
		local _, boxSize = modelo:GetBoundingBox()
		local diametroXZ = math.clamp(math.max(boxSize.X, boxSize.Z) + 1.45, 3.6, 5.2)
		local altoY = math.clamp(boxSize.Y + 0.9, 5.2, 7.2)

		local p = Instance.new("Part")
		p.Name = "EscudoHoltzman3D"
		p.Shape = Enum.PartType.Block
		p.Size = Vector3.new(diametroXZ, altoY, diametroXZ)
		p.Color = COLOR_ESCUDO_REPOSO
		p.Material = Enum.Material.ForceField
		p.Transparency = 0.88
		p.Anchored = false
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Massless = true
		p.CastShadow = false
		p.CFrame = raiz.CFrame
		p.Parent = modelo

		local mallaEscudo = Instance.new("SpecialMesh")
		mallaEscudo.MeshType = Enum.MeshType.Sphere
		mallaEscudo.Parent = p

		local w = Instance.new("WeldConstraint")
		w.Part0 = raiz
		w.Part1 = p
		w.Parent = p
		esfera = p
	else
		esfera.Color = COLOR_ESCUDO_REPOSO
		esfera.Transparency = 0.88
	end

	if not brillo then
		local h = Instance.new("Highlight")
		h.Name = "BrilloEscudoHoltzman"
		h.Adornee = modelo
		h.DepthMode = Enum.HighlightDepthMode.Occluded
		h.FillColor = COLOR_ESCUDO_REPOSO
		h.OutlineColor = Color3.fromRGB(130, 205, 255)
		h.FillTransparency = 0.96
		h.OutlineTransparency = 0.72
		h.Enabled = false
		h.Parent = modelo
		brillo = h
	end

	-- Solo dejamos el Highlight encendido en reposo para jugadores (evita superar el limite de Highlights con 28 NPCs).
	local esJugador = Players:GetPlayerFromCharacter(modelo) ~= nil
	if brillo then
		brillo.FillColor = COLOR_ESCUDO_REPOSO
		brillo.OutlineColor = Color3.fromRGB(130, 205, 255)
		brillo.FillTransparency = 0.96
		brillo.OutlineTransparency = 0.72
		brillo.Enabled = esJugador
	end
end

-- Pulso visual del escudo Holtzman: azul electrico al rechazar golpe rapido; rojo intenso al ser penetrado lento.
function CombateServidor.pulsoEscudo(modelo: Model, penetrado: boolean, puntoImpacto: Vector3, normal: Vector3?)
	if modelo:GetAttribute("EscudoHoltzmanActivo") ~= true then
		return
	end
	local esfera = modelo:FindFirstChild("EscudoHoltzman3D") :: Part?
	local brillo = modelo:FindFirstChild("BrilloEscudoHoltzman") :: Highlight?
	local colorPulso = if penetrado then COLOR_ESCUDO_ROJO else COLOR_ESCUDO_AZUL
	local duracion = if penetrado then 0.55 else 0.38
	local esJugador = Players:GetPlayerFromCharacter(modelo) ~= nil

	if esfera then
		esfera.Color = colorPulso
		esfera.Transparency = if penetrado then 0.32 else 0.40
		TweenService:Create(esfera, TweenInfo.new(duracion, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Color = COLOR_ESCUDO_REPOSO,
			Transparency = 0.88,
		}):Play()
	end

	if brillo then
		brillo.Enabled = true
		brillo.FillColor = colorPulso
		brillo.OutlineColor = if penetrado then Color3.fromRGB(255, 138, 74) else Color3.fromRGB(175, 232, 255)
		brillo.FillTransparency = if penetrado then 0.28 else 0.45
		brillo.OutlineTransparency = if penetrado then 0 else 0.05

		local tw = TweenService:Create(brillo, TweenInfo.new(duracion, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			FillColor = COLOR_ESCUDO_REPOSO,
			OutlineColor = Color3.fromRGB(130, 205, 255),
			FillTransparency = 0.96,
			OutlineTransparency = 0.72,
		})
		tw:Play()
		if not esJugador then
			task.delay(duracion + 0.02, function()
				if brillo.Parent and brillo.FillTransparency >= 0.9 then
					brillo.Enabled = false
				end
			end)
		end
	end

	CombateServidor.crearChispas3D(puntoImpacto, if penetrado then "penetracion_escudo" else "escudo_azul", normal)
end

local function registrarAlertaCombate(atacante: Model, objetivo: Model)
	local facVictima = obtenerFaccion(objetivo)
	local ahora = os.clock()
	for _, a in alertasActivas do
		if a.objetivo == objetivo and a.atacante == atacante then
			a.momento = ahora
			return
		end
	end
	table.insert(alertasActivas, {
		atacante = atacante,
		objetivo = objetivo,
		faccionVictima = facVictima,
		momento = ahora,
	})
end

-- Permite a NPCs aliados localizar peleas activas cercanas para acudir a ayudar.
function CombateServidor.obtenerCombateActivo(posicion: Vector3, faccionAyudante: string, radio: number): Model?
	local ahora = os.clock()
	local mejorAtacante: Model? = nil
	local mejorDist = radio

	for i = #alertasActivas, 1, -1 do
		local a = alertasActivas[i]
		if ahora - a.momento > 10 or not a.atacante.Parent or not a.objetivo.Parent then
			table.remove(alertasActivas, i)
		else
			local humAt = obtenerHumanoide(a.atacante)
			local humObj = obtenerHumanoide(a.objetivo)
			local rAt = obtenerRaiz(a.atacante)
			if not (humAt and humAt.Health > 0 and humObj and humObj.Health > 0 and rAt) then
				table.remove(alertasActivas, i)
			elseif CombateServidor.sonAliados(faccionAyudante, a.faccionVictima) and CombateServidor.sonEnemigos(faccionAyudante, obtenerFaccion(a.atacante)) then
				local dist = (rAt.Position - posicion).Magnitude
				if dist <= mejorDist then
					mejorDist = dist
					mejorAtacante = a.atacante
				end
			end
		end
	end
	return mejorAtacante
end

local function aplicarEmpuje(raizObjetivo: BasePart, dir: Vector3, fuerza: number)
	if raizObjetivo.Anchored then
		return
	end
	local plano = Vector3.new(dir.X, 0, dir.Z)
	if plano.Magnitude < 0.05 then
		return
	end
	local vel = plano.Unit * fuerza + Vector3.new(0, 6, 0)
	local att = raizObjetivo:FindFirstChild("AnclaEmpuje") :: Attachment?
	if not att then
		att = Instance.new("Attachment")
		att.Name = "AnclaEmpuje"
		att.Parent = raizObjetivo
	end
	local lv = Instance.new("LinearVelocity")
	lv.Name = "EmpujeCombate"
	lv.Attachment0 = att
	lv.MaxForce = 9500
	lv.RelativeTo = Enum.ActuatorRelativeTo.World
	lv.VectorVelocity = vel
	lv.Parent = raizObjetivo
	Debris:AddItem(lv, 0.16)
end

-- Resolucion unificada de impacto cuerpo a cuerpo para jugador y NPC.
function CombateServidor.aplicarGolpe(
	atacante: Model,
	objetivo: Model,
	opts: { dano: number, esLento: boolean, puntoImpacto: Vector3? }
): (boolean, string)
	if atacante == objetivo then
		return false, "mismo"
	end
	local humObj = obtenerHumanoide(objetivo)
	local rObj = obtenerRaiz(objetivo)
	local rAt = obtenerRaiz(atacante)
	if not (humObj and humObj.Health > 0 and rObj and rAt) then
		return false, "muerto"
	end

	local facAt = obtenerFaccion(atacante)
	local facObj = obtenerFaccion(objetivo)
	if not CombateServidor.sonEnemigos(facAt, facObj) then
		return false, "aliado"
	end

	local stObj = obtenerEstadoActor(objetivo)
	local stAt = obtenerEstadoActor(atacante)
	local ahora = os.clock()
	if ahora < stObj.invulnerableHasta then
		return false, "esquivado"
	end

	local deltaDesdeObj = rAt.Position - rObj.Position
	local dirHaciaAt = if deltaDesdeObj.Magnitude > 0.05 then deltaDesdeObj.Unit else -rObj.CFrame.LookVector
	local punto = opts.puntoImpacto or (rObj.Position + dirHaciaAt * 1.4 + Vector3.new(0, 0.8, 0))
	registrarAlertaCombate(atacante, objetivo)

	-- 1) Comprobar bloqueo y parada perfecta si el defensor mira al atacante
	local bloqueando = objetivo:GetAttribute("Bloqueando") == true
	if bloqueando and dirHaciaAt:Dot(rObj.CFrame.LookVector) > 0.15 then
		local esParadaPerfecta = (ahora - stObj.ultimoBloqueo) <= 0.26
		if esParadaPerfecta then
			stAt.aturdidoHasta = math.max(stAt.aturdidoHasta, ahora + 0.75)
			aplicarEmpuje(rAt, -dirHaciaAt, 32)
			CombateServidor.crearChispas3D(punto, "parada", dirHaciaAt)
			notificarClientesCombate(punto, "parada", { atacante = atacante, objetivo = objetivo })
			return true, "parada"
		end

		local danoBloqueado = if opts.esLento
			then math.max(4, math.floor(opts.dano * 0.5))
			else math.max(2, math.floor(opts.dano * 0.15))
		humObj:TakeDamage(danoBloqueado)
		aplicarEmpuje(rObj, -dirHaciaAt, 14)
		CombateServidor.crearChispas3D(punto, "choque", dirHaciaAt)
		notificarClientesCombate(punto, "choque", { atacante = atacante, objetivo = objetivo })
		return true, "bloqueado"
	end

	-- 2) Comprobar Escudo Personal Holtzman
	local tieneEscudo = objetivo:GetAttribute("EscudoHoltzmanActivo") == true
	if tieneEscudo then
		if opts.esLento then
			-- "La hoja lenta penetra el escudo": brilla rojo intenso y aplica el dano completo
			CombateServidor.pulsoEscudo(objetivo, true, punto, dirHaciaAt)
			humObj:TakeDamage(opts.dano)
			stObj.aturdidoHasta = math.max(stObj.aturdidoHasta, ahora + 0.45)
			aplicarEmpuje(rObj, -dirHaciaAt, 20)
			notificarClientesCombate(punto, "penetracion_escudo", { atacante = atacante, objetivo = objetivo, dano = opts.dano })
			return true, "penetrado"
		else
			-- Golpe rapido rechazado por el campo Holtzman: brilla azul y absorbe el 85%
			CombateServidor.pulsoEscudo(objetivo, false, punto, dirHaciaAt)
			local residual = math.max(2, math.floor(opts.dano * 0.15))
			humObj:TakeDamage(residual)
			aplicarEmpuje(rObj, -dirHaciaAt, 10)
			notificarClientesCombate(punto, "escudo_azul", { atacante = atacante, objetivo = objetivo, dano = residual })
			return true, "escudo_azul"
		end
	end

	-- 3) Sin escudo ni bloqueo: dano completo con chispas de impacto
	humObj:TakeDamage(opts.dano)
	aplicarEmpuje(rObj, -dirHaciaAt, if opts.esLento then 26 else 16)
	CombateServidor.crearChispas3D(punto, "impacto", dirHaciaAt)
	notificarClientesCombate(punto, "impacto", { atacante = atacante, objetivo = objetivo, dano = opts.dano })
	return true, "impacto"
end

-- Usado por Pistola Maula: los dardos de alta velocidad rebotan en azul contra Escudos Holtzman activos.
function CombateServidor.esImpactoMaula(atacante: Model, modeloObjetivo: Model, puntoImpacto: Vector3, danoBase: number)
	local hum = obtenerHumanoide(modeloObjetivo)
	if not (hum and hum.Health > 0) then
		return
	end
	if not CombateServidor.sonEnemigos(obtenerFaccion(atacante), obtenerFaccion(modeloObjetivo)) then
		return
	end
	registrarAlertaCombate(atacante, modeloObjetivo)
	if modeloObjetivo:GetAttribute("EscudoHoltzmanActivo") == true then
		CombateServidor.pulsoEscudo(modeloObjetivo, false, puntoImpacto)
		hum:TakeDamage(math.max(2, math.floor(danoBase * 0.15)))
		notificarClientesCombate(puntoImpacto, "escudo_azul", { atacante = atacante, objetivo = modeloObjetivo })
	else
		hum:TakeDamage(danoBase)
		CombateServidor.crearChispas3D(puntoImpacto, "impacto")
		notificarClientesCombate(puntoImpacto, "impacto", { atacante = atacante, objetivo = modeloObjetivo })
	end
end

-- Golpe de NPC enemigo o aliado contra jugador u otro NPC.
function CombateServidor.ejecutarGolpeNPC(atacante: Model, objetivo: Model, esLento: boolean, danoBase: number?): (boolean, string)
	local stAt = obtenerEstadoActor(atacante)
	if os.clock() < stAt.aturdidoHasta then
		return false, "aturdido"
	end
	local dano = danoBase or (if esLento then 28 else 14)
	return CombateServidor.aplicarGolpe(atacante, objetivo, { dano = dano, esLento = esLento })
end

local function buscarObjetivosEnArco(atacante: Model, origen: Vector3, frente: Vector3, alcance: number, dotMin: number): { Model }
	local encontrados: { Model } = {}
	local facAt = obtenerFaccion(atacante)

	local function revisar(modelo: Model)
		if modelo == atacante then
			return
		end
		local hum = obtenerHumanoide(modelo)
		local r = obtenerRaiz(modelo)
		if not (hum and hum.Health > 0 and r) then
			return
		end
		if not CombateServidor.sonEnemigos(facAt, obtenerFaccion(modelo)) then
			return
		end
		local delta = Vector3.new(r.Position.X - origen.X, (r.Position.Y - origen.Y) * 0.5, r.Position.Z - origen.Z)
		if delta.Magnitude <= alcance then
			local dir = if delta.Magnitude > 0.05 then delta.Unit else frente
			if dir:Dot(frente) >= dotMin or delta.Magnitude <= 3.2 then
				table.insert(encontrados, modelo)
			end
		end
	end

	for _, npc in CollectionService:GetTagged("NPCCombate") do
		if npc:IsA("Model") then
			revisar(npc)
		end
	end
	for _, otro in Players:GetPlayers() do
		if otro.Character and otro:GetAttribute("FaccionConfirmada") == true then
			revisar(otro.Character)
		end
	end
	return encontrados
end

local function tieneArmaCuerpoACuerpo(personaje: Model): (Tool?, string)
	for _, h in personaje:GetChildren() do
		if h:IsA("Tool") and h:GetAttribute("EsArmaCuerpoACuerpo") == true then
			return h, tostring(h:GetAttribute("TipoObjeto") or h.Name)
		end
	end
	return nil, ""
end

local function ejecutarAtaqueJugador(jugador: Player, esLento: boolean)
	local personaje = jugador.Character
	local hum = personaje and obtenerHumanoide(personaje)
	local raiz = personaje and obtenerRaiz(personaje)
	if not (personaje and hum and hum.Health > 0 and raiz) then
		return
	end
	local arma = tieneArmaCuerpoACuerpo(personaje)
	if not arma then
		return
	end

	local st = obtenerEstadoActor(personaje)
	local ahora = os.clock()
	if ahora < st.cooldownHasta or ahora < st.aturdidoHasta then
		return
	end

	personaje:SetAttribute("Bloqueando", false)
	st.tokenAtaque += 1
	local miToken = st.tokenAtaque

	if esLento then
		st.cooldownHasta = ahora + 0.95
		st.comboPaso = 0
		notificarClientesCombate(raiz.Position, "swing", { atacante = personaje, paso = 0, esLento = true, arma = arma.Name })

		task.delay(0.28, function()
			if st.tokenAtaque ~= miToken or not personaje.Parent or hum.Health <= 0 or os.clock() < st.aturdidoHasta then
				return
			end
			local frente = raiz.CFrame.LookVector
			local objetivos = buscarObjetivosEnArco(personaje, raiz.Position, frente, 9.0, 0.20)
			for _, obj in objetivos do
				CombateServidor.aplicarGolpe(personaje, obj, { dano = 36, esLento = true })
			end
		end)
	else
		local dentroVentana = (ahora - st.ultimoAtaque) <= 0.95
		st.comboPaso = if dentroVentana then ((st.comboPaso % 3) + 1) else 1
		st.ultimoAtaque = ahora
		st.cooldownHasta = ahora + 0.34

		local dano = if st.comboPaso == 1 then 15 elseif st.comboPaso == 2 then 18 else 24
		local alcance = if st.comboPaso == 3 then 8.8 else 7.8
		local pasoActual = st.comboPaso
		notificarClientesCombate(raiz.Position, "swing", { atacante = personaje, paso = pasoActual, esLento = false, arma = arma.Name })

		task.delay(0.11, function()
			if st.tokenAtaque ~= miToken or not personaje.Parent or hum.Health <= 0 or os.clock() < st.aturdidoHasta then
				return
			end
			local frente = raiz.CFrame.LookVector
			local objetivos = buscarObjetivosEnArco(personaje, raiz.Position, frente, alcance, 0.25)
			for _, obj in objetivos do
				CombateServidor.aplicarGolpe(personaje, obj, { dano = dano, esLento = false })
			end
		end)
	end
end

function CombateServidor.actualizarFaccionJugador(jugador: Player)
	local personaje = jugador.Character
	if not personaje then
		return
	end
	local faccion = tostring(jugador:GetAttribute("Faccion") or "Atreides")
	local porDefecto = faccion ~= "Fremen"
	CombateServidor.configurarEscudo(personaje, porDefecto)
end

function CombateServidor.start(remotes: Folder, guardado: any)
	guardadoRef = guardado
	eventoCombateRemote = remotes:WaitForChild("EventoCombate") :: RemoteEvent
	notificacionRemote = remotes:WaitForChild("NotificacionDune") :: RemoteEvent
	local accionCombateRemote = remotes:WaitForChild("AccionCombate") :: RemoteEvent

	accionCombateRemote.OnServerEvent:Connect(function(jugador, datos)
		if type(datos) ~= "table" then
			return
		end
		local personaje = jugador.Character
		local hum = personaje and obtenerHumanoide(personaje)
		local raiz = personaje and obtenerRaiz(personaje)
		if not (personaje and hum and hum.Health > 0 and raiz) then
			return
		end

		local accion = tostring(datos.accion or "")
		local st = obtenerEstadoActor(personaje)
		local ahora = os.clock()

		if accion == "ataque_rapido" then
			ejecutarAtaqueJugador(jugador, false)
		elseif accion == "ataque_lento" then
			ejecutarAtaqueJugador(jugador, true)
		elseif accion == "bloqueo" then
			local activar = datos.activo == true and tieneArmaCuerpoACuerpo(personaje) ~= nil
			local estaba = personaje:GetAttribute("Bloqueando") == true
			personaje:SetAttribute("Bloqueando", activar)
			if activar and not estaba then
				st.ultimoBloqueo = ahora
				st.walkSpeedBase = hum.WalkSpeed
				hum.WalkSpeed = math.min(hum.WalkSpeed, 7)
			elseif not activar and estaba then
				if st.walkSpeedBase then
					hum.WalkSpeed = st.walkSpeedBase
					st.walkSpeedBase = nil
				else
					hum.WalkSpeed = 10
				end
			end
		elseif accion == "esquiva" then
			if ahora - st.ultimaEsquiva < 1.05 or ahora < st.aturdidoHasta then
				return
			end
			st.ultimaEsquiva = ahora
			st.invulnerableHasta = ahora + 0.34
			personaje:SetAttribute("Bloqueando", false)

			local dir = if typeof(datos.direccion) == "Vector3" and datos.direccion.Magnitude > 0.1
				then Vector3.new(datos.direccion.X, 0, datos.direccion.Z).Unit
				else -raiz.CFrame.LookVector
			aplicarEmpuje(raiz, dir, 48)
			CombateServidor.crearChispas3D(raiz.Position - Vector3.new(0, 2.5, 0), "esquiva")
			notificarClientesCombate(raiz.Position, "esquiva", { atacante = personaje })
		elseif accion == "alternar_escudo" then
			local actual = personaje:GetAttribute("EscudoHoltzmanActivo") == true
			local nuevo = not actual
			CombateServidor.configurarEscudo(personaje, nuevo)
			if notificacionRemote then
				notificacionRemote:FireClient(jugador, {
					tipo = "objeto",
					titulo = "Escudo Personal Holtzman",
					texto = if nuevo
						then "Escudo activado: rechaza golpes rapidos y dardos; cuidado con las hojas lentas."
						else "Escudo desactivado: mayor sigilo frente a los gusanos del desierto.",
				})
			end
		end
	end)

	local function conectarPersonaje(jugador: Player, personaje: Model)
		personaje:SetAttribute("Bloqueando", false)
		task.defer(function()
			local st = guardadoRef and guardadoRef.obtenerEstado(jugador)
			local faccion = (st and st.faccion) or tostring(jugador:GetAttribute("Faccion") or "Atreides")
			CombateServidor.configurarEscudo(personaje, faccion ~= "Fremen")
		end)
		personaje.Destroying:Connect(function()
			estadosActor[personaje] = nil
		end)
	end

	local function conectarJugador(jugador: Player)
		jugador.CharacterAdded:Connect(function(personaje)
			conectarPersonaje(jugador, personaje)
		end)
		if jugador.Character then
			conectarPersonaje(jugador, jugador.Character)
		end
	end

	for _, j in Players:GetPlayers() do
		conectarJugador(j)
	end
	Players.PlayerAdded:Connect(conectarJugador)

	-- Limpieza ligera de alertas antiguas
	RunService.Heartbeat:Connect(function()
		local ahora = os.clock()
		for i = #alertasActivas, 1, -1 do
			if ahora - alertasActivas[i].momento > 10 then
				table.remove(alertasActivas, i)
			end
		end
	end)
end

return CombateServidor
