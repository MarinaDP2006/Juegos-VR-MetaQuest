-- Cambia cielo, niebla, nubes y color de la imagen al pasar de una zona a otra
-- (TVA, Nueva York, Wakanda...). Todo en local: no gasta red y cada jugador ve
-- el ambiente de donde está. Los valores están en shared/Ambientes.luau.
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Ambientes = require(ReplicatedStorage:WaitForChild("Marvel"):WaitForChild("Ambientes"))

local Ambiente = {}

local FADE = TweenInfo.new(1.2, Enum.EasingStyle.Sine)

local function ensure(parent: Instance, class: string, name: string): any
	local found = parent:FindFirstChild(name)
	if found and found.ClassName == class then
		return found
	end
	local obj = Instance.new(class)
	obj.Name = name
	obj.Parent = parent
	return obj
end

local function apply(zona, instant: boolean)
	-- La hora no se interpola (daría la vuelta al reloj): se cambia de golpe
	-- mientras el resto se funde.
	local tweenable = {}
	for k, v in zona.luz do
		if k == "ClockTime" or k == "GeographicLatitude" then
			(Lighting :: any)[k] = v
		else
			tweenable[k] = v
		end
	end
	local atm = Lighting:FindFirstChildOfClass("Atmosphere") or ensure(Lighting, "Atmosphere", "Atmosphere")
	local cc = ensure(Lighting, "ColorCorrectionEffect", "AmbienteZona")
	local clouds = ensure(workspace.Terrain, "Clouds", "Nubes")
	clouds.Enabled = zona.nubes > 0
	local cloudProps = { Cover = zona.nubes, Density = 0.7 }
	if zona.colorNubes then
		cloudProps.Color = zona.colorNubes
	end
	for obj, props in { [Lighting] = tweenable, [atm] = zona.atmosfera, [cc] = zona.tinte, [clouds] = cloudProps } do
		if instant then
			for k, v in props do
				(obj :: any)[k] = v
			end
		else
			TweenService:Create(obj, FADE, props):Play()
		end
	end
end

function Ambiente.start()
	local current = nil
	task.spawn(function()
		while true do
			local char = Players.LocalPlayer.Character
			local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
			if root then
				local zona = Ambientes.zonaEn(root.Position)
				if zona and zona ~= current then
					apply(zona, current == nil)
					current = zona
				end
			end
			task.wait(0.5)
		end
	end)
end

return Ambiente
