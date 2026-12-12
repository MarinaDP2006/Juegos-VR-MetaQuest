-- Servidor: guardado + NPC + misiones. ServerScriptService
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local store = DataStoreService:GetDataStore("ProgresoVR_v1")
Players.PlayerAdded:Connect(function(player)
    local ok, data = pcall(function() return store:GetAsync("u_"..player.UserId) end)
    player:SetAttribute("ProgresoCargado", ok and data ~= nil)
end)
Players.PlayerRemoving:Connect(function(player)
    -- Guardar aqui mision actual, lugar y elecciones del jugador
end)
