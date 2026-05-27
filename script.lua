-- // ULTRA DISCRETO v9.5 FIXED (MANUAL DRAG, CTRL TOGGLE, WORKING SLIDER & AUTO-UPDATE)

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local HitboxEnabled = false
local WeaponESPEnabled = false
local FPSBoostEnabled = false
local NoRecoilEnabled = false
local SilentAimEnabled = false
local MenuVisible = true 
local TargetHitboxMultiplier = 5.0 -- Valor inicial intermedio

local OriginalSizes = {}
local Billboards = {}
local OriginalSettings = {}
local OriginalMaterials = {}

-- ================= GUI =================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "UltraDiscretoV9_Fixed"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = PlayerGui

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0,250,0,320) 
MainFrame.Position = UDim2.new(0.5,-125,0.3,0)
MainFrame.BackgroundColor3 = Color3.fromRGB(10,10,15)
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Active = true       
MainFrame.Parent = ScreenGui

Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0,12)

local Stroke = Instance.new("UIStroke")
Stroke.Color = Color3.fromRGB(0,255,200)
Stroke.Thickness = 1.5
Stroke.Transparency = 0.35
Stroke.Parent = MainFrame

local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1,0,0,36)
TitleBar.BackgroundColor3 = Color3.fromRGB(15,15,25)
TitleBar.Parent = MainFrame

Instance.new("UICorner", TitleBar).CornerRadius = UDim.new(0,12)

local TitleText = Instance.new("TextLabel")
TitleText.Size = UDim2.new(1,0,1,0)
TitleText.Position = UDim2.new(0,14,0,0)
TitleText.BackgroundTransparency = 1
TitleText.Text = "Hax Scripts Services v9.5"
TitleText.TextColor3 = Color3.fromRGB(0,255,220)
TitleText.Font = Enum.Font.GothamBold
TitleText.TextSize = 14
TitleText.TextXAlignment = Enum.TextXAlignment.Left
TitleText.Parent = TitleBar

-- ================= SISTEMA DE ARRASTRE MANUAL (FIX PARA ENTRADAS DE ELEMENTOS) =================
local draggingMenu = false
local dragInput, dragStart, startPos

local function updateMenuPosition(input)
	local delta = input.Position - dragStart
	MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
end

TitleBar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		draggingMenu = true
		dragStart = input.Position
		startPos = MainFrame.Position
		
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				draggingMenu = false
			end
		end)
	end
end)

TitleBar.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		dragInput = input
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if input == dragInput and draggingMenu then
		updateMenuPosition(input)
	end
end)

-- ================= SCROLL =================
local Scroll = Instance.new("ScrollingFrame")
Scroll.Size = UDim2.new(1,-20,1,-52)
Scroll.Position = UDim2.new(0,10,0,44)
Scroll.BackgroundTransparency = 1
Scroll.ScrollBarThickness = 4
Scroll.ScrollBarImageColor3 = Color3.fromRGB(0,255,200)
Scroll.CanvasSize = UDim2.new(0,0,0,0)
Scroll.Parent = MainFrame

local UIListLayout = Instance.new("UIListLayout")
UIListLayout.Padding = UDim.new(0,8)
UIListLayout.Parent = Scroll

UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	Scroll.CanvasSize = UDim2.new(0,0,0,UIListLayout.AbsoluteContentSize.Y + 10)
end)

-- ================= TOGGLE CREATOR =================
local function CreateToggle(name)
	local ToggleFrame = Instance.new("Frame")
	ToggleFrame.Size = UDim2.new(1,0,0,42)
	ToggleFrame.BackgroundColor3 = Color3.fromRGB(20,20,30)
	ToggleFrame.Parent = Scroll
	Instance.new("UICorner", ToggleFrame).CornerRadius = UDim.new(0,10)

	local Label = Instance.new("TextLabel")
	Label.Size = UDim2.new(0.65,0,1,0)
	Label.Position = UDim2.new(0,14,0,0)
	Label.BackgroundTransparency = 1
	Label.Text = name
	Label.TextColor3 = Color3.fromRGB(220,220,220)
	Label.Font = Enum.Font.GothamSemibold
	Label.TextSize = 14
	Label.TextXAlignment = Enum.TextXAlignment.Left
	Label.Parent = ToggleFrame

	local Switch = Instance.new("Frame")
	Switch.Size = UDim2.new(0,42,0,24)
	Switch.Position = UDim2.new(1,-54,0.5,-12)
	Switch.BackgroundColor3 = Color3.fromRGB(40,40,50)
	Switch.Parent = ToggleFrame
	Instance.new("UICorner", Switch).CornerRadius = UDim.new(1,0)

	local Knob = Instance.new("Frame")
	Knob.Size = UDim2.new(0,20,0,20)
	Knob.Position = UDim2.new(0,2,0.5,-10)
	Knob.BackgroundColor3 = Color3.fromRGB(255,255,255)
	Knob.Parent = Switch
	Instance.new("UICorner", Knob).CornerRadius = UDim.new(1,0)

	return ToggleFrame, Switch, Knob
end

local HitboxToggle, HitboxSwitch, HitboxKnob = CreateToggle("Chest Hitbox")
local WeaponToggle, WeaponSwitch, WeaponKnob = CreateToggle("Weapon ESP")
local FPSToggle, FPSSwitch, FPSKnob = CreateToggle("FPS Boost")
local NoRecoilToggle, NoRecoilSwitch, NoRecoilKnob = CreateToggle("No Recoil + No Blur")
local SilentAimToggle, SilentAimSwitch, SilentAimKnob = CreateToggle("Silent Aim (Click Derecho)")

-- ================= SLIDER CREATOR (TOTALMENTE ARREGLADO) =================
local function CreateSlider(name, min, max, initialValue)
	local SliderFrame = Instance.new("Frame")
	SliderFrame.Size = UDim2.new(1,0,0,50)
	SliderFrame.BackgroundColor3 = Color3.fromRGB(20,20,30)
	SliderFrame.Parent = Scroll
	Instance.new("UICorner", SliderFrame).CornerRadius = UDim.new(0,10)

	local Label = Instance.new("TextLabel")
	Label.Size = UDim2.new(0.65,0,0.5,0)
	Label.Position = UDim2.new(0,14,0,0)
	Label.BackgroundTransparency = 1
	Label.Text = name
	Label.TextColor3 = Color3.fromRGB(220,220,220)
	Label.Font = Enum.Font.GothamSemibold
	Label.TextSize = 12
	Label.TextXAlignment = Enum.TextXAlignment.Left
	Label.Parent = SliderFrame

	local ValueLabel = Instance.new("TextLabel")
	ValueLabel.Size = UDim2.new(0.35,0,0.5,0)
	ValueLabel.Position = UDim2.new(0.65,-14,0,0)
	ValueLabel.BackgroundTransparency = 1
	ValueLabel.Text = tostring(initialValue)
	ValueLabel.TextColor3 = Color3.fromRGB(0,255,200)
	ValueLabel.Font = Enum.Font.GothamSemibold
	ValueLabel.TextSize = 12
	ValueLabel.TextXAlignment = Enum.TextXAlignment.Right
	ValueLabel.Parent = SliderFrame

	local SliderButton = Instance.new("TextButton")
	SliderButton.Size = UDim2.new(1,-28,0,14)
	SliderButton.Position = UDim2.new(0,14,0.5,3)
	SliderButton.BackgroundTransparency = 1
	SliderButton.Text = ""
	SliderButton.Parent = SliderFrame

	local SliderBack = Instance.new("Frame")
	SliderBack.Size = UDim2.new(1,0,0,8)
	SliderBack.Position = UDim2.new(0,0,0.5,-4)
	SliderBack.BackgroundColor3 = Color3.fromRGB(40,40,50)
	SliderBack.Parent = SliderButton
	Instance.new("UICorner", SliderBack).CornerRadius = UDim.new(1,0)

	local SliderFill = Instance.new("Frame")
	SliderFill.Size = UDim2.new((initialValue - min) / (max - min),0,1,0) 
	SliderFill.BackgroundColor3 = Color3.fromRGB(0,255,200) 
	SliderFill.BorderSizePixel = 0
	SliderFill.Parent = SliderBack
	Instance.new("UICorner", SliderFill).CornerRadius = UDim.new(1,0)

	local Knob = Instance.new("Frame") 
	Knob.Size = UDim2.new(0,16,0,16)
	Knob.Position = UDim2.new((initialValue - min) / (max - min),-8,0.5,-8)
	Knob.BackgroundColor3 = Color3.fromRGB(255,255,255)
	Knob.Parent = SliderBack
	Instance.new("UICorner", Knob).CornerRadius = UDim.new(1,0)
	
	local KnobStroke = Instance.new("UIStroke")
	KnobStroke.Color = Color3.fromRGB(0,255,220)
	KnobStroke.Thickness = 1.5
	KnobStroke.Parent = Knob

	local isDraggingSlider = false

	local function UpdateSlider()
		local mousePos = UserInputService:GetMouseLocation().X
		local backX = SliderBack.AbsolutePosition.X
		local backWidth = SliderBack.AbsoluteSize.X
		local proportion = math.clamp((mousePos - backX) / backWidth, 0, 1)
		local newValue = min + proportion * (max - min)
		
		SliderFill.Size = UDim2.new(proportion, 0, 1, 0)
		Knob.Position = UDim2.new(proportion, -8, 0.5, -8)
		
		TargetHitboxMultiplier = newValue
		ValueLabel.Text = string.format("%.1f", newValue)
		
		if HitboxEnabled then
			for _, plr in pairs(Players:GetPlayers()) do
				if plr ~= LocalPlayer and plr.Character then
					ApplyHitboxToCharacter(plr.Character)
				end
			end
		end
	end

	SliderButton.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			isDraggingSlider = true
			UpdateSlider()
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			isDraggingSlider = false
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if isDraggingSlider and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			UpdateSlider()
		end
	end)

	return SliderFrame, ValueLabel
end

-- Rango extendido a 15.0 para permitir Hitboxes notablemente gigantes
local HitboxSliderFrame, HitboxValueLabel = CreateSlider("Multiplier Chest Size", 1.0, 15.0, TargetHitboxMultiplier)

-- ================= TOGGLE ANIMATION =================
local function AnimateToggle(switch, knob, enabled)
	if enabled then
		TweenService:Create(switch, TweenInfo.new(0.25), {BackgroundColor3 = Color3.fromRGB(0,255,180)}):Play()
		TweenService:Create(knob, TweenInfo.new(0.25), {Position = UDim2.new(1,-22,0.5,-10)}):Play()
	else
		TweenService:Create(switch, TweenInfo.new(0.25), {BackgroundColor3 = Color3.fromRGB(40,40,50)}):Play()
		TweenService:Create(knob, TweenInfo.new(0.25), {Position = UDim2.new(0,2,0.5,-10)}):Play()
	end
end

-- ================= APLICADOR INDIVIDUAL DE HITBOX =================
function ApplyHitboxToCharacter(character)
	if not HitboxEnabled then return end
	local torso = character:WaitForChild("UpperTorso", 5) or character:WaitForChild("Torso", 5)
	if torso then
		if not OriginalSizes[torso] then OriginalSizes[torso] = torso.Size end
		
		torso.Size = OriginalSizes[torso] + Vector3.new(TargetHitboxMultiplier, TargetHitboxMultiplier, TargetHitboxMultiplier)
		torso.Transparency = 0.65
		torso.Material = Enum.Material.ForceField
		torso.Color = Color3.fromRGB(255, 40, 40)
		torso.CanCollide = false
	end
end

-- ================= CHEST HITBOX =================
function ToggleHitbox()
	HitboxEnabled = not HitboxEnabled
	AnimateToggle(HitboxSwitch, HitboxKnob, HitboxEnabled)

	for _, plr in pairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and plr.Character then
			if HitboxEnabled then
				ApplyHitboxToCharacter(plr.Character)
			else
				local torso = plr.Character:FindFirstChild("UpperTorso") or plr.Character:FindFirstChild("Torso")
				if torso then
					if OriginalSizes[torso] then torso.Size = OriginalSizes[torso] end
					torso.Transparency = 0
					torso.Material = Enum.Material.Plastic
				end
			end
		end
	end
end

-- ================= SMART SILENT AIM =================
local function GetClosestPlayerToCrosshair()
	local closest, closestDist = nil, math.huge
	local camera = workspace.CurrentCamera
	local screenCenter = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)

	for _, plr in pairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("Humanoid") and plr.Character.Humanoid.Health > 0 then
			local torso = plr.Character:FindFirstChild("UpperTorso") or plr.Character:FindFirstChild("Torso")
			if torso then
				local screenPos, onScreen = camera:WorldToViewportPoint(torso.Position)
				if onScreen then
					local distToCrosshair = (Vector2.new(screenPos.X, screenPos.Y) - screenCenter).Magnitude
					if distToCrosshair < closestDist then
						closestDist = distToCrosshair
						closest = torso
					end
				end
			end
		end
	end
	return closest
end

RunService.RenderStepped:Connect(function()
	if SilentAimEnabled and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
		local target = GetClosestPlayerToCrosshair()
		if target then
			local camera = workspace.CurrentCamera
			local direction = (target.Position - camera.CFrame.Position).Unit
			camera.CFrame = CFrame.lookAt(camera.CFrame.Position, camera.CFrame.Position + direction)
		end
	end
end)

-- ================= FPS BOOST =================
function ToggleFPSBoost()
	FPSBoostEnabled = not FPSBoostEnabled
	AnimateToggle(FPSSwitch, FPSKnob, FPSBoostEnabled)

	if FPSBoostEnabled then
		OriginalSettings.Brightness = Lighting.Brightness
		OriginalSettings.GlobalShadows = Lighting.GlobalShadows
		OriginalSettings.FogEnd = Lighting.FogEnd

		Lighting.Brightness = 0
		Lighting.GlobalShadows = false
		Lighting.FogEnd = 999999

		for _, v in pairs(workspace:GetDescendants()) do
			if v:IsA("BasePart") and not OriginalMaterials[v] then
				OriginalMaterials[v] = v.Material
				v.Material = Enum.Material.Plastic
				v.Reflectance = 0
			end
		end
	else
		Lighting.Brightness = OriginalSettings.Brightness or 2
		Lighting.GlobalShadows = OriginalSettings.GlobalShadows or true
		Lighting.FogEnd = OriginalSettings.FogEnd or 100000

		for part, mat in pairs(OriginalMaterials) do
			if part and part.Parent then
				part.Material = mat
			end
		end
		OriginalMaterials = {}
	end
end

-- ================= NO RECOIL =================
function ToggleNoRecoil()
	NoRecoilEnabled = not NoRecoilEnabled
	AnimateToggle(NoRecoilSwitch, NoRecoilKnob, NoRecoilEnabled)
end

RunService.RenderStepped:Connect(function()
	if NoRecoilEnabled and LocalPlayer.Character then
		local tool = LocalPlayer.Character:FindFirstChildOfClass("Tool")
		if tool then
			for _, v in pairs(tool:GetDescendants()) do
				local n = v.Name:lower()
				if n:find("recoil") or n:find("kick") or n:find("spread") or n:find("shake") then
					if v:IsA("NumberValue") or v:IsA("IntValue") then
						v.Value = 0
					end
				end
			end
		end

		local blur = Lighting:FindFirstChildOfClass("BlurEffect")
		if blur then blur.Size = 0 end
	end
end)

-- ================= WEAPON ESP =================
function CreateWeaponESP(plr)
	if Billboards[plr] then Billboards[plr]:Destroy() end
	if not WeaponESPEnabled then return end
	
	local character = plr.Character or plr.CharacterAdded:Wait()
	local root = character:WaitForChild("HumanoidRootPart", 5)
	if not root then return end

	local gui = Instance.new("BillboardGui")
	gui.Adornee = root
	gui.AlwaysOnTop = true
	gui.Size = UDim2.new(0,110,0,38)
	gui.StudsOffset = Vector3.new(0,-3.2,0)
	gui.Parent = character

	local wt = Instance.new("TextLabel", gui) wt.Size = UDim2.new(1,0,0.55,0) wt.BackgroundTransparency = 1 wt.Text = "Fist" wt.TextColor3 = Color3.fromRGB(255,255,255) wt.TextStrokeTransparency = 0 wt.Font = Enum.Font.SourceSansBold wt.TextScaled = true
	local dt = Instance.new("TextLabel", gui) dt.Size = UDim2.new(1,0,0.45,0) dt.Position = UDim2.new(0,0,0.55,0) dt.BackgroundTransparency = 1 dt.Text = "0m" dt.TextColor3 = Color3.fromRGB(180,180,180) dt.TextStrokeTransparency = 0 dt.Font = Enum.Font.SourceSansBold dt.TextScaled = true

	Billboards[plr] = gui

	task.spawn(function()
		while gui and gui.Parent and WeaponESPEnabled do
			if character and character:FindFirstChild("HumanoidRootPart") and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
				local currentTool = character:FindFirstChildOfClass("Tool")
				wt.Text = currentTool and currentTool.Name or "Fist"
				local distance = math.floor((LocalPlayer.Character.HumanoidRootPart.Position - character.HumanoidRootPart.Position).Magnitude)
				dt.Text = tostring(distance) .. "m"
			end
			task.wait(0.3)
		end
	end)
end

function ToggleWeaponESP()
	WeaponESPEnabled = not WeaponESPEnabled
	AnimateToggle(WeaponSwitch, WeaponKnob, WeaponESPEnabled)

	if WeaponESPEnabled then
		for _, plr in pairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer then CreateWeaponESP(plr) end
		end
	else
		for _, gui in pairs(Billboards) do if gui and gui.Parent then gui:Destroy() end end
		Billboards = {}
	end
end

-- ================= ESCUCHA AUTOMÁTICA DE NUEVOS JUGADORES =================
local function MonitorPlayer(plr)
	if plr == LocalPlayer then return end
	
	plr.CharacterAdded:Connect(function(char)
		task.wait(0.5) 
		
		if HitboxEnabled then
			ApplyHitboxToCharacter(char)
		end
		
		if WeaponESPEnabled then
			CreateWeaponESP(plr)
		end
	end)
end

for _, player in pairs(Players:GetPlayers()) do
	MonitorPlayer(player)
end

Players.PlayerAdded:Connect(MonitorPlayer)

Players.PlayerRemoving:Connect(function(plr)
	if Billboards[plr] then
		Billboards[plr]:Destroy()
		Billboards[plr] = nil
	end
end)

-- ================= INTERACCIONES DE LOS BOTONES =================
HitboxToggle.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then ToggleHitbox() end end)
WeaponToggle.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then ToggleWeaponESP() end end)
FPSToggle.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then ToggleFPSBoost() end end)
NoRecoilToggle.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then ToggleNoRecoil() end end)
SilentAimToggle.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then 
	SilentAimEnabled = not SilentAimEnabled 
	AnimateToggle(SilentAimSwitch, SilentAimKnob, SilentAimEnabled)
end end)

-- ================= TOGGLE MENÚ CON CTRL DERECHO =================
UserInputService.InputBegan:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.RightControl then
		MenuVisible = not MenuVisible
		if MenuVisible then
			MainFrame.Visible = true
			TweenService:Create(MainFrame, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.new(0, 250, 0, 320), Position = UDim2.new(0.5,-125,0.3,0)}):Play() 
			TweenService:Create(Stroke, TweenInfo.new(0.35), {Transparency = 0.35}):Play()
		else
			TweenService:Create(MainFrame, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Size = UDim2.new(0, 250, 0, 0), Position = UDim2.new(0.5,-125,1,0)}):Play() 
			TweenService:Create(Stroke, TweenInfo.new(0.35), {Transparency = 1}):Play()
			task.wait(0.35)
			MainFrame.Visible = false
		end
	end
end)

print("✅ Ultra Discreto v9.5 - Manual Drag & Slider UI fully responsive!")
