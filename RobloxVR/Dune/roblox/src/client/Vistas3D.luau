-- Generador de vistas 3D en vivo (ViewportFrame) para facciones y objetos de la Tienda de Dune.
local Vistas3D = {}

local function nuevaParte(modelo: Model, tam: Vector3, cf: CFrame, col: Color3, mat: Enum.Material, forma: Enum.PartType?): Part
	local p = Instance.new("Part")
	p.Size = tam
	p.CFrame = cf
	p.Color = col
	p.Material = mat
	p.Shape = forma or Enum.PartType.Block
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = modelo
	return p
end

local function crearViewportBase(padre: Instance, tamano: UDim2, posicion: UDim2, zIndex: number, colorFondo: Color3): (ViewportFrame, WorldModel, Camera)
	local vp = Instance.new("ViewportFrame")
	vp.Size = tamano
	vp.Position = posicion
	vp.BackgroundColor3 = colorFondo
	vp.BackgroundTransparency = 0.08
	vp.BorderSizePixel = 0
	vp.Ambient = Color3.fromRGB(165, 145, 118)
	vp.LightColor = Color3.fromRGB(255, 224, 174)
	vp.LightDirection = Vector3.new(-1, -1, -0.7)
	vp.ZIndex = zIndex
	vp.Parent = padre

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = vp

	local world = Instance.new("WorldModel")
	world.Parent = vp

	local cam = Instance.new("Camera")
	cam.FieldOfView = 36
	cam.Parent = vp
	vp.CurrentCamera = cam

	return vp, world, cam
end

-- Vista 3D del emblema de cada faccion en la pantalla de seleccion inicial.
function Vistas3D.crearEmblemaFaccion(padre: Instance, faccionId: string, tamano: UDim2, posicion: UDim2, zIndex: number): ViewportFrame
	local vp, world, cam = crearViewportBase(padre, tamano, posicion, zIndex, Color3.fromRGB(20, 16, 13))
	local m = Instance.new("Model")
	m.Parent = world

	local bronce = Color3.fromRGB(178, 132, 68)
	local piedra = Color3.fromRGB(132, 112, 86)

	if faccionId == "Fremen" then
		-- Crys ceremonial + cristal azul de especia sobre roca del desierto
		nuevaParte(m, Vector3.new(0.5, 3.2, 3.2), CFrame.new(0, -1.2, 0) * CFrame.Angles(0, 0, math.rad(90)), piedra, Enum.Material.Rock, Enum.PartType.Cylinder)
		nuevaParte(m, Vector3.new(0.28, 2.6, 0.55), CFrame.new(-0.3, 0.3, 0) * CFrame.Angles(0, 0, math.rad(-14)), Color3.fromRGB(224, 218, 200), Enum.Material.SmoothPlastic)
		nuevaParte(m, Vector3.new(0.42, 0.85, 0.42), CFrame.new(-0.62, -0.9, 0) * CFrame.Angles(0, 0, math.rad(-14)), Color3.fromRGB(78, 56, 38), Enum.Material.Wood)
		nuevaParte(m, Vector3.new(0.9, 1.8, 0.9), CFrame.new(0.75, -0.1, 0.1) * CFrame.Angles(math.rad(12), math.rad(30), math.rad(14)), Color3.fromRGB(74, 182, 255), Enum.Material.Neon)
	elseif faccionId == "Atreides" then
		-- Escudo verde-dorado de la Casa Atreides con alas estilizadas
		nuevaParte(m, Vector3.new(2.2, 2.7, 0.38), CFrame.new(0, 0, 0), Color3.fromRGB(58, 98, 74), Enum.Material.Metal)
		nuevaParte(m, Vector3.new(2.45, 0.22, 0.46), CFrame.new(0, 1.32, 0), bronce, Enum.Material.Metal)
		nuevaParte(m, Vector3.new(1.5, 0.42, 0.45), CFrame.new(-1.1, 0.3, 0.1) * CFrame.Angles(0, 0, math.rad(28)), bronce, Enum.Material.Metal)
		nuevaParte(m, Vector3.new(1.5, 0.42, 0.45), CFrame.new(1.1, 0.3, 0.1) * CFrame.Angles(0, 0, math.rad(-28)), bronce, Enum.Material.Metal)
		nuevaParte(m, Vector3.new(0.65, 1.4, 0.48), CFrame.new(0, 0.1, 0.12), Color3.fromRGB(238, 198, 112), Enum.Material.Neon)
	else
		-- Bastion industrial Harkonnen con nucleo de forja naranja
		nuevaParte(m, Vector3.new(2.6, 0.7, 2.6), CFrame.new(0, -1.1, 0), Color3.fromRGB(40, 38, 38), Enum.Material.Metal)
		nuevaParte(m, Vector3.new(0.75, 2.6, 0.75), CFrame.new(-0.75, 0.3, 0), Color3.fromRGB(48, 44, 44), Enum.Material.Metal)
		nuevaParte(m, Vector3.new(0.75, 3.0, 0.75), CFrame.new(0.75, 0.5, 0), Color3.fromRGB(48, 44, 44), Enum.Material.Metal)
		nuevaParte(m, Vector3.new(1.1, 1.6, 1.1), CFrame.new(0, -0.1, 0.25) * CFrame.Angles(0, math.rad(45), 0), Color3.fromRGB(245, 126, 48), Enum.Material.Neon)
	end

	cam.CFrame = CFrame.lookAt(Vector3.new(0.8, 0.6, 5.4), Vector3.new(0, 0, 0))
	return vp
end

-- Vista 3D de un objeto de la Tienda (farol, capa, cristal/aura o pack imperial).
function Vistas3D.crearPreviewObjeto(padre: Instance, tipo: string, color: Color3, tamano: UDim2, posicion: UDim2, zIndex: number): ViewportFrame
	local vp, world, cam = crearViewportBase(padre, tamano, posicion, zIndex, Color3.fromRGB(22, 18, 15))
	local m = Instance.new("Model")
	m.Parent = world

	local metal = Color3.fromRGB(68, 56, 44)

	if tipo == "farol" then
		nuevaParte(m, Vector3.new(1.3, 0.28, 1.3), CFrame.new(0, -1.0, 0), metal, Enum.Material.Metal)
		nuevaParte(m, Vector3.new(1.3, 0.28, 1.3), CFrame.new(0, 1.0, 0), metal, Enum.Material.Metal)
		nuevaParte(m, Vector3.new(0.95, 1.65, 0.95), CFrame.new(0, 0, 0), color, Enum.Material.Neon)
		nuevaParte(m, Vector3.new(0.18, 2.0, 0.18), CFrame.new(-0.62, 0, 0.62), metal, Enum.Material.Metal)
		nuevaParte(m, Vector3.new(0.18, 2.0, 0.18), CFrame.new(0.62, 0, 0.62), metal, Enum.Material.Metal)
	elseif tipo == "capa" then
		nuevaParte(m, Vector3.new(1.85, 2.4, 0.25), CFrame.new(0, -0.1, 0) * CFrame.Angles(math.rad(10), 0, 0), color, Enum.Material.Fabric)
		nuevaParte(m, Vector3.new(2.05, 0.36, 0.48), CFrame.new(0, 1.08, 0.08), Color3.fromRGB(186, 138, 72), Enum.Material.Metal)
	elseif tipo == "cristal" then
		nuevaParte(m, Vector3.new(0.85, 2.1, 0.85), CFrame.new(0, 0, 0) * CFrame.Angles(math.rad(12), math.rad(35), math.rad(-10)), color, Enum.Material.Neon)
		nuevaParte(m, Vector3.new(0.55, 1.35, 0.55), CFrame.new(-0.65, -0.35, 0.2) * CFrame.Angles(math.rad(-14), math.rad(15), math.rad(22)), color:Lerp(Color3.new(1, 1, 1), 0.2), Enum.Material.Neon)
		nuevaParte(m, Vector3.new(0.5, 1.1, 0.5), CFrame.new(0.62, -0.45, -0.1) * CFrame.Angles(math.rad(18), math.rad(50), math.rad(-18)), color, Enum.Material.Neon)
	else
		-- Pack imperial: cofre dorado + cristal de especia + insignia
		nuevaParte(m, Vector3.new(2.1, 1.25, 1.4), CFrame.new(0, -0.45, 0), Color3.fromRGB(142, 92, 46), Enum.Material.Metal)
		nuevaParte(m, Vector3.new(2.2, 0.26, 1.5), CFrame.new(0, 0.24, 0), Color3.fromRGB(224, 178, 86), Enum.Material.Metal)
		nuevaParte(m, Vector3.new(0.75, 1.35, 0.75), CFrame.new(0, 0.95, 0) * CFrame.Angles(0, math.rad(45), 0), color, Enum.Material.Neon)
	end

	cam.CFrame = CFrame.lookAt(Vector3.new(1.5, 0.85, 4.4), Vector3.new(0, 0, 0))
	return vp
end

return Vistas3D
