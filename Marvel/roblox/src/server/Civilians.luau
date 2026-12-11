-- Civiles de Nueva York que pasean por las aceras alrededor de las manzanas.
-- Sin IA generativa: rutas fijas. Cuentan para el límite de < 30 NPC del juego.
local Players = game:GetService("Players")

local Civilians = {}

local WALK_ANIM = "rbxassetid://507777826" -- animación de andar R15 por defecto de Roblox
local SKIN = {
	Color3.fromRGB(255, 220, 190), Color3.fromRGB(234, 184, 146), Color3.fromRGB(198, 140, 100),
	Color3.fromRGB(150, 98, 66), Color3.fromRGB(105, 70, 50), Color3.fromRGB(70, 48, 36),
}
local CLOTHES = {
	Color3.fromRGB(40, 44, 60), Color3.fromRGB(90, 30, 34), Color3.fromRGB(60, 70, 50),
	Color3.fromRGB(150, 140, 120), Color3.fromRGB(30, 30, 30), Color3.fromRGB(70, 90, 120),
}

local function makeCivilian(rng: Random, parent: Instance): Model?
	local desc = Instance.new("HumanoidDescription")
	local skin = SKIN[rng:NextInteger(1, #SKIN)]
	local top = CLOTHES[rng:NextInteger(1, #CLOTHES)]
	local legs = CLOTHES[rng:NextInteger(1, #CLOTHES)]
	desc.HeadColor = skin
	desc.LeftArmColor = top
	desc.RightArmColor = top
	desc.TorsoColor = top
	desc.LeftLegColor = legs
	desc.RightLegColor = legs
	desc.HeightScale = rng:NextNumber(0.95, 1.08)
	desc.BodyTypeScale = 0.3
	desc.ProportionScale = 1
	local ok, npc = pcall(function()
		return Players:CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R15)
	end)
	if not ok then
		warn("[Marvel] No se pudo crear un civil:", npc)
		return nil
	end
	npc.Name = "Civil"
	npc.Parent = parent
	return npc
end

Civilians.make = makeCivilian

-- NPC quietos (analistas de la TVA): de pie mirando a un punto.
function Civilians.standing(parent: Instance, spots: { CFrame })
	local rng = Random.new(31)
	for _, cf in spots do
		local npc = makeCivilian(rng, parent)
		if npc then
			npc.Name = "Analista"
			npc:PivotTo(cf * CFrame.new(0, 3, 0))
		end
	end
end

function Civilians.start(NY: any, count: number)
	local folder = Instance.new("Folder")
	folder.Name = "Civiles"
	folder.Parent = workspace:WaitForChild("NuevaYork")
	local rng = Random.new(5)
	local O = NY.ORIGIN
	local rc = NY.roadCenters
	for i = 1, count do
		local npc = makeCivilian(rng, folder)
		if npc then
			-- Rodea una manzana por la acera (anillo a 3,5 studs del bordillo)
			local bx, bz = rng:NextInteger(1, #rc - 1), rng:NextInteger(1, #rc - 1)
			local x0, x1 = rc[bx] + 12 + 3.5, rc[bx + 1] - 12 - 3.5
			local z0, z1 = rc[bz] + 12 + 3.5, rc[bz + 1] - 12 - 3.5
			local corners = { Vector3.new(x0, 1, z0), Vector3.new(x1, 1, z0), Vector3.new(x1, 1, z1), Vector3.new(x0, 1, z1) }
			if rng:NextNumber() < 0.5 then
				corners = { corners[4], corners[3], corners[2], corners[1] }
			end
			local startIdx = rng:NextInteger(1, 4)
			npc:PivotTo(CFrame.new(O + corners[startIdx] + Vector3.new(0, 3, 0)))
			local hum = npc:FindFirstChildOfClass("Humanoid") :: Humanoid
			hum.WalkSpeed = rng:NextNumber(5, 8)
			hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
			local animator = hum:FindFirstChildOfClass("Animator") or Instance.new("Animator", hum)
			local anim = Instance.new("Animation")
			anim.AnimationId = WALK_ANIM
			local track = (animator :: Animator):LoadAnimation(anim)
			track.Looped = true
			task.spawn(function()
				local idx = startIdx
				while npc.Parent and hum.Health > 0 do
					idx = idx % 4 + 1
					track:Play(0.2, 1, hum.WalkSpeed / 12)
					hum:MoveTo(O + corners[idx])
					hum.MoveToFinished:Wait()
					if rng:NextNumber() < 0.25 then
						track:Stop(0.3)
						task.wait(rng:NextNumber(1, 4)) -- se para a mirar un escaparate
					end
				end
			end)
		end
	end
end

return Civilians
