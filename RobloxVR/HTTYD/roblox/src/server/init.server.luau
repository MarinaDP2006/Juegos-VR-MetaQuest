-- Arranque del servidor de HTTYD Experience (ServerScriptService/HTTYDServer).
-- Aquí se crean los RemoteEvents, en un solo sitio, antes de que nadie los use.
-- Este archivo lo mantiene Claude; el cliente (src/client) es de Copilot.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("HTTYD")
local Config = require(Shared:WaitForChild("Config"))

local remotes = Instance.new("Folder")
remotes.Name = "Remotes"
for _, name in { "ElegirGenero", "RequestGrab", "Release" } do
	local ev = Instance.new("RemoteEvent")
	ev.Name = name
	ev.Parent = remotes
end
remotes.Parent = Shared

require(script.GenderServer).start(remotes)
require(script.GrabServer).start(remotes)

-- Jarra de prueba junto al punto de aparición (tareas 3 y 7). Se quita cuando haya objetos de Berk.
-- Si el lugar ya tiene una "JarraPrueba" puesta a mano, se respeta.
if not workspace:FindFirstChild("JarraPrueba") then
	local spawn = workspace:FindFirstChildWhichIsA("SpawnLocation", true)
	local base = if spawn then spawn.Position else Vector3.new(0, 0, 0)
	local jarra = Instance.new("Part")
	jarra.Name = "JarraPrueba"
	jarra.Shape = Enum.PartType.Cylinder
	jarra.Size = Vector3.new(0.9, 0.6, 0.6) -- en un cilindro, X es la altura
	jarra.Material = Enum.Material.Wood
	jarra.Color = Color3.fromRGB(120, 82, 50)
	jarra.CFrame = CFrame.new(base + Vector3.new(4, 3, 0)) * CFrame.Angles(0, 0, math.rad(90))
	jarra.Anchored = false
	CollectionService:AddTag(jarra, Config.GrabTag)
	jarra.Parent = workspace
end

print("[HTTYD] Servidor listo")
