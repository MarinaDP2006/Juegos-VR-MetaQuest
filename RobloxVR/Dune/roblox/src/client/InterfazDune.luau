-- Interfaz cinematografica de Dune: tipografia estilizada, vistas 3D, mapa interactivo con teletransporte, tienda y ajustes.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Dune")
local Config = require(Shared:WaitForChild("Config"))
local PreciosRobux = require(Shared:WaitForChild("PreciosRobux"))
local Remotes = Shared:WaitForChild("Remotes")
local Vistas3D = require(script.Parent:WaitForChild("Vistas3D"))
local TemblorGusano = require(script.Parent:WaitForChild("TemblorGusano"))
local TormentaCliente = require(script.Parent:WaitForChild("TormentaCliente"))

local InterfazDune = {}

-- Estetica Dune (Villeneuve): negro calido, arena, ocre y bronce; letras finas
-- en mayusculas, marcos de 1 px con esquinas en escuadra y transparencias suaves.
local FUENTE_TITULO = Enum.Font.Michroma
local FUENTE_CUERPO = Enum.Font.Gotham

local COLOR_FONDO = Color3.fromRGB(13, 11, 9)
local COLOR_TARJETA = Color3.fromRGB(24, 20, 16)
local COLOR_BORDE = Color3.fromRGB(138, 104, 66) -- bronce
local COLOR_ORO = Color3.fromRGB(212, 184, 140) -- arena clara
local COLOR_OCRE = Color3.fromRGB(168, 108, 52)
local COLOR_TEXTO = Color3.fromRGB(230, 220, 202)
local COLOR_SUBTEXTO = Color3.fromRGB(160, 146, 124)
local TRANSP_PANEL = 0.2

local COLOR_FACCION_MAPA = {
	Atreides = Color3.fromRGB(70, 98, 80),
	Fremen = Color3.fromRGB(150, 110, 62),
	Harkonnen = Color3.fromRGB(112, 54, 44),
	Neutral = Color3.fromRGB(96, 84, 66),
}

local ICONO_LUGAR = {
	Arrakeen = "ciudad",
	Refugios = "refugio",
	InstalacionesHarkonnen = "forja",
	ZonaAterrizaje = "nave",
	CamposEspecia = "cristal",
	SietchTabr = "caverna",
	Canyones = "canon",
	MarDeDunas = "duna",
}

local ETIQUETA_CORTA_LUGAR = {
	Arrakeen = "Arrakeen",
	Refugios = "Refugios imperiales",
	InstalacionesHarkonnen = "Carthag",
	ZonaAterrizaje = "Zona de aterrizaje",
	CamposEspecia = "Campos de especia",
	SietchTabr = "Sietch Tabr",
	Canyones = "Muralla Escudo",
	MarDeDunas = "Mar de dunas",
}

local function tipoIconoFaccion(faccionId: string): string
	if faccionId == "Fremen" then
		return "duna"
	elseif faccionId == "Harkonnen" then
		return "forja"
	end
	return "escudo"
end

local function tipoIconoMision(mision: any): string
	if mision.tipo == "hablar" then
		return "personaje"
	elseif mision.tipo == "visitar" then
		return "ubicacion"
	elseif mision.tipo == "martilleador" then
		return "martillo"
	elseif mision.tipo == "pilotar" then
		return "nave"
	elseif mision.tipo == "agarrar" then
		return if mision.objetivo == "Crysknife" then "arma" else "traje"
	end
	return "mision"
end

-- Apaga los colores vivos hacia la paleta del desierto.
local function apagar(c: Color3, cuanto: number?): Color3
	return c:Lerp(COLOR_FONDO, cuanto or 0.55)
end

-- Esquinas casi rectas: el estilo Dune evita el redondeo de Roblox por defecto.
local function redondear(inst: Instance, _radio: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 2)
	c.Parent = inst
end

local function borde(inst: Instance, color: Color3?, grosor: number?, transp: number?)
	local s = Instance.new("UIStroke")
	s.Color = color or COLOR_BORDE
	s.Thickness = math.min(grosor or 1, 1.4)
	s.Transparency = math.max(transp or 0.5, 0.3)
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = inst
	return s
end

local function degradado(inst: Instance, arriba: Color3, abajo: Color3)
	local g = Instance.new("UIGradient")
	g.Rotation = 90
	g.Color = ColorSequence.new(apagar(arriba, 0.4), apagar(abajo, 0.4))
	g.Transparency = NumberSequence.new(0, 0.12)
	g.Parent = inst
end

-- Escuadras finas en las cuatro esquinas (marco tipo HUD de la pelicula).
local function esquinas(inst: GuiObject, largo: number?, color: Color3?)
	local l = largo or 12
	local col = color or COLOR_ORO
	local z = inst.ZIndex + 2
	for _, e in {
		{ Vector2.new(0, 0), UDim2.fromScale(0, 0) },
		{ Vector2.new(1, 0), UDim2.fromScale(1, 0) },
		{ Vector2.new(0, 1), UDim2.fromScale(0, 1) },
		{ Vector2.new(1, 1), UDim2.fromScale(1, 1) },
	} do
		for _, horizontal in { true, false } do
			local f = Instance.new("Frame")
			f.Name = "Escuadra"
			f.AnchorPoint = e[1]
			f.Position = e[2]
			f.Size = if horizontal then UDim2.fromOffset(l, 2) else UDim2.fromOffset(2, l)
			f.BackgroundColor3 = col
			f.BackgroundTransparency = 0.15
			f.BorderSizePixel = 0
			f.ZIndex = z
			f.Parent = inst
		end
	end
end

local function crearBoton(padre: Instance, nombre: string, texto: string, tamano: UDim2, colorFondo: Color3, orden: number?): TextButton
	local b = Instance.new("TextButton")
	b.Name = nombre
	b.Size = tamano
	b.BackgroundColor3 = apagar(colorFondo)
	b.BackgroundTransparency = 0.12
	b.TextColor3 = COLOR_TEXTO
	b.Font = FUENTE_CUERPO
	b.TextSize = 14
	b.Text = string.upper(texto)
	b.AutoButtonColor = false
	if orden then
		b.LayoutOrder = orden
	end
	b.Parent = padre
	redondear(b, 2)
	local trazo = borde(b, COLOR_BORDE, 1, 0.5)

	-- Todo en mayusculas, aunque la logica cambie el texto despues.
	b:GetPropertyChangedSignal("Text"):Connect(function()
		local mayus = string.upper(b.Text)
		if b.Text ~= mayus then
			b.Text = mayus
		end
	end)
	-- La logica de menus pinta estados con colores vivos: se apagan al momento.
	local pintando = false
	b:GetPropertyChangedSignal("BackgroundColor3"):Connect(function()
		if pintando then
			return
		end
		pintando = true
		b.BackgroundColor3 = apagar(b.BackgroundColor3, 0.35)
		pintando = false
	end)
	-- Respuesta al pasar el raton o el puntero VR: el marco se enciende en arena.
	b.MouseEnter:Connect(function()
		trazo.Color = COLOR_ORO
		trazo.Transparency = 0.05
		b.BackgroundTransparency = 0.02
	end)
	b.MouseLeave:Connect(function()
		trazo.Color = COLOR_BORDE
		trazo.Transparency = 0.5
		b.BackgroundTransparency = 0.12
	end)
	return b
end

local function agregarIconoBoton(boton: TextButton, tipo: string, color: Color3)
	boton.TextXAlignment = Enum.TextXAlignment.Left
	local relleno = Instance.new("UIPadding")
	relleno.PaddingLeft = UDim.new(0, 30)
	relleno.Parent = boton
	Vistas3D.crearIconoInterfaz(
		boton,
		tipo,
		color,
		UDim2.fromOffset(18, 18),
		UDim2.new(0, 6, 0.5, -9),
		boton.ZIndex + 1
	)
end

function InterfazDune.start(manos: any, opciones: { esRobloxVR: boolean, alCambiarModoVR: (boolean) -> (), alCambiarVolumen: (number) -> () })
	local jugador = Players.LocalPlayer
	local playerGui = jugador:WaitForChild("PlayerGui")

	local existente = playerGui:FindFirstChild("InterfazDune")
	if existente then
		existente:Destroy()
	end

	local elegirFaccionRemote = Remotes:WaitForChild("ElegirFaccion") :: RemoteEvent
	local guardarPartidaRemote = Remotes:WaitForChild("GuardarPartida") :: RemoteEvent
	local accionTiendaRemote = Remotes:WaitForChild("AccionTienda") :: RemoteEvent
	local viajarMapaRemote = Remotes:WaitForChild("ViajarMapa") :: RemoteEvent
	local cambiarTrajeRemote = Remotes:WaitForChild("CambiarTraje") :: RemoteEvent
	local estadoVueloRemote = Remotes:WaitForChild("EstadoVuelo") :: RemoteEvent
	local estadoRemote = Remotes:WaitForChild("EstadoCampana") :: RemoteEvent
	local dialogoRemote = Remotes:WaitForChild("DialogoNPC") :: RemoteEvent
	local notificacionRemote = Remotes:WaitForChild("NotificacionDune") :: RemoteEvent
	local alertaGusanoRemote = Remotes:WaitForChild("AlertaGusano") :: RemoteEvent
	local resultadoGuardadoRemote = Remotes:WaitForChild("ResultadoGuardado") :: RemoteEvent
	local pedirEstadoRemote = Remotes:WaitForChild("PedirEstado") :: RemoteEvent

	local gui = Instance.new("ScreenGui")
	gui.Name = "InterfazDune"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 10
	gui.Parent = playerGui

	local estadoActual: any = {
		lugar = "Arrakeen",
		faccion = "Atreides",
		faccionConfirmada = false,
		trajeId = "atreides_combate",
		ojosIbad = false,
		esVIP = false,
		lugaresDescubiertos = { Arrakeen = true },
		cosmeticosDesbloqueados = { luz_fremen_gratis = true },
		cosmeticosEquipados = {},
	}

	-- =========================================================================
	-- 1) HUD SUPERIOR IZQUIERDO: Zona actual, faccion y objetivo de campana
	-- =========================================================================
	local panelEstado = Instance.new("Frame")
	panelEstado.Name = "PanelEstado"
	panelEstado.Position = UDim2.fromOffset(14, 14)
	panelEstado.Size = UDim2.fromOffset(355, 130)
	panelEstado.BackgroundColor3 = COLOR_FONDO
	panelEstado.BackgroundTransparency = TRANSP_PANEL
	panelEstado.Parent = gui
	redondear(panelEstado, 10)
	borde(panelEstado, COLOR_ORO, 1.3, 0.4)
	degradado(panelEstado, Color3.fromRGB(34, 26, 18), Color3.fromRGB(16, 13, 10))

	local tituloLugar = Instance.new("TextLabel")
	tituloLugar.Position = UDim2.fromOffset(36, 10)
	tituloLugar.Size = UDim2.new(1, -156, 0, 24)
	tituloLugar.BackgroundTransparency = 1
	tituloLugar.TextXAlignment = Enum.TextXAlignment.Left
	tituloLugar.TextTruncate = Enum.TextTruncate.AtEnd
	tituloLugar.Font = FUENTE_TITULO
	tituloLugar.TextSize = 13
	tituloLugar.TextColor3 = COLOR_ORO
	tituloLugar.Text = "ARRAKEEN"
	tituloLugar.Parent = panelEstado

	Vistas3D.crearIconoInterfaz(panelEstado, "ubicacion", COLOR_ORO, UDim2.fromOffset(16, 16), UDim2.fromOffset(13, 14), 2)

	local insigniaFaccion = Instance.new("TextLabel")
	insigniaFaccion.AnchorPoint = Vector2.new(1, 0)
	insigniaFaccion.Position = UDim2.new(1, -10, 0, 10)
	insigniaFaccion.Size = UDim2.fromOffset(102, 22)
	insigniaFaccion.BackgroundColor3 = apagar(Color3.fromRGB(64, 108, 82), 0.5)
	insigniaFaccion.Font = FUENTE_TITULO
	insigniaFaccion.TextSize = 12
	insigniaFaccion.TextColor3 = Color3.new(1, 1, 1)
	insigniaFaccion.Text = "ATREIDES"
	insigniaFaccion.TextXAlignment = Enum.TextXAlignment.Left
	insigniaFaccion.Parent = panelEstado
	redondear(insigniaFaccion, 6)
	local rellenoInsignia = Instance.new("UIPadding")
	rellenoInsignia.PaddingLeft = UDim.new(0, 24)
	rellenoInsignia.Parent = insigniaFaccion
	local iconoInsignia = Vistas3D.crearIconoInterfaz(
		insigniaFaccion,
		"escudo",
		COLOR_ORO,
		UDim2.fromOffset(16, 16),
		UDim2.new(0, 4, 0.5, -8),
		2
	)

	local lineaSep = Instance.new("Frame")
	lineaSep.Position = UDim2.fromOffset(14, 38)
	lineaSep.Size = UDim2.new(1, -28, 0, 1)
	lineaSep.BackgroundColor3 = COLOR_BORDE
	lineaSep.BackgroundTransparency = 0.55
	lineaSep.BorderSizePixel = 0
	lineaSep.Parent = panelEstado

	local textoMision = Instance.new("TextLabel")
	textoMision.Position = UDim2.fromOffset(46, 44)
	textoMision.Size = UDim2.new(1, -58, 0, 76)
	textoMision.BackgroundTransparency = 1
	textoMision.TextXAlignment = Enum.TextXAlignment.Left
	textoMision.TextYAlignment = Enum.TextYAlignment.Top
	textoMision.TextWrapped = true
	textoMision.Font = FUENTE_CUERPO
	textoMision.TextSize = 14
	textoMision.TextColor3 = COLOR_TEXTO
	textoMision.Text = "Elige tu faccion para comenzar en Arrakis."
	textoMision.Parent = panelEstado

	local iconoMision = Vistas3D.crearIconoInterfaz(
		panelEstado,
		"mision",
		COLOR_ORO,
		UDim2.fromOffset(24, 24),
		UDim2.fromOffset(12, 61),
		2
	)

	-- =========================================================================
	-- 2) BARRA SUPERIOR DERECHA ORDENADA: Mapa | Traje | Tienda | Ajustes
	-- =========================================================================
	local barraSuperior = Instance.new("Frame")
	barraSuperior.Name = "BarraSuperior"
	barraSuperior.AnchorPoint = Vector2.new(1, 0)
	barraSuperior.Position = UDim2.new(1, -14, 0, 14)
	barraSuperior.Size = UDim2.fromOffset(448, 40)
	barraSuperior.BackgroundTransparency = 1
	barraSuperior.Parent = gui

	local layoutBarra = Instance.new("UIListLayout")
	layoutBarra.FillDirection = Enum.FillDirection.Horizontal
	layoutBarra.HorizontalAlignment = Enum.HorizontalAlignment.Right
	layoutBarra.SortOrder = Enum.SortOrder.LayoutOrder
	layoutBarra.Padding = UDim.new(0, 8)
	layoutBarra.Parent = barraSuperior

	local btnMapa = crearBoton(barraSuperior, "BtnMapa", "MAPA", UDim2.fromOffset(96, 36), Color3.fromRGB(58, 48, 36), 1)
	local btnTraje = crearBoton(barraSuperior, "BtnTraje", "TRAJE", UDim2.fromOffset(102, 36), Color3.fromRGB(64, 96, 76), 2)
	local btnTienda = crearBoton(barraSuperior, "BtnTienda", "TIENDA", UDim2.fromOffset(104, 36), Color3.fromRGB(148, 92, 46), 3)
	local btnAjustes = crearBoton(barraSuperior, "BtnAjustes", "AJUSTES", UDim2.fromOffset(106, 36), Color3.fromRGB(42, 38, 34), 4)
	btnMapa.Font = FUENTE_TITULO
	btnMapa.TextSize = 11
	btnTraje.Font = FUENTE_TITULO
	btnTraje.TextSize = 11
	btnTienda.Font = FUENTE_TITULO
	btnTienda.TextSize = 11
	btnAjustes.Font = FUENTE_TITULO
	btnAjustes.TextSize = 11
	borde(btnMapa, COLOR_ORO, 1.2, 0.45)
	borde(btnTraje, COLOR_ORO, 1.2, 0.38)
	borde(btnTienda, COLOR_ORO, 1.2, 0.3)
	borde(btnAjustes, COLOR_ORO, 1.2, 0.45)
	agregarIconoBoton(btnMapa, "mapa", COLOR_ORO)
	agregarIconoBoton(btnTraje, "traje", COLOR_ORO)
	agregarIconoBoton(btnTienda, "tienda", COLOR_ORO)
	agregarIconoBoton(btnAjustes, "ajustes", COLOR_ORO)

	-- =========================================================================
	-- 3) BARRA SUPERIOR CENTRAL: Ritmo en arena (Shai-Hulud)
	-- =========================================================================
	local barraGusano = Instance.new("Frame")
	barraGusano.Name = "AlertaGusano"
	barraGusano.AnchorPoint = Vector2.new(0.5, 0)
	barraGusano.Position = UDim2.new(0.5, 0, 0, 14)
	barraGusano.Size = UDim2.fromOffset(250, 32)
	barraGusano.BackgroundColor3 = COLOR_FONDO
	barraGusano.BackgroundTransparency = TRANSP_PANEL
	barraGusano.Visible = false
	barraGusano.Parent = gui
	redondear(barraGusano, 8)
	borde(barraGusano)

	local rellenoGusano = Instance.new("Frame")
	rellenoGusano.Size = UDim2.fromScale(0, 1)
	rellenoGusano.BackgroundColor3 = COLOR_OCRE
	rellenoGusano.BorderSizePixel = 0
	rellenoGusano.Parent = barraGusano
	redondear(rellenoGusano, 8)

	local etiquetaGusano = Instance.new("TextLabel")
	etiquetaGusano.Size = UDim2.fromScale(1, 1)
	etiquetaGusano.BackgroundTransparency = 1
	etiquetaGusano.Font = FUENTE_CUERPO
	etiquetaGusano.TextSize = 14
	etiquetaGusano.TextColor3 = COLOR_TEXTO
	etiquetaGusano.Text = "RITMO EN LA ARENA  ·  0%"
	etiquetaGusano.ZIndex = 2
	etiquetaGusano.Parent = barraGusano

	-- =========================================================================
	-- 4) DIALOGOS, AVISOS Y CONTROLES
	-- =========================================================================
	local cajaDialogo = Instance.new("Frame")
	cajaDialogo.Name = "CajaDialogo"
	cajaDialogo.AnchorPoint = Vector2.new(0.5, 1)
	cajaDialogo.Position = UDim2.new(0.5, 0, 1, -46)
	cajaDialogo.Size = UDim2.fromOffset(560, 110)
	cajaDialogo.BackgroundColor3 = COLOR_FONDO
	cajaDialogo.BackgroundTransparency = TRANSP_PANEL
	cajaDialogo.Visible = false
	cajaDialogo.Parent = gui
	redondear(cajaDialogo, 12)
	borde(cajaDialogo, COLOR_ORO, 1.4, 0.35)

	local tituloDialogo = Instance.new("TextLabel")
	tituloDialogo.Position = UDim2.fromOffset(16, 10)
	tituloDialogo.Size = UDim2.new(1, -32, 0, 22)
	tituloDialogo.BackgroundTransparency = 1
	tituloDialogo.TextXAlignment = Enum.TextXAlignment.Left
	tituloDialogo.Font = FUENTE_TITULO
	tituloDialogo.TextSize = 13
	tituloDialogo.TextColor3 = COLOR_ORO
	tituloDialogo.Text = ""
	tituloDialogo.Parent = cajaDialogo

	local cuerpoDialogo = Instance.new("TextLabel")
	cuerpoDialogo.Position = UDim2.fromOffset(16, 36)
	cuerpoDialogo.Size = UDim2.new(1, -32, 1, -44)
	cuerpoDialogo.BackgroundTransparency = 1
	cuerpoDialogo.TextXAlignment = Enum.TextXAlignment.Left
	cuerpoDialogo.TextYAlignment = Enum.TextYAlignment.Top
	cuerpoDialogo.TextWrapped = true
	cuerpoDialogo.Font = FUENTE_CUERPO
	cuerpoDialogo.TextSize = 15
	cuerpoDialogo.TextColor3 = COLOR_TEXTO
	cuerpoDialogo.Text = ""
	cuerpoDialogo.Parent = cajaDialogo

	local ayudaControles = Instance.new("TextLabel")
	ayudaControles.Name = "AyudaControles"
	ayudaControles.AnchorPoint = Vector2.new(0, 1)
	ayudaControles.Position = UDim2.new(0, 14, 1, -10)
	ayudaControles.Size = UDim2.fromOffset(720, 26)
	ayudaControles.BackgroundColor3 = COLOR_FONDO
	ayudaControles.BackgroundTransparency = 0.28
	ayudaControles.Font = FUENTE_CUERPO
	ayudaControles.TextSize = 13
	ayudaControles.TextColor3 = COLOR_SUBTEXTO
	ayudaControles.TextXAlignment = Enum.TextXAlignment.Left
	ayudaControles.Text = "   E  COGER   ·   F  HABLAR · PILOTAR · MARTILLEADOR   ·   SHIFT  CORRER (CUIDADO CON EL GUSANO)   ·   G  GUARDAR"
	ayudaControles.Visible = not opciones.esRobloxVR
	ayudaControles.Parent = gui
	redondear(ayudaControles, 6)

	local bannerVuelo = Instance.new("TextLabel")
	bannerVuelo.Name = "BannerVuelo"
	bannerVuelo.AnchorPoint = Vector2.new(0.5, 1)
	bannerVuelo.Position = UDim2.new(0.5, 0, 1, -162)
	bannerVuelo.Size = UDim2.fromOffset(660, 34)
	bannerVuelo.BackgroundColor3 = Color3.fromRGB(28, 22, 16)
	bannerVuelo.BackgroundTransparency = 0.12
	bannerVuelo.Font = FUENTE_TITULO
	bannerVuelo.TextSize = 11
	bannerVuelo.TextColor3 = COLOR_ORO
	bannerVuelo.Text = ""
	bannerVuelo.Visible = false
	bannerVuelo.Parent = gui
	redondear(bannerVuelo, 8)
	borde(bannerVuelo, COLOR_ORO, 1.3, 0.28)

	local tokenDialogo = 0
	local function mostrarMensaje(titulo: string, texto: string, segundos: number)
		tokenDialogo += 1
		local actual = tokenDialogo
		tituloDialogo.Text = string.upper(titulo)
		cuerpoDialogo.Text = texto
		cajaDialogo.Visible = true
		task.delay(segundos, function()
			if tokenDialogo == actual then
				cajaDialogo.Visible = false
			end
		end)
	end

	-- Modales centrados (solo uno abierto a la vez)
	local modales: { Frame } = {}
	local function crearModal(nombre: string, titulo: string, ancho: number, alto: number): (Frame, Frame)
		local modal = Instance.new("Frame")
		modal.Name = nombre
		modal.AnchorPoint = Vector2.new(0.5, 0.5)
		modal.Position = UDim2.fromScale(0.5, 0.52)
		modal.Size = UDim2.fromOffset(ancho, alto)
		modal.BackgroundColor3 = COLOR_FONDO
		modal.BackgroundTransparency = 0.08
		modal.Visible = false
		modal.ZIndex = 20
		modal.Parent = gui
		redondear(modal, 14)
		borde(modal, COLOR_ORO, 1.6, 0.25)
		degradado(modal, Color3.fromRGB(30, 24, 18), Color3.fromRGB(16, 13, 10))

		local cab = Instance.new("TextLabel")
		cab.Position = UDim2.fromOffset(20, 14)
		cab.Size = UDim2.new(1, -120, 0, 26)
		cab.BackgroundTransparency = 1
		cab.TextXAlignment = Enum.TextXAlignment.Left
		cab.Font = FUENTE_TITULO
		cab.TextSize = 15
		cab.TextColor3 = COLOR_ORO
		cab.Text = titulo
		cab.ZIndex = 21
		cab.Parent = modal

		local btnCerrar = crearBoton(modal, "Cerrar", "X", UDim2.fromOffset(34, 28), Color3.fromRGB(102, 46, 38))
		btnCerrar.AnchorPoint = Vector2.new(1, 0)
		btnCerrar.Position = UDim2.new(1, -14, 0, 12)
		btnCerrar.Font = FUENTE_TITULO
		btnCerrar.TextSize = 12
		btnCerrar.ZIndex = 21
		btnCerrar.MouseButton1Click:Connect(function()
			modal.Visible = false
		end)

		local contenido = Instance.new("Frame")
		contenido.Name = "Contenido"
		contenido.Position = UDim2.fromOffset(18, 50)
		contenido.Size = UDim2.new(1, -36, 1, -66)
		contenido.BackgroundTransparency = 1
		contenido.ZIndex = 21
		contenido.Parent = modal

		table.insert(modales, modal)
		return modal, contenido
	end

	local function abrirSoloModal(objetivo: Frame)
		local estabaVisible = objetivo.Visible
		for _, m in modales do
			m.Visible = false
		end
		objetivo.Visible = not estabaVisible
	end

	-- =========================================================================
	-- 5) PANTALLA DE INICIO: SELECCION DE FACCION CON EMBLEMAS 3D EN VIVO
	-- =========================================================================
	local overlayInicio = Instance.new("Frame")
	overlayInicio.Name = "SeleccionFaccionInicio"
	overlayInicio.Size = UDim2.fromScale(1, 1)
	overlayInicio.BackgroundColor3 = Color3.fromRGB(10, 8, 6)
	overlayInicio.BackgroundTransparency = 0.12
	overlayInicio.ZIndex = 40
	overlayInicio.Visible = true
	overlayInicio.Parent = gui

	local cajaInicio = Instance.new("Frame")
	cajaInicio.AnchorPoint = Vector2.new(0.5, 0.5)
	cajaInicio.Position = UDim2.fromScale(0.5, 0.5)
	cajaInicio.Size = UDim2.fromOffset(820, 480)
	cajaInicio.BackgroundColor3 = COLOR_FONDO
	cajaInicio.BackgroundTransparency = 0.02
	cajaInicio.ZIndex = 41
	cajaInicio.Parent = overlayInicio
	redondear(cajaInicio, 16)
	borde(cajaInicio, COLOR_ORO, 2, 0.2)
	degradado(cajaInicio, Color3.fromRGB(36, 28, 20), Color3.fromRGB(16, 12, 9))

	local tituloInicio = Instance.new("TextLabel")
	tituloInicio.Position = UDim2.fromOffset(24, 18)
	tituloInicio.Size = UDim2.new(1, -48, 0, 32)
	tituloInicio.BackgroundTransparency = 1
	tituloInicio.Font = FUENTE_TITULO
	tituloInicio.TextSize = 22
	tituloInicio.TextColor3 = COLOR_ORO
	tituloInicio.Text = "D U N E   ·   A R R A K I S"
	tituloInicio.ZIndex = 42
	tituloInicio.Parent = cajaInicio

	local subInicio = Instance.new("TextLabel")
	subInicio.Position = UDim2.fromOffset(24, 54)
	subInicio.Size = UDim2.new(1, -48, 0, 22)
	subInicio.BackgroundTransparency = 1
	subInicio.Font = FUENTE_CUERPO
	subInicio.TextSize = 15
	subInicio.TextColor3 = COLOR_SUBTEXTO
	subInicio.Text = "Elige tu faccion para desplegarte en su asentamiento de Arrakis"
	subInicio.ZIndex = 42
	subInicio.Parent = cajaInicio

	local filaTarjetas = Instance.new("Frame")
	filaTarjetas.Position = UDim2.fromOffset(24, 88)
	filaTarjetas.Size = UDim2.new(1, -48, 1, -108)
	filaTarjetas.BackgroundTransparency = 1
	filaTarjetas.ZIndex = 42
	filaTarjetas.Parent = cajaInicio

	local layoutTarjetas = Instance.new("UIListLayout")
	layoutTarjetas.FillDirection = Enum.FillDirection.Horizontal
	layoutTarjetas.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layoutTarjetas.SortOrder = Enum.SortOrder.LayoutOrder
	layoutTarjetas.Padding = UDim.new(0, 14)
	layoutTarjetas.Parent = filaTarjetas

	for idx, faccion in Config.Facciones do
		local card = Instance.new("Frame")
		card.Name = "Card" .. faccion.id
		card.LayoutOrder = idx
		card.Size = UDim2.new(0.32, -2, 1, 0)
		card.BackgroundColor3 = COLOR_TARJETA
		card.ZIndex = 43
		card.Parent = filaTarjetas
		redondear(card, 12)
		borde(card, faccion.color, 1.8, 0.2)

		-- Emblema 3D en vivo en la parte superior de la tarjeta
		Vistas3D.crearEmblemaFaccion(card, faccion.id, UDim2.new(1, -20, 0, 118), UDim2.fromOffset(10, 10), 44)

		local nombreF = Instance.new("TextLabel")
		nombreF.Position = UDim2.fromOffset(12, 136)
		nombreF.Size = UDim2.new(1, -24, 0, 24)
		nombreF.BackgroundTransparency = 1
		nombreF.Font = FUENTE_TITULO
		nombreF.TextSize = 14
		nombreF.TextColor3 = COLOR_ORO
		nombreF.Text = faccion.nombre
		nombreF.ZIndex = 44
		nombreF.Parent = card

		local lugarF = Instance.new("TextLabel")
		lugarF.Position = UDim2.fromOffset(12, 162)
		lugarF.Size = UDim2.new(1, -24, 0, 24)
		lugarF.BackgroundTransparency = 1
		lugarF.Font = FUENTE_CUERPO
		lugarF.TextSize = 13
		lugarF.TextColor3 = faccion.colorAcento
		lugarF.Text = "Asentamiento: " .. faccion.asentamientoNombre
		lugarF.ZIndex = 44
		lugarF.Parent = card

		local descF = Instance.new("TextLabel")
		descF.Position = UDim2.fromOffset(14, 190)
		descF.Size = UDim2.new(1, -28, 1, -252)
		descF.BackgroundTransparency = 1
		descF.TextWrapped = true
		descF.TextYAlignment = Enum.TextYAlignment.Top
		descF.Font = FUENTE_CUERPO
		descF.TextSize = 13
		descF.TextColor3 = COLOR_TEXTO
		descF.Text = faccion.descripcion
		descF.ZIndex = 44
		descF.Parent = card

		local btnElegir = crearBoton(card, "Elegir" .. faccion.id, "DESPLEGAR EN " .. string.upper(faccion.asentamientoNombre), UDim2.new(1, -24, 0, 40), faccion.color)
		btnElegir.AnchorPoint = Vector2.new(0.5, 1)
		btnElegir.Position = UDim2.new(0.5, 0, 1, -14)
		btnElegir.Font = FUENTE_CUERPO
		btnElegir.TextSize = 11
		btnElegir.ZIndex = 44
		btnElegir.MouseButton1Click:Connect(function()
			overlayInicio.Visible = false
			elegirFaccionRemote:FireServer(faccion.id, true)
		end)
	end

	-- =========================================================================
	-- 6) MAPA INTERACTIVO VISUAL DE ARRAKIS (TELETRANSPORTE CON 1 CLIC)
	-- =========================================================================
	local modalMapa, contMapa = crearModal("ModalMapa", "M A P A   D E   A R R A K I S", 740, 500)

	local lienzoMapa = Instance.new("Frame")
	lienzoMapa.Name = "LienzoArrakis"
	lienzoMapa.Position = UDim2.fromOffset(0, 0)
	lienzoMapa.Size = UDim2.new(1, 0, 1, -108)
	lienzoMapa.BackgroundColor3 = Color3.fromRGB(58, 44, 28)
	lienzoMapa.ClipsDescendants = true
	lienzoMapa.ZIndex = 22
	lienzoMapa.Parent = contMapa
	redondear(lienzoMapa, 12)
	borde(lienzoMapa, COLOR_ORO, 1.4, 0.35)
	degradado(lienzoMapa, Color3.fromRGB(82, 62, 38), Color3.fromRGB(46, 34, 22))

	-- Cuadricula tactica sutil y puntos cardinales
	for i = 1, 3 do
		local lh = Instance.new("Frame")
		lh.Position = UDim2.fromScale(0, i * 0.25)
		lh.Size = UDim2.new(1, 0, 0, 1)
		lh.BackgroundColor3 = COLOR_ORO
		lh.BackgroundTransparency = 0.84
		lh.BorderSizePixel = 0
		lh.ZIndex = 22
		lh.Parent = lienzoMapa

		local lv = Instance.new("Frame")
		lv.Position = UDim2.fromScale(i * 0.25, 0)
		lv.Size = UDim2.new(0, 1, 1, 0)
		lv.BackgroundColor3 = COLOR_ORO
		lv.BackgroundTransparency = 0.84
		lv.BorderSizePixel = 0
		lv.ZIndex = 22
		lv.Parent = lienzoMapa
	end

	for _, brujula in {
		{ "N", UDim2.new(0.5, -10, 0, 4) },
		{ "S", UDim2.new(0.5, -10, 1, -22) },
		{ "O", UDim2.new(0, 8, 0.5, -10) },
		{ "E", UDim2.new(1, -24, 0.5, -10) },
	} do
		local l = Instance.new("TextLabel")
		l.Position = brujula[2]
		l.Size = UDim2.fromOffset(20, 18)
		l.BackgroundTransparency = 1
		l.Font = FUENTE_TITULO
		l.TextSize = 11
		l.TextColor3 = COLOR_ORO
		l.TextTransparency = 0.35
		l.Text = brujula[1]
		l.ZIndex = 23
		l.Parent = lienzoMapa
	end

	-- Panel inferior del mapa: informacion de zona seleccionada y teletransporte directo
	local panelSelMapa = Instance.new("Frame")
	panelSelMapa.AnchorPoint = Vector2.new(0, 1)
	panelSelMapa.Position = UDim2.fromScale(0, 1)
	panelSelMapa.Size = UDim2.new(1, 0, 0, 98)
	panelSelMapa.BackgroundColor3 = COLOR_TARJETA
	panelSelMapa.ZIndex = 22
	panelSelMapa.Parent = contMapa
	redondear(panelSelMapa, 10)
	borde(panelSelMapa)

	local selTituloMapa = Instance.new("TextLabel")
	selTituloMapa.Position = UDim2.fromOffset(14, 10)
	selTituloMapa.Size = UDim2.new(1, -210, 0, 22)
	selTituloMapa.BackgroundTransparency = 1
	selTituloMapa.TextXAlignment = Enum.TextXAlignment.Left
	selTituloMapa.Font = FUENTE_TITULO
	selTituloMapa.TextSize = 13
	selTituloMapa.TextColor3 = COLOR_ORO
	selTituloMapa.Text = "ARRAKEEN"
	selTituloMapa.ZIndex = 23
	selTituloMapa.Parent = panelSelMapa

	local selDescMapa = Instance.new("TextLabel")
	selDescMapa.Position = UDim2.fromOffset(14, 34)
	selDescMapa.Size = UDim2.new(1, -210, 0, 54)
	selDescMapa.BackgroundTransparency = 1
	selDescMapa.TextXAlignment = Enum.TextXAlignment.Left
	selDescMapa.TextYAlignment = Enum.TextYAlignment.Top
	selDescMapa.TextWrapped = true
	selDescMapa.Font = FUENTE_CUERPO
	selDescMapa.TextSize = 13
	selDescMapa.TextColor3 = COLOR_TEXTO
	selDescMapa.Text = "Haz clic en cualquier zona del mapa para teletransportarte al instante."
	selDescMapa.ZIndex = 23
	selDescMapa.Parent = panelSelMapa

	local zonaSeleccionada = "Arrakeen"

	local btnTeletransporte = crearBoton(panelSelMapa, "BtnViajarMapa", "VIAJAR AHORA", UDim2.fromOffset(176, 38), Color3.fromRGB(148, 92, 46))
	btnTeletransporte.AnchorPoint = Vector2.new(1, 0)
	btnTeletransporte.Position = UDim2.new(1, -14, 0, 12)
	btnTeletransporte.Font = FUENTE_TITULO
	btnTeletransporte.TextSize = 11
	btnTeletransporte.ZIndex = 23
	btnTeletransporte.MouseButton1Click:Connect(function()
		viajarMapaRemote:FireServer(zonaSeleccionada)
		modalMapa.Visible = false
	end)

	local btnMiAsentamiento = crearBoton(panelSelMapa, "BtnMiBase", "Ir a mi faccion", UDim2.fromOffset(176, 32), Color3.fromRGB(64, 104, 80))
	btnMiAsentamiento.AnchorPoint = Vector2.new(1, 1)
	btnMiAsentamiento.Position = UDim2.new(1, -14, 1, -10)
	btnMiAsentamiento.ZIndex = 23
	btnMiAsentamiento.MouseButton1Click:Connect(function()
		local f = Config.FaccionPorId[estadoActual.faccion]
		local destino = f and f.asentamientoInicio or "Arrakeen"
		viajarMapaRemote:FireServer(destino)
		modalMapa.Visible = false
	end)

	local pinesMapa: { [string]: TextButton } = {}

	local function actualizarDetalleMapa(lugarId: string)
		zonaSeleccionada = lugarId
		local info = Config.LugaresInfo[lugarId]
		if not info then
			return
		end
		local etiquetaFaccion = if info.faccion == "Neutral" then "Territorio abierto" else "Zona " .. info.faccion
		selTituloMapa.Text = string.upper(info.nombre) .. "  ·  " .. string.upper(etiquetaFaccion)
		selDescMapa.Text = info.descripcion
		btnTeletransporte.Text = "VIAJAR AHORA"
	end

	local function reconstruirMapa()
		for _, p in pinesMapa do
			p:Destroy()
		end
		pinesMapa = {}

		local faccionJugador = estadoActual.faccion or "Atreides"
		local infoFaccion = Config.FaccionPorId[faccionJugador]
		btnMiAsentamiento.Text = "Ir a " .. (infoFaccion and infoFaccion.asentamientoNombre or "mi base")

		for _, id in Config.Lugares do
			local info = Config.LugaresInfo[id]
			if info then
				local esActual = estadoActual.lugar == id
				local esTuFaccion = info.faccion == faccionJugador
				local colorPin = COLOR_FACCION_MAPA[info.faccion] or COLOR_FACCION_MAPA.Neutral

				local pin = Instance.new("TextButton")
				pin.Name = "Pin" .. id
				pin.AnchorPoint = Vector2.new(0.5, 0.5)
				pin.Position = UDim2.fromScale(info.mapaX or 0.5, info.mapaY or 0.5)
				pin.Size = UDim2.fromOffset(146, 36)
				pin.BackgroundColor3 = esActual and COLOR_ORO or colorPin
				pin.TextColor3 = esActual and Color3.fromRGB(22, 16, 10) or Color3.fromRGB(255, 248, 236)
				pin.Font = FUENTE_CUERPO
				pin.TextSize = 13
				pin.Text = (esTuFaccion and "* " or "") .. info.nombre
				pin.ZIndex = 24
				pin.Parent = lienzoMapa
				redondear(pin, 9)
				borde(pin, esActual and Color3.new(1, 1, 1) or COLOR_ORO, esActual and 2.2 or 1.2, 0.15)

				pin.MouseButton1Click:Connect(function()
					if zonaSeleccionada == id then
						viajarMapaRemote:FireServer(id)
						modalMapa.Visible = false
					else
						actualizarDetalleMapa(id)
					end
				end)
				pinesMapa[id] = pin
			end
		end

		actualizarDetalleMapa(estadoActual.lugar or "Arrakeen")
	end

	-- =========================================================================
	-- 7) TIENDA INMERSIVA DE ARRAKIS (SIN TEXTOS DE REGLAS NI AVISOS LARGOS)
	-- =========================================================================
	local modalTienda, contTienda = crearModal("ModalTienda", "T I E N D A   D E   A R R A K I S", 700, 490)

	local filaFiltros = Instance.new("Frame")
	filaFiltros.Position = UDim2.fromOffset(0, 0)
	filaFiltros.Size = UDim2.new(1, 0, 0, 32)
	filaFiltros.BackgroundTransparency = 1
	filaFiltros.ZIndex = 22
	filaFiltros.Parent = contTienda

	local layoutFiltros = Instance.new("UIListLayout")
	layoutFiltros.FillDirection = Enum.FillDirection.Horizontal
	layoutFiltros.SortOrder = Enum.SortOrder.LayoutOrder
	layoutFiltros.Padding = UDim.new(0, 8)
	layoutFiltros.Parent = filaFiltros

	local listaTienda = Instance.new("ScrollingFrame")
	listaTienda.Position = UDim2.fromOffset(0, 42)
	listaTienda.Size = UDim2.new(1, 0, 1, -42)
	listaTienda.CanvasSize = UDim2.new(0, 0, 0, 0)
	listaTienda.AutomaticCanvasSize = Enum.AutomaticSize.Y
	listaTienda.ScrollBarThickness = 6
	listaTienda.BackgroundTransparency = 1
	listaTienda.BorderSizePixel = 0
	listaTienda.ZIndex = 22
	listaTienda.Parent = contTienda

	local layoutListaTienda = Instance.new("UIListLayout")
	layoutListaTienda.SortOrder = Enum.SortOrder.LayoutOrder
	layoutListaTienda.Padding = UDim.new(0, 10)
	layoutListaTienda.Parent = listaTienda

	local filtroTienda = "Todos"
	local botonesFiltro: { [string]: TextButton } = {}

	local function reconstruirTienda()
		for _, hijo in listaTienda:GetChildren() do
			if hijo:IsA("Frame") then
				hijo:Destroy()
			end
		end

		for nombreFiltro, boton in botonesFiltro do
			boton.BackgroundColor3 = if nombreFiltro == filtroTienda
				then Color3.fromRGB(154, 96, 48)
				else Color3.fromRGB(44, 38, 32)
		end

		local orden = 1
		for _, item in PreciosRobux.Catalogo do
			if filtroTienda == "Todos" or item.categoria == filtroTienda then
				local fila = Instance.new("Frame")
				fila.LayoutOrder = orden
				orden += 1
				fila.Size = UDim2.new(1, -12, 0, 84)
				fila.BackgroundColor3 = COLOR_TARJETA
				fila.ZIndex = 23
				fila.Parent = listaTienda
				redondear(fila, 10)
				borde(fila, COLOR_BORDE, 1.1, 0.45)

				-- Vista previa 3D real del objeto
				Vistas3D.crearPreviewObjeto(fila, item.modeloPreview or "pack", item.color, UDim2.fromOffset(66, 66), UDim2.fromOffset(10, 9), 24)

				local nom = Instance.new("TextLabel")
				nom.Position = UDim2.fromOffset(88, 10)
				nom.Size = UDim2.new(1, -240, 0, 22)
				nom.BackgroundTransparency = 1
				nom.TextXAlignment = Enum.TextXAlignment.Left
				nom.Font = FUENTE_TITULO
				nom.TextSize = 13
				nom.TextColor3 = COLOR_ORO
				nom.Text = item.nombre
				nom.ZIndex = 24
				nom.Parent = fila

				local desc = Instance.new("TextLabel")
				desc.Position = UDim2.fromOffset(88, 34)
				desc.Size = UDim2.new(1, -240, 0, 42)
				desc.BackgroundTransparency = 1
				desc.TextXAlignment = Enum.TextXAlignment.Left
				desc.TextYAlignment = Enum.TextYAlignment.Top
				desc.TextWrapped = true
				desc.Font = FUENTE_CUERPO
				desc.TextSize = 13
				desc.TextColor3 = COLOR_TEXTO
				desc.Text = item.descripcion
				desc.ZIndex = 24
				desc.Parent = fila

				local posee = (item.soloVIP and estadoActual.esVIP)
					or (estadoActual.cosmeticosDesbloqueados and estadoActual.cosmeticosDesbloqueados[item.id] == true)
					or (estadoActual.cosmeticosDesbloqueados and estadoActual.cosmeticosDesbloqueados["pack_leyenda_arrakis"] == true and item.categoria == "Robux")
				local equipado = estadoActual.cosmeticosEquipados and estadoActual.cosmeticosEquipados[item.tipoEfecto] == item.id

				local textoBtn, colorBtn, accion
				if posee then
					accion = "equipar"
					if item.tipoEfecto == "pack" then
						textoBtn = "EN PROPIEDAD"
						colorBtn = Color3.fromRGB(64, 96, 74)
					elseif equipado then
						textoBtn = "EQUIPADO"
						colorBtn = Color3.fromRGB(64, 122, 84)
					else
						textoBtn = "EQUIPAR"
						colorBtn = Color3.fromRGB(84, 114, 78)
					end
				elseif item.soloVIP then
					accion = "comprar"
					textoBtn = "EXCLUSIVO VIP"
					colorBtn = Color3.fromRGB(98, 76, 42)
				elseif item.precio == 0 then
					accion = "comprar"
					textoBtn = "MISION " .. tostring(item.requisitoMisiones or 1)
					colorBtn = Color3.fromRGB(64, 58, 50)
				else
					accion = "comprar"
					textoBtn = tostring(item.precio) .. " R$"
					colorBtn = Color3.fromRGB(162, 98, 46)
				end

				local btnAccion = crearBoton(fila, "Accion" .. item.id, textoBtn, UDim2.fromOffset(136, 38), colorBtn)
				btnAccion.AnchorPoint = Vector2.new(1, 0.5)
				btnAccion.Position = UDim2.new(1, -12, 0.5, 0)
				btnAccion.Font = FUENTE_TITULO
				btnAccion.TextSize = 11
				btnAccion.ZIndex = 24
				btnAccion.MouseButton1Click:Connect(function()
					accionTiendaRemote:FireServer({ accion = accion, itemId = item.id })
				end)
			end
		end
	end

	for idx, f in {
		{ id = "Todos", label = "Todos" },
		{ id = "Robux", label = "Robux" },
		{ id = "Progreso", label = "Progreso" },
		{ id = "VIP", label = "VIP" },
	} do
		local b = crearBoton(filaFiltros, "Filtro" .. f.id, f.label, UDim2.fromOffset(112, 30), Color3.fromRGB(44, 38, 32), idx)
		b.ZIndex = 23
		b.MouseButton1Click:Connect(function()
			filtroTienda = f.id
			reconstruirTienda()
		end)
		botonesFiltro[f.id] = b
	end

	-- =========================================================================
	-- 8) AJUSTES BIEN ORDENADOS Y CENTRADOS (VR SOLO EN ROBLOX VR / QUEST)
	-- =========================================================================
	local modalAjustes, contAjustes = crearModal("ModalAjustes", "A J U S T E S", 480, 386)

	local layoutAjustes = Instance.new("UIListLayout")
	layoutAjustes.SortOrder = Enum.SortOrder.LayoutOrder
	layoutAjustes.Padding = UDim.new(0, 12)
	layoutAjustes.Parent = contAjustes

	-- 1. Modo VR (bloqueado en PC; solo disponible al entrar en Quest)
	local bloqueVR = Instance.new("Frame")
	bloqueVR.LayoutOrder = 1
	bloqueVR.Size = UDim2.new(1, 0, 0, 96)
	bloqueVR.BackgroundColor3 = COLOR_TARJETA
	bloqueVR.ZIndex = 22
	bloqueVR.Parent = contAjustes
	redondear(bloqueVR, 10)
	borde(bloqueVR)

	local lblVR = Instance.new("TextLabel")
	lblVR.Position = UDim2.fromOffset(14, 10)
	lblVR.Size = UDim2.new(1, -28, 0, 34)
	lblVR.BackgroundTransparency = 1
	lblVR.TextWrapped = true
	lblVR.TextXAlignment = Enum.TextXAlignment.Left
	lblVR.Font = FUENTE_CUERPO
	lblVR.TextSize = 13
	lblVR.TextColor3 = COLOR_TEXTO
	lblVR.Text = if opciones.esRobloxVR
		then "Meta Quest detectadas. Activa Modo VR para 1a persona con manos robot:"
		else "Modo PC activo (3a persona). El Modo VR solo esta disponible en Roblox VR (Meta Quest)."
	lblVR.ZIndex = 23
	lblVR.Parent = bloqueVR

	local modoVRActivo = false
	local btnModoVR = crearBoton(
		bloqueVR,
		"ToggleVR",
		if opciones.esRobloxVR then "Modo VR (1a persona): Desactivado" else "Modo VR: Solo en Meta Quest",
		UDim2.new(1, -28, 0, 34),
		if opciones.esRobloxVR then Color3.fromRGB(64, 108, 82) else Color3.fromRGB(62, 56, 52)
	)
	btnModoVR.Position = UDim2.fromOffset(14, 52)
	btnModoVR.ZIndex = 23
	btnModoVR.Active = opciones.esRobloxVR
	btnModoVR.AutoButtonColor = opciones.esRobloxVR

	if opciones.esRobloxVR then
		btnModoVR.MouseButton1Click:Connect(function()
			modoVRActivo = not modoVRActivo
			btnModoVR.Text = modoVRActivo and "Modo VR (1a persona): Activado" or "Modo VR (1a persona): Desactivado"
			btnModoVR.BackgroundColor3 = modoVRActivo and Color3.fromRGB(162, 108, 52) or Color3.fromRGB(64, 108, 82)
			opciones.alCambiarModoVR(modoVRActivo)
		end)
	end

	-- 2. Volumen de musica (ordenado correctamente Silencio -> Bajo -> Normal -> Alto)
	local bloqueMusica = Instance.new("Frame")
	bloqueMusica.LayoutOrder = 2
	bloqueMusica.Size = UDim2.new(1, 0, 0, 72)
	bloqueMusica.BackgroundColor3 = COLOR_TARJETA
	bloqueMusica.ZIndex = 22
	bloqueMusica.Parent = contAjustes
	redondear(bloqueMusica, 10)
	borde(bloqueMusica)

	local lblMusica = Instance.new("TextLabel")
	lblMusica.Position = UDim2.fromOffset(14, 8)
	lblMusica.Size = UDim2.new(1, -28, 0, 20)
	lblMusica.BackgroundTransparency = 1
	lblMusica.TextXAlignment = Enum.TextXAlignment.Left
	lblMusica.Font = FUENTE_TITULO
	lblMusica.TextSize = 11
	lblMusica.TextColor3 = COLOR_ORO
	lblMusica.Text = "MUSICA DE ARRAKIS"
	lblMusica.ZIndex = 23
	lblMusica.Parent = bloqueMusica

	local filaVol = Instance.new("Frame")
	filaVol.Position = UDim2.fromOffset(14, 34)
	filaVol.Size = UDim2.new(1, -28, 0, 28)
	filaVol.BackgroundTransparency = 1
	filaVol.ZIndex = 23
	filaVol.Parent = bloqueMusica

	local layoutVol = Instance.new("UIListLayout")
	layoutVol.FillDirection = Enum.FillDirection.Horizontal
	layoutVol.SortOrder = Enum.SortOrder.LayoutOrder
	layoutVol.Padding = UDim.new(0, 6)
	layoutVol.Parent = filaVol

	local botonesVol: { TextButton } = {}
	for idx, nivel in {
		{ nombre = "Silencio", valor = 0 },
		{ nombre = "Bajo", valor = 0.2 },
		{ nombre = "Normal", valor = 0.35 },
		{ nombre = "Alto", valor = 0.7 },
	} do
		local b = crearBoton(filaVol, "Vol" .. nivel.nombre, nivel.nombre, UDim2.new(0.24, 0, 1, 0), nivel.nombre == "Bajo" and Color3.fromRGB(154, 96, 48) or Color3.fromRGB(52, 46, 40), idx)
		b.ZIndex = 24
		b.MouseButton1Click:Connect(function()
			for _, otro in botonesVol do
				otro.BackgroundColor3 = Color3.fromRGB(52, 46, 40)
			end
			b.BackgroundColor3 = Color3.fromRGB(154, 96, 48)
			opciones.alCambiarVolumen(nivel.valor)
		end)
		table.insert(botonesVol, b)
	end

	-- 3. Acciones ordenadas
	local btnCambiarFaccion = crearBoton(contAjustes, "CambiarFaccion", "Cambiar faccion (elegir asentamiento)", UDim2.new(1, 0, 0, 36), Color3.fromRGB(64, 108, 82), 3)
	btnCambiarFaccion.ZIndex = 23
	btnCambiarFaccion.MouseButton1Click:Connect(function()
		modalAjustes.Visible = false
		overlayInicio.Visible = true
	end)

	local btnAyuda = crearBoton(contAjustes, "AlternarAyuda", "Mostrar / ocultar barra de controles", UDim2.new(1, 0, 0, 34), Color3.fromRGB(56, 48, 40), 4)
	btnAyuda.ZIndex = 23
	btnAyuda.MouseButton1Click:Connect(function()
		ayudaControles.Visible = not ayudaControles.Visible
	end)

	local btnGuardar = crearBoton(contAjustes, "GuardarProgreso", "Guardar progreso ahora (G)", UDim2.new(1, 0, 0, 36), Color3.fromRGB(148, 92, 46), 5)
	btnGuardar.ZIndex = 23
	btnGuardar.MouseButton1Click:Connect(function()
		guardarPartidaRemote:FireServer()
	end)

	-- =========================================================================
	-- 8B) PERSONALIZADOR DE TRAJE SEGUN FACCION (DESTILTRAJE / ARMADURA / OJOS DE IBAD)
	-- =========================================================================
	local modalTraje, contTraje = crearModal("ModalTraje", "V E S T U A R I O   D E   F A C C I O N", 520, 410)

	local subTraje = Instance.new("TextLabel")
	subTraje.Position = UDim2.fromOffset(0, 0)
	subTraje.Size = UDim2.new(1, 0, 0, 24)
	subTraje.BackgroundTransparency = 1
	subTraje.TextXAlignment = Enum.TextXAlignment.Left
	subTraje.Font = FUENTE_CUERPO
	subTraje.TextSize = 14
	subTraje.TextColor3 = COLOR_SUBTEXTO
	subTraje.Text = "Personaliza tu traje segun tu faccion en Arrakis."
	subTraje.ZIndex = 22
	subTraje.Parent = contTraje

	local listaTrajes = Instance.new("Frame")
	listaTrajes.Position = UDim2.fromOffset(0, 32)
	listaTrajes.Size = UDim2.new(1, 0, 0, 224)
	listaTrajes.BackgroundTransparency = 1
	listaTrajes.ZIndex = 22
	listaTrajes.Parent = contTraje

	local layoutTrajes = Instance.new("UIListLayout")
	layoutTrajes.SortOrder = Enum.SortOrder.LayoutOrder
	layoutTrajes.Padding = UDim.new(0, 10)
	layoutTrajes.Parent = listaTrajes

	local btnOjosIbad = crearBoton(contTraje, "ToggleOjosIbad", "Ojos de Ibad (Azul Melange): Desactivado", UDim2.new(1, 0, 0, 38), Color3.fromRGB(46, 62, 76))
	btnOjosIbad.Position = UDim2.fromOffset(0, 268)
	btnOjosIbad.ZIndex = 23
	borde(btnOjosIbad, Color3.fromRGB(84, 186, 255), 1.2, 0.35)
	btnOjosIbad.MouseButton1Click:Connect(function()
		local nuevo = not (estadoActual.ojosIbad == true)
		cambiarTrajeRemote:FireServer({ ojosIbad = nuevo })
	end)

	local btnFaccionDesdeTraje = crearBoton(contTraje, "CambiarFaccionTraje", "Cambiar de faccion para probar otros trajes", UDim2.new(1, 0, 0, 34), Color3.fromRGB(58, 48, 38))
	btnFaccionDesdeTraje.Position = UDim2.fromOffset(0, 314)
	btnFaccionDesdeTraje.ZIndex = 23
	btnFaccionDesdeTraje.MouseButton1Click:Connect(function()
		modalTraje.Visible = false
		overlayInicio.Visible = true
	end)

	local function reconstruirTrajes()
		for _, h in listaTrajes:GetChildren() do
			if h:IsA("Frame") then
				h:Destroy()
			end
		end
		local faccionId = tostring(estadoActual.faccion or "Atreides")
		local infoFac = Config.FaccionPorId[faccionId]
		subTraje.Text = "Faccion actual: " .. (infoFac and infoFac.nombre or faccionId) .. " — elige tu atuendo:"

		local activos = estadoActual.ojosIbad == true
		btnOjosIbad.Text = activos and "Ojos de Ibad (Azul Melange): ACTIVADOS" or "Ojos de Ibad (Azul Melange): Desactivados"
		btnOjosIbad.BackgroundColor3 = activos and Color3.fromRGB(52, 98, 140) or Color3.fromRGB(46, 52, 60)

		local lista = Config.TrajesPorFaccion[faccionId] or Config.TrajesPorFaccion.Atreides
		for idx, t in lista do
			local equipado = estadoActual.trajeId == t.id
			local fila = Instance.new("Frame")
			fila.LayoutOrder = idx
			fila.Size = UDim2.new(1, 0, 0, 66)
			fila.BackgroundColor3 = COLOR_TARJETA
			fila.ZIndex = 23
			fila.Parent = listaTrajes
			redondear(fila, 10)
			borde(fila, equipado and COLOR_ORO or t.acento, equipado and 1.8 or 1.1, equipado and 0.15 or 0.45)

			-- Muestras de color reales del traje (torso + capa + acento)
			for mIdx, col in { t.torso, t.capa, t.acento } do
				local muestra = Instance.new("Frame")
				muestra.Position = UDim2.fromOffset(12 + (mIdx - 1) * 18, 17)
				muestra.Size = UDim2.fromOffset(14, 32)
				muestra.BackgroundColor3 = col
				muestra.BorderSizePixel = 0
				muestra.ZIndex = 24
				muestra.Parent = fila
				redondear(muestra, 4)
			end

			local lblNom = Instance.new("TextLabel")
			lblNom.Position = UDim2.fromOffset(74, 12)
			lblNom.Size = UDim2.new(1, -206, 0, 24)
			lblNom.BackgroundTransparency = 1
			lblNom.TextXAlignment = Enum.TextXAlignment.Left
			lblNom.Font = FUENTE_TITULO
			lblNom.TextSize = 11
			lblNom.TextColor3 = COLOR_ORO
			lblNom.Text = string.upper(t.nombre)
			lblNom.ZIndex = 24
			lblNom.Parent = fila

			local lblSub = Instance.new("TextLabel")
			lblSub.Position = UDim2.fromOffset(74, 36)
			lblSub.Size = UDim2.new(1, -206, 0, 20)
			lblSub.BackgroundTransparency = 1
			lblSub.TextXAlignment = Enum.TextXAlignment.Left
			lblSub.Font = FUENTE_CUERPO
			lblSub.TextSize = 13
			lblSub.TextColor3 = COLOR_SUBTEXTO
			lblSub.Text = "Incluye capa del desierto, mochila y escudo de faccion"
			lblSub.ZIndex = 24
			lblSub.Parent = fila

			local btnEq = crearBoton(
				fila,
				"Equipar_" .. t.id,
				equipado and "EQUIPADO" or "EQUIPAR",
				UDim2.fromOffset(112, 34),
				equipado and Color3.fromRGB(64, 108, 82) or Color3.fromRGB(148, 92, 46)
			)
			btnEq.AnchorPoint = Vector2.new(1, 0.5)
			btnEq.Position = UDim2.new(1, -12, 0.5, 0)
			btnEq.Font = FUENTE_TITULO
			btnEq.TextSize = 11
			btnEq.ZIndex = 24
			btnEq.MouseButton1Click:Connect(function()
				cambiarTrajeRemote:FireServer({ trajeId = t.id })
			end)
		end
	end

	-- Conexiones barra superior derecha
	btnMapa.MouseButton1Click:Connect(function()
		reconstruirMapa()
		abrirSoloModal(modalMapa)
	end)
	btnTraje.MouseButton1Click:Connect(function()
		reconstruirTrajes()
		abrirSoloModal(modalTraje)
	end)
	btnTienda.MouseButton1Click:Connect(function()
		reconstruirTienda()
		abrirSoloModal(modalTienda)
	end)
	btnAjustes.MouseButton1Click:Connect(function()
		abrirSoloModal(modalAjustes)
	end)

	-- =========================================================================
	-- 9) OYENTES DEL SERVIDOR
	-- =========================================================================
	estadoRemote.OnClientEvent:Connect(function(estado)
		if type(estado) ~= "table" then
			return
		end
		estadoActual = estado
		local infoLugar = Config.LugaresInfo[estado.lugar]
		local nombreLugar = infoLugar and infoLugar.nombre or tostring(estado.lugar or "Arrakeen")
		if estado.esVIP then
			nombreLugar = "[VIP] " .. nombreLugar
		end
		tituloLugar.Text = string.upper(nombreLugar)

		local infoFaccion = Config.FaccionPorId[estado.faccion]
		insigniaFaccion.Text = string.upper(estado.faccion or "Atreides")
		insigniaFaccion.BackgroundColor3 = apagar(infoFaccion and infoFaccion.color or Color3.fromRGB(64, 108, 82), 0.5)

		if estado.mision then
			textoMision.Text = string.format(
				"Mision %d/%d — %s\n%s",
				estado.mision.numero,
				estado.totalMisiones or 10,
				estado.mision.titulo,
				estado.mision.descripcion
			)
		else
			textoMision.Text = "Campana completada. Explora libremente todo Arrakis."
		end

		if modalTienda.Visible then
			reconstruirTienda()
		end
		if modalMapa.Visible then
			reconstruirMapa()
		end
		if modalTraje.Visible then
			reconstruirTrajes()
		end
	end)

	estadoVueloRemote.OnClientEvent:Connect(function(datos)
		if type(datos) ~= "table" then
			return
		end
		if datos.activo then
			bannerVuelo.Text = tostring(datos.texto or "MODO VUELO ACTIVO")
			bannerVuelo.Visible = true
		else
			bannerVuelo.Visible = false
		end
	end)

	dialogoRemote.OnClientEvent:Connect(function(datos)
		if type(datos) ~= "table" then
			return
		end
		local cabecera = tostring(datos.nombre or "Habitante de Arrakis") .. " · " .. tostring(datos.faccion or "Arrakis")
		mostrarMensaje(cabecera, tostring(datos.texto or ""), 9)
	end)

	notificacionRemote.OnClientEvent:Connect(function(datos)
		if type(datos) ~= "table" then
			return
		end
		mostrarMensaje(tostring(datos.titulo or "Arrakis"), tostring(datos.texto or ""), 6.5)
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
			then Color3.fromRGB(150, 56, 38)
			else COLOR_OCRE
		etiquetaGusano.Text = "RITMO EN LA ARENA  ·  " .. tostring(nivel) .. "%"
		if nivel >= 55 and manos and manos.modoVR and manos.esVR then
			manos.vibrar("Left", 0.35, 0.08)
			manos.vibrar("Right", 0.35, 0.08)
		end
	end)

	-- =========================================================================
	-- 10) ACABADO DUNE: escuadras en los paneles y escala segun pantalla / VR
	-- =========================================================================
	insigniaFaccion.TextSize = 10
	insigniaFaccion.BackgroundTransparency = 0.25
	borde(insigniaFaccion, COLOR_ORO, 1, 0.55)

	for _, panel in { panelEstado, cajaDialogo, bannerVuelo, cajaInicio } do
		esquinas(panel, 14)
	end
	for _, m in modales do
		esquinas(m, 16)
	end
	for _, card in filaTarjetas:GetChildren() do
		if card:IsA("Frame") then
			esquinas(card, 10, COLOR_BORDE)
		end
	end
	ayudaControles.BackgroundTransparency = 0.45
	ayudaControles.TextSize = 12
	ayudaControles.Size = UDim2.fromOffset(760, 26)

	-- Cada bloque escala desde su propia esquina de anclaje: en pantallas pequenas
	-- no se sale, y en Quest (panel VR de Roblox, a distancia fija de los ojos)
	-- se agranda para que los botones sean faciles de apuntar con el mando.
	local escalables: { GuiObject } = { panelEstado, barraSuperior, barraGusano, cajaDialogo, ayudaControles, bannerVuelo, cajaInicio }
	for _, m in modales do
		table.insert(escalables, m)
	end
	local escalas: { UIScale } = {}
	for _, obj in escalables do
		local s = Instance.new("UIScale")
		s.Parent = obj
		table.insert(escalas, s)
	end
	local function ajustarEscala()
		local cam = workspace.CurrentCamera
		if not cam then
			return
		end
		local vp = cam.ViewportSize
		local valor = math.min(vp.X / 1366, vp.Y / 768)
		if opciones.esRobloxVR then
			valor = math.max(valor, 1.15)
		end
		valor = math.clamp(valor, 0.62, 1.3)
		for _, s in escalas do
			s.Scale = valor
		end
	end
	ajustarEscala()
	local conexionCamara: RBXScriptConnection? = nil
	local function vigilarCamara()
		if conexionCamara then
			conexionCamara:Disconnect()
		end
		local cam = workspace.CurrentCamera
		if cam then
			conexionCamara = cam:GetPropertyChangedSignal("ViewportSize"):Connect(ajustarEscala)
		end
		ajustarEscala()
	end
	vigilarCamara()
	workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(vigilarCamara)

	-- Temblor del suelo al acercarse el gusano (camara en PC, solo mandos en VR)
	TemblorGusano.start(manos)
	-- Tormenta de Coriolis (la decide el servidor; aqui solo se pinta)
	TormentaCliente.start()

	pedirEstadoRemote:FireServer()
end

return InterfazDune
