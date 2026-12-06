--[[
    KINETIC ORBITAL CORE UI (Dummy Preview)
    Konsep: Multi-Ring Astrolabe + Orbiting Satellites + Live Energy Tethers
    Kompatibel: Delta Executor (Touch & Mouse)
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local LP = Players.LocalPlayer
local GUI_NAME = "KineticOrbitalUI"

local function getGuiParent()
    local ok, hui = pcall(function() return gethui and gethui() end)
    if ok and hui then return hui end
    local okC, cg = pcall(function() return game:GetService("CoreGui") end)
    if okC and cg then return cg end
    return LP:WaitForChild("PlayerGui")
end

local GuiParent = getGuiParent()
if GuiParent:FindFirstChild(GUI_NAME) then GuiParent[GUI_NAME]:Destroy() end

-- Palet Cyber-Astral (Gelap + Neon Ungu & Oranye)
local C_VOID   = Color3.fromRGB(10, 9, 16)
local C_PURPLE = Color3.fromRGB(175, 85, 255)
local C_ORANGE = Color3.fromRGB(255, 130, 55)
local C_DIM    = Color3.fromRGB(90, 82, 115)
local C_TEXT   = Color3.fromRGB(245, 240, 255)

local T_SPRING = TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local T_FAST   = TweenInfo.new(0.20, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local Connections = {}
local isMinimized = false
local orbitScale = 1
local targetOrbitScale = 1

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = GUI_NAME
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = GuiParent

-- 1. Container Utama (Titik Pusat Gravitasi)
local Hub = Instance.new("Frame")
Hub.Name = "OrbitalHub"
Hub.AnchorPoint = Vector2.new(0.5, 0.5)
Hub.Position = UDim2.new(0.5, 0, 0.5, 0)
Hub.Size = UDim2.fromOffset(340, 340)
Hub.BackgroundTransparency = 1
Hub.Parent = ScreenGui

-- Helper: Efek Shockwave Lingkaran Saat Klik
local function spawnShockwave(parentFrame, color, maxSize)
    local wave = Instance.new("Frame")
    wave.AnchorPoint = Vector2.new(0.5, 0.5)
    wave.Position = UDim2.fromScale(0.5, 0.5)
    wave.Size = UDim2.fromOffset(16, 16)
    wave.BackgroundTransparency = 1
    wave.ZIndex = 20
    wave.Parent = parentFrame
    local c = Instance.new("UICorner") c.CornerRadius = UDim.new(1, 0) c.Parent = wave
    local s = Instance.new("UIStroke")
    s.Color = color s.Thickness = 2.5 s.Transparency = 0.1 s.Parent = wave

    local t = TweenService:Create(wave, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
        Size = UDim2.fromOffset(maxSize, maxSize)
    })
    TweenService:Create(s, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Transparency = 1, Thickness = 0.5
    }):Play()
    t:Play()
    t.Completed:Connect(function() wave:Destroy() end)
end

-- 2. Cincin Mekanik Berlapis (Counter-Rotating Rings)
local RingOuter = Instance.new("Frame")
RingOuter.AnchorPoint = Vector2.new(0.5, 0.5)
RingOuter.Position = UDim2.fromScale(0.5, 0.5)
RingOuter.Size = UDim2.fromOffset(275, 275)
RingOuter.BackgroundTransparency = 1
RingOuter.ZIndex = 2
RingOuter.Parent = Hub
local roC = Instance.new("UICorner") roC.CornerRadius = UDim.new(1, 0) roC.Parent = RingOuter
local roS = Instance.new("UIStroke") roS.Color = C_PURPLE roS.Thickness = 1.2 roS.Transparency = 0.55 roS.Parent = RingOuter
local roG = Instance.new("UIGradient")
roG.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0.1),
    NumberSequenceKeypoint.new(0.25, 0.9),
    NumberSequenceKeypoint.new(0.5, 0.2),
    NumberSequenceKeypoint.new(0.75, 0.95),
    NumberSequenceKeypoint.new(1, 0.1),
})
roG.Parent = roS

-- 36 Garis Derajat Prosedural (Astrolabe Ticks) pada Cincin Luar
for i = 0, 35 do
    local tickHolder = Instance.new("Frame")
    tickHolder.AnchorPoint = Vector2.new(0.5, 0.5)
    tickHolder.Position = UDim2.fromScale(0.5, 0.5)
    tickHolder.Size = UDim2.fromScale(1, 1)
    tickHolder.Rotation = i * 10
    tickHolder.BackgroundTransparency = 1
    tickHolder.Parent = RingOuter

    local isMajor = (i % 3 == 0)
    local tick = Instance.new("Frame")
    tick.AnchorPoint = Vector2.new(0.5, 0)
    tick.Position = UDim2.new(0.5, 0, 0, 2)
    tick.Size = UDim2.fromOffset(isMajor and 2 or 1, isMajor and 9 or 4)
    tick.BackgroundColor3 = isMajor and C_ORANGE or C_PURPLE
    tick.BackgroundTransparency = isMajor and 0.25 or 0.65
    tick.BorderSizePixel = 0
    tick.Parent = tickHolder
end

-- Cincin Tengah (Berputar Berlawanan Arah + Segmen Berlian)
local RingMid = Instance.new("Frame")
RingMid.AnchorPoint = Vector2.new(0.5, 0.5)
RingMid.Position = UDim2.fromScale(0.5, 0.5)
RingMid.Size = UDim2.fromOffset(170, 170)
RingMid.BackgroundTransparency = 1
RingMid.ZIndex = 3
RingMid.Parent = Hub
local rmC = Instance.new("UICorner") rmC.CornerRadius = UDim.new(1, 0) rmC.Parent = RingMid
local rmS = Instance.new("UIStroke") rmS.Color = C_ORANGE rmS.Thickness = 1.5 rmS.Transparency = 0.45 rmS.Parent = RingMid
local rmG = Instance.new("UIGradient")
rmG.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0.05),
    NumberSequenceKeypoint.new(0.45, 0.95),
    NumberSequenceKeypoint.new(0.55, 0.95),
    NumberSequenceKeypoint.new(1, 0.05),
})
rmG.Parent = rmS

-- 3. Layer Garis Laser Energi (Tethers)
local TetherLayer = Instance.new("Frame")
TetherLayer.Size = UDim2.fromScale(1, 1)
TetherLayer.BackgroundTransparency = 1
TetherLayer.ZIndex = 4
TetherLayer.Parent = Hub

-- 4. Reaktor Inti Tengah (Drag Handle + Minimize Trigger + Visualizer)
local Core = Instance.new("TextButton")
Core.Name = "ReactorCore"
Core.AnchorPoint = Vector2.new(0.5, 0.5)
Core.Position = UDim2.fromScale(0.5, 0.5)
Core.Size = UDim2.fromOffset(74, 74)
Core.BackgroundColor3 = C_VOID
Core.BackgroundTransparency = 0.15
Core.Text = ""
Core.AutoButtonColor = false
Core.ZIndex = 12
Core.Parent = Hub
local coreC = Instance.new("UICorner") coreC.CornerRadius = UDim.new(1, 0) coreC.Parent = Core
local coreS = Instance.new("UIStroke") coreS.Color = C_PURPLE coreS.Thickness = 2 coreS.Transparency = 0.15 coreS.Parent = Core

-- Inti Berlian Berputar di Dalam Core
local InnerDiamond = Instance.new("Frame")
InnerDiamond.AnchorPoint = Vector2.new(0.5, 0.5)
InnerDiamond.Position = UDim2.fromScale(0.5, 0.5)
InnerDiamond.Size = UDim2.fromOffset(36, 36)
InnerDiamond.Rotation = 45
InnerDiamond.BackgroundColor3 = C_PURPLE
InnerDiamond.BackgroundTransparency = 0.82
InnerDiamond.ZIndex = 13
InnerDiamond.Parent = Core
local idC = Instance.new("UICorner") idC.CornerRadius = UDim.new(0, 6) idC.Parent = InnerDiamond
local idS = Instance.new("UIStroke") idS.Color = C_ORANGE idS.Thickness = 1.4 idS.Transparency = 0.3 idS.Parent = InnerDiamond

-- Label Status Core
local CoreLabel = Instance.new("TextLabel")
CoreLabel.AnchorPoint = Vector2.new(0.5, 0.5)
CoreLabel.Position = UDim2.fromScale(0.5, 0.5)
CoreLabel.Size = UDim2.fromScale(1, 1)
CoreLabel.BackgroundTransparency = 1
CoreLabel.Font = Enum.Font.Code
CoreLabel.Text = "0/5"
CoreLabel.TextColor3 = C_TEXT
CoreLabel.TextSize = 13
CoreLabel.ZIndex = 14
CoreLabel.Parent = Core

-- 5. Satelit Fitur yang Mengorbit
local Features = {
    { name = "AUTO CAST",  angle = 0,   radius = 122, speed = 22,  active = false },
    { name = "AUTO SHAKE", angle = 72,  radius = 122, speed = 22,  active = false },
    { name = "AUTO REEL",  angle = 144, radius = 122, speed = 22,  active = false },
    { name = "WALK WATER", angle = 216, radius = 122, speed = 22,  active = false },
    { name = "AUTO SELL",  angle = 288, radius = 122, speed = 22,  active = false },
}

local Satellites = {}
local activeCount = 0

local function updateCoreEnergy()
    activeCount = 0
    for _, f in ipairs(Features) do if f.active then activeCount += 1 end end
    CoreLabel.Text = activeCount .. "/5"
    local isCharged = activeCount > 0
    TweenService:Create(coreS, T_FAST, { Color = isCharged and C_ORANGE or C_PURPLE }):Play()
    TweenService:Create(InnerDiamond, T_FAST, {
        BackgroundColor3 = isCharged and C_ORANGE or C_PURPLE,
        BackgroundTransparency = math.clamp(0.85 - (activeCount * 0.1), 0.3, 0.85)
    }):Play()
end

for _, feat in ipairs(Features) do
    -- Garis Laser Penghubung ke Core
    local tether = Instance.new("Frame")
    tether.AnchorPoint = Vector2.new(0.5, 0.5)
    tether.BackgroundColor3 = C_DIM
    tether.BackgroundTransparency = 0.72
    tether.BorderSizePixel = 0
    tether.ZIndex = 4
    tether.Parent = TetherLayer

    local tGrad = Instance.new("UIGradient")
    tGrad.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.85),
        NumberSequenceKeypoint.new(0.5, 0.1),
        NumberSequenceKeypoint.new(1, 0.85),
    })
    tGrad.Parent = tether

    -- Kapsul Satelit
    local sat = Instance.new("TextButton")
    sat.AnchorPoint = Vector2.new(0.5, 0.5)
    sat.Size = UDim2.fromOffset(88, 30)
    sat.BackgroundColor3 = C_VOID
    sat.BackgroundTransparency = 0.20
    sat.Text = ""
    sat.AutoButtonColor = false
    sat.ZIndex = 10
    sat.Parent = Hub
    local sc = Instance.new("UICorner") sc.CornerRadius = UDim.new(1, 0) sc.Parent = sat
    local ss = Instance.new("UIStroke") ss.Color = C_DIM ss.Thickness = 1.4 ss.Transparency = 0.35 ss.Parent = sat

    local dot = Instance.new("Frame")
    dot.AnchorPoint = Vector2.new(0, 0.5)
    dot.Position = UDim2.new(0, 9, 0.5, 0)
    dot.Size = UDim2.fromOffset(7, 7)
    dot.BackgroundColor3 = C_DIM
    dot.ZIndex = 11
    dot.Parent = sat
    local dc = Instance.new("UICorner") dc.CornerRadius = UDim.new(1, 0) dc.Parent = dot

    local lbl = Instance.new("TextLabel")
    lbl.Position = UDim2.new(0, 20, 0, 0)
    lbl.Size = UDim2.new(1, -24, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.Code
    lbl.Text = feat.name
    lbl.TextColor3 = C_DIM
    lbl.TextSize = 10
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.ZIndex = 11
    lbl.Parent = sat

    sat.MouseButton1Click:Connect(function()
        feat.active = not feat.active
        local col = feat.active and C_ORANGE or C_DIM
        spawnShockwave(sat, feat.active and C_ORANGE or C_PURPLE, 95)
        spawnShockwave(Core, feat.active and C_ORANGE or C_PURPLE, 110)

        TweenService:Create(ss, T_FAST, { Color = col, Transparency = feat.active and 0.05 or 0.35 }):Play()
        TweenService:Create(dot, T_FAST, { BackgroundColor3 = col }):Play()
        TweenService:Create(lbl, T_FAST, { TextColor3 = feat.active and C_TEXT or C_DIM }):Play()
        TweenService:Create(tether, T_FAST, {
            BackgroundColor3 = feat.active and C_ORANGE or C_DIM,
            BackgroundTransparency = feat.active and 0.25 or 0.72
        }):Play()
        updateCoreEnergy()
    end)

    table.insert(Satellites, {
        feat = feat,
        btn = sat,
        tether = tether,
        curAngle = feat.angle
    })
end

-- 6. Tombol Close Kecil di Atas Inti
local CloseBtn = Instance.new("TextButton")
CloseBtn.AnchorPoint = Vector2.new(0.5, 0.5)
CloseBtn.Position = UDim2.new(0.5, 0, 0, 12)
CloseBtn.Size = UDim2.fromOffset(22, 22)
CloseBtn.BackgroundColor3 = Color3.fromRGB(220, 55, 80)
CloseBtn.BackgroundTransparency = 0.65
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.Text = "×"
CloseBtn.TextColor3 = C_TEXT
CloseBtn.TextSize = 13
CloseBtn.ZIndex = 15
CloseBtn.Parent = Hub
local clc = Instance.new("UICorner") clc.CornerRadius = UDim.new(1, 0) clc.Parent = CloseBtn

-- 7. Minimize (Singularitas: Semua Satelit Tersedot ke Inti)
local function toggleMinimize()
    isMinimized = not isMinimized
    targetOrbitScale = isMinimized and 0 or 1
    spawnShockwave(Core, C_PURPLE, 130)

    TweenService:Create(RingOuter, T_SPRING, {
        Size = isMinimized and UDim2.fromOffset(0, 0) or UDim2.fromOffset(275, 275)
    }):Play()
    TweenService:Create(RingMid, T_SPRING, {
        Size = isMinimized and UDim2.fromOffset(0, 0) or UDim2.fromOffset(170, 170)
    }):Play()
    CloseBtn.Visible = not isMinimized
end

-- Drag Halus pada Core (Tap tanpa geser -> Minimize/Restore)
local dragging, dragStart, startPos, moved = false, nil, nil, 0
Core.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging, moved = true, 0
        dragStart = input.Position
        startPos = Hub.Position
    end
end)

table.insert(Connections, UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local d = input.Position - dragStart
        moved = math.abs(d.X) + math.abs(d.Y)
        Hub.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
end))

table.insert(Connections, UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        if dragging and moved < 6 then toggleMinimize() end
        dragging = false
    end
end))

-- 8. Loop Kinetik Real-Time (Rotasi Cincin, Orbit Elips, & Laser Tether)
local timeAcc = 0
table.insert(Connections, RunService.RenderStepped:Connect(function(dt)
    timeAcc += dt
    orbitScale += (targetOrbitScale - orbitScale) * math.min(dt * 10, 1)

    -- Kecepatan putaran naik jika makin banyak fitur aktif
    local boost = 1 + (activeCount * 0.35)
    RingOuter.Rotation = (RingOuter.Rotation + dt * 14 * boost) % 360
    RingMid.Rotation   = (RingMid.Rotation - dt * 28 * boost) % 360
    InnerDiamond.Rotation = (InnerDiamond.Rotation + dt * 55 * boost) % 360

    local cx, cy = Hub.AbsoluteSize.X / 2, Hub.AbsoluteSize.Y / 2

    for _, s in ipairs(Satellites) do
        -- Satelit yang aktif mengorbit sedikit lebih cepat
        local spd = s.feat.speed * (s.feat.active and 1.35 or 0.7)
        s.curAngle = (s.curAngle + dt * spd) % 360

        local rad = math.rad(s.curAngle)
        local r = s.feat.radius * orbitScale
        -- Sedikit perspektif elips (0.86) agar terasa 3D
        local ox = math.cos(rad) * r
        local oy = math.sin(rad) * (r * 0.86)

        s.btn.Position = UDim2.fromOffset(cx + ox, cy + oy)
        s.btn.Visible = orbitScale > 0.08

        -- Hitung ulang garis laser dari Core ke Satelit
        local dist = math.sqrt(ox * ox + oy * oy)
        s.tether.Visible = orbitScale > 0.08
        s.tether.Position = UDim2.fromOffset(cx + ox * 0.5, cy + oy * 0.5)
        s.tether.Size = UDim2.fromOffset(dist, s.feat.active and 2.5 or 1.2)
        s.tether.Rotation = math.deg(math.atan2(oy, ox))
    end
end))

CloseBtn.MouseButton1Click:Connect(function()
    for _, c in ipairs(Connections) do if c.Connected then c:Disconnect() end end
    ScreenGui:Destroy()
end)
