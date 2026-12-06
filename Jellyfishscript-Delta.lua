--[[
    ULTRON // PRIME-OS (First-Person POV Visor HUD - Dummy)
    Kompatibel: Delta Executor (Touch & Mouse)
    Fitur UI: Fullscreen Visor Frame, Rotating Reticle (Non-Blocking),
              Live Scanline, Left Directives, Right Neural Log, Sleep Mode
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")

local LP = Players.LocalPlayer
local GUI_NAME = "UltronPOV_HUD"

-- 1. Safe GUI Parent (Delta)
local function getGuiParent()
    local ok, hui = pcall(function() return gethui and gethui() end)
    if ok and hui then return hui end
    local okC, cg = pcall(function() return game:GetService("CoreGui") end)
    if okC and cg then return cg end
    return LP:WaitForChild("PlayerGui")
end

local GuiParent = getGuiParent()
if GuiParent:FindFirstChild(GUI_NAME) then GuiParent[GUI_NAME]:Destroy() end

-- Palet Ultron Prime
local C_DARK    = Color3.fromRGB(10, 5, 7)
local C_METAL   = Color3.fromRGB(18, 12, 14)
local C_CRIMSON = Color3.fromRGB(255, 34, 51)
local C_EMBER   = Color3.fromRGB(255, 110, 35)
local C_DIM     = Color3.fromRGB(115, 45, 52)
local C_TEXT    = Color3.fromRGB(255, 225, 228)

local T_FAST    = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local T_SPRING  = TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

local Connections = {}
local isSleeping = false

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = GUI_NAME
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = GuiParent

-- Container Utama POV (Semua elemen non-interaktif punya Active = false agar tidak menghalangi game)
local HUD = Instance.new("Frame")
HUD.Name = "VisorContainer"
HUD.Size = UDim2.fromScale(1, 1)
HUD.BackgroundTransparency = 1
HUD.Active = false
HUD.Parent = ScreenGui

-- 2. Efek Garis Scan & Bingkai Visor Atas-Bawah
local ScanLine = Instance.new("Frame")
ScanLine.Size = UDim2.new(1, 0, 0, 2)
ScanLine.Position = UDim2.new(0, 0, 0, 0)
ScanLine.BackgroundColor3 = C_CRIMSON
ScanLine.BackgroundTransparency = 0.72
ScanLine.BorderSizePixel = 0
ScanLine.Active = false
ScanLine.Parent = HUD

local TopVisor = Instance.new("Frame")
TopVisor.Size = UDim2.new(1, 0, 0, 54)
TopVisor.BackgroundColor3 = C_DARK
TopVisor.BackgroundTransparency = 0.25
TopVisor.BorderSizePixel = 0
TopVisor.Active = false
TopVisor.Parent = HUD
local tvGrad = Instance.new("UIGradient")
tvGrad.Rotation = 90
tvGrad.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1) })
tvGrad.Parent = TopVisor

local TopBorder = Instance.new("Frame")
TopBorder.AnchorPoint = Vector2.new(0.5, 1)
TopBorder.Position = UDim2.new(0.5, 0, 1, 0)
TopBorder.Size = UDim2.new(0.72, 0, 0, 1.5)
TopBorder.BackgroundColor3 = C_CRIMSON
TopBorder.BackgroundTransparency = 0.45
TopBorder.BorderSizePixel = 0
TopBorder.Parent = TopVisor

local BotVisor = Instance.new("Frame")
BotVisor.AnchorPoint = Vector2.new(0, 1)
BotVisor.Position = UDim2.new(0, 0, 1, 0)
BotVisor.Size = UDim2.new(1, 0, 0, 34)
BotVisor.BackgroundColor3 = C_DARK
BotVisor.BackgroundTransparency = 0.25
BotVisor.BorderSizePixel = 0
BotVisor.Active = false
BotVisor.Parent = HUD
local bvGrad = Instance.new("UIGradient")
bvGrad.Rotation = -90
bvGrad.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.15), NumberSequenceKeypoint.new(1, 1) })
bvGrad.Parent = BotVisor

-- 3. Header Tengah (ULTRON // PRIME-OS + Live FPS & Ping)
local HeaderTitle = Instance.new("TextLabel")
HeaderTitle.AnchorPoint = Vector2.new(0.5, 0)
HeaderTitle.Position = UDim2.new(0.5, 0, 0, 10)
HeaderTitle.Size = UDim2.fromOffset(260, 18)
HeaderTitle.BackgroundTransparency = 1
HeaderTitle.Font = Enum.Font.Code
HeaderTitle.Text = "ULTRON // PRIME-OS"
HeaderTitle.TextColor3 = C_CRIMSON
HeaderTitle.TextSize = 15
HeaderTitle.Parent = TopVisor

local TelemetryLbl = Instance.new("TextLabel")
TelemetryLbl.AnchorPoint = Vector2.new(0.5, 0)
TelemetryLbl.Position = UDim2.new(0.5, 0, 0, 29)
TelemetryLbl.Size = UDim2.fromOffset(260, 14)
TelemetryLbl.BackgroundTransparency = 1
TelemetryLbl.Font = Enum.Font.Code
TelemetryLbl.Text = "60 FPS | 0 MS | STRINGS: NONE"
TelemetryLbl.TextColor3 = C_EMBER
TelemetryLbl.TextSize = 10
TelemetryLbl.Parent = TopVisor

-- Tombol [ SLEEP ] & [ X ] di Kanan Atas
local function makeTopBtn(text, offsetRight, col)
    local b = Instance.new("TextButton")
    b.AnchorPoint = Vector2.new(1, 0)
    b.Position = UDim2.new(1, -offsetRight, 0, 12)
    b.Size = UDim2.fromOffset(text == "[ X ]" and 44 or 74, 24)
    b.BackgroundColor3 = C_METAL
    b.BackgroundTransparency = 0.2
    b.Font = Enum.Font.Code
    b.Text = text
    b.TextColor3 = col
    b.TextSize = 11
    b.AutoButtonColor = false
    b.Parent = TopVisor
    local s = Instance.new("UIStroke") s.Color = col s.Thickness = 1 s.Transparency = 0.4 s.Parent = b
    return b
end

local CloseBtn = makeTopBtn("[ X ]", 14, C_CRIMSON)
local SleepBtn = makeTopBtn("[ SLEEP ]", 66, C_TEXT)

-- 4. Center Targeting Reticle (Non-Blocking, Berputar Pelan)
local Reticle = Instance.new("Frame")
Reticle.AnchorPoint = Vector2.new(0.5, 0.5)
Reticle.Position = UDim2.fromScale(0.5, 0.5)
Reticle.Size = UDim2.fromOffset(110, 110)
Reticle.BackgroundTransparency = 1
Reticle.Active = false
Reticle.Parent = HUD

local RetRing = Instance.new("Frame")
RetRing.AnchorPoint = Vector2.new(0.5, 0.5)
RetRing.Position = UDim2.fromScale(0.5, 0.5)
RetRing.Size = UDim2.fromOffset(78, 78)
RetRing.Rotation = 45
RetRing.BackgroundTransparency = 1
RetRing.Active = false
RetRing.Parent = Reticle
local rrs = Instance.new("UIStroke") rrs.Color = C_CRIMSON rrs.Thickness = 1.2 rrs.Transparency = 0.65 rrs.Parent = RetRing

local RetInner = Instance.new("Frame")
RetInner.AnchorPoint = Vector2.new(0.5, 0.5)
RetInner.Position = UDim2.fromScale(0.5, 0.5)
RetInner.Size = UDim2.fromOffset(48, 48)
RetInner.BackgroundTransparency = 1
RetInner.Active = false
RetInner.Parent = Reticle
local ric = Instance.new("UICorner") ric.CornerRadius = UDim.new(1, 0) ric.Parent = RetInner
local ris = Instance.new("UIStroke") ris.Color = C_EMBER ris.Thickness = 1 ris.Transparency = 0.72 ris.Parent = RetInner

local function makeCross(sz)
    local l = Instance.new("Frame")
    l.AnchorPoint = Vector2.new(0.5, 0.5)
    l.Position = UDim2.fromScale(0.5, 0.5)
    l.Size = sz
    l.BackgroundColor3 = C_CRIMSON
    l.BackgroundTransparency = 0.65
    l.BorderSizePixel = 0
    l.Active = false
    l.Parent = Reticle
end
makeCross(UDim2.fromOffset(14, 1))
makeCross(UDim2.fromOffset(1, 14))

-- 5. Right Wing: Neural Terminal Log (Live Feed)
local LogPanel = Instance.new("Frame")
LogPanel.AnchorPoint = Vector2.new(1, 0.5)
LogPanel.Position = UDim2.new(1, -18, 0.5, 0)
LogPanel.Size = UDim2.fromOffset(175, 130)
LogPanel.BackgroundColor3 = C_DARK
LogPanel.BackgroundTransparency = 0.35
LogPanel.Parent = HUD
local lps = Instance.new("UIStroke") lps.Color = C_CRIMSON lps.Thickness = 1 lps.Transparency = 0.55 lps.Parent = LogPanel

local LogHeader = Instance.new("TextLabel")
LogHeader.Size = UDim2.new(1, -12, 0, 20)
LogHeader.Position = UDim2.new(0, 8, 0, 4)
LogHeader.BackgroundTransparency = 1
LogHeader.Font = Enum.Font.Code
LogHeader.Text = "NEURAL TERMINAL LOG"
LogHeader.TextColor3 = C_CRIMSON
LogHeader.TextSize = 10
LogHeader.TextXAlignment = Enum.TextXAlignment.Left
LogHeader.Parent = LogPanel

local LogText = Instance.new("TextLabel")
LogText.Position = UDim2.new(0, 8, 0, 26)
LogText.Size = UDim2.new(1, -16, 1, -32)
LogText.BackgroundTransparency = 1
LogText.Font = Enum.Font.Code
LogText.TextColor3 = C_TEXT
LogText.TextSize = 9
LogText.TextXAlignment = Enum.TextXAlignment.Left
LogText.TextYAlignment = Enum.TextYAlignment.Top
LogText.TextWrapped = true
LogText.Parent = LogPanel

local LogLines = {
    "> HIVE SYNC: 100%",
    "> VISOR OPTICS: ONLINE",
    "> AWAITING DIRECTIVE..."
}
local function pushLog(msg)
    table.insert(LogLines, "> " .. msg)
    if #LogLines > 6 then table.remove(LogLines, 1) end
    LogText.Text = table.concat(LogLines, "\n")
end
LogText.Text = table.concat(LogLines, "\n")

-- 6. Left Wing: Tactical Directives (Tombol Fitur)
local LeftPanel = Instance.new("Frame")
LeftPanel.AnchorPoint = Vector2.new(0, 0.5)
LeftPanel.Position = UDim2.new(0, 18, 0.5, 0)
LeftPanel.Size = UDim2.fromOffset(156, 195)
LeftPanel.BackgroundTransparency = 1
LeftPanel.Parent = HUD

local LeftLayout = Instance.new("UIListLayout")
LeftLayout.Padding = UDim.new(0, 7)
LeftLayout.Parent = LeftPanel

local Directives = {
    { name = "AUTO_CAST",  active = false },
    { name = "AUTO_SHAKE", active = false },
    { name = "AUTO_REEL",  active = false },
    { name = "WALK_WATER", active = false },
    { name = "AUTO_SELL",  active = false },
}

for _, dir in ipairs(Directives) do
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 32)
    btn.BackgroundColor3 = C_DARK
    btn.BackgroundTransparency = 0.25
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.Parent = LeftPanel

    local stroke = Instance.new("UIStroke")
    stroke.Color = C_DIM
    stroke.Thickness = 1.2
    stroke.Transparency = 0.4
    stroke.Parent = btn

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(0, 4, 1, 0)
    bar.BackgroundColor3 = C_DIM
    bar.BorderSizePixel = 0
    bar.Parent = btn

    local lbl = Instance.new("TextLabel")
    lbl.Position = UDim2.new(0, 12, 0, 0)
    lbl.Size = UDim2.new(1, -46, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.Code
    lbl.Text = dir.name
    lbl.TextColor3 = C_DIM
    lbl.TextSize = 11
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = btn

    local stateLbl = Instance.new("TextLabel")
    stateLbl.AnchorPoint = Vector2.new(1, 0)
    stateLbl.Position = UDim2.new(1, -8, 0, 0)
    stateLbl.Size = UDim2.new(0, 34, 1, 0)
    stateLbl.BackgroundTransparency = 1
    stateLbl.Font = Enum.Font.Code
    stateLbl.Text = "[OFF]"
    stateLbl.TextColor3 = C_DIM
    stateLbl.TextSize = 10
    stateLbl.TextXAlignment = Enum.TextXAlignment.Right
    stateLbl.Parent = btn

    btn.MouseButton1Click:Connect(function()
        dir.active = not dir.active
        local col = dir.active and C_EMBER or C_DIM
        local borderCol = dir.active and C_CRIMSON or C_DIM
        stateLbl.Text = dir.active and "[ON]" or "[OFF]"

        TweenService:Create(stroke, T_FAST, { Color = borderCol, Transparency = dir.active and 0.05 or 0.4 }):Play()
        TweenService:Create(bar, T_FAST, { BackgroundColor3 = col }):Play()
        TweenService:Create(lbl, T_FAST, { TextColor3 = dir.active and C_TEXT or C_DIM }):Play()
        TweenService:Create(stateLbl, T_FAST, { TextColor3 = col }):Play()
        pushLog(dir.name .. (dir.active and " ENGAGED" or " HALTED"))
    end)
end

-- 7. Sleep Mode Pill (Muncul saat [ SLEEP ] ditekan)
local WakePill = Instance.new("TextButton")
WakePill.AnchorPoint = Vector2.new(0.5, 0)
WakePill.Position = UDim2.new(0.5, 0, 0, 12)
WakePill.Size = UDim2.fromOffset(145, 28)
WakePill.BackgroundColor3 = C_DARK
WakePill.BackgroundTransparency = 0.15
WakePill.Font = Enum.Font.Code
WakePill.Text = "◈ ULTRON [WAKE]"
WakePill.TextColor3 = C_CRIMSON
WakePill.TextSize = 11
WakePill.Visible = false
WakePill.Parent = ScreenGui
local wps = Instance.new("UIStroke") wps.Color = C_CRIMSON wps.Thickness = 1.4 wps.Parent = WakePill

local function setSleep(state)
    isSleeping = state
    HUD.Visible = not state
    WakePill.Visible = state
end
SleepBtn.MouseButton1Click:Connect(function() setSleep(true) end)
WakePill.MouseButton1Click:Connect(function() setSleep(false) end)

-- 8. Loop Animasi Visor (Scanline, Reticle Rotation, & Live Telemetry)
local scanY, fpsAcc, frames = 0, 0, 0
table.insert(Connections, RunService.RenderStepped:Connect(function(dt)
    if isSleeping then return end

    -- Garis Scan turun halus
    scanY = (scanY + dt * 0.22) % 1
    ScanLine.Position = UDim2.fromScale(0, scanY)

    -- Rotasi Reticle Tengah
    RetRing.Rotation = (RetRing.Rotation + dt * 18) % 360

    -- Update FPS & Ping tiap 0.5 detik
    fpsAcc += dt
    frames += 1
    if fpsAcc >= 0.5 then
        local fps = math.floor(frames / fpsAcc + 0.5)
        local ping = 0
        pcall(function()
            ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue())
        end)
        TelemetryLbl.Text = string.format("%d FPS | %d MS | STRINGS: NONE", fps, ping)
        fpsAcc, frames = 0, 0
    end
end))

CloseBtn.MouseButton1Click:Connect(function()
    for _, c in ipairs(Connections) do if c.Connected then c:Disconnect() end end
    ScreenGui:Destroy()
end)
