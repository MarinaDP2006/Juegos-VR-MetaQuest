-- Agarre fisico con gatillo. StarterPlayerScripts
local UserInputService = game:GetService("UserInputService")
local VRService = game:GetService("VRService")
-- Marca objetos agarrables con atributo Agarrable=true y una Attachment "Agarre"
-- TODO Studio: conectar a tus manos/mallas definitivas de la tienda de creadores
local agarrado = nil
UserInputService.InputBegan:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.ButtonR2 then
        -- raycast desde mano derecha en la version final
    end
end)
