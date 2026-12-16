-- Shai-Hulud: emerge, recorre el Erg y se sumerge. Monta Fremen en WormSeat.
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local root = Workspace:WaitForChild("ArrakisComplete", 30)
if not root then return end
local worm = root:WaitForChild("SHAI_HULUD", 10)
if not worm then return end
local parts = {}
for _, p in ipairs(worm:GetDescendants()) do
	if p:IsA("BasePart") then table.insert(parts, {part = p, offset = p.CFrame - Vector3.new(650, -70, 120)}) end
end
local t = 0
RunService.Heartbeat:Connect(function(dt)
	t += dt
	local cycle = (t % 90) / 90
	local emerge = math.sin(cycle * math.pi * 2) * 0.5 + 0.5
	local headX = 650 + math.sin(t * 0.05) * 180
	local headZ = 120 + math.cos(t * 0.037) * 260
	local headY = -78 + emerge * 92
	for i, item in ipairs(parts) do
		local wave = math.sin(t * 1.6 - i * 0.45) * 7 * emerge
		item.part.CFrame = CFrame.new(headX, headY + wave, headZ) * item.offset
	end
end)
