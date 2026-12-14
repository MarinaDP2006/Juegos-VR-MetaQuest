-- Temblor del suelo cuando Shai-Hulud se acerca.
-- En PC mueve un poco la camara (CameraOffset). En VR NO se toca la camara (marea):
-- solo vibran los mandos, y muy suave.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local VRService = game:GetService("VRService")

local TemblorGusano = {}

local DISTANCIA_MAX = 150

function TemblorGusano.start(manos: any)
	local jugador = Players.LocalPlayer
	local temblando = false
	local acumuladoVR = 0

	RunService.RenderStepped:Connect(function(dt)
		local personaje = jugador.Character
		local hum = personaje and personaje:FindFirstChildOfClass("Humanoid")
		local raiz = personaje and personaje:FindFirstChild("HumanoidRootPart") :: BasePart?
		local gusano = workspace:FindFirstChild("ShaiHuludColosal")
		local boca = gusano and gusano:FindFirstChild("Segmento_1") :: BasePart?

		local fuerza = 0
		if hum and raiz and boca then
			local d = (boca.Position - raiz.Position).Magnitude
			fuerza = math.clamp(1 - d / DISTANCIA_MAX, 0, 1)
			fuerza *= fuerza
		end

		local enVR = VRService.VREnabled or (manos and manos.modoVR == true)
		if enVR then
			if temblando and hum then
				hum.CameraOffset = Vector3.zero
				temblando = false
			end
			acumuladoVR += dt
			if fuerza > 0.15 and acumuladoVR > 0.5 and manos and manos.vibrar then
				acumuladoVR = 0
				manos.vibrar("Left", 0.25 * fuerza, 0.12)
				manos.vibrar("Right", 0.25 * fuerza, 0.12)
			end
			return
		end

		if hum then
			if fuerza > 0.01 then
				local t = os.clock() * 18
				local a = 0.32 * fuerza
				hum.CameraOffset = Vector3.new(math.noise(t, 0.3) * a, math.noise(0.7, t) * a, 0)
				temblando = true
			elseif temblando then
				hum.CameraOffset = Vector3.zero
				temblando = false
			end
		end
	end)
end

return TemblorGusano
