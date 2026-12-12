-- Manos VR + comodidad. StarterPlayerScripts
local VRService = game:GetService("VRService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local function makeHand(name, color)
    local p = Instance.new("Part")
    p.Name = name; p.Size = Vector3.new(0.22,0.08,0.34)
    p.Material = Enum.Material.SmoothPlastic; p.Color = color
    p.CanCollide = false; p.Anchored = true; p.Parent = workspace
    return p
end
local left = makeHand("ManoIzquierda", Color3.fromRGB(210,210,215))
local right = makeHand("ManoDerecha", Color3.fromRGB(210,210,215))
RunService.RenderStepped:Connect(function()
    if not VRService.VREnabled then return end
    local cam = workspace.CurrentCamera
    left.CFrame = cam.CFrame * VRService:GetUserCFrame(Enum.UserCFrame.LeftHand)
    right.CFrame = cam.CFrame * VRService:GetUserCFrame(Enum.UserCFrame.RightHand)
end)
