-- Selección de héroe y guardado manual (Ajustes › Guardar) con DataStoreService.
local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Marvel"):WaitForChild("Config"))

local ProgressServer = {}

local store: DataStore? = nil
do
	local ok, result = pcall(function()
		return DataStoreService:GetDataStore(Config.Server.DataStoreName)
	end)
	if ok then
		store = result
	else
		warn("[Marvel] DataStore no disponible (¿lugar sin publicar o sin acceso a API en Studio?):", result)
	end
end

local lastSave: { [Player]: number } = {}

local function keyFor(player: Player): string
	return "u_" .. player.UserId
end

local function withRetry<T>(fn: () -> T): (boolean, T?)
	for attempt = 1, 3 do
		local ok, result = pcall(fn)
		if ok then
			return true, result
		end
		warn("[Marvel] DataStore intento", attempt, "falló:", result)
		task.wait(attempt)
	end
	return false, nil
end

function ProgressServer.start(remotes: Folder)
	local selectHero = remotes:WaitForChild("SelectHero") :: RemoteEvent
	local saveGame = remotes:WaitForChild("SaveGame") :: RemoteEvent
	local saveResult = remotes:WaitForChild("SaveResult") :: RemoteEvent

	local function onPlayerAdded(player: Player)
		if not store then
			return
		end
		local ok, data = withRetry(function()
			return (store :: DataStore):GetAsync(keyFor(player))
		end)
		if ok and type(data) == "table" and type(data.hero) == "string" and Config.HeroById[data.hero] then
			player:SetAttribute("Hero", data.hero)
		end
	end
	Players.PlayerAdded:Connect(onPlayerAdded)
	for _, p in Players:GetPlayers() do
		task.spawn(onPlayerAdded, p)
	end

	selectHero.OnServerEvent:Connect(function(player, heroId)
		if type(heroId) == "string" and Config.HeroById[heroId] then
			player:SetAttribute("Hero", heroId)
		end
	end)

	saveGame.OnServerEvent:Connect(function(player)
		local now = os.clock()
		if (lastSave[player] or -math.huge) > now - Config.Server.SaveCooldown then
			saveResult:FireClient(player, false, "Espera unos segundos")
			return
		end
		lastSave[player] = now
		if not store then
			saveResult:FireClient(player, false, "Guardado no disponible aquí")
			return
		end
		local data = { version = 1, hero = player:GetAttribute("Hero") }
		local ok = withRetry(function()
			return (store :: DataStore):SetAsync(keyFor(player), data, { player.UserId })
		end)
		saveResult:FireClient(player, ok, ok and "Partida guardada" or "No se pudo guardar")
	end)

	Players.PlayerRemoving:Connect(function(player)
		lastSave[player] = nil
	end)
end

return ProgressServer
