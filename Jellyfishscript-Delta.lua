--[[
    Liquid Glass Mini Page — Standalone Preview (2:1 Landscape)
    Kompatibel: Delta Executor (Mobile/Touch & PC)
    Setting: 3D Blur Lokal Aktif (Grafik 8+), Global Blur OFF,
             Opacity 0.30, Dynamic Rim Shimmer khusus border terluar.
]]

local Players          = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService       = game:GetService("RunService")
local Lighting         = game:GetService("Lighting")

local LP = Players.LocalPlayer
local GUI_NAME  = "LiquidGlassMiniPreview"
local PART_NAME = "LiquidGlassMiniPart"
local DOF_NAME  = "LiquidGlassMiniDoF"

-- Isi Asset ID logo kamu di sini (kosongkan "" untuk tampilkan teks "LOGO")
local MINI_LOGO_ID = ""

-- 1. Safe GUI Parent (Kompatibel Delta)
local function getGuiParent()
    local ok, hui = pcall(function() return gethui and gethui() end)
    if ok and hui then return hui end
    local okC, cg = pcall(function() return game:GetService("CoreGui") end)
    if okC and cg then return cg end
    return LP:WaitForChild("PlayerGui")
end

local GuiParent = getGuiParent()

-- Bersihkan instance preview lama jika di-execute ulang
if GuiParent:FindFirstChild(GUI_NAME) then
    GuiParent[GUI_NAME]:Destroy()
end
if workspace.CurrentCamera and workspace.CurrentCamera:FindFirstChild(PART_NAME) then
    workspace.CurrentCamera[PART_NAME]:Destroy()
end
if Lighting:FindFirstChild(DOF_NAME) then
    Lighting[DOF_NAME]:Destroy()
end

-- 2. Setup 3D Glass Blur Lokal (Global Blur tidak digunakan)
local glassPart = Instance.new("Part")
glassPart.Name         = PART_NAME
glassPart.Material     = Enum.Material.Glass
glassPart.Color        = Color3.new(1, 1, 1)
glassPart.Transparency = 0.985
glassPart.Anchored     = true
glassPart.CanCollide   = false
glassPart.CanQuery     = false
glassPart.CanTouch     = false
glassPart.CastShadow   = false
glassPart.Size         = Vector3.new(1, 1, 0.05)
glassPart.CFrame       = CFrame.new(0, 99999, 0)
glassPart.Parent       = workspace.CurrentCamera

local glassDof = Instance.new("DepthOfFieldEffect")
glassDof.Name          = DOF_NAME
glassDof.FarIntensity  = 0
glassDof.FocusDistance = 51.6
glassDof.InFocusRadius = 50
glassDof.NearIntensity = 1
glassDof.Enabled       = true
glassDof.Parent        = Lighting

-- 3. ScreenGui & Mini Page (Rasio 2:1 Landscape)
local screen = Instance.new("ScreenGui")
screen.Name           = GUI_NAME
screen.ResetOnSpawn   = false
screen.IgnoreGuiInset = true
screen.DisplayOrder   = 100
screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screen.Parent         = GuiParent

local mini = Instance.new("TextButton")
mini.Name                   = "Mini"
mini.Size                   = UDim2.fromOffset(180, 90) -- Rasio 2:1 landscape
mini.AnchorPoint            = Vector2.new(0.5, 0.5)
mini.Position               = UDim2.new(0.5, 0, 0.5, 0)
mini.BackgroundColor3       = Color3.fromHex("#141518")
mini.BackgroundTransparency = 0.30
mini.BorderSizePixel        = 0
mini.Text                   = ""
mini.AutoButtonColor        = false
mini.ClipsDescendants       = true
mini.ZIndex                 = 5
mini.Parent                 = screen

local miniCorner = Instance.new("UICorner")
miniCorner.CornerRadius = UDim.new(0, 18)
miniCorner.Parent       = mini

local bgGrad = Instance.new("UIGradient")
bgGrad.Rotation = 115
bgGrad.Color    = ColorSequence.new(Color3.fromHex("#101114"), Color3.fromHex("#1B2028"))
bgGrad.Parent   = mini

-- Border Terluar: Dynamic Rim Shimmer
local outerStroke = Instance.new("UIStroke")
outerStroke.Color           = Color3.fromRGB(255, 255, 255)
outerStroke.Thickness       = 1.6
outerStroke.Transparency    = 0.10
outerStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
outerStroke.Parent          = mini

local rimGrad = Instance.new("UIGradient")
rimGrad.Rotation = 45
rimGrad.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0.00, 0.05),
    NumberSequenceKeypoint.new(0.30, 0.78),
    NumberSequenceKeypoint.new(0.50, 0.92),
    NumberSequenceKeypoint.new(0.70, 0.78),
    NumberSequenceKeypoint.new(1.00, 0.12),
})
rimGrad.Parent = outerStroke

-- 4. Sisi Kiri: Kotak Logo (Border Statis Biasa)
local logoBox = Instance.new("Frame")
logoBox.Name                   = "LogoBox"
logoBox.Size                   = UDim2.fromOffset(60, 60)
logoBox.AnchorPoint            = Vector2.new(0, 0.5)
logoBox.Position               = UDim2.new(0, 14, 0.5, 0)
logoBox.BackgroundColor3       = Color3.fromHex("#101114")
logoBox.BackgroundTransparency = 0.25
logoBox.BorderSizePixel        = 0
logoBox.ZIndex                 = 6
logoBox.Parent                 = mini

local logoCorner = Instance.new("UICorner")
logoCorner.CornerRadius = UDim.new(0, 12)
logoCorner.Parent       = logoBox

local logoStroke = Instance.new("UIStroke")
logoStroke.Color           = Color3.fromRGB(255, 255, 255)
logoStroke.Thickness       = 1.2
logoStroke.Transparency    = 0.65
logoStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
logoStroke.Parent          = logoBox

if MINI_LOGO_ID ~= "" then
    local logoImg = Instance.new("ImageLabel")
    logoImg.Size                   = UDim2.fromScale(0.78, 0.78)
    logoImg.AnchorPoint            = Vector2.new(0.5, 0.5)
    logoImg.Position               = UDim2.fromScale(0.5, 0.5)
    logoImg.BackgroundTransparency = 1
    logoImg.ScaleType              = Enum.ScaleType.Fit
    logoImg.Image                  = MINI_LOGO_ID
    logoImg.ZIndex                 = 7
    logoImg.Parent                 = logoBox
else
    local logoTxt = Instance.new("TextLabel")
    logoTxt.Size                   = UDim2.fromScale(1, 1)
    logoTxt.BackgroundTransparency = 1
    logoTxt.Font                   = Enum.Font.BuilderSansExtraBold
    logoTxt.Text                   = "LOGO"
    logoTxt.TextColor3             = Color3.fromHex("#D4D7DF")
    logoTxt.TextSize               = 15
    logoTxt.ZIndex                 = 7
    logoTxt.Parent                 = logoBox
end

-- 5. Sisi Kanan: Telemetri Live (Dot + FPS, Garis Pemisah, Sesi Waktu)
local info = Instance.new("Frame")
info.Name                   = "Info"
info.Position               = UDim2.new(0, 86, 0, 14)
info.Size                   = UDim2.new(1, -98, 1, -28)
info.BackgroundTransparency = 1
info.ZIndex                 = 6
info.Parent                 = mini

local fpsRow = Instance.new("Frame")
fpsRow.Size                   = UDim2.new(1, 0, 0.45, 0)
fpsRow.BackgroundTransparency = 1
fpsRow.ZIndex                 = 6
fpsRow.Parent                 = info

local fpsList = Instance.new("UIListLayout")
fpsList.FillDirection       = Enum.FillDirection.Horizontal
fpsList.VerticalAlignment   = Enum.VerticalAlignment.Center
fpsList.HorizontalAlignment = Enum.HorizontalAlignment.Left
fpsList.Padding             = UDim.new(0, 7)
fpsList.SortOrder           = Enum.SortOrder.LayoutOrder
fpsList.Parent              = fpsRow

local dot = Instance.new("Frame")
dot.Size             = UDim2.fromOffset(8, 8)
dot.BackgroundColor3 = Color3.fromHex("#22C55E")
dot.BorderSizePixel  = 0
dot.LayoutOrder      = 1
dot.ZIndex           = 7
dot.Parent           = fpsRow

local dotCorner = Instance.new("UICorner")
dotCorner.CornerRadius = UDim.new(1, 0)
dotCorner.Parent       = dot

local fpsLbl = Instance.new("TextLabel")
fpsLbl.Size                   = UDim2.new(1, -15, 1, 0)
fpsLbl.BackgroundTransparency = 1
fpsLbl.Font                   = Enum.Font.BuilderSansExtraBold
fpsLbl.Text                   = "60 FPS"
fpsLbl.TextColor3             = Color3.fromHex("#F2F3F5")
fpsLbl.TextSize               = 16
fpsLbl.TextXAlignment         = Enum.TextXAlignment.Left
fpsLbl.LayoutOrder            = 2
fpsLbl.ZIndex                 = 7
fpsLbl.Parent                 = fpsRow

local divider = Instance.new("Frame")
divider.Position               = UDim2.new(0, 0, 0.5, 0)
divider.Size                   = UDim2.new(1, 0, 0, 1)
divider.BackgroundColor3       = Color3.fromRGB(255, 255, 255)
divider.BackgroundTransparency = 0.88
divider.BorderSizePixel        = 0
divider.ZIndex                 = 6
divider.Parent                 = info

local timeLbl = Instance.new("TextLabel")
timeLbl.Position               = UDim2.new(0, 0, 0.55, 0)
timeLbl.Size                   = UDim2.new(1, 0, 0.45, 0)
timeLbl.BackgroundTransparency = 1
timeLbl.Font                   = Enum.Font.BuilderSansMedium
timeLbl.Text                   = "00:00:00"
timeLbl.TextColor3             = Color3.fromHex("#A1A4AD")
timeLbl.TextSize               = 15
timeLbl.TextXAlignment         = Enum.TextXAlignment.Left
timeLbl.ZIndex                 = 7
timeLbl.Parent                 = info

-- 6. Drag Halus (Touch & Mouse, otomatis tertahan di dalam layar)
local MINI_PAD = 16
local dragging, startPos, startCenter = false, nil, nil

mini.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging    = true
        startPos    = input.Position
        local ap, sz = mini.AbsolutePosition, mini.AbsoluteSize
        startCenter = Vector2.new(ap.X + sz.X / 2, ap.Y + sz.Y / 2)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if not dragging then return end
    if input.UserInputType ~= Enum.UserInputType.MouseMovement
        and input.UserInputType ~= Enum.UserInputType.Touch then return end
    local d  = input.Position - startPos
    local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
    local hw, hh = mini.AbsoluteSize.X / 2, mini.AbsoluteSize.Y / 2
    mini.Position = UDim2.fromOffset(
        math.clamp(startCenter.X + d.X, hw + MINI_PAD, math.max(hw + MINI_PAD, vp.X - hw - MINI_PAD)),
        math.clamp(startCenter.Y + d.Y, hh + MINI_PAD, math.max(hh + MINI_PAD, vp.Y - hh - MINI_PAD))
    )
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- 7. Loop Real-Time: Rim Shimmer, 3D Glass Blur Lokal, FPS, & Timer
local function project(cam, x, y, depth)
    local ray   = cam:ScreenPointToRay(x, y)
    local look  = cam.CFrame.LookVector
    local plane = ray.Origin + look * depth
    local denom = ray.Direction:Dot(look)
    if math.abs(denom) < 1e-4 then return plane end
    return ray.Origin + ray.Direction * ((plane - ray.Origin):Dot(look) / denom)
end

local startedAt = os.clock()
local rimAngle  = 45
local fpsAcc, fpsFrames = 0, 0

RunService.RenderStepped:Connect(function(dt)
    -- Rotasi Dynamic Rim Shimmer
    rimAngle = (rimAngle + dt * 28) % 360
    rimGrad.Rotation = rimAngle

    -- Update FPS & Timer setiap 0.5 detik
    fpsAcc    += dt
    fpsFrames += 1
    if fpsAcc >= 0.5 then
        local fps = math.floor((fpsFrames / fpsAcc) + 0.5)
        fpsLbl.Text = string.format("%d FPS", fps)
        local s = math.floor(os.clock() - startedAt)
        timeLbl.Text = string.format("%02d:%02d:%02d", math.floor(s / 3600), math.floor((s % 3600) / 60), s % 60)
        fpsAcc, fpsFrames = 0, 0
    end

    -- Sinkronisasi 3D Glass Blur Lokal di belakang mini page
    local cam = workspace.CurrentCamera
    if not (glassPart and cam) then return end
    local on = mini.Visible and mini.AbsoluteSize.X > 1
    glassDof.Enabled = on
    if on then
        local pos, sz = mini.AbsolutePosition, mini.AbsoluteSize
        local tl = project(cam, pos.X, pos.Y, 1)
        local tr = project(cam, pos.X + sz.X, pos.Y, 1)
        local bl = project(cam, pos.X, pos.Y + sz.Y, 1)
        local center = (tr + bl) * 0.5
        glassPart.Size   = Vector3.new((tr - tl).Magnitude * 0.96, (bl - tl).Magnitude * 0.96, 0.05)
        glassPart.CFrame = CFrame.new(center) * cam.CFrame.Rotation
    else
        glassPart.CFrame = CFrame.new(0, 99999, 0)
    end
end)
