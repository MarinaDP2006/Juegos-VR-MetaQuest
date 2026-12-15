-- DUNE — ARRakis | Interfaz v1
-- LocalScript: StarterPlayer/StarterPlayerScripts/DuneInterface.client.lua
-- UI y navegación solamente. Sin mapa final, guardado ni mecánicas.
local Players=game:GetService("Players")
local TweenService=game:GetService("TweenService")
local UserInputService=game:GetService("UserInputService")
local player=Players.LocalPlayer
local gui=Instance.new("ScreenGui")
gui.Name="DuneInterface"; gui.IgnoreGuiInset=true; gui.ResetOnSpawn=false; gui.DisplayOrder=20; gui.Parent=player:WaitForChild("PlayerGui")
local root=Instance.new("Frame"); root.Name="UIRoot"; root.Size=UDim2.fromScale(1,1); root.BackgroundTransparency=1; root.Parent=gui

local C={ink=Color3.fromRGB(11,13,14),panel=Color3.fromRGB(21,23,23),panel2=Color3.fromRGB(31,32,30),sand=Color3.fromRGB(207,170,112),paper=Color3.fromRGB(241,226,199),muted=Color3.fromRGB(155,148,133),rust=Color3.fromRGB(133,55,39),green=Color3.fromRGB(96,114,86)}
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
 label(parent,"Kicker","CHRONIQUES D’ARRAKIS     /     DUNE",UDim2.fromScale(.8,.035),UDim2.fromScale(.1,.07),Enum.Font.GothamMedium,C.sand)
 label(parent,"Heading",title,UDim2.fromScale(.8,.12),UDim2.fromScale(.1,.13),Enum.Font.Garamond,C.paper,Enum.TextXAlignment.Center)
 if sub then label(parent,"Subheading",sub,UDim2.fromScale(.8,.045),UDim2.fromScale(.1,.25),Enum.Font.Gotham,C.muted,Enum.TextXAlignment.Center) end
end
local function showOnly(p) for _,v in ipairs(root:GetChildren()) do if v:IsA("Frame") then v.Visible=(v==p) end end end

-- Portada
local title=page("00_Title")
local gradient=new("UIGradient",title,{Rotation=0,Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(10,12,14)),ColorSequenceKeypoint.new(.58,Color3.fromRGB(48,31,22)),ColorSequenceKeypoint.new(1,Color3.fromRGB(139,83,43))})})
label(title,"Overline","UNA CRÓNICA DE ARRAKIS     •     SUPERVIVENCIA",UDim2.fromScale(.6,.04),UDim2.fromScale(.08,.2),Enum.Font.GothamMedium,C.sand)
label(title,"Logo","D U N E",UDim2.fromScale(.72,.22),UDim2.fromScale(.07,.25),Enum.Font.Garamond,C.paper)
label(title,"Planet","A R R A K I S",UDim2.fromScale(.36,.055),UDim2.fromScale(.095,.47),Enum.Font.GothamMedium,C.sand)
label(title,"Tagline","Sobrevive en Arrakis. O muere en la arena.",UDim2.fromScale(.58,.065),UDim2.fromScale(.09,.55),Enum.Font.Garamond,C.paper)
local start=button(title,"Begin","COMENZAR   →",UDim2.fromScale(.28,.075),UDim2.fromScale(.09,.68),true)
label(title,"Modes","UN JUGADOR     •     PC / VR",UDim2.fromScale(.4,.035),UDim2.fromScale(.09,.89),Enum.Font.Gotham,C.muted)

-- Facciones
local faction=page("01_Faction")
header(faction,"ELIGE TU CASA","Cada facción comienza en su propio hogar.")
local cardRow=new("Frame",faction,{Name="Factions",Size=UDim2.fromScale(.82,.36),Position=UDim2.fromScale(.09,.36),BackgroundTransparency=1})
local cards={{"ATREIDES","Arrakeen  /  Honor y deber",C.sand},{"HARKONNEN","Carthag  /  Poder y acero",C.rust},{"FREMEN","Sietch Tabr  /  El desierto",C.green}}
local factionButtons={}
for i,d in ipairs(cards) do
 local x=(i-1)*.34
 local b=button(cardRow,d[1],d[1].."\n\n"..d[2],UDim2.fromScale(.31,1),UDim2.fromScale(x,0),false)
 b.BackgroundColor3=d[3]; b.BackgroundTransparency=.35; b.TextColor3=C.paper; factionButtons[i]=b
end
local selected=label(faction,"Selection","SELECCIONA UNA CASA",UDim2.fromScale(.5,.04),UDim2.fromScale(.25,.77),Enum.Font.GothamMedium,C.muted,Enum.TextXAlignment.Center)
local confirm=button(faction,"ConfirmFaction","CONFIRMAR",UDim2.fromScale(.22,.065),UDim2.fromScale(.39,.84),true); confirm.Active=false; confirm.AutoButtonColor=false
local backFaction=button(faction,"Back","← VOLVER",UDim2.fromScale(.16,.055),UDim2.fromScale(.08,.88),false)
local chosen=nil
for i,b in ipairs(factionButtons) do b.MouseButton1Click:Connect(function() chosen=cards[i][1]; selected.Text="CASA ELEGIDA  /  "..chosen; confirm.Active=true end) end

-- HUD tras confirmar
local hud=page("02_HUD",Color3.fromRGB(0,0,0)); hud.BackgroundTransparency=1
local topbar=new("Frame",hud,{Name="TopBar",Size=UDim2.fromScale(.96,.075),Position=UDim2.fromScale(.02,.025),BackgroundColor3=C.ink,BackgroundTransparency=.18,BorderSizePixel=0}); corner(topbar,3); stroke(topbar,C.sand,.65)
label(topbar,"House","CASA  /  —",UDim2.fromScale(.25,.55),UDim2.fromScale(.025,.12),Enum.Font.GothamMedium,C.sand)
label(topbar,"Location","ARRAKIS  •  ZONA DESCONOCIDA",UDim2.fromScale(.42,.55),UDim2.fromScale(.29,.12),Enum.Font.Gotham,C.paper,Enum.TextXAlignment.Center)
local pause=button(topbar,"Pause","Ⅱ",UDim2.fromScale(.07,.7),UDim2.fromScale(.91,.15),false)
local left=new("Frame",hud,{Name="Vitals",Size=UDim2.fromScale(.24,.18),Position=UDim2.fromScale(.025,.77),BackgroundColor3=C.ink,BackgroundTransparency=.18,BorderSizePixel=0}); corner(left,3); stroke(left,C.sand,.65)
label(left,"VitalsTitle","ESTADO DEL TRAJE",UDim2.fromScale(.9,.22),UDim2.fromScale(.05,.08),Enum.Font.GothamMedium,C.sand)
for i,d in ipairs({{"VIDA",C.rust},{"ESCUDO",C.sand},{"STILLSUIT",C.green}}) do
 local y=.35+(i-1)*.2; label(left,d[1],d[1],UDim2.fromScale(.24,.14),UDim2.fromScale(.05,y),Enum.Font.Gotham,C.paper)
 local bar=new("Frame",left,{Name=d[1].."Bar",Size=UDim2.fromScale(.62,.085),Position=UDim2.fromScale(.32,y+.025),BackgroundColor3=C.panel2,BorderSizePixel=0}); corner(bar,2); local fill=new("Frame",bar,{Name="Fill",Size=UDim2.fromScale(1,1),BackgroundColor3=d[2],BorderSizePixel=0}); corner(fill,2)
end
local nav=new("Frame",hud,{Name="Navigation",Size=UDim2.fromScale(.52,.08),Position=UDim2.fromScale(.24,.89),BackgroundTransparency=1})
local navItems={"MAPA","EQUIPO","MISIONES","REGISTRO"}; local navButtons={}
for i,n in ipairs(navItems) do navButtons[i]=button(nav,n,n,UDim2.fromScale(.23,1),UDim2.fromScale((i-1)*.255,0),false) end

-- Paneles compartidos para navegación; se conectará el mapa 2D en la siguiente entrega.
local panel=page("03_Panel",C.ink)
header(panel,""," ")
local panelTitle=panel:FindFirstChild("Heading"); local panelSub=panel:FindFirstChild("Subheading")
local panelBody=label(panel,"PanelBody","",UDim2.fromScale(.7,.3),UDim2.fromScale(.15,.43),Enum.Font.Garamond,C.paper,Enum.TextXAlignment.Center)
local panelBack=button(panel,"PanelBack","← VOLVER",UDim2.fromScale(.18,.06),UDim2.fromScale(.08,.86),false)
local pausePage=page("04_Pause",C.ink); header(pausePage,"PAUSA","La arena espera.")
local resume=button(pausePage,"Resume","VOLVER AL JUEGO",UDim2.fromScale(.3,.07),UDim2.fromScale(.35,.42),true)
local pauseFaction=button(pausePage,"Faction","CAMBIAR DE CASA",UDim2.fromScale(.3,.07),UDim2.fromScale(.35,.52),false)
local pauseControls=button(pausePage,"Controls","CONTROLES",UDim2.fromScale(.3,.07),UDim2.fromScale(.35,.62),false)
local pauseHome=button(pausePage,"Home","PANTALLA DE TÍTULO",UDim2.fromScale(.3,.07),UDim2.fromScale(.35,.72),false)

start.MouseButton1Click:Connect(function() showOnly(faction) end)
backFaction.MouseButton1Click:Connect(function() showOnly(title) end)
confirm.MouseButton1Click:Connect(function() if not chosen then return end; hud:FindFirstChild("TopBar"):FindFirstChild("House").Text="CASA  /  "..chosen; showOnly(hud) end)
pause.MouseButton1Click:Connect(function() showOnly(pausePage) end)
resume.MouseButton1Click:Connect(function() showOnly(hud) end)
pauseFaction.MouseButton1Click:Connect(function() showOnly(faction) end)
local panelReturn=pausePage
pauseControls.MouseButton1Click:Connect(function() panelReturn=pausePage; panelTitle.Text="CONTROLES"; panelSub.Text=""; panelBody.Text="WASD  •  MOVERSE\nE  •  INTERACTUAR\nESC  •  PAUSA\n\nCombate y navegación se implementarán después del mapa."; showOnly(panel) end)
pauseHome.MouseButton1Click:Connect(function() showOnly(title) end)
panelBack.MouseButton1Click:Connect(function() showOnly(panelReturn) end)
for i,b in ipairs(navButtons) do b.MouseButton1Click:Connect(function()
 local n=navItems[i]; panelReturn=hud; panelTitle.Text=n; panelSub.Text="ARRAKIS  /  CARTOGRAFÍA Y EQUIPO"
 if n=="MAPA" then panelBody.Text="MAPA DE ARRAKIS\n\nLa cartografía ilustrada llegará en la siguiente entrega." elseif n=="EQUIPO" then panelBody.Text="EQUIPO\n\nTraje y objetos de la facción seleccionada." elseif n=="MISIONES" then panelBody.Text="MISIONES\n\nNo hay misiones activas." else panelBody.Text="REGISTRO\n\nCrónicas de tu viaje por Arrakis." end
 showOnly(panel)
end) end

-- Escala de texto segura para pantallas pequeñas y modo VR.
local scale=new("UIScale",root,{Scale=1}); local function resize() local cam=workspace.CurrentCamera; if not cam then return end; local v=cam.ViewportSize; scale.Scale=math.clamp(math.min(v.X/1280,v.Y/720),.72,1.15); if UserInputService.VREnabled then hud:FindFirstChild("Navigation").Position=UDim2.fromScale(.22,.82) end end
resize(); if workspace.CurrentCamera then workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(resize) end
showOnly(title)


UserInputService.InputBegan:Connect(function(input,processed) if processed then return end; if input.KeyCode==Enum.KeyCode.Escape then if hud.Visible then showOnly(pausePage) elseif pausePage.Visible then showOnly(hud) end end end)



