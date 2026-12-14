-- Trajes 3D anatomicos de Dune ajustados al tamano real de cada extremidad (R15, Rthro hombre/mujer y R6).
-- Destiltraje Fremen con mochila y capa corta sin solapes, uniforme Atreides con insignia del halcon,
-- armadura Harkonnen y velo/tunica para Liet-Kynes / Bene Gesserit. Todo sin masa ni colision para VR/PC.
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
	-- Las manos VR, el agarre y los raycasts ignoran por completo las piezas de ropa y capa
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

local function cunaSoldada(
	personaje: Model,
	extremidad: BasePart,
	nombre: string,
	tamano: Vector3,
	offsetCF: CFrame,
	color: Color3,
	material: Enum.Material
): WedgePart
	local w = Instance.new("WedgePart")
	w.Name = nombre
	w.Size = tamano
	w.Color = color
	w.Material = material
	w.CFrame = extremidad.CFrame * offsetCF
	configurarPieza(w, personaje, extremidad)
	return w
end

-- Tubo fino entre dos puntos locales respecto a "extremidad" (el cilindro de Roblox apunta en X).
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
	if largo < 0.04 then
		return
	end
	local cfMundo = CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.rad(90), 0)
	local offsetLocal = extremidad.CFrame:ToObjectSpace(cfMundo)
	piezaSoldada(personaje, extremidad, nombre, Enum.PartType.Cylinder, Vector3.new(largo, grosor, grosor), offsetLocal, color, Enum.Material.Rubber)
end

-- Anchura real de cabeza (en R6 clasico Head.Size es 2x1x1 pero la malla visual mide ~1.15 de ancho).
local function medidasCabeza(cabeza: BasePart): (number, number, number)
	local hx = if cabeza.Size.X > cabeza.Size.Z * 1.55 then cabeza.Size.Z * 1.15 else cabeza.Size.X
	return hx, cabeza.Size.Y, cabeza.Size.Z
end

-- Quita todas las piezas previas del traje o de los Ojos de Ibad en cualquier profundidad del rig.
function TrajeDune.quitar(personaje: Model)
	for _, desc in personaje:GetDescendants() do
		if desc:GetAttribute(ATRIBUTO) == true or desc.Name:sub(1, #PREFIJO_OJO) == PREFIJO_OJO then
			desc:Destroy()
		end
	end
end

-- Aplica o retira los Ojos de Ibad (elipsoides curvos azul melange anatomicos, sin PointLight).
function TrajeDune.aplicarOjosIbad(personaje: Model, cabeza: BasePart?, activo: boolean)
	for _, desc in personaje:GetDescendants() do
		if desc.Name:sub(1, #PREFIJO_OJO) == PREFIJO_OJO then
			desc:Destroy()
		end
	end
	if not activo or not cabeza then
		return
	end

	local hx, hy, hz = medidasCabeza(cabeza)
	local zOjo = -(hz * 0.47)
	local azulBrillo = Color3.fromRGB(46, 166, 255)
	local azulZafiro = Color3.fromRGB(16, 64, 152)

	for _, lado in { { id = "Izq", s = -1 }, { id = "Der", s = 1 } } do
		local xOjo = lado.s * hx * 0.165
		local yOjo = hy * 0.08
		local baseOjo = piezaSoldada(
			personaje,
			cabeza,
			PREFIJO_OJO .. "Base" .. lado.id,
			Enum.PartType.Block,
			Vector3.new(hx * 0.15, hy * 0.085, hz * 0.055),
			CFrame.new(xOjo, yOjo, zOjo + 0.008),
			azulZafiro,
			Enum.Material.SmoothPlastic,
			0.35
		)
		redondearPieza(baseOjo)

		local brilloOjo = piezaSoldada(
			personaje,
			cabeza,
			PREFIJO_OJO .. lado.id,
			Enum.PartType.Block,
			Vector3.new(hx * 0.13, hy * 0.072, hz * 0.055),
			CFrame.new(xOjo, yOjo, zOjo),
			azulBrillo,
			Enum.Material.Neon,
			0.25
		)
		redondearPieza(brilloOjo)
	end
end

local function vestirCinturon(personaje: Model, torso: BasePart, lowerTorso: BasePart?, colores: Colores)
	local padreCinturon = lowerTorso or torso
	local lx, ly, lz = padreCinturon.Size.X, padreCinturon.Size.Y, padreCinturon.Size.Z
	local yCinturon = if lowerTorso then ly * 0.15 else -(ly * 0.36)
	local altoCinturon = math.clamp(ly * (if lowerTorso then 0.38 else 0.18), 0.22, 0.34)
	local colorCuero = colores.piernas:Lerp(Color3.new(0, 0, 0), 0.35)

	piezaSoldada(
		personaje,
		padreCinturon,
		"CinturonTactico",
		Enum.PartType.Block,
		Vector3.new(lx + 0.09, altoCinturon, lz + 0.09),
		CFrame.new(0, yCinturon, 0),
		colorCuero,
		Enum.Material.Leather
	)
	piezaSoldada(
		personaje,
		padreCinturon,
		"HebillaCinturon",
		Enum.PartType.Block,
		Vector3.new(math.min(lx * 0.24, 0.38), altoCinturon * 1.15, 0.08),
		CFrame.new(0, yCinturon, -(lz * 0.5 + 0.06)),
		colores.acento,
		Enum.Material.Metal
	)
	for _, lado in { { n = "Izq", s = -1 }, { n = "Der", s = 1 } } do
		piezaSoldada(
			personaje,
			padreCinturon,
			"BolsaCinturon" .. lado.n,
			Enum.PartType.Block,
			Vector3.new(0.14, altoCinturon * 1.35, math.min(lz * 0.42, 0.42)),
			CFrame.new(lado.s * (lx * 0.5 + 0.06), yCinturon - 0.02, 0),
			colorCuero:Lerp(colores.capa, 0.25),
			Enum.Material.Leather
		)
	end
end

local function vestirBotasYBrazales(personaje: Model, colores: Colores, esR6: boolean)
	local colorBota = colores.piernas:Lerp(Color3.new(0, 0, 0), 0.42)
	local colorMetal = colores.acento:Lerp(Color3.fromRGB(64, 60, 56), 0.45)

	local piernas = {
		{ id = "Izq", pierna = personaje:FindFirstChild("LeftLowerLeg", true) or personaje:FindFirstChild("Left Leg", true), pie = personaje:FindFirstChild("LeftFoot", true) },
		{ id = "Der", pierna = personaje:FindFirstChild("RightLowerLeg", true) or personaje:FindFirstChild("Right Leg", true), pie = personaje:FindFirstChild("RightFoot", true) },
	}
	for _, par in piernas do
		local p = par.pierna :: BasePart?
		if p then
			local px, py, pz = p.Size.X, p.Size.Y, p.Size.Z
			local diamPierna = math.max(px, pz)
			local altoCana = if esR6 then py * 0.44 else py * 0.68
			local yCana = if esR6 then -(py * 0.28) else -(py * 0.14)
			piezaSoldada(personaje, p, "BotaCana" .. par.id, Enum.PartType.Cylinder, Vector3.new(altoCana, diamPierna + 0.07, diamPierna + 0.07), CFrame.new(0, yCana, 0) * CFrame.Angles(0, 0, math.rad(90)), colorBota, Enum.Material.Leather)
			piezaSoldada(personaje, p, "BotaCorrea" .. par.id, Enum.PartType.Cylinder, Vector3.new(0.11, diamPierna + 0.09, diamPierna + 0.09), CFrame.new(0, yCana + altoCana * 0.35, 0) * CFrame.Angles(0, 0, math.rad(90)), colorMetal, Enum.Material.Metal)
			local yRodilla = if esR6 then py * 0.04 else py * 0.34
			local rodillera = piezaSoldada(personaje, p, "Rodillera" .. par.id, Enum.PartType.Block, Vector3.new(px * 0.72, 0.24, 0.10), CFrame.new(0, yRodilla, -(pz * 0.5 + 0.02)), colorBota:Lerp(colores.acento, 0.18), Enum.Material.Metal)
			redondearPieza(rodillera)
		end
		local pie = par.pie :: BasePart?
		if pie then
			local puntera = piezaSoldada(personaje, pie, "PunteraBota" .. par.id, Enum.PartType.Block, pie.Size + Vector3.new(0.05, 0.05, 0.07), CFrame.new(0, -0.01, -0.01), colorBota, Enum.Material.Leather)
			redondearPieza(puntera)
		end
	end

	local brazosInf = {
		{ id = "Izq", brazo = personaje:FindFirstChild("LeftLowerArm", true) or personaje:FindFirstChild("Left Arm", true) },
		{ id = "Der", brazo = personaje:FindFirstChild("RightLowerArm", true) or personaje:FindFirstChild("Right Arm", true) },
	}
	for _, par in brazosInf do
		local b = par.brazo :: BasePart?
		if b then
			local bx, by, bz = b.Size.X, b.Size.Y, b.Size.Z
			local diamBrazo = math.max(bx, bz)
			local altoBrazal = if esR6 then by * 0.36 else by * 0.54
			local yBrazal = if esR6 then -(by * 0.24) else 0
			piezaSoldada(personaje, b, "Brazal" .. par.id, Enum.PartType.Cylinder, Vector3.new(altoBrazal, diamBrazo + 0.06, diamBrazo + 0.06), CFrame.new(0, yBrazal, 0) * CFrame.Angles(0, 0, math.rad(90)), colorBota, Enum.Material.Metal)
			piezaSoldada(personaje, b, "RibeteBrazal" .. par.id, Enum.PartType.Cylinder, Vector3.new(0.08, diamBrazo + 0.08, diamBrazo + 0.08), CFrame.new(0, yBrazal + altoBrazal * 0.38, 0) * CFrame.Angles(0, 0, math.rad(90)), colores.acento, Enum.Material.Metal)
		end
	end
end

local function construirCapaCorta(personaje: Model, torso: BasePart, zInicioEspalda: number, altoCapa: number, colorCapa: Color3, colorBroche: Color3?)
	local tx, ty, tz = torso.Size.X, torso.Size.Y, torso.Size.Z
	local anchoCentro = math.clamp(tx * 0.62, 0.76, 1.18)
	local zEspaldaPegada = tz * 0.5 + 0.04
	local largoEnlace = math.max(0.10, zInicioEspalda - zEspaldaPegada + 0.04)

	-- Enlace en los hombros para que la capa nunca parezca flotar separada en vista lateral
	piezaSoldada(
		personaje,
		torso,
		"CuelloCapa",
		Enum.PartType.Block,
		Vector3.new(anchoCentro + 0.24, 0.14, largoEnlace),
		CFrame.new(0, ty * 0.44, (zEspaldaPegada + zInicioEspalda) * 0.5),
		colorCapa,
		Enum.Material.Fabric
	)

	-- Pivote en la linea de hombros con giro negativo (-14 grados): borde superior pegado, borde inferior cae hacia atras (+Z) sin atravesar piernas
	local pivoteCentro = CFrame.new(0, ty * 0.44, zInicioEspalda) * CFrame.Angles(math.rad(-14), 0, 0) * CFrame.new(0, -altoCapa * 0.5, 0)
	piezaSoldada(
		personaje,
		torso,
		"CapaCentro",
		Enum.PartType.Block,
		Vector3.new(anchoCentro, altoCapa, 0.06),
		pivoteCentro,
		colorCapa,
		Enum.Material.Fabric
	)
	for _, lado in { { id = "Izq", s = -1 }, { id = "Der", s = 1 } } do
		local xAla = lado.s * (anchoCentro * 0.5 + 0.12)
		local pivoteAla = CFrame.new(xAla, ty * 0.44, zInicioEspalda - 0.05)
			* CFrame.Angles(math.rad(-14), math.rad(lado.s * 18), math.rad(lado.s * 4))
			* CFrame.new(0, -altoCapa * 0.46, 0)
		piezaSoldada(
			personaje,
			torso,
			"CapaLateral" .. lado.id,
			Enum.PartType.Block,
			Vector3.new(0.32, altoCapa * 0.92, 0.05),
			pivoteAla,
			colorCapa:Lerp(Color3.new(0, 0, 0), 0.1),
			Enum.Material.Fabric
		)
		if colorBroche then
			piezaSoldada(
				personaje,
				torso,
				"BrocheCapa" .. lado.id,
				Enum.PartType.Cylinder,
				Vector3.new(0.06, 0.16, 0.16),
				CFrame.new(lado.s * tx * 0.28, ty * 0.38, -(torso.Size.Z * 0.5 + 0.04)) * CFrame.Angles(0, math.rad(90), 0),
				colorBroche,
				Enum.Material.Metal
			)
		end
	end
end

local function vestirFremen(personaje: Model, torso: BasePart, cabeza: BasePart?, colores: Colores, conCapucha: boolean, conVeloKynes: boolean)
	local tx, ty, tz = torso.Size.X, torso.Size.Y, torso.Size.Z
	local zFrente = -(tz * 0.5 + 0.03)
	local colorOscuro = colores.piernas:Lerp(Color3.new(0, 0, 0), 0.25)

	-- Peto del destiltraje pegado al cuerpo con costillas de filtracion y valvula
	piezaSoldada(personaje, torso, "PetoDestiltraje", Enum.PartType.Block, Vector3.new(tx * 0.84, ty * 0.76, 0.06), CFrame.new(0, -ty * 0.04, zFrente), colores.torso, Enum.Material.Fabric)
	for i = 1, 3 do
		local yCostilla = ty * (0.18 - (i - 1) * 0.18)
		piezaSoldada(personaje, torso, "CostillaDestiltraje" .. i, Enum.PartType.Block, Vector3.new(tx * 0.72, 0.09, 0.06), CFrame.new(0, yCostilla, zFrente - 0.02), colorOscuro, Enum.Material.Rubber)
	end
	piezaSoldada(personaje, torso, "ValvulaPecho", Enum.PartType.Cylinder, Vector3.new(0.08, 0.24, 0.24), CFrame.new(0, ty * 0.18, zFrente - 0.04) * CFrame.Angles(0, math.rad(90), 0), colorOscuro, Enum.Material.Metal)
	piezaSoldada(personaje, torso, "NodosFiltro", Enum.PartType.Cylinder, Vector3.new(0.09, 0.10, 0.10), CFrame.new(0, ty * 0.18, zFrente - 0.045) * CFrame.Angles(0, math.rad(90), 0), colores.acento, Enum.Material.Metal)
	piezaSoldada(personaje, torso, "CuelloDestiltraje", Enum.PartType.Cylinder, Vector3.new(0.20, math.min(tx * 0.34, 0.56), math.min(tx * 0.34, 0.56)), CFrame.new(0, ty * 0.45, 0) * CFrame.Angles(0, 0, math.rad(90)), colorOscuro, Enum.Material.Rubber)

	-- Mochila recicladora compacta en la espalda (por delante de la capa para cero solapes)
	local zEspalda = tz * 0.5 + 0.05
	local diamTanque = math.clamp(tx * 0.22, 0.22, 0.32)
	local altoTanque = math.clamp(ty * 0.66, 0.65, 1.05)
	local zDeposito = tz * 0.5 + 0.14
	piezaSoldada(personaje, torso, "PlacaMochila", Enum.PartType.Block, Vector3.new(tx * 0.58, ty * 0.58, 0.08), CFrame.new(0, 0.02, zEspalda), colorOscuro, Enum.Material.Metal)
	piezaSoldada(personaje, torso, "ColectorMochila", Enum.PartType.Block, Vector3.new(tx * 0.52, 0.12, 0.16), CFrame.new(0, altoTanque * 0.44, zDeposito), colores.acento:Lerp(colorOscuro, 0.4), Enum.Material.Metal)

	for _, lado in { { id = "Izq", s = -1 }, { id = "Der", s = 1 } } do
		local xTanque = lado.s * tx * 0.19
		piezaSoldada(personaje, torso, "DepositoAgua" .. lado.id, Enum.PartType.Cylinder, Vector3.new(altoTanque, diamTanque, diamTanque), CFrame.new(xTanque, 0, zDeposito) * CFrame.Angles(0, 0, math.rad(90)), colores.piernas, Enum.Material.Metal)
		piezaSoldada(personaje, torso, "TapaDeposito" .. lado.id, Enum.PartType.Ball, Vector3.one * (diamTanque * 0.96), CFrame.new(xTanque, altoTanque * 0.5, zDeposito), colores.acento:Lerp(colorOscuro, 0.35), Enum.Material.Metal)

		-- Tubos anatómicos pegados al cuello/clavicula (no flotan en el aire)
		local pColector = Vector3.new(xTanque, altoTanque * 0.46, zDeposito - 0.02)
		local pClavicula = Vector3.new(lado.s * tx * 0.22, ty * 0.47, 0.02)
		local pCuello = Vector3.new(lado.s * tx * 0.12, ty * 0.35, zFrente - 0.02)
		tuboSoldado(personaje, torso, "TuboEspalda" .. lado.id, pColector, pClavicula, 0.075, Color3.fromRGB(44, 38, 34))
		tuboSoldado(personaje, torso, "TuboFrontal" .. lado.id, pClavicula, pCuello, 0.075, Color3.fromRGB(44, 38, 34))
	end

	-- Capa corta por detras de los depositos (con holgura para evitar colision visual)
	local zCapa = zDeposito + diamTanque * 0.5 + 0.10
	local altoCapa = math.min(ty * 1.10, 1.52)
	construirCapaCorta(personaje, torso, zCapa, altoCapa, colores.capa, nil)

	-- Capucha Fremen o Velo/Diadema de Liet-Kynes (curvos y sin tapar ojos ni rostro)
	if cabeza then
		local hx, hy, hz = medidasCabeza(cabeza)
		if conVeloKynes then
			local colorTela = colores.capa:Lerp(Color3.fromRGB(196, 174, 138), 0.35)
			piezaSoldada(personaje, cabeza, "DiademaVelo", Enum.PartType.Block, Vector3.new(hx * 1.02, 0.11, hz * 0.36), CFrame.new(0, hy * 0.42, -(hz * 0.32)), colores.acento, Enum.Material.Metal)
			local veloCorona = piezaSoldada(personaje, cabeza, "VeloCorona", Enum.PartType.Block, Vector3.new(hx * 1.14, hy * 0.24, hz * 1.10), CFrame.new(0, hy * 0.46, hz * 0.06), colorTela, Enum.Material.Fabric)
			redondearPieza(veloCorona)
			local pivoteVelo = CFrame.new(0, hy * 0.48, hz * 0.50) * CFrame.Angles(math.rad(-10), 0, 0) * CFrame.new(0, -hy * 0.52, 0)
			piezaSoldada(personaje, cabeza, "VeloTrasero", Enum.PartType.Block, Vector3.new(hx * 1.08, hy * 1.06, 0.10), pivoteVelo, colorTela, Enum.Material.Fabric)
			for _, lado in { { id = "Izq", s = -1 }, { id = "Der", s = 1 } } do
				piezaSoldada(personaje, cabeza, "VeloLateral" .. lado.id, Enum.PartType.Block, Vector3.new(0.10, hy * 1.02, hz * 0.70), CFrame.new(lado.s * (hx * 0.55), -hy * 0.02, hz * 0.16) * CFrame.Angles(0, 0, math.rad(lado.s * 5)), colorTela, Enum.Material.Fabric)
			end
		elseif conCapucha then
			local colorCapucha = colores.torso:Lerp(colores.capa, 0.45)
			local corona = piezaSoldada(personaje, cabeza, "CapuchaCorona", Enum.PartType.Block, Vector3.new(hx * 1.16, hy * 0.34, hz * 1.10), CFrame.new(0, hy * 0.44, hz * 0.08), colorCapucha, Enum.Material.Fabric)
			redondearPieza(corona)
			local nuca = piezaSoldada(personaje, cabeza, "CapuchaNuca", Enum.PartType.Block, Vector3.new(hx * 1.10, hy * 0.94, hz * 0.28), CFrame.new(0, 0.02, hz * 0.48), colorCapucha, Enum.Material.Fabric)
			redondearPieza(nuca)
			for _, lado in { { id = "Izq", s = -1 }, { id = "Der", s = 1 } } do
				local pliegue = piezaSoldada(personaje, cabeza, "CapuchaPliegue" .. lado.id, Enum.PartType.Block, Vector3.new(hx * 0.18, hy * 0.88, hz * 0.76), CFrame.new(lado.s * (hx * 0.52), 0.02, hz * 0.14) * CFrame.Angles(0, math.rad(lado.s * 8), 0), colorCapucha, Enum.Material.Fabric)
				redondearPieza(pliegue)
			end
		end
	end
end

local function vestirAtreides(personaje: Model, torso: BasePart, brazoSupI: BasePart?, brazoSupD: BasePart?, colores: Colores)
	local tx, ty, tz = torso.Size.X, torso.Size.Y, torso.Size.Z
	local zFrente = -(tz * 0.5 + 0.03)
	local colorOscuro = colores.torso:Lerp(Color3.new(0, 0, 0), 0.35)

	-- Coraza y cuello de oficial Atreides
	piezaSoldada(personaje, torso, "CorazaAtreides", Enum.PartType.Block, Vector3.new(tx * 0.88, ty * 0.80, 0.07), CFrame.new(0, -ty * 0.02, zFrente), colores.torso, Enum.Material.Metal)
	piezaSoldada(personaje, torso, "GorgueraAtreides", Enum.PartType.Cylinder, Vector3.new(0.22, math.min(tx * 0.38, 0.60), math.min(tx * 0.38, 0.60)), CFrame.new(0, ty * 0.45, 0) * CFrame.Angles(0, 0, math.rad(90)), colorOscuro, Enum.Material.Metal)
	piezaSoldada(personaje, torso, "RibeteCuelloAtreides", Enum.PartType.Cylinder, Vector3.new(0.06, math.min(tx * 0.40, 0.63), math.min(tx * 0.40, 0.63)), CFrame.new(0, ty * 0.48, 0) * CFrame.Angles(0, 0, math.rad(90)), colores.acento, Enum.Material.Metal)
	piezaSoldada(personaje, torso, "PlacaDorsalAtreides", Enum.PartType.Block, Vector3.new(tx * 0.72, ty * 0.66, 0.08), CFrame.new(0, ty * 0.04, tz * 0.5 + 0.04), colorOscuro, Enum.Material.Metal)

	-- Insignia 3D del Halcon Atreides en el pecho (cuerpo + 2 alas desplegadas + cola)
	local xH, yH, zH = tx * 0.22, ty * 0.16, zFrente - 0.04
	piezaSoldada(personaje, torso, "HalconFondo", Enum.PartType.Cylinder, Vector3.new(0.04, 0.34, 0.34), CFrame.new(xH, yH, zH + 0.01) * CFrame.Angles(0, math.rad(90), 0), colorOscuro, Enum.Material.Metal)
	piezaSoldada(personaje, torso, "HalconCuerpo", Enum.PartType.Block, Vector3.new(0.08, 0.24, 0.05), CFrame.new(xH, yH, zH - 0.01), colores.acento, Enum.Material.Metal)
	piezaSoldada(personaje, torso, "HalconAlaIzq", Enum.PartType.Block, Vector3.new(0.20, 0.06, 0.04), CFrame.new(xH - 0.10, yH + 0.05, zH - 0.01) * CFrame.Angles(0, 0, math.rad(-28)), colores.acento, Enum.Material.Metal)
	piezaSoldada(personaje, torso, "HalconAlaDer", Enum.PartType.Block, Vector3.new(0.20, 0.06, 0.04), CFrame.new(xH + 0.10, yH + 0.05, zH - 0.01) * CFrame.Angles(0, 0, math.rad(28)), colores.acento, Enum.Material.Metal)

	-- Hombreras articuladas soldadas a cada brazo superior (contorno curvo organico)
	for _, par in { { id = "Izq", brazo = brazoSupI, s = -1 }, { id = "Der", brazo = brazoSupD, s = 1 } } do
		local b = par.brazo
		if b then
			local bx, by, bz = b.Size.X, b.Size.Y, b.Size.Z
			local homb = piezaSoldada(personaje, b, "HombreraAtreides" .. par.id, Enum.PartType.Block, Vector3.new(bx + 0.16, by * 0.38, bz + 0.16), CFrame.new(par.s * 0.04, by * 0.28, 0) * CFrame.Angles(0, 0, math.rad(-par.s * 10)), colores.torso:Lerp(colores.acento, 0.12), Enum.Material.Metal)
			redondearPieza(homb)
			local filo = piezaSoldada(personaje, b, "FiloHombrera" .. par.id, Enum.PartType.Block, Vector3.new(bx + 0.18, 0.07, bz + 0.18), CFrame.new(par.s * 0.04, by * 0.14, 0) * CFrame.Angles(0, 0, math.rad(-par.s * 10)), colores.acento, Enum.Material.Metal)
			redondearPieza(filo)
		end
	end

	-- Capa ceremonial corta con broches dorados
	construirCapaCorta(personaje, torso, tz * 0.5 + 0.14, math.min(ty * 1.16, 1.62), colores.capa, colores.acento)
end

local function vestirHarkonnen(personaje: Model, torso: BasePart, brazoSupI: BasePart?, brazoSupD: BasePart?, colores: Colores)
	local tx, ty, tz = torso.Size.X, torso.Size.Y, torso.Size.Z
	local zFrente = -(tz * 0.5 + 0.04)
	local negroAcero = Color3.fromRGB(22, 22, 24)

	-- Coraza brutalista segmentada en Basalt/Metal
	piezaSoldada(personaje, torso, "PetoHarkonnen", Enum.PartType.Block, Vector3.new(tx * 0.92, ty * 0.46, 0.10), CFrame.new(0, ty * 0.16, zFrente), negroAcero, Enum.Material.Basalt)
	piezaSoldada(personaje, torso, "AbdomenHarkonnen", Enum.PartType.Block, Vector3.new(tx * 0.78, ty * 0.34, 0.08), CFrame.new(0, -ty * 0.20, zFrente + 0.01), colores.torso, Enum.Material.Metal)
	piezaSoldada(personaje, torso, "GorgueraHarkonnen", Enum.PartType.Block, Vector3.new(tx * 0.48, 0.24, tz * 0.62), CFrame.new(0, ty * 0.46, 0.02), negroAcero, Enum.Material.Metal)
	piezaSoldada(personaje, torso, "NucleoDorsalHarkonnen", Enum.PartType.Block, Vector3.new(tx * 0.54, ty * 0.72, 0.14), CFrame.new(0, 0.02, tz * 0.5 + 0.08), negroAcero, Enum.Material.Basalt)
	piezaSoldada(personaje, torso, "RanuraDorsalHarkonnen", Enum.PartType.Block, Vector3.new(0.08, ty * 0.48, 0.04), CFrame.new(0, 0.02, tz * 0.5 + 0.15), colores.acento, Enum.Material.Neon)

	-- Emblema angular Harkonnen en el pecho
	local xE, yE, zE = 0, ty * 0.18, zFrente - 0.06
	piezaSoldada(personaje, torso, "CrestaHarkonnen", Enum.PartType.Block, Vector3.new(0.30, 0.30, 0.05), CFrame.new(xE, yE, zE) * CFrame.Angles(0, 0, math.rad(45)), colores.capa, Enum.Material.Metal)
	piezaSoldada(personaje, torso, "NucleoHarkonnen", Enum.PartType.Block, Vector3.new(0.14, 0.14, 0.06), CFrame.new(xE, yE, zE - 0.01) * CFrame.Angles(0, 0, math.rad(45)), colores.acento, Enum.Material.Metal)

	-- Hombreras pesadas angulares soldadas a los brazos
	for _, par in { { id = "Izq", brazo = brazoSupI, s = -1 }, { id = "Der", brazo = brazoSupD, s = 1 } } do
		local b = par.brazo
		if b then
			local bx, by, bz = b.Size.X, b.Size.Y, b.Size.Z
			piezaSoldada(personaje, b, "HombreraHarkonnen" .. par.id, Enum.PartType.Block, Vector3.new(bx + 0.22, by * 0.42, bz + 0.20), CFrame.new(par.s * 0.06, by * 0.26, 0) * CFrame.Angles(0, 0, math.rad(-par.s * 14)), negroAcero, Enum.Material.Basalt)
			cunaSoldada(personaje, b, "CrestaHombrera" .. par.id, Vector3.new(bz + 0.16, 0.16, bx * 0.7), CFrame.new(par.s * 0.06, by * 0.52, 0) * CFrame.Angles(0, math.rad(par.s * 90), 0), colores.acento, Enum.Material.Metal)
		end
	end

	-- Manto tactico corto tras el nucleo dorsal
	construirCapaCorta(personaje, torso, tz * 0.5 + 0.20, math.min(ty * 1.12, 1.54), colores.capa, colores.acento)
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
	local lowerTorso = personaje:FindFirstChild("LowerTorso", true) :: BasePart?
	local head = (cabeza or personaje:FindFirstChild("Head", true)) :: BasePart?
	local brazoSupI = (personaje:FindFirstChild("LeftUpperArm", true) or personaje:FindFirstChild("Left Arm", true)) :: BasePart?
	local brazoSupD = (personaje:FindFirstChild("RightUpperArm", true) or personaje:FindFirstChild("Right Arm", true)) :: BasePart?

	vestirCinturon(personaje, torso, lowerTorso, colores)
	vestirBotasYBrazales(personaje, colores, esR6)

	if faccion == "Fremen" then
		vestirFremen(personaje, torso, head, colores, conCapucha, estiloEspecial == "KynesVelo")
	elseif faccion == "Harkonnen" then
		vestirHarkonnen(personaje, torso, brazoSupI, brazoSupD, colores)
	else
		vestirAtreides(personaje, torso, brazoSupI, brazoSupD, colores)
	end

	-- Si se pidio estado explicito de Ojos de Ibad, aplicarlo ahora
	if ojosIbad ~= nil then
		TrajeDune.aplicarOjosIbad(personaje, head, ojosIbad == true)
	end
end

return TrajeDune
