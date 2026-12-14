-- Trajes de Dune hechos con codigo y piezas redondeadas (nada de cajas): destiltraje Fremen con mochila
-- recicladora, tubos y capucha; uniformes Atreides y Harkonnen con hombreras y gorguera. Sirve para jugador y NPC.
-- Ligero para Quest 3: unas 10-14 piezas por personaje, sin sombras, sin luces, sin masa y sin colision.
local TrajeDune = {}

local ATRIBUTO = "PiezaTrajeDune"

export type Colores = {
	torso: Color3,
	piernas: Color3,
	capa: Color3,
	acento: Color3,
}

local function pieza(personaje: Model, padre: BasePart, nombre: string, forma: Enum.PartType, tamano: Vector3, cf: CFrame, color: Color3, material: Enum.Material): Part
	local p = Instance.new("Part")
	p.Name = nombre
	p.Shape = forma
	p.Size = tamano
	p.Color = color
	p.Material = material
	p.Anchored = false
	p.CanCollide = false
	-- Que las manos VR, el agarre y los raycasts no detecten el traje
	p.CanQuery = false
	p.CanTouch = false
	p.Massless = true
	p.CastShadow = false
	p.CFrame = cf
	p:SetAttribute(ATRIBUTO, true)
	p.Parent = personaje
	local w = Instance.new("WeldConstraint")
	w.Part0 = padre
	w.Part1 = p
	w.Parent = p
	return p
end

-- Tubo fino entre dos puntos (en el espacio de "base"); el cilindro de Roblox va a lo largo de X.
local function tubo(personaje: Model, padre: BasePart, base: CFrame, nombre: string, desde: Vector3, hasta: Vector3, grosor: number, color: Color3)
	local a = (base * CFrame.new(desde)).Position
	local b = (base * CFrame.new(hasta)).Position
	local largo = (b - a).Magnitude
	if largo < 0.05 then
		return
	end
	local cf = CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.rad(90), 0)
	pieza(personaje, padre, nombre, Enum.PartType.Cylinder, Vector3.new(largo, grosor, grosor), cf, color, Enum.Material.Rubber)
end

-- Quita todas las piezas de traje puestas antes (para cambiar de traje o de faccion).
function TrajeDune.quitar(personaje: Model)
	for _, hijo in personaje:GetChildren() do
		if hijo:GetAttribute(ATRIBUTO) then
			hijo:Destroy()
		end
	end
end

-- Viste al personaje. torso = UpperTorso (R15) o Torso (R6). cabeza puede faltar.
function TrajeDune.vestir(personaje: Model, torso: BasePart, cabeza: BasePart?, faccion: string, colores: Colores, conCapucha: boolean?)
	TrajeDune.quitar(personaje)

	local e = math.clamp(torso.Size.X / 2, 0.65, 1.25) -- escala horizontal segura para R15 clasico y Rthro estilizado
	local eY = math.clamp(torso.Size.Y / 1.5, 0.85, 1.4)
	local zEsp = torso.Size.Z / 2
	local yAlto = torso.Size.Y / 2
	local base = torso.CFrame
	local esFremen = faccion == "Fremen"

	-- 1) Capa curvada en tres panos que envuelven la espalda (inclinada 13 grados para que la cadera Rthro nunca la atraviese)
	local altoCapa = math.max(2.15, torso.Size.Y * 1.48 * (eY / 1.0))
	altoCapa = math.clamp(altoCapa, 2.15, 2.95)
	local zCapa = zEsp + (if esFremen then 0.16 else 0.24 * e)
	local anchoPano = math.max(0.56, 0.66 * e)
	for i, dato in { { x = 0, giro = 0 }, { x = -1, giro = -24 }, { x = 1, giro = 24 } } do
		local cf = base
			* CFrame.new(dato.x * (anchoPano * 0.84), yAlto - altoCapa / 2 + 0.08, zCapa - math.abs(dato.x) * 0.12 * e)
			* CFrame.Angles(math.rad(13), math.rad(dato.giro), 0)
		pieza(personaje, torso, "Capa" .. i, Enum.PartType.Block, Vector3.new(anchoPano, altoCapa, 0.06), cf, colores.capa, Enum.Material.Fabric)
	end

	-- 2) Espalda: mochila recicladora Fremen (visible SOBRE la capa) o placa dorsal redondeada (Atreides/Harkonnen)
	if esFremen then
		local diam = 0.42 * e
		local zDeposito = zCapa + 0.08 + diam / 2
		for i, x in { -0.25 * e, 0.25 * e } do
			local cf = base * CFrame.new(x, 0.04 * e, zDeposito) * CFrame.Angles(0, 0, math.rad(90))
			pieza(personaje, torso, "DepositoDestiltraje" .. i, Enum.PartType.Cylinder, Vector3.new(1.15 * e, diam, diam), cf, colores.piernas, Enum.Material.Metal)
			pieza(personaje, torso, "TapaDeposito" .. i, Enum.PartType.Ball, Vector3.one * diam, base * CFrame.new(x, 0.61 * e, zDeposito), colores.acento:Lerp(colores.piernas, 0.45), Enum.Material.Metal)
		end
		-- Tubos de recogida de agua: de los depositos, por encima de los hombros, hasta el cuello
		for i, lado in { -1, 1 } do
			tubo(personaje, torso, base, "TuboDestiltraje" .. i, Vector3.new(0.25 * e * lado, 0.62 * e, zDeposito), Vector3.new(0.32 * e * lado, yAlto + 0.08, 0), 0.095 * e, Color3.fromRGB(46, 40, 34))
			tubo(personaje, torso, base, "TuboCuello" .. i, Vector3.new(0.32 * e * lado, yAlto + 0.08, 0), Vector3.new(0.14 * e * lado, yAlto - 0.05, -zEsp - 0.04), 0.095 * e, Color3.fromRGB(46, 40, 34))
		end
	else
		local cf = base * CFrame.new(0, 0.1 * e, zEsp + 0.08 * e) * CFrame.Angles(0, math.rad(90), 0)
		pieza(personaje, torso, "PlacaDorsal", Enum.PartType.Cylinder, Vector3.new(0.16 * e, 1.25 * e, 1.25 * e), cf, colores.torso:Lerp(Color3.new(0, 0, 0), 0.25), Enum.Material.Metal)
	end

	-- 3) Cuello: anillo del destiltraje o gorguera de armadura
	pieza(personaje, torso, "Gorguera", Enum.PartType.Cylinder, Vector3.new(0.22 * e, 0.62 * e, 0.62 * e), base * CFrame.new(0, yAlto + 0.04, 0) * CFrame.Angles(0, 0, math.rad(90)), if esFremen then colores.piernas else colores.acento:Lerp(colores.torso, 0.55), Enum.Material.Metal)

	-- 4) Hombreras redondas (armadura) o costuras del destiltraje (bolas pequenas)
	local diamHombro = if esFremen then 0.42 * e else 0.78 * e
	for i, lado in { -1, 1 } do
		local cf = base * CFrame.new((torso.Size.X / 2 + diamHombro * 0.12) * lado, yAlto - diamHombro * 0.2, 0)
		pieza(personaje, torso, "Hombrera" .. i, Enum.PartType.Ball, Vector3.one * diamHombro, cf, if esFremen then colores.torso else colores.torso:Lerp(colores.acento, 0.15), Enum.Material.Metal)
	end

	-- 5) Insignia redonda de faccion en el pecho
	local cfInsignia = base * CFrame.new(0.28 * e, 0.28 * e, -(zEsp + 0.03)) * CFrame.Angles(0, math.rad(90), 0)
	pieza(personaje, torso, "InsigniaPecho", Enum.PartType.Cylinder, Vector3.new(0.06, 0.36 * e, 0.36 * e), cfInsignia, colores.acento, Enum.Material.Metal)

	-- 6) Capucha Fremen: elipsoide ajustada a los 3 ejes reales de la cabeza con tono del traje contrastado
	if esFremen and conCapucha ~= false and cabeza then
		local sx = math.max(cabeza.Size.X * 1.44, 1.08)
		local sy = math.max(cabeza.Size.Y * 1.24, 1.22)
		local sz = math.max(cabeza.Size.Z * 1.38, 1.16)
		local cf = cabeza.CFrame * CFrame.new(0, cabeza.Size.Y * 0.07, cabeza.Size.Z * 0.3)
		local colorCapucha = colores.torso:Lerp(colores.capa, 0.45)
		local capucha = pieza(personaje, cabeza, "Capucha", Enum.PartType.Block, Vector3.new(sx, sy, sz), cf, colorCapucha, Enum.Material.Fabric)
		local malla = Instance.new("SpecialMesh")
		malla.MeshType = Enum.MeshType.Sphere
		malla.Parent = capucha
	end
end

return TrajeDune
