--[[
    Liquid Glass UI Preview v2 (Dengan 3D Glass Blur)
    Kompatibel: Delta Executor (Mobile/Touch & Mouse)
    Catatan: 3D Blur Lokal butuh Graphics Quality >= 8.
             Jika grafik rendah, aktifkan "Fallback Blur" di tab Glass Lab.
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

-- Bersihkan instance & efek lama jika di-execute ulang
if GuiParent:FindFirstChild(GUI_NAME) then
    GuiParent[GUI_NAME]:Destroy()
end
if workspace.CurrentCamera:FindFirstChild("LiquidGlassBlurPart") then
    workspace.CurrentCamera.LiquidGlassBlurPart:Destroy()
end
if Lighting:FindFirstChild("LiquidGlassDoF") then
    Lighting.LiquidGlassDoF:Destroy()
end
if Lighting:FindFirstChild("LiquidGlassFallbackBlur") then
    Lighting.LiquidGlassFallbackBlur:Destroy()
end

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
local Blur3DEnabled = true
local FallbackBlurEnabled = false
local GlassTransparency = 0.35

-- 2. Setup 3D Glass Blur (Localized Acrylic) & Fallback Blur
local GlassPart = Instance.new("Part")
GlassPart.Name = "LiquidGlassBlurPart"
GlassPart.Material = Enum.Material.Glass
GlassPart.Color = Color3.fromRGB(255, 255, 255)
GlassPart.Transparency = 0.985 -- Nilai krusial agar refraksi/blur aktif
GlassPart.Anchored = true
GlassPart.CanCollide = false
GlassPart.CanQuery = false
GlassPart.CanTouch = false
GlassPart.CastShadow = false
GlassPart.Size = Vector3.new(1, 1, 0.05)
GlassPart.Parent = workspace.CurrentCamera

local DoF = Instance.new("DepthOfFieldEffect")
DoF.Name = "LiquidGlassDoF"
DoF.FarIntensity = 0
DoF.FocusDistance = 51.6
DoF.InFocusRadius = 50
DoF.NearIntensity = 1 -- Memburamkan objek yang sangat dekat kamera (GlassPart)
DoF.Enabled = true
DoF.Parent = Lighting

local FallbackBlur = Instance.new("BlurEffect")
FallbackBlur.Name = "LiquidGlassFallbackBlur"
FallbackBlur.Size = 14
FallbackBlur.Enabled = false
FallbackBlur.Parent = Lighting

-- 3. ScreenGui Utama
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = GUI_NAME
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = GuiParent

-- Helper Rim Light
local RimGradients = {}
local function applyLiquidStroke(parent, thickness, baseTransparency)
    local stroke = Instance.new("UIStroke")
    stroke.Thickness = thickness or 1.4
    stroke.Color = Color3.fromRGB(255, 255, 255)
    stroke.Transparency = baseTransparency or 0.15
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Parent = parent

    local grad = Instance.new("UIGradient")
    grad.Rotation = 45
    grad.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0.00, 0.05),
        NumberSequenceKeypoint.new(0.30, 0.78),
        NumberSequenceKeypoint.new(0.50, 0.92),
        NumberSequenceKeypoint.new(0.70, 0.78),
        NumberSequenceKeypoint.new(1.00, 0.12),
    })
    grad.Parent = stroke
    table.insert(RimGradients, grad)
    return stroke, grad
end

local function applySquish(button)
    local scale = Instance.new("UIScale")
    scale.Scale = 1
    scale.Parent = button
    button.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            tween(scale, TWEEN_FAST, { Scale = 0.95 })
        end
    end)
    button.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            tween(scale, TWEEN_SPRING, { Scale = 1 })
        end
    end)
end

-- 4. Toast Notification
local ToastHolder = Instance.new("Frame")
ToastHolder.Size = UDim2.new(1, 0, 0, 60)
ToastHolder.Position = UDim2.new(0, 0, 0, 14)
ToastHolder.BackgroundTransparency = 1
ToastHolder.Parent = ScreenGui

local function showToast(text)
    for _, child in ipairs(ToastHolder:GetChildren()) do child:Destroy() end
    local pill = Instance.new("Frame")
    pill.AnchorPoint = Vector2.new(0.5, 0)
    pill.Position = UDim2.new(0.5, 0, 0, -40)
    pill.Size = UDim2.new(0, 0, 0, 34)
    pill.AutomaticSize = Enum.AutomaticSize.X
    pill.BackgroundColor3 = Color3.fromRGB(18, 22, 30)
    pill.BackgroundTransparency = 0.2
    pill.Parent = ToastHolder

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = pill

    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 16)
    pad.PaddingRight = UDim.new(0, 16)
    pad.Parent = pill
    applyLiquidStroke(pill, 1.2, 0.2)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0, 0, 1, 0)
    lbl.AutomaticSize = Enum.AutomaticSize.X
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.GothamMedium
    lbl.Text = text
    lbl.TextColor3 = Color3.fromRGB(240, 246, 255)
    lbl.TextSize = 12
    lbl.Parent = pill

    tween(pill, TWEEN_SPRING, { Position = UDim2.new(0.5, 0, 0, 4) })
    task.delay(2.2, function()
        if pill and pill.Parent then
            local t = tween(pill, TWEEN_FAST, { Position = UDim2.new(0.5, 0, 0, -45), BackgroundTransparency = 1 })
            tween(lbl, TWEEN_FAST, { TextTransparency = 1 })
            t.Completed:Connect(function() if pill then pill:Destroy() end end)
        end
    end)
end

-- 5. Main Window (Liquid Glass Panel)
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainGlass"
MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
MainFrame.Size = UDim2.new(0, 440, 0, 285)
MainFrame.BackgroundColor3 = Color3.fromRGB(14, 18, 28)
MainFrame.BackgroundTransparency = GlassTransparency
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 24)
MainCorner.Parent = MainFrame

local SurfaceGrad = Instance.new("UIGradient")
SurfaceGrad.Rotation = 135
SurfaceGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0.0, Color3.fromRGB(50, 65, 92)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(14, 18, 28)),
    ColorSequenceKeypoint.new(1.0, Color3.fromRGB(32, 42, 62)),
})
SurfaceGrad.Parent = MainFrame
applyLiquidStroke(MainFrame, 1.6, 0.1)

-- Header
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 48)
Header.BackgroundTransparency = 1
Header.Parent = MainFrame

local Title = Instance.new("TextLabel")
Title.Position = UDim2.new(0, 20, 0, 8)
Title.Size = UDim2.new(0, 220, 0, 18)
Title.BackgroundTransparency = 1
Title.Font = Enum.Font.GothamBold
Title.Text = "FISCH  •  LIQUID v2"
Title.TextColor3 = Color3.fromRGB(245, 248, 255)
Title.TextSize = 14
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

local SubTitle = Instance.new("TextLabel")
SubTitle.Position = UDim2.new(0, 20, 0, 26)
SubTitle.Size = UDim2.new(0, 250, 0, 14)
SubTitle.BackgroundTransparency = 1
SubTitle.Font = Enum.Font.Gotham
SubTitle.Text = "3D Acrylic Blur • Butuh Grafik 8+"
SubTitle.TextColor3 = Color3.fromRGB(165, 180, 205)
SubTitle.TextSize = 10
SubTitle.TextXAlignment = Enum.TextXAlignment.Left
SubTitle.Parent = Header

local function makeCircleBtn(symbol, offsetRight, hoverColor)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 28, 0, 28)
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
    applyLiquidStroke(btn, 1, 0.45)
    applySquish(btn)
    return btn
end

local CloseBtn = makeCircleBtn("X", 16, Color3.fromRGB(235, 85, 95))
local MinBtn   = makeCircleBtn("-", 52, Color3.fromRGB(120, 175, 255))

-- Floating Liquid Pill
local RestorePill = Instance.new("TextButton")
RestorePill.AnchorPoint = Vector2.new(0.5, 0)
RestorePill.Position = UDim2.new(0.5, 0, 0, 16)
RestorePill.Size = UDim2.new(0, 130, 0, 36)
RestorePill.BackgroundColor3 = Color3.fromRGB(16, 20, 30)
RestorePill.BackgroundTransparency = 0.25
RestorePill.Font = Enum.Font.GothamBold
RestorePill.Text = "Fisch Liquid"
RestorePill.TextColor3 = Color3.fromRGB(240, 246, 255)
RestorePill.TextSize = 12
RestorePill.AutoButtonColor = false
RestorePill.Visible = false
RestorePill.Parent = ScreenGui

local PillCorner = Instance.new("UICorner")
PillCorner.CornerRadius = UDim.new(1, 0)
PillCorner.Parent = RestorePill
applyLiquidStroke(RestorePill, 1.3, 0.15)
applySquish(RestorePill)

local isMinimized = false
local function setMinimized(state)
    isMinimized = state
    if state then
        FallbackBlur.Enabled = false
        local t = tween(MainFrame, TWEEN_LIQUID, { Size = UDim2.new(0, 130, 0, 36), BackgroundTransparency = 1 })
        t.Completed:Connect(function()
            if isMinimized then
                MainFrame.Visible = false
                RestorePill.Visible = true
            end
        end)
    else
        RestorePill.Visible = false
        MainFrame.Visible = true
        FallbackBlur.Enabled = FallbackBlurEnabled
        MainFrame.Size = UDim2.new(0, 180, 0, 90)
        tween(MainFrame, TWEEN_SPRING, { Size = UDim2.new(0, 440, 0, 285), BackgroundTransparency = GlassTransparency })
    end
end

MinBtn.MouseButton1Click:Connect(function() setMinimized(true) end)
RestorePill.MouseButton1Click:Connect(function() setMinimized(false) end)

-- Fluid Drag
local function enableLiquidDrag(dragHandle, targetFrame)
    local dragging, dragStart, startPos = false, nil, nil
    dragHandle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = targetFrame.Position
        end
    end)
    table.insert(Connections, UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            tween(targetFrame, TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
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

enableLiquidDrag(Header, MainFrame)
enableLiquidDrag(RestorePill, RestorePill)

-- Pages & Tab Dock
local PagesHolder = Instance.new("Frame")
PagesHolder.Position = UDim2.new(0, 16, 0, 52)
PagesHolder.Size = UDim2.new(1, -32, 1, -110)
PagesHolder.BackgroundTransparency = 1
PagesHolder.Parent = MainFrame

local TabDock = Instance.new("Frame")
TabDock.AnchorPoint = Vector2.new(0.5, 1)
TabDock.Position = UDim2.new(0.5, 0, 1, -12)
TabDock.Size = UDim2.new(0, 300, 0, 38)
TabDock.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
TabDock.BackgroundTransparency = 0.90
TabDock.Parent = MainFrame

local DockCorner = Instance.new("UICorner")
DockCorner.CornerRadius = UDim.new(1, 0)
DockCorner.Parent = TabDock
applyLiquidStroke(TabDock, 1.1, 0.35)

local TabIndicator = Instance.new("Frame")
TabIndicator.Size = UDim2.new(1/3, -6, 1, -6)
TabIndicator.Position = UDim2.new(0, 3, 0, 3)
TabIndicator.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
TabIndicator.BackgroundTransparency = 0.80
TabIndicator.Parent = TabDock

local IndCorner = Instance.new("UICorner")
IndCorner.CornerRadius = UDim.new(1, 0)
IndCorner.Parent = TabIndicator
applyLiquidStroke(TabIndicator, 1, 0.25)

local TabNames = { "Glass Lab", "Fishing", "Teleport" }
local Pages, TabButtons = {}, {}

for idx, name in ipairs(TabNames) do
    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 2
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.Visible = (idx == 1)
    page.Parent = PagesHolder

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 8)
    layout.Parent = page

    Pages[name] = page

    local tBtn = Instance.new("TextButton")
    tBtn.Size = UDim2.new(1/3, 0, 1, 0)
    tBtn.Position = UDim2.new((idx - 1)/3, 0, 0, 0)
    tBtn.BackgroundTransparency = 1
    tBtn.Font = Enum.Font.GothamSemibold
    tBtn.Text = name
    tBtn.TextSize = 12
    tBtn.TextColor3 = (idx == 1) and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(165, 180, 205)
    tBtn.ZIndex = 2
    tBtn.Parent = TabDock
    TabButtons[idx] = tBtn

    tBtn.MouseButton1Click:Connect(function()
        tween(TabIndicator, TWEEN_SPRING, { Position = UDim2.new((idx - 1)/3, 3, 0, 3) })
        for i, btn in ipairs(TabButtons) do
            tween(btn, TWEEN_FAST, { TextColor3 = (i == idx) and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(165, 180, 205) })
        end
        for pName, pFrame in pairs(Pages) do pFrame.Visible = (pName == name) end
    end)
end

-- Komponen UI
local function createGlassCard(parent, height)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, 0, 0, height or 44)
    card.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    card.BackgroundTransparency = 0.92
    card.Parent = parent
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 14)
    c.Parent = card
    applyLiquidStroke(card, 1, 0.55)
    return card
end

local function addToggle(page, title, desc, defaultState, callback)
    local state = defaultState or false
    local card = createGlassCard(page, 46)

    local lbl = Instance.new("TextLabel")
    lbl.Position = UDim2.new(0, 14, 0, 7)
    lbl.Size = UDim2.new(1, -80, 0, 16)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.GothamSemibold
    lbl.Text = title
    lbl.TextColor3 = Color3.fromRGB(240, 245, 255)
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = card

    local sub = Instance.new("TextLabel")
    sub.Position = UDim2.new(0, 14, 0, 24)
    sub.Size = UDim2.new(1, -80, 0, 14)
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
    track.Size = UDim2.new(0, 44, 0, 24)
    track.BackgroundColor3 = state and Color3.fromRGB(80, 185, 255) or Color3.fromRGB(255, 255, 255)
    track.BackgroundTransparency = state and 0.25 or 0.85
    track.Text = ""
    track.AutoButtonColor = false
    track.Parent = card

    local tc = Instance.new("UICorner")
    tc.CornerRadius = UDim.new(1, 0)
    tc.Parent = track
    applyLiquidStroke(track, 1, 0.45)

    local knob = Instance.new("Frame")
    knob.AnchorPoint = Vector2.new(0, 0.5)
    knob.Position = state and UDim2.new(1, -21, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
    knob.Size = UDim2.new(0, 18, 0, 18)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.Parent = track
    local kc = Instance.new("UICorner")
    kc.CornerRadius = UDim.new(1, 0)
    kc.Parent = knob

    track.MouseButton1Click:Connect(function()
        state = not state
        tween(track, TWEEN_FAST, {
            BackgroundColor3 = state and Color3.fromRGB(80, 185, 255) or Color3.fromRGB(255, 255, 255),
            BackgroundTransparency = state and 0.25 or 0.85
        })
        tween(knob, TWEEN_SPRING, {
            Position = state and UDim2.new(1, -21, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
        })
        if callback then callback(state) end
    end)
end

local function addSlider(page, title, minVal, maxVal, defaultVal, callback)
    local card = createGlassCard(page, 54)
    local lbl = Instance.new("TextLabel")
    lbl.Position = UDim2.new(0, 14, 0, 7)
    lbl.Size = UDim2.new(0.65, 0, 0, 16)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.GothamSemibold
    lbl.Text = title
    lbl.TextColor3 = Color3.fromRGB(240, 245, 255)
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = card

    local valLbl = Instance.new("TextLabel")
    valLbl.Position = UDim2.new(1, -74, 0, 7)
    valLbl.Size = UDim2.new(0, 60, 0, 16)
    valLbl.BackgroundTransparency = 1
    valLbl.Font = Enum.Font.GothamBold
    valLbl.Text = string.format("%.2f", defaultVal)
    valLbl.TextColor3 = Color3.fromRGB(130, 205, 255)
    valLbl.TextSize = 11
    valLbl.TextXAlignment = Enum.TextXAlignment.Right
    valLbl.Parent = card

    local bar = Instance.new("Frame")
    bar.Position = UDim2.new(0, 14, 0, 33)
    bar.Size = UDim2.new(1, -28, 0, 8)
    bar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    bar.BackgroundTransparency = 0.85
    bar.Parent = card
    local bc = Instance.new("UICorner")
    bc.CornerRadius = UDim.new(1, 0)
    bc.Parent = bar

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((defaultVal - minVal) / (maxVal - minVal), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(100, 195, 255)
    fill.BackgroundTransparency = 0.15
    fill.Parent = bar
    local fc = Instance.new("UICorner")
    fc.CornerRadius = UDim.new(1, 0)
    fc.Parent = fill

    local sliding = false
    local function update(inputPos)
        local rel = math.clamp((inputPos.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        local val = minVal + (maxVal - minVal) * rel
        tween(fill, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = UDim2.new(rel, 0, 1, 0) })
        valLbl.Text = string.format("%.2f", val)
        if callback then callback(val) end
    end

    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            sliding = true
            update(input.Position)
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

-- 6. Konten Tab (Glass Lab ditaruh pertama agar langsung bisa dites)
addToggle(Pages["Glass Lab"], "3D Glass Blur (Lokal)", "Buram khusus di balik UI (Wajib Grafik 8+)", true, function(v)
    Blur3DEnabled = v
    DoF.Enabled = v
    if not v then GlassPart.CFrame = CFrame.new(0, 99999, 0) end
end)
addToggle(Pages["Glass Lab"], "Fallback Blur (Global)", "Buramkan seluruh layar (Jalan di Grafik 1-7)", false, function(v)
    FallbackBlurEnabled = v
    FallbackBlur.Enabled = v and not isMinimized
end)
addSlider(Pages["Glass Lab"], "Glass Opacity (Clear ↔ Frosted)", 0.10, 0.75, GlassTransparency, function(val)
    GlassTransparency = val
    MainFrame.BackgroundTransparency = val
end)
addToggle(Pages["Glass Lab"], "Dynamic Rim Shimmer", "Pantulan cahaya bergerak di tepi kaca", true, function(v)
    ShimmerEnabled = v
end)

addToggle(Pages["Fishing"], "Auto Cast", "Dummy preview toggle", false, function(v) showToast("Auto Cast: " .. (v and "ON" or "OFF")) end)
addToggle(Pages["Fishing"], "Auto Shake", "Dummy preview toggle", false, function(v) showToast("Auto Shake: " .. (v and "ON" or "OFF")) end)
addToggle(Pages["Fishing"], "Auto Reel", "Dummy preview toggle", false, function(v) showToast("Auto Reel: " .. (v and "ON" or "OFF")) end)

addToggle(Pages["Teleport"], "Moosewood (Dummy)", "Preview lokasi", false, function() showToast("Preview: Moosewood") end)
addToggle(Pages["Teleport"], "Skycrest (Dummy)", "Preview lokasi", false, function() showToast("Preview: Skycrest") end)

-- 7. Sinkronisasi 3D Glass Part ke Belakang MainFrame Setiap Frame
local function projectToPlane(cam, ray, depth)
    local denom = ray.Direction:Dot(cam.CFrame.LookVector)
    if math.abs(denom) < 1e-4 then return ray.Origin + ray.Direction * depth end
    return ray.Origin + ray.Direction * (depth / denom)
end

local angle = 45
table.insert(Connections, RunService.RenderStepped:Connect(function(dt)
    -- Update Rim Shimmer
    if ShimmerEnabled then
        angle = (angle + dt * 28) % 360
        for _, grad in ipairs(RimGradients) do
            if grad and grad.Parent then grad.Rotation = angle end
        end
    end

    -- Update Posisi 3D Glass Blur di Belakang MainFrame
    local cam = workspace.CurrentCamera
    if Blur3DEnabled and MainFrame.Visible and not isMinimized and cam then
        local pos = MainFrame.AbsolutePosition
        local sz = MainFrame.AbsoluteSize
        local depth = 1.0 -- Jarak di depan kamera (aman dari clipping)

        local pTL = projectToPlane(cam, cam:ScreenPointToRay(pos.X, pos.Y), depth)
        local pTR = projectToPlane(cam, cam:ScreenPointToRay(pos.X + sz.X, pos.Y), depth)
        local pBL = projectToPlane(cam, cam:ScreenPointToRay(pos.X, pos.Y + sz.Y), depth)

        local center = (pTR + pBL) * 0.5
        local width  = (pTR - pTL).Magnitude
        local height = (pBL - pTL).Magnitude

        -- Sedikit diperkecil (0.96) agar tidak keluar dari sudut membulat (UICorner)
        GlassPart.Size = Vector3.new(width * 0.96, height * 0.96, 0.05)
        GlassPart.CFrame = CFrame.new(center) * cam.CFrame.Rotation
    else
        GlassPart.CFrame = CFrame.new(0, 99999, 0)
    end
end))

-- 8. Close & Cleanup
CloseBtn.MouseButton1Click:Connect(function()
    for _, conn in ipairs(Connections) do
        if conn.Connected then conn:Disconnect() end
    end
    GlassPart:Destroy()
    DoF:Destroy()
    FallbackBlur:Destroy()
    ScreenGui:Destroy()
end)

showToast("Liquid Glass v2 (3D Blur) Loaded")
