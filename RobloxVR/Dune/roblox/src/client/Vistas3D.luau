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

local function piezaIcono(padre: Instance, nombre: string, x: number, y: number, ancho: number, alto: number, color: Color3, zIndex: number, rotacion: number?)
	local pieza = Instance.new("Frame")
	pieza.Name = nombre
	pieza.AnchorPoint = Vector2.new(0.5, 0.5)
	pieza.Position = UDim2.fromScale(x, y)
	pieza.Size = UDim2.fromScale(ancho, alto)
	pieza.BackgroundColor3 = color
	pieza.BorderSizePixel = 0
	pieza.Rotation = rotacion or 0
	pieza.ZIndex = zIndex
	pieza.Parent = padre
	redondear(pieza, 999)
	return pieza
end

local function contornoIcono(padre: Instance, nombre: string, x: number, y: number, ancho: number, alto: number, color: Color3, zIndex: number, rotacion: number?)
	local pieza = piezaIcono(padre, nombre, x, y, ancho, alto, color, zIndex, rotacion)
	pieza.BackgroundTransparency = 1
	borde(pieza, color, 1.2, 0.06)
	return pieza
end

-- Iconos vectoriales originales; solo viven dentro de la interfaz, no son calcomanias del mundo.
function Vistas3D.crearIconoInterfaz(
	padre: Instance,
	tipo: string,
	color: Color3,
	tamano: UDim2,
	posicion: UDim2,
	zIndex: number
): Frame
	local icono = Instance.new("Frame")
	icono.Name = "Icono" .. tipo
	icono.Size = tamano
	icono.Position = posicion
	icono.BackgroundTransparency = 1
	icono.BorderSizePixel = 0
	icono.ZIndex = zIndex
	icono.Parent = padre

	local function linea(nombre: string, x: number, y: number, largo: number, grosor: number, angulo: number)
		return piezaIcono(icono, nombre, x, y, largo, grosor, color, zIndex + 1, angulo)
	end

	local function anillo(nombre: string, x: number, y: number, diametro: number)
		return contornoIcono(icono, nombre, x, y, diametro, diametro, color, zIndex + 1)
	end

	local function rectangulo(nombre: string, x: number, y: number, ancho: number, alto: number, radio: number?)
		local pieza = contornoIcono(icono, nombre, x, y, ancho, alto, color, zIndex + 1)
		if radio then
			redondear(pieza, radio)
		end
		return pieza
	end

	if tipo == "mapa" then
		anillo("AroBrújula", 0.5, 0.5, 0.68)
		linea("Norte", 0.5, 0.13, 0.05, 0.16, 0)
		linea("Sur", 0.5, 0.87, 0.05, 0.16, 0)
		linea("Este", 0.87, 0.5, 0.05, 0.16, 90)
		linea("Oeste", 0.13, 0.5, 0.05, 0.16, 90)
		linea("Aguja", 0.5, 0.5, 0.5, 0.08, -45)
		piezaIcono(icono, "CentroBrújula", 0.5, 0.5, 0.14, 0.14, color, zIndex + 2, 45)
	elseif tipo == "traje" then
		rectangulo("Coraza", 0.5, 0.57, 0.44, 0.5)
		linea("HombroIzq", 0.31, 0.31, 0.33, 0.07, 32)
		linea("HombroDer", 0.69, 0.31, 0.33, 0.07, -32)
		linea("Cinturón", 0.5, 0.72, 0.46, 0.07, 0)
		linea("Cuello", 0.5, 0.27, 0.2, 0.06, 0)
	elseif tipo == "tienda" then
		linea("Dintel", 0.5, 0.3, 0.78, 0.07, 0)
		linea("Techo", 0.5, 0.18, 0.7, 0.07, 0)
		rectangulo("Fachada", 0.5, 0.61, 0.62, 0.48)
		for i = 1, 3 do
			linea("Toldo" .. i, 0.28 + i * 0.11, 0.39, 0.045, 0.19, 0)
		end
		linea("Mostrador", 0.5, 0.68, 0.5, 0.06, 0)
	elseif tipo == "ajustes" then
		anillo("Núcleo", 0.5, 0.5, 0.34)
		for i = 0, 7 do
			local angulo = math.rad(i * 45)
			local x = 0.5 + math.cos(angulo) * 0.38
			local y = 0.5 + math.sin(angulo) * 0.38
			linea("Diente" .. i, x, y, 0.18, 0.07, i * 45)
		end
	elseif tipo == "mision" then
		anillo("ObjetivoExterior", 0.5, 0.5, 0.78)
		anillo("ObjetivoInterior", 0.5, 0.5, 0.44)
		piezaIcono(icono, "CentroObjetivo", 0.5, 0.5, 0.14, 0.14, color, zIndex + 2)
	elseif tipo == "arma" then
		linea("Hoja", 0.5, 0.5, 0.76, 0.07, -45)
		linea("Guarda", 0.34, 0.66, 0.25, 0.07, 45)
		linea("Empuñadura", 0.23, 0.77, 0.2, 0.09, -45)
		linea("SegundaHoja", 0.56, 0.47, 0.45, 0.045, 42)
	elseif tipo == "personaje" then
		anillo("Cabeza", 0.5, 0.27, 0.28)
		linea("Hombros", 0.5, 0.67, 0.74, 0.07, 0)
		linea("TorsoIzq", 0.34, 0.53, 0.32, 0.07, 58)
		linea("TorsoDer", 0.66, 0.53, 0.32, 0.07, -58)
	elseif tipo == "cristal" then
		contornoIcono(icono, "CristalMelange", 0.5, 0.47, 0.48, 0.48, color, zIndex + 1, 45)
		linea("AristaCentral", 0.5, 0.48, 0.54, 0.045, 90)
		linea("BaseCristal", 0.5, 0.8, 0.48, 0.055, 0)
	elseif tipo == "linterna" then
		linea("AsaFarol", 0.5, 0.18, 0.34, 0.06, 0)
		linea("AsaLateralIzq", 0.34, 0.24, 0.19, 0.06, 90)
		linea("AsaLateralDer", 0.66, 0.24, 0.19, 0.06, 90)
		rectangulo("CristalFarol", 0.5, 0.53, 0.36, 0.48)
		linea("BaseFarol", 0.5, 0.8, 0.48, 0.07, 0)
		linea("RayoIzq", 0.18, 0.5, 0.16, 0.045, 0)
		linea("RayoDer", 0.82, 0.5, 0.16, 0.045, 0)
	elseif tipo == "capa" then
		linea("HombroCapa", 0.5, 0.23, 0.46, 0.07, 0)
		linea("BordeIzqCapa", 0.31, 0.53, 0.66, 0.06, 58)
		linea("BordeDerCapa", 0.69, 0.53, 0.66, 0.06, -58)
		linea("Dobladillo", 0.5, 0.82, 0.58, 0.07, 0)
	elseif tipo == "pack" then
		contornoIcono(icono, "SelloPack", 0.5, 0.5, 0.46, 0.46, color, zIndex + 1, 45)
		piezaIcono(icono, "PuntoPack1", 0.35, 0.38, 0.12, 0.12, color, zIndex + 2)
		piezaIcono(icono, "PuntoPack2", 0.65, 0.38, 0.12, 0.12, color, zIndex + 2)
		piezaIcono(icono, "PuntoPack3", 0.5, 0.65, 0.12, 0.12, color, zIndex + 2)
	elseif tipo == "duna" then
		linea("OlaAltaIzq", 0.31, 0.35, 0.42, 0.055, -18)
		linea("OlaAltaDer", 0.69, 0.35, 0.42, 0.055, 18)
		linea("OlaMediaIzq", 0.31, 0.55, 0.42, 0.055, -18)
		linea("OlaMediaDer", 0.69, 0.55, 0.42, 0.055, 18)
		linea("OlaBajaIzq", 0.31, 0.75, 0.42, 0.055, -18)
		linea("OlaBajaDer", 0.69, 0.75, 0.42, 0.055, 18)
	elseif tipo == "ciudad" then
		rectangulo("TorreIzq", 0.26, 0.59, 0.22, 0.48)
		rectangulo("TorreCentro", 0.5, 0.47, 0.24, 0.72)
		rectangulo("TorreDer", 0.75, 0.62, 0.2, 0.42)
		linea("BaseCiudad", 0.5, 0.86, 0.78, 0.06, 0)
	elseif tipo == "caverna" then
		linea("ArcoIzq", 0.34, 0.49, 0.58, 0.06, 54)
		linea("ArcoDer", 0.66, 0.49, 0.58, 0.06, -54)
		linea("Umbral", 0.5, 0.78, 0.52, 0.07, 0)
		anillo("Entrada", 0.5, 0.62, 0.26)
	elseif tipo == "canon" then
		linea("CrestaIzqA", 0.28, 0.54, 0.4, 0.06, -50)
		linea("CrestaIzqB", 0.42, 0.5, 0.36, 0.06, 50)
		linea("CrestaDerA", 0.6, 0.56, 0.32, 0.06, -48)
		linea("CrestaDerB", 0.73, 0.5, 0.34, 0.06, 48)
		linea("Estrato", 0.5, 0.82, 0.72, 0.055, 0)
	elseif tipo == "refugio" then
		linea("TechoRefugioIzq", 0.35, 0.39, 0.48, 0.07, 45)
		linea("TechoRefugioDer", 0.65, 0.39, 0.48, 0.07, -45)
		linea("BaseRefugio", 0.5, 0.72, 0.6, 0.07, 0)
		linea("EntradaRefugio", 0.5, 0.61, 0.22, 0.06, 90)
	elseif tipo == "nave" then
		linea("Fuselaje", 0.5, 0.5, 0.68, 0.09, 90)
		linea("AlaIzq", 0.34, 0.48, 0.42, 0.065, 25)
		linea("AlaDer", 0.66, 0.48, 0.42, 0.065, -25)
		linea("Cola", 0.5, 0.82, 0.3, 0.065, 0)
	elseif tipo == "forja" then
		rectangulo("Horno", 0.5, 0.53, 0.62, 0.62)
		linea("BocaHorno", 0.5, 0.67, 0.34, 0.11, 0)
		linea("BrasaIzq", 0.39, 0.81, 0.18, 0.05, -55)
		linea("BrasaDer", 0.61, 0.81, 0.18, 0.05, 55)
	elseif tipo == "martillo" then
		linea("MangoMartillo", 0.5, 0.59, 0.72, 0.07, 90)
		linea("CabezaMartillo", 0.5, 0.24, 0.52, 0.13, 0)
		linea("AnilloMartillo", 0.5, 0.83, 0.3, 0.06, 0)
	elseif tipo == "escudo" then
		contornoIcono(icono, "PlacaEscudo", 0.5, 0.49, 0.54, 0.54, color, zIndex + 1, 45)
		linea("EjeEscudo", 0.5, 0.51, 0.44, 0.055, 90)
		linea("FajaEscudo", 0.5, 0.49, 0.38, 0.055, 0)
	else
		anillo("Marca", 0.5, 0.5, 0.68)
		piezaIcono(icono, "CentroMarca", 0.5, 0.5, 0.2, 0.2, color, zIndex + 2, 45)
	end

	return icono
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

	local c1, c2, acento, tipoIcono, lema
	if faccionId == "Fremen" then
		c1, c2 = Color3.fromRGB(76, 52, 26), Color3.fromRGB(18, 14, 10)
		acento = Color3.fromRGB(92, 198, 255)
		tipoIcono = "duna"
		lema = "SIETCH TABR"
	elseif faccionId == "Atreides" then
		c1, c2 = Color3.fromRGB(28, 56, 40), Color3.fromRGB(14, 18, 14)
		acento = Color3.fromRGB(234, 198, 114)
		tipoIcono = "escudo"
		lema = "ARRAKEEN"
	else
		c1, c2 = Color3.fromRGB(64, 24, 20), Color3.fromRGB(16, 12, 12)
		acento = Color3.fromRGB(244, 128, 56)
		tipoIcono = "forja"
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

	Vistas3D.crearIconoInterfaz(
		marco,
		tipoIcono,
		acento,
		UDim2.fromOffset(48, 48),
		UDim2.new(0.5, -24, 0.44, -24),
		zIndex + 2
	)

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

	local icono = if tipo == "farol"
		then "linterna"
		elseif tipo == "capa" then "capa"
		elseif tipo == "cristal" then "cristal"
		else "pack"
	Vistas3D.crearIconoInterfaz(
		marco,
		icono,
		color:Lerp(Color3.new(1, 1, 1), 0.25),
		UDim2.fromScale(0.72, 0.72),
		UDim2.fromScale(0.14, 0.14),
		zIndex + 1
	)

	return marco
end

return Vistas3D
