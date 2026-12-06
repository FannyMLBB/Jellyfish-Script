--// Liquid Glass Dummy + 3D Beveled Edge Refraction (Delta Compatible)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
local UI_NAME = "LiquidGlassRefractionDummy"
local FOLDER_NAME = "LiquidGlass3D_Rig"
local BIND_NAME = "LiquidGlassRefractionSync"

--// Bersihkan instance lama jika skrip dijalankan ulang
local function getGuiParent()
	if typeof(gethui) == "function" then
		return gethui()
	end
	local ok, coreGui = pcall(function()
		return game:GetService("CoreGui")
	end)
	if ok and coreGui then
		return coreGui
	end
	return LocalPlayer:WaitForChild("PlayerGui")
end

local guiParent = getGuiParent()
if guiParent:FindFirstChild(UI_NAME) then
	guiParent[UI_NAME]:Destroy()
end
pcall(function()
	RunService:UnbindFromRenderStep(BIND_NAME)
end)
if workspace.CurrentCamera and workspace.CurrentCamera:FindFirstChild(FOLDER_NAME) then
	workspace.CurrentCamera[FOLDER_NAME]:Destroy()
end

--// Pengaturan Refraksi
local CONFIG = {
	Distance = 1.0,          -- Jarak kaca dari kamera (stud)
	EdgeRatio = 0.16,        -- Ketebalan area belokan tepi (relatif terhadap ukuran frame)
	TiltAngles = {15, 25, 35, 45},
	TiltIndex = 2,           -- Default: 25 derajat
	CenterTransparency = 0.97,
	EdgeTransparency = 0.95,
	GlassTint = Color3.fromRGB(215, 190, 255),
}

--// Buat ScreenGui
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = UI_NAME
ScreenGui.IgnoreGuiInset = true
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = guiParent

--// Helper: Rim Shimmer Border
local function applyLiquidStyle(frame, cornerRadius)
	frame.BackgroundColor3 = Color3.fromRGB(18, 12, 28)
	frame.BackgroundTransparency = 0.58
	frame.BorderSizePixel = 0

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, cornerRadius)
	corner.Parent = frame

	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 1.6
	stroke.Transparency = 0.15
	stroke.Color = Color3.fromRGB(255, 255, 255)
	stroke.Parent = frame

	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0.0, Color3.fromRGB(255, 95, 215)),
		ColorSequenceKeypoint.new(0.35, Color3.fromRGB(160, 90, 255)),
		ColorSequenceKeypoint.new(0.7, Color3.fromRGB(255, 130, 80)),
		ColorSequenceKeypoint.new(1.0, Color3.fromRGB(255, 95, 215)),
	})
	gradient.Parent = stroke

	return gradient
end

--// Main Window
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.fromOffset(320, 200)
MainFrame.Position = UDim2.new(0.5, -160, 0.5, -100)
MainFrame.Parent = ScreenGui
local mainGradient = applyLiquidStyle(MainFrame, 16)

--// Header Bar
local Header = Instance.new("Frame")
Header.Name = "Header"
Header.Size = UDim2.new(1, 0, 0, 38)
Header.BackgroundTransparency = 1
Header.Parent = MainFrame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -90, 1, 0)
Title.Position = UDim2.fromOffset(14, 0)
Title.BackgroundTransparency = 1
Title.Text = "LIQUID GLASS DUMMY"
Title.TextColor3 = Color3.fromRGB(245, 238, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 14
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

local function makeHeaderBtn(text, offsetX, bgColor)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.fromOffset(26, 26)
	btn.Position = UDim2.new(1, offsetX, 0.5, -13)
	btn.BackgroundColor3 = bgColor
	btn.BackgroundTransparency = 0.45
	btn.Text = text
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 14
	btn.AutoButtonColor = true
	btn.Parent = Header

	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(1, 0)
	c.Parent = btn
	return btn
end

local MinBtn = makeHeaderBtn("-", -64, Color3.fromRGB(130, 85, 255))
local CloseBtn = makeHeaderBtn("×", -32, Color3.fromRGB(255, 80, 120))

--// Body Dummy Controls
local InfoLabel = Instance.new("TextLabel")
InfoLabel.Size = UDim2.new(1, -28, 0, 44)
InfoLabel.Position = UDim2.fromOffset(14, 48)
InfoLabel.BackgroundTransparency = 1
InfoLabel.Text = "Geser UI ke area terang/objek 3D untuk melihat pembiasan lensa di tepi.\n(Wajib Graphics Quality >= 8)"
InfoLabel.TextColor3 = Color3.fromRGB(220, 210, 235)
InfoLabel.Font = Enum.Font.Gotham
InfoLabel.TextSize = 12
InfoLabel.TextWrapped = true
InfoLabel.TextXAlignment = Enum.TextXAlignment.Left
InfoLabel.Parent = MainFrame

local TiltBtn = Instance.new("TextButton")
TiltBtn.Size = UDim2.new(1, -28, 0, 36)
TiltBtn.Position = UDim2.fromOffset(14, 108)
TiltBtn.BackgroundColor3 = Color3.fromRGB(150, 80, 255)
TiltBtn.BackgroundTransparency = 0.35
TiltBtn.Text = "Refraction Tilt: " .. CONFIG.TiltAngles[CONFIG.TiltIndex] .. "°"
TiltBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
TiltBtn.Font = Enum.Font.GothamSemibold
TiltBtn.TextSize = 13
TiltBtn.Parent = MainFrame

local tiltCorner = Instance.new("UICorner")
tiltCorner.CornerRadius = UDim.new(0, 10)
tiltCorner.Parent = TiltBtn

local EdgeBtn = Instance.new("TextButton")
EdgeBtn.Size = UDim2.new(1, -28, 0, 32)
EdgeBtn.Position = UDim2.fromOffset(14, 152)
EdgeBtn.BackgroundColor3 = Color3.fromRGB(255, 115, 90)
EdgeBtn.BackgroundTransparency = 0.45
EdgeBtn.Text = "Edge Width: Normal (16%)"
EdgeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
EdgeBtn.Font = Enum.Font.GothamSemibold
EdgeBtn.TextSize = 12
EdgeBtn.Parent = MainFrame

local edgeCorner = Instance.new("UICorner")
edgeCorner.CornerRadius = UDim.new(0, 10)
edgeCorner.Parent = EdgeBtn

--// Mini Page (Compact Minimize)
local MiniFrame = Instance.new("Frame")
MiniFrame.Name = "MiniFrame"
MiniFrame.Size = UDim2.fromOffset(140, 40)
MiniFrame.Position = UDim2.new(0.5, -70, 0.15, 0)
MiniFrame.Visible = false
MiniFrame.Parent = ScreenGui
local miniGradient = applyLiquidStyle(MiniFrame, 20)

local RestoreBtn = Instance.new("TextButton")
RestoreBtn.Size = UDim2.new(1, 0, 1, 0)
RestoreBtn.BackgroundTransparency = 1
RestoreBtn.Text = "◆ LIQUID UI"
RestoreBtn.TextColor3 = Color3.fromRGB(250, 240, 255)
RestoreBtn.Font = Enum.Font.GothamBold
RestoreBtn.TextSize = 13
RestoreBtn.Parent = MiniFrame

--// Sistem Dragging (Support Mouse & Touch Mobile)
local function enableDrag(dragHandle, targetFrame, onClickWithoutDrag)
	local dragging = false
	local moved = false
	local dragStart, startPos

	dragHandle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			moved = false
			dragStart = input.Position
			startPos = targetFrame.Position

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
					if not moved and onClickWithoutDrag then
						onClickWithoutDrag()
					end
				end
			end)
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			if delta.Magnitude > 5 then
				moved = true
			end
			targetFrame.Position = UDim2.new(
				startPos.X.Scale, startPos.X.Offset + delta.X,
				startPos.Y.Scale, startPos.Y.Offset + delta.Y
			)
		end
	end)
end

enableDrag(Header, MainFrame)
enableDrag(RestoreBtn, MiniFrame, function()
	MiniFrame.Visible = false
	MainFrame.Visible = true
end)

MinBtn.MouseButton1Click:Connect(function()
	MainFrame.Visible = false
	MiniFrame.Visible = true
end)

TiltBtn.MouseButton1Click:Connect(function()
	CONFIG.TiltIndex = (CONFIG.TiltIndex % #CONFIG.TiltAngles) + 1
	TiltBtn.Text = "Refraction Tilt: " .. CONFIG.TiltAngles[CONFIG.TiltIndex] .. "°"
end)

local edgeModes = {
	{label = "Small (10%)", ratio = 0.10},
	{label = "Normal (16%)", ratio = 0.16},
	{label = "Wide (24%)", ratio = 0.24},
}
local edgeIdx = 2
EdgeBtn.MouseButton1Click:Connect(function()
	edgeIdx = (edgeIdx % #edgeModes) + 1
	CONFIG.EdgeRatio = edgeModes[edgeIdx].ratio
	EdgeBtn.Text = "Edge Width: " .. edgeModes[edgeIdx].label
end)

--// Setup 3D Beveled Glass Rig
local GlassFolder = Instance.new("Folder")
GlassFolder.Name = FOLDER_NAME
GlassFolder.Parent = workspace.CurrentCamera

local function createGlassPart(name, transparency)
	local p = Instance.new("Part")
	p.Name = name
	p.Material = Enum.Material.Glass
	p.Color = CONFIG.GlassTint
	p.Transparency = transparency
	p.CastShadow = false
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = GlassFolder
	return p
end

local centerGlass = createGlassPart("CenterGlass", CONFIG.CenterTransparency)
local topEdge     = createGlassPart("TopEdge", CONFIG.EdgeTransparency)
local bottomEdge  = createGlassPart("BottomEdge", CONFIG.EdgeTransparency)
local leftEdge    = createGlassPart("LeftEdge", CONFIG.EdgeTransparency)
local rightEdge   = createGlassPart("RightEdge", CONFIG.EdgeTransparency)

local allParts = {centerGlass, topEdge, bottomEdge, leftEdge, rightEdge}

--// Sinkronisasi 3D Glass ke Frame UI Aktif
local shimmerAngle = 0
RunService:BindToRenderStep(BIND_NAME, Enum.RenderPriority.Camera.Value + 1, function(dt)
	local cam = workspace.CurrentCamera
	if not cam then return end
	if GlassFolder.Parent ~= cam then
		GlassFolder.Parent = cam
	end

	-- Animasi rim shimmer
	shimmerAngle = (shimmerAngle + dt * 65) % 360
	mainGradient.Rotation = shimmerAngle
	miniGradient.Rotation = shimmerAngle

	local activeFrame = MainFrame.Visible and MainFrame or (MiniFrame.Visible and MiniFrame or nil)
	if not activeFrame then
		for _, p in ipairs(allParts) do
			p.CFrame = CFrame.new(0, -1e5, 0)
		end
		return
	end

	local vp = cam.ViewportSize
	if vp.X <= 0 or vp.Y <= 0 then return end

	local absPos = activeFrame.AbsolutePosition
	local absSize = activeFrame.AbsoluteSize

	local dist = CONFIG.Distance
	local planeHeight = 2 * dist * math.tan(math.rad(cam.FieldOfView) * 0.5)
	local planeWidth = planeHeight * (vp.X / vp.Y)

	local cx = absPos.X + absSize.X * 0.5
	local cy = absPos.Y + absSize.Y * 0.5

	local nx = (cx / vp.X) - 0.5
	local ny = 0.5 - (cy / vp.Y)

	local w = (absSize.X / vp.X) * planeWidth
	local h = (absSize.Y / vp.Y) * planeHeight

	local baseCF = cam.CFrame * CFrame.new(nx * planeWidth, ny * planeHeight, -dist)
	local edgeThick = math.clamp(math.min(w, h) * CONFIG.EdgeRatio, 0.015, 0.14)
	local tilt = math.rad(CONFIG.TiltAngles[CONFIG.TiltIndex])

	-- Panel tengah
	centerGlass.Size = Vector3.new(math.max(0.01, w - edgeThick), math.max(0.01, h - edgeThick), 0.02)
	centerGlass.CFrame = baseCF

	-- 4 Sisi miring (Beveled Refraction Edges)
	topEdge.Size = Vector3.new(w, edgeThick, 0.035)
	topEdge.CFrame = baseCF * CFrame.new(0, (h - edgeThick) * 0.5, -0.008) * CFrame.Angles(tilt, 0, 0)

	bottomEdge.Size = Vector3.new(w, edgeThick, 0.035)
	bottomEdge.CFrame = baseCF * CFrame.new(0, -(h - edgeThick) * 0.5, -0.008) * CFrame.Angles(-tilt, 0, 0)

	leftEdge.Size = Vector3.new(edgeThick, h, 0.035)
	leftEdge.CFrame = baseCF * CFrame.new(-(w - edgeThick) * 0.5, 0, -0.008) * CFrame.Angles(0, -tilt, 0)

	rightEdge.Size = Vector3.new(edgeThick, h, 0.035)
	rightEdge.CFrame = baseCF * CFrame.new((w - edgeThick) * 0.5, 0, -0.008) * CFrame.Angles(0, tilt, 0)
end)

--// Cleanup saat ditutup
CloseBtn.MouseButton1Click:Connect(function()
	pcall(function()
		RunService:UnbindFromRenderStep(BIND_NAME)
	end)
	if GlassFolder then
		GlassFolder:Destroy()
	end
	ScreenGui:Destroy()
end)
