-- Dune: rutinas vivas de los NPC de ArrakisPopulation (deambulan cerca de su puesto).
local Workspace = game:GetService("Workspace")
local folder = Workspace:WaitForChild("ArrakisPopulation", 30)
if not folder then return end
local npcFolder = folder:WaitForChild("NPC", 10)
if not npcFolder then return end
for _, model in ipairs(npcFolder:GetChildren()) do
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	local homeX, homeZ = model:GetAttribute("HomeX"), model:GetAttribute("HomeZ")
	if humanoid and homeX and homeZ then
		task.spawn(function()
			local rng = Random.new()
			while model.Parent and humanoid.Health > 0 do
				task.wait(rng:NextNumber(4, 10))
				local tx = homeX + rng:NextNumber(-22, 22)
				local tz = homeZ + rng:NextNumber(-22, 22)
				local hit = Workspace:Raycast(Vector3.new(tx, 220, tz), Vector3.new(0, -440, 0))
				if hit then humanoid:MoveTo(hit.Position + Vector3.new(0, 3, 0)) end
			end
		end)
	end
end
