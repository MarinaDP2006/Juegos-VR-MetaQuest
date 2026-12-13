-- Agarre validado por el servidor. El cliente solo pide; el servidor decide si puede agarrar.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Dune")
local Config = require(Shared:WaitForChild("Config"))

local AgarreServidor = {}

local ultimaPeticion: { [Player]: number } = {}

local function valido(objeto: any): boolean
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

function AgarreServidor.start(remotes: Folder, alAgarrar: ((Player, BasePart) -> ())?)
	local pedir = remotes:WaitForChild("PedirAgarre") :: RemoteEvent
	local soltar = remotes:WaitForChild("Soltar") :: RemoteEvent

	pedir.OnServerEvent:Connect(function(jugador, objeto)
		local ahora = os.clock()
		if (ultimaPeticion[jugador] or 0) > ahora - 0.1 then
			return
		end
		ultimaPeticion[jugador] = ahora
		if not valido(objeto) or not cercaDelJugador(jugador, objeto) then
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
		if not valido(objeto) or objeto:GetAttribute("HeldBy") ~= jugador.UserId then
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

	Players.PlayerRemoving:Connect(function(jugador)
		ultimaPeticion[jugador] = nil
		for _, objeto in CollectionService:GetTagged(Config.Servidor.EtiquetaAgarrable) do
			if objeto:IsA("BasePart") and objeto:GetAttribute("HeldBy") == jugador.UserId then
				objeto:SetAttribute("HeldBy", nil)
				pcall(function()
					objeto:SetNetworkOwnershipAuto()
				end)
			end
		end
	end)
end

return AgarreServidor
