-- VIP solo aprobados manualmente por Nina (ServerScriptService).
-- Nunca se vende automaticamente en el juego: para dar VIP, Nina anade el UserId aqui.
local VIP = {}

VIP.Lista = {
	[3271383097] = true,
}

function VIP.esVIP(userId: number): boolean
	return VIP.Lista[userId] == true
end

return VIP
