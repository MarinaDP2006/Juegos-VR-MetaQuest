-- Controlador de vuelo libre para todas las naves pilotables de Arrakis (Ornitopteros con alas animadas + Lanzaderas VTOL).
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Dune")
local Config = require(Shared:WaitForChild("Config"))

local NavesServidor = {}

type NaveActiva = {
	modelo: Model,
	chasis: BasePart,
	asiento: VehicleSeat,
	piloto: Player?,
	velocidadMax: number,
	esOrnitoptero: boolean,
	soloTerrestre: boolean,
	alturaPatines: number,
	spawnCF: CFrame,
	yaw: number,
	inputAdelante: number,
	inputGiro: number,
	inputVertical: number,
	impulsoActivo: boolean,
	pilotoEnVR: boolean,
	rayParams: RaycastParams,
	ultimoFiltroRay: number,
	tweenAterrizaje: Tween?,
	alas: { { parte: BasePart, weld: WeldConstraint?, lado: number, offsetBase: CFrame } },
	linVel: LinearVelocity?,
	alignOri: AlignOrientation?,
	ultimoAbandono: number,
}

local naves: { [Model]: NaveActiva } = {}
local pilotoANave: { [Player]: NaveActiva } = {}
local estadoVueloRemote: RemoteEvent? = nil
local notificacionRemote: RemoteEvent? = nil

local function anclarModelo(modelo: Model, anclado: boolean)
	for _, d in modelo:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = anclado
		end
	end
end

local function obtenerYaw(cf: CFrame): number
	local look = cf.LookVector
	return math.atan2(-look.X, -look.Z)
end

-- Calcula la altura del suelo o plataforma real debajo de la nave reutilizando RaycastParams y excluyendo a Shai-Hulud.
local function alturaSueloBajoNave(nave: NaveActiva): number
	local ahora = os.clock()
	if ahora - nave.ultimoFiltroRay >= 0.5 then
		nave.ultimoFiltroRay = ahora
		local excluidos: { Instance } = { nave.modelo }
		for _, j in Players:GetPlayers() do
			if j.Character then
				table.insert(excluidos, j.Character)
			end
		end
		local gusano = workspace:FindFirstChild("ShaiHuludColosal")
		if gusano then
			table.insert(excluidos, gusano)
		end
		nave.rayParams.FilterDescendantsInstances = excluidos
	end
	local pos = nave.chasis.Position
	local hit = workspace:Raycast(Vector3.new(pos.X, pos.Y + 4, pos.Z), Vector3.new(0, -320, 0), nave.rayParams)
	return if hit then hit.Position.Y else 0
end

local function restaurarAlas(nave: NaveActiva)
	if not nave.esOrnitoptero then
		return
	end
	for _, ala in nave.alas do
		if ala.weld then
			ala.weld.Enabled = false
		end
		ala.parte.CFrame = nave.chasis.CFrame * ala.offsetBase
		if ala.weld then
			ala.weld.Enabled = true
		end
	end
end

local function restaurarAlasYPosarEnPatines(nave: NaveActiva)
	local sueloY = alturaSueloBajoNave(nave)
	local alturaPatines = nave.alturaPatines
	local pos = nave.chasis.Position
	local destinoY = math.max(sueloY + alturaPatines, alturaPatines)
	local destino = CFrame.new(pos.X, destinoY, pos.Z) * CFrame.Angles(0, nave.yaw, 0)
	local dist = math.abs(pos.Y - destinoY)

	if nave.tweenAterrizaje then
		nave.tweenAterrizaje:Cancel()
		nave.tweenAterrizaje = nil
	end

	if dist <= 12 then
		nave.modelo:PivotTo(destino)
		restaurarAlas(nave)
	else
		-- Descenso suave con Tween si se bajo en altura (> 12 studs) en vez de teletransporte brusco
		restaurarAlas(nave)
		for _, d in nave.modelo:GetDescendants() do
			if d:IsA("BasePart") and d ~= nave.chasis then
				d.Anchored = false
			end
		end
		nave.chasis.Anchored = true
		local dur = math.clamp(dist / 42, 0.35, 4.0)
		local tw = TweenService:Create(nave.chasis, TweenInfo.new(dur, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), { CFrame = destino })
		nave.tweenAterrizaje = tw
		tw.Completed:Connect(function(estado)
			if nave.tweenAterrizaje == tw then
				nave.tweenAterrizaje = nil
			end
			if estado == Enum.PlaybackState.Completed and nave.piloto == nil then
				anclarModelo(nave.modelo, true)
				restaurarAlas(nave)
			end
		end)
		tw:Play()
	end
end

local function configurarFisicaVuelo(nave: NaveActiva, activar: boolean)
	local chasis = nave.chasis
	if activar then
		local att = chasis:FindFirstChild("CentroVuelo") :: Attachment?
		if not att then
			att = Instance.new("Attachment")
			att.Name = "CentroVuelo"
			att.Parent = chasis
		end

		local lv = chasis:FindFirstChild("VelocidadVuelo") :: LinearVelocity?
		if not lv then
			lv = Instance.new("LinearVelocity")
			lv.Name = "VelocidadVuelo"
			lv.Attachment0 = att
			lv.MaxForce = math.huge
			lv.RelativeTo = Enum.ActuatorRelativeTo.World
			lv.Parent = chasis
		end
		lv.VectorVelocity = Vector3.zero
		nave.linVel = lv

		local ao = chasis:FindFirstChild("OrientacionVuelo") :: AlignOrientation?
		if not ao then
			ao = Instance.new("AlignOrientation")
			ao.Name = "OrientacionVuelo"
			ao.Mode = Enum.OrientationAlignmentMode.OneAttachment
			ao.Attachment0 = att
			ao.MaxTorque = math.huge
			ao.Responsiveness = 18
			ao.Parent = chasis
		end
		ao.CFrame = chasis.CFrame
		nave.alignOri = ao

		anclarModelo(nave.modelo, false)
	else
		if nave.linVel then
			nave.linVel:Destroy()
			nave.linVel = nil
		end
		if nave.alignOri then
			nave.alignOri:Destroy()
			nave.alignOri = nil
		end
		chasis.AssemblyLinearVelocity = Vector3.zero
		chasis.AssemblyAngularVelocity = Vector3.zero
		anclarModelo(nave.modelo, true)
	end
end

local function registrarNave(inst: Instance)
	if not inst:IsA("Model") or naves[inst] then
		return
	end
	local chasis = inst.PrimaryPart
	local asiento = inst:FindFirstChild("AsientoPiloto", true)
	if not (chasis and asiento and asiento:IsA("VehicleSeat")) then
		return
	end

	local spawnAttr = inst:GetAttribute("SpawnCFrame")
	local spawnCF = if typeof(spawnAttr) == "CFrame" then spawnAttr else chasis.CFrame
	local velocidadMax = tonumber(inst:GetAttribute("VelocidadNave")) or 95
	local esOrni = tostring(inst:GetAttribute("TipoNave") or "") == "Ornitoptero"
	local soloTerrestre = inst:GetAttribute("SoloTerrestre") == true
	local alturaPatines = tonumber(inst:GetAttribute("AlturaPatines")) or (if esOrni then 2.8 else 4.5)

	-- Localizar las 4 alas del Ornitoptero para aleteo visual realista
	local alas: { { parte: BasePart, weld: WeldConstraint?, lado: number, offsetBase: CFrame } } = {}
	if esOrni then
		for _, d in inst:GetDescendants() do
			if d:IsA("BasePart") and d:GetAttribute("LadoAla") ~= nil then
				local weld = d:FindFirstChildOfClass("WeldConstraint")
				table.insert(alas, {
					parte = d,
					weld = weld,
					lado = tonumber(d:GetAttribute("LadoAla")) or 1,
					offsetBase = chasis.CFrame:ToObjectSpace(d.CFrame),
				})
			end
		end
	end

	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	rayParams.FilterDescendantsInstances = { inst }

	local nave: NaveActiva = {
		modelo = inst,
		chasis = chasis,
		asiento = asiento,
		piloto = nil,
		velocidadMax = velocidadMax,
		esOrnitoptero = esOrni,
		soloTerrestre = soloTerrestre,
		alturaPatines = alturaPatines,
		spawnCF = spawnCF,
		yaw = obtenerYaw(chasis.CFrame),
		inputAdelante = 0,
		inputGiro = 0,
		inputVertical = 0,
		impulsoActivo = false,
		pilotoEnVR = false,
		rayParams = rayParams,
		ultimoFiltroRay = 0,
		tweenAterrizaje = nil,
		alas = alas,
		linVel = nil,
		alignOri = nil,
		ultimoAbandono = 0,
	}
	naves[inst] = nave

	local prompt = (chasis:FindFirstChild("PilotarNave") or inst:FindFirstChild("PilotarNave", true)) :: ProximityPrompt?
	if prompt then
		prompt.Triggered:Connect(function(jugador)
			if nave.piloto and nave.piloto ~= jugador then
				if notificacionRemote then
					notificacionRemote:FireClient(jugador, {
						tipo = "aviso",
						titulo = inst.Name,
						texto = "Esta nave ya esta siendo pilotada por otro viajero.",
					})
				end
				return
			end
			local personaje = jugador.Character
			local hum = personaje and personaje:FindFirstChildOfClass("Humanoid")
			if not (hum and hum.Health > 0) then
				return
			end
			asiento:Sit(hum)
		end)
	end

	asiento:GetPropertyChangedSignal("Occupant"):Connect(function()
		local ocupante = asiento.Occupant
		if ocupante then
			local personaje = ocupante.Parent
			local jugador = personaje and Players:GetPlayerFromCharacter(personaje)
			if jugador then
				if nave.tweenAterrizaje then
					nave.tweenAterrizaje:Cancel()
					nave.tweenAterrizaje = nil
				end
				nave.piloto = jugador
				nave.yaw = obtenerYaw(chasis.CFrame)
				nave.inputAdelante = 0
				nave.inputGiro = 0
				nave.inputVertical = 0
				nave.impulsoActivo = false
				nave.pilotoEnVR = false
				nave.ultimoAbandono = 0
				pilotoANave[jugador] = nave
				if prompt then
					prompt.Enabled = false
				end
				configurarFisicaVuelo(nave, true)
				if estadoVueloRemote then
					estadoVueloRemote:FireClient(jugador, {
						activo = true,
						modo = "nave",
						texto = string.upper(inst.Name) .. "  |  WASD: Volar  |  E: Subir  |  Q: Bajar  |  Shift: Impulso  |  Espacio: Salir",
					})
				end
				if notificacionRemote then
					notificacionRemote:FireClient(jugador, {
						tipo = "viaje",
						titulo = "Controles de vuelo activos",
						texto = "Vuela con WASD, sube con E, baja con Q, acelera con Shift y pulsa Espacio para salir.",
					})
				end
			end
		else
			local anterior = nave.piloto
			nave.piloto = nil
			nave.inputAdelante = 0
			nave.inputGiro = 0
			nave.inputVertical = 0
			nave.impulsoActivo = false
			nave.ultimoAbandono = os.clock()
			if anterior then
				if pilotoANave[anterior] == nave then
					pilotoANave[anterior] = nil
				end
				if estadoVueloRemote then
					estadoVueloRemote:FireClient(anterior, { activo = false, modo = "ninguno" })
				end
			end
			configurarFisicaVuelo(nave, false)
			restaurarAlasYPosarEnPatines(nave)
			if prompt then
				prompt.Enabled = true
			end
		end
	end)
end

function NavesServidor.start(remotes: Folder)
	estadoVueloRemote = remotes:WaitForChild("EstadoVuelo") :: RemoteEvent
	notificacionRemote = remotes:WaitForChild("NotificacionDune") :: RemoteEvent
	local controlNave = remotes:WaitForChild("ControlNave") :: RemoteEvent

	for _, inst in CollectionService:GetTagged("NavePilotable") do
		registrarNave(inst)
	end
	CollectionService:GetInstanceAddedSignal("NavePilotable"):Connect(registrarNave)

	controlNave.OnServerEvent:Connect(function(jugador, datos)
		local nave = pilotoANave[jugador]
		if not nave or type(datos) ~= "table" then
			return
		end
		nave.inputAdelante = math.clamp(tonumber(datos.adelante) or 0, -1, 1)
		nave.inputGiro = math.clamp(tonumber(datos.giro) or 0, -1, 1)
		nave.inputVertical = math.clamp(tonumber(datos.vertical) or 0, -1, 1)
		nave.impulsoActivo = datos.impulso == true
		if type(datos.vr) == "boolean" then
			nave.pilotoEnVR = datos.vr
		end
		if datos.salir == true and nave.asiento.Occupant then
			nave.asiento.Occupant.Sit = false
		end
	end)

	Players.PlayerRemoving:Connect(function(jugador)
		local nave = pilotoANave[jugador]
		if nave then
			pilotoANave[jugador] = nil
			nave.piloto = nil
			configurarFisicaVuelo(nave, false)
		end
	end)

	RunService.Heartbeat:Connect(function(dt)
		local paso = math.min(dt, 0.05)
		local ahora = os.clock()

		for _, nave in naves do
			if nave.piloto and nave.linVel and nave.alignOri then
				-- Giro yaw + alabeo e inclinacion (en VR sin pitch ni roll para evitar mareos)
				nave.yaw += -nave.inputGiro * (if nave.pilotoEnVR then 1.25 else 1.65) * paso
				local pitch = if nave.pilotoEnVR then 0 else math.rad(-nave.inputAdelante * 9 + nave.inputVertical * 7)
				local roll = if nave.pilotoEnVR then 0 else math.rad(-nave.inputGiro * 18)
				nave.alignOri.CFrame = CFrame.Angles(0, nave.yaw, 0) * CFrame.Angles(pitch, 0, roll)

				local factorImpulso = if nave.impulsoActivo then 1.65 else 1
				local factorVR = if nave.pilotoEnVR then 0.8 else 1
				local dirFrente = Vector3.new(-math.sin(nave.yaw), 0, -math.cos(nave.yaw))
				local velH = dirFrente * (nave.inputAdelante * nave.velocidadMax * factorImpulso * factorVR)
				local velV = if nave.soloTerrestre then 0 else nave.inputVertical * (if nave.impulsoActivo then 62 else 46) * factorVR

				-- Limites del mundo abierto 1600x1600 y techo/suelo seguros (se adapta a dunas y plataformas)
				local pos = nave.chasis.Position
				local sueloY = alturaSueloBajoNave(nave)
				local alturaMin = sueloY + nave.alturaPatines
				if nave.soloTerrestre then
					velV = math.clamp((alturaMin - pos.Y) * 6, -18, 18)
				elseif pos.Y <= alturaMin and velV < 0 then
					velV = 0
				elseif pos.Y >= 240 and velV > 0 then
					velV = 0
				end
				if math.abs(pos.X) > 740 and (pos.X * velH.X > 0) then
					velH = Vector3.new(0, 0, velH.Z)
				end
				if math.abs(pos.Z) > 740 and (pos.Z * velH.Z > 0) then
					velH = Vector3.new(velH.X, 0, 0)
				end

				nave.linVel.VectorVelocity = Vector3.new(velH.X, velV, velH.Z)

				-- Aleteo realista de libelula para Ornitopteros en vuelo (mas rapido con Shift impulso)
				if nave.esOrnitoptero and #nave.alas > 0 then
					local frecuencia = 26 + math.abs(nave.inputAdelante) * 14 + (if nave.impulsoActivo then 12 else 0)
					local amplitud = math.rad(13)
					local ang = math.sin(ahora * frecuencia) * amplitud
					for _, ala in nave.alas do
						if ala.weld then
							ala.weld.Enabled = false
						end
						ala.parte.CFrame = nave.chasis.CFrame * ala.offsetBase * CFrame.Angles(0, 0, ang * ala.lado)
						if ala.weld then
							ala.weld.Enabled = true
						end
					end
				end
			elseif nave.piloto == nil and nave.ultimoAbandono > 0 and (ahora - nave.ultimoAbandono) > 95 then
				-- Si la nave se dejo abandonada lejos de su pista durante 95s, regresa limpia a su plataforma
				nave.ultimoAbandono = 0
				if (nave.chasis.Position - nave.spawnCF.Position).Magnitude > 25 then
					nave.modelo:PivotTo(nave.spawnCF)
				end
			end
		end
	end)
end

return NavesServidor
