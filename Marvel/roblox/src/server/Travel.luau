-- Viajes entre zonas atravesando portales (TVA <-> Nueva York). Lo decide el
-- servidor mirando la posición real del personaje: el cliente no puede pedir
-- que lo teletransporten a donde quiera.
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")

local Travel = {}

local destinations: { [string]: CFrame } = {}
local lastTravel: { [Player]: number } = {}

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
