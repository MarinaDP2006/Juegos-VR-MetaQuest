-- Cliente de HTTYD para PC: eleccion de genero y agarre con raton y teclado.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local VRService = game:GetService("VRService")
local RunService = game:GetService("RunService")

local jugador = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("HTTYD")
local Config = require(Shared:WaitForChild("Config"))
local Remotes = Shared:WaitForChild("Remotes")
local ElegirGenero = Remotes:WaitForChild("ElegirGenero") :: RemoteEvent
local RequestGrab = Remotes:WaitForChild("RequestGrab") :: RemoteEvent
local Release = Remotes:WaitForChild("Release") :: RemoteEvent

jugador.CameraMode = Enum.CameraMode.Classic

local generoGui: ScreenGui? = nil
local panelVR: Part? = nil
local generoSurface: SurfaceGui? = nil

local function crearBoton(parent: Instance, texto: string, posicion: UDim2)
	local boton = Instance.new("TextButton")
	boton.Name = texto
	boton.Size = UDim2.new(0.4, 0, 0.28, 0)
	boton.Position = posicion
	boton.BackgroundColor3 = Color3.fromRGB(73, 91, 110)
	boton.BorderSizePixel = 0
	boton.Font = Enum.Font.GothamBold
	boton.Text = texto
	boton.TextColor3 = Color3.new(1, 1, 1)
	boton.TextScaled = true
	boton.Parent = parent
	boton.Activated:Connect(function()
		ElegirGenero:FireServer(texto)
	end)
end

local function cerrarSelector()
	if generoGui then
		generoGui:Destroy()
		generoGui = nil
	end
	if generoSurface then
		generoSurface:Destroy()
		generoSurface = nil
	end
	if panelVR then
		panelVR:Destroy()
		panelVR = nil
	end
end

local function mostrarSelector()
	if jugador:GetAttribute("Genero") ~= nil or generoGui or generoSurface then
		return
	end

	local esVR = VRService.VREnabled
	local contenedor: Instance
	if esVR then
		local panel = Instance.new("Part")
		panel.Name = "PanelGeneroLocal"
		panel.Size = Vector3.new(5, 2.8, 0.12)
		panel.Anchored = true
		panel.CanCollide = false
		panel.CanQuery = false
		panel.CanTouch = false
		panel.Transparency = 1
		panel.Parent = workspace.CurrentCamera
		panelVR = panel

		local surface = Instance.new("SurfaceGui")
		surface.Name = "SelectorGenero"
		surface.Face = Enum.NormalId.Front
		surface.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
		surface.CanvasSize = Vector2.new(1000, 560)
		surface.AlwaysOnTop = true
		surface.Active = true
		surface.Parent = panel
		generoSurface = surface
		contenedor = surface
	else
		local gui = Instance.new("ScreenGui")
		gui.Name = "SelectorGenero"
		gui.ResetOnSpawn = false
		gui.IgnoreGuiInset = true
		gui.Parent = jugador:WaitForChild("PlayerGui")
		generoGui = gui
		contenedor = gui
	end

	local marco = Instance.new("Frame")
	marco.Name = "Marco"
	marco.Size = UDim2.fromScale(1, 1)
	marco.BackgroundColor3 = Color3.fromRGB(25, 30, 36)
	marco.BackgroundTransparency = 0.12
	marco.Parent = contenedor

	local titulo = Instance.new("TextLabel")
	titulo.Name = "Titulo"
	titulo.Size = UDim2.new(0.9, 0, 0.3, 0)
	titulo.Position = UDim2.new(0.05, 0, 0.08, 0)
	titulo.BackgroundTransparency = 1
	titulo.Font = Enum.Font.GothamBold
	titulo.Text = "Elige tu personaje"
	titulo.TextColor3 = Color3.new(1, 1, 1)
	titulo.TextScaled = true
	titulo.Parent = marco

	crearBoton(marco, "Hombre", UDim2.new(0.08, 0, 0.55, 0))
	crearBoton(marco, "Mujer", UDim2.new(0.52, 0, 0.55, 0))
end

local function actualizarSelector()
	if jugador:GetAttribute("Genero") ~= nil then
		cerrarSelector()
	else
		mostrarSelector()
	end
end

jugador:GetAttributeChangedSignal("Genero"):Connect(actualizarSelector)
actualizarSelector()

local agarrado: BasePart? = nil
local solicitudPendiente: BasePart? = nil
local temporizadorSolicitud = 0

local function obtenerManoDerecha(): BasePart?
	local personaje = jugador.Character
	if not personaje then
		return nil
	end
	local parte = personaje:FindFirstChild("RightHand") or personaje:FindFirstChild("Right Arm")
	if parte and parte:IsA("BasePart") then
		return parte
	end
	return personaje:FindFirstChild("HumanoidRootPart") :: BasePart?
end

local function objetoMasCercano(): BasePart?
	local mano = obtenerManoDerecha()
	if not mano then
		return nil
	end

	local mejor: BasePart? = nil
	local mejorDistancia = Config.PC.GrabReach
	for _, objeto in CollectionService:GetTagged(Config.GrabTag) do
		if objeto:IsA("BasePart") and not objeto.Anchored and objeto:IsDescendantOf(workspace) then
			local distancia = (objeto.Position - mano.Position).Magnitude
			if distancia < mejorDistancia then
				mejor = objeto
				mejorDistancia = distancia
			end
		end
	end
	return mejor
end

local function pedirAgarre()
	local objetivo = objetoMasCercano()
	if not objetivo then
		return
	end
	agarrado = objetivo
	solicitudPendiente = objetivo
	temporizadorSolicitud = os.clock()
	RequestGrab:FireServer(objetivo, "PC")
end

local function soltarObjeto(lanzar: boolean)
	local objeto = agarrado
	if not objeto then
		return
	end
	agarrado = nil
	solicitudPendiente = nil
	Release:FireServer(objeto, lanzar)
end

UserInputService.InputBegan:Connect(function(entrada, procesada)
	if procesada or VRService.VREnabled or jugador:GetAttribute("Genero") == nil then
		return
	end
	if entrada.KeyCode == Enum.KeyCode.E then
		if agarrado then
			soltarObjeto(false)
		else
			pedirAgarre()
		end
	elseif entrada.UserInputType == Enum.UserInputType.MouseButton1 and agarrado then
		soltarObjeto(true)
	end
end)

RunService:BindToRenderStep("HTTYDPanelGenero", Enum.RenderPriority.Camera.Value + 1, function()
	if panelVR and panelVR.Parent then
		local camara = workspace.CurrentCamera
		panelVR.CFrame = camara.CFrame * CFrame.new(0, 0, -4)
	end

	if solicitudPendiente then
		if solicitudPendiente:GetAttribute("HeldBy") == jugador.UserId then
			solicitudPendiente = nil
		elseif os.clock() - temporizadorSolicitud > 1 then
			if agarrado == solicitudPendiente then
				agarrado = nil
			end
			solicitudPendiente = nil
		end
	end
end)
