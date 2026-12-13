-- Conducir taxis: acelerar/frenar y girar con el joystick izquierdo (Quest)
-- o WASD (escritorio). Salir: saltar (A en Quest, espacio en teclado).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CollectionService = game:GetService("CollectionService")

local Driving = {}

local MAX_SPEED, REVERSE_SPEED, TURN_RATE = 60, 18, 1.6

function Driving.start(rumble: (string, number, number) -> ())
	local player = Players.LocalPlayer
	local speed = 0
	local lastSeat: VehicleSeat? = nil

	RunService.Heartbeat:Connect(function(dt)
		local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		local seat = hum and hum.SeatPart
		if not (seat and seat:IsA("VehicleSeat") and seat.Parent and CollectionService:HasTag(seat.Parent, "DrivableCar")) then
			if lastSeat then
				speed = 0
				lastSeat = nil
			end
			return
		end
		if seat ~= lastSeat then
			lastSeat = seat
			rumble("Left", 0.3, 0.15)
			rumble("Right", 0.3, 0.15)
		end
		local body = (seat.Parent :: Model).PrimaryPart :: BasePart
		local lv = body:FindFirstChildOfClass("LinearVelocity")
		local av = body:FindFirstChildOfClass("AngularVelocity")
		if not (lv and av) then
			return
		end
		local throttle, steer = seat.ThrottleFloat, seat.SteerFloat
		-- En VR leemos también el joystick izquierdo directamente
		for _, input in UserInputService:GetGamepadState(Enum.UserInputType.Gamepad1) do
			if input.KeyCode == Enum.KeyCode.Thumbstick1 and input.Position.Magnitude > 0.15 then
				throttle, steer = input.Position.Y, input.Position.X
			end
		end
		local target = if throttle >= 0 then throttle * MAX_SPEED else throttle * REVERSE_SPEED
		local rate = if math.abs(target) < math.abs(speed) then 40 else 18 -- frena más rápido de lo que acelera
		speed += math.clamp(target - speed, -rate * dt, rate * dt)
		lv.PlaneVelocity = Vector2.new(0, -speed)
		local grip = math.clamp(math.abs(speed) / 15, 0, 1) -- parado no gira
		av.AngularVelocity = Vector3.new(0, -steer * TURN_RATE * grip * math.sign(speed + 0.001), 0)
	end)
end

return Driving
