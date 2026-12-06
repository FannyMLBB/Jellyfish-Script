--[[
    Fake Roblox Disconnected Popup (Error Code: 267 - Troll)
    Kompatibel: Delta Executor (Mobile Portrait/Landscape & PC)
    Fitur: Global Blur + Darkened Screen Overlay + Authentic Roblox Error UI
]]

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")

local LP = Players.LocalPlayer
local GUI_NAME = "FakeDisconnect267"
local BLUR_NAME = "FakeDisconnectBlur"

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
if Lighting:FindFirstChild(BLUR_NAME) then Lighting[BLUR_NAME]:Destroy() end

-- 2. Global Blur
local Blur = Instance.new("BlurEffect")
Blur.Name = BLUR_NAME
Blur.Size = 0
Blur.Enabled = true
Blur.Parent = Lighting
TweenService:Create(Blur, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = 20 }):Play()

-- 3. ScreenGui & Darkened Overlay (Layar Gelap Penuh)
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = GUI_NAME
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.DisplayOrder = 999999
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = GuiParent

local DimOverlay = Instance.new("Frame")
DimOverlay.Name = "DimOverlay"
DimOverlay.Size = UDim2.fromScale(1, 1)
DimOverlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
DimOverlay.BackgroundTransparency = 1
DimOverlay.BorderSizePixel = 0
DimOverlay.Active = true -- Memblokir klik ke game di belakangnya
DimOverlay.Parent = ScreenGui
TweenService:Create(DimOverlay, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 0.45 }):Play()

-- 4. Kotak Dialog Roblox Classic (#393B3D)
local Prompt = Instance.new("Frame")
Prompt.Name = "ErrorPrompt"
Prompt.AnchorPoint = Vector2.new(0.5, 0.5)
Prompt.Position = UDim2.fromScale(0.5, 0.5)
Prompt.Size = UDim2.new(0.92, 0, 0, 0)
Prompt.AutomaticSize = Enum.AutomaticSize.Y
Prompt.BackgroundColor3 = Color3.fromRGB(57, 59, 61)
Prompt.BorderSizePixel = 0
Prompt.Parent = DimOverlay

local SizeConstraint = Instance.new("UISizeConstraint")
SizeConstraint.MaxSize = Vector2.new(400, 999)
SizeConstraint.Parent = Prompt

local PromptCorner = Instance.new("UICorner")
PromptCorner.CornerRadius = UDim.new(0, 10)
PromptCorner.Parent = Prompt

local PromptLayout = Instance.new("UIListLayout")
PromptLayout.FillDirection = Enum.FillDirection.Vertical
PromptLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
PromptLayout.SortOrder = Enum.SortOrder.LayoutOrder
PromptLayout.Parent = Prompt

-- Header: "Disconnected"
local TitleBox = Instance.new("Frame")
TitleBox.Size = UDim2.new(1, 0, 0, 50)
TitleBox.BackgroundTransparency = 1
TitleBox.LayoutOrder = 1
TitleBox.Parent = Prompt

local TitleLbl = Instance.new("TextLabel")
TitleLbl.Size = UDim2.fromScale(1, 1)
TitleLbl.BackgroundTransparency = 1
TitleLbl.Font = Enum.Font.SourceSansBold
TitleLbl.Text = "Disconnected"
TitleLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleLbl.TextSize = 23
TitleLbl.Parent = TitleBox

-- Garis Pemisah Tipis
local Divider = Instance.new("Frame")
Divider.Size = UDim2.new(1, -24, 0, 1)
Divider.BackgroundColor3 = Color3.fromRGB(189, 190, 190)
Divider.BackgroundTransparency = 0.45
Divider.BorderSizePixel = 0
Divider.LayoutOrder = 2
Divider.Parent = Prompt

-- Isi Pesan Error (Sesuai Screenshot)
local BodyBox = Instance.new("Frame")
BodyBox.Size = UDim2.new(1, 0, 0, 0)
BodyBox.AutomaticSize = Enum.AutomaticSize.Y
BodyBox.BackgroundTransparency = 1
BodyBox.LayoutOrder = 3
BodyBox.Parent = Prompt

local BodyPad = Instance.new("UIPadding")
BodyPad.PaddingTop = UDim.new(0, 18)
BodyPad.PaddingBottom = UDim.new(0, 20)
BodyPad.PaddingLeft = UDim.new(0, 20)
BodyPad.PaddingRight = UDim.new(0, 20)
BodyPad.Parent = BodyBox

local MsgLbl = Instance.new("TextLabel")
MsgLbl.Size = UDim2.new(1, 0, 0, 0)
MsgLbl.AutomaticSize = Enum.AutomaticSize.Y
MsgLbl.BackgroundTransparency = 1
MsgLbl.Font = Enum.Font.SourceSans
MsgLbl.Text = "You have been kicked by this experience or its moderators. Moderation message:\n\nYou have been banned by our anticheat for repeated violations.\n\nIf you believe this was a mistake, you may submit an appeal for review.\n(Error Code: 267)"
MsgLbl.TextColor3 = Color3.fromRGB(189, 190, 190)
MsgLbl.TextSize = 18
MsgLbl.TextWrapped = true
MsgLbl.TextXAlignment = Enum.TextXAlignment.Center
MsgLbl.TextYAlignment = Enum.TextYAlignment.Center
MsgLbl.Parent = BodyBox

-- Area Tombol "Leave"
local BtnBox = Instance.new("Frame")
BtnBox.Size = UDim2.new(1, 0, 0, 56)
BtnBox.BackgroundTransparency = 1
BtnBox.LayoutOrder = 4
BtnBox.Parent = Prompt

local BtnPad = Instance.new("UIPadding")
BtnPad.PaddingBottom = UDim.new(0, 16)
BtnPad.PaddingLeft = UDim.new(0, 16)
BtnPad.PaddingRight = UDim.new(0, 16)
BtnPad.Parent = BtnBox

local LeaveBtn = Instance.new("TextButton")
LeaveBtn.Size = UDim2.new(1, 0, 1, 0)
LeaveBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
LeaveBtn.Font = Enum.Font.SourceSansSemibold
LeaveBtn.Text = "Leave"
LeaveBtn.TextColor3 = Color3.fromRGB(57, 59, 61)
LeaveBtn.TextSize = 19
LeaveBtn.AutoButtonColor = false
LeaveBtn.Parent = BtnBox

local BtnCorner = Instance.new("UICorner")
BtnCorner.CornerRadius = UDim.new(0, 8)
BtnCorner.Parent = LeaveBtn

-- Efek Pencet & Aksi Saat Tombol "Leave" Ditekan (Menutup Prank & Hapus Blur)
LeaveBtn.MouseButton1Down:Connect(function()
    LeaveBtn.BackgroundColor3 = Color3.fromRGB(220, 222, 224)
end)

LeaveBtn.MouseButton1Up:Connect(function()
    LeaveBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
end)

LeaveBtn.MouseButton1Click:Connect(function()
    -- Ganti bagian ini jika ingin keluar game beneran: game:Shutdown()
    local fadeBlur = TweenService:Create(Blur, TweenInfo.new(0.2), { Size = 0 })
    local fadeDim  = TweenService:Create(DimOverlay, TweenInfo.new(0.2), { BackgroundTransparency = 1 })
    Prompt.Visible = false
    fadeBlur:Play()
    fadeDim:Play()
    fadeDim.Completed:Connect(function()
        Blur:Destroy()
        ScreenGui:Destroy()
    end)
end)
