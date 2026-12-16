-- Dune: luz atmosférica de Arrakis
-- Instalar como Script en ServerScriptService.
local Lighting = game:GetService("Lighting")
Lighting.ClockTime = 18.1
Lighting.Brightness = 3.1
Lighting.ExposureCompensation = 0.25
Lighting.GlobalShadows = true
Lighting.ShadowSoftness = 0.25
Lighting.Ambient = Color3.fromRGB(129, 111, 85)
Lighting.OutdoorAmbient = Color3.fromRGB(168, 142, 107)
Lighting.EnvironmentDiffuseScale = 0.8
Lighting.EnvironmentSpecularScale = 0.55

local atmosphere = Lighting:FindFirstChild("ArrakisDust") or Instance.new("Atmosphere")
atmosphere.Name = "ArrakisDust"
atmosphere.Density = 0.12
atmosphere.Offset = 0.1
atmosphere.Haze = 0.75
atmosphere.Glare = 0.12
atmosphere.Color = Color3.fromRGB(227, 195, 152)
atmosphere.Decay = Color3.fromRGB(119, 96, 72)
atmosphere.Parent = Lighting

local grade = Lighting:FindFirstChild("ArrakisGrade") or Instance.new("ColorCorrectionEffect")
grade.Name = "ArrakisGrade"
grade.Brightness = 0.01
grade.Contrast = 0.05
grade.Saturation = -0.08
grade.TintColor = Color3.fromRGB(255, 239, 215)
grade.Parent = Lighting

local rays = Lighting:FindFirstChild("ArrakisSunRays") or Instance.new("SunRaysEffect")
rays.Name = "ArrakisSunRays"
rays.Intensity = 0.035
rays.Spread = 0.72
rays.Parent = Lighting




-- Ciclo de Arrakis: un dia completo del juego dura 36 minutos reales.
local ARRAKIS_DAY_LENGTH = 36 * 60
local stepSeconds = 5
task.spawn(function()
 while script.Parent do
  task.wait(stepSeconds)
  Lighting.ClockTime = (Lighting.ClockTime + (24 * stepSeconds / ARRAKIS_DAY_LENGTH)) % 24
  local h = Lighting.ClockTime
  local daylight = math.clamp(math.sin((h - 6) / 12 * math.pi), 0, 1)
  Lighting.Brightness = 0.55 + daylight * 2.55
  Lighting.ExposureCompensation = -0.35 + daylight * 0.6
  Lighting.Ambient = Color3.fromRGB(38 + daylight * 91, 42 + daylight * 69, 58 + daylight * 27)
  Lighting.OutdoorAmbient = Color3.fromRGB(45 + daylight * 123, 52 + daylight * 90, 72 + daylight * 35)
 end
end)