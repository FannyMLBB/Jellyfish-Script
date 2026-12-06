--[[
    GROWTOPIA CLASSIC UI (Dummy Preview - Fisch Theme)
    Kompatibel: Delta Executor (Touch & Mouse)
    Fitur: Teal Dialog Box, Outlined Text, Bevel Buttons,
           Inventory Grid Slots, & Floating Wrench Minimize
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local LP = Players.LocalPlayer
local GUI_NAME = "GrowtopiaFischUI"

-- ===========================================================================
-- ISI ASSET ID DARI GROWBLOX DI SINI (Kosongkan "" jika belum ada)
-- Contoh: wrench = "rbxassetid://1234567890"
-- ===========================================================================
local GROWBLOX_ICONS = {
    wrench    = "", -- Ikon tombol minimize & header
    worldLock = "", -- Ikon tab World / Teleport
    gems      = "", -- Ikon badge C$ / Gems
    rod       = "", -- Ikon Auto Cast
    bait      = "", -- Ikon Auto Shake
    fish      = "", -- Ikon Auto Reel
    boots     = "", -- Ikon Walk on Water
    vending   = "", -- Ikon Auto Sell
}

-- 1. Safe GUI Parent (Kompatibel Delta)
local function getGuiParent()
    local ok, hui = pcall(function() return gethui and gethui() end)
    if ok and hui then return hui end
    local okC, cg = pcall(function() return game:GetService("CoreGui") end)
    if okC and cg then return cg end
    return LP:WaitForChild("PlayerGui")
end

local GuiParent = getGuiParent()
if GuiParent:FindFirstChild(GUI_NAME) then GuiParent[GUI_NAME]:Destroy() end

-- Palet Warna Khas Growtopia
local C_BG_MAIN   = Color3.fromRGB(28, 82, 110)   -- Biru toska dialog klasik
local C_BG_DARK   = Color3.fromRGB(16, 48, 68)    -- Latar slot & console
local C_BORDER    = Color3.fromRGB(130, 218, 250) -- Garis tepi biru langit terang
local C_SLOT_LINE = Color3.fromRGB(82, 168, 205)
local C_WHITE     = Color3.fromRGB(255, 255, 255)
local C_GOLD      = Color3.fromRGB(255, 232, 95)
local C_CYAN_TXT  = Color3.fromRGB(145, 235, 255)
local C_BLACK     = Color3.fromRGB(12, 16, 20)

local FONT_MAIN   = Enum.Font.FredokaOne -- Paling dekat dengan font chunky Growtopia
local FONT_BODY   = Enum.Font.GothamBold

local T_POP       = TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local T_FAST      = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local Connections = {}

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = GUI_NAME
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = GuiParent

-- Helper: Outline Hitam Tebal pada Teks (Ciri Khas Growtopia)
local function addTextOutline(lbl, thickness)
    local s = Instance.new("UIStroke")
    s.Color = C_BLACK
    s.Thickness = thickness or 1.8
    s.LineJoinMode = Enum.LineJoinMode.Round
    s.Parent = lbl
    return s
end

-- Helper: Tombol Bevel 3D Khas Growtopia
local function makeGTButton(parent, text, size, topCol, botCol, textSize)
    local btn = Instance.new("TextButton")
    btn.Size = size
    btn.BackgroundColor3 = C_WHITE
    btn.Text = text
    btn.Font = FONT_MAIN
    btn.TextColor3 = C_WHITE
    btn.TextSize = textSize or 14
    btn.AutoButtonColor = false
    btn.Parent = parent

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 6)
    c.Parent = btn

    local s = Instance.new("UIStroke")
    s.Color = C_BLACK
    s.Thickness = 2
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = btn

    local grad = Instance.new("UIGradient")
    grad.Rotation = 90
    grad.Color = ColorSequence.new(topCol, botCol)
    grad.Parent = btn

    addTextOutline(btn, 1.5)

    -- Efek pencet (squish)
    local sc = Instance.new("UIScale")
    sc.Parent = btn
    btn.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
            TweenService:Create(sc, T_FAST, { Scale = 0.93 }):Play()
        end
    end)
    btn.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
            TweenService:Create(sc, T_FAST, { Scale = 1 }):Play()
        end
    end)

    return btn, grad
end

-- Helper: Render Ikon Growblox (Fallback ke huruf jika ID masih kosong)
local function makeIconBox(parent, iconKey, fallbackText, sizePx)
    local box = Instance.new("Frame")
    box.Size = UDim2.fromOffset(sizePx, sizePx)
    box.BackgroundColor3 = C_BG_DARK
    box.BackgroundTransparency = 0.15
    box.Parent = parent
    local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, 6) c.Parent = box
    local s = Instance.new("UIStroke") s.Color = C_SLOT_LINE s.Thickness = 1.5 s.Parent = box

    local assetId = GROWBLOX_ICONS[iconKey]
    if assetId and assetId ~= "" then
        local img = Instance.new("ImageLabel")
        img.Size = UDim2.fromScale(0.82, 0.82)
        img.AnchorPoint = Vector2.new(0.5, 0.5)
        img.Position = UDim2.fromScale(0.5, 0.5)
        img.BackgroundTransparency = 1
        img.ScaleType = Enum.ScaleType.Fit
        img.Image = assetId
        img.Parent = box
    else
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.fromScale(1, 1)
        lbl.BackgroundTransparency = 1
        lbl.Font = FONT_MAIN
        lbl.Text = fallbackText
        lbl.TextColor3 = C_GOLD
        lbl.TextSize = math.floor(sizePx * 0.45)
        lbl.Parent = box
        addTextOutline(lbl, 1.4)
    end
    return box
end

-- 2. Dialog Box Utama (Growtopia Window)
local MainFrame = Instance.new("Frame")
MainFrame.Name = "GTDialog"
MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
MainFrame.Size = UDim2.fromOffset(430, 295)
MainFrame.BackgroundColor3 = C_BG_MAIN
MainFrame.BackgroundTransparency = 0.12
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 10)
MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = C_BORDER
MainStroke.Thickness = 2.6
MainStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
MainStroke.Parent = MainFrame

local MainGrad = Instance.new("UIGradient")
MainGrad.Rotation = 90
MainGrad.Color = ColorSequence.new(Color3.fromRGB(45, 118, 152), Color3.fromRGB(20, 62, 86))
MainGrad.Parent = MainFrame

-- 3. Header Bar (Area Drag)
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 46)
Header.BackgroundColor3 = C_BG_DARK
Header.BackgroundTransparency = 0.45
Header.BorderSizePixel = 0
Header.Parent = MainFrame

local HeaderLine = Instance.new("Frame")
HeaderLine.Position = UDim2.new(0, 0, 1, -2)
HeaderLine.Size = UDim2.new(1, 0, 0, 2)
HeaderLine.BackgroundColor3 = C_BORDER
HeaderLine.BackgroundTransparency = 0.4
HeaderLine.BorderSizePixel = 0
HeaderLine.Parent = Header

local LogoBox = makeIconBox(Header, "wrench", "W", 30)
LogoBox.Position = UDim2.new(0, 10, 0.5, -15)

local TitleLbl = Instance.new("TextLabel")
TitleLbl.Position = UDim2.new(0, 48, 0, 5)
TitleLbl.Size = UDim2.new(0, 230, 0, 20)
TitleLbl.BackgroundTransparency = 1
TitleLbl.Font = FONT_MAIN
TitleLbl.Text = "GROWBLOX // FISCH MENU"
TitleLbl.TextColor3 = C_GOLD
TitleLbl.TextSize = 16
TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
TitleLbl.Parent = Header
addTextOutline(TitleLbl, 1.8)

local SubLbl = Instance.new("TextLabel")
SubLbl.Position = UDim2.new(0, 48, 0, 25)
SubLbl.Size = UDim2.new(0, 230, 0, 14)
SubLbl.BackgroundTransparency = 1
SubLbl.Font = FONT_BODY
SubLbl.Text = "World: MOOSEWOOD • Classic Dialog"
SubLbl.TextColor3 = C_CYAN_TXT
SubLbl.TextSize = 10
SubLbl.TextXAlignment = Enum.TextXAlignment.Left
SubLbl.Parent = Header
addTextOutline(SubLbl, 1.2)

local CloseBtn = makeGTButton(Header, "X", UDim2.fromOffset(30, 28),
    Color3.fromRGB(240, 85, 85), Color3.fromRGB(175, 40, 40), 14)
CloseBtn.AnchorPoint = Vector2.new(1, 0.5)
CloseBtn.Position = UDim2.new(1, -10, 0.5, 0)

local MinBtn = makeGTButton(Header, "-", UDim2.fromOffset(30, 28),
    Color3.fromRGB(255, 190, 55), Color3.fromRGB(210, 125, 20), 16)
MinBtn.AnchorPoint = Vector2.new(1, 0.5)
MinBtn.Position = UDim2.new(1, -46, 0.5, 0)

-- 4. Console Log Bar di Bagian Bawah (Gaya Chat Growtopia)
local ConsoleBar = Instance.new("Frame")
ConsoleBar.AnchorPoint = Vector2.new(0, 1)
ConsoleBar.Position = UDim2.new(0, 10, 1, -8)
ConsoleBar.Size = UDim2.new(1, -20, 0, 24)
ConsoleBar.BackgroundColor3 = C_BG_DARK
ConsoleBar.BackgroundTransparency = 0.25
ConsoleBar.Parent = MainFrame
local cc = Instance.new("UICorner") cc.CornerRadius = UDim.new(0, 5) cc.Parent = ConsoleBar
local cs = Instance.new("UIStroke") cs.Color = C_SLOT_LINE cs.Thickness = 1.2 cs.Parent = ConsoleBar

local ConsoleTxt = Instance.new("TextLabel")
ConsoleTxt.Position = UDim2.new(0, 8, 0, 0)
ConsoleTxt.Size = UDim2.new(1, -16, 1, 0)
ConsoleTxt.BackgroundTransparency = 1
ConsoleTxt.Font = FONT_BODY
ConsoleTxt.Text = "[System] Welcome back! Select a mod or backpack item."
ConsoleTxt.TextColor3 = C_GOLD
ConsoleTxt.TextSize = 11
ConsoleTxt.TextXAlignment = Enum.TextXAlignment.Left
ConsoleTxt.TextTruncate = Enum.TextTruncate.AtEnd
ConsoleTxt.Parent = ConsoleBar
addTextOutline(ConsoleTxt, 1.2)

local function logGT(msg)
    ConsoleTxt.Text = "[System] " .. msg
end

-- 5. Tab Bar (FISHING | BACKPACK | WORLD)
local TabHolder = Instance.new("Frame")
TabHolder.Position = UDim2.new(0, 10, 0, 52)
TabHolder.Size = UDim2.new(1, -20, 0, 28)
TabHolder.BackgroundTransparency = 1
TabHolder.Parent = MainFrame

local TabLayout = Instance.new("UIListLayout")
TabLayout.FillDirection = Enum.FillDirection.Horizontal
TabLayout.Padding = UDim.new(0, 6)
TabLayout.Parent = TabHolder

local PagesHolder = Instance.new("Frame")
PagesHolder.Position = UDim2.new(0, 10, 0, 86)
PagesHolder.Size = UDim2.new(1, -20, 1, -124)
PagesHolder.BackgroundColor3 = C_BG_DARK
PagesHolder.BackgroundTransparency = 0.45
PagesHolder.Parent = MainFrame
local phC = Instance.new("UICorner") phC.CornerRadius = UDim.new(0, 6) phC.Parent = PagesHolder
local phS = Instance.new("UIStroke") phS.Color = C_SLOT_LINE phS.Thickness = 1.4 phS.Parent = PagesHolder

local TabNames = { "FISHING", "BACKPACK", "WORLD" }
local Pages, TabGrads = {}, {}

for idx, name in ipairs(TabNames) do
    local pg = Instance.new("ScrollingFrame")
    pg.Size = UDim2.fromScale(1, 1)
    pg.BackgroundTransparency = 1
    pg.BorderSizePixel = 0
    pg.ScrollBarThickness = 4
    pg.ScrollBarImageColor3 = C_BORDER
    pg.CanvasSize = UDim2.new(0, 0, 0, 0)
    pg.AutomaticCanvasSize = Enum.AutomaticSize.Y
    pg.Visible = (idx == 1)
    pg.Parent = PagesHolder

    local pad = Instance.new("UIPadding")
    pad.PaddingTop = UDim.new(0, 8) pad.PaddingBottom = UDim.new(0, 8)
    pad.PaddingLeft = UDim.new(0, 8) pad.PaddingRight = UDim.new(0, 8)
    pad.Parent = pg

    Pages[name] = pg

    local isFirst = (idx == 1)
    local tBtn, tGrad = makeGTButton(
        TabHolder, name, UDim2.new(1/3, -4, 1, 0),
        isFirst and Color3.fromRGB(255, 195, 65) or Color3.fromRGB(65, 165, 220),
        isFirst and Color3.fromRGB(215, 130, 20) or Color3.fromRGB(35, 105, 155),
        12
    )
    TabGrads[name] = tGrad

    tBtn.MouseButton1Click:Connect(function()
        for pName, pFrame in pairs(Pages) do
            local active = (pName == name)
            pFrame.Visible = active
            TabGrads[pName].Color = active
                and ColorSequence.new(Color3.fromRGB(255, 195, 65), Color3.fromRGB(215, 130, 20))
                or  ColorSequence.new(Color3.fromRGB(65, 165, 220), Color3.fromRGB(35, 105, 155))
        end
    end)
end

-- 6. TAB 1: FISHING (Daftar Toggle Klasik Growtopia)
local FishList = Instance.new("UIListLayout")
FishList.Padding = UDim.new(0, 6)
FishList.Parent = Pages["FISHING"]

local function addGTToggle(iconKey, fallback, title, desc)
    local state = false
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 42)
    row.BackgroundColor3 = C_BG_MAIN
    row.BackgroundTransparency = 0.35
    row.Parent = Pages["FISHING"]
    local rc = Instance.new("UICorner") rc.CornerRadius = UDim.new(0, 6) rc.Parent = row
    local rs = Instance.new("UIStroke") rs.Color = C_SLOT_LINE rs.Thickness = 1.2 rs.Parent = row

    local ic = makeIconBox(row, iconKey, fallback, 30)
    ic.Position = UDim2.new(0, 6, 0.5, -15)

    local lbl = Instance.new("TextLabel")
    lbl.Position = UDim2.new(0, 44, 0, 5)
    lbl.Size = UDim2.new(1, -125, 0, 16)
    lbl.BackgroundTransparency = 1
    lbl.Font = FONT_MAIN
    lbl.Text = title
    lbl.TextColor3 = C_WHITE
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row
    addTextOutline(lbl, 1.4)

    local sub = Instance.new("TextLabel")
    sub.Position = UDim2.new(0, 44, 0, 22)
    sub.Size = UDim2.new(1, -125, 0, 14)
    sub.BackgroundTransparency = 1
    sub.Font = FONT_BODY
    sub.Text = desc
    sub.TextColor3 = C_CYAN_TXT
    sub.TextSize = 10
    sub.TextXAlignment = Enum.TextXAlignment.Left
    sub.Parent = row

    local btn, grad = makeGTButton(row, "OFF", UDim2.fromOffset(66, 26),
        Color3.fromRGB(235, 85, 85), Color3.fromRGB(175, 40, 40), 12)
    btn.AnchorPoint = Vector2.new(1, 0.5)
    btn.Position = UDim2.new(1, -8, 0.5, 0)

    btn.MouseButton1Click:Connect(function()
        state = not state
        btn.Text = state and "ON" or "OFF"
        grad.Color = state
            and ColorSequence.new(Color3.fromRGB(115, 225, 75), Color3.fromRGB(60, 160, 35))
            or  ColorSequence.new(Color3.fromRGB(235, 85, 85), Color3.fromRGB(175, 40, 40))
        logGT(title .. " set to " .. (state and "ENABLED" or "DISABLED"))
    end)
end

addGTToggle("rod",     "R", "Auto Cast",     "Automatically throw fishing rod")
addGTToggle("bait",    "S", "Auto Shake",    "Instant shake bite handler")
addGTToggle("fish",    "F", "Auto Reel",     "Auto catch with perfect bar")
addGTToggle("boots",   "B", "Walk on Water", "Solid surface across ocean")
addGTToggle("vending", "$", "Auto Sell",     "Sell caught fish automatically")

-- 7. TAB 2: BACKPACK (Grid Slot ala Inventory Growtopia)
local GridLayout = Instance.new("UIGridLayout")
GridLayout.CellSize = UDim2.fromOffset(72, 72)
GridLayout.CellPadding = UDim2.fromOffset(8, 8)
GridLayout.Parent = Pages["BACKPACK"]

local BackpackItems = {
    { key = "worldLock", fb = "WL",  name = "World Lock",  qty = "1" },
    { key = "gems",      fb = "GEM", name = "Gems Pack",   qty = "999" },
    { key = "rod",       fb = "ROD", name = "Mythic Rod",  qty = "1" },
    { key = "bait",      fb = "BT",  name = "Super Bait",  qty = "200" },
    { key = "fish",      fb = "FSH", name = "Secret Fish", qty = "5" },
    { key = "boots",     fb = "AIR", name = "Air Robins",  qty = "1" },
    { key = "vending",   fb = "VND", name = "Vending",     qty = "12" },
    { key = "wrench",    fb = "WR",  name = "Wrench",      qty = "1" },
}

local SelectedStroke = nil
for _, item in ipairs(BackpackItems) do
    local slot = Instance.new("TextButton")
    slot.BackgroundColor3 = C_BG_MAIN
    slot.BackgroundTransparency = 0.25
    slot.Text = ""
    slot.AutoButtonColor = false
    slot.Parent = Pages["BACKPACK"]
    local sc = Instance.new("UICorner") sc.CornerRadius = UDim.new(0, 7) sc.Parent = slot
    local ss = Instance.new("UIStroke") ss.Color = C_SLOT_LINE ss.Thickness = 1.6 ss.Parent = slot

    local ic = makeIconBox(slot, item.key, item.fb, 38)
    ic.AnchorPoint = Vector2.new(0.5, 0)
    ic.Position = UDim2.new(0.5, 0, 0, 6)

    local nameLbl = Instance.new("TextLabel")
    nameLbl.Position = UDim2.new(0, 2, 1, -22)
    nameLbl.Size = UDim2.new(1, -4, 0, 18)
    nameLbl.BackgroundTransparency = 1
    nameLbl.Font = FONT_BODY
    nameLbl.Text = item.name
    nameLbl.TextColor3 = C_WHITE
    nameLbl.TextSize = 9
    nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
    nameLbl.Parent = slot
    addTextOutline(nameLbl, 1.1)

    local qtyLbl = Instance.new("TextLabel")
    qtyLbl.AnchorPoint = Vector2.new(1, 0)
    qtyLbl.Position = UDim2.new(1, -4, 0, 2)
    qtyLbl.Size = UDim2.fromOffset(30, 14)
    qtyLbl.BackgroundTransparency = 1
    qtyLbl.Font = FONT_MAIN
    qtyLbl.Text = item.qty
    qtyLbl.TextColor3 = C_GOLD
    qtyLbl.TextSize = 10
    qtyLbl.TextXAlignment = Enum.TextXAlignment.Right
    qtyLbl.Parent = slot
    addTextOutline(qtyLbl, 1.2)

    slot.MouseButton1Click:Connect(function()
        if SelectedStroke then SelectedStroke.Color = C_SLOT_LINE SelectedStroke.Thickness = 1.6 end
        ss.Color = C_GOLD
        ss.Thickness = 2.4
        SelectedStroke = ss
        logGT("Equipped item: " .. item.name .. " (x" .. item.qty .. ")")
    end)
end

-- 8. TAB 3: WORLD (Input Gaya Enter World Growtopia)
local WorldList = Instance.new("UIListLayout")
WorldList.Padding = UDim.new(0, 10)
WorldList.HorizontalAlignment = Enum.HorizontalAlignment.Center
WorldList.Parent = Pages["WORLD"]

local WorldPrompt = Instance.new("TextLabel")
WorldPrompt.Size = UDim2.new(1, 0, 0, 20)
WorldPrompt.BackgroundTransparency = 1
WorldPrompt.Font = FONT_MAIN
WorldPrompt.Text = "ENTER WORLD / ISLAND NAME:"
WorldPrompt.TextColor3 = C_GOLD
WorldPrompt.TextSize = 13
WorldPrompt.Parent = Pages["WORLD"]
addTextOutline(WorldPrompt, 1.5)

local WorldInput = Instance.new("TextBox")
WorldInput.Size = UDim2.new(0.85, 0, 0, 34)
WorldInput.BackgroundColor3 = Color3.fromRGB(12, 34, 48)
WorldInput.Font = FONT_MAIN
WorldInput.Text = ""
WorldInput.PlaceholderText = "e.g. MOOSEWOOD, ROSLIT..."
WorldInput.PlaceholderColor3 = Color3.fromRGB(115, 165, 190)
WorldInput.TextColor3 = C_WHITE
WorldInput.TextSize = 14
WorldInput.ClearTextOnFocus = false
WorldInput.Parent = Pages["WORLD"]
local wic = Instance.new("UICorner") wic.CornerRadius = UDim.new(0, 6) wic.Parent = WorldInput
local wis = Instance.new("UIStroke") wis.Color = C_BORDER wis.Thickness = 1.8 wis.Parent = WorldInput

local EnterWorldBtn = makeGTButton(Pages["WORLD"], "ENTER WORLD", UDim2.new(0.55, 0, 0, 34),
    Color3.fromRGB(115, 225, 75), Color3.fromRGB(60, 160, 35), 14)

EnterWorldBtn.MouseButton1Click:Connect(function()
    local target = (WorldInput.Text ~= "" and WorldInput.Text:upper()) or "MOOSEWOOD"
    SubLbl.Text = "World: " .. target .. " • Classic Dialog"
    logGT("Entering world [" .. target .. "]... (Dummy Preview)")
end)

-- 9. Floating Minimize Button (Ikon Wrench Kotak Growtopia)
local MiniBtn = Instance.new("TextButton")
MiniBtn.Name = "GTMiniWrench"
MiniBtn.AnchorPoint = Vector2.new(0.5, 0.5)
MiniBtn.Position = UDim2.new(0, 56, 0.5, 0)
MiniBtn.Size = UDim2.fromOffset(50, 50)
MiniBtn.BackgroundColor3 = C_BG_MAIN
MiniBtn.BackgroundTransparency = 0.12
MiniBtn.Text = ""
MiniBtn.AutoButtonColor = false
MiniBtn.Visible = false
MiniBtn.Parent = ScreenGui
local mbC = Instance.new("UICorner") mbC.CornerRadius = UDim.new(0, 10) mbC.Parent = MiniBtn
local mbS = Instance.new("UIStroke") mbS.Color = C_BORDER mbS.Thickness = 2.4 mbS.Parent = MiniBtn

local MiniIcon = makeIconBox(MiniBtn, "wrench", "GT", 36)
MiniIcon.AnchorPoint = Vector2.new(0.5, 0.5)
MiniIcon.Position = UDim2.fromScale(0.5, 0.5)

local function setMinimized(state)
    MainFrame.Visible = not state
    MiniBtn.Visible = state
    if not state then
        MainFrame.Size = UDim2.fromOffset(360, 240)
        TweenService:Create(MainFrame, T_POP, { Size = UDim2.fromOffset(430, 295) }):Play()
    end
end

MinBtn.MouseButton1Click:Connect(function() setMinimized(true) end)

-- 10. Drag Halus (Header & Mini Wrench)
local function enableDrag(handle, target, onTap)
    local dragging, dragStart, startPos, moved = false, nil, nil, 0
    handle.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging, moved = true, 0
            dragStart, startPos = inp.Position, target.Position
        end
    end)
    table.insert(Connections, UserInputService.InputChanged:Connect(function(inp)
        if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
            local d = inp.Position - dragStart
            moved = math.abs(d.X) + math.abs(d.Y)
            target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end))
    table.insert(Connections, UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            if dragging and moved < 6 and onTap then onTap() end
            dragging = false
        end
    end))
end

enableDrag(Header, MainFrame)
enableDrag(MiniBtn, MiniBtn, function() setMinimized(false) end)

-- Close & Cleanup
CloseBtn.MouseButton1Click:Connect(function()
    for _, c in ipairs(Connections) do if c.Connected then c:Disconnect() end end
    ScreenGui:Destroy()
end)

-- Pop-in Awal
MainFrame.Size = UDim2.fromOffset(350, 230)
TweenService:Create(MainFrame, T_POP, { Size = UDim2.fromOffset(430, 295) }):Play()
