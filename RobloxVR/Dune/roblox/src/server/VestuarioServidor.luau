-- Personalizacion de trajes segun faccion (Destiltraje Fremen, Armadura Atreides, Coraza Harkonnen) y Ojos de Ibad.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Dune")
local Config = require(Shared:WaitForChild("Config"))
local TrajeDune = require(script.Parent:WaitForChild("TrajeDune"))

local VestuarioServidor = {}

local guardadoRef: any = nil
local notificacionRemote: RemoteEvent? = nil

local function buscarTraje(faccionId: string, trajeId: string?): any
	local lista = Config.TrajesPorFaccion[faccionId] or Config.TrajesPorFaccion.Atreides
	if trajeId then
		for _, t in lista do
			if t.id == trajeId then
				return t
			end
		end
	end
	return lista[1]
end

local function limpiarAccesoriosTraje(personaje: Model)
	TrajeDune.quitar(personaje)
	for _, nombre in { "CapaDuneJugador", "MochilaDestiltraje", "InsigniaPechoDune" } do
		local viejo = personaje:FindFirstChild(nombre)
		if viejo then
			viejo:Destroy()
		end
	end
end

-- Accesorios que se conservan (pelo, sombrero y cara). El resto (ropa en capas, espalda, cintura, hombros...) choca con capa y mochila.
local TIPOS_ACCESORIO_CONSERVAR = {
	[Enum.AccessoryType.Hair] = true,
	[Enum.AccessoryType.Hat] = true,
	[Enum.AccessoryType.Face] = true,
	[Enum.AccessoryType.Eyebrow] = true,
	[Enum.AccessoryType.Eyelash] = true,
}

local function esAccesorioDeCabeza(acc: Accessory): boolean
	if TIPOS_ACCESORIO_CONSERVAR[acc.AccessoryType] then
		return true
	end
	if acc.AccessoryType ~= Enum.AccessoryType.Unknown then
		return false
	end
	-- Accesorios antiguos sin tipo: se decide por el punto donde se enganchan
	local handle = acc:FindFirstChild("Handle")
	local enganche = handle and handle:FindFirstChildWhichIsA("Attachment")
	if not enganche then
		return true
	end
	local n = enganche.Name
	return n:find("Hair") ~= nil or n:find("Hat") ~= nil or n:find("Face") ~= nil
end

-- Quita ropa 2D, ropa en capas (Clothing/WrapLayer) y accesorios de cuerpo para que se vea limpio el traje de faccion.
local function quitarRopaAvatar(personaje: Model)
	for _, hijo in personaje:GetChildren() do
		if hijo:IsA("Shirt") or hijo:IsA("Pants") or hijo:IsA("ShirtGraphic") or hijo:IsA("Clothing") then
			hijo:Destroy()
		elseif hijo:IsA("Accessory") and not esAccesorioDeCabeza(hijo) then
			hijo:Destroy()
		end
	end
	for _, desc in personaje:GetDescendants() do
		if desc:IsA("WrapLayer") and not desc:FindFirstAncestorWhichIsA("Accessory") then
			desc:Destroy()
		end
	end
end

local avisados: { [Player]: boolean } = {}

function VestuarioServidor.aplicarTraje(jugador: Player)
	if not guardadoRef then
		return
	end
	local personaje = jugador.Character
	if not personaje or not personaje.Parent then
		return
	end
	local humanoid = personaje:FindFirstChildOfClass("Humanoid") or personaje:FindFirstChildWhichIsA("Humanoid", true)
	if not humanoid then
		if not avisados[jugador] then
			avisados[jugador] = true
			warn("[Dune] Vestuario: el personaje de " .. jugador.Name .. " aun no tiene Humanoid; se reintenta al cargar la apariencia.")
		end
		return
	end

	local estado = guardadoRef.obtenerEstado(jugador)
	local traje = buscarTraje(estado.faccion, estado.trajeId)
	if not traje then
		return
	end
	estado.trajeId = traje.id

	limpiarAccesoriosTraje(personaje)
	quitarRopaAvatar(personaje)

	-- En Fremen con capucha ocultamos temporalmente el pelo/sombrero del avatar para que no sobresalga por la capucha
	local ocultarPelo = estado.faccion == "Fremen"
	for _, hijo in personaje:GetChildren() do
		if hijo:IsA("Accessory") and (hijo.AccessoryType == Enum.AccessoryType.Hair or hijo.AccessoryType == Enum.AccessoryType.Hat) then
			for _, p in hijo:GetDescendants() do
				if p:IsA("BasePart") then
					if ocultarPelo then
						if p:GetAttribute("_TranspOrigDune") == nil then
							p:SetAttribute("_TranspOrigDune", p.Transparency)
						end
						p.Transparency = 1
					else
						local orig = p:GetAttribute("_TranspOrigDune")
						if type(orig) == "number" then
							p.Transparency = orig
							p:SetAttribute("_TranspOrigDune", nil)
						end
					end
				end
			end
		end
	end

	-- Aplicar paleta de colores del traje a torso, brazos y piernas (respetando cabeza y manos)
	local bodyColors = personaje:FindFirstChildOfClass("BodyColors")
	if bodyColors then
		bodyColors.TorsoColor3 = traje.torso
		bodyColors.LeftArmColor3 = traje.torso
		bodyColors.RightArmColor3 = traje.torso
		bodyColors.LeftLegColor3 = traje.piernas
		bodyColors.RightLegColor3 = traje.piernas
	end
	for _, parte in personaje:GetDescendants() do
		if parte:IsA("BasePart")
			and not parte:GetAttribute("PiezaTrajeDune")
			and not parte:FindFirstAncestorWhichIsA("Accessory")
		then
			TrajeDune.pintarExtremidad(parte, estado.faccion, traje.torso, traje.piernas)
		end
	end

	-- R15 usa UpperTorso; R6 usa Torso. Cada pieza se mide contra el rig real.
	local esR6 = humanoid.RigType == Enum.HumanoidRigType.R6
	local upperTorso = (if esR6 then personaje:FindFirstChild("Torso") else personaje:FindFirstChild("UpperTorso", true)) :: BasePart?
	if upperTorso then
		local cabezaTraje = (personaje:FindFirstChild("Head", true)) :: BasePart?
		TrajeDune.vestir(personaje, upperTorso, cabezaTraje, estado.faccion, {
			torso = traje.torso,
			piernas = traje.piernas,
			capa = traje.capa,
			acento = traje.acento,
		}, {
			conCapucha = estado.faccion == "Fremen",
			ojosIbad = estado.ojosIbad == true,
		})
	end
end

function VestuarioServidor.start(remotes: Folder, guardado: any)
	guardadoRef = guardado
	notificacionRemote = remotes:WaitForChild("NotificacionDune") :: RemoteEvent
	local cambiarTraje = remotes:WaitForChild("CambiarTraje") :: RemoteEvent

	cambiarTraje.OnServerEvent:Connect(function(jugador, datos)
		if type(datos) ~= "table" then
			return
		end
		local estado = guardado.obtenerEstado(jugador)
		if type(datos.trajeId) == "string" then
			local encontrado = buscarTraje(estado.faccion, datos.trajeId)
			if encontrado and encontrado.id == datos.trajeId then
				estado.trajeId = datos.trajeId
			end
		end
		if type(datos.ojosIbad) == "boolean" then
			estado.ojosIbad = datos.ojosIbad
		end
		VestuarioServidor.aplicarTraje(jugador)
		guardado.notificarCliente(jugador)
		if notificacionRemote then
			local traje = buscarTraje(estado.faccion, estado.trajeId)
			notificacionRemote:FireClient(jugador, {
				tipo = "objeto",
				titulo = "Vestuario actualizado",
				texto = "Has equipado: " .. (traje and traje.nombre or "Traje de faccion") .. (estado.ojosIbad and " (con Ojos de Ibad)." or "."),
			})
		end
	end)

	local function vigilarPersonaje(jugador: Player, personaje: Model)
		local pendiente = false
		local function programarReaplicar()
			if pendiente or jugador.Character ~= personaje or not personaje.Parent then
				return
			end
			pendiente = true
			task.delay(0.05, function()
				pendiente = false
				if jugador.Character == personaje and personaje.Parent then
					VestuarioServidor.aplicarTraje(jugador)
				end
			end)
		end

		-- Esperar a que existan Humanoid y torso antes de la primera aplicacion
		task.spawn(function()
			local limite = os.clock() + 5
			while os.clock() < limite and jugador.Character == personaje and personaje.Parent do
				local hum = personaje:FindFirstChildOfClass("Humanoid")
				local torso = personaje:FindFirstChild("UpperTorso", true) or personaje:FindFirstChild("Torso")
				if hum and torso and jugador:HasAppearanceLoaded() then
					VestuarioServidor.aplicarTraje(jugador)
					break
				end
				task.wait(0.05)
			end
		end)

		-- Vigilar inserciones tardias de ropa/accesorios durante 4 segundos
		local conn = personaje.ChildAdded:Connect(function(hijo)
			if hijo:IsA("Shirt")
				or hijo:IsA("Pants")
				or hijo:IsA("ShirtGraphic")
				or hijo:IsA("Clothing")
				or (hijo:IsA("Accessory") and not esAccesorioDeCabeza(hijo))
				or hijo:IsA("BodyColors")
			then
				programarReaplicar()
			end
		end)
		task.delay(4, function()
			if conn.Connected then
				conn:Disconnect()
			end
		end)
	end

	local function conectarJugador(jugador: Player)
		jugador.CharacterAdded:Connect(function(personaje)
			vigilarPersonaje(jugador, personaje)
		end)
		-- La descripcion del avatar puede llegar despues y sobrescribir el traje: se reaplica al terminar de cargar
		jugador.CharacterAppearanceLoaded:Connect(function(personaje)
			if jugador.Character == personaje and personaje.Parent then
				VestuarioServidor.aplicarTraje(jugador)
			end
		end)
		if jugador.Character then
			vigilarPersonaje(jugador, jugador.Character)
		end
	end

	Players.PlayerRemoving:Connect(function(jugador)
		avisados[jugador] = nil
	end)

	Players.PlayerAdded:Connect(conectarJugador)
	for _, j in Players:GetPlayers() do
		conectarJugador(j)
	end
end

return VestuarioServidor
