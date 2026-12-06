--[[
    Liquid Glass UI Preview v3 (Edge Lensing / Curved Refraction Test)
    Kompatibel: Delta Executor (Mobile/Touch & Mouse)
    Syarat Wajib: Graphics Quality Roblox minimal level 8+
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")

local LocalPlayer = Players.LocalPlayer

-- 1. Safe GUI Parent (Kompatibel Delta)
local function getGuiParent()
    local ok, hui = pcall(function() return gethui and gethui() end)
    if ok and hui then return hui end
    local okCore, coreGui = pcall(function() return game:GetService("CoreGui") end)
    if okCore and coreGui then return coreGui end
    return LocalPlayer:WaitForChild("PlayerGui")
end

local GuiParent = getGuiParent()
local GUI_NAME = "LiquidGlassFischPreview"

-- Cleanup instance lama
if GuiParent:FindFirstChild(GUI_NAME) then GuiParent[GUI_NAME]:Destroy() end
if workspace.CurrentCamera:FindFirstChild("LiquidGlassFolder") then
    workspace.CurrentCamera.LiquidGlassFolder:Destroy()
end
if Lighting:FindFirstChild("LiquidGlassDoF") then Lighting.LiquidGlassDoF:Destroy() end

local function tween(obj, info, props)
    local t = TweenService:Create(obj, info, props)
    t:Play()
    return t
end

local TWEEN_LIQUID = TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local TWEEN_SPRING = TweenInfo.new(0.38, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local TWEEN_FAST   = TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

local Connections = {}
local ShimmerEnabled = true
local EdgeCylinderEnabled = true   -- Efek melengkung di 4 pinggiran (Border Silinder)
local ConvexLensEnabled = false    -- Efek lensa cembung penuh (SpecialMesh Sphere)
local BlurDoFEnabled = false       -- Dimatikan dulu agar refraksi tajam terlihat jelas
local LensThickness = 0.08         -- Ketebalan kelengkungan lensa
local GlassTransparency = 0.30

-- 2. Setup 3D Glass Objects (Border Silinder + Lensa Cembung)
local GlassFolder = Instance.new("Folder")
GlassFolder.Name = "LiquidGlassFolder"
GlassFolder.Parent = workspace.CurrentCamera

local function makeGlassPart(name, shape)
    local p = Instance.new("Part")
    p.Name = name
    p.Shape = shape or Enum.PartType.Block
    p.Material = Enum.Material.Glass
    p.Color = Color3.fromRGB(255, 255, 255)
    p.Transparency = 0.985 -- Nilai optimal refraksi Glass Roblox
    p.Anchored = true
    p.CanCollide = false
    p.CanQuery = false
    p.CanTouch = false
    p.CastShadow = false
    p.CFrame = CFrame.new(0, 99999, 0)
    p.Parent = GlassFolder
    return p
end

-- 4 Silinder untuk pembiasan melengkung khusus di pinggiran
local EdgeTop    = makeGlassPart("EdgeTop", Enum.PartType.Cylinder)
local EdgeBottom = makeGlassPart("EdgeBottom", Enum.PartType.Cylinder)
local EdgeLeft   = makeGlassPart("EdgeLeft", Enum.PartType.Cylinder)
local EdgeRight  = makeGlassPart("EdgeRight", Enum.PartType.Cylinder)

-- 1 Part Cembung (SpecialMesh Sphere) untuk efek lensa penuh
local ConvexPart = makeGlassPart("ConvexLens", Enum.PartType.Block)
local ConvexMesh = Instance.new("SpecialMesh")
ConvexMesh.MeshType = Enum.MeshType.Sphere
ConvexMesh.Parent = ConvexPart

local DoF = Instance.new("DepthOfFieldEffect")
DoF.Name = "LiquidGlassDoF"
DoF.FarIntensity = 0
DoF.FocusDistance = 51.6
DoF.InFocusRadius = 50
DoF.NearIntensity = 1
DoF.Enabled = BlurDoFEnabled
DoF.Parent = Lighting

-- 3. ScreenGui Utama
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = GUI_NAME
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = GuiParent

-- 4. Main Window (Dynamic Rim Shimmer khusus di pembatas terluar)
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainGlass"
MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
MainFrame.Size = UDim2.new(0, 440, 0, 290)
MainFrame.BackgroundColor3 = Color3.fromRGB(14, 18, 28)
MainFrame.BackgroundTransparency = GlassTransparency
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 22)
MainCorner.Parent = MainFrame

local OuterStroke = Instance.new("UIStroke")
OuterStroke.Thickness = 1.6
OuterStroke.Color = Color3.fromRGB(255, 255, 255)
OuterStroke.Transparency = 0.10
OuterStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
OuterStroke.Parent = MainFrame

local OuterRimGrad = Instance.new("UIGradient")
OuterRimGrad.Rotation = 45
OuterRimGrad.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0.00, 0.05),
    NumberSequenceKeypoint.new(0.30, 0.78),
    NumberSequenceKeypoint.new(0.50, 0.92),
    NumberSequenceKeypoint.new(0.70, 0.78),
    NumberSequenceKeypoint.new(1.00, 0.12),
})
OuterRimGrad.Parent = OuterStroke

-- Header (Area Drag)
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 46)
Header.BackgroundTransparency = 1
Header.Parent = MainFrame

local Title = Instance.new("TextLabel")
Title.Position = UDim2.new(0, 18, 0, 8)
Title.Size = UDim2.new(0, 250, 0, 18)
Title.BackgroundTransparency = 1
Title.Font = Enum.Font.GothamBold
Title.Text = "FISCH  •  LIQUID LENSING v3"
Title.TextColor3 = Color3.fromRGB(245, 248, 255)
Title.TextSize = 13
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

local SubTitle = Instance.new("TextLabel")
SubTitle.Position = UDim2.new(0, 18, 0, 25)
SubTitle.Size = UDim2.new(0, 260, 0, 14)
SubTitle.BackgroundTransparency = 1
SubTitle.Font = Enum.Font.Gotham
SubTitle.Text = "Geser UI atau kamera untuk melihat refraksi"
SubTitle.TextColor3 = Color3.fromRGB(165, 180, 205)
SubTitle.TextSize = 10
SubTitle.TextXAlignment = Enum.TextXAlignment.Left
SubTitle.Parent = Header

local function makeCircleBtn(symbol, offsetRight)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 26, 0, 26)
    btn.AnchorPoint = Vector2.new(1, 0.5)
    btn.Position = UDim2.new(1, -offsetRight, 0.5, 0)
    btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    btn.BackgroundTransparency = 0.88
    btn.Font = Enum.Font.GothamBold
    btn.Text = symbol
    btn.TextColor3 = Color3.fromRGB(235, 242, 255)
    btn.TextSize = 12
    btn.AutoButtonColor = false
    btn.Parent = Header
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(1, 0)
    c.Parent = btn
    return btn
end

local CloseBtn = makeCircleBtn("X", 14)
local MinBtn   = makeCircleBtn("-", 46)

-- Floating Pill
local RestorePill = Instance.new("TextButton")
RestorePill.AnchorPoint = Vector2.new(0.5, 0)
RestorePill.Position = UDim2.new(0.5, 0, 0, 16)
RestorePill.Size = UDim2.new(0, 130, 0, 36)
RestorePill.BackgroundColor3 = Color3.fromRGB(16, 20, 30)
RestorePill.BackgroundTransparency = 0.30
RestorePill.Font = Enum.Font.GothamBold
RestorePill.Text = "Liquid v3"
RestorePill.TextColor3 = Color3.fromRGB(240, 246, 255)
RestorePill.TextSize = 12
RestorePill.AutoButtonColor = false
RestorePill.Visible = false
RestorePill.Parent = ScreenGui
local pc = Instance.new("UICorner") pc.CornerRadius = UDim.new(1, 0) pc.Parent = RestorePill

local isMinimized = false
local function setMinimized(state)
    isMinimized = state
    MainFrame.Visible = not state
    RestorePill.Visible = state
end
MinBtn.MouseButton1Click:Connect(function() setMinimized(true) end)
RestorePill.MouseButton1Click:Connect(function() setMinimized(false) end)

-- Fluid Drag
local function enableDrag(handle, target)
    local dragging, dragStart, startPos = false, nil, nil
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging, dragStart, startPos = true, input.Position, target.Position
        end
    end)
    table.insert(Connections, UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            tween(target, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
            })
        end
    end))
    table.insert(Connections, UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))
end
enableDrag(Header, MainFrame)
enableDrag(RestorePill, RestorePill)

-- Kontainer Glass Lab
local Page = Instance.new("ScrollingFrame")
Page.Position = UDim2.new(0, 14, 0, 50)
Page.Size = UDim2.new(1, -28, 1, -62)
Page.BackgroundTransparency = 1
Page.BorderSizePixel = 0
Page.ScrollBarThickness = 2
Page.CanvasSize = UDim2.new(0, 0, 0, 0)
Page.AutomaticCanvasSize = Enum.AutomaticSize.Y
Page.Parent = MainFrame

local Layout = Instance.new("UIListLayout")
Layout.Padding = UDim.new(0, 8)
Layout.Parent = Page

local function createCard(height)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, 0, 0, height or 44)
    card.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    card.BackgroundTransparency = 0.92
    card.Parent = Page
    local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, 12) c.Parent = card
    local s = Instance.new("UIStroke")
    s.Color = Color3.fromRGB(255, 255, 255)
    s.Transparency = 0.88
    s.Thickness = 1
    s.Parent = card
    return card
end

local function addToggle(title, desc, defaultState, callback)
    local state = defaultState
    local card = createCard(44)

    local lbl = Instance.new("TextLabel")
    lbl.Position = UDim2.new(0, 12, 0, 6)
    lbl.Size = UDim2.new(1, -76, 0, 16)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.GothamSemibold
    lbl.Text = title
    lbl.TextColor3 = Color3.fromRGB(240, 245, 255)
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = card

    local sub = Instance.new("TextLabel")
    sub.Position = UDim2.new(0, 12, 0, 22)
    sub.Size = UDim2.new(1, -76, 0, 14)
    sub.BackgroundTransparency = 1
    sub.Font = Enum.Font.Gotham
    sub.Text = desc
    sub.TextColor3 = Color3.fromRGB(160, 175, 200)
    sub.TextSize = 10
    sub.TextXAlignment = Enum.TextXAlignment.Left
    sub.Parent = card

    local track = Instance.new("TextButton")
    track.AnchorPoint = Vector2.new(1, 0.5)
    track.Position = UDim2.new(1, -12, 0.5, 0)
    track.Size = UDim2.new(0, 42, 0, 22)
    track.BackgroundColor3 = state and Color3.fromRGB(34, 197, 94) or Color3.fromRGB(255, 255, 255)
    track.BackgroundTransparency = state and 0.25 or 0.85
    track.Text = ""
    track.AutoButtonColor = false
    track.Parent = card
    local tc = Instance.new("UICorner") tc.CornerRadius = UDim.new(1, 0) tc.Parent = track

    local knob = Instance.new("Frame")
    knob.AnchorPoint = Vector2.new(0, 0.5)
    knob.Position = state and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
    knob.Size = UDim2.new(0, 16, 0, 16)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.Parent = track
    local kc = Instance.new("UICorner") kc.CornerRadius = UDim.new(1, 0) kc.Parent = knob

    track.MouseButton1Click:Connect(function()
        state = not state
        tween(track, TWEEN_FAST, {
            BackgroundColor3 = state and Color3.fromRGB(34, 197, 94) or Color3.fromRGB(255, 255, 255),
            BackgroundTransparency = state and 0.25 or 0.85
        })
        tween(knob, TWEEN_SPRING, {
            Position = state and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
        })
        if callback then callback(state) end
    end)
end

local function addSlider(title, minVal, maxVal, defaultVal, callback)
    local card = createCard(50)
    local lbl = Instance.new("TextLabel")
    lbl.Position = UDim2.new(0, 12, 0, 6)
    lbl.Size = UDim2.new(0.7, 0, 0, 16)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.GothamSemibold
    lbl.Text = title
    lbl.TextColor3 = Color3.fromRGB(240, 245, 255)
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = card

    local valLbl = Instance.new("TextLabel")
    valLbl.Position = UDim2.new(1, -68, 0, 6)
    valLbl.Size = UDim2.new(0, 56, 0, 16)
    valLbl.BackgroundTransparency = 1
    valLbl.Font = Enum.Font.GothamBold
    valLbl.Text = string.format("%.2f", defaultVal)
    valLbl.TextColor3 = Color3.fromRGB(52, 211, 153)
    valLbl.TextSize = 11
    valLbl.TextXAlignment = Enum.TextXAlignment.Right
    valLbl.Parent = card

    local bar = Instance.new("Frame")
    bar.Position = UDim2.new(0, 12, 0, 30)
    bar.Size = UDim2.new(1, -24, 0, 8)
    bar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    bar.BackgroundTransparency = 0.85
    bar.Parent = card
    local bc = Instance.new("UICorner") bc.CornerRadius = UDim.new(1, 0) bc.Parent = bar

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((defaultVal - minVal) / (maxVal - minVal), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(34, 197, 94)
    fill.BackgroundTransparency = 0.15
    fill.Parent = bar
    local fc = Instance.new("UICorner") fc.CornerRadius = UDim.new(1, 0) fc.Parent = fill

    local sliding = false
    local function update(inputPos)
        local rel = math.clamp((inputPos.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        local val = minVal + (maxVal - minVal) * rel
        fill.Size = UDim2.new(rel, 0, 1, 0)
        valLbl.Text = string.format("%.2f", val)
        if callback then callback(val) end
    end
    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            sliding = true update(input.Position)
        end
    end)
    table.insert(Connections, UserInputService.InputChanged:Connect(function(input)
        if sliding and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
            update(input.Position)
        end
    end))
    table.insert(Connections, UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            sliding = false
        end
    end))
end

-- Kontrol Eksperimen Lensing
addToggle("Border Silinder (Edge Lensing)", "4 silinder kaca melengkung di pinggiran UI", EdgeCylinderEnabled, function(v)
    EdgeCylinderEnabled = v
end)
addToggle("Lensa Cembung (Full Convex)", "SpecialMesh bulat pipih di seluruh panel", ConvexLensEnabled, function(v)
    ConvexLensEnabled = v
end)
addToggle("3D DoF Blur", "Aktifkan untuk menambah efek buram (blur)", BlurDoFEnabled, function(v)
    BlurDoFEnabled = v
    DoF.Enabled = v
end)
addSlider("Ketebalan Lensa (Efek Melengkung)", 0.03, 0.25, LensThickness, function(v)
    LensThickness = v
end)
addSlider("Glass Transparency (Bening ↔ Pekat)", 0.10, 0.85, GlassTransparency, function(v)
    GlassTransparency = v
    MainFrame.BackgroundTransparency = v
end)

-- 5. Sinkronisasi Posisi 3D Glass Setiap Frame
local function projectToPlane(cam, x, y, depth)
    local ray = cam:ScreenPointToRay(x, y)
    local denom = ray.Direction:Dot(cam.CFrame.LookVector)
    if math.abs(denom) < 1e-4 then return ray.Origin + ray.Direction * depth end
    return ray.Origin + ray.Direction * (depth / denom)
end

local angle = 45
local HIDDEN_CF = CFrame.new(0, 99999, 0)

table.insert(Connections, RunService.RenderStepped:Connect(function(dt)
    if ShimmerEnabled then
        angle = (angle + dt * 28) % 360
        OuterRimGrad.Rotation = angle
    end

    local cam = workspace.CurrentCamera
    local visible = MainFrame.Visible and not isMinimized and cam ~= nil
    DoF.Enabled = visible and BlurDoFEnabled

    if not visible then
        EdgeTop.CFrame = HIDDEN_CF
        EdgeBottom.CFrame = HIDDEN_CF
        EdgeLeft.CFrame = HIDDEN_CF
        EdgeRight.CFrame = HIDDEN_CF
        ConvexPart.CFrame = HIDDEN_CF
        return
    end

    local pos = MainFrame.AbsolutePosition
    local sz = MainFrame.AbsoluteSize
    local depth = 1.0

    local pTL = projectToPlane(cam, pos.X, pos.Y, depth)
    local pTR = projectToPlane(cam, pos.X + sz.X, pos.Y, depth)
    local pBL = projectToPlane(cam, pos.X, pos.Y + sz.Y, depth)
    local pBR = projectToPlane(cam, pos.X + sz.X, pos.Y + sz.Y, depth)

    local width  = (pTR - pTL).Magnitude
    local height = (pBL - pTL).Magnitude
    local center = (pTR + pBL) * 0.5
    local rot = cam.CFrame.Rotation

    -- Mode 1: 4 Border Silinder (Sumbu X = panjang silinder)
    if EdgeCylinderEnabled then
        local d = LensThickness
        EdgeTop.Size = Vector3.new(width, d, d)
        EdgeTop.CFrame = CFrame.new((pTL + pTR) * 0.5) * rot

        EdgeBottom.Size = Vector3.new(width, d, d)
        EdgeBottom.CFrame = CFrame.new((pBL + pBR) * 0.5) * rot

        EdgeLeft.Size = Vector3.new(height, d, d)
        EdgeLeft.CFrame = CFrame.new((pTL + pBL) * 0.5) * rot * CFrame.Angles(0, 0, math.pi / 2)

        EdgeRight.Size = Vector3.new(height, d, d)
        EdgeRight.CFrame = CFrame.new((pTR + pBR) * 0.5) * rot * CFrame.Angles(0, 0, math.pi / 2)
    else
        EdgeTop.CFrame = HIDDEN_CF
        EdgeBottom.CFrame = HIDDEN_CF
        EdgeLeft.CFrame = HIDDEN_CF
        EdgeRight.CFrame = HIDDEN_CF
    end

    -- Mode 2: Lensa Cembung Penuh (SpecialMesh Sphere)
    if ConvexLensEnabled then
        ConvexPart.Size = Vector3.new(width * 0.98, height * 0.98, LensThickness * 2.5)
        ConvexPart.CFrame = CFrame.new(center) * rot
    else
        ConvexPart.CFrame = HIDDEN_CF
    end
end))

-- 6. Close & Cleanup
CloseBtn.MouseButton1Click:Connect(function()
    for _, conn in ipairs(Connections) do
        if conn.Connected then conn:Disconnect() end
    end
    GlassFolder:Destroy()
    DoF:Destroy()
    ScreenGui:Destroy()
end)
