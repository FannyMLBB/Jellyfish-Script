--[[
    Deep-Sea Sonar UI (Dummy Preview)
    Konsep: Interactive Radar Menu (Non-Window)
    Kompatibel: Delta Executor (Touch & Mouse)
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local LP = Players.LocalPlayer
local GUI_NAME = "SonarDummyUI"

-- 1. Safe Parent (Delta)
local function getGuiParent()
    local ok, hui = pcall(function() return gethui and gethui() end)
    if ok and hui then return hui end
    local okC, cg = pcall(function() return game:GetService("CoreGui") end)
    if okC and cg then return cg end
    return LP:WaitForChild("PlayerGui")
end

local GuiParent = getGuiParent()
if GuiParent:FindFirstChild(GUI_NAME) then GuiParent[GUI_NAME]:Destroy() end

-- Palet Bioluminescent Deep-Sea
local C_BG      = Color3.fromRGB(6, 13, 20)
local C_CYAN    = Color3.fromRGB(0, 235, 210)
local C_DIM     = Color3.fromRGB(70, 125, 140)
local C_TEXT    = Color3.fromRGB(220, 248, 255)
local T_SPRING  = TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local T_FAST    = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local Connections = {}
local RadarSize = 260
local isMinimized = false

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = GUI_NAME
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = GuiParent

-- 2. Lingkaran Utama Radar
local Radar = Instance.new("Frame")
Radar.Name = "SonarRadar"
Radar.AnchorPoint = Vector2.new(0.5, 0.5)
Radar.Position = UDim2.new(0.5, 0, 0.5, 0)
Radar.Size = UDim2.fromOffset(RadarSize, RadarSize)
Radar.BackgroundColor3 = C_BG
Radar.BackgroundTransparency = 0.22
Radar.ClipsDescendants = true
Radar.Parent = ScreenGui

local RadarCorner = Instance.new("UICorner")
RadarCorner.CornerRadius = UDim.new(1, 0)
RadarCorner.Parent = Radar

local RadarStroke = Instance.new("UIStroke")
RadarStroke.Color = C_CYAN
RadarStroke.Thickness = 1.6
RadarStroke.Transparency = 0.45
RadarStroke.Parent = Radar

-- 3. Cincin Konsentris & Garis Silang (Crosshair)
for _, ratio in ipairs({ 0.35, 0.68 }) do
    local ring = Instance.new("Frame")
    ring.AnchorPoint = Vector2.new(0.5, 0.5)
    ring.Position = UDim2.fromScale(0.5, 0.5)
    ring.Size = UDim2.fromScale(ratio, ratio)
    ring.BackgroundTransparency = 1
    ring.Parent = Radar
    local rc = Instance.new("UICorner") rc.CornerRadius = UDim.new(1, 0) rc.Parent = ring
    local rs = Instance.new("UIStroke")
    rs.Color = C_CYAN
    rs.Thickness = 1
    rs.Transparency = 0.84
    rs.Parent = ring
end

local function makeAxis(size)
    local line = Instance.new("Frame")
    line.AnchorPoint = Vector2.new(0.5, 0.5)
    line.Position = UDim2.fromScale(0.5, 0.5)
    line.Size = size
    line.BackgroundColor3 = C_CYAN
    line.BackgroundTransparency = 0.86
    line.BorderSizePixel = 0
    line.Parent = Radar
end
makeAxis(UDim2.new(1, 0, 0, 1))
makeAxis(UDim2.new(0, 1, 1, 0))

-- 4. Garis Pemindai Berputar (Sonar Sweep)
local SweepPivot = Instance.new("Frame")
SweepPivot.AnchorPoint = Vector2.new(0.5, 0.5)
SweepPivot.Position = UDim2.fromScale(0.5, 0.5)
SweepPivot.Size = UDim2.fromScale(1, 1)
SweepPivot.BackgroundTransparency = 1
SweepPivot.Parent = Radar

local SweepBeam = Instance.new("Frame")
SweepBeam.AnchorPoint = Vector2.new(0.5, 1)
SweepBeam.Position = UDim2.fromScale(0.5, 0.5)
SweepBeam.Size = UDim2.new(0, 2, 0.5, 0)
SweepBeam.BackgroundColor3 = C_CYAN
SweepBeam.BackgroundTransparency = 0.25
SweepBeam.BorderSizePixel = 0
SweepBeam.Parent = SweepPivot

local SweepGlow = Instance.new("Frame")
SweepGlow.Size = UDim2.fromScale(1, 1)
SweepGlow.BackgroundColor3 = C_CYAN
SweepGlow.BackgroundTransparency = 0.88
SweepGlow.Parent = SweepPivot
local sgc = Instance.new("UICorner") sgc.CornerRadius = UDim.new(1, 0) sgc.Parent = SweepGlow
local sgGrad = Instance.new("UIGradient")
sgGrad.Rotation = 90
sgGrad.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0.35),
    NumberSequenceKeypoint.new(0.35, 1),
    NumberSequenceKeypoint.new(1, 1),
})
sgGrad.Parent = SweepGlow

-- 5. Status Readout Melayang di Bawah Radar
local StatusPill = Instance.new("TextLabel")
StatusPill.AnchorPoint = Vector2.new(0.5, 0)
StatusPill.Position = UDim2.new(0.5, 0, 0.5, (RadarSize / 2) + 10)
StatusPill.Size = UDim2.fromOffset(180, 24)
StatusPill.BackgroundColor3 = C_BG
StatusPill.BackgroundTransparency = 0.25
StatusPill.Font = Enum.Font.Code
StatusPill.Text = "SONAR READY • 0 ACTIVE"
StatusPill.TextColor3 = C_CYAN
StatusPill.TextSize = 11
StatusPill.Parent = ScreenGui
local spc = Instance.new("UICorner") spc.CornerRadius = UDim.new(1, 0) spc.Parent = StatusPill
local sps = Instance.new("UIStroke") sps.Color = C_CYAN sps.Transparency = 0.65 sps.Thickness = 1 sps.Parent = StatusPill

-- 6. Titik Fitur (Radar Blips)
local Features = {
    { name = "AUTO CAST",  angle = 35,  dist = 0.34, active = false },
    { name = "AUTO SHAKE", angle = 115, dist = 0.36, active = false },
    { name = "AUTO REEL",  angle = 195, dist = 0.33, active = false },
    { name = "WALK WATER", angle = 260, dist = 0.37, active = false },
    { name = "AUTO SELL",  angle = 325, dist = 0.35, active = false },
}

local Blips = {}
local function updateStatus(lastMsg)
    local count = 0
    for _, f in ipairs(Features) do if f.active then count += 1 end end
    StatusPill.Text = lastMsg or ("SONAR ACTIVE • " .. count .. " ON")
end

for _, feat in ipairs(Features) do
    local rad = math.rad(feat.angle - 90)
    local rx = 0.5 + math.cos(rad) * feat.dist
    local ry = 0.5 + math.sin(rad) * feat.dist

    local btn = Instance.new("TextButton")
    btn.AnchorPoint = Vector2.new(0.5, 0.5)
    btn.Position = UDim2.fromScale(rx, ry)
    btn.Size = UDim2.fromOffset(58, 34)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.ZIndex = 5
    btn.Parent = Radar

    local dot = Instance.new("Frame")
    dot.AnchorPoint = Vector2.new(0.5, 0.5)
    dot.Position = UDim2.new(0.5, 0, 0, 10)
    dot.Size = UDim2.fromOffset(10, 10)
    dot.BackgroundColor3 = C_DIM
    dot.ZIndex = 6
    dot.Parent = btn
    local dc = Instance.new("UICorner") dc.CornerRadius = UDim.new(1, 0) dc.Parent = dot

    local dotStroke = Instance.new("UIStroke")
    dotStroke.Color = C_CYAN
    dotStroke.Thickness = 1.5
    dotStroke.Transparency = 0.85
    dotStroke.Parent = dot

    local lbl = Instance.new("TextLabel")
    lbl.AnchorPoint = Vector2.new(0.5, 0)
    lbl.Position = UDim2.new(0.5, 0, 0, 18)
    lbl.Size = UDim2.new(1, 14, 0, 14)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.Code
    lbl.Text = feat.name
    lbl.TextColor3 = C_DIM
    lbl.TextSize = 9
    lbl.ZIndex = 6
    lbl.Parent = btn

    local scale = Instance.new("UIScale")
    scale.Parent = dot

    btn.MouseButton1Click:Connect(function()
        feat.active = not feat.active
        TweenService:Create(dot, T_FAST, {
            BackgroundColor3 = feat.active and C_CYAN or C_DIM,
            Size = feat.active and UDim2.fromOffset(13, 13) or UDim2.fromOffset(10, 10)
        }):Play()
        TweenService:Create(dotStroke, T_FAST, {
            Transparency = feat.active and 0.15 or 0.85
        }):Play()
        TweenService:Create(lbl, T_FAST, {
            TextColor3 = feat.active and C_TEXT or C_DIM
        }):Play()
        updateStatus(feat.name .. ": " .. (feat.active and "LOCKED" or "OFF"))
    end)

    table.insert(Blips, {
        feat = feat,
        btn = btn,
        scale = scale,
        lastPing = 0
    })
end

-- 7. Inti Tengah (Drag Handle + Tap untuk Minimize/Restore)
local Core = Instance.new("TextButton")
Core.Name = "SonarCore"
Core.AnchorPoint = Vector2.new(0.5, 0.5)
Core.Position = UDim2.fromScale(0.5, 0.5)
Core.Size = UDim2.fromOffset(44, 44)
Core.BackgroundColor3 = Color3.fromRGB(10, 24, 34)
Core.Font = Enum.Font.GothamBold
Core.Text = "◈"
Core.TextColor3 = C_CYAN
Core.TextSize = 18
Core.AutoButtonColor = false
Core.ZIndex = 10
Core.Parent = Radar
local cc = Instance.new("UICorner") cc.CornerRadius = UDim.new(1, 0) cc.Parent = Core
local cs = Instance.new("UIStroke") cs.Color = C_CYAN cs.Thickness = 1.6 cs.Transparency = 0.25 cs.Parent = Core

-- Tombol Close Kecil di Pinggir Atas
local CloseBtn = Instance.new("TextButton")
CloseBtn.AnchorPoint = Vector2.new(0.5, 0.5)
CloseBtn.Position = UDim2.new(0.5, 0, 0, 14)
CloseBtn.Size = UDim2.fromOffset(20, 20)
CloseBtn.BackgroundColor3 = Color3.fromRGB(220, 60, 75)
CloseBtn.BackgroundTransparency = 0.75
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.Text = "×"
CloseBtn.TextColor3 = C_TEXT
CloseBtn.TextSize = 12
CloseBtn.ZIndex = 10
CloseBtn.Parent = Radar
local clc = Instance.new("UICorner") clc.CornerRadius = UDim.new(1, 0) clc.Parent = CloseBtn

local function toggleMinimize()
    isMinimized = not isMinimized
    local targetSz = isMinimized and UDim2.fromOffset(52, 52) or UDim2.fromOffset(RadarSize, RadarSize)
    TweenService:Create(Radar, T_SPRING, { Size = targetSz }):Play()
    StatusPill.Visible = not isMinimized
    CloseBtn.Visible = not isMinimized
    SweepPivot.Visible = not isMinimized
    for _, b in ipairs(Blips) do b.btn.Visible = not isMinimized end
end

-- Drag Halus pada Core (Jika cuma di-tap tanpa digeser -> Minimize/Restore)
local dragging, dragStart, startPos, moved = false, nil, nil, 0
Core.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging, moved = true, 0
        dragStart = input.Position
        startPos = Radar.Position
    end
end)

table.insert(Connections, UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local d = input.Position - dragStart
        moved = math.abs(d.X) + math.abs(d.Y)
        local newPos = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        Radar.Position = newPos
        StatusPill.Position = UDim2.new(newPos.X.Scale, newPos.X.Offset, newPos.Y.Scale, newPos.Y.Offset + (RadarSize / 2) + 10)
    end
end))

table.insert(Connections, UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        if dragging and moved < 6 then toggleMinimize() end
        dragging = false
    end
end))

-- 8. Loop Animasi Radar & Auto-Ping Blips
local sweepAngle = 0
table.insert(Connections, RunService.RenderStepped:Connect(function(dt)
    if isMinimized then return end
    sweepAngle = (sweepAngle + dt * 95) % 360
    SweepPivot.Rotation = sweepAngle

    local now = os.clock()
    for _, b in ipairs(Blips) do
        local diff = math.abs((sweepAngle - b.feat.angle + 180) % 360 - 180)
        if diff < 8 and (now - b.lastPing) > 0.6 then
            b.lastPing = now
            b.scale.Scale = 1.45
            TweenService:Create(b.scale, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Scale = 1
            }):Play()
        end
    end
end))

CloseBtn.MouseButton1Click:Connect(function()
    for _, c in ipairs(Connections) do if c.Connected then c:Disconnect() end end
    ScreenGui:Destroy()
end)
