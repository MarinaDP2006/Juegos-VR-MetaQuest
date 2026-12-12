-- TemPad: tableta física en el dorso de la muñeca izquierda (SurfaceGui, nada
-- de pantallas planas pegadas a la cara). Botón "Guardar" pulsable con el índice
-- de la otra mano. VR: botón Y la muestra/oculta. Escritorio: Tab y G.
local TemPad = {}
TemPad.__index = TemPad

local SIZE = Vector3.new(0.55, 0.04, 0.38)

local function makePart(name: string, size: Vector3, color: Color3, parent: Instance): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.Color = color
	p.Material = Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CastShadow = false
	p.Parent = parent
	return p
end

function TemPad.new(parent: Instance)
	local self = setmetatable({}, TemPad)
	self.visible = true
	self.body = makePart("TemPad", SIZE, Color3.fromRGB(70, 55, 40), parent)
	self.body.CanQuery = false
	self.screen = makePart("Pantalla", Vector3.new(SIZE.X - 0.05, 0.01, SIZE.Z - 0.05), Color3.fromRGB(20, 14, 10), parent)
	self.screen.CanQuery = false
	self.saveButton = makePart("BotonGuardar", Vector3.new(0.14, 0.05, 0.09), Color3.fromRGB(255, 140, 40), parent)
	self.saveButton.Material = Enum.Material.Neon

	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Top
	gui.LightInfluence = 0
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 900
	gui.Parent = self.screen
	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0, 6)
	list.HorizontalAlignment = Enum.HorizontalAlignment.Center
	list.Parent = gui
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 12)
	pad.Parent = gui

	local function line(text: string, size: number, color: Color3): TextLabel
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency = 1
		t.Size = UDim2.new(1, -20, 0, size + 6)
		t.Font = Enum.Font.Code
		t.TextSize = size
		t.TextColor3 = color
		t.TextWrapped = true
		t.Text = text
		t.Parent = gui
		return t
	end
	line("TEMPAD", 44, Color3.fromRGB(255, 150, 50))
	self.heroLine = line("Héroe: sin elegir", 30, Color3.fromRGB(255, 220, 170))
	self.worldLine = line("Toca un pedestal para elegir", 24, Color3.fromRGB(220, 180, 130))
	self.statusLine = line("", 24, Color3.fromRGB(140, 255, 160))
	line("[Guardar] →", 22, Color3.fromRGB(255, 140, 40))
	return self
end

function TemPad:setHero(hero: any?)
	if hero then
		self.heroLine.Text = "Héroe: " .. hero.name
		self.worldLine.Text = "Campaña: " .. hero.world
	else
		self.heroLine.Text = "Héroe: sin elegir"
		self.worldLine.Text = "Toca un pedestal para elegir"
	end
end

function TemPad:setStatus(text: string, ok: boolean)
	self.statusLine.Text = text
	self.statusLine.TextColor3 = ok and Color3.fromRGB(140, 255, 160) or Color3.fromRGB(255, 120, 100)
	task.delay(4, function()
		if self.statusLine.Text == text then
			self.statusLine.Text = ""
		end
	end)
end

function TemPad:toggle()
	self.visible = not self.visible
end

-- handCFrame: mano izquierda (palma abajo); la TemPad va en el dorso de la muñeca.
function TemPad:update(handCFrame: CFrame)
	local t = self.visible and 0 or 1
	for _, p in { self.body, self.screen, self.saveButton } do
		p.Transparency = t
	end
	local base = handCFrame * CFrame.new(0, 0.1, 0.32) * CFrame.Angles(math.rad(10), 0, 0)
	workspace:BulkMoveTo({ self.body, self.screen, self.saveButton }, {
		base,
		base * CFrame.new(0, SIZE.Y / 2 + 0.006, 0),
		base * CFrame.new(SIZE.X / 2 + 0.08, 0.01, 0),
	}, Enum.BulkMoveMode.FireCFrameChanged)
end

return TemPad
