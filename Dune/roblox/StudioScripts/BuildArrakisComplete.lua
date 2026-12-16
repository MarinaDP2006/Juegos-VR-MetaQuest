-- DUNE / ARRAKIS COMPLETO: mapa cuadrado, 3 bases con estructuras, agua central,
-- Sietch Tabr subterráneo con cueva y agujeros, NPC con trajes/pelo/armas y Shai-Hulud.
-- Ejecutar UNA vez en Vista > Barra de comandos (Edit), con copia de seguridad.
local Workspace = game:GetService("Workspace")
local Terrain = Workspace.Terrain
local SIZE, HALF = 2000, 1000
local rng = Random.new(16122026)

for _, name in ipairs({"ArrakisPopulation","ArrakisSquare","ArrakisComplete","Arrakis Limestone Outpost","Carthag Blackstone Industrial Outpost","Tabr Sandstone Refuge","Sandstone Water Refuge"}) do
	local old = Workspace:FindFirstChild(name)
	if old then old:Destroy() end
end
Terrain:Clear()
local baseplate = Workspace:FindFirstChild("Baseplate")
if baseplate then baseplate:Destroy() end
Terrain:FillBlock(CFrame.new(0,-26,0), Vector3.new(SIZE,52,SIZE), Enum.Material.Sand)
local baseCenters = {Vector3.new(-620,0,-620), Vector3.new(620,0,-620), Vector3.new(0,0,650)}
local function clearOf(x,z,r)
	if math.sqrt(x*x+z*z) < 280 then return false end
	for _,b in ipairs(baseCenters) do if math.sqrt((x-b.X)^2+(z-b.Z)^2) < r then return false end end
	return true
end
for _=1,320 do
	local x,z = rng:NextNumber(-920,920), rng:NextNumber(-920,920)
	if clearOf(x,z,330) then local r=rng:NextNumber(70,200); Terrain:FillBall(Vector3.new(x,-r*0.74,z),r,Enum.Material.Sand) end
end
for x=-940,940,80 do local h=rng:NextNumber(100,185); Terrain:FillBall(Vector3.new(x+rng:NextNumber(-25,25),h*0.16,-905+rng:NextNumber(-35,35)),h,Enum.Material.Rock) end
-- Agua central protegida
Terrain:FillCylinder(CFrame.new(0,-8,0),30,320,Enum.Material.Rock)
Terrain:FillCylinder(CFrame.new(0,2,0),20,250,Enum.Material.Water)
for i=1,32 do local a=i/32*math.pi*2; Terrain:FillBall(Vector3.new(math.cos(a)*305,4,math.sin(a)*305),rng:NextNumber(42,68),Enum.Material.Rock) end
-- Borde cuadrado rocoso
for side=1,4 do for t=-1000,1000,90 do
	local x,z
	if side==1 then x,z=t,-1000 elseif side==2 then x,z=t,1000 elseif side==3 then x,z=-1000,t else x,z=1000,t end
	local h=rng:NextNumber(90,165); Terrain:FillBall(Vector3.new(x,h*0.14,z),h,Enum.Material.Rock)
end end

local root = Instance.new("Folder"); root.Name="ArrakisComplete"; root.Parent=Workspace
local function folder(name) local f=Instance.new("Folder"); f.Name=name; f.Parent=root; return f end
local structures, npcs, props = folder("Structures"), folder("NPC"), folder("Props")
local function part(parent,name,size,cframe,color,material,shape,transparency)
	local p=Instance.new("Part"); p.Name=name; p.Size=size; p.CFrame=cframe; p.Color=color
	p.Material=material or Enum.Material.SmoothPlastic; p.Anchored=true
	p.TopSurface=Enum.SurfaceType.Smooth; p.BottomSurface=Enum.SurfaceType.Smooth
	if shape then p.Shape=shape end
	if shape==Enum.PartType.Cylinder and size.Y>=size.X and name~="CentralWater" then
		p.CFrame=cframe*CFrame.Angles(0,0,math.rad(90))
	end
	if transparency then p.Transparency=transparency end
	p.Parent=parent; return p
end
local function groundY(x,z)
	local params=RaycastParams.new(); params.FilterType=Enum.RaycastFilterType.Include; params.FilterDescendantsInstances={Terrain}
	local hit=Workspace:Raycast(Vector3.new(x,260,z),Vector3.new(0,-520,0),params)
	return hit and hit.Position.Y or 0
end
local sandStone=Color3.fromRGB(196,164,120); local paleStone=Color3.fromRGB(222,205,175)
local darkMetal=Color3.fromRGB(28,28,34); local steel=Color3.fromRGB(92,96,104)
local atreides=Color3.fromRGB(35,72,81); local harkonnen=Color3.fromRGB(16,16,20); local fremen=Color3.fromRGB(120,79,49)

-- Lámina de agua y rutas
local water=part(structures,"CentralWater",Vector3.new(455,3,455),CFrame.new(0,5,0)*CFrame.Angles(0,0,math.rad(90)),Color3.fromRGB(35,105,125),Enum.Material.Glass,Enum.PartType.Cylinder,0.15)
local function road(x1,z1,x2,z2)
	local dx,dz=x2-x1,z2-z1; local len=math.sqrt(dx*dx+dz*dz)
	part(structures,"CaravanRoad",Vector3.new(36,1.4,len),CFrame.new((x1+x2)/2,1.4,(z1+z2)/2)*CFrame.Angles(0,math.atan2(dx,dz),0),Color3.fromRGB(160,120,84),Enum.Material.Sand)
end
road(0,0,-620,-620); road(0,0,620,-620); road(0,0,0,650); road(-620,-620,620,-620)
for _,c in ipairs({Vector3.new(-650,0,420),Vector3.new(650,0,420)}) do
	for _=1,110 do
		local s=part(props,"Spice",Vector3.new(rng:NextNumber(3,9),1,rng:NextNumber(3,9)),CFrame.new(c.X+rng:NextNumber(-200,200),2.2,c.Z+rng:NextNumber(-160,160)),Color3.fromRGB(255,150,60),Enum.Material.Neon)
		s.CanCollide=false; s.Transparency=0.25
	end
end

local function building(parent,cx,cz,w,h,d,color,material,roofColor)
	local y=groundY(cx,cz)
	part(parent,"Building",Vector3.new(w,h,d),CFrame.new(cx,y+h/2,cz),color,material)
	part(parent,"Roof",Vector3.new(w+4,3,d+4),CFrame.new(cx,y+h+1.5,cz),roofColor or color,material)
	-- Puerta y ventanas iluminadas
	part(parent,"Door",Vector3.new(7,13,1),CFrame.new(cx,y+6.5,cz-d/2-0.4),Color3.fromRGB(35,28,22),Enum.Material.Wood)
	for i=-1,1 do
		local win=part(parent,"Window",Vector3.new(5,6,0.6),CFrame.new(cx+i*(w/3.2),y+h*0.62,cz-d/2-0.3),Color3.fromRGB(255,205,130),Enum.Material.Neon)
		win.CanCollide=false
	end
	return y
end
local function tower(parent,cx,cz,h,color,material)
	local y=groundY(cx,cz)
	part(parent,"Tower",Vector3.new(26,h,26),CFrame.new(cx,y+h/2,cz),color,material,Enum.PartType.Cylinder)
	part(parent,"TowerTop",Vector3.new(34,5,34),CFrame.new(cx,y+h+2.5,cz),color,material,Enum.PartType.Cylinder)
	local lamp=part(parent,"Beacon",Vector3.new(4,4,4),CFrame.new(cx,y+h+8,cz),Color3.fromRGB(255,190,110),Enum.Material.Neon,Enum.PartType.Ball)
	local light=Instance.new("PointLight"); light.Color=Color3.fromRGB(255,190,110); light.Brightness=2; light.Range=70; light.Parent=lamp
end
local function wallRing(parent,cx,cz,radius,height,color,material,gapAngle)
	for i=1,36 do
		local a=i/36*math.pi*2
		if math.abs(((a-gapAngle+math.pi)%(math.pi*2))-math.pi) > 0.22 then
			local x,z=cx+math.cos(a)*radius,cz+math.sin(a)*radius
			local y=groundY(x,z)
			part(parent,"Wall",Vector3.new(52,height,7),CFrame.new(x,y+height/2,z)*CFrame.Angles(0,-a+math.pi/2,0),color,material)
		end
	end
end

-- ARRAKEEN (Atreides): ciudad de piedra, palacio, puerto, torres y muralla
local arr=folder("Arrakeen")
wallRing(arr,-620,-620,285,34,paleStone,Enum.Material.Limestone,math.rad(45))
building(arr,-620,-700,150,72,95,paleStone,Enum.Material.Limestone,atreides) -- palacio
tower(arr,-700,-700,120,paleStone,Enum.Material.Limestone); tower(arr,-540,-700,120,paleStone,Enum.Material.Limestone)
for i=1,14 do
	local a=i/14*math.pi*2; local r=rng:NextNumber(120,235)
	building(arr,-620+math.cos(a)*r,-620+math.sin(a)*r,rng:NextNumber(42,78),rng:NextNumber(28,58),rng:NextNumber(42,78),sandStone,Enum.Material.Limestone,atreides)
end
part(arr,"LandingPad",Vector3.new(150,3,150),CFrame.new(-430,groundY(-430,-430)+1.5,-430),steel,Enum.Material.Metal,Enum.PartType.Cylinder)

-- CARTHAG (Harkonnen): industria oscura, chimeneas, maquinaria y muralla negra
local car=folder("Carthag")
wallRing(car,620,-620,295,42,darkMetal,Enum.Material.Metal,math.rad(135))
building(car,620,-710,175,88,105,darkMetal,Enum.Material.Metal,harkonnen)
tower(car,520,-710,135,darkMetal,Enum.Material.Metal); tower(car,720,-710,135,darkMetal,Enum.Material.Metal)
for i=1,12 do
	local a=i/12*math.pi*2; local r=rng:NextNumber(125,240)
	building(car,620+math.cos(a)*r,-620+math.sin(a)*r,rng:NextNumber(46,84),rng:NextNumber(32,66),rng:NextNumber(46,84),Color3.fromRGB(42,42,48),Enum.Material.Metal,steel)
end
for i=1,6 do
	local x,z=620+rng:NextNumber(-190,190),-620+rng:NextNumber(-190,190); local y=groundY(x,z)
	part(car,"Chimney",Vector3.new(15,95,15),CFrame.new(x,y+47,z),darkMetal,Enum.Material.Metal,Enum.PartType.Cylinder)
	local glow=part(car,"FurnaceGlow",Vector3.new(10,10,10),CFrame.new(x,y+98,z),Color3.fromRGB(255,90,40),Enum.Material.Neon,Enum.PartType.Ball)
	local light=Instance.new("PointLight"); light.Color=Color3.fromRGB(255,100,50); light.Brightness=2; light.Range=65; light.Parent=glow
end
part(car,"LandingPad",Vector3.new(150,3,150),CFrame.new(430,groundY(430,-430)+1.5,-430),darkMetal,Enum.Material.Metal,Enum.PartType.Cylinder)

-- SIETCH TABR (Fremen): montaña hueca, cueva subterránea con agujeros de luz, sala común y cisternas
local sie=folder("SietchTabr")
-- Cúpula rocosa con entrada: anillo de rocas dejando boca al norte
for i=1,30 do
	local a=i/30*math.pi*2
	if math.abs(((a+math.pi/2+math.pi)%(math.pi*2))-math.pi) > 0.34 then
		local x,z=math.cos(a)*245,650+math.sin(a)*245
		Terrain:FillBall(Vector3.new(x,28,z),rng:NextNumber(85,135),Enum.Material.Rock)
	end
end
-- Sala común subterránea: suelo, techo con agujeros, columnas y cisternas
local caveY=-34
Terrain:FillBlock(CFrame.new(0,caveY+30,650),Vector3.new(380,62,380),Enum.Material.Air)
part(sie,"CaveFloor",Vector3.new(360,4,360),CFrame.new(0,caveY,650),Color3.fromRGB(112,88,64),Enum.Material.Rock)
for i=1,18 do
	local a=i/18*math.pi*2
	part(sie,"CaveColumn",Vector3.new(13,58,13),CFrame.new(math.cos(a)*150,caveY+29,650+math.sin(a)*150),Color3.fromRGB(96,74,54),Enum.Material.Rock,Enum.PartType.Cylinder)
end
for i=1,10 do
	local x,z=rng:NextNumber(-140,140),650+rng:NextNumber(-140,140)
	part(sie,"LightHoleRim",Vector3.new(26,4,26),CFrame.new(x,caveY+60,z),Color3.fromRGB(130,102,74),Enum.Material.Rock,Enum.PartType.Cylinder)
	local shaft=part(sie,"LightShaft",Vector3.new(15,58,15),CFrame.new(x,caveY+30,z),Color3.fromRGB(255,220,160),Enum.Material.Neon,Enum.PartType.Cylinder,0.82)
	shaft.CanCollide=false
end
for i=1,5 do
	local x,z=-110+i*55,760
	part(sie,"WaterCistern",Vector3.new(30,26,30),CFrame.new(x,caveY+15,z),Color3.fromRGB(70,95,100),Enum.Material.Metal,Enum.PartType.Cylinder)
	part(sie,"CisternWater",Vector3.new(26,2,26),CFrame.new(x,caveY+29,z),Color3.fromRGB(40,115,135),Enum.Material.Glass,Enum.PartType.Cylinder,0.15)
end
-- Rampa de entrada a la cueva
part(sie,"CaveRamp",Vector3.new(54,3,190),CFrame.new(0,-12,455)*CFrame.Angles(math.rad(-13),0,0),Color3.fromRGB(150,116,82),Enum.Material.Rock)
-- Arco de entrada y lámparas del sietch
part(sie,"EntranceArchL",Vector3.new(12,52,12),CFrame.new(-34,groundY(-34,420)+26,420),Color3.fromRGB(120,94,68),Enum.Material.Rock)
part(sie,"EntranceArchR",Vector3.new(12,52,12),CFrame.new(34,groundY(34,420)+26,420),Color3.fromRGB(120,94,68),Enum.Material.Rock)
part(sie,"EntranceArchTop",Vector3.new(82,12,14),CFrame.new(0,groundY(0,420)+56,420),Color3.fromRGB(120,94,68),Enum.Material.Rock)

-- NPC detallados: traje por facción, pelo, piel, armas personalizadas y nombre
local function makeNPC(def,index)
	local model=Instance.new("Model"); model.Name=def.id; model.Parent=npcs
	local y=def.y or groundY(def.x,def.z)
	local facing=CFrame.lookAt(Vector3.new(def.x,y,def.z),Vector3.new(def.x+def.fx,y,def.z+def.fz))
	local function limb(name,size,offset,color,material,shape)
		local p=part(model,name,size,facing*CFrame.new(offset),color,material,shape)
		p.Anchored=false; p.CanCollide=false; return p
	end
	local suit,accent,skin=def.suit,def.accent,def.skin
	limb("Torso",Vector3.new(2,2,1),Vector3.new(0,3.1,0),suit,Enum.Material.Fabric)
	limb("Head",Vector3.new(1.05,1.15,1.05),Vector3.new(0,4.75,0),skin)
	-- Pelo: casquete + mechones según estilo
	if def.hairStyle~="bald" then
		limb("Hair",Vector3.new(1.18,0.55,1.18),Vector3.new(0,5.32,-0.04),def.hair,Enum.Material.Fabric)
		if def.hairStyle=="long" then limb("HairBack",Vector3.new(1.1,1.7,0.35),Vector3.new(0,4.55,0.48),def.hair,Enum.Material.Fabric) end
		if def.hairStyle=="beard" then limb("Beard",Vector3.new(0.95,0.8,0.3),Vector3.new(0,4.28,-0.5),def.hair,Enum.Material.Fabric) end
	end
	limb("Left Arm",Vector3.new(0.68,2,0.68),Vector3.new(-1.34,3.1,0),suit,Enum.Material.Fabric)
	limb("Right Arm",Vector3.new(0.68,2,0.68),Vector3.new(1.34,3.1,0),suit,Enum.Material.Fabric)
	limb("Left Leg",Vector3.new(0.78,2.1,0.78),Vector3.new(-0.5,1.05,0),accent,Enum.Material.Fabric)
	limb("Right Leg",Vector3.new(0.78,2.1,0.78),Vector3.new(0.5,1.05,0),accent,Enum.Material.Fabric)
	limb("BootsL",Vector3.new(0.85,0.45,1.15),Vector3.new(-0.5,0.22,-0.12),Color3.fromRGB(42,32,24),Enum.Material.Leather)
	limb("BootsR",Vector3.new(0.85,0.45,1.15),Vector3.new(0.5,0.22,-0.12),Color3.fromRGB(42,32,24),Enum.Material.Leather)
	limb("Backpack",Vector3.new(1.5,1.7,0.55),Vector3.new(0,3.25,0.78),accent,Enum.Material.Metal)
	limb("Belt",Vector3.new(2.05,0.35,1.05),Vector3.new(0,2.05,0),accent,Enum.Material.Leather)
	limb("ChestPlate",Vector3.new(1.7,1.25,0.22),Vector3.new(0,3.35,-0.58),accent,Enum.Material.Metal)
	if def.hood then
		limb("Hood",Vector3.new(1.45,0.55,1.45),Vector3.new(0,5.38,0.08),suit,Enum.Material.Fabric)
		limb("Mask",Vector3.new(1.0,0.55,0.2),Vector3.new(0,4.52,-0.56),accent,Enum.Material.Fabric)
		limb("TubeL",Vector3.new(0.18,1.5,0.18),Vector3.new(-0.72,3.7,-0.45),accent,Enum.Material.Rubber)
		limb("TubeR",Vector3.new(0.18,1.5,0.18),Vector3.new(0.72,3.7,-0.45),accent,Enum.Material.Rubber)
	end
	if def.helmet then limb("Helmet",Vector3.new(1.35,0.72,1.35),Vector3.new(0,5.28,0),accent,Enum.Material.Metal) end
	if def.cape then limb("Cape",Vector3.new(2.1,3.1,0.16),Vector3.new(0,2.85,0.74),accent,Enum.Material.Fabric) end
	-- Armas personalizadas
	if def.weapon=="crysknife" then
		limb("Crysknife",Vector3.new(0.13,1.55,0.34),Vector3.new(1.72,2.0,-0.25),Color3.fromRGB(238,230,205),Enum.Material.Metal)
		limb("CrysknifeGrip",Vector3.new(0.2,0.55,0.24),Vector3.new(1.72,1.15,-0.25),Color3.fromRGB(70,48,30),Enum.Material.Leather)
	elseif def.weapon=="sword" then
		limb("Sword",Vector3.new(0.12,2.6,0.3),Vector3.new(1.75,2.35,-0.25),Color3.fromRGB(215,220,228),Enum.Material.Metal)
		limb("SwordGuard",Vector3.new(0.55,0.16,0.4),Vector3.new(1.75,1.05,-0.25),accent,Enum.Material.Metal)
	elseif def.weapon=="rifle" then
		limb("Rifle",Vector3.new(0.28,0.42,2.5),Vector3.new(1.05,3.45,-0.75),darkMetal,Enum.Material.Metal)
		limb("RifleBarrel",Vector3.new(0.16,0.16,1.1),Vector3.new(1.05,3.55,-2.45),steel,Enum.Material.Metal)
	elseif def.weapon=="hooks" then
		limb("MakerHookL",Vector3.new(0.15,1.9,0.15),Vector3.new(-1.72,2.1,0),Color3.fromRGB(215,205,185),Enum.Material.Metal)
		limb("MakerHookR",Vector3.new(0.15,1.9,0.15),Vector3.new(1.72,2.1,0),Color3.fromRGB(215,205,185),Enum.Material.Metal)
	end
	local humanoid=Instance.new("Humanoid"); humanoid.DisplayName=def.label; humanoid.MaxHealth=100; humanoid.Health=100; humanoid.WalkSpeed=9; humanoid.Parent=model
	local rootPart=limb("HumanoidRootPart",Vector3.new(2,2,1),Vector3.new(0,3.1,0),suit); rootPart.Transparency=1
	model.PrimaryPart=rootPart
	for _,p in ipairs(model:GetChildren()) do
		if p:IsA("BasePart") and p~=rootPart then local w=Instance.new("WeldConstraint"); w.Part0=rootPart; w.Part1=p; w.Parent=p end
	end
	model:SetAttribute("HomeX",def.x); model:SetAttribute("HomeZ",def.z); model:SetAttribute("Faction",def.faction); model:SetAttribute("Role",def.role)
	local torso=model:FindFirstChild("Torso")
	local billboard=Instance.new("BillboardGui"); billboard.Size=UDim2.fromScale(6.5,1.25); billboard.StudsOffset=Vector3.new(0,3.7,0); billboard.Parent=torso
	local text=Instance.new("TextLabel"); text.Size=UDim2.fromScale(1,1); text.BackgroundTransparency=1; text.Text=def.label
	text.Font=Enum.Font.GothamMedium; text.TextScaled=true; text.TextColor3=Color3.fromRGB(246,234,208); text.TextStrokeTransparency=0.3; text.Parent=billboard
end
local skins={Color3.fromRGB(226,184,145),Color3.fromRGB(198,150,110),Color3.fromRGB(160,112,78),Color3.fromRGB(120,82,58)}
local people={
	{id="NPC_Atreides_Guardia",label="Guardia Atreides",faction="ATREIDES",role="guardia",x=-585,z=-545,fx=1,fz=1,suit=atreides,accent=Color3.fromRGB(24,38,48),skin=skins[1],hair=Color3.fromRGB(45,32,22),hairStyle="short",helmet=true,weapon="rifle"},
	{id="NPC_Atreides_Tecnico",label="Técnica Atreides",faction="ATREIDES",role="tecnico",x=-660,z=-600,fx=1,fz=0,suit=atreides,accent=Color3.fromRGB(24,38,48),skin=skins[2],hair=Color3.fromRGB(90,55,30),hairStyle="long",weapon="crysknife"},
	{id="NPC_Atreides_Civil",label="Civil de Arrakeen",faction="ATREIDES",role="civil",x=-560,z=-660,fx=-1,fz=0,suit=Color3.fromRGB(150,132,105),accent=atreides,skin=skins[3],hair=Color3.fromRGB(30,24,20),hairStyle="beard",cape=true,weapon="sword"},
	{id="NPC_Harkonnen_Guardia",label="Guardia Harkonnen",faction="HARKONNEN",role="guardia",x=585,z=-545,fx=-1,fz=1,suit=harkonnen,accent=steel,skin=Color3.fromRGB(232,220,205),hair=Color3.fromRGB(20,20,20),hairStyle="bald",helmet=true,weapon="rifle"},
	{id="NPC_Harkonnen_Operario",label="Operario de Carthag",faction="HARKONNEN",role="operario",x=665,z=-600,fx=-1,fz=0,suit=harkonnen,accent=steel,skin=skins[2],hair=Color3.fromRGB(25,25,25),hairStyle="short",weapon="sword"},
	{id="NPC_Harkonnen_Oficial",label="Oficial Harkonnen",faction="HARKONNEN",role="oficial",x=560,z=-665,fx=1,fz=0,suit=harkonnen,accent=Color3.fromRGB(10,10,14),skin=Color3.fromRGB(232,220,205),hair=Color3.fromRGB(15,15,15),hairStyle="bald",cape=true,weapon="sword"},
	{id="NPC_Fremen_Guardia",label="Guardia Fremen",faction="FREMEN",role="guardia",x=26,z=405,fx=0,fz=-1,suit=fremen,accent=Color3.fromRGB(74,52,34),skin=skins[3],hair=Color3.fromRGB(35,26,20),hairStyle="beard",hood=true,weapon="hooks"},
	{id="NPC_Fremen_Cisterna",label="Guardiana del agua",faction="FREMEN",role="cisterna",x=-70,z=700,y=-32,fx=1,fz=0,suit=fremen,accent=Color3.fromRGB(74,52,34),skin=skins[2],hair=Color3.fromRGB(45,32,22),hairStyle="long",hood=true,weapon="crysknife"},
	{id="NPC_Fremen_Explorador",label="Explorador Fremen",faction="FREMEN",role="explorador",x=-42,z=390,fx=1,fz=-1,suit=fremen,accent=Color3.fromRGB(74,52,34),skin=skins[4],hair=Color3.fromRGB(25,20,16),hairStyle="short",hood=true,cape=true,weapon="hooks"},
	{id="NPC_Fremen_Civil",label="Civil del sietch",faction="FREMEN",role="civil",x=65,z=665,y=-32,fx=-1,fz=0,suit=Color3.fromRGB(158,124,88),accent=Color3.fromRGB(74,52,34),skin=skins[3],hair=Color3.fromRGB(60,42,28),hairStyle="long",hood=true,weapon="crysknife"},
	{id="ICON_PAUL_ATREIDES",label="Paul Atreides",faction="ATREIDES",role="iconico",x=-470,z=-470,fx=1,fz=1,suit=Color3.fromRGB(52,58,60),accent=atreides,skin=skins[1],hair=Color3.fromRGB(52,36,24),hairStyle="short",cape=true,weapon="crysknife"},
	{id="ICON_FEYD_RAUTHA",label="Feyd-Rautha",faction="HARKONNEN",role="iconico",x=470,z=-470,fx=-1,fz=1,suit=Color3.fromRGB(10,10,14),accent=steel,skin=Color3.fromRGB(238,228,212),hair=Color3.fromRGB(15,15,15),hairStyle="bald",cape=true,weapon="sword"},
	{id="ICON_STILGAR",label="Stilgar",faction="FREMEN",role="iconico",x=0,z=372,fx=0,fz=-1,suit=fremen,accent=Color3.fromRGB(74,52,34),skin=skins[3],hair=Color3.fromRGB(70,62,55),hairStyle="beard",hood=true,weapon="hooks"},
}
for i,def in ipairs(people) do makeNPC(def,i) end

-- SHAI-HULUD segmentado bajo la arena del Erg oriental
local worm=Instance.new("Model"); worm.Name="SHAI_HULUD"; worm.Parent=root
local wormColor=Color3.fromRGB(150,112,78)
for i=1,18 do
	local radius=34 - i*0.9
	local seg=part(worm,"Segment"..i,Vector3.new(radius*2,radius*2,radius*1.7),CFrame.new(650,-70,120+i*34),wormColor,Enum.Material.Rock,Enum.PartType.Ball)
	seg.Anchored=true
	-- Anillos de placas
	local ring=part(worm,"PlateRing"..i,Vector3.new(radius*2.12,radius*2.12,5),CFrame.new(650,-70,120+i*34-12),Color3.fromRGB(118,86,58),Enum.Material.Rock,Enum.PartType.Cylinder)
	ring.CFrame=CFrame.new(650,-70,120+i*34-12)*CFrame.Angles(math.rad(90),0,0)
end
-- Boca con anillos concéntricos y dientes
for i=1,4 do
	local r=36-i*6
	local mouth=part(worm,"MouthRing"..i,Vector3.new(r*2,r*2,6),CFrame.new(650,-70,104-i*7),Color3.fromRGB(92,64,44),Enum.Material.Rock,Enum.PartType.Cylinder)
	mouth.CFrame=CFrame.new(650,-70,104-i*7)*CFrame.Angles(math.rad(90),0,0)
end
for i=1,24 do
	local a=i/24*math.pi*2
	local tooth=part(worm,"Tooth",Vector3.new(2.2,9,2.2),CFrame.new(650+math.cos(a)*27,-70+math.sin(a)*27,92)*CFrame.Angles(math.sin(a)*0.5,0,-math.cos(a)*0.5),Color3.fromRGB(232,222,198),Enum.Material.SmoothPlastic)
end
local seat=Instance.new("Seat"); seat.Name="WormSeat"; seat.Size=Vector3.new(5,1,5); seat.CFrame=CFrame.new(650,-32,220)
seat.Color=fremen; seat.Material=Enum.Material.Leather; seat.Anchored=true; seat.Parent=worm

print("Arrakis COMPLETO: cuadrado 2000x2000, agua central, Arrakeen, Carthag, Sietch Tabr subterráneo con agujeros, 13 personajes con trajes/pelo/armas y Shai-Hulud segmentado. Guarda solo si se ve bien.")
