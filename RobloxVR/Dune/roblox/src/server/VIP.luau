-- VIP solo aprobados manualmente por Nina (ServerScriptService).
-- Nunca se vende automaticamente en el juego: para dar VIP, Nina anade el UserId aqui.
local VIP = {}

VIP.Lista = {
	-- [123456789] = true, -- UserId de ejemplo aprobado por Nina
}

function VIP.esVIP(userId: number): boolean
	return VIP.Lista[userId] == true
end

return VIP
