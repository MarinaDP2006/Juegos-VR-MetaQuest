-- Trajes 3D completos de Dune ajustados al avatar real (R15, Rthro hombre/mujer y R6):
-- Destiltraje Fremen (peto con costillas/valvula, mochila, tubos pegados, mascarilla inferior, capucha, guantes y botas),
-- Uniforme Atreides (guerrera verde oscuro, halcon 3D, hombreras curvas, capa fluida) y Coraza Harkonnen negra.
local TrajeDune = {}

local ATRIBUTO = "PiezaTrajeDune"
local PREFIJO_OJO = "OjoIbad"

export type Colores = {
	torso: Color3,
	piernas: Color3,
	capa: Color3,
	acento: Color3,
}

export type OpcionesTraje = {
	conCapucha: boolean?,
	estiloEspecial: string?,
	ojosIbad: boolean?,
}

local function configurarPieza(p: BasePart, personaje: Model, padre: BasePart)
	p.Anchored = false
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Massless = true
	p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p:SetAttribute(ATRIBUTO, true)
	p.Parent = personaje

	local w = Instance.new("WeldConstraint")
	w.Part0 = padre
	w.Part1 = p
	w.Parent = p
end

local function piezaSoldada(
	personaje: Model,
	extremidad: BasePart,
	nombre: string,
	forma: Enum.PartType,
	tamano: Vector3,
	offsetCF: CFrame,
	color: Color3,
	material: Enum.Material,
	transparencia: number?
): Part
	local p = Instance.new("Part")
	p.Name = nombre
	p.Shape = forma
	p.Size = tamano
	p.Color = color
	p.Material = material
	p.Transparency = transparencia or 0
	p.CFrame = extremidad.CFrame * offsetCF
	configurarPieza(p, personaje, extremidad)
	return p
end

local function redondearPieza(p: BasePart)
	local m = Instance.new("SpecialMesh")
	m.MeshType = Enum.MeshType.Sphere
	m.Parent = p
end

local function tuboSoldado(
	personaje: Model,
	extremidad: BasePart,
	nombre: string,
	desdeLocal: Vector3,
	hastaLocal: Vector3,
	grosor: number,
	color: Color3
)
	local a = (extremidad.CFrame * CFrame.new(desdeLocal)).Position
	local b = (extremidad.CFrame * CFrame.new(hastaLocal)).Position
	local largo = (b - a).Magnitude
	if largo < 0.03 then
		return
	end
	local cfMundo = CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.rad(90), 0)
	local offsetLocal = extremidad.CFrame:ToObjectSpace(cfMundo)
	piezaSoldada(personaje, extremidad, nombre, Enum.PartType.Cylinder, Vector3.new(largo, grosor, grosor), offsetLocal, color, Enum.Material.Rubber)
end

-- Ancho real de cabeza (en R6 clasico Head.Size es 2x1x1 aunque la cara mida ~1.15).
local function medidasCabeza(cabeza: BasePart): (number, number, number)
	local hx = if cabeza.Size.X > cabeza.Size.Z * 1.55 then cabeza.Size.Z * 1.15 else cabeza.Size.X
	return hx, cabeza.Size.Y, cabeza.Size.Z
end

local function planoFacial(cabeza: BasePart): (number, number, number, number)
	local hx, hy, hz = medidasCabeza(cabeza)
	local faceAtt = cabeza:FindFirstChild("FaceFrontAttachment") :: Attachment?
	local yCara = if faceAtt then faceAtt.Position.Y else 0
	local zCara = if faceAtt then faceAtt.Position.Z else -(hz * 0.44)
	return hx, hy, yCara, zCara
end

function TrajeDune.quitar(personaje: Model)
	for _, desc in personaje:GetDescendants() do
		if desc:GetAttribute(ATRIBUTO) == true or desc.Name:sub(1, #PREFIJO_OJO) == PREFIJO_OJO then
			desc:Destroy()
		end
	end
end

-- Pinta cuello a pies y manos con materiales PBR reales (cero manos desnudas ni aspecto de pantalon corto).
function TrajeDune.pintarExtremidad(parte: BasePart, faccion: string, colorTorso: Color3, colorPiernas: Color3): boolean
	local n = parte.Name
	local matPrincipal = if faccion == "Harkonnen" then Enum.Material.Basalt else Enum.Material.Fabric
	local colorCueroOscuro = if faccion == "Fremen"
		then colorPiernas:Lerp(Color3.fromRGB(28, 24, 20), 0.55)
		else Color3.fromRGB(22, 21, 22)

	if n == "LowerTorso" then
		parte.Color = colorCueroOscuro
		parte.Material = Enum.Material.Leather
	elseif n:find("LowerLeg") or n:find("Foot") then
		parte.Color = colorCueroOscuro
		parte.Material = Enum.Material.Leather
	elseif n:find("LowerArm") or n:find("Hand") then
		-- Guantes sellados de destiltraje en Fremen o guanteletes tacticos en Atreides/Harkonnen
		parte.Color = if faccion == "Fremen"
			then colorTorso:Lerp(Color3.fromRGB(26, 24, 22), 0.45)
			else Color3.fromRGB(24, 24, 26)
		parte.Material = Enum.Material.Leather
	elseif n:find("Torso") or n:find("Arm") then
		parte.Color = colorTorso
		parte.Material = matPrincipal
	elseif n:find("Leg") then
		parte.Color = colorPiernas
		parte.Material = Enum.Material.Fabric
	else
		return false
	end

	if parte:IsA("MeshPart") then
		parte.TextureID = ""
	end
	local sa = parte:FindFirstChildOfClass("SurfaceAppearance")
	if sa then
		sa:Destroy()
	end
	return true
end

-- Ojos de Ibad anclados al plano ocular real (FaceFrontAttachment) para que nunca floten delante de la nariz.
function TrajeDune.aplicarOjosIbad(personaje: Model, cabeza: BasePart?, activo: boolean)
	for _, desc in personaje:GetDescendants() do
		if desc.Name:sub(1, #PREFIJO_OJO) == PREFIJO_OJO then
			desc:Destroy()
		end
	end
	if not activo or not cabeza then
		return
	end

	local hx, hy, yCara, zCara = planoFacial(cabeza)
	local zOjo = zCara + 0.016
	local yOjo = yCara + hy * 0.095
	local sepX = math.clamp(hx * 0.17, 0.10, 0.18)
	local anchoOjo = math.clamp(hx * 0.11, 0.07, 0.13)
	local altoOjo = math.clamp(hy * 0.055, 0.04, 0.07)

	local azulMelange = Color3.fromRGB(48, 174, 255)
	for _, lado in { { id = "Izq", s = -1 }, { id = "Der", s = 1 } } do
		local ojo = piezaSoldada(
			personaje,
			cabeza,
			PREFIJO_OJO .. lado.id,
			Enum.PartType.Block,
			Vector3.new(anchoOjo, altoOjo, 0.03),
			CFrame.new(lado.s * sepX, yOjo, zOjo),
			azulMelange,
			Enum.Material.Neon,
			0.22
		)
		redondearPieza(ojo)
	end
end

-- Cinturon ceñido y correas finas de guantes y botas pegadas al rig real (sin cajas flotando).
local function vestirGuantesBotasYCinturon(personaje: Model, torso: BasePart, faccion: string, colores: Colores, esR6: boolean)
	local lowerTorso = personaje:FindFirstChild("LowerTorso", true) :: BasePart?
	local padreCinturon = lowerTorso or torso
	local lx, ly, lz = padreCinturon.Size.X, padreCinturon.Size.Y, padreCinturon.Size.Z
	local yCint = if lowerTorso then ly * 0.16 else -(ly * 0.36)
	local colorCuero = colores.piernas:Lerp(Color3.new(0, 0, 0), 0.48)
	local colorHerraje = if faccion == "Fremen"
		then Color3.fromRGB(114, 94, 70)
		else colores.acento

	piezaSoldada(personaje, padreCinturon, "CinturonAjustado", Enum.PartType.Block, Vector3.new(lx + 0.04, 0.16, lz + 0.04), CFrame.new(0, yCint, 0), colorCuero, Enum.Material.Leather)
	piezaSoldada(personaje, padreCinturon, "HebillaCinturon", Enum.PartType.Block, Vector3.new(math.min(lx * 0.20, 0.30), 0.18, 0.05), CFrame.new(0, yCint, -(lz * 0.5 + 0.025)), colorHerraje, Enum.Material.Metal)

	for _, par in {
		{ id = "Izq", arm = personaje:FindFirstChild("LeftLowerArm", true) or personaje:FindFirstChild("Left Arm", true), leg = personaje:FindFirstChild("LeftLowerLeg", true) or personaje:FindFirstChild("Left Leg", true) },
		{ id = "Der", arm = personaje:FindFirstChild("RightLowerArm", true) or personaje:FindFirstChild("Right Arm", true), leg = personaje:FindFirstChild("RightLowerLeg", true) or personaje:FindFirstChild("Right Leg", true) },
	} do
		local b = par.arm :: BasePart?
		if b then
			local diam = math.max(b.Size.X, b.Size.Z) + 0.025
			local yPuno = if esR6 then -(b.Size.Y * 0.16) else b.Size.Y * 0.24
			piezaSoldada(personaje, b, "PunoGuante" .. par.id, Enum.PartType.Cylinder, Vector3.new(0.08, diam, diam), CFrame.new(0, yPuno, 0) * CFrame.Angles(0, 0, math.rad(90)), colorCuero, Enum.Material.Leather)
		end
		local p = par.leg :: BasePart?
		if p then
			local diamP = math.max(p.Size.X, p.Size.Z) + 0.025
			local yCorrea = if esR6 then -(p.Size.Y * 0.12) else p.Size.Y * 0.28
			piezaSoldada(personaje, p, "CorreaBota" .. par.id, Enum.PartType.Cylinder, Vector3.new(0.09, diamP, diamP), CFrame.new(0, yCorrea, 0) * CFrame.Angles(0, 0, math.rad(90)), colorHerraje:Lerp(colorCuero, 0.65), Enum.Material.Leather)
		end
	end
end

-- Capa fluida y corta: manto curvo abrazando los hombros + caida en 3 pliegues suaves ahusados (nunca tabla rigida).
local function construirCapaFluida(personaje: Model, torso: BasePart, zInicioEspalda: number, altoCapa: number, colorCapa: Color3, colorBroche: Color3?)
	local tx, ty, tz = torso.Size.X, torso.Size.Y, torso.Size.Z
	local alto = math.min(altoCapa, ty * 0.88, 1.38)
	local anchoCentro = math.clamp(tx * 0.44, 0.52, 0.78)

	-- Manto curvo envolviendo hombros y espalda superior para eliminar cualquier hueco lateral
	local manto = piezaSoldada(
		personaje,
		torso,
		"MantoHombros",
		Enum.PartType.Block,
		Vector3.new(tx + 0.14, 0.22, tz * 0.56 + (zInicioEspalda - tz * 0.5)),
		CFrame.new(0, ty * 0.43, tz * 0.22),
		colorCapa,
		Enum.Material.Fabric
	)
	redondearPieza(manto)

	local pivoteCentro = CFrame.new(0, ty * 0.40, zInicioEspalda)
		* CFrame.Angles(math.rad(-12), 0, 0)
		* CFrame.new(0, -alto * 0.5, 0)
	piezaSoldada(personaje, torso, "CapaCentro", Enum.PartType.Block, Vector3.new(anchoCentro, alto, 0.045), pivoteCentro, colorCapa, Enum.Material.Fabric)

	for _, lado in { { id = "Izq", s = -1 }, { id = "Der", s = 1 } } do
		local xPliegue = lado.s * (anchoCentro * 0.5 + 0.09)
		local pivotePliegue = CFrame.new(xPliegue, ty * 0.40, zInicioEspalda - 0.03)
			* CFrame.Angles(math.rad(-12), math.rad(lado.s * 14), math.rad(lado.s * 3))
			* CFrame.new(0, -alto * 0.46, 0)
		piezaSoldada(personaje, torso, "CapaPliegue" .. lado.id, Enum.PartType.Block, Vector3.new(0.24, alto * 0.92, 0.04), pivotePliegue, colorCapa:Lerp(Color3.new(0, 0, 0), 0.12), Enum.Material.Fabric)

		if colorBroche then
			piezaSoldada(
				personaje,
				torso,
				"BrocheCapa" .. lado.id,
				Enum.PartType.Cylinder,
				Vector3.new(0.03, 0.12, 0.12),
				CFrame.new(lado.s * tx * 0.24, ty * 0.36, -(tz * 0.5 + 0.015)) * CFrame.Angles(0, math.rad(90), 0),
				colorBroche,
				Enum.Material.Metal
			)
		end
	end
end

local function vestirFremen(personaje: Model, torso: BasePart, cabeza: BasePart?, colores: Colores, conCapucha: boolean, conVeloKynes: boolean)
	local tx, ty, tz = torso.Size.X, torso.Size.Y, torso.Size.Z
	local zFrente = -(tz * 0.5 + 0.015)
	local colorOscuro = colores.piernas:Lerp(Color3.new(0, 0, 0), 0.35)
	local colorBronceDesierto = Color3.fromRGB(122, 98, 72)

	-- Peto flexible del destiltraje pegado al cuerpo con 4 costillas de filtracion y valvula pectoral
	piezaSoldada(personaje, torso, "PetoDestiltraje", Enum.PartType.Block, Vector3.new(tx * 0.80, ty * 0.68, 0.045), CFrame.new(0, -ty * 0.02, zFrente), colores.torso:Lerp(colorOscuro, 0.2), Enum.Material.Fabric)
	for i = 1, 4 do
		local yC = ty * (0.22 - (i - 1) * 0.14)
		piezaSoldada(personaje, torso, "CostillaDestiltraje" .. i, Enum.PartType.Block, Vector3.new(tx * 0.68, 0.065, 0.045), CFrame.new(0, yC, zFrente - 0.015), colorOscuro, Enum.Material.Rubber)
	end
	piezaSoldada(personaje, torso, "ValvulaReciclaje", Enum.PartType.Cylinder, Vector3.new(0.06, 0.22, 0.22), CFrame.new(0, ty * 0.18, zFrente - 0.03) * CFrame.Angles(0, math.rad(90), 0), colorOscuro, Enum.Material.Metal)
	piezaSoldada(personaje, torso, "NodoValvula", Enum.PartType.Cylinder, Vector3.new(0.07, 0.10, 0.10), CFrame.new(0, ty * 0.18, zFrente - 0.035) * CFrame.Angles(0, math.rad(90), 0), colorBronceDesierto, Enum.Material.Metal)
	piezaSoldada(personaje, torso, "CuelloDestiltraje", Enum.PartType.Cylinder, Vector3.new(0.15, math.min(tx * 0.34, 0.52), math.min(tx * 0.34, 0.52)), CFrame.new(0, ty * 0.45, 0) * CFrame.Angles(0, 0, math.rad(90)), colorOscuro, Enum.Material.Rubber)

	-- Mochila compacta en la columna + 2 depositos de agua + tubos pegados por claviculas
	local zPlaca = tz * 0.5 + 0.03
	local diam = math.clamp(tx * 0.16, 0.18, 0.25)
	local alto = math.clamp(ty * 0.56, 0.60, 0.90)
	local zDep = tz * 0.5 + 0.08
	piezaSoldada(personaje, torso, "PlacaMochila", Enum.PartType.Block, Vector3.new(tx * 0.46, ty * 0.50, 0.05), CFrame.new(0, 0.02, zPlaca), colorOscuro, Enum.Material.Metal)
	piezaSoldada(personaje, torso, "ColectorMochila", Enum.PartType.Block, Vector3.new(tx * 0.42, 0.08, 0.10), CFrame.new(0, alto * 0.44, zDep), colorBronceDesierto:Lerp(colorOscuro, 0.45), Enum.Material.Metal)

	for _, lado in { { id = "Izq", s = -1 }, { id = "Der", s = 1 } } do
		local xT = lado.s * tx * 0.15
		piezaSoldada(personaje, torso, "DepositoAgua" .. lado.id, Enum.PartType.Cylinder, Vector3.new(alto, diam, diam), CFrame.new(xT, 0, zDep) * CFrame.Angles(0, 0, math.rad(90)), colores.piernas, Enum.Material.Metal)
		tuboSoldado(personaje, torso, "TuboHombro" .. lado.id, Vector3.new(xT, alto * 0.45, zDep), Vector3.new(lado.s * tx * 0.16, ty * 0.45, 0), 0.055, Color3.fromRGB(46, 40, 34))
		tuboSoldado(personaje, torso, "TuboPecho" .. lado.id, Vector3.new(lado.s * tx * 0.16, ty * 0.45, 0), Vector3.new(lado.s * 0.07, ty * 0.20, zFrente - 0.02), 0.05, Color3.fromRGB(46, 40, 34))
	end

	-- Capa corta fluida por detras de los depositos
	construirCapaFluida(personaje, torso, zDep + diam * 0.5 + 0.05, math.min(ty * 0.86, 1.32), colores.capa, nil)

	if cabeza then
		local hx, hy, yCara, zCara = planoFacial(cabeza)
		local hz = cabeza.Size.Z

		-- Mascarilla respiradora inferior (cubre nariz inferior/boca/menton dejando ojos 100% libres)
		if not conVeloKynes then
			local masc = piezaSoldada(personaje, cabeza, "MascarillaDestiltraje", Enum.PartType.Block, Vector3.new(hx * 0.64, hy * 0.32, 0.16), CFrame.new(0, yCara - hy * 0.22, zCara + 0.04), colorOscuro, Enum.Material.Rubber)
			redondearPieza(masc)
			piezaSoldada(personaje, cabeza, "FiltroMascarilla", Enum.PartType.Cylinder, Vector3.new(0.05, 0.14, 0.14), CFrame.new(0, yCara - hy * 0.23, zCara - 0.03) * CFrame.Angles(0, math.rad(90), 0), colorBronceDesierto:Lerp(colorOscuro, 0.45), Enum.Material.Metal)
			for _, lado in { { id = "Izq", s = -1 }, { id = "Der", s = 1 } } do
				tuboSoldado(personaje, cabeza, "TuboMasc" .. lado.id, Vector3.new(lado.s * hx * 0.14, yCara - hy * 0.26, zCara + 0.02), Vector3.new(lado.s * hx * 0.18, -hy * 0.48, 0.02), 0.04, Color3.fromRGB(44, 38, 34))
			end
		end

		if conVeloKynes then
			local colorTela = colores.capa:Lerp(Color3.fromRGB(196, 174, 138), 0.35)
			piezaSoldada(personaje, cabeza, "DiademaVelo", Enum.PartType.Block, Vector3.new(hx * 0.92, 0.08, hz * 0.28), CFrame.new(0, hy * 0.36, -(hz * 0.22)), colores.acento, Enum.Material.Metal)
			local pivoteVelo = CFrame.new(0, hy * 0.38, hz * 0.45) * CFrame.Angles(math.rad(-12), 0, 0) * CFrame.new(0, -hy * 0.48, 0)
			piezaSoldada(personaje, cabeza, "VeloTrasero", Enum.PartType.Block, Vector3.new(hx * 0.96, hy * 0.96, 0.06), pivoteVelo, colorTela, Enum.Material.Fabric)
		elseif conCapucha then
			-- Capucha curva de 4 piezas ajustadas al contorno real de Head (cara libre)
			local colorCapucha = colores.torso:Lerp(colores.capa, 0.45)
			local corona = piezaSoldada(personaje, cabeza, "CapuchaCorona", Enum.PartType.Block, Vector3.new(hx * 1.12, hy * 0.24, hz * 0.96), CFrame.new(0, hy * 0.42, hz * 0.08), colorCapucha, Enum.Material.Fabric)
			redondearPieza(corona)
			local nuca = piezaSoldada(personaje, cabeza, "CapuchaNuca", Enum.PartType.Block, Vector3.new(hx * 1.06, hy * 0.88, hz * 0.26), CFrame.new(0, -hy * 0.02, hz * 0.44), colorCapucha, Enum.Material.Fabric)
			redondearPieza(nuca)
			for _, lado in { { id = "Izq", s = -1 }, { id = "Der", s = 1 } } do
				local pliegue = piezaSoldada(personaje, cabeza, "CapuchaPliegue" .. lado.id, Enum.PartType.Block, Vector3.new(0.14, hy * 0.84, hz * 0.56), CFrame.new(lado.s * (hx * 0.49), 0, hz * 0.14) * CFrame.Angles(0, math.rad(lado.s * 6), 0), colorCapucha, Enum.Material.Fabric)
				redondearPieza(pliegue)
			end
		end
	end
end

local function vestirAtreides(personaje: Model, torso: BasePart, brazoSupI: BasePart?, brazoSupD: BasePart?, colores: Colores)
	local tx, ty, tz = torso.Size.X, torso.Size.Y, torso.Size.Z
	local zFrente = -(tz * 0.5 + 0.015)
	local colorOscuro = colores.torso:Lerp(Color3.new(0, 0, 0), 0.38)

	-- Guerrera verde oscuro ceñida con banda diagonal, gorguera alta y ribete dorado
	piezaSoldada(personaje, torso, "PetoAtreides", Enum.PartType.Block, Vector3.new(tx * 0.82, ty * 0.74, 0.04), CFrame.new(0, -ty * 0.02, zFrente), colores.torso, Enum.Material.Fabric)
	piezaSoldada(personaje, torso, "BandaAtreides", Enum.PartType.Block, Vector3.new(0.12, ty * 0.84, 0.05), CFrame.new(0, 0, zFrente - 0.008) * CFrame.Angles(0, 0, math.rad(32)), colorOscuro, Enum.Material.Leather)
	piezaSoldada(personaje, torso, "GorgueraAtreides", Enum.PartType.Cylinder, Vector3.new(0.16, math.min(tx * 0.34, 0.54), math.min(tx * 0.34, 0.54)), CFrame.new(0, ty * 0.45, 0) * CFrame.Angles(0, 0, math.rad(90)), colorOscuro, Enum.Material.Metal)
	piezaSoldada(personaje, torso, "RibeteCuelloAtreides", Enum.PartType.Cylinder, Vector3.new(0.05, math.min(tx * 0.36, 0.57), math.min(tx * 0.36, 0.57)), CFrame.new(0, ty * 0.48, 0) * CFrame.Angles(0, 0, math.rad(90)), colores.acento, Enum.Material.Metal)

	-- Insignia 3D del Halcon Atreides nitida en el pecho izquierdo
	local xH, yH, zH = tx * 0.20, ty * 0.16, zFrente - 0.02
	piezaSoldada(personaje, torso, "HalconFondo", Enum.PartType.Cylinder, Vector3.new(0.025, 0.30, 0.30), CFrame.new(xH, yH, zH) * CFrame.Angles(0, math.rad(90), 0), colorOscuro, Enum.Material.Metal)
	piezaSoldada(personaje, torso, "HalconCuerpo", Enum.PartType.Block, Vector3.new(0.06, 0.21, 0.025), CFrame.new(xH, yH, zH - 0.012), colores.acento, Enum.Material.Metal)
	piezaSoldada(personaje, torso, "HalconAlaIzq", Enum.PartType.Block, Vector3.new(0.18, 0.05, 0.025), CFrame.new(xH - 0.09, yH + 0.04, zH - 0.012) * CFrame.Angles(0, 0, math.rad(-28)), colores.acento, Enum.Material.Metal)
	piezaSoldada(personaje, torso, "HalconAlaDer", Enum.PartType.Block, Vector3.new(0.18, 0.05, 0.025), CFrame.new(xH + 0.09, yH + 0.04, zH - 0.012) * CFrame.Angles(0, 0, math.rad(28)), colores.acento, Enum.Material.Metal)

	-- Hombreras estructuradas curvas soldadas a cada brazo superior
	for _, par in { { id = "Izq", brazo = brazoSupI, s = -1 }, { id = "Der", brazo = brazoSupD, s = 1 } } do
		local b = par.brazo
		if b then
			local bx, by, bz = b.Size.X, b.Size.Y, b.Size.Z
			local homb = piezaSoldada(personaje, b, "HombreraAtreides" .. par.id, Enum.PartType.Block, Vector3.new(bx + 0.08, by * 0.30, bz + 0.08), CFrame.new(par.s * 0.02, by * 0.28, 0) * CFrame.Angles(0, 0, math.rad(-par.s * 10)), colores.torso:Lerp(colores.acento, 0.14), Enum.Material.Metal)
			redondearPieza(homb)
			local filo = piezaSoldada(personaje, b, "FiloHombrera" .. par.id, Enum.PartType.Block, Vector3.new(bx + 0.10, 0.05, bz + 0.10), CFrame.new(par.s * 0.02, by * 0.16, 0) * CFrame.Angles(0, 0, math.rad(-par.s * 10)), colores.acento, Enum.Material.Metal)
			redondearPieza(filo)
		end
	end

	construirCapaFluida(personaje, torso, tz * 0.5 + 0.08, math.min(ty * 0.88, 1.36), colores.capa, colores.acento)
end

local function vestirHarkonnen(personaje: Model, torso: BasePart, brazoSupI: BasePart?, brazoSupD: BasePart?, colores: Colores)
	local tx, ty, tz = torso.Size.X, torso.Size.Y, torso.Size.Z
	local zFrente = -(tz * 0.5 + 0.015)
	local negroAcero = Color3.fromRGB(22, 22, 24)

	-- Coraza negra segmentada + gorguera + unidad dorsal con ranura ambar
	piezaSoldada(personaje, torso, "PetoHarkonnen", Enum.PartType.Block, Vector3.new(tx * 0.84, ty * 0.44, 0.055), CFrame.new(0, ty * 0.16, zFrente), negroAcero, Enum.Material.Basalt)
	piezaSoldada(personaje, torso, "BandaHarkonnen1", Enum.PartType.Block, Vector3.new(tx * 0.74, ty * 0.14, 0.045), CFrame.new(0, -ty * 0.12, zFrente + 0.004), colores.torso, Enum.Material.Metal)
	piezaSoldada(personaje, torso, "BandaHarkonnen2", Enum.PartType.Block, Vector3.new(tx * 0.70, ty * 0.14, 0.045), CFrame.new(0, -ty * 0.28, zFrente + 0.004), negroAcero, Enum.Material.Metal)
	piezaSoldada(personaje, torso, "GorgueraHarkonnen", Enum.PartType.Cylinder, Vector3.new(0.16, math.min(tx * 0.36, 0.56), math.min(tx * 0.36, 0.56)), CFrame.new(0, ty * 0.44, 0) * CFrame.Angles(0, 0, math.rad(90)), negroAcero, Enum.Material.Metal)
	piezaSoldada(personaje, torso, "NucleoDorsalHarkonnen", Enum.PartType.Block, Vector3.new(tx * 0.44, ty * 0.56, 0.07), CFrame.new(0, 0.04, tz * 0.5 + 0.04), negroAcero, Enum.Material.Basalt)
	piezaSoldada(personaje, torso, "RanuraDorsalHarkonnen", Enum.PartType.Block, Vector3.new(0.05, ty * 0.38, 0.025), CFrame.new(0, 0.04, tz * 0.5 + 0.075), colores.acento, Enum.Material.Neon)

	-- Emblema angular Harkonnen en el pecho
	piezaSoldada(personaje, torso, "CrestaHarkonnen", Enum.PartType.Block, Vector3.new(0.24, 0.24, 0.03), CFrame.new(0, ty * 0.17, zFrente - 0.02) * CFrame.Angles(0, 0, math.rad(45)), colores.capa, Enum.Material.Metal)
	piezaSoldada(personaje, torso, "NucleoHarkonnen", Enum.PartType.Block, Vector3.new(0.10, 0.10, 0.035), CFrame.new(0, ty * 0.17, zFrente - 0.032) * CFrame.Angles(0, 0, math.rad(45)), colores.acento, Enum.Material.Metal)

	-- Hombreras blindadas negras en los brazos superiores
	for _, par in { { id = "Izq", brazo = brazoSupI, s = -1 }, { id = "Der", brazo = brazoSupD, s = 1 } } do
		local b = par.brazo
		if b then
			local bx, by, bz = b.Size.X, b.Size.Y, b.Size.Z
			local homb = piezaSoldada(personaje, b, "HombreraHarkonnen" .. par.id, Enum.PartType.Block, Vector3.new(bx + 0.10, by * 0.34, bz + 0.10), CFrame.new(par.s * 0.03, by * 0.26, 0) * CFrame.Angles(0, 0, math.rad(-par.s * 12)), negroAcero, Enum.Material.Basalt)
			redondearPieza(homb)
			local filo = piezaSoldada(personaje, b, "FiloHarkonnen" .. par.id, Enum.PartType.Block, Vector3.new(bx + 0.12, 0.05, bz + 0.12), CFrame.new(par.s * 0.03, by * 0.14, 0) * CFrame.Angles(0, 0, math.rad(-par.s * 12)), colores.acento, Enum.Material.Metal)
			redondearPieza(filo)
		end
	end

	construirCapaFluida(personaje, torso, tz * 0.5 + 0.10, math.min(ty * 0.86, 1.32), colores.capa, colores.acento)
end

-- Viste al personaje midiendo su rig completo (R15/Rthro/R6).
function TrajeDune.vestir(personaje: Model, torso: BasePart, cabeza: BasePart?, faccion: string, colores: Colores, opcionesOcapucha: (boolean | OpcionesTraje)?)
	TrajeDune.quitar(personaje)

	local conCapucha = true
	local estiloEspecial: string? = nil
	local ojosIbad: boolean? = nil
	if type(opcionesOcapucha) == "table" then
		if opcionesOcapucha.conCapucha ~= nil then
			conCapucha = opcionesOcapucha.conCapucha == true
		end
		estiloEspecial = opcionesOcapucha.estiloEspecial
		ojosIbad = opcionesOcapucha.ojosIbad
	elseif opcionesOcapucha ~= nil then
		conCapucha = opcionesOcapucha == true
	end

	local humanoid = personaje:FindFirstChildOfClass("Humanoid") or personaje:FindFirstChildWhichIsA("Humanoid", true)
	local esR6 = humanoid ~= nil and humanoid.RigType == Enum.HumanoidRigType.R6
	local head = (cabeza or personaje:FindFirstChild("Head", true)) :: BasePart?
	local brazoSupI = (personaje:FindFirstChild("LeftUpperArm", true) or personaje:FindFirstChild("Left Arm", true)) :: BasePart?
	local brazoSupD = (personaje:FindFirstChild("RightUpperArm", true) or personaje:FindFirstChild("Right Arm", true)) :: BasePart?

	vestirGuantesBotasYCinturon(personaje, torso, faccion, colores, esR6)

	if faccion == "Fremen" then
		vestirFremen(personaje, torso, head, colores, conCapucha, estiloEspecial == "KynesVelo")
	elseif faccion == "Harkonnen" then
		vestirHarkonnen(personaje, torso, brazoSupI, brazoSupD, colores)
	else
		vestirAtreides(personaje, torso, brazoSupI, brazoSupD, colores)
	end

	if ojosIbad ~= nil then
		TrajeDune.aplicarOjosIbad(personaje, head, ojosIbad == true)
	end
end

return TrajeDune
