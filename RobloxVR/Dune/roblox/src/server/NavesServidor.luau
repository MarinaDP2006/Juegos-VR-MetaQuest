-- Controlador de vuelo libre para todas las naves pilotables de Arrakis (Ornitopteros con alas animadas + Lanzaderas VTOL).
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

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
	spawnCF: CFrame,
	yaw: number,
	inputAdelante: number,
	inputGiro: number,
	inputVertical: number,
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

	local nave: NaveActiva = {
		modelo = inst,
		chasis = chasis,
		asiento = asiento,
		piloto = nil,
		velocidadMax = velocidadMax,
		esOrnitoptero = esOrni,
		spawnCF = spawnCF,
		yaw = obtenerYaw(chasis.CFrame),
		inputAdelante = 0,
		inputGiro = 0,
		inputVertical = 0,
		alas = alas,
		linVel = nil,
		alignOri = nil,
		ultimoAbandono = 0,
	}
	naves[inst] = nave

	local prompt = chasis:FindFirstChild("PilotarNave") :: ProximityPrompt?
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
				nave.piloto = jugador
				nave.yaw = obtenerYaw(chasis.CFrame)
				nave.inputAdelante = 0
				nave.inputGiro = 0
				nave.inputVertical = 0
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
						texto = string.upper(inst.Name) .. "  |  W/S: Avanzar  |  A/D: Girar  |  Espacio: Subir  |  Q: Bajar  |  Salto doble / E: Salir",
					})
				end
				if notificacionRemote then
					notificacionRemote:FireClient(jugador, {
						tipo = "viaje",
						titulo = "Controles de vuelo activos",
						texto = "Pilota libremente por todo Arrakis con W/A/S/D, Espacio para ascender y Q para descender.",
					})
				end
			end
		else
			local anterior = nave.piloto
			nave.piloto = nil
			nave.inputAdelante = 0
			nave.inputGiro = 0
			nave.inputVertical = 0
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
				-- Giro yaw + alabeo e inclinacion cinematograficos
				nave.yaw += -nave.inputGiro * 1.65 * paso
				local pitch = math.rad(-nave.inputAdelante * 9 + nave.inputVertical * 7)
				local roll = math.rad(-nave.inputGiro * 18)
				nave.alignOri.CFrame = CFrame.Angles(0, nave.yaw, 0) * CFrame.Angles(pitch, 0, roll)

				local dirFrente = Vector3.new(-math.sin(nave.yaw), 0, -math.cos(nave.yaw))
				local velH = dirFrente * (nave.inputAdelante * nave.velocidadMax)
				local velV = nave.inputVertical * 46

				-- Limites del mundo abierto 1600x1600 y techo/suelo seguros
				local pos = nave.chasis.Position
				if pos.Y <= 4.5 and velV < 0 then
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

				-- Aleteo realista de libelula para Ornitopteros en vuelo
				if nave.esOrnitoptero and #nave.alas > 0 then
					local frecuencia = 26 + math.abs(nave.inputAdelante) * 14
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
