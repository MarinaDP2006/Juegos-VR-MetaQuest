-- DUNE — ARRakis | Interfaz v1
-- LocalScript: StarterPlayer/StarterPlayerScripts/DuneInterface.client.lua
-- Interfaz, selección de facción y cartografía 2D; sin terreno ni mecánicas conectadas.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local MarketplaceService=game:GetService("MarketplaceService")
local SoundService=game:GetService("SoundService")
local TweenService=game:GetService("TweenService")
local UserInputService=game:GetService("UserInputService")
local Lighting=game:GetService("Lighting")
local RunService=game:GetService("RunService")
local player=Players.LocalPlayer
local gui=Instance.new("ScreenGui")
gui.Name="DuneInterface"; gui.IgnoreGuiInset=true; gui.ResetOnSpawn=false; gui.DisplayOrder=20; gui.Parent=player:WaitForChild("PlayerGui")
local root=Instance.new("Frame"); root.Name="UIRoot"; root.Size=UDim2.fromScale(1,1); root.BackgroundTransparency=1; root.Parent=gui

local C={ink=Color3.fromRGB(11,13,14),panel=Color3.fromRGB(21,23,23),panel2=Color3.fromRGB(31,32,30),sand=Color3.fromRGB(207,170,112),paper=Color3.fromRGB(241,226,199),muted=Color3.fromRGB(155,148,133),rust=Color3.fromRGB(133,55,39),green=Color3.fromRGB(96,114,86),atreides=Color3.fromRGB(35,72,81),harkonnen=Color3.fromRGB(54,58,62),fremen=Color3.fromRGB(120,79,49)}
local function new(class,parent,props) local x=Instance.new(class); for k,v in pairs(props or {}) do x[k]=v end; x.Parent=parent; return x end
local function corner(o,r) new("UICorner",o,{CornerRadius=UDim.new(0,r or 3)}) end
local function stroke(o,color,alpha) new("UIStroke",o,{Color=color or C.sand,Transparency=alpha or .55,Thickness=1}) end
local function label(parent,name,value,size,pos,font,color,align)
 return new("TextLabel",parent,{Name=name,Text=value,Size=size,Position=pos,BackgroundTransparency=1,Font=font or Enum.Font.Gotham,TextColor3=color or C.paper,TextScaled=true,TextWrapped=true,TextXAlignment=align or Enum.TextXAlignment.Left})
end
local function button(parent,name,value,size,pos,primary)
 local b=new("TextButton",parent,{Name=name,Text=value,Size=size,Position=pos,BackgroundColor3=primary and C.rust or C.panel,BackgroundTransparency=primary and 0 or .12,BorderSizePixel=0,AutoButtonColor=false,Font=Enum.Font.GothamMedium,TextColor3=C.paper,TextScaled=true,TextWrapped=true})
 corner(b,3); stroke(b,primary and C.paper or C.sand,primary and .68 or .48)
 b.MouseEnter:Connect(function() TweenService:Create(b,TweenInfo.new(.12),{BackgroundColor3=C.rust}):Play() end)
 b.MouseLeave:Connect(function() TweenService:Create(b,TweenInfo.new(.12),{BackgroundColor3=primary and C.rust or C.panel}):Play() end)
 return b
end
local function page(name,color)
 local f=new("Frame",root,{Name=name,Size=UDim2.fromScale(1,1),BackgroundColor3=color or C.ink,BackgroundTransparency=.08,Visible=false})
 return f
end
local function header(parent,title,sub)
 label(parent,"Kicker","CRÓNICAS DE ARRAKIS     /     DUNE",UDim2.fromScale(.8,.035),UDim2.fromScale(.1,.07),Enum.Font.GothamMedium,C.sand)
 label(parent,"Heading",title,UDim2.fromScale(.8,.12),UDim2.fromScale(.1,.13),Enum.Font.Garamond,C.paper,Enum.TextXAlignment.Center)
 if sub then label(parent,"Subheading",sub,UDim2.fromScale(.8,.045),UDim2.fromScale(.1,.25),Enum.Font.Gotham,C.muted,Enum.TextXAlignment.Center) end
end
local avatarShouldBeVisible=false
local function setAvatarVisible(visible) local character=player.Character; if not character then return end; for _,item in ipairs(character:GetDescendants()) do if item:IsA("BasePart") then item.LocalTransparencyModifier=visible and 0 or 1 elseif item:IsA("Decal") then item.Transparency=visible and 0 or 1 end end end
local function showOnly(p) for _,v in ipairs(root:GetChildren()) do if v:IsA("Frame") then v.Visible=(v==p) end end; avatarShouldBeVisible=(p.Name=="02_HUD" or p.Name=="03_Panel" or p.Name=="04_Pause"); setAvatarVisible(avatarShouldBeVisible); local cam=workspace.CurrentCamera; if cam then if p.Name=="00_Title" or p.Name=="01_Faction" then cam.CameraType=Enum.CameraType.Scriptable; cam.CFrame=CFrame.lookAt(Vector3.new(0,52,260),Vector3.new(0,12,0)) else cam.CameraType=Enum.CameraType.Custom; local ch=player.Character; local hum=ch and ch:FindFirstChildOfClass("Humanoid"); if hum then cam.CameraSubject=hum end end end end
local function bindCharacter(character) local function apply(item) if item:IsA("BasePart") then item.LocalTransparencyModifier=avatarShouldBeVisible and 0 or 1 elseif item:IsA("Decal") then item.Transparency=avatarShouldBeVisible and 0 or 1 end end; character.DescendantAdded:Connect(function(item) task.defer(apply,item) end); task.defer(function() character:WaitForChild("HumanoidRootPart",10); task.wait(.5); setAvatarVisible(avatarShouldBeVisible) end) end
if player.Character then bindCharacter(player.Character) end
player.CharacterAdded:Connect(bindCharacter)
player.CharacterAppearanceLoaded:Connect(function(character) task.defer(function() task.wait(.25); setAvatarVisible(avatarShouldBeVisible) end) end)
task.spawn(function() while gui.Parent do if not avatarShouldBeVisible then setAvatarVisible(false) end; task.wait(.25) end end)

-- Portada
local title=page("00_Title")
title.BackgroundTransparency=1
local shade=new("Frame",title,{Name="CinematicShade",Size=UDim2.fromScale(.72,1),BackgroundColor3=C.ink,BackgroundTransparency=.08,BorderSizePixel=0,ZIndex=0})
local gradient=new("UIGradient",shade,{Rotation=0,Color=ColorSequence.new(Color3.fromRGB(9,11,13),Color3.fromRGB(47,30,22)),Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.03),NumberSequenceKeypoint.new(.68,.18),NumberSequenceKeypoint.new(1,1)})})

local titleIconTexture=nil
local titleIconId=ReplicatedStorage:GetAttribute("DuneTitleIconId")
if titleIconId and titleIconId~=0 then titleIconTexture="rbxassetid://"..tostring(titleIconId) end
local titleIconDecal=ReplicatedStorage:FindFirstChild("DuneTitleIcon")
if titleIconDecal and titleIconDecal:IsA("Decal") then titleIconTexture=titleIconDecal.Texture end
if titleIconTexture then
 local icon=new("ImageLabel",title,{Name="TitleIcon",Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Image=titleIconTexture,ScaleType=Enum.ScaleType.Crop,ZIndex=0})
end
label(title,"Overline","UNA CRÓNICA DE ARRAKIS     •     SUPERVIVENCIA",UDim2.fromScale(.6,.04),UDim2.fromScale(.08,.2),Enum.Font.GothamMedium,C.sand)
label(title,"Logo","D U N E",UDim2.fromScale(.72,.22),UDim2.fromScale(.07,.25),Enum.Font.Garamond,C.paper)
label(title,"Planet","A R R A K I S",UDim2.fromScale(.36,.055),UDim2.fromScale(.095,.47),Enum.Font.GothamMedium,C.sand)
label(title,"Tagline","Sobrevive en Arrakis. O muere en la arena.",UDim2.fromScale(.58,.065),UDim2.fromScale(.09,.55),Enum.Font.Garamond,C.paper)
local start=button(title,"Begin","COMENZAR   →",UDim2.fromScale(.28,.075),UDim2.fromScale(.09,.68),true)
label(title,"Modes","+16     •     UN JUGADOR     •     PC / VR",UDim2.fromScale(.4,.035),UDim2.fromScale(.09,.89),Enum.Font.Gotham,C.muted)

-- Seleccion de faccion con escudo, ventajas previstas y guia de inicio.
local faction=page("01_Faction")
header(faction,"ELIGE TU FACCIÓN","Escoge un estandarte y consulta su doctrina antes de entrar.")
local cardRow=new("Frame",faction,{Name="Factions",Size=UDim2.fromScale(.56,.48),Position=UDim2.fromScale(.055,.35),BackgroundTransparency=1})
local cards={
 {"ATREIDES","Arrakeen",C.atreides,"ARRAKEEN  /  FACCIÓN ATREIDES","Ventajas previstas\nEquipo equilibrado, apoyo aliado y acceso a la ciudad imperial.","Honor, deber y especia. Arrakeen no se entrega: se defiende.",Enum.Font.GothamMedium},
 {"HARKONNEN","Carthag",C.harkonnen,"CARTHAG  /  FACCIÓN HARKONNEN","Ventajas previstas\nArmadura pesada, acceso industrial y control de rutas de especia.","La especia debe fluir. Carthag cobra su cuota en sangre y acero.",Enum.Font.GothamBlack},
 {"FREMEN","Sietch Tabr",C.fremen,"SIETCH TABR  /  FREMEN","Ventajas previstas\nConocimiento del desierto, refugios ocultos y ganchos de monta.","El agua es vida. La arena escucha. Shai-Hulud decide.",Enum.Font.Garamond}
}
local factionButtons={}
for i,d in ipairs(cards) do
 local b=button(cardRow,d[1],"",UDim2.fromScale(.31,1),UDim2.fromScale((i-1)*.34,0),false)
 b.BackgroundColor3=d[3]; b.BackgroundTransparency=.24; factionButtons[i]=b
 b.MouseEnter:Connect(function() TweenService:Create(b,TweenInfo.new(.16),{BackgroundColor3=d[3],BackgroundTransparency=.05}):Play() end)
 b.MouseLeave:Connect(function() TweenService:Create(b,TweenInfo.new(.16),{BackgroundColor3=d[3],BackgroundTransparency=.24}):Play() end)
 local seal=new("ViewportFrame",b,{Name="Seal",Size=UDim2.fromScale(.40,.37),Position=UDim2.fromScale(.30,.08),BackgroundColor3=C.ink,BackgroundTransparency=.14,BorderSizePixel=0,LightColor=Color3.fromRGB(255,239,210),Ambient=Color3.fromRGB(125,125,125)}); corner(seal,80); stroke(seal,d[3],.12)
 local emblemFolder=ReplicatedStorage:FindFirstChild("FactionEmblems"); local source=emblemFolder and emblemFolder:FindFirstChild(d[1])
 if not source then local glyph=label(seal,"Glyph",d[1]=="ATREIDES" and "♜" or d[1]=="HARKONNEN" and "☀" or "☾",UDim2.fromScale(.9,.9),UDim2.fromScale(.05,.05),Enum.Font.Garamond,C.paper,Enum.TextXAlignment.Center); glyph.Active=false end
 if source then local display=source:Clone(); display.Parent=seal; local camera=new("Camera",seal,{Name="EmblemCamera",FieldOfView=35}); seal.CurrentCamera=camera; local center,size=display:GetBoundingBox(); local distance=math.max(size.X,size.Y,size.Z)*2.1; camera.CFrame=CFrame.lookAt(center.Position+Vector3.new(distance,0,0),center.Position) end
 local house=label(b,"HouseName",d[1],UDim2.fromScale(.94,.16),UDim2.fromScale(.03,.52),d[7],C.paper,Enum.TextXAlignment.Center); house.Active=false
 local base=label(b,"BaseName",d[2],UDim2.fromScale(.9,.10),UDim2.fromScale(.05,.70),Enum.Font.Garamond,C.paper,Enum.TextXAlignment.Center); base.Active=false
 local prompt=label(b,"SelectPrompt","ELEGIR FACCIÓN",UDim2.fromScale(.9,.08),UDim2.fromScale(.05,.86),Enum.Font.Gotham,C.muted,Enum.TextXAlignment.Center); prompt.Active=false
end
local dossier=new("Frame",faction,{Name="FactionDossier",Size=UDim2.fromScale(.31,.48),Position=UDim2.fromScale(.64,.35),BackgroundColor3=C.panel,BackgroundTransparency=.09,BorderSizePixel=0}); corner(dossier,4); stroke(dossier,C.sand,.42)
local dossierTitle=label(dossier,"HouseTitle","SELECCIONA UN ESTANDAR",UDim2.fromScale(.9,.11),UDim2.fromScale(.05,.035),Enum.Font.GothamMedium,C.sand,Enum.TextXAlignment.Center)
local dossierHome=label(dossier,"HouseHome","",UDim2.fromScale(.9,.07),UDim2.fromScale(.05,.15),Enum.Font.Gotham,C.paper,Enum.TextXAlignment.Center)
label(dossier,"BenefitHeading","VENTAJAS",UDim2.fromScale(.9,.06),UDim2.fromScale(.06,.27),Enum.Font.GothamMedium,C.sand)
local benefitBody=label(dossier,"Benefits","Selecciona una facción para ver sus ventajas.",UDim2.fromScale(.88,.20),UDim2.fromScale(.06,.33),Enum.Font.Garamond,C.paper)
label(dossier,"DoctrineHeading","DOCTRINA",UDim2.fromScale(.9,.06),UDim2.fromScale(.06,.56),Enum.Font.GothamMedium,C.sand)
local doctrineBody=label(dossier,"Doctrine","Cada facción ve Arrakis de una forma. Elige la tuya.",UDim2.fromScale(.88,.29),UDim2.fromScale(.06,.62),Enum.Font.Garamond,C.paper)
local dossierHint=label(dossier,"PreviewNote","Elige bien: cada facción empieza en su base.",UDim2.fromScale(.88,.07),UDim2.fromScale(.06,.92),Enum.Font.Gotham,C.muted,Enum.TextXAlignment.Center)
local selected=label(faction,"Selection","SELECCIONA UNA FACCIÓN",UDim2.fromScale(.54,.04),UDim2.fromScale(.06,.84),Enum.Font.GothamMedium,C.muted,Enum.TextXAlignment.Center)
local confirm=button(faction,"ConfirmFaction","ENTRAR EN ARRAKIS  →",UDim2.fromScale(.31,.065),UDim2.fromScale(.64,.86),true); confirm.Active=false; confirm.AutoButtonColor=false; confirm.BackgroundTransparency=.45; confirm.Text="SELECCIONA UNA FACCIÓN"
local backFaction=button(faction,"Back","← VOLVER",UDim2.fromScale(.16,.055),UDim2.fromScale(.06,.91),false)
local chosen=nil; local chosenHome=nil
for i,b in ipairs(factionButtons) do b.MouseButton1Click:Connect(function()
 chosen=cards[i][1]; selected.Text="FACCIÓN ELEGIDA  /  "..chosen; chosenHome=cards[i][2]; dossierTitle.Text=cards[i][4]; dossierHome.Text=cards[i][2].."  •  BASE PRINCIPAL"; benefitBody.Text=cards[i][5]; doctrineBody.Text=cards[i][6]; dossierHint.Text="Tu base y tu primera misión te esperan en Arrakis."; confirm.Active=true; confirm.AutoButtonColor=true; confirm.BackgroundColor3=cards[i][3]; confirm.Text="ENTRAR COMO  "..chosen.."  →"
 for j,card in ipairs(factionButtons) do local outline=card:FindFirstChildOfClass("UIStroke"); if outline then outline.Transparency=(i==j) and .04 or .48; outline.Thickness=(i==j) and 2 or 1 end end
 end) end
-- HUD tras confirmar
local hud=page("02_HUD",Color3.fromRGB(0,0,0)); hud.BackgroundTransparency=1
local topbar=new("Frame",hud,{Name="TopBar",Size=UDim2.fromScale(.96,.075),Position=UDim2.fromScale(.02,.025),BackgroundColor3=C.ink,BackgroundTransparency=.18,BorderSizePixel=0}); corner(topbar,3); stroke(topbar,C.sand,.65)
label(topbar,"House","CASA  /  —",UDim2.fromScale(.25,.55),UDim2.fromScale(.025,.12),Enum.Font.GothamMedium,C.sand)
label(topbar,"Location","ARRAKIS  •  ZONA DESCONOCIDA",UDim2.fromScale(.42,.55),UDim2.fromScale(.29,.12),Enum.Font.Gotham,C.paper,Enum.TextXAlignment.Center)
local gameClock=label(topbar,"GameClock","18:00  •  TARDE",UDim2.fromScale(.15,.55),UDim2.fromScale(.74,.12),Enum.Font.GothamMedium,C.sand,Enum.TextXAlignment.Center)
local function refreshClock() local h=math.floor(Lighting.ClockTime); local m=math.floor((Lighting.ClockTime-h)*60); local phase=(h<5 or h>=20) and "NOCHE" or (h<8) and "AMANECER" or (h<17) and "DIA" or "ATARDECER"; gameClock.Text=string.format("%02d:%02d  •  %s",h,m,phase) end
refreshClock(); Lighting:GetPropertyChangedSignal("ClockTime"):Connect(refreshClock)
local pause=button(topbar,"Pause","Ⅱ",UDim2.fromScale(.07,.7),UDim2.fromScale(.91,.15),false)
local left=new("Frame",hud,{Name="Vitals",Size=UDim2.fromScale(.22,.145),Position=UDim2.fromScale(.025,.735),BackgroundColor3=C.ink,BackgroundTransparency=.18,BorderSizePixel=0}); corner(left,3); stroke(left,C.sand,.65)
label(left,"VitalsTitle","ESTADO DEL TRAJE",UDim2.fromScale(.9,.22),UDim2.fromScale(.05,.08),Enum.Font.GothamMedium,C.sand)
for i,d in ipairs({{"VIDA",C.rust},{"ESCUDO",C.sand},{"STILLSUIT",C.green}}) do
 local y=.35+(i-1)*.2; label(left,d[1],d[1],UDim2.fromScale(.24,.14),UDim2.fromScale(.05,y),Enum.Font.Gotham,C.paper)
 local bar=new("Frame",left,{Name=d[1].."Bar",Size=UDim2.fromScale(.62,.085),Position=UDim2.fromScale(.32,y+.025),BackgroundColor3=C.panel2,BorderSizePixel=0}); corner(bar,2); local fill=new("Frame",bar,{Name="Fill",Size=UDim2.fromScale(1,1),BackgroundColor3=d[2],BorderSizePixel=0}); corner(fill,2)
end

local function setVital(name,value)
 local bar=left:FindFirstChild(name.."Bar"); local fill=bar and bar:FindFirstChild("Fill"); if fill then fill.Size=UDim2.fromScale(math.clamp(value,0,1),1) end
end
local function bindVitals(character)
 local humanoid=character:WaitForChild("Humanoid",10); if not humanoid then return end
 local function refresh() setVital("VIDA",humanoid.Health/math.max(humanoid.MaxHealth,1)) end
 refresh(); humanoid.HealthChanged:Connect(refresh)
end
if player.Character then task.spawn(bindVitals,player.Character) end
player.CharacterAdded:Connect(function(character) task.spawn(bindVitals,character) end)
local nav=new("Frame",hud,{Name="Navigation",Size=UDim2.fromScale(.62,.075),Position=UDim2.fromScale(.27,.895),BackgroundTransparency=1})
local navItems={"MAPA","EQUIPO","MISIONES","TIENDA","REGISTRO"}; local navButtons={}
for i,n in ipairs(navItems) do navButtons[i]=button(nav,n,n,UDim2.fromScale(.19,1),UDim2.fromScale((i-1)*.205,0),false) end

-- Paneles compartidos para navegación.
local panel=page("03_Panel",C.ink)
header(panel,""," ")
local panelTitle=panel:FindFirstChild("Heading"); local panelSub=panel:FindFirstChild("Subheading")
local panelBody=label(panel,"PanelBody","",UDim2.fromScale(.7,.3),UDim2.fromScale(.15,.43),Enum.Font.Garamond,C.paper,Enum.TextXAlignment.Center)
local panelBack=button(panel,"PanelBack","← VOLVER",UDim2.fromScale(.18,.06),UDim2.fromScale(.08,.86),false)
local mapPanel=new("Frame",panel,{Name="MapPanel",Size=UDim2.fromScale(.84,.58),Position=UDim2.fromScale(.08,.30),BackgroundTransparency=1,Visible=false})
local mapCanvas=new("Frame",mapPanel,{Name="ArrakisMap",Size=UDim2.fromScale(.66,.94),Position=UDim2.fromScale(0,.01),BackgroundColor3=Color3.fromRGB(105,79,56),BorderSizePixel=0,ClipsDescendants=true})
corner(mapCanvas,4); stroke(mapCanvas,C.sand,.22)
new("UIGradient",mapCanvas,{Rotation=28,Color=ColorSequence.new(Color3.fromRGB(126,99,70),Color3.fromRGB(61,49,39))})
-- Lineas topograficas suaves: relieve y corredores de viento, no una plancha uniforme.
for i=1,7 do
 local contour=new("Frame",mapCanvas,{Name="Contour"..i,Size=UDim2.fromScale(.39+i*.046,.16+i*.044),Position=UDim2.fromScale(.15-i*.025,.10+i*.025),BackgroundTransparency=1,BorderSizePixel=0,Rotation=-18+i*5})
 corner(contour,100); stroke(contour,Color3.fromRGB(220,190,145),.73+i*.018)
end
for i=1,5 do
 local ridge=new("Frame",mapCanvas,{Name="DuneRidge"..i,Size=UDim2.fromScale(.83-i*.05,.008),Position=UDim2.fromScale(.07+i*.025,.20+i*.125),BackgroundColor3=Color3.fromRGB(215,178,132),BackgroundTransparency=.68,BorderSizePixel=0,Rotation=-12+i*4})
 corner(ridge,10)
end
local shieldWall=new("Frame",mapCanvas,{Name="ShieldWall",Size=UDim2.fromScale(.76,.035),Position=UDim2.fromScale(.11,.12),BackgroundColor3=Color3.fromRGB(53,50,45),BackgroundTransparency=.08,BorderSizePixel=0,Rotation=-5}); corner(shieldWall,5)
label(mapCanvas,"ShieldWallLabel","MURALLA ESCUDO",UDim2.fromScale(.38,.045),UDim2.fromScale(.30,.075),Enum.Font.GothamMedium,C.paper,Enum.TextXAlignment.Center)
local spiceField=new("Frame",mapCanvas,{Name="SpiceField",Size=UDim2.fromScale(.20,.10),Position=UDim2.fromScale(.69,.69),BackgroundColor3=Color3.fromRGB(179,103,49),BackgroundTransparency=.28,BorderSizePixel=0,Rotation=-16}); corner(spiceField,100); stroke(spiceField,Color3.fromRGB(225,160,91),.25)
local cisternRim=new("Frame",mapCanvas,{Name="ProtectedCisternRim",Size=UDim2.fromScale(.19,.105),Position=UDim2.fromScale(.405,.445),BackgroundColor3=Color3.fromRGB(101,77,55),BorderSizePixel=0,Rotation=12}); corner(cisternRim,100); stroke(cisternRim,Color3.fromRGB(210,186,147),.22)
local cisternWater=new("Frame",cisternRim,{Name="Water",Size=UDim2.fromScale(.61,.55),Position=UDim2.fromScale(.195,.22),BackgroundColor3=Color3.fromRGB(54,99,105),BackgroundTransparency=.18,BorderSizePixel=0}); corner(cisternWater,100)
local function route(name,x,y,width,angle)
 local line=new("Frame",mapCanvas,{Name=name,AnchorPoint=Vector2.new(.5,.5),Size=UDim2.fromScale(width,.006),Position=UDim2.fromScale(x,y),BackgroundColor3=Color3.fromRGB(230,204,164),BackgroundTransparency=.36,BorderSizePixel=0,Rotation=angle,ZIndex=1})
 corner(line,8)
end
route("CaravanRouteWest",.365,.405,.34,31)
route("CaravanRouteEast",.635,.405,.34,-31)
route("CaravanRouteSouth",.50,.635,.30,90)
local dossier=new("Frame",mapPanel,{Name="MapDossier",Size=UDim2.fromScale(.31,.94),Position=UDim2.fromScale(.69,.01),BackgroundColor3=C.panel,BackgroundTransparency=.08,BorderSizePixel=0}); corner(dossier,4); stroke(dossier,C.sand,.42)
label(dossier,"MapKicker","CARTOGRAFÍA  /  ARRAKIS",UDim2.fromScale(.90,.08),UDim2.fromScale(.05,.05),Enum.Font.GothamMedium,C.sand)
local mapLocation=label(dossier,"LocationTitle","ELIGE UNA ZONA",UDim2.fromScale(.90,.13),UDim2.fromScale(.05,.15),Enum.Font.Garamond,C.paper)
local mapDescription=label(dossier,"LocationDescription","Explora las rutas, bases y refugios del mapa. La reserva de agua queda protegida en el centro.",UDim2.fromScale(.90,.37),UDim2.fromScale(.05,.31),Enum.Font.Gotham,C.muted)
label(dossier,"MapScale","ESCALA  /  CUADRADO COMPLETO",UDim2.fromScale(.90,.06),UDim2.fromScale(.05,.70),Enum.Font.GothamMedium,C.sand)
label(dossier,"MapLegend","◆  BASES DE FACCIÓN\n●  RESERVA PROTEGIDA\n≈  CAMPO DE ESPECIA\n▲  MURALLA ESCUDO",UDim2.fromScale(.90,.20),UDim2.fromScale(.05,.77),Enum.Font.Gotham,C.paper)
local mapSites={
 {"ARRAKEEN","Atreides  •  oeste","Ciudad pétrea de la Casa Atreides. Base principal, puerto y muralla exterior.",.23,.32,C.atreides,"A"},
 {"CARTHAG","Harkonnen  •  este","Fortaleza industrial Harkonnen. Maquinaria y rutas de extracción de especia.",.76,.32,C.harkonnen,"H"},
 {"SIETCH TABR","Fremen  •  sur","Refugio Fremen excavado en roca. Punto de partida para cruzar la arena profunda.",.50,.80,C.fremen,"F"},
 {"RESERVA CENTRAL","Cisterna protegida","Pequeña reserva de agua sellada y vigilada por los Fremen.",.50,.51,Color3.fromRGB(79,142,146),"W"},
 {"ERG DE LA ESPECIA","Cuenca oriental","Zona abierta de especia. La vibración puede atraer al gusano.",.79,.72,Color3.fromRGB(196,123,65),"S"},
 {"MURALLA ESCUDO","Cañones del norte","Cadena rocosa que protege las ciudades de las tormentas y marca rutas seguras entre cañones.",.50,.13,Color3.fromRGB(82,78,70),"▲"},
 {"ZONA DE ATERRIZAJE","Puerto exterior","Plataformas para ornithopters y transportes. Revisa el viento antes de despegar.",.18,.55,C.atreides,"✈"},
 {"REFUGIO DEL DESIERTO","Refugio de tormenta","Cavidad sellada con agua y equipo de emergencia para noches de Coriolis.",.34,.68,C.fremen,"⌂"},
 {"CAMPOS DE ESPECIA","Cosechadoras","Cosechadoras y ornithopters trabajando sobre arena rica en especia. La vibración atrae al gusano.",.63,.58,Color3.fromRGB(179,103,49),"≈"}
}
local function chooseMapSite(site)
 mapLocation.Text=site[1]; mapDescription.Text=site[2].."\n\n"..site[3]
end
for _,site in ipairs(mapSites) do
 local marker=button(mapCanvas,"Marker_"..site[1],site[7],UDim2.fromScale(.064,.09),UDim2.fromScale(site[4]-.032,site[5]-.045),false)
 marker.BackgroundColor3=site[6]; marker.BackgroundTransparency=.04; marker.Font=Enum.Font.GothamBlack; marker.TextColor3=C.paper; marker.TextScaled=true; corner(marker,100); stroke(marker,C.paper,.22)
 marker.Activated:Connect(function() chooseMapSite(site) end)
 local place=label(mapCanvas,"Label_"..site[1],site[1],UDim2.fromScale(.24,.04),UDim2.fromScale(math.clamp(site[4]-.12,0,.75),math.clamp(site[5]+.055,0,.94)),Enum.Font.GothamMedium,C.paper,Enum.TextXAlignment.Center)
 place.TextScaled=false; place.TextSize=12; place.TextStrokeTransparency=.35; place.TextStrokeColor3=C.ink; place.ZIndex=5
end

local playerMarker=new("TextLabel",mapCanvas,{Name="PlayerMarker",Text="◆",Size=UDim2.fromScale(.055,.075),AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),BackgroundTransparency=1,Font=Enum.Font.GothamBlack,TextColor3=Color3.fromRGB(255,240,190),TextScaled=true,TextStrokeTransparency=.25,TextStrokeColor3=C.ink,ZIndex=10})
local playerLabel=label(mapCanvas,"PlayerLabel","TÚ",UDim2.fromScale(.12,.045),UDim2.fromScale(.44,.54),Enum.Font.GothamBlack,C.paper,Enum.TextXAlignment.Center); playerLabel.TextStrokeTransparency=.35; playerLabel.ZIndex=10
local worldRegions={
 {name="ARRAKEEN",x=-520,z=-280,r=170},{name="CARTHAG",x=520,z=-280,r=180},{name="SIETCH TABR",x=0,z=450,r=165},
 {name="RESERVA CENTRAL",x=0,z=0,r=80},{name="ERG DE LA ESPECIA",x=500,z=300,r=210},{name="MURALLA ESCUDO",x=0,z=-680,r=190}
}
local function updatePlayerOnMap()
 local character=player.Character; local rootPart=character and character:FindFirstChild("HumanoidRootPart"); if not rootPart then return end
 local u=math.clamp((rootPart.Position.X+1000)/2000,.02,.98); local v=math.clamp((rootPart.Position.Z+1000)/2000,.02,.98)
 playerMarker.Position=UDim2.fromScale(u,v); playerLabel.Position=UDim2.fromScale(math.clamp(u-.06,0,.88),math.clamp(v+.035,0,.94))
 local nearest="ARRAKIS  •  DESIERTO ABIERTO"; local best=math.huge
 for _,region in ipairs(worldRegions) do local dx=rootPart.Position.X-region.x; local dz=rootPart.Position.Z-region.z; local dist=math.sqrt(dx*dx+dz*dz); if dist<region.r and dist<best then best=dist; nearest="ARRAKIS  •  "..region.name end end
 local top=hud:FindFirstChild("TopBar"); local loc=top and top:FindFirstChild("Location"); if loc and hud.Visible then loc.Text=nearest end
 local cam=workspace.CurrentCamera; if cam then local look=cam.CFrame.LookVector; playerMarker.Rotation=math.deg(math.atan2(look.X,-look.Z)) end
end
RunService.RenderStepped:Connect(function() if mapPanel.Visible or hud.Visible then updatePlayerOnMap() end end)
local shopPanel=new("Frame",panel,{Name="ShopPanel",Size=UDim2.fromScale(.82,.54),Position=UDim2.fromScale(.09,.30),BackgroundTransparency=1,Visible=false})
local gearPanel=new("Frame",panel,{Name="EquipmentPanel",Size=UDim2.fromScale(.82,.54),Position=UDim2.fromScale(.09,.30),BackgroundTransparency=1,Visible=false})
local missionPanel=new("Frame",panel,{Name="MissionPanel",Size=UDim2.fromScale(.82,.54),Position=UDim2.fromScale(.09,.30),BackgroundTransparency=1,Visible=false})
local chroniclePanel=new("Frame",panel,{Name="ChroniclePanel",Size=UDim2.fromScale(.82,.54),Position=UDim2.fromScale(.09,.30),BackgroundTransparency=1,Visible=false})
local function dossierCard(parent,name,title,body,badge,x,y,w,h,tint)
 local card=new("Frame",parent,{Name=name,Size=UDim2.fromScale(w,h),Position=UDim2.fromScale(x,y),BackgroundColor3=C.panel,BackgroundTransparency=.08,BorderSizePixel=0}); corner(card,4); stroke(card,tint or C.sand,.48)
 label(card,"Title",title,UDim2.fromScale(.91,.23),UDim2.fromScale(.045,.07),Enum.Font.GothamMedium,tint or C.sand)
 label(card,"Body",body,UDim2.fromScale(.91,.39),UDim2.fromScale(.045,.34),Enum.Font.Garamond,C.paper)
 label(card,"Status",badge,UDim2.fromScale(.91,.17),UDim2.fromScale(.045,.79),Enum.Font.Gotham,C.muted)
 return card
end
dossierCard(gearPanel,"Stillsuit","DESTILTRAJE","Conexiones de humedad, filtro facial y tejido de arena.","DOTACIÓN DE FACCIÓN",0,0,.32,.45,C.sand)
dossierCard(gearPanel,"Crysknife","CRYSKNIFE","Hoja ritual de material orgánico y funda sellada.","RESERVA",.34,0,.32,.45,C.paper)
dossierCard(gearPanel,"MakerHooks","MAKER HOOKS","Herramienta de monta y control de anillos del gusano.","USO FREMEN",.68,0,.32,.45,C.fremen)
dossierCard(gearPanel,"WaterStill","RECIPIENTE DE AGUA","Reserva individual sellada para travesías.","DOTACIÓN PERSONAL",0,.50,.32,.45,C.green)
dossierCard(gearPanel,"Thumper","MARTILLEADOR","Señuelo mecánico que transmite golpes a la arena.","EQUIPO DE EXPLORACIÓN",.34,.50,.32,.45,C.rust)
dossierCard(gearPanel,"FlightKit","EQUIPO DE VUELO","Arnés y comunicaciones para transporte en ornithopter.","ACCESO A HANGAR",.68,.50,.32,.45,C.atreides)
dossierCard(missionPanel,"ContractArrakeen","CUOTA DE ESPECIA","El transporte imperial espera confirmación en Arrakeen.","SEÑAL PENDIENTE",0,0,.32,.92,C.atreides)
dossierCard(missionPanel,"ContractCarthag","OPERACIÓN CARTHAG","Una ruta de carga atraviesa el sector de extracción.","SEÑAL PENDIENTE",.34,0,.32,.92,C.harkonnen)
dossierCard(missionPanel,"ContractSietch","AGUA DEL SIETCH","Una cisterna requiere reconocimiento y custodia.","SEÑAL PENDIENTE",.68,0,.32,.92,C.fremen)

local missionBg=new("Frame",missionPanel,{Name="Backdrop",Size=UDim2.fromScale(1,1),BackgroundColor3=C.panel,BackgroundTransparency=.06,BorderSizePixel=0}); corner(missionBg,4); stroke(missionBg,C.sand,.45)
local missionList=label(missionPanel,"MissionList","Elige una facción para ver sus 10 misiones.",UDim2.fromScale(.96,.82),UDim2.fromScale(.02,.08),Enum.Font.Gotham,C.paper)
missionList.TextScaled=false; missionList.TextSize=17; missionList.TextYAlignment=Enum.TextYAlignment.Top
local factionMissions={
 ATREIDES={"Audiencia en Arrakeen","Puerto espacial","Cosechadora en peligro","Patrulla de ornitóptero","Espía en la ciudad","Agua y orden","Emboscada en el Erg","El palacio","Contraataque","Honor Atreides"},
 HARKONNEN={"Cuota de especia","Carthag en marcha","Caza de fremen","Castigo ejemplar","Tormenta útil","Prisioneros","Sabotaje Atreides","La bestia Rabban","Gusano provocado","Dominio de Arrakis"},
 FREMEN={"Ritmo en la arena","Agua para el sietch","Primera monta","Especia robada","Noche de Coriolis","Duelo de crysknife","Ojos de Ibad","La Muralla Escudo","Sabotaje en Carthag","El nombre del desierto"}
}
for _,child in ipairs(missionPanel:GetChildren()) do if child:IsA("Frame") then child.Visible=false end end
local function refreshMissions()
 local list=chosen and factionMissions[chosen]; if not list then return end
 local lines={"10 MISIONES  •  EN ORDEN  •  SIN HACER UNA NO HACES LA OTRA",""}
 for i,name in ipairs(list) do table.insert(lines,string.format("%02d. %s%s",i,name,i==1 and "   ← ACTUAL" or "")) end
 missionList.Text=table.concat(lines,"\n")
end
label(chroniclePanel,"ChronicleKicker","REGISTRO DE EXPEDICIÓN",UDim2.fromScale(.9,.08),UDim2.fromScale(.04,.04),Enum.Font.GothamMedium,C.sand)
dossierCard(chroniclePanel,"ChronicleJourney","TRAVESÍA","Las rutas descubiertas y los lugares visitados aparecerán aquí.","0 REGISTROS",0,.17,.48,.70,C.sand)
dossierCard(chroniclePanel,"ChronicleFinds","HALLAZGOS","La especia, los archivos y los objetos recuperados aparecerán aquí.","0 HALLAZGOS",.52,.17,.48,.70,C.green)
local productIds={0,0,0,0}
local products={
 {"INSIGNIA DEL DESIERTO","10 R$","Tinte de destiltraje, insignia de facción y saludo del desierto."},
 {"DOTACIÓN DE VIAJE","25 R$","Ganchos mejorados, destilador de bolsillo, capa corta y accesorios."},
 {"VARIANTE DE FACCIÓN","50 R$","Variante cosmética y acceso a zona extra u ornithopter especial."},
 {"PACK LEGENDARIO","100 R$","Crysknife ceremonial, traje de gala y acceso al Erg profundo."}
}
for i,d in ipairs(products) do
 local col=(i-1)%2; local row=math.floor((i-1)/2); local card=new("Frame",shopPanel,{Name="Product"..i,Size=UDim2.fromScale(.47,.43),Position=UDim2.fromScale(col*.51,row*.48),BackgroundColor3=C.panel,BackgroundTransparency=.08,BorderSizePixel=0}); corner(card,4); stroke(card,C.sand,.48)
 label(card,"ProductName",d[1],UDim2.fromScale(.92,.20),UDim2.fromScale(.04,.06),Enum.Font.GothamMedium,C.sand)
 label(card,"Price",d[2],UDim2.fromScale(.25,.18),UDim2.fromScale(.70,.07),Enum.Font.GothamBlack,C.paper,Enum.TextXAlignment.Right)
 label(card,"Reward",d[3],UDim2.fromScale(.90,.36),UDim2.fromScale(.05,.30),Enum.Font.Garamond,C.paper)
 local buy=button(card,"Purchase","PRODUCTO PENDIENTE",UDim2.fromScale(.54,.18),UDim2.fromScale(.42,.75),false); buy.Active=false; buy.AutoButtonColor=false; buy.BackgroundTransparency=.45
 if productIds[i]>0 then buy.Text="VER PRODUCTO"; buy.Active=true; buy.AutoButtonColor=true; buy.BackgroundTransparency=.08; buy.MouseButton1Click:Connect(function() MarketplaceService:PromptProductPurchase(player,productIds[i]) end) end
end
local shopNote=label(shopPanel,"ShopPolicy","COMPRA DIRECTA  •  NO SALTA MISIONES DE HISTORIA  •  VIP SOLO CON APROBACIÓN DE NINA",UDim2.fromScale(.98,.06),UDim2.fromScale(.01,.95),Enum.Font.Gotham,C.muted,Enum.TextXAlignment.Center)
local settingsPanel=new("Frame",panel,{Name="SettingsPanel",Size=UDim2.fromScale(.68,.53),Position=UDim2.fromScale(.16,.31),BackgroundTransparency=1,Visible=false})
local settingValues={Music=.55,Effects=.70,Sensitivity=1.0,Subtitles=true,ReducedMotion=true}
local function saveSetting(key,value) settingValues[key]=value; player:SetAttribute("Dune"..key,value) end
local function addSlider(key,title,y,step,minValue,maxValue,format)
 local row=new("Frame",settingsPanel,{Name=key,Size=UDim2.fromScale(.98,.13),Position=UDim2.fromScale(.01,y),BackgroundColor3=C.panel,BackgroundTransparency=.18,BorderSizePixel=0}); corner(row,3)
 label(row,"Title",title,UDim2.fromScale(.50,.75),UDim2.fromScale(.03,.12),Enum.Font.GothamMedium,C.paper)
 local valueLabel=label(row,"Value",format(settingValues[key]),UDim2.fromScale(.18,.75),UDim2.fromScale(.58,.12),Enum.Font.Gotham,C.sand,Enum.TextXAlignment.Center)
 local minus=button(row,"Decrease","−",UDim2.fromScale(.08,.74),UDim2.fromScale(.79,.12),false); local plus=button(row,"Increase","+",UDim2.fromScale(.08,.74),UDim2.fromScale(.90,.12),false)
 local function change(direction) settingValues[key]=math.clamp(math.floor((settingValues[key]+direction*step)*100+.5)/100,minValue,maxValue); saveSetting(key,settingValues[key]); valueLabel.Text=format(settingValues[key]); if key=="Music" then local audio=SoundService:FindFirstChild("DuneMusic"); if audio and audio:IsA("AudioPlayer") then audio.Volume=settingValues[key] elseif audio and audio:IsA("Sound") then audio.Volume=settingValues[key] end elseif key=="Effects" then local audio=SoundService:FindFirstChild("DuneSFX"); if audio and audio:IsA("AudioPlayer") then audio.Volume=settingValues[key] elseif audio and audio:IsA("Sound") then audio.Volume=settingValues[key] end end end
 minus.MouseButton1Click:Connect(function() change(-1) end); plus.MouseButton1Click:Connect(function() change(1) end)
end
addSlider("Music","MÚSICA",.03,.1,0,1,function(v) return tostring(math.floor(v*100+0.5)).."%" end)
addSlider("Effects","EFECTOS",.18,.1,0,1,function(v) return tostring(math.floor(v*100+0.5)).."%" end)
addSlider("Sensitivity","SENSIBILIDAD DE CÁMARA",.33,.1,.5,2,function(v) return string.format("%.1fx",v) end)
local function addToggle(key,title,y)
 local row=new("Frame",settingsPanel,{Name=key,Size=UDim2.fromScale(.98,.13),Position=UDim2.fromScale(.01,y),BackgroundColor3=C.panel,BackgroundTransparency=.18,BorderSizePixel=0}); corner(row,3)
 label(row,"Title",title,UDim2.fromScale(.68,.75),UDim2.fromScale(.03,.12),Enum.Font.GothamMedium,C.paper)
 local value=button(row,"Toggle",settingValues[key] and "ACTIVADO" or "DESACTIVADO",UDim2.fromScale(.27,.75),UDim2.fromScale(.70,.12),false)
 value.MouseButton1Click:Connect(function() settingValues[key]=not settingValues[key]; saveSetting(key,settingValues[key]); value.Text=settingValues[key] and "ACTIVADO" or "DESACTIVADO" end)
end
addToggle("Subtitles","SUBTÍTULOS",.48)
addToggle("ReducedMotion","REDUCIR SACUDIDAS Y DESTELLOS",.63)
label(settingsPanel,"SettingsNote","Los ajustes se aplican al momento en tu partida.",UDim2.fromScale(.98,.08),UDim2.fromScale(.01,.82),Enum.Font.Gotham,C.muted,Enum.TextXAlignment.Center)
local pausePage=page("04_Pause",C.ink); header(pausePage,"PAUSA","La arena espera.")
local resume=button(pausePage,"Resume","VOLVER AL JUEGO",UDim2.fromScale(.3,.07),UDim2.fromScale(.35,.42),true)
local pauseFaction=button(pausePage,"Faction","CAMBIAR DE CASA",UDim2.fromScale(.3,.07),UDim2.fromScale(.35,.52),false)
local pauseControls=button(pausePage,"Controls","CONTROLES",UDim2.fromScale(.3,.07),UDim2.fromScale(.35,.62),false)
local pauseSettings=button(pausePage,"Settings","AJUSTES DE INTERFAZ",UDim2.fromScale(.3,.07),UDim2.fromScale(.35,.72),false)
local pauseHome=button(pausePage,"Home","PANTALLA DE TÍTULO",UDim2.fromScale(.3,.07),UDim2.fromScale(.35,.82),false)

start.MouseButton1Click:Connect(function() showOnly(faction) end)
backFaction.MouseButton1Click:Connect(function() showOnly(title) end)
confirm.MouseButton1Click:Connect(function() if not chosen then return end; hud:FindFirstChild("TopBar"):FindFirstChild("House").Text="FACCIÓN  /  "..chosen; hud:FindFirstChild("TopBar"):FindFirstChild("Location").Text="ARRAKIS  •  "..string.upper(chosenHome or "ZONA DESCONOCIDA"); refreshMissions(); local spawns={ATREIDES=Vector3.new(-520,40,-280),HARKONNEN=Vector3.new(520,40,-280),FREMEN=Vector3.new(0,40,450)}; local character=player.Character; local rootPart=character and character:FindFirstChild("HumanoidRootPart"); if rootPart and spawns[chosen] then local origin=spawns[chosen]; local hit=workspace:Raycast(origin,Vector3.new(0,-160,0)); rootPart.CFrame=CFrame.new(hit and (hit.Position+Vector3.new(0,5,0)) or origin) end; showOnly(hud) end)
pause.MouseButton1Click:Connect(function() showOnly(pausePage) end)
resume.MouseButton1Click:Connect(function() showOnly(hud) end)
pauseFaction.MouseButton1Click:Connect(function() showOnly(faction) end)
local panelReturn=pausePage
pauseControls.MouseButton1Click:Connect(function() panelReturn=pausePage; panelTitle.Text="CONTROLES"; panelSub.Text=""; mapPanel.Visible=false; shopPanel.Visible=false; gearPanel.Visible=false; missionPanel.Visible=false; chroniclePanel.Visible=false; settingsPanel.Visible=false; panelBody.Visible=true; panelBody.Text="WASD  •  MOVERSE\nCLICK DERECHO  •  ATACAR\nCLICK IZQUIERDO  •  BLOQUEAR\nCTRL  •  ESQUIVAR     /     E  •  INTERACTUAR\nM  •  MAPA     /     ESC  •  PAUSA\n\nNaves: WASD dirigir, E subir, Q bajar, Shift impulsar, click derecho disparar."; showOnly(panel) end)
pauseSettings.MouseButton1Click:Connect(function() panelReturn=pausePage; panelTitle.Text="AJUSTES"; panelSub.Text="AUDIO, ACCESIBILIDAD Y CÁMARA"; panelBody.Visible=false; mapPanel.Visible=false; shopPanel.Visible=false; gearPanel.Visible=false; missionPanel.Visible=false; chroniclePanel.Visible=false; settingsPanel.Visible=true; showOnly(panel) end)
 pauseHome.MouseButton1Click:Connect(function() showOnly(title) end)
panelBack.MouseButton1Click:Connect(function() if panelReturn==pausePage then settingsPanel.Visible=false; shopPanel.Visible=false; mapPanel.Visible=false; gearPanel.Visible=false; missionPanel.Visible=false; chroniclePanel.Visible=false; panelBody.Visible=true end; showOnly(panelReturn) end)
local function openNavPanel(n)
 panelReturn=hud; panelTitle.Text=n; panelSub.Text="ARRAKIS  /  CARTOGRAFÍA Y EQUIPO"; panelBody.Visible=true; mapPanel.Visible=false; shopPanel.Visible=false; gearPanel.Visible=false; missionPanel.Visible=false; chroniclePanel.Visible=false; settingsPanel.Visible=false
 if n=="TIENDA" then panelSub.Text="DOTACIÓN Y OBJETOS DE ARRAKIS"; panelBody.Visible=false; shopPanel.Visible=true
 elseif n=="MAPA" then panelTitle.Text="CARTOGRAFÍA DE ARRAKIS"; panelSub.Text="TRES TERRITORIOS  /  UNA RESERVA PROTEGIDA  /  EL ERG ABIERTO"; panelBody.Visible=false; mapPanel.Visible=true; chooseMapSite(mapSites[1])
 elseif n=="EQUIPO" then panelSub.Text="DOTACIÓN  /  TRAJE, SUPERVIVENCIA Y TRANSPORTE"; panelBody.Visible=false; gearPanel.Visible=true
 elseif n=="MISIONES" then panelSub.Text="CONTRATOS Y SEÑALES EN ARRAKIS"; panelBody.Visible=false; missionPanel.Visible=true
 else panelSub.Text="CRÓNICA DE EXPEDICIÓN"; panelBody.Visible=false; chroniclePanel.Visible=true end
 showOnly(panel)
end
for i,b in ipairs(navButtons) do b.MouseButton1Click:Connect(function() openNavPanel(navItems[i]) end) end

-- Escala de texto segura para pantallas pequeñas y modo VR.
local scale=new("UIScale",root,{Scale=1}); local function resize() local cam=workspace.CurrentCamera; if not cam then return end; local v=cam.ViewportSize; scale.Scale=1; if UserInputService.VREnabled then hud:FindFirstChild("Navigation").Position=UDim2.fromScale(.22,.82) end end
resize(); if workspace.CurrentCamera then workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(resize) end
showOnly(title)


UserInputService.InputBegan:Connect(function(input,processed)
 if processed then return end
 if input.KeyCode==Enum.KeyCode.Escape then
  if panel.Visible then showOnly(panelReturn) elseif hud.Visible then showOnly(pausePage) elseif pausePage.Visible then showOnly(hud) end
 elseif input.KeyCode==Enum.KeyCode.M and hud.Visible then
  openNavPanel("MAPA")
 end
end)








