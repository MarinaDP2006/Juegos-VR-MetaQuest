-- Tienda de Dune Experience VR (solo cosmeticos y comodidad 10-100 Robux + progreso gratuito + VIP manual por Nina).
-- Regla estricta: nada de pagar para ganar misiones principales ni vender VIP automaticamente.
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Dune")
local PreciosRobux = require(Shared:WaitForChild("PreciosRobux"))
local VIP = require(script.Parent:WaitForChild("VIP"))

local TiendaServidor = {}

local compraPendiente: { [number]: string } = {} -- [userId] = itemId

local function limpiarEfectoRanura(personaje: Model, ranura: string)
	local nombre = "DuneCosmetico_" .. ranura
	for _, desc in personaje:GetDescendants() do
		if desc.Name == nombre then
			desc:Destroy()
		end
	end
end

local function aplicarCosmeticoEnPersonaje(personaje: Model, item: any)
	local torso = personaje:FindFirstChild("UpperTorso") or personaje:FindFirstChild("Torso") or personaje:FindFirstChild("HumanoidRootPart")
	local raiz = personaje:FindFirstChild("HumanoidRootPart")
	if not (torso and torso:IsA("BasePart")) then
		return
	end

	local ranura = item.tipoEfecto
	limpiarEfectoRanura(personaje, ranura)

	if ranura == "linterna" then
		local luz = Instance.new("PointLight")
		luz.Name = "DuneCosmetico_linterna"
		luz.Color = item.color
		luz.Brightness = 1.8
		luz.Range = 36
		luz.Parent = torso
	elseif ranura == "capa" then
		local capa = Instance.new("Part")
		capa.Name = "DuneCosmetico_capa"
		capa.Size = Vector3.new(1.8, 2.9, 0.14)
		capa.Color = item.color
		capa.Material = Enum.Material.Fabric
		capa.CanCollide = false
		capa.CanQuery = false
		capa.CanTouch = false
		capa.Massless = true
		capa.CastShadow = true
		capa.CFrame = torso.CFrame * CFrame.new(0, -0.55, 0.65) * CFrame.Angles(math.rad(7), 0, 0)
		capa.Parent = personaje
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = torso
		weld.Part1 = capa
		weld.Parent = capa
	elseif ranura == "aura" and raiz and raiz:IsA("BasePart") then
		local particulas = Instance.new("ParticleEmitter")
		particulas.Name = "DuneCosmetico_aura"
		particulas.Color = ColorSequence.new(item.color)
		particulas.LightEmission = 0.75
		particulas.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(1, 0) })
		particulas.Lifetime = NumberRange.new(0.8, 1.5)
		particulas.Rate = 10
		particulas.Speed = NumberRange.new(0.6, 1.6)
		particulas.SpreadAngle = Vector2.new(360, 360)
		particulas.Parent = raiz
	end
end

local function reaplicarCosmeticosJugador(jugador: Player, guardado: any)
	local personaje = jugador.Character
	if not personaje then
		return
	end
	local estado = guardado.obtenerEstado(jugador)
	for _, itemId in estado.cosmeticosEquipados do
		local item = PreciosRobux.PorId[itemId]
		if item then
			aplicarCosmeticoEnPersonaje(personaje, item)
		end
	end
end

local function poseeItem(jugador: Player, estado: any, item: any): boolean
	if item.soloVIP then
		return VIP.esVIP(jugador.UserId)
	end
	if estado.cosmeticosDesbloqueados[item.id] then
		return true
	end
	if estado.cosmeticosDesbloqueados["pack_leyenda_arrakis"] and item.categoria == "Robux" then
		return true
	end
	return false
end

function TiendaServidor.start(remotes: Folder, guardado: any)
	local accionTienda = remotes:WaitForChild("AccionTienda") :: RemoteEvent
	local notificacion = remotes:WaitForChild("NotificacionDune") :: RemoteEvent

	local function conectarPersonaje(jugador: Player)
		jugador.CharacterAdded:Connect(function()
			task.defer(function()
				reaplicarCosmeticosJugador(jugador, guardado)
			end)
		end)
		if jugador.Character then
			reaplicarCosmeticosJugador(jugador, guardado)
		end
	end

	Players.PlayerAdded:Connect(conectarPersonaje)
	for _, j in Players:GetPlayers() do
		conectarPersonaje(j)
	end

	accionTienda.OnServerEvent:Connect(function(jugador, payload)
		if type(payload) ~= "table" or type(payload.itemId) ~= "string" then
			return
		end
		local item = PreciosRobux.PorId[payload.itemId]
		if not item then
			return
		end
		local estado = guardado.obtenerEstado(jugador)

		if payload.accion == "equipar" then
			if not poseeItem(jugador, estado, item) then
				notificacion:FireClient(jugador, {
					tipo = "tienda",
					titulo = "Tienda de Arrakis",
					texto = if item.soloVIP
						then "Este cosmetico es exclusivo VIP (requiere aprobacion manual de Nina)."
						else "Aun no tienes desbloqueado este cosmetico.",
				})
				return
			end
			if item.tipoEfecto == "pack" then
				notificacion:FireClient(jugador, {
					tipo = "tienda",
					titulo = item.nombre,
					texto = "Pack activo: ya puedes equipar todos los cosmeticos de Robux individualmente.",
				})
				return
			end
			local ranura = item.tipoEfecto
			if estado.cosmeticosEquipados[ranura] == item.id then
				estado.cosmeticosEquipados[ranura] = nil
				if jugador.Character then
					limpiarEfectoRanura(jugador.Character, ranura)
				end
			else
				estado.cosmeticosEquipados[ranura] = item.id
				if jugador.Character then
					aplicarCosmeticoEnPersonaje(jugador.Character, item)
				end
			end
			guardado.notificarCliente(jugador)
			return
		end

		if payload.accion == "comprar" then
			if item.soloVIP then
				notificacion:FireClient(jugador, {
					tipo = "tienda",
					titulo = "VIP solo con Nina",
					texto = "VIP no se vende automaticamente. Contacta con Nina para que apruebe tu UserId.",
				})
				return
			end
			if poseeItem(jugador, estado, item) then
				notificacion:FireClient(jugador, {
					tipo = "tienda",
					titulo = "Tienda de Arrakis",
					texto = "Ya tienes este cosmetico. Pulsa Equipar para usarlo.",
				})
				return
			end
			if item.precio == 0 then
				notificacion:FireClient(jugador, {
					tipo = "tienda",
					titulo = "Desbloqueo por progreso",
					texto = "Este objeto es gratis jugando la campana de Arrakis (sin Robux).",
				})
				return
			end

			local nivel = item.nivelPrecio and PreciosRobux[item.nivelPrecio]
			local productId = nivel and nivel.ProductId or 0
			if productId <= 0 then
				notificacion:FireClient(jugador, {
					tipo = "tienda",
					titulo = "Producto de " .. tostring(item.precio) .. " Robux",
					texto = "Pendiente de enlazar su ProductId en Roblox Creator Dashboard (PreciosRobux.luau).",
				})
				return
			end

			compraPendiente[jugador.UserId] = item.id
			MarketplaceService:PromptProductPurchase(jugador, productId)
		end
	end)

	MarketplaceService.ProcessReceipt = function(receiptInfo)
		local jugador = Players:GetPlayerByUserId(receiptInfo.PlayerId)
		if not jugador then
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end
		local estado = guardado.obtenerEstado(jugador)
		local itemId = compraPendiente[receiptInfo.PlayerId]
		compraPendiente[receiptInfo.PlayerId] = nil

		if itemId and PreciosRobux.PorId[itemId] then
			estado.cosmeticosDesbloqueados[itemId] = true
			if itemId == "pack_leyenda_arrakis" then
				for _, it in PreciosRobux.Catalogo do
					if it.categoria == "Robux" then
						estado.cosmeticosDesbloqueados[it.id] = true
					end
				end
			end
			guardado.notificarCliente(jugador)
			task.spawn(guardado.guardar, jugador)
			notificacion:FireClient(jugador, {
				tipo = "tienda",
				titulo = "Compra completada",
				texto = "Has desbloqueado: " .. PreciosRobux.PorId[itemId].nombre .. ".",
			})
		end
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end

	Players.PlayerRemoving:Connect(function(jugador)
		compraPendiente[jugador.UserId] = nil
	end)
end

return TiendaServidor
