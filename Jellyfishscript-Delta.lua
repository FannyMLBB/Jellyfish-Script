--[[
    PRISM // CHROMATIC UI (Dummy Preview - Fisch Theme)
    Kompatibel: Delta Executor (Touch & Mouse)
    Fitur: Flowing Rainbow Spectrum Border, Obsidian Base,
           Chromatic Active Tab, Gradient Toggles & Slider
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local LP = Players.LocalPlayer
local GUI_NAME = "PrismChromaticUI"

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

-- Palet Obsidian & Spektrum GIF (Kuning -> Lime -> Cyan -> Biru -> Ungu -> Magenta)
local C_BASE = Color3.fromRGB(11, 11, 16)
local C_CARD = Color3.fromRGB(18, 18, 25)
local C_DIM  = Color3.fromRGB(130, 134, 150)
local C_TEXT = Color3.fromRGB(245, 247, 255)

local SPECTRUM_SEQ = ColorSequence.new({
    ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 240, 0)),   -- Kuning
    ColorSequenceKeypoint.new(0.20, Color3.fromRGB(115, 255, 70)),  -- Lime
    ColorSequenceKeypoint.new(0.42, Color3.fromRGB(0, 245, 255)),   -- Cyan
    ColorSequenceKeypoint.new(0.65, Color3.fromRGB(85, 115, 255)),  -- Biru
    ColorSequenceKeypoint.new(0.84, Color3.fromRGB(185, 55, 255)),  -- Ungu
    ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 230)),   -- Magenta
})

local ACTIVE_SEQ = ColorSequence.new(
    Color3.fromRGB(0, 245, 255),
    Color3.fromRGB(215, 40, 255)
)

local T_FAST   = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local T_SPRING = TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

local Connections = {}
local AnimatedGradients = {}

local function attachSpectrum(parent, seq, animate)
    local g = Instance.new("UIGradient")
    g.Color = seq or SPECTRUM_SEQ
    g.Parent = parent
    if animate then table.insert(AnimatedGradients, g) end
    return g
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = GUI_NAME
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = GuiParent

-- 2. Jendela Utama (Obsidian + Flowing Spectrum Border)
local MainFrame = Instance.new("Frame")
MainFrame.Name = "PrismWindow"
MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
MainFrame.Size = UDim2.fromOffset(455, 270)
MainFrame.BackgroundColor3 = C_BASE
MainFrame.BackgroundTransparency = 0.06
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 14)
MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(255, 255, 255)
MainStroke.Thickness = 2.2
MainStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
MainStroke.Parent = MainFrame
attachSpectrum(MainStroke, SPECTRUM_SEQ, true)

-- 3. Header Bar (Area Drag)
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 44)
Header.BackgroundTransparency = 1
Header.Parent = MainFrame

local HeaderLine = Instance.new("Frame")
HeaderLine.Position = UDim2.new(0, 0, 1, -1)
HeaderLine.Size = UDim2.new(1, 0, 0, 1)
HeaderLine.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
HeaderLine.BackgroundTransparency = 0.85
HeaderLine.BorderSizePixel = 0
HeaderLine.Parent = Header

local Title = Instance.new("TextLabel")
Title.Position = UDim2.new(0, 16, 0, 0)
Title.Size = UDim2.new(0, 220, 1, 0)
Title.BackgroundTransparency = 1
Title.Font = Enum.Font.GothamBlack
Title.Text = "PRISM // FISCH"
Title.TextColor3 = C_TEXT
Title.TextSize = 16
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

local function makeTopBtn(sym, offsetRight)
    local b = Instance.new("TextButton")
    b.AnchorPoint = Vector2.new(1, 0.5)
    b.Position = UDim2.new(1, -offsetRight, 0.5, 0)
    b.Size = UDim2.fromOffset(26, 26)
    b.BackgroundTransparency = 1
    b.Font = Enum.Font.GothamBold
    b.Text = sym
    b.TextColor3 = C_DIM
    b.TextSize = 14
    b.Parent = Header
    b.MouseEnter:Connect(function() b.TextColor3 = C_TEXT end)
    b.MouseLeave:Connect(function() b.TextColor3 = C_DIM end)
    return b
end

local CloseBtn = makeTopBtn("×", 12)
local MinBtn   = makeTopBtn("—", 42)

-- 4. Sidebar Kiri & Workspace Kanan
local Sidebar = Instance.new("Frame")
Sidebar.Position = UDim2.new(0, 0, 0, 44)
Sidebar.Size = UDim2.new(0, 118, 1, -44)
Sidebar.BackgroundTransparency = 1
Sidebar.Parent = MainFrame

local SideDivider = Instance.new("Frame")
SideDivider.Position = UDim2.new(1, -1, 0, 0)
SideDivider.Size = UDim2.new(0, 1, 1, 0)
SideDivider.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
SideDivider.BackgroundTransparency = 0.88
SideDivider.BorderSizePixel = 0
SideDivider.Parent = Sidebar

local SidePad = Instance.new("UIPadding")
SidePad.PaddingTop = UDim.new(0, 12)
SidePad.PaddingLeft = UDim.new(0, 10)
SidePad.PaddingRight = UDim.new(0, 10)
SidePad.Parent = Sidebar

local SideList = Instance.new("UIListLayout")
SideList.Padding = UDim.new(0, 8)
SideList.Parent = Sidebar

local Workspace = Instance.new("Frame")
Workspace.Position = UDim2.new(0, 126, 0, 52)
Workspace.Size = UDim2.new(1, -138, 1, -64)
Workspace.BackgroundTransparency = 1
Workspace.Parent = MainFrame

local TabNames = { "FISHING", "TELEPORT", "SETTINGS" }
local Pages, TabBtns = {}, {}

for idx, name in ipairs(TabNames) do
    local pg = Instance.new("ScrollingFrame")
    pg.Size = UDim2.fromScale(1, 1)
    pg.BackgroundTransparency = 1
    pg.BorderSizePixel = 0
    pg.ScrollBarThickness = 2
    pg.CanvasSize = UDim2.new(0, 0, 0, 0)
    pg.AutomaticCanvasSize = Enum.AutomaticSize.Y
    pg.Visible = (idx == 1)
    pg.Parent = Workspace
    Pages[name] = pg

    local isFirst = (idx == 1)
    local tb = Instance.new("TextButton")
    tb.Size = UDim2.new(1, 0, 0, 32)
    tb.BackgroundColor3 = isFirst and Color3.fromRGB(255, 255, 255) or C_CARD
    tb.Font = Enum.Font.GothamBold
    tb.Text = name
    tb.TextColor3 = isFirst and Color3.fromRGB(10, 10, 15) or C_DIM
    tb.TextSize = 11
    tb.AutoButtonColor = false
    tb.Parent = Sidebar
    local tc = Instance.new("UICorner") tc.CornerRadius = UDim.new(1, 0) tc.Parent = tb

    local tg = attachSpectrum(tb, ACTIVE_SEQ, false)
    tg.Enabled = isFirst

    TabBtns[name] = { btn = tb, grad = tg }

    tb.MouseButton1Click:Connect(function()
        for pName, pFrame in pairs(Pages) do
            local active = (pName == name)
            pFrame.Visible = active
            TabBtns[pName].grad.Enabled = active
            TabBtns[pName].btn.BackgroundColor3 = active and Color3.fromRGB(255, 255, 255) or C_CARD
            TabBtns[pName].btn.TextColor3 = active and Color3.fromRGB(10, 10, 15) or C_DIM
        end
    end)
end

-- 5. Komponen Tab FISHING (Grid 2 Kolom Toggle + Slider Spektrum Penuh)
local FishRoot = Instance.new("UIListLayout")
FishRoot.Padding = UDim.new(0, 10)
FishRoot.Parent = Pages["FISHING"]

local ToggleGridHolder = Instance.new("Frame")
ToggleGridHolder.Size = UDim2.new(1, 0, 0, 96)
ToggleGridHolder.BackgroundTransparency = 1
ToggleGridHolder.Parent = Pages["FISHING"]

local Grid = Instance.new("UIGridLayout")
Grid.CellSize = UDim2.new(0.5, -5, 0, 43)
Grid.CellPadding = UDim2.fromOffset(10, 10)
Grid.Parent = ToggleGridHolder

local function addPrismToggle(parent, title, defaultOn)
    local state = defaultOn or false
    local card = Instance.new("Frame")
    card.BackgroundColor3 = C_CARD
    card.Parent = parent
    local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, 10) c.Parent = card
    local s = Instance.new("UIStroke") s.Color = Color3.fromRGB(255, 255, 255) s.Transparency = 0.92 s.Thickness = 1 s.Parent = card

    local lbl = Instance.new("TextLabel")
    lbl.Position = UDim2.new(0, 12, 0, 0)
    lbl.Size = UDim2.new(1, -64, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.GothamSemibold
    lbl.Text = title
    lbl.TextColor3 = C_TEXT
    lbl.TextSize = 11
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = card

    local track = Instance.new("TextButton")
    track.AnchorPoint = Vector2.new(1, 0.5)
    track.Position = UDim2.new(1, -10, 0.5, 0)
    track.Size = UDim2.fromOffset(40, 20)
    track.BackgroundColor3 = state and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(40, 42, 54)
    track.Text = ""
    track.AutoButtonColor = false
    track.Parent = card
    local tc = Instance.new("UICorner") tc.CornerRadius = UDim.new(1, 0) tc.Parent = track
    local tGrad = attachSpectrum(track, ACTIVE_SEQ, false)
    tGrad.Enabled = state

    local knob = Instance.new("Frame")
    knob.AnchorPoint = Vector2.new(0, 0.5)
    knob.Position = state and UDim2.new(1, -17, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
    knob.Size = UDim2.fromOffset(14, 14)
    knob.BackgroundColor3 = state and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(160, 165, 180)
    knob.Parent = track
    local kc = Instance.new("UICorner") kc.CornerRadius = UDim.new(1, 0) kc.Parent = knob

    track.MouseButton1Click:Connect(function()
        state = not state
        tGrad.Enabled = state
        track.BackgroundColor3 = state and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(40, 42, 54)
        knob.BackgroundColor3 = state and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(160, 165, 180)
        TweenService:Create(knob, T_SPRING, {
            Position = state and UDim2.new(1, -17, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
        }):Play()
    end)
end

addPrismToggle(ToggleGridHolder, "Auto Cast", true)
addPrismToggle(ToggleGridHolder, "Auto Reel", true)
addPrismToggle(ToggleGridHolder, "Auto Shake", false)
addPrismToggle(ToggleGridHolder, "Walk on Water", false)

-- Slider Spektrum Penuh (Cast Distance)
local SliderCard = Instance.new("Frame")
SliderCard.Size = UDim2.new(1, 0, 0, 58)
SliderCard.BackgroundColor3 = C_CARD
SliderCard.Parent = Pages["FISHING"]
local sc = Instance.new("UICorner") sc.CornerRadius = UDim.new(0, 10) sc.Parent = SliderCard
local ss = Instance.new("UIStroke") ss.Color = Color3.fromRGB(255, 255, 255) ss.Transparency = 0.92 ss.Thickness = 1 ss.Parent = SliderCard

local SLbl = Instance.new("TextLabel")
SLbl.Position = UDim2.new(0, 12, 0, 8)
SLbl.Size = UDim2.new(0.6, 0, 0, 16)
SLbl.BackgroundTransparency = 1
SLbl.Font = Enum.Font.GothamSemibold
SLbl.Text = "Cast Distance"
SLbl.TextColor3 = C_TEXT
SLbl.TextSize = 11
SLbl.TextXAlignment = Enum.TextXAlignment.Left
SLbl.Parent = SliderCard

local SVal = Instance.new("TextLabel")
SVal.AnchorPoint = Vector2.new(1, 0)
SVal.Position = UDim2.new(1, -12, 0, 8)
SVal.Size = UDim2.fromOffset(50, 16)
SVal.BackgroundTransparency = 1
SVal.Font = Enum.Font.GothamBold
SVal.Text = "65%"
SVal.TextColor3 = Color3.fromRGB(0, 245, 255)
SVal.TextSize = 11
SVal.TextXAlignment = Enum.TextXAlignment.Right
SVal.Parent = SliderCard

local Bar = Instance.new("Frame")
Bar.Position = UDim2.new(0, 12, 0, 34)
Bar.Size = UDim2.new(1, -24, 0, 8)
Bar.BackgroundColor3 = Color3.fromRGB(32, 34, 44)
Bar.Parent = SliderCard
local bc = Instance.new("UICorner") bc.CornerRadius = UDim.new(1, 0) bc.Parent = Bar

local Fill = Instance.new("Frame")
Fill.Size = UDim2.new(0.65, 0, 1, 0)
Fill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
Fill.Parent = Bar
local fc = Instance.new("UICorner") fc.CornerRadius = UDim.new(1, 0) fc.Parent = Fill
attachSpectrum(Fill, SPECTRUM_SEQ, false)

local Knob = Instance.new("Frame")
Knob.AnchorPoint = Vector2.new(0.5, 0.5)
Knob.Position = UDim2.new(0.65, 0, 0.5, 0)
Knob.Size = UDim2.fromOffset(6, 16)
Knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
Knob.Parent = Bar
local knc = Instance.new("UICorner") knc.CornerRadius = UDim.new(1, 0) knc.Parent = Knob

local sliding = false
local function updateSlider(pos)
    local rel = math.clamp((pos.X - Bar.AbsolutePosition.X) / Bar.AbsoluteSize.X, 0, 1)
    Fill.Size = UDim2.new(rel, 0, 1, 0)
    Knob.Position = UDim2.new(rel, 0, 0.5, 0)
    SVal.Text = math.floor(rel * 100) .. "%"
end
Bar.InputBegan:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
        sliding = true updateSlider(inp.Position)
    end
end)
table.insert(Connections, UserInputService.InputChanged:Connect(function(inp)
    if sliding and (inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseMovement) then
        updateSlider(inp.Position)
    end
end))
table.insert(Connections, UserInputService.InputEnded:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
        sliding = false
    end
end))

-- 6. Floating Prism Pill (Minimize)
local MiniPill = Instance.new("TextButton")
MiniPill.AnchorPoint = Vector2.new(0.5, 0)
MiniPill.Position = UDim2.new(0.5, 0, 0, 14)
MiniPill.Size = UDim2.fromOffset(126, 32)
MiniPill.BackgroundColor3 = C_BASE
MiniPill.Font = Enum.Font.GothamBlack
MiniPill.Text = "PRISM"
MiniPill.TextColor3 = C_TEXT
MiniPill.TextSize = 12
MiniPill.Visible = false
MiniPill.Parent = ScreenGui
local mpc = Instance.new("UICorner") mpc.CornerRadius = UDim.new(1, 0) mpc.Parent = MiniPill
local mps = Instance.new("UIStroke") mps.Color = Color3.fromRGB(255, 255, 255) mps.Thickness = 2 mps.Parent = MiniPill
attachSpectrum(mps, SPECTRUM_SEQ, true)

MinBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
    MiniPill.Visible = true
end)

-- 7. Drag Halus (Header & MiniPill)
local function enableDrag(handle, target, onTap)
    local dragging, dragStart, startPos, moved = false, nil, nil, 0
    handle.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging, moved = true, 0
            dragStart, startPos = inp.Position, target.Position
        end
    end)
    table.insert(Connections, UserInputService.InputChanged:Connect(function(inp)
        if dragging and (inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseMovement) then
            local d = inp.Position - dragStart
            moved = math.abs(d.X) + math.abs(d.Y)
            target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end))
    table.insert(Connections, UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
            if dragging and moved < 6 and onTap then onTap() end
            dragging = false
        end
    end))
end
enableDrag(Header, MainFrame)
enableDrag(MiniPill, MiniPill, function()
    MiniPill.Visible = false
    MainFrame.Visible = true
end)

-- 8. Loop Animasi Aliran Spektrum (Berputar Halus di Border)
local rot = 0
table.insert(Connections, RunService.RenderStepped:Connect(function(dt)
    rot = (rot + dt * 55) % 360
    for _, g in ipairs(AnimatedGradients) do
        if g and g.Parent then g.Rotation = rot end
    end
end))

CloseBtn.MouseButton1Click:Connect(function()
    for _, c in ipairs(Connections) do if c.Connected then c:Disconnect() end end
    ScreenGui:Destroy()
end)
