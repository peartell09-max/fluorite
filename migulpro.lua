--[[
    MIGUL PRO - BOUNTY HUNTER V1.0
    Optimized for Delta VNG Mobile
    Language: Vietnamese
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VirtualInputManager = game:GetService("VirtualInputManager")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local Mouse = LocalPlayer:GetMouse()

-- Xóa UI cũ nếu chạy lại script
if game.CoreGui:FindFirstChild("MigulProUI") then
    game.CoreGui.MigulProUI:Destroy()
end

-- Cấu hình mặc định
local DefaultConfig = {
    -- ESP
    ESP_Enabled = false,
    ESP_Name = true,
    ESP_Level = true,
    ESP_Bounty = true,
    ESP_Health = true,
    ESP_Distance = true,
    ESP_Box = false,
    ESP_Line = false,
    ESP_Counter = true,
    -- AIM
    Aim_Enabled = false,
    Aim_Melee = true,
    Aim_Sword = true,
    Aim_Fruit = true,
    Aim_Gun = true,
    Aim_Lock = false,
    FOV_Visible = false,
    FOV_Radius = 120,
    -- AUTO
    Auto_Ken = false,
    Auto_Buso = false,
    Auto_V4 = false,
    -- SETTINGS
    DarkMode = true,
    MenuScale = 1.0,
    MenuTransparency = 0.05
}

local Config = {}
for k, v in pairs(DefaultConfig) do Config[k] = v end

-- Bảng màu iOS (Sáng & Tối)
local Themes = {
    Dark = {
        Bg = Color3.fromRGB(22, 24, 29),
        Sidebar = Color3.fromRGB(28, 31, 38),
        Card = Color3.fromRGB(34, 38, 46),
        Text = Color3.fromRGB(245, 247, 250),
        SubText = Color3.fromRGB(150, 158, 172),
        Accent = Color3.fromRGB(10, 132, 255), -- iOS Blue
        ToggleOff = Color3.fromRGB(58, 62, 72),
        Border = Color3.fromRGB(55, 60, 72)
    },
    Light = {
        Bg = Color3.fromRGB(242, 242, 247), -- iOS Light Gray
        Sidebar = Color3.fromRGB(255, 255, 255),
        Card = Color3.fromRGB(255, 255, 255),
        Text = Color3.fromRGB(28, 28, 30),
        SubText = Color3.fromRGB(110, 110, 115),
        Accent = Color3.fromRGB(0, 122, 255),
        ToggleOff = Color3.fromRGB(209, 209, 214),
        Border = Color3.fromRGB(215, 215, 220)
    }
}

-- Khởi tạo ScreenGui
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "MigulProUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() ScreenGui.Parent = game.CoreGui end)
if not ScreenGui.Parent then ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

-- Hàm hỗ trợ kéo thả mượt mà cho điện thoại (Touch + Mouse)
local function MakeDraggable(guiObject, dragHandle)
    local dragging, dragInput, dragStart, startPos
    dragHandle = dragHandle or guiObject

    dragHandle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = guiObject.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    dragHandle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            guiObject.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)
end

-- ==========================================
-- 1. LOGO THU NHỎ (48x48 px)
-- ==========================================
local MiniLogo = Instance.new("TextButton")
MiniLogo.Name = "MiniLogo"
MiniLogo.Size = UDim2.new(0, 48, 0, 48)
MiniLogo.Position = UDim2.new(0.08, 0, 0.25, 0)
MiniLogo.BackgroundColor3 = Color3.fromRGB(12, 22, 38) -- Nền đen xanh
MiniLogo.Text = "migul"
MiniLogo.TextColor3 = Color3.fromRGB(255, 255, 255)
MiniLogo.Font = Enum.Font.GothamBoldItalic -- Chữ in nghiêng
MiniLogo.TextSize = 14
MiniLogo.Visible = false
MiniLogo.AutoButtonColor = false
MiniLogo.Parent = ScreenGui

local LogoCorner = Instance.new("UICorner")
LogoCorner.CornerRadius = UDim.new(1, 0) -- Hình tròn
LogoCorner.Parent = MiniLogo

local LogoStroke = Instance.new("UIStroke")
LogoStroke.Color = Color3.fromRGB(90, 175, 255) -- Viền sáng nhẹ
LogoStroke.Thickness = 1.8
LogoStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
LogoStroke.Parent = MiniLogo

MakeDraggable(MiniLogo)

-- ==========================================
-- 2. KHUNG MENU CHÍNH (PHONG CÁCH iOS)
-- ==========================================
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 440, 0, 290)
MainFrame.Position = UDim2.new(0.5, -220, 0.5, -145)
MainFrame.BackgroundColor3 = Themes.Dark.Bg
MainFrame.BackgroundTransparency = Config.MenuTransparency
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui

local UIScale = Instance.new("UIScale")
UIScale.Scale = Config.MenuScale
UIScale.Parent = MainFrame

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 18)
MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Themes.Dark.Border
MainStroke.Thickness = 1.2
MainStroke.Parent = MainFrame

-- Thanh tiêu đề (Header)
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 44)
Header.BackgroundTransparency = 1
Header.Parent = MainFrame
MakeDraggable(MainFrame, Header)

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(0, 120, 0, 22)
TitleLabel.Position = UDim2.new(0, 16, 0, 6)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "migul pro"
TitleLabel.Font = Enum.Font.GothamBoldItalic
TitleLabel.TextSize = 17
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.TextColor3 = Themes.Dark.Text
TitleLabel.Parent = Header

local SubTitleLabel = Instance.new("TextLabel")
SubTitleLabel.Size = UDim2.new(0, 180, 0, 14)
SubTitleLabel.Position = UDim2.new(0, 16, 0, 26)
SubTitleLabel.BackgroundTransparency = 1
SubTitleLabel.Text = "BOUNTY HUNTER • V1.0"
SubTitleLabel.Font = Enum.Font.GothamSemibold
SubTitleLabel.TextSize = 10
SubTitleLabel.TextXAlignment = Enum.TextXAlignment.Left
SubTitleLabel.TextColor3 = Themes.Dark.Accent
SubTitleLabel.Parent = Header

-- Nút thu nhỏ góc trên bên phải
local MinimizeBtn = Instance.new("TextButton")
MinimizeBtn.Size = UDim2.new(0, 28, 0, 28)
MinimizeBtn.Position = UDim2.new(1, -40, 0, 8)
MinimizeBtn.BackgroundColor3 = Themes.Dark.Card
MinimizeBtn.Text = "–"
MinimizeBtn.Font = Enum.Font.GothamBold
MinimizeBtn.TextSize = 16
MinimizeBtn.TextColor3 = Themes.Dark.Text
MinimizeBtn.Parent = Header

local MinCorner = Instance.new("UICorner")
MinCorner.CornerRadius = UDim.new(1, 0)
MinCorner.Parent = MinimizeBtn

-- Hiệu ứng thu nhỏ & mở rộng trong 0.25 giây
local OriginalSize = MainFrame.Size
MinimizeBtn.MouseButton1Click:Connect(function()
    local tweenOut = TweenService:Create(MainFrame, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
        Size = UDim2.new(0, 0, 0, 0),
        BackgroundTransparency = 1
    })
    tweenOut:Play()
    tweenOut.Completed:Connect(function()
        MainFrame.Visible = false
        MiniLogo.Size = UDim2.new(0, 0, 0, 0)
        MiniLogo.Visible = true
        TweenService:Create(MiniLogo, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Size = UDim2.new(0, 48, 0, 48)
        }):Play()
    end)
end)

MiniLogo.MouseButton1Click:Connect(function()
    local tweenLogoOut = TweenService:Create(MiniLogo, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
        Size = UDim2.new(0, 0, 0, 0)
    })
    tweenLogoOut:Play()
    tweenLogoOut.Completed:Connect(function()
        MiniLogo.Visible = false
        MainFrame.Visible = true
        TweenService:Create(MainFrame, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
            Size = OriginalSize,
            BackgroundTransparency = Config.MenuTransparency
        }):Play()
    end)
end)

-- Thanh điều hướng Tab bên trái
local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0, 95, 1, -72)
Sidebar.Position = UDim2.new(0, 12, 0, 48)
Sidebar.BackgroundColor3 = Themes.Dark.Sidebar
Sidebar.Parent = MainFrame

local SidebarCorner = Instance.new("UICorner")
SidebarCorner.CornerRadius = UDim.new(0, 14)
SidebarCorner.Parent = Sidebar

local SidebarLayout = Instance.new("UIListLayout")
SidebarLayout.Padding = UDim.new(0, 6)
SidebarLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
SidebarLayout.VerticalAlignment = Enum.VerticalAlignment.Top
SidebarLayout.Parent = Sidebar

local SidebarPad = Instance.new("UIPadding")
SidebarPad.PaddingTop = UDim.new(0, 8)
SidebarPad.Parent = Sidebar

-- Khung chứa nội dung bên phải
local ContentHolder = Instance.new("Frame")
ContentHolder.Size = UDim2.new(1, -125, 1, -72)
ContentHolder.Position = UDim2.new(0, 113, 0, 48)
ContentHolder.BackgroundTransparency = 1
ContentHolder.Parent = MainFrame

-- Footer
local FooterLabel = Instance.new("TextLabel")
FooterLabel.Size = UDim2.new(1, 0, 0, 18)
FooterLabel.Position = UDim2.new(0, 0, 1, -20)
FooterLabel.BackgroundTransparency = 1
FooterLabel.Text = "MIGUL PRO • PREMIUM UI"
FooterLabel.Font = Enum.Font.GothamMedium
FooterLabel.TextSize = 10
FooterLabel.TextColor3 = Themes.Dark.SubText
FooterLabel.Parent = MainFrame

-- Lưu trữ các UI elements để đổi Theme (Sáng/Tối) và Reset
local ThemeObjects = {}
local ControlUpdaters = {}

local function ApplyTheme()
    local t = Config.DarkMode and Themes.Dark or Themes.Light
    MainFrame.BackgroundColor3 = t.Bg
    MainFrame.BackgroundTransparency = Config.MenuTransparency
    MainStroke.Color = t.Border
    Sidebar.BackgroundColor3 = t.Sidebar
    TitleLabel.TextColor3 = t.Text
    SubTitleLabel.TextColor3 = t.Accent
    MinimizeBtn.BackgroundColor3 = t.Card
    MinimizeBtn.TextColor3 = t.Text
    FooterLabel.TextColor3 = t.SubText

    for _, item in ipairs(ThemeObjects) do
        if item.Type == "Card" then
            item.Obj.BackgroundColor3 = t.Card
        elseif item.Type == "Text" then
            item.Obj.TextColor3 = t.Text
        elseif item.Type == "SubText" then
            item.Obj.TextColor3 = t.SubText
        end
    end
    for _, updater in pairs(ControlUpdaters) do
        updater()
    end
end

-- ==========================================
-- HỆ THỐNG TẠO TAB & NÚT BẬT/TẮT iOS
-- ==========================================
local Tabs = {}
local TabButtons = {}

local function CreateTab(name, iconText)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 82, 0, 38)
    btn.BackgroundColor3 = Themes.Dark.Accent
    btn.BackgroundTransparency = 1
    btn.Text = iconText .. " " .. name
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 12
    btn.TextColor3 = Themes.Dark.SubText
    btn.Parent = Sidebar

    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 10)
    btnCorner.Parent = btn

    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 2
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.Visible = false
    page.Parent = ContentHolder

    local pageLayout = Instance.new("UIListLayout")
    pageLayout.Padding = UDim.new(0, 7)
    pageLayout.Parent = page

    local pagePad = Instance.new("UIPadding")
    pagePad.PaddingRight = UDim.new(0, 4)
    pagePad.PaddingBottom = UDim.new(0, 6)
    pagePad.Parent = page

    Tabs[name] = page
    TabButtons[name] = btn

    btn.MouseButton1Click:Connect(function()
        local t = Config.DarkMode and Themes.Dark or Themes.Light
        for tName, tPage in pairs(Tabs) do
            tPage.Visible = (tName == name)
            local tBtn = TabButtons[tName]
            if tName == name then
                TweenService:Create(tBtn, TweenInfo.new(0.2), {BackgroundTransparency = 0, TextColor3 = Color3.new(1,1,1)}):Play()
                tBtn.BackgroundColor3 = t.Accent
            else
                TweenService:Create(tBtn, TweenInfo.new(0.2), {BackgroundTransparency = 1, TextColor3 = t.SubText}):Play()
            end
        end
    end)

    return page
end

-- Hàm tạo Section Header
local function AddSection(page, title)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 0, 18)
    lbl.BackgroundTransparency = 1
    lbl.Text = string.upper(title)
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 11
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextColor3 = Themes.Dark.SubText
    lbl.Parent = page
    table.insert(ThemeObjects, {Type = "SubText", Obj = lbl})
end

-- Hàm tạo Toggle Switch phong cách iOS
local function AddToggle(page, labelText, configKey, callback)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, 0, 0, 38)
    card.BackgroundColor3 = Themes.Dark.Card
    card.Parent = page
    table.insert(ThemeObjects, {Type = "Card", Obj = card})

    local cCorner = Instance.new("UICorner")
    cCorner.CornerRadius = UDim.new(0, 12)
    cCorner.Parent = card

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -65, 1, 0)
    lbl.Position = UDim2.new(0, 12, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = labelText
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextColor3 = Themes.Dark.Text
    lbl.Parent = card
    table.insert(ThemeObjects, {Type = "Text", Obj = lbl})

    local switchBg = Instance.new("TextButton")
    switchBg.Size = UDim2.new(0, 44, 0, 24)
    switchBg.Position = UDim2.new(1, -54, 0.5, -12)
    switchBg.BackgroundColor3 = Themes.Dark.ToggleOff
    switchBg.Text = ""
    switchBg.AutoButtonColor = false
    switchBg.Parent = card

    local sCorner = Instance.new("UICorner")
    sCorner.CornerRadius = UDim.new(1, 0)
    sCorner.Parent = switchBg

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 20, 0, 20)
    knob.Position = UDim2.new(0, 2, 0.5, -10)
    knob.BackgroundColor3 = Color3.new(1, 1, 1)
    knob.Parent = switchBg

    local kCorner = Instance.new("UICorner")
    kCorner.CornerRadius = UDim.new(1, 0)
    kCorner.Parent = knob

    local function UpdateVisual()
        local t = Config.DarkMode and Themes.Dark or Themes.Light
        local state = Config[configKey]
        TweenService:Create(switchBg, TweenInfo.new(0.2), {
            BackgroundColor3 = state and t.Accent or t.ToggleOff
        }):Play()
        TweenService:Create(knob, TweenInfo.new(0.2), {
            Position = state and UDim2.new(1, -22, 0.5, -10) or UDim2.new(0, 2, 0.5, -10)
        }):Play()
    end

    ControlUpdaters[configKey] = UpdateVisual
    UpdateVisual()

    switchBg.MouseButton1Click:Connect(function()
        Config[configKey] = not Config[configKey]
        UpdateVisual()
        if callback then callback(Config[configKey]) end
    end)
end

-- Hàm tạo Slider tối ưu cho màn hình cảm ứng điện thoại
local function AddSlider(page, labelText, configKey, minVal, maxVal, isFloat, callback)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, 0, 0, 52)
    card.BackgroundColor3 = Themes.Dark.Card
    card.Parent = page
    table.insert(ThemeObjects, {Type = "Card", Obj = card})

    local cCorner = Instance.new("UICorner")
    cCorner.CornerRadius = UDim.new(0, 12)
    cCorner.Parent = card

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0.7, 0, 0, 22)
    lbl.Position = UDim2.new(0, 12, 0, 4)
    lbl.BackgroundTransparency = 1
    lbl.Text = labelText
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextColor3 = Themes.Dark.Text
    lbl.Parent = card
    table.insert(ThemeObjects, {Type = "Text", Obj = lbl})

    local valLbl = Instance.new("TextLabel")
    valLbl.Size = UDim2.new(0.3, -12, 0, 22)
    valLbl.Position = UDim2.new(0.7, 0, 0, 4)
    valLbl.BackgroundTransparency = 1
    valLbl.Font = Enum.Font.GothamBold
    valLbl.TextSize = 12
    valLbl.TextXAlignment = Enum.TextXAlignment.Right
    valLbl.TextColor3 = Themes.Dark.Accent
    valLbl.Parent = card

    local track = Instance.new("TextButton")
    track.Size = UDim2.new(1, -24, 0, 6)
    track.Position = UDim2.new(0, 12, 0, 34)
    track.BackgroundColor3 = Themes.Dark.ToggleOff
    track.Text = ""
    track.AutoButtonColor = false
    track.Parent = card

    local tCorner = Instance.new("UICorner")
    tCorner.CornerRadius = UDim.new(1, 0)
    tCorner.Parent = track

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(0.5, 0, 1, 0)
    fill.BackgroundColor3 = Themes.Dark.Accent
    fill.Parent = track

    local fCorner = Instance.new("UICorner")
    fCorner.CornerRadius = UDim.new(1, 0)
    fCorner.Parent = fill

    local function UpdateSliderVisual()
        local t = Config.DarkMode and Themes.Dark or Themes.Light
        local pct = math.clamp((Config[configKey] - minVal) / (maxVal - minVal), 0, 1)
        fill.Size = UDim2.new(pct, 0, 1, 0)
        fill.BackgroundColor3 = t.Accent
        valLbl.TextColor3 = t.Accent
        track.BackgroundColor3 = t.ToggleOff
        if isFloat then
            valLbl.Text = string.format("%.2f", Config[configKey])
        else
            valLbl.Text = tostring(math.floor(Config[configKey]))
        end
    end

    ControlUpdaters[configKey] = UpdateSliderVisual
    UpdateSliderVisual()

    local sliding = false
    local function SetFromInput(input)
        local pct = math.clamp((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
        local raw = minVal + (maxVal - minVal) * pct
        Config[configKey] = isFloat and (math.floor(raw * 100) / 100) or math.floor(raw)
        UpdateSliderVisual()
        if callback then callback(Config[configKey]) end
    end

    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            sliding = true
            SetFromInput(input)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            SetFromInput(input)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            sliding = false
        end
    end)
end

-- Hàm tạo nút bấm hành động
local function AddButton(page, labelText, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 38)
    btn.BackgroundColor3 = Themes.Dark.Accent
    btn.Text = labelText
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 13
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.Parent = page

    local bCorner = Instance.new("UICorner")
    bCorner.CornerRadius = UDim.new(0, 12)
    bCorner.Parent = btn

    btn.MouseButton1Click:Connect(callback)
end

-- ==========================================
-- 3. KHỞI TẠO CÁC TAB & TÍNH NĂNG
-- ==========================================
local TabESP = CreateTab("ESP", "👁️")
local TabAIM = CreateTab("AIM", "🎯")
local TabAUTO = CreateTab("AUTO", "⚡")
local TabSET = CreateTab("CÀI ĐẶT", "⚙️")

-- Tab ESP – Định vị đối thủ
AddSection(TabESP, "ĐỊNH VỊ")
AddToggle(TabESP, "Bật ESP", "ESP_Enabled")
AddToggle(TabESP, "Hiện tên", "ESP_Name")
AddToggle(TabESP, "Hiện Level", "ESP_Level")
AddToggle(TabESP, "Hiện Bounty", "ESP_Bounty")
AddToggle(TabESP, "Hiện máu", "ESP_Health")
AddToggle(TabESP, "Hiện khoảng cách", "ESP_Distance")
AddToggle(TabESP, "Khung đối thủ", "ESP_Box")
AddToggle(TabESP, "Đường định vị", "ESP_Line")
AddToggle(TabESP, "Đếm đối thủ", "ESP_Counter")

-- Tab AIM – Hỗ trợ ngắm
AddSection(TabAIM, "HỖ TRỢ NGẮM (AIM SKILL)")
AddToggle(TabAIM, "Bật Aim Skill", "Aim_Enabled")
AddToggle(TabAIM, "Aim võ (Melee)", "Aim_Melee")
AddToggle(TabAIM, "Aim kiếm (Sword)", "Aim_Sword")
AddToggle(TabAIM, "Aim trái ác quỷ (Blox Fruit)", "Aim_Fruit")
AddToggle(TabAIM, "Aim súng (Gun)", "Aim_Gun")
AddToggle(TabAIM, "Khóa mục tiêu", "Aim_Lock")
AddToggle(TabAIM, "Hiển thị vòng FOV", "FOV_Visible")
AddSlider(TabAIM, "Bán kính vòng FOV", "FOV_Radius", 30, 350, false)

-- Tab AUTO – Tự động
AddSection(TabAUTO, "TỰ ĐỘNG CHIẾN ĐẤU")
AddToggle(TabAUTO, "Tự động bật Haki quan sát", "Auto_Ken")
AddToggle(TabAUTO, "Tự động bật Haki vũ trang", "Auto_Buso")
AddToggle(TabAUTO, "Tự động kích hoạt tộc V4", "Auto_V4")

-- Tab SETTINGS – Cài đặt
AddSection(TabSET, "GIAO DIỆN & HỆ THỐNG")
AddToggle(TabSET, "Chế độ tối (Dark Mode)", "DarkMode", function()
    ApplyTheme()
end)
AddSlider(TabSET, "Kích thước menu", "MenuScale", 0.7, 1.3, true, function(val)
    UIScale.Scale = val
end)
AddSlider(TabSET, "Độ trong suốt", "MenuTransparency", 0, 0.6, true, function(val)
    MainFrame.BackgroundTransparency = val
end)
AddSlider(TabSET, "Điều chỉnh vòng FOV", "FOV_Radius", 30, 350, false, function()
    if ControlUpdaters["FOV_Radius"] then ControlUpdaters["FOV_Radius"]() end
end)
AddButton(TabSET, "Khôi phục cài đặt mặc định", function()
    for k, v in pairs(DefaultConfig) do
        Config[k] = v
    end
    UIScale.Scale = Config.MenuScale
    ApplyTheme()
end)

-- Mặc định mở Tab ESP
TabButtons["ESP"].BackgroundTransparency = 0
TabButtons["ESP"].TextColor3 = Color3.new(1, 1, 1)
Tabs["ESP"].Visible = true

-- ==========================================
-- 4. LOGIC HOẠT ĐỘNG THỰC TẾ (ESP, AIM, AUTO)
-- ==========================================

-- Bộ đếm đối thủ trên màn hình
local CounterLabel = Instance.new("TextLabel")
CounterLabel.Size = UDim2.new(0, 220, 0, 28)
CounterLabel.Position = UDim2.new(0.5, -110, 0, 12)
CounterLabel.BackgroundColor3 = Color3.fromRGB(15, 18, 24)
CounterLabel.BackgroundTransparency = 0.25
CounterLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
CounterLabel.Font = Enum.Font.GothamBold
CounterLabel.TextSize = 13
CounterLabel.Text = "Đối thủ trên màn hình: 0"
CounterLabel.Visible = false
CounterLabel.Parent = ScreenGui
Instance.new("UICorner", CounterLabel).CornerRadius = UDim.new(1, 0)

-- Vòng tròn FOV
local FOVCircle = Drawing.new("Circle")
FOVCircle.Thickness = 1.5
FOVCircle.NumSides = 64
FOVCircle.Color = Color3.fromRGB(10, 132, 255)
FOVCircle.Filled = false
FOVCircle.Transparency = 0.85

-- Quản lý ESP Drawings cho từng người chơi
local ESPCache = {}

local function RemoveESP(player)
    if ESPCache[player] then
        for _, draw in pairs(ESPCache[player]) do
            pcall(function() draw:Remove() end)
        end
        ESPCache[player] = nil
    end
end

local function CreateESP(player)
    if player == LocalPlayer or ESPCache[player] then return end
    local box = Drawing.new("Square")
    box.Thickness = 1.5
    box.Filled = false
    box.Color = Color3.fromRGB(255, 69, 58)

    local line = Drawing.new("Line")
    line.Thickness = 1.2
    line.Color = Color3.fromRGB(10, 132, 255)

    local info = Drawing.new("Text")
    info.Size = 13
    info.Center = true
    info.Outline = true
    info.Font = 2
    info.Color = Color3.fromRGB(255, 255, 255)

    local hpBarBg = Drawing.new("Line")
    hpBarBg.Thickness = 4
    hpBarBg.Color = Color3.fromRGB(30, 30, 30)

    local hpBar = Drawing.new("Line")
    hpBar.Thickness = 2.5
    hpBar.Color = Color3.fromRGB(48, 209, 88)

    ESPCache[player] = {Box = box, Line = line, Info = info, HpBg = hpBarBg, Hp = hpBar}
end

for _, p in ipairs(Players:GetPlayers()) do CreateESP(p) end
Players.PlayerAdded:Connect(CreateESP)
Players.PlayerRemoving:Connect(RemoveESP)

-- Hàm format Bounty
local function FormatBounty(val)
    if not val then return "0" end
    if val >= 1000000 then
        return string.format("%.1fM", val / 1000000)
    elseif val >= 1000 then
        return string.format("%.1fK", val / 1000)
    end
    return tostring(val)
end

-- Tìm mục tiêu gần tâm FOV nhất
local LockedTarget = nil
local function GetClosestTarget()
    if Config.Aim_Lock and LockedTarget and LockedTarget.Character and LockedTarget.Character:FindFirstChild("HumanoidRootPart") then
        local hum = LockedTarget.Character:FindFirstChildOfClass("Humanoid")
        if hum and hum.Health > 0 then
            return LockedTarget
        end
    end

    local closest = nil
    local shortestDist = Config.FOV_Radius
    local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            local hum = player.Character:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then
                local pos, onScreen = Camera:WorldToViewportPoint(player.Character.HumanoidRootPart.Position)
                if onScreen then
                    local dist = (Vector2.new(pos.X, pos.Y) - center).Magnitude
                    if dist <= shortestDist then
                        shortestDist = dist
                        closest = player
                    end
                end
            end
        end
    end
    LockedTarget = closest
    return closest
end

-- Kiểm tra loại vũ khí đang cầm
local function IsAllowedWeapon()
    local char = LocalPlayer.Character
    if not char then return false end
    local tool = char:FindFirstChildOfClass("Tool")
    if not tool then return false end
    local tip = tool.ToolTip or ""
    if tip == "Melee" and Config.Aim_Melee then return true end
    if tip == "Sword" and Config.Aim_Sword then return true end
    if tip == "Blox Fruit" and Config.Aim_Fruit then return true end
    if tip == "Gun" and Config.Aim_Gun then return true end
    return false
end

-- Hook Aim Skill (Redirect kỹ năng về mục tiêu trong FOV)
local oldNamecall
oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
    local method = getnamecallmethod()
    local args = {...}
    if Config.Aim_Enabled and not checkcaller() and method == "FireServer" and IsAllowedWeapon() then
        local target = GetClosestTarget()
        if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
            for i, arg in ipairs(args) do
                if typeof(arg) == "Vector3" then
                    args[i] = target.Character.HumanoidRootPart.Position
                elseif typeof(arg) == "CFrame" then
                    args[i] = target.Character.HumanoidRootPart.CFrame
                end
            end
            return oldNamecall(self, unpack(args))
        end
    end
    return oldNamecall(self, ...)
end)

-- Vòng lặp cập nhật ESP & FOV mỗi khung hình
RunService.RenderStepped:Connect(function()
    local screenCenter = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)

    -- Cập nhật FOV
    FOVCircle.Visible = Config.FOV_Visible
    FOVCircle.Position = screenCenter
    FOVCircle.Radius = Config.FOV_Radius

    local visibleCount = 0

    for player, esp in pairs(ESPCache) do
        local char = player.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")

        if Config.ESP_Enabled and hrp and hum and hum.Health > 0 then
            local pos, onScreen = Camera:WorldToViewportPoint(hrp.Position)
            if onScreen then
                visibleCount = visibleCount + 1
                local myHrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                local dist = myHrp and math.floor((myHrp.Position - hrp.Position).Magnitude) or 0

                -- Tính kích thước khung
                local scale = 1 / (pos.Z * math.tan(math.rad(Camera.FieldOfView * 0.5)) * 2) * 1000
                local width, height = math.floor(4.5 * scale), math.floor(6 * scale)
                local topLeft = Vector2.new(pos.X - width / 2, pos.Y - height / 2)

                -- Box ESP
                esp.Box.Visible = Config.ESP_Box
                esp.Box.Size = Vector2.new(width, height)
                esp.Box.Position = topLeft

                -- Line ESP
                esp.Line.Visible = Config.ESP_Line
                esp.Line.From = Vector2.new(screenCenter.X, Camera.ViewportSize.Y)
                esp.Line.To = Vector2.new(pos.X, pos.Y + height / 2)

                -- Thanh máu
                local hpPct = math.clamp(hum.Health / hum.MaxHealth, 0, 1)
                esp.HpBg.Visible = Config.ESP_Health
                esp.HpBg.From = Vector2.new(topLeft.X - 6, topLeft.Y + height)
                esp.HpBg.To = Vector2.new(topLeft.X - 6, topLeft.Y)

                esp.Hp.Visible = Config.ESP_Health
                esp.Hp.From = Vector2.new(topLeft.X - 6, topLeft.Y + height)
                esp.Hp.To = Vector2.new(topLeft.X - 6, topLeft.Y + height - (height * hpPct))

                -- Thông tin chữ (Tên, Level, Bounty, Khoảng cách)
                local lines = {}
                if Config.ESP_Name then table.insert(lines, player.DisplayName) end
                
                local subInfo = {}
                local data = player:FindFirstChild("Data")
                if Config.ESP_Level and data and data:FindFirstChild("Level") then
                    table.insert(subInfo, "Lv." .. tostring(data.Level.Value))
                end
                if Config.ESP_Bounty and player:FindFirstChild("leaderstats") and player.leaderstats:FindFirstChild("Bounty/Honor") then
                    table.insert(subInfo, FormatBounty(player.leaderstats["Bounty/Honor"].Value))
                end
                if Config.ESP_Distance then
                    table.insert(subInfo, dist .. "m")
                end
                if #subInfo > 0 then
                    table.insert(lines, table.concat(subInfo, " | "))
                end

                esp.Info.Visible = (#lines > 0)
                esp.Info.Text = table.concat(lines, "\n")
                esp.Info.Position = Vector2.new(pos.X, topLeft.Y - 28)
            else
                esp.Box.Visible = false
                esp.Line.Visible = false
                esp.Info.Visible = false
                esp.HpBg.Visible = false
                esp.Hp.Visible = false
            end
        else
            esp.Box.Visible = false
            esp.Line.Visible = false
            esp.Info.Visible = false
            esp.HpBg.Visible = false
            esp.Hp.Visible = false
        end
    end

    -- Cập nhật bộ đếm đối thủ
    CounterLabel.Visible = (Config.ESP_Enabled and Config.ESP_Counter)
    CounterLabel.Text = "Đối thủ trên màn hình: " .. tostring(visibleCount)
end)

-- Vòng lặp Auto (Haki Quan Sát, Haki Vũ Trang, Tộc V4)
task.spawn(function()
    while task.wait(0.8) do
        local char = LocalPlayer.Character
        if not char then continue end

        -- Tự động Haki Vũ Trang (Buso)
        if Config.Auto_Buso and not char:FindFirstChild("HasBuso") then
            pcall(function()
                ReplicatedStorage.Remotes.CommF_:InvokeServer("Buso")
            end)
        end

        -- Tự động Haki Quan Sát (Ken)
        if Config.Auto_Ken then
            pcall(function()
                if not LocalPlayer.PlayerGui:FindFirstChild("ScreenGui") or not char:FindFirstChild("Highlight") then
                    ReplicatedStorage.Remotes.CommE:FireServer("Ken", true)
                end
            end)
        end

        -- Tự động kích hoạt Tộc V4
        if Config.Auto_V4 then
            pcall(function()
                local raceEnergy = char:FindFirstChild("RaceEnergy")
                local raceTransformed = char:FindFirstChild("RaceTransformed")
                if raceEnergy and raceEnergy.Value >= 1 and (not raceTransformed or not raceTransformed.Value) then
                    VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Y, false, game)
                    task.wait(0.1)
                    VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Y, false, game)
                end
            end)
        end
    end
end)
