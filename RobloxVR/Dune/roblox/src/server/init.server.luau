-- Arranque del servidor de Dune: remotos, guardado y sala de pruebas.
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Dune")
local Config = require(Shared:WaitForChild("Config"))

local remotes = Instance.new("Folder")
remotes.Name = "Remotes"
for _, nombre in { "PedirAgarre", "Soltar" } do
	local remoto = Instance.new("RemoteEvent")
	remoto.Name = nombre
	remoto.Parent = remotes
end
remotes.Parent = Shared

local store: DataStore? = nil
local okStore, resultadoStore = pcall(function()
	return DataStoreService:GetDataStore(Config.Servidor.DataStore)
end)
if okStore then
	store = resultadoStore
else
	warn("[Dune] DataStore no disponible:", resultadoStore)
end

local function conReintentos(funcion)
	for intento = 1, 3 do
		local ok, resultado = pcall(funcion)
		if ok then
			return true, resultado
		end
		warn("[Dune] DataStore intento", intento, "fallo:", resultado)
		task.wait(intento)
	end
	return false, nil
end

local function claveJugador(jugador: Player): string
	return "u_" .. jugador.UserId
end

local function cargarJugador(jugador: Player)
	if not store then
		jugador:SetAttribute("ProgresoCargado", false)
		return
	end
	local ok, datos = conReintentos(function()
		return (store :: DataStore):GetAsync(claveJugador(jugador))
	end)
	jugador:SetAttribute("ProgresoCargado", ok and type(datos) == "table")
end

local function guardarJugador(jugador: Player)
	if not store then
		return
	end
	conReintentos(function()
		return (store :: DataStore):SetAsync(claveJugador(jugador), {
			version = 1,
			lugar = jugador:GetAttribute("Lugar") or "Arrakeen",
		}, { jugador.UserId })
	end)
end

Players.PlayerAdded:Connect(cargarJugador)
for _, jugador in Players:GetPlayers() do
	task.spawn(cargarJugador, jugador)
end

Players.PlayerRemoving:Connect(guardarJugador)
game:BindToClose(function()
	for _, jugador in Players:GetPlayers() do
		guardarJugador(jugador)
	end
end)

require(script.AgarreServidor).start(remotes)
require(script.ArrakisWorld).build()

Players.CharacterAutoLoads = true
print("[Dune] Sala de pruebas lista.")
