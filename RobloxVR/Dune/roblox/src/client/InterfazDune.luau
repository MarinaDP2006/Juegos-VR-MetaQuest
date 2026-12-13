-- Interfaz ligera de Dune: lugar actual, faccion, campana, dialogos NPC, alerta de gusano y guardado.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRService = game:GetService("VRService")

local Shared = ReplicatedStorage:WaitForChild("Dune")
local Config = require(Shared:WaitForChild("Config"))
local Remotes = Shared:WaitForChild("Remotes")

local InterfazDune = {}

local function redondear(inst: Instance, radio: number)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radio)
	corner.Parent = inst
end

function InterfazDune.start(manos: any, alCambiarModoVR: ((boolean) -> ())?)
	local jugador = Players.LocalPlayer
	local playerGui = jugador:WaitForChild("PlayerGui")

	local existente = playerGui:FindFirstChild("InterfazDune")
	if existente then
		existente:Destroy()
	end

	local gui = Instance.new("ScreenGui")
	gui.Name = "InterfazDune"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 5
	gui.Parent = playerGui

	-- Panel superior izquierdo: lugar, mision actual, faccion y guardado
	local panel = Instance.new("Frame")
	panel.Name = "PanelEstado"
	panel.Position = UDim2.fromOffset(14, 14)
	panel.Size = VRService.VREnabled and UDim2.fromOffset(300, 148) or UDim2.fromOffset(340, 186)
	panel.BackgroundColor3 = Color3.fromRGB(26, 22, 18)
	panel.BackgroundTransparency = 0.22
	panel.BorderSizePixel = 0
	panel.Parent = gui
	redondear(panel, 8)

	local tituloLugar = Instance.new("TextLabel")
	tituloLugar.Name = "LugarActual"
	tituloLugar.Position = UDim2.fromOffset(12, 8)
	tituloLugar.Size = UDim2.new(1, -24, 0, 24)
	tituloLugar.BackgroundTransparency = 1
	tituloLugar.TextXAlignment = Enum.TextXAlignment.Left
	tituloLugar.Font = Enum.Font.GothamBold
	tituloLugar.TextSize = 17
	tituloLugar.TextColor3 = Color3.fromRGB(238, 206, 152)
	tituloLugar.Text = "Arrakeen"
	tituloLugar.Parent = panel

	local textoMision = Instance.new("TextLabel")
	textoMision.Name = "MisionActual"
	textoMision.Position = UDim2.fromOffset(12, 34)
	textoMision.Size = UDim2.new(1, -24, 0, 62)
	textoMision.BackgroundTransparency = 1
	textoMision.TextXAlignment = Enum.TextXAlignment.Left
	textoMision.TextYAlignment = Enum.TextYAlignment.Top
	textoMision.TextWrapped = true
	textoMision.Font = Enum.Font.Gotham
	textoMision.TextSize = 13
	textoMision.TextColor3 = Color3.fromRGB(236, 230, 218)
	textoMision.Text = "Cargando campana de Arrakis..."
	textoMision.Parent = panel

	-- Botones de faccion (Fremen / Atreides / Harkonnen)
	local filaFacciones = Instance.new("Frame")
	filaFacciones.Name = "Facciones"
	filaFacciones.Position = UDim2.fromOffset(12, 102)
	filaFacciones.Size = UDim2.new(1, -24, 0, 28)
	filaFacciones.BackgroundTransparency = 1
	filaFacciones.Parent = panel

	local layoutFacciones = Instance.new("UIListLayout")
	layoutFacciones.FillDirection = Enum.FillDirection.Horizontal
	layoutFacciones.Padding = UDim.new(0, 6)
	layoutFacciones.Parent = filaFacciones

	local elegirFaccionRemote = Remotes:WaitForChild("ElegirFaccion") :: RemoteEvent
	local guardarPartidaRemote = Remotes:WaitForChild("GuardarPartida") :: RemoteEvent
	local botonesFaccion: { [string]: TextButton } = {}

	for _, faccion in Config.Facciones do
		local boton = Instance.new("TextButton")
		boton.Name = "Btn" .. faccion.id
		boton.Size = UDim2.new(0.32, 0, 1, 0)
		boton.BackgroundColor3 = Color3.fromRGB(48, 42, 36)
		boton.TextColor3 = Color3.fromRGB(240, 232, 214)
		boton.Font = Enum.Font.GothamSemibold
		boton.TextSize = 12
		boton.Text = faccion.id
		boton.Parent = filaFacciones
		redondear(boton, 6)
		boton.MouseButton1Click:Connect(function()
			elegirFaccionRemote:FireServer(faccion.id)
		end)
		botonesFaccion[faccion.id] = boton
	end

	-- Boton de guardado manual (solo escritorio; en VR sigue funcionando con G o autoguardado)
	if not VRService.VREnabled then
		local botonGuardar = Instance.new("TextButton")
		botonGuardar.Name = "GuardarPartida"
		botonGuardar.Position = UDim2.fromOffset(12, 140)
		botonGuardar.Size = UDim2.new(1, -24, 0, 32)
		botonGuardar.BackgroundColor3 = Color3.fromRGB(134, 83, 49)
		botonGuardar.TextColor3 = Color3.fromRGB(255, 246, 230)
		botonGuardar.Font = Enum.Font.GothamBold
		botonGuardar.TextSize = 13
		botonGuardar.Text = "Guardar progreso (G)"
		botonGuardar.Parent = panel
		redondear(botonGuardar, 6)
		botonGuardar.MouseButton1Click:Connect(function()
			guardarPartidaRemote:FireServer()
		end)
	end

	-- Barra superior central de ritmo/alerta de gusano en arena abierta
	local barraGusano = Instance.new("Frame")
	barraGusano.Name = "AlertaGusano"
	barraGusano.AnchorPoint = Vector2.new(0.5, 0)
	barraGusano.Position = UDim2.new(0.5, 0, 0, 14)
	barraGusano.Size = UDim2.fromOffset(260, 34)
	barraGusano.BackgroundColor3 = Color3.fromRGB(32, 24, 18)
	barraGusano.BackgroundTransparency = 0.2
	barraGusano.Visible = false
	barraGusano.Parent = gui
	redondear(barraGusano, 8)

	local rellenoGusano = Instance.new("Frame")
	rellenoGusano.Name = "Relleno"
	rellenoGusano.Size = UDim2.fromScale(0, 1)
	rellenoGusano.BackgroundColor3 = Color3.fromRGB(220, 140, 48)
	rellenoGusano.BorderSizePixel = 0
	rellenoGusano.Parent = barraGusano
	redondear(rellenoGusano, 8)

	local etiquetaGusano = Instance.new("TextLabel")
	etiquetaGusano.Size = UDim2.fromScale(1, 1)
	etiquetaGusano.BackgroundTransparency = 1
	etiquetaGusano.Font = Enum.Font.GothamBold
	etiquetaGusano.TextSize = 13
	etiquetaGusano.TextColor3 = Color3.fromRGB(255, 244, 224)
	etiquetaGusano.Text = "Ritmo en arena: 0%"
	etiquetaGusano.ZIndex = 2
	etiquetaGusano.Parent = barraGusano

	-- Cuadro inferior de dialogos NPC y avisos de campana
	local cajaDialogo = Instance.new("Frame")
	cajaDialogo.Name = "CajaDialogo"
	cajaDialogo.AnchorPoint = Vector2.new(0.5, 1)
	cajaDialogo.Position = UDim2.new(0.5, 0, 1, -24)
	cajaDialogo.Size = UDim2.fromOffset(520, 112)
	cajaDialogo.BackgroundColor3 = Color3.fromRGB(22, 18, 15)
	cajaDialogo.BackgroundTransparency = 0.16
	cajaDialogo.Visible = false
	cajaDialogo.Parent = gui
	redondear(cajaDialogo, 10)

	local tituloDialogo = Instance.new("TextLabel")
	tituloDialogo.Position = UDim2.fromOffset(14, 10)
	tituloDialogo.Size = UDim2.new(1, -28, 0, 22)
	tituloDialogo.BackgroundTransparency = 1
	tituloDialogo.TextXAlignment = Enum.TextXAlignment.Left
	tituloDialogo.Font = Enum.Font.GothamBold
	tituloDialogo.TextSize = 15
	tituloDialogo.TextColor3 = Color3.fromRGB(238, 198, 130)
	tituloDialogo.Text = ""
	tituloDialogo.Parent = cajaDialogo

	local cuerpoDialogo = Instance.new("TextLabel")
	cuerpoDialogo.Position = UDim2.fromOffset(14, 34)
	cuerpoDialogo.Size = UDim2.new(1, -28, 1, -44)
	cuerpoDialogo.BackgroundTransparency = 1
	cuerpoDialogo.TextXAlignment = Enum.TextXAlignment.Left
	cuerpoDialogo.TextYAlignment = Enum.TextYAlignment.Top
	cuerpoDialogo.TextWrapped = true
	cuerpoDialogo.Font = Enum.Font.Gotham
	cuerpoDialogo.TextSize = 14
	cuerpoDialogo.TextColor3 = Color3.fromRGB(242, 236, 226)
	cuerpoDialogo.Text = ""
	cuerpoDialogo.Parent = cajaDialogo

	-- Boton superior derecho de Ajustes (permite cambiar entre 3a persona y Modo VR)
	local botonAjustes = Instance.new("TextButton")
	botonAjustes.Name = "BotonAjustes"
	botonAjustes.AnchorPoint = Vector2.new(1, 0)
	botonAjustes.Position = UDim2.new(1, -14, 0, 14)
	botonAjustes.Size = UDim2.fromOffset(118, 34)
	botonAjustes.BackgroundColor3 = Color3.fromRGB(34, 28, 22)
	botonAjustes.BackgroundTransparency = 0.16
	botonAjustes.TextColor3 = Color3.fromRGB(242, 224, 190)
	botonAjustes.Font = Enum.Font.GothamBold
	botonAjustes.TextSize = 14
	botonAjustes.Text = "Ajustes"
	botonAjustes.Parent = gui
	redondear(botonAjustes, 8)

	local panelAjustes = Instance.new("Frame")
	panelAjustes.Name = "PanelAjustes"
	panelAjustes.AnchorPoint = Vector2.new(1, 0)
	panelAjustes.Position = UDim2.new(1, -14, 0, 56)
	panelAjustes.Size = UDim2.fromOffset(290, 196)
	panelAjustes.BackgroundColor3 = Color3.fromRGB(24, 20, 16)
	panelAjustes.BackgroundTransparency = 0.1
	panelAjustes.Visible = false
	panelAjustes.Parent = gui
	redondear(panelAjustes, 10)

	local tituloAjustes = Instance.new("TextLabel")
	tituloAjustes.Position = UDim2.fromOffset(14, 10)
	tituloAjustes.Size = UDim2.new(1, -28, 0, 24)
	tituloAjustes.BackgroundTransparency = 1
	tituloAjustes.TextXAlignment = Enum.TextXAlignment.Left
	tituloAjustes.Font = Enum.Font.GothamBold
	tituloAjustes.TextSize = 16
	tituloAjustes.TextColor3 = Color3.fromRGB(238, 206, 152)
	tituloAjustes.Text = "Ajustes de Dune"
	tituloAjustes.Parent = panelAjustes

	local infoVista = Instance.new("TextLabel")
	infoVista.Position = UDim2.fromOffset(14, 38)
	infoVista.Size = UDim2.new(1, -28, 0, 44)
	infoVista.BackgroundTransparency = 1
	infoVista.TextXAlignment = Enum.TextXAlignment.Left
	infoVista.TextYAlignment = Enum.TextYAlignment.Top
	infoVista.TextWrapped = true
	infoVista.Font = Enum.Font.Gotham
	infoVista.TextSize = 12
	infoVista.TextColor3 = Color3.fromRGB(224, 216, 202)
	infoVista.Text = "Por defecto se juega en 3a persona (PC). Activa Modo VR para 1a persona y manos robot."
	infoVista.Parent = panelAjustes

	local modoVRActivo = false
	local botonModoVR = Instance.new("TextButton")
	botonModoVR.Name = "AlternarModoVR"
	botonModoVR.Position = UDim2.fromOffset(14, 88)
	botonModoVR.Size = UDim2.new(1, -28, 0, 36)
	botonModoVR.BackgroundColor3 = Color3.fromRGB(68, 98, 78)
	botonModoVR.TextColor3 = Color3.fromRGB(255, 246, 230)
	botonModoVR.Font = Enum.Font.GothamBold
	botonModoVR.TextSize = 13
	botonModoVR.Text = "Vista: 3a persona (PC)"
	botonModoVR.Parent = panelAjustes
	redondear(botonModoVR, 6)

	local botonGuardarAjustes = Instance.new("TextButton")
	botonGuardarAjustes.Name = "GuardarDesdeAjustes"
	botonGuardarAjustes.Position = UDim2.fromOffset(14, 134)
	botonGuardarAjustes.Size = UDim2.new(1, -28, 0, 34)
	botonGuardarAjustes.BackgroundColor3 = Color3.fromRGB(134, 83, 49)
	botonGuardarAjustes.TextColor3 = Color3.fromRGB(255, 246, 230)
	botonGuardarAjustes.Font = Enum.Font.GothamBold
	botonGuardarAjustes.TextSize = 13
	botonGuardarAjustes.Text = "Guardar progreso ahora"
	botonGuardarAjustes.Parent = panelAjustes
	redondear(botonGuardarAjustes, 6)

	botonAjustes.MouseButton1Click:Connect(function()
		panelAjustes.Visible = not panelAjustes.Visible
	end)

	botonModoVR.MouseButton1Click:Connect(function()
		modoVRActivo = not modoVRActivo
		if modoVRActivo then
			botonModoVR.Text = "Vista: Modo VR (1a persona)"
			botonModoVR.BackgroundColor3 = Color3.fromRGB(162, 108, 52)
		else
			botonModoVR.Text = "Vista: 3a persona (PC)"
			botonModoVR.BackgroundColor3 = Color3.fromRGB(68, 98, 78)
		end
		if alCambiarModoVR then
			alCambiarModoVR(modoVRActivo)
		end
	end)

	botonGuardarAjustes.MouseButton1Click:Connect(function()
		guardarPartidaRemote:FireServer()
	end)

	-- Ayuda compacta de controles en escritorio
	if not VRService.VREnabled then
		local ayuda = Instance.new("TextLabel")
		ayuda.Name = "AyudaControles"
		ayuda.AnchorPoint = Vector2.new(0, 1)
		ayuda.Position = UDim2.new(0, 14, 1, -12)
		ayuda.Size = UDim2.fromOffset(620, 24)
		ayuda.BackgroundColor3 = Color3.fromRGB(22, 18, 15)
		ayuda.BackgroundTransparency = 0.35
		ayuda.Font = Enum.Font.Gotham
		ayuda.TextSize = 12
		ayuda.TextColor3 = Color3.fromRGB(226, 214, 192)
		ayuda.Text = "  E: Agarrar/Soltar | F: Hablar/Ornitoptero/Martilleador | Shift: Correr | G: Guardar | Ajustes: Modo VR"
		ayuda.TextXAlignment = Enum.TextXAlignment.Left
		ayuda.Parent = gui
		redondear(ayuda, 6)
	end

	local tokenDialogo = 0
	local function mostrarMensaje(titulo: string, texto: string, segundos: number)
		tokenDialogo += 1
		local actual = tokenDialogo
		tituloDialogo.Text = titulo
		cuerpoDialogo.Text = texto
		cajaDialogo.Visible = true
		task.delay(segundos, function()
			if tokenDialogo == actual then
				cajaDialogo.Visible = false
			end
		end)
	end

	local estadoRemote = Remotes:WaitForChild("EstadoCampana") :: RemoteEvent
	local dialogoRemote = Remotes:WaitForChild("DialogoNPC") :: RemoteEvent
	local notificacionRemote = Remotes:WaitForChild("NotificacionDune") :: RemoteEvent
	local alertaGusanoRemote = Remotes:WaitForChild("AlertaGusano") :: RemoteEvent
	local resultadoGuardadoRemote = Remotes:WaitForChild("ResultadoGuardado") :: RemoteEvent
	local pedirEstadoRemote = Remotes:WaitForChild("PedirEstado") :: RemoteEvent

	estadoRemote.OnClientEvent:Connect(function(estado)
		if type(estado) ~= "table" then
			return
		end
		local infoLugar = Config.LugaresInfo[estado.lugar]
		local nombreLugar = infoLugar and infoLugar.nombre or tostring(estado.lugar or "Arrakeen")
		if estado.esVIP then
			nombreLugar = "[VIP] " .. nombreLugar
		end
		tituloLugar.Text = nombreLugar

		if estado.mision then
			textoMision.Text = string.format(
				"Mision %d/%d: %s\n%s",
				estado.mision.numero,
				estado.totalMisiones or 10,
				estado.mision.titulo,
				estado.mision.descripcion
			)
		else
			textoMision.Text = "Campana completada. Explora libremente Arrakis."
		end

		for id, boton in botonesFaccion do
			local activa = estado.faccion == id
			local infoFaccion = Config.FaccionPorId[id]
			boton.BackgroundColor3 = activa and (infoFaccion and infoFaccion.color or Color3.fromRGB(168, 124, 68)) or Color3.fromRGB(48, 42, 36)
		end
	end)

	dialogoRemote.OnClientEvent:Connect(function(datos)
		if type(datos) ~= "table" then
			return
		end
		local cabecera = tostring(datos.nombre or "Habitante de Arrakis") .. " (" .. tostring(datos.faccion or "Arrakis") .. ")"
		mostrarMensaje(cabecera, tostring(datos.texto or ""), 9)
	end)

	notificacionRemote.OnClientEvent:Connect(function(datos)
		if type(datos) ~= "table" then
			return
		end
		mostrarMensaje(tostring(datos.titulo or "Arrakis"), tostring(datos.texto or ""), 7)
	end)

	resultadoGuardadoRemote.OnClientEvent:Connect(function(_, mensaje)
		mostrarMensaje("Guardado", tostring(mensaje or ""), 4.5)
	end)

	alertaGusanoRemote.OnClientEvent:Connect(function(nivel: number, enArena: boolean)
		local visible = enArena or nivel > 0
		barraGusano.Visible = visible
		if not visible then
			return
		end
		local fraccion = math.clamp(nivel / 100, 0, 1)
		rellenoGusano.Size = UDim2.fromScale(fraccion, 1)
		rellenoGusano.BackgroundColor3 = if nivel >= 70
			then Color3.fromRGB(205, 68, 42)
			else Color3.fromRGB(220, 148, 52)
		etiquetaGusano.Text = "Ritmo en arena: " .. tostring(nivel) .. "%"
		if nivel >= 55 and manos and manos.modoVR and manos.esVR then
			manos.vibrar("Left", 0.35, 0.08)
			manos.vibrar("Right", 0.35, 0.08)
		end
	end)

	-- Solicita el estado inicial al servidor una vez conectados los oyentes del cliente.
	pedirEstadoRemote:FireServer()
end

return InterfazDune
