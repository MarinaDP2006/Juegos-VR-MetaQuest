-- Viajes entre zonas atravesando portales (TVA <-> Nueva York). Lo decide el
-- servidor mirando la posición real del personaje: el cliente no puede pedir
-- que lo teletransporten a donde quiera.
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")

local Travel = {}

local destinations: { [string]: CFrame } = {}
local lastTravel: { [Player]: number } = {}

-- Aro naranja de la TVA de pie en `at` (apoyado en el suelo). Al cruzarlo se
-- viaja al destino `to` (clave de la tabla que recibe Travel.start).
function Travel.portal(parent: Instance, at: CFrame, to: string, radius: number?): Model
	local r = radius or 5
	local m = Instance.new("Model")
	m.Name = "Portal_" .. to
	local center = at * CFrame.new(0, r + 0.5, 0)
	local segments = 24
	for i = 1, segments do
		local a = (i / segments) * math.pi * 2
		local seg = Instance.new("Part")
		seg.Name = "Aro"
		seg.Anchored = true
		seg.CanCollide = false
		seg.CastShadow = false
		seg.Size = Vector3.new(0.6, 0.6, 2 * math.pi * r / segments + 0.1)
		seg.CFrame = center * CFrame.Angles(0, 0, a) * CFrame.new(r, 0, 0) * CFrame.Angles(math.rad(90), 0, 0)
		seg.Color = Color3.fromRGB(255, 140, 40)
		seg.Material = Enum.Material.Neon
		seg.Parent = m
	end
	local core = Instance.new("Part")
	core.Name = "Nucleo"
	core.Shape = Enum.PartType.Cylinder
	core.Anchored = true
	core.CanCollide = false
	core.CastShadow = false
	core.Size = Vector3.new(0.2, r * 2 - 0.6, r * 2 - 0.6)
	core.CFrame = center * CFrame.Angles(0, math.rad(90), 0)
	core.Color = Color3.fromRGB(255, 170, 80)
	core.Material = Enum.Material.ForceField
	core:SetAttribute("PortalTo", to)
	core.Parent = m
	CollectionService:AddTag(core, "Portal")
	m.Parent = parent
	return m
end

-- ¿Hay ya algún portal hacia `to`? (por si Nina lo colocó a mano en Studio)
function Travel.hayPortal(to: string): boolean
	for _, p in CollectionService:GetTagged("Portal") do
		if p:GetAttribute("PortalTo") == to then
			return true
		end
	end
	return false
end

function Travel.start(dest: { [string]: CFrame })
	destinations = dest
	task.spawn(function()
		while true do
			task.wait(0.15)
			local portals = CollectionService:GetTagged("Portal")
			for _, player in Players:GetPlayers() do
				local char = player.Character
				local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				if root and hum and hum.Health > 0 and (lastTravel[player] or 0) < os.clock() - 3 then
					for _, portal in portals do
						-- Núcleo cilíndrico: eje X local = grosor, Y/Z = disco
						local p = portal.CFrame:PointToObjectSpace(root.Position)
						local radius = portal.Size.Y / 2 + 2
						if math.abs(p.X) < 2.5 and Vector2.new(p.Y, p.Z).Magnitude < radius then
							local target = destinations[portal:GetAttribute("PortalTo") or ""]
							if target then
								lastTravel[player] = os.clock()
								if hum.SeatPart then
									hum.Sit = false
									task.wait()
								end
								char:PivotTo(target)
								break
							end
						end
					end
				end
			end
		end
	end)
	Players.PlayerRemoving:Connect(function(p)
		lastTravel[p] = nil
	end)
end

return Travel
