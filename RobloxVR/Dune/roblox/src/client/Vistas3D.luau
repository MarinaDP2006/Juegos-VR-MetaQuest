-- Emblemas geometricos cinematograficos estilo Dune (Denis Villeneuve) para facciones y Tienda, sin bloques toscos.
local Vistas3D = {}

local function redondear(inst: Instance, radio: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radio)
	c.Parent = inst
end

local function borde(inst: Instance, color: Color3, grosor: number, transp: number?)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = grosor
	s.Transparency = transp or 0.25
	s.Parent = inst
end

local function degradado(inst: Instance, c1: Color3, c2: Color3, rot: number?)
	local g = Instance.new("UIGradient")
	g.Rotation = rot or 90
	g.Color = ColorSequence.new(c1, c2)
	g.Parent = inst
end

-- Banner minimalista y elegante de cada Casa/Faccion (estetica cinematografica Dune).
function Vistas3D.crearEmblemaFaccion(padre: Instance, faccionId: string, tamano: UDim2, posicion: UDim2, zIndex: number): Frame
	local marco = Instance.new("Frame")
	marco.Size = tamano
	marco.Position = posicion
	marco.BackgroundColor3 = Color3.fromRGB(22, 18, 14)
	marco.ClipsDescendants = true
	marco.ZIndex = zIndex
	marco.Parent = padre
	redondear(marco, 10)

	local c1, c2, acento, simbolo, lema
	if faccionId == "Fremen" then
		c1, c2 = Color3.fromRGB(76, 52, 26), Color3.fromRGB(18, 14, 10)
		acento = Color3.fromRGB(92, 198, 255)
		simbolo = "◈"
		lema = "SIETCH TABR"
	elseif faccionId == "Atreides" then
		c1, c2 = Color3.fromRGB(28, 56, 40), Color3.fromRGB(14, 18, 14)
		acento = Color3.fromRGB(234, 198, 114)
		simbolo = "❖"
		lema = "ARRAKEEN"
	else
		c1, c2 = Color3.fromRGB(64, 24, 20), Color3.fromRGB(16, 12, 12)
		acento = Color3.fromRGB(244, 128, 56)
		simbolo = "◆"
		lema = "CARTHAG"
	end

	degradado(marco, c1, c2, 135)
	borde(marco, acento, 1.2, 0.45)

	-- Anillo orbital estilo Dune
	local anillo = Instance.new("Frame")
	anillo.AnchorPoint = Vector2.new(0.5, 0.5)
	anillo.Position = UDim2.fromScale(0.5, 0.44)
	anillo.Size = UDim2.fromOffset(64, 64)
	anillo.BackgroundTransparency = 1
	anillo.ZIndex = zIndex + 1
	anillo.Parent = marco
	redondear(anillo, 999)
	borde(anillo, acento, 1.8, 0.2)

	local glifo = Instance.new("TextLabel")
	glifo.AnchorPoint = Vector2.new(0.5, 0.5)
	glifo.Position = UDim2.fromScale(0.5, 0.44)
	glifo.Size = UDim2.fromOffset(60, 60)
	glifo.BackgroundTransparency = 1
	glifo.Font = Enum.Font.Michroma
	glifo.TextSize = 28
	glifo.TextColor3 = acento
	glifo.Text = simbolo
	glifo.ZIndex = zIndex + 2
	glifo.Parent = marco

	local pie = Instance.new("TextLabel")
	pie.AnchorPoint = Vector2.new(0.5, 1)
	pie.Position = UDim2.new(0.5, 0, 1, -8)
	pie.Size = UDim2.new(1, -16, 0, 18)
	pie.BackgroundTransparency = 1
	pie.Font = Enum.Font.Michroma
	pie.TextSize = 10
	pie.TextColor3 = Color3.fromRGB(238, 224, 198)
	pie.TextTransparency = 0.2
	pie.Text = lema
	pie.ZIndex = zIndex + 2
	pie.Parent = marco

	return marco
end

-- Insignia estilizada y luminosa para cada articulo de la Tienda.
function Vistas3D.crearPreviewObjeto(padre: Instance, tipo: string, color: Color3, tamano: UDim2, posicion: UDim2, zIndex: number): Frame
	local marco = Instance.new("Frame")
	marco.Size = tamano
	marco.Position = posicion
	marco.BackgroundColor3 = color:Lerp(Color3.fromRGB(16, 12, 10), 0.72)
	marco.ZIndex = zIndex
	marco.Parent = padre
	redondear(marco, 10)
	borde(marco, color, 1.5, 0.25)
	degradado(marco, color:Lerp(Color3.fromRGB(28, 22, 16), 0.55), Color3.fromRGB(16, 13, 10), 135)

	local iconoTexto = if tipo == "farol"
		then "☀"
		elseif tipo == "capa" then "❖"
		elseif tipo == "cristal" then "✦"
		else "★"

	local glifo = Instance.new("TextLabel")
	glifo.Size = UDim2.fromScale(1, 1)
	glifo.BackgroundTransparency = 1
	glifo.Font = Enum.Font.Michroma
	glifo.TextSize = 26
	glifo.TextColor3 = color:Lerp(Color3.new(1, 1, 1), 0.25)
	glifo.Text = iconoTexto
	glifo.ZIndex = zIndex + 1
	glifo.Parent = marco

	return marco
end

return Vistas3D
