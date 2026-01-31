-- SniperDuels Script
-- Created for educational purposes

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- Aimbot Settings (Silent Aim style - no hooks)
local AimbotEnabled = false
local AimbotSmoothing = 0.1 -- 0 = instant lock, 1 = very smooth
local AimbotKeybind = Enum.UserInputType.MouseButton2
local AimbotKeyCode = Enum.KeyCode.Unknown
local AimbotFOV = 200
local AimbotMaxDistance = 1000 -- Max distance for aimbot (studs)
local AimbotTarget = nil
local AimbotLocked = false
local AimbotMode = "Hold" -- "Toggle" or "Hold"
local AimbotShowFOV = false
local AimbotFOVCircle = nil
local AimbotWallCheck = true
local AimbotTeamCheck = true
local AimbotTargetPart = "Head" -- "Head", "Torso", "HumanoidRootPart"
local AimbotPrediction = 0.13 -- Prediction amount for moving targets
local AimbotPriority = "Cursor" -- "Cursor" or "Distance"

-- ESP Settings
local ESPEnabled = true
local BoxESPEnabled = true
local SkeletonESPEnabled = true
local HealthBarESPEnabled = true
local UsernameESPEnabled = true
local ESPTeamCheckEnabled = true
local ESPMaxDistance = 1000
local BoxESPColor = Color3.fromRGB(255, 60, 60)
local SkeletonESPColor = Color3.fromRGB(255, 60, 60)
local UsernameESPColor = Color3.fromRGB(255, 255, 255)
local ESPThickness = 2

-- Storage for ESP objects
local ESPObjects = {}

-- Create GUI Menu with SKECH Style (Dark + Red Accents)
local ACCENT_COLOR = Color3.fromRGB(255, 60, 60)
local ACCENT_COLOR_DARK = Color3.fromRGB(180, 40, 40)
local BG_DARK = Color3.fromRGB(18, 18, 22)
local BG_MEDIUM = Color3.fromRGB(25, 25, 30)
local BG_LIGHT = Color3.fromRGB(35, 35, 42)
local TEXT_WHITE = Color3.fromRGB(255, 255, 255)
local TEXT_GRAY = Color3.fromRGB(140, 140, 150)
local TEXT_DARK = Color3.fromRGB(100, 100, 110)

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "SniperDuelsMenu"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = game.CoreGui

-- Main container
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 850, 0, 550)
MainFrame.Position = UDim2.new(0.5, -425, 0.5, -275)
MainFrame.BackgroundColor3 = BG_DARK
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 8)
MainCorner.Parent = MainFrame

-- Title area with logo
local TitleArea = Instance.new("Frame")
TitleArea.Name = "TitleArea"
TitleArea.Size = UDim2.new(0, 180, 0, 70)
TitleArea.Position = UDim2.new(0, 0, 0, 0)
TitleArea.BackgroundTransparency = 1
TitleArea.Parent = MainFrame

local TitleText = Instance.new("TextLabel")
TitleText.Name = "TitleText"
TitleText.Size = UDim2.new(1, -20, 0, 40)
TitleText.Position = UDim2.new(0, 15, 0, 15)
TitleText.BackgroundTransparency = 1
TitleText.Text = "SniperDuels"
TitleText.TextColor3 = ACCENT_COLOR
TitleText.TextSize = 32
TitleText.Font = Enum.Font.GothamBold
TitleText.TextXAlignment = Enum.TextXAlignment.Left
TitleText.Parent = TitleArea

-- Sidebar
local Sidebar = Instance.new("Frame")
Sidebar.Name = "Sidebar"
Sidebar.Size = UDim2.new(0, 180, 1, -70)
Sidebar.Position = UDim2.new(0, 0, 0, 70)
Sidebar.BackgroundTransparency = 1
Sidebar.Parent = MainFrame

-- Content header (shows current tab name)
local ContentHeader = Instance.new("Frame")
ContentHeader.Name = "ContentHeader"
ContentHeader.Size = UDim2.new(1, -180, 0, 50)
ContentHeader.Position = UDim2.new(0, 180, 0, 0)
ContentHeader.BackgroundColor3 = BG_MEDIUM
ContentHeader.BorderSizePixel = 0
ContentHeader.Parent = MainFrame

local ContentHeaderCorner = Instance.new("UICorner")
ContentHeaderCorner.CornerRadius = UDim.new(0, 8)
ContentHeaderCorner.Parent = ContentHeader

-- Fix corner radius on left side
local ContentHeaderFix = Instance.new("Frame")
ContentHeaderFix.Size = UDim2.new(0, 20, 1, 0)
ContentHeaderFix.Position = UDim2.new(0, 0, 0, 0)
ContentHeaderFix.BackgroundColor3 = BG_MEDIUM
ContentHeaderFix.BorderSizePixel = 0
ContentHeaderFix.Parent = ContentHeader

local ContentHeaderText = Instance.new("TextLabel")
ContentHeaderText.Name = "HeaderText"
ContentHeaderText.Size = UDim2.new(0.5, -30, 1, 0)
ContentHeaderText.Position = UDim2.new(0, 15, 0, 0)
ContentHeaderText.BackgroundTransparency = 1
ContentHeaderText.Text = "Aimbot"
ContentHeaderText.TextColor3 = TEXT_GRAY
ContentHeaderText.TextSize = 16
ContentHeaderText.Font = Enum.Font.Gotham
ContentHeaderText.TextXAlignment = Enum.TextXAlignment.Left
ContentHeaderText.Parent = ContentHeader

-- Content area
local ContentContainer = Instance.new("Frame")
ContentContainer.Name = "ContentContainer"
ContentContainer.Size = UDim2.new(1, -195, 1, -65)
ContentContainer.Position = UDim2.new(0, 187, 0, 55)
ContentContainer.BackgroundTransparency = 1
ContentContainer.Parent = MainFrame

-- Category structure for sidebar
local categories = {
    {name = "Player", icon = "👤", tabs = {
        {name = "Aimbot", icon = "🎯"},
        {name = "ESP", icon = "👁"}
    }},
    {name = "Miscellaneous", icon = "⚙", tabs = {
        {name = "Misc", icon = "🔧"},
        {name = "Config", icon = "📁"}
    }}
}

local tabButtons = {}
local tabFrames = {}
local currentYPos = 0

-- Create sidebar with categories
for _, category in ipairs(categories) do
    -- Category header
    local CategoryHeader = Instance.new("TextLabel")
    CategoryHeader.Size = UDim2.new(1, -15, 0, 25)
    CategoryHeader.Position = UDim2.new(0, 15, 0, currentYPos)
    CategoryHeader.BackgroundTransparency = 1
    CategoryHeader.Text = category.name
    CategoryHeader.TextColor3 = TEXT_DARK
    CategoryHeader.TextSize = 12
    CategoryHeader.Font = Enum.Font.Gotham
    CategoryHeader.TextXAlignment = Enum.TextXAlignment.Left
    CategoryHeader.Parent = Sidebar
    currentYPos = currentYPos + 25
    
    -- Category tabs
    for _, tab in ipairs(category.tabs) do
        local TabButton = Instance.new("TextButton")
        TabButton.Name = tab.name .. "Tab"
        TabButton.Size = UDim2.new(1, -10, 0, 35)
        TabButton.Position = UDim2.new(0, 5, 0, currentYPos)
        TabButton.BackgroundColor3 = BG_DARK
        TabButton.BackgroundTransparency = 1
        TabButton.BorderSizePixel = 0
        TabButton.Text = ""
        TabButton.Parent = Sidebar
        
        local TabCorner = Instance.new("UICorner")
        TabCorner.CornerRadius = UDim.new(0, 6)
        TabCorner.Parent = TabButton
        
        -- Active indicator (red bar on left)
        local ActiveIndicator = Instance.new("Frame")
        ActiveIndicator.Name = "ActiveIndicator"
        ActiveIndicator.Size = UDim2.new(0, 3, 0, 20)
        ActiveIndicator.Position = UDim2.new(0, 0, 0.5, -10)
        ActiveIndicator.BackgroundColor3 = ACCENT_COLOR
        ActiveIndicator.BorderSizePixel = 0
        ActiveIndicator.Visible = (tab.name == "Aimbot")
        ActiveIndicator.Parent = TabButton
        
        local IndicatorCorner = Instance.new("UICorner")
        IndicatorCorner.CornerRadius = UDim.new(0, 2)
        IndicatorCorner.Parent = ActiveIndicator
        
        -- Tab icon
        local TabIcon = Instance.new("TextLabel")
        TabIcon.Size = UDim2.new(0, 25, 1, 0)
        TabIcon.Position = UDim2.new(0, 15, 0, 0)
        TabIcon.BackgroundTransparency = 1
        TabIcon.Text = tab.icon
        TabIcon.TextColor3 = (tab.name == "Aimbot") and ACCENT_COLOR or TEXT_GRAY
        TabIcon.TextSize = 14
        TabIcon.Font = Enum.Font.Gotham
        TabIcon.Parent = TabButton
        
        -- Tab text
        local TabText = Instance.new("TextLabel")
        TabText.Size = UDim2.new(1, -50, 1, 0)
        TabText.Position = UDim2.new(0, 45, 0, 0)
        TabText.BackgroundTransparency = 1
        TabText.Text = tab.name
        TabText.TextColor3 = (tab.name == "Aimbot") and TEXT_WHITE or TEXT_GRAY
        TabText.TextSize = 13
        TabText.Font = Enum.Font.Gotham
        TabText.TextXAlignment = Enum.TextXAlignment.Left
        TabText.Parent = TabButton
        
        tabButtons[tab.name:upper()] = {
            Button = TabButton, 
            Indicator = ActiveIndicator, 
            Icon = TabIcon, 
            Text = TabText
        }
        
        -- Create content frame for each tab
        local TabFrame = Instance.new("ScrollingFrame")
        TabFrame.Name = tab.name:upper() .. "Frame"
        TabFrame.Size = UDim2.new(1, 0, 1, 0)
        TabFrame.Position = UDim2.new(0, 0, 0, 0)
        TabFrame.BackgroundTransparency = 1
        TabFrame.BorderSizePixel = 0
        TabFrame.ScrollBarThickness = 4
        TabFrame.ScrollBarImageColor3 = ACCENT_COLOR
        TabFrame.Visible = (tab.name == "Aimbot")
        TabFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
        TabFrame.Parent = ContentContainer
        
        local UIListLayout = Instance.new("UIListLayout")
        UIListLayout.Padding = UDim.new(0, 10)
        UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
        UIListLayout.Parent = TabFrame
        
        UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            TabFrame.CanvasSize = UDim2.new(0, 0, 0, UIListLayout.AbsoluteContentSize.Y + 10)
        end)
        
        tabFrames[tab.name:upper()] = TabFrame
        currentYPos = currentYPos + 38
    end
    
    currentYPos = currentYPos + 15
end

-- Function to switch tabs
local function SwitchTab(tabName)
    for name, data in pairs(tabButtons) do
        if name == tabName then
            data.Button.BackgroundTransparency = 0
            data.Button.BackgroundColor3 = BG_LIGHT
            data.Indicator.Visible = true
            data.Icon.TextColor3 = ACCENT_COLOR
            data.Text.TextColor3 = TEXT_WHITE
            tabFrames[name].Visible = true
            ContentHeaderText.Text = name:sub(1,1) .. name:sub(2):lower()
        else
            data.Button.BackgroundTransparency = 1
            data.Indicator.Visible = false
            data.Icon.TextColor3 = TEXT_GRAY
            data.Text.TextColor3 = TEXT_GRAY
            tabFrames[name].Visible = false
        end
    end
end

-- Connect tab buttons
for tabName, data in pairs(tabButtons) do
    data.Button.MouseButton1Click:Connect(function()
        SwitchTab(tabName)
    end)
end

-- Initialize first tab
SwitchTab("AIMBOT")

-- Helper function to create toggle checkbox (SKECH Style - pill toggle)
local function CreateToggle(parent, text, defaultState)
    local Container = Instance.new("Frame")
    Container.Size = UDim2.new(1, 0, 0, 30)
    Container.BackgroundTransparency = 1
    Container.Parent = parent
    
    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, -60, 1, 0)
    Label.Position = UDim2.new(0, 0, 0, 0)
    Label.BackgroundTransparency = 1
    Label.Text = text
    Label.TextColor3 = TEXT_GRAY
    Label.TextSize = 13
    Label.Font = Enum.Font.Gotham
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Container
    
    -- Pill toggle background
    local Checkbox = Instance.new("TextButton")
    Checkbox.Size = UDim2.new(0, 44, 0, 22)
    Checkbox.Position = UDim2.new(1, -44, 0.5, -11)
    Checkbox.BackgroundColor3 = defaultState and ACCENT_COLOR or BG_LIGHT
    Checkbox.BorderSizePixel = 0
    Checkbox.Text = ""
    Checkbox.Parent = Container
    
    local CheckboxCorner = Instance.new("UICorner")
    CheckboxCorner.CornerRadius = UDim.new(1, 0)
    CheckboxCorner.Parent = Checkbox
    
    -- Pill toggle circle
    local CheckMark = Instance.new("Frame")
    CheckMark.Size = UDim2.new(0, 16, 0, 16)
    CheckMark.Position = defaultState and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
    CheckMark.BackgroundColor3 = TEXT_WHITE
    CheckMark.BorderSizePixel = 0
    CheckMark.Parent = Checkbox
    
    local CheckMarkCorner = Instance.new("UICorner")
    CheckMarkCorner.CornerRadius = UDim.new(1, 0)
    CheckMarkCorner.Parent = CheckMark
    
    return {Container = Container, Checkbox = Checkbox, CheckMark = CheckMark, Label = Label, IsOn = defaultState}
end

-- Helper function to create slider (SKECH Style - red fill)
local function CreateSlider(parent, labelText, minValue, maxValue, defaultValue, callback)
    local Container = Instance.new("Frame")
    Container.Size = UDim2.new(1, 0, 0, 45)
    Container.BackgroundTransparency = 1
    Container.Parent = parent
    
    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(0.6, 0, 0, 20)
    Label.Position = UDim2.new(0, 0, 0, 0)
    Label.BackgroundTransparency = 1
    Label.Text = labelText
    Label.TextColor3 = TEXT_GRAY
    Label.TextSize = 13
    Label.Font = Enum.Font.Gotham
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Container
    
    -- Value display label
    local ValueLabel = Instance.new("TextLabel")
    ValueLabel.Size = UDim2.new(0.4, -10, 0, 20)
    ValueLabel.Position = UDim2.new(0.6, 0, 0, 0)
    ValueLabel.BackgroundTransparency = 1
    ValueLabel.Text = tostring(defaultValue)
    ValueLabel.TextColor3 = ACCENT_COLOR
    ValueLabel.TextSize = 13
    ValueLabel.Font = Enum.Font.GothamBold
    ValueLabel.TextXAlignment = Enum.TextXAlignment.Right
    ValueLabel.Parent = Container
    
    local SliderBack = Instance.new("Frame")
    SliderBack.Size = UDim2.new(1, 0, 0, 6)
    SliderBack.Position = UDim2.new(0, 0, 0, 28)
    SliderBack.BackgroundColor3 = BG_LIGHT
    SliderBack.BorderSizePixel = 0
    SliderBack.Parent = Container
    
    local SliderBackCorner = Instance.new("UICorner")
    SliderBackCorner.CornerRadius = UDim.new(1, 0)
    SliderBackCorner.Parent = SliderBack
    
    local SliderFill = Instance.new("Frame")
    SliderFill.Size = UDim2.new((defaultValue - minValue) / (maxValue - minValue), 0, 1, 0)
    SliderFill.BackgroundColor3 = ACCENT_COLOR
    SliderFill.BorderSizePixel = 0
    SliderFill.Parent = SliderBack
    
    local SliderFillCorner = Instance.new("UICorner")
    SliderFillCorner.CornerRadius = UDim.new(1, 0)
    SliderFillCorner.Parent = SliderFill
    
    local SliderButton = Instance.new("TextButton")
    SliderButton.Size = UDim2.new(1, 0, 1, 0)
    SliderButton.BackgroundTransparency = 1
    SliderButton.Text = ""
    SliderButton.Parent = SliderBack
    
    local currentValue = defaultValue
    local dragging = false
    
    local function updateSlider(input)
        local relativeX = math.clamp((input.Position.X - SliderBack.AbsolutePosition.X) / SliderBack.AbsoluteSize.X, 0, 1)
        currentValue = minValue + (maxValue - minValue) * relativeX
        
        if maxValue - minValue > 10 then
            currentValue = math.floor(currentValue + 0.5)
        else
            currentValue = math.floor(currentValue * 100 + 0.5) / 100
        end
        
        SliderFill.Size = UDim2.new(math.clamp((currentValue - minValue) / (maxValue - minValue), 0, 1), 0, 1, 0)
        ValueLabel.Text = tostring(currentValue)
        
        if callback then
            callback(currentValue)
        end
    end
    
    SliderButton.MouseButton1Down:Connect(function()
        dragging = true
    end)
    
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
    
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            updateSlider(input)
        end
    end)
    
    SliderButton.MouseButton1Click:Connect(function(input)
        updateSlider(input)
    end)
    
    return {Container = Container, GetValue = function() return currentValue end}
end

-- Helper function to create keybind button (SKECH Style)
local function CreateKeybindButton(parent, labelText, defaultKey, callback)
    local Container = Instance.new("Frame")
    Container.Size = UDim2.new(1, 0, 0, 30)
    Container.BackgroundTransparency = 1
    Container.Parent = parent
    
    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(0.5, 0, 1, 0)
    Label.Position = UDim2.new(0, 0, 0, 0)
    Label.BackgroundTransparency = 1
    Label.Text = labelText
    Label.TextColor3 = TEXT_GRAY
    Label.TextSize = 13
    Label.Font = Enum.Font.Gotham
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Container
    
    local KeybindButton = Instance.new("TextButton")
    KeybindButton.Size = UDim2.new(0.5, -5, 0, 26)
    KeybindButton.Position = UDim2.new(0.5, 5, 0.5, -13)
    KeybindButton.BackgroundColor3 = BG_LIGHT
    KeybindButton.BorderSizePixel = 0
    KeybindButton.Text = defaultKey
    KeybindButton.TextColor3 = TEXT_GRAY
    KeybindButton.TextSize = 12
    KeybindButton.Font = Enum.Font.Gotham
    KeybindButton.Parent = Container
    
    local KeybindCorner = Instance.new("UICorner")
    KeybindCorner.CornerRadius = UDim.new(0, 4)
    KeybindCorner.Parent = KeybindButton
    
    local isBinding = false
    
    KeybindButton.MouseButton1Click:Connect(function()
        if not isBinding then
            isBinding = true
            KeybindButton.Text = "..."
            KeybindButton.BackgroundColor3 = ACCENT_COLOR_DARK
            
            local connection
            connection = UserInputService.InputBegan:Connect(function(input, gameProcessed)
                if input.UserInputType == Enum.UserInputType.Keyboard or 
                   input.UserInputType == Enum.UserInputType.MouseButton1 or 
                   input.UserInputType == Enum.UserInputType.MouseButton2 or
                   input.UserInputType == Enum.UserInputType.MouseButton3 then
                    
                    local keyName = input.UserInputType.Name
                    if input.KeyCode ~= Enum.KeyCode.Unknown then
                        keyName = input.KeyCode.Name
                    end
                    
                    -- Format mouse button names nicely
                    if input.UserInputType == Enum.UserInputType.MouseButton1 then
                        keyName = "Mouse 1"
                    elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
                        keyName = "Mouse 2"
                    elseif input.UserInputType == Enum.UserInputType.MouseButton3 then
                        keyName = "Mouse 3"
                    end
                    
                    KeybindButton.Text = keyName
                    KeybindButton.BackgroundColor3 = BG_LIGHT
                    isBinding = false
                    
                    if callback then
                        callback(input.UserInputType, input.KeyCode)
                    end
                    
                    connection:Disconnect()
                end
            end)
        end
    end)
    
    return {Container = Container, Button = KeybindButton}
end

-- Helper function to create card section (SKECH Style - dark card with header)
local function CreateCard(parent, title, icon, layoutOrder)
    local Card = Instance.new("Frame")
    Card.Size = UDim2.new(0.48, 0, 0, 0)
    Card.BackgroundColor3 = BG_MEDIUM
    Card.BorderSizePixel = 0
    Card.LayoutOrder = layoutOrder
    Card.Parent = parent
    
    local CardCorner = Instance.new("UICorner")
    CardCorner.CornerRadius = UDim.new(0, 8)
    CardCorner.Parent = Card
    
    -- Card header
    local Header = Instance.new("Frame")
    Header.Size = UDim2.new(1, 0, 0, 40)
    Header.BackgroundTransparency = 1
    Header.Parent = Card
    
    local HeaderIcon = Instance.new("TextLabel")
    HeaderIcon.Size = UDim2.new(0, 20, 0, 20)
    HeaderIcon.Position = UDim2.new(0, 12, 0, 10)
    HeaderIcon.BackgroundTransparency = 1
    HeaderIcon.Text = icon or "●"
    HeaderIcon.TextColor3 = ACCENT_COLOR
    HeaderIcon.TextSize = 14
    HeaderIcon.Font = Enum.Font.Gotham
    HeaderIcon.Parent = Header
    
    local HeaderTitle = Instance.new("TextLabel")
    HeaderTitle.Size = UDim2.new(1, -80, 0, 20)
    HeaderTitle.Position = UDim2.new(0, 38, 0, 10)
    HeaderTitle.BackgroundTransparency = 1
    HeaderTitle.Text = title
    HeaderTitle.TextColor3 = TEXT_WHITE
    HeaderTitle.TextSize = 14
    HeaderTitle.Font = Enum.Font.GothamBold
    HeaderTitle.TextXAlignment = Enum.TextXAlignment.Left
    HeaderTitle.Parent = Header
    
    -- Card content container
    local Content = Instance.new("Frame")
    Content.Size = UDim2.new(1, -24, 0, 0)
    Content.Position = UDim2.new(0, 12, 0, 40)
    Content.BackgroundTransparency = 1
    Content.ClipsDescendants = false
    Content.Parent = Card
    
    local ContentLayout = Instance.new("UIListLayout")
    ContentLayout.Padding = UDim.new(0, 8)
    ContentLayout.SortOrder = Enum.SortOrder.LayoutOrder
    ContentLayout.Parent = Content
    
    -- Auto-resize content and card based on items
    ContentLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        Content.Size = UDim2.new(1, -24, 0, ContentLayout.AbsoluteContentSize.Y)
        Card.Size = UDim2.new(0.48, 0, 0, ContentLayout.AbsoluteContentSize.Y + 52)
    end)
    
    return {Card = Card, Content = Content, Header = Header}
end

-- ═══════════════════════════════════════════════════════════════
-- AIMBOT TAB - Universal Camera Manipulation (No Hooks)
-- ═══════════════════════════════════════════════════════════════

-- Aimbot Card
local AimbotCard = CreateCard(tabFrames["AIMBOT"], "Aimbot", "●", 1)

local AimbotToggle = CreateToggle(AimbotCard.Content, "Enable Aimbot", false)
local AimbotShowFOVToggle = CreateToggle(AimbotCard.Content, "FOV Circle", false)
local AimbotTeamCheckToggle = CreateToggle(AimbotCard.Content, "Team Check", true)
local AimbotWallCheckToggle = CreateToggle(AimbotCard.Content, "Wall Check", true)

local AimbotFOVSlider = CreateSlider(AimbotCard.Content, "Field Of View", 50, 500, 200, function(value)
    AimbotFOV = value
    if AimbotFOVCircle then
        AimbotFOVCircle.Radius = value
    end
end)

local AimbotSmoothingSlider = CreateSlider(AimbotCard.Content, "Smoothing", 0, 1, 0.1, function(value)
    AimbotSmoothing = value
end)

local AimbotPredictionSlider = CreateSlider(AimbotCard.Content, "Prediction", 0, 0.5, 0.13, function(value)
    AimbotPrediction = value
end)

local AimbotMaxDistanceSlider = CreateSlider(AimbotCard.Content, "Max Distance", 100, 5000, 1000, function(value)
    AimbotMaxDistance = value
end)

-- Aimbot Settings Card
local AimbotSettingsCard = CreateCard(tabFrames["AIMBOT"], "Settings", "⚙", 2)

local AimbotKeybindButton = CreateKeybindButton(AimbotSettingsCard.Content, "Aimbot Hotkey", "Mouse 2", function(inputType, keyCode)
    if keyCode ~= Enum.KeyCode.Unknown then
        AimbotKeyCode = keyCode
        AimbotKeybind = Enum.UserInputType.Keyboard
        print("[SniperDuels] Keybind set to Keyboard:", keyCode.Name)
    else
        AimbotKeybind = inputType
        AimbotKeyCode = Enum.KeyCode.Unknown
        print("[SniperDuels] Keybind set to:", inputType.Name)
    end
end)

-- Mode selection
local AimbotModeRow = Instance.new("Frame")
AimbotModeRow.Size = UDim2.new(1, 0, 0, 30)
AimbotModeRow.BackgroundTransparency = 1
AimbotModeRow.Parent = AimbotSettingsCard.Content

local AimbotModeLabel = Instance.new("TextLabel")
AimbotModeLabel.Size = UDim2.new(0.5, 0, 1, 0)
AimbotModeLabel.BackgroundTransparency = 1
AimbotModeLabel.Text = "Mode"
AimbotModeLabel.TextColor3 = TEXT_GRAY
AimbotModeLabel.TextSize = 13
AimbotModeLabel.Font = Enum.Font.Gotham
AimbotModeLabel.TextXAlignment = Enum.TextXAlignment.Left
AimbotModeLabel.Parent = AimbotModeRow

local AimbotModeButton = Instance.new("TextButton")
AimbotModeButton.Size = UDim2.new(0.5, -5, 0, 26)
AimbotModeButton.Position = UDim2.new(0.5, 5, 0.5, -13)
AimbotModeButton.BackgroundColor3 = BG_LIGHT
AimbotModeButton.BorderSizePixel = 0
AimbotModeButton.Text = "Hold"
AimbotModeButton.TextColor3 = TEXT_GRAY
AimbotModeButton.TextSize = 12
AimbotModeButton.Font = Enum.Font.Gotham
AimbotModeButton.Parent = AimbotModeRow

local AimbotModeButtonCorner = Instance.new("UICorner")
AimbotModeButtonCorner.CornerRadius = UDim.new(0, 4)
AimbotModeButtonCorner.Parent = AimbotModeButton

local AimbotModeArrow = Instance.new("TextLabel")
AimbotModeArrow.Size = UDim2.new(0, 15, 1, 0)
AimbotModeArrow.Position = UDim2.new(1, -20, 0, 0)
AimbotModeArrow.BackgroundTransparency = 1
AimbotModeArrow.Text = "▼"
AimbotModeArrow.TextColor3 = ACCENT_COLOR
AimbotModeArrow.TextSize = 8
AimbotModeArrow.Font = Enum.Font.Gotham
AimbotModeArrow.Parent = AimbotModeButton

local AimbotModeOptions = Instance.new("Frame")
AimbotModeOptions.Size = UDim2.new(1, 0, 0, 56)
AimbotModeOptions.Position = UDim2.new(0, 0, 1, 4)
AimbotModeOptions.BackgroundColor3 = BG_MEDIUM
AimbotModeOptions.BorderSizePixel = 0
AimbotModeOptions.Visible = false
AimbotModeOptions.ZIndex = 10
AimbotModeOptions.Parent = AimbotModeButton

local AimbotModeOptionsCorner = Instance.new("UICorner")
AimbotModeOptionsCorner.CornerRadius = UDim.new(0, 4)
AimbotModeOptionsCorner.Parent = AimbotModeOptions

local aimbotModes = {"Toggle", "Hold"}
for i, mode in ipairs(aimbotModes) do
    local ModeOption = Instance.new("TextButton")
    ModeOption.Size = UDim2.new(1, 0, 0, 28)
    ModeOption.Position = UDim2.new(0, 0, 0, (i-1) * 28)
    ModeOption.BackgroundTransparency = 1
    ModeOption.BorderSizePixel = 0
    ModeOption.Text = mode
    ModeOption.TextColor3 = TEXT_GRAY
    ModeOption.TextSize = 12
    ModeOption.Font = Enum.Font.Gotham
    ModeOption.ZIndex = 11
    ModeOption.Parent = AimbotModeOptions
    
    ModeOption.MouseEnter:Connect(function()
        ModeOption.BackgroundTransparency = 0
        ModeOption.BackgroundColor3 = BG_LIGHT
    end)
    
    ModeOption.MouseLeave:Connect(function()
        ModeOption.BackgroundTransparency = 1
    end)
    
    ModeOption.MouseButton1Click:Connect(function()
        AimbotMode = mode
        AimbotModeButton.Text = mode
        AimbotModeOptions.Visible = false
        AimbotModeArrow.Text = "▼"
        AimbotTarget = nil
        AimbotLocked = false
    end)
end

AimbotModeButton.MouseButton1Click:Connect(function()
    AimbotModeOptions.Visible = not AimbotModeOptions.Visible
    AimbotModeArrow.Text = AimbotModeOptions.Visible and "▲" or "▼"
end)

-- Target Part selection
local AimbotTargetRow = Instance.new("Frame")
AimbotTargetRow.Size = UDim2.new(1, 0, 0, 30)
AimbotTargetRow.BackgroundTransparency = 1
AimbotTargetRow.Parent = AimbotSettingsCard.Content

local AimbotTargetLabel = Instance.new("TextLabel")
AimbotTargetLabel.Size = UDim2.new(0.5, 0, 1, 0)
AimbotTargetLabel.BackgroundTransparency = 1
AimbotTargetLabel.Text = "Target Part"
AimbotTargetLabel.TextColor3 = TEXT_GRAY
AimbotTargetLabel.TextSize = 13
AimbotTargetLabel.Font = Enum.Font.Gotham
AimbotTargetLabel.TextXAlignment = Enum.TextXAlignment.Left
AimbotTargetLabel.Parent = AimbotTargetRow

local AimbotTargetButton = Instance.new("TextButton")
AimbotTargetButton.Size = UDim2.new(0.5, -5, 0, 26)
AimbotTargetButton.Position = UDim2.new(0.5, 5, 0.5, -13)
AimbotTargetButton.BackgroundColor3 = BG_LIGHT
AimbotTargetButton.BorderSizePixel = 0
AimbotTargetButton.Text = "Head"
AimbotTargetButton.TextColor3 = TEXT_GRAY
AimbotTargetButton.TextSize = 12
AimbotTargetButton.Font = Enum.Font.Gotham
AimbotTargetButton.Parent = AimbotTargetRow

local AimbotTargetButtonCorner = Instance.new("UICorner")
AimbotTargetButtonCorner.CornerRadius = UDim.new(0, 4)
AimbotTargetButtonCorner.Parent = AimbotTargetButton

local AimbotTargetArrow = Instance.new("TextLabel")
AimbotTargetArrow.Size = UDim2.new(0, 15, 1, 0)
AimbotTargetArrow.Position = UDim2.new(1, -20, 0, 0)
AimbotTargetArrow.BackgroundTransparency = 1
AimbotTargetArrow.Text = "▼"
AimbotTargetArrow.TextColor3 = ACCENT_COLOR
AimbotTargetArrow.TextSize = 8
AimbotTargetArrow.Font = Enum.Font.Gotham
AimbotTargetArrow.Parent = AimbotTargetButton

local AimbotTargetOptions = Instance.new("Frame")
AimbotTargetOptions.Size = UDim2.new(1, 0, 0, 84)
AimbotTargetOptions.Position = UDim2.new(0, 0, 1, 4)
AimbotTargetOptions.BackgroundColor3 = BG_MEDIUM
AimbotTargetOptions.BorderSizePixel = 0
AimbotTargetOptions.Visible = false
AimbotTargetOptions.ZIndex = 100
AimbotTargetOptions.Parent = ScreenGui

local AimbotTargetOptionsCorner = Instance.new("UICorner")
AimbotTargetOptionsCorner.CornerRadius = UDim.new(0, 4)
AimbotTargetOptionsCorner.Parent = AimbotTargetOptions

local targetParts = {"Head", "Torso", "LeftUpperLeg"}
local targetPartNames = {"Head", "Chest", "Legs"}
for i, part in ipairs(targetParts) do
    local PartOption = Instance.new("TextButton")
    PartOption.Size = UDim2.new(1, 0, 0, 28)
    PartOption.Position = UDim2.new(0, 0, 0, (i-1) * 28)
    PartOption.BackgroundTransparency = 1
    PartOption.BorderSizePixel = 0
    PartOption.Text = targetPartNames[i]
    PartOption.TextColor3 = TEXT_GRAY
    PartOption.TextSize = 12
    PartOption.Font = Enum.Font.Gotham
    PartOption.ZIndex = 101
    PartOption.Parent = AimbotTargetOptions
    
    PartOption.MouseEnter:Connect(function()
        PartOption.BackgroundTransparency = 0
        PartOption.BackgroundColor3 = BG_LIGHT
    end)
    
    PartOption.MouseLeave:Connect(function()
        PartOption.BackgroundTransparency = 1
    end)
    
    PartOption.MouseButton1Click:Connect(function()
        AimbotTargetPart = part
        AimbotTargetButton.Text = targetPartNames[i]
        AimbotTargetOptions.Visible = false
        AimbotTargetArrow.Text = "▼"
    end)
end

AimbotTargetButton.MouseButton1Click:Connect(function()
    -- Update position before showing
    local buttonPos = AimbotTargetButton.AbsolutePosition
    local buttonSize = AimbotTargetButton.AbsoluteSize
    AimbotTargetOptions.Position = UDim2.new(0, buttonPos.X, 0, buttonPos.Y + buttonSize.Y + 4)
    AimbotTargetOptions.Size = UDim2.new(0, buttonSize.X, 0, 84)
    
    AimbotTargetOptions.Visible = not AimbotTargetOptions.Visible
    AimbotTargetArrow.Text = AimbotTargetOptions.Visible and "▲" or "▼"
end)

-- Priority selection
local AimbotPriorityRow = Instance.new("Frame")
AimbotPriorityRow.Size = UDim2.new(1, 0, 0, 30)
AimbotPriorityRow.BackgroundTransparency = 1
AimbotPriorityRow.Parent = AimbotSettingsCard.Content

local AimbotPriorityLabel = Instance.new("TextLabel")
AimbotPriorityLabel.Size = UDim2.new(0.5, 0, 1, 0)
AimbotPriorityLabel.BackgroundTransparency = 1
AimbotPriorityLabel.Text = "Priority"
AimbotPriorityLabel.TextColor3 = TEXT_GRAY
AimbotPriorityLabel.TextSize = 13
AimbotPriorityLabel.Font = Enum.Font.Gotham
AimbotPriorityLabel.TextXAlignment = Enum.TextXAlignment.Left
AimbotPriorityLabel.Parent = AimbotPriorityRow

local AimbotPriorityButton = Instance.new("TextButton")
AimbotPriorityButton.Size = UDim2.new(0.5, -5, 0, 26)
AimbotPriorityButton.Position = UDim2.new(0.5, 5, 0.5, -13)
AimbotPriorityButton.BackgroundColor3 = BG_LIGHT
AimbotPriorityButton.BorderSizePixel = 0
AimbotPriorityButton.Text = "Cursor"
AimbotPriorityButton.TextColor3 = TEXT_GRAY
AimbotPriorityButton.TextSize = 12
AimbotPriorityButton.Font = Enum.Font.Gotham
AimbotPriorityButton.Parent = AimbotPriorityRow

local AimbotPriorityButtonCorner = Instance.new("UICorner")
AimbotPriorityButtonCorner.CornerRadius = UDim.new(0, 4)
AimbotPriorityButtonCorner.Parent = AimbotPriorityButton

local AimbotPriorityArrow = Instance.new("TextLabel")
AimbotPriorityArrow.Size = UDim2.new(0, 15, 1, 0)
AimbotPriorityArrow.Position = UDim2.new(1, -20, 0, 0)
AimbotPriorityArrow.BackgroundTransparency = 1
AimbotPriorityArrow.Text = "▼"
AimbotPriorityArrow.TextColor3 = ACCENT_COLOR
AimbotPriorityArrow.TextSize = 8
AimbotPriorityArrow.Font = Enum.Font.Gotham
AimbotPriorityArrow.Parent = AimbotPriorityButton

local AimbotPriorityOptions = Instance.new("Frame")
AimbotPriorityOptions.Size = UDim2.new(1, 0, 0, 56)
AimbotPriorityOptions.Position = UDim2.new(0, 0, 1, 4)
AimbotPriorityOptions.BackgroundColor3 = BG_MEDIUM
AimbotPriorityOptions.BorderSizePixel = 0
AimbotPriorityOptions.Visible = false
AimbotPriorityOptions.ZIndex = 100
AimbotPriorityOptions.Parent = ScreenGui

local AimbotPriorityOptionsCorner = Instance.new("UICorner")
AimbotPriorityOptionsCorner.CornerRadius = UDim.new(0, 4)
AimbotPriorityOptionsCorner.Parent = AimbotPriorityOptions

local priorities = {"Cursor", "Distance"}
for i, priority in ipairs(priorities) do
    local PriorityOption = Instance.new("TextButton")
    PriorityOption.Size = UDim2.new(1, 0, 0, 28)
    PriorityOption.Position = UDim2.new(0, 0, 0, (i-1) * 28)
    PriorityOption.BackgroundTransparency = 1
    PriorityOption.BorderSizePixel = 0
    PriorityOption.Text = priority
    PriorityOption.TextColor3 = TEXT_GRAY
    PriorityOption.TextSize = 12
    PriorityOption.Font = Enum.Font.Gotham
    PriorityOption.ZIndex = 101
    PriorityOption.Parent = AimbotPriorityOptions
    
    PriorityOption.MouseEnter:Connect(function()
        PriorityOption.BackgroundTransparency = 0
        PriorityOption.BackgroundColor3 = BG_LIGHT
    end)
    
    PriorityOption.MouseLeave:Connect(function()
        PriorityOption.BackgroundTransparency = 1
    end)
    
    PriorityOption.MouseButton1Click:Connect(function()
        AimbotPriority = priority
        AimbotPriorityButton.Text = priority
        AimbotPriorityOptions.Visible = false
        AimbotPriorityArrow.Text = "▼"
    end)
end

AimbotPriorityButton.MouseButton1Click:Connect(function()
    -- Update position before showing
    local buttonPos = AimbotPriorityButton.AbsolutePosition
    local buttonSize = AimbotPriorityButton.AbsoluteSize
    AimbotPriorityOptions.Position = UDim2.new(0, buttonPos.X, 0, buttonPos.Y + buttonSize.Y + 4)
    AimbotPriorityOptions.Size = UDim2.new(0, buttonSize.X, 0, 56)
    
    AimbotPriorityOptions.Visible = not AimbotPriorityOptions.Visible
    AimbotPriorityArrow.Text = AimbotPriorityOptions.Visible and "▲" or "▼"
end)

-- ═══════════════════════════════════════════════════════════════
-- ESP TAB
-- ═══════════════════════════════════════════════════════════════

local ESPCard = CreateCard(tabFrames["ESP"], "ESP", "●", 1)

local ToggleESP = CreateToggle(ESPCard.Content, "Enable ESP", true)
local ToggleBox = CreateToggle(ESPCard.Content, "Box ESP", true)
local ToggleSkeleton = CreateToggle(ESPCard.Content, "Skeleton ESP", true)
local ToggleHealthBar = CreateToggle(ESPCard.Content, "Health Bar", true)
local ToggleUsername = CreateToggle(ESPCard.Content, "Username ESP", true)
local ToggleESPTeamCheck = CreateToggle(ESPCard.Content, "Team Check", true)

local ESPMaxDistanceSlider = CreateSlider(ESPCard.Content, "Max Distance", 100, 5000, 1000, function(value)
    ESPMaxDistance = value
end)

-- ═══════════════════════════════════════════════════════════════
-- MISC TAB - Empty
-- ═══════════════════════════════════════════════════════════════

local MiscEmptyLabel = Instance.new("TextLabel")
MiscEmptyLabel.Size = UDim2.new(1, 0, 0, 100)
MiscEmptyLabel.BackgroundTransparency = 1
MiscEmptyLabel.Text = "Misc features coming soon..."
MiscEmptyLabel.TextColor3 = TEXT_GRAY
MiscEmptyLabel.TextSize = 14
MiscEmptyLabel.Font = Enum.Font.Gotham
MiscEmptyLabel.Parent = tabFrames["MISC"]

-- ═══════════════════════════════════════════════════════════════
-- CONFIG TAB - Uninject Button
-- ═══════════════════════════════════════════════════════════════

local ConfigCard = CreateCard(tabFrames["CONFIG"], "Configuration", "⚙", 1)

-- Uninject Button
local UninjectContainer = Instance.new("Frame")
UninjectContainer.Size = UDim2.new(1, 0, 0, 40)
UninjectContainer.BackgroundTransparency = 1
UninjectContainer.Parent = ConfigCard.Content

local UninjectButton = Instance.new("TextButton")
UninjectButton.Size = UDim2.new(1, 0, 0, 36)
UninjectButton.Position = UDim2.new(0, 0, 0, 0)
UninjectButton.BackgroundColor3 = ACCENT_COLOR
UninjectButton.BorderSizePixel = 0
UninjectButton.Text = "UNINJECT"
UninjectButton.TextColor3 = TEXT_WHITE
UninjectButton.TextSize = 14
UninjectButton.Font = Enum.Font.GothamBold
UninjectButton.Parent = UninjectContainer

local UninjectCorner = Instance.new("UICorner")
UninjectCorner.CornerRadius = UDim.new(0, 6)
UninjectCorner.Parent = UninjectButton

-- Button hover effects
UninjectButton.MouseEnter:Connect(function()
    UninjectButton.BackgroundColor3 = ACCENT_COLOR_DARK
end)

UninjectButton.MouseLeave:Connect(function()
    UninjectButton.BackgroundColor3 = ACCENT_COLOR
end)

-- Uninject functionality
UninjectButton.MouseButton1Click:Connect(function()
    print("[SniperDuels] Uninjecting script...")
    
    -- Stop script execution
    scriptRunning = false
    
    -- Disable aimbot
    AimbotEnabled = false
    AimbotLocked = false
    AimbotTarget = nil
    
    -- Disable ESP
    ESPEnabled = false
    
    -- Disconnect ESP update loop
    if espConnection then
        espConnection:Disconnect()
        espConnection = nil
    end
    
    -- Disconnect softaim loop
    if softaimConnection then
        softaimConnection:Disconnect()
        softaimConnection = nil
    end
    
    -- Clean up FOV circle if it exists
    if AimbotFOVCircle then
        AimbotFOVCircle.Visible = false
        AimbotFOVCircle:Remove()
        AimbotFOVCircle = nil
    end
    
    -- Clean up ALL ESP objects thoroughly
    for player, espData in pairs(ESPObjects) do
        if espData.Box then 
            espData.Box.Visible = false
            espData.Box:Remove() 
        end
        if espData.Skeleton then
            for _, line in pairs(espData.Skeleton) do
                line.Visible = false
                line:Remove()
            end
        end
        if espData.HealthBar then 
            espData.HealthBar.Visible = false
            espData.HealthBar:Remove() 
        end
        if espData.HealthBarBG then 
            espData.HealthBarBG.Visible = false
            espData.HealthBarBG:Remove() 
        end
        if espData.Username then 
            espData.Username.Visible = false
            espData.Username:Remove() 
        end
    end
    
    -- Clear the tables
    ESPObjects = {}
    bodyPartCache = {}
    
    -- Small delay to ensure cleanup
    task.wait(0.1)
    
    -- Destroy the GUI
    if ScreenGui then
        ScreenGui:Destroy()
    end
    
    print("[SniperDuels] Script uninjected successfully")
end)

-- ═══════════════════════════════════════════════════════════════
-- SOFTAIM FUNCTIONALITY
-- ═══════════════════════════════════════════════════════════════

-- Create Aimbot FOV Circle
AimbotFOVCircle = Drawing.new("Circle")
AimbotFOVCircle.Thickness = 2
AimbotFOVCircle.NumSides = 64
AimbotFOVCircle.Radius = AimbotFOV
AimbotFOVCircle.Filled = false
AimbotFOVCircle.Visible = false
AimbotFOVCircle.ZIndex = 999
AimbotFOVCircle.Transparency = 1
AimbotFOVCircle.Color = ACCENT_COLOR

-- Function to get closest player to crosshair or by distance
local function GetClosestPlayerToCrosshair(fov, teamCheck, wallCheck, targetPart, priority, maxDistance)
    local closestPlayer = nil
    local shortestDistance = math.huge
    
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character:FindFirstChild("Humanoid") and player.Character.Humanoid.Health > 0 then
            
            -- Team check
            if teamCheck and player.Team and LocalPlayer.Team and player.Team == LocalPlayer.Team then
                continue
            end
            
            -- Get target part with fallbacks
            local targetPartObj = player.Character:FindFirstChild(targetPart)
            if not targetPartObj then
                -- Fallback chain
                if targetPart == "LeftUpperLeg" then
                    targetPartObj = player.Character:FindFirstChild("Left Leg") or player.Character:FindFirstChild("HumanoidRootPart")
                elseif targetPart == "Torso" then
                    targetPartObj = player.Character:FindFirstChild("UpperTorso") or player.Character:FindFirstChild("HumanoidRootPart")
                else
                    targetPartObj = player.Character:FindFirstChild("Head")
                end
            end
            
            if not targetPartObj then continue end
            
            -- Check max distance first (3D distance)
            local distanceToPlayer = (targetPartObj.Position - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude
            if distanceToPlayer > maxDistance then
                continue
            end
            
            local screenPos, onScreen = Camera:WorldToViewportPoint(targetPartObj.Position)
            
            if onScreen then
                local distance
                local mousePos = UserInputService:GetMouseLocation()
                local distanceToCursor = (Vector2.new(screenPos.X, screenPos.Y) - mousePos).Magnitude
                
                -- Check if within FOV circle
                if distanceToCursor > fov then
                    continue
                end
                
                if priority == "Cursor" then
                    -- Distance to cursor
                    distance = distanceToCursor
                else
                    -- Distance to player (3D)
                    distance = distanceToPlayer
                end
                
                if distance < shortestDistance then
                    -- Wall check
                    if wallCheck then
                        local ray = Ray.new(Camera.CFrame.Position, (targetPartObj.Position - Camera.CFrame.Position).Unit * (targetPartObj.Position - Camera.CFrame.Position).Magnitude)
                        local part, position = workspace:FindPartOnRayWithIgnoreList(ray, {LocalPlayer.Character, Camera})
                        
                        if part and part:IsDescendantOf(player.Character) then
                            closestPlayer = player
                            shortestDistance = distance
                        end
                    else
                        closestPlayer = player
                        shortestDistance = distance
                    end
                end
            end
        end
    end
    
    return closestPlayer
end

-- ═══════════════════════════════════════════════════════════════
-- AIMBOT TOGGLE HANDLERS
-- ═══════════════════════════════════════════════════════════════

-- Toggle aimbot
AimbotToggle.Checkbox.MouseButton1Click:Connect(function()
    AimbotToggle.IsOn = not AimbotToggle.IsOn
    AimbotEnabled = AimbotToggle.IsOn
    
    if AimbotToggle.IsOn then
        AimbotToggle.Checkbox.BackgroundColor3 = ACCENT_COLOR
        AimbotToggle.CheckMark.Position = UDim2.new(1, -19, 0.5, -8)
    else
        AimbotToggle.Checkbox.BackgroundColor3 = BG_LIGHT
        AimbotToggle.CheckMark.Position = UDim2.new(0, 3, 0.5, -8)
        AimbotTarget = nil
        AimbotLocked = false
    end
end)

-- Toggle Aimbot FOV circle
AimbotShowFOVToggle.Checkbox.MouseButton1Click:Connect(function()
    AimbotShowFOVToggle.IsOn = not AimbotShowFOVToggle.IsOn
    AimbotShowFOV = AimbotShowFOVToggle.IsOn
    
    if AimbotShowFOVToggle.IsOn then
        AimbotShowFOVToggle.Checkbox.BackgroundColor3 = ACCENT_COLOR
        AimbotShowFOVToggle.CheckMark.Position = UDim2.new(1, -19, 0.5, -8)
    else
        AimbotShowFOVToggle.Checkbox.BackgroundColor3 = BG_LIGHT
        AimbotShowFOVToggle.CheckMark.Position = UDim2.new(0, 3, 0.5, -8)
    end
end)

-- Toggle Aimbot team check
AimbotTeamCheckToggle.Checkbox.MouseButton1Click:Connect(function()
    AimbotTeamCheckToggle.IsOn = not AimbotTeamCheckToggle.IsOn
    AimbotTeamCheck = AimbotTeamCheckToggle.IsOn
    
    if AimbotTeamCheckToggle.IsOn then
        AimbotTeamCheckToggle.Checkbox.BackgroundColor3 = ACCENT_COLOR
        AimbotTeamCheckToggle.CheckMark.Position = UDim2.new(1, -19, 0.5, -8)
    else
        AimbotTeamCheckToggle.Checkbox.BackgroundColor3 = BG_LIGHT
        AimbotTeamCheckToggle.CheckMark.Position = UDim2.new(0, 3, 0.5, -8)
    end
end)

-- Toggle Aimbot wall check
AimbotWallCheckToggle.Checkbox.MouseButton1Click:Connect(function()
    AimbotWallCheckToggle.IsOn = not AimbotWallCheckToggle.IsOn
    AimbotWallCheck = AimbotWallCheckToggle.IsOn
    
    if AimbotWallCheckToggle.IsOn then
        AimbotWallCheckToggle.Checkbox.BackgroundColor3 = ACCENT_COLOR
        AimbotWallCheckToggle.CheckMark.Position = UDim2.new(1, -19, 0.5, -8)
    else
        AimbotWallCheckToggle.Checkbox.BackgroundColor3 = BG_LIGHT
        AimbotWallCheckToggle.CheckMark.Position = UDim2.new(0, 3, 0.5, -8)
    end
end)

-- Main aimbot loop
local softaimConnection = nil
local scriptRunning = true
local lastKeybindState = false

softaimConnection = RunService.RenderStepped:Connect(function()
    if not scriptRunning then return end
    
    -- Check keybind state directly (works even if game processes the key)
    if AimbotEnabled then
        local isKeybindDown = false
        
        if AimbotKeybind == Enum.UserInputType.Keyboard and AimbotKeyCode ~= Enum.KeyCode.Unknown then
            isKeybindDown = UserInputService:IsKeyDown(AimbotKeyCode)
        elseif AimbotKeybind == Enum.UserInputType.MouseButton1 then
            isKeybindDown = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
        elseif AimbotKeybind == Enum.UserInputType.MouseButton2 then
            isKeybindDown = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
        elseif AimbotKeybind == Enum.UserInputType.MouseButton3 then
            isKeybindDown = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton3)
        end
        
        -- Handle Toggle mode
        if AimbotMode == "Toggle" then
            -- Detect key press (transition from not pressed to pressed)
            if isKeybindDown and not lastKeybindState then
                AimbotLocked = not AimbotLocked
                if AimbotLocked then
                    AimbotTarget = GetClosestPlayerToCrosshair(AimbotFOV, AimbotTeamCheck, AimbotWallCheck, AimbotTargetPart, AimbotPriority, AimbotMaxDistance)
                else
                    AimbotTarget = nil
                end
            end
        -- Handle Hold mode
        elseif AimbotMode == "Hold" then
            if isKeybindDown then
                if not AimbotLocked then
                    AimbotLocked = true
                    AimbotTarget = GetClosestPlayerToCrosshair(AimbotFOV, AimbotTeamCheck, AimbotWallCheck, AimbotTargetPart, AimbotPriority, AimbotMaxDistance)
                end
            else
                AimbotLocked = false
                AimbotTarget = nil
            end
        end
        
        lastKeybindState = isKeybindDown
    end
    
    -- Aimbot logic (Camera manipulation - no hooks)
    if AimbotEnabled and AimbotLocked then
        -- Only get new target if we don't have one or it's dead (prevents switching in Hold mode)
        if not AimbotTarget or not AimbotTarget.Character or not AimbotTarget.Character:FindFirstChild("Humanoid") or AimbotTarget.Character.Humanoid.Health <= 0 then
            AimbotTarget = GetClosestPlayerToCrosshair(AimbotFOV, AimbotTeamCheck, AimbotWallCheck, AimbotTargetPart, AimbotPriority, AimbotMaxDistance)
        end
        
        if AimbotTarget and AimbotTarget.Character then
            -- Get target part with fallbacks
            local targetPart = AimbotTarget.Character:FindFirstChild(AimbotTargetPart)
            if not targetPart then
                if AimbotTargetPart == "LeftUpperLeg" then
                    targetPart = AimbotTarget.Character:FindFirstChild("Left Leg") or AimbotTarget.Character:FindFirstChild("HumanoidRootPart")
                elseif AimbotTargetPart == "Torso" then
                    targetPart = AimbotTarget.Character:FindFirstChild("UpperTorso") or AimbotTarget.Character:FindFirstChild("HumanoidRootPart")
                else
                    targetPart = AimbotTarget.Character:FindFirstChild("Head")
                end
            end
            
            local humanoid = AimbotTarget.Character:FindFirstChild("Humanoid")
            local rootPart = AimbotTarget.Character:FindFirstChild("HumanoidRootPart")
            
            if targetPart and humanoid and humanoid.Health > 0 and rootPart then
                -- Prediction for moving targets
                local targetPosition = targetPart.Position
                if AimbotPrediction > 0 and rootPart.AssemblyLinearVelocity then
                    targetPosition = targetPosition + (rootPart.AssemblyLinearVelocity * AimbotPrediction)
                end
                
                local targetPos = Camera:WorldToViewportPoint(targetPosition)
                local mousePos = UserInputService:GetMouseLocation()
                
                -- Smoothing: 0 = instant lock (1.0 multiplier), 1 = very smooth (0.05 multiplier)
                local smoothingMultiplier = 1 - (AimbotSmoothing * 0.95)
                
                local deltaX = (targetPos.X - mousePos.X) * smoothingMultiplier
                local deltaY = (targetPos.Y - mousePos.Y) * smoothingMultiplier
                
                mousemoverel(deltaX, deltaY)
            else
                if AimbotMode == "Toggle" then
                    AimbotTarget = nil
                    AimbotLocked = false
                end
            end
        end
    end
    
    -- Update Aimbot FOV circle
    if AimbotShowFOV and AimbotEnabled then
        local mousePos = UserInputService:GetMouseLocation()
        AimbotFOVCircle.Position = mousePos
        AimbotFOVCircle.Radius = AimbotFOV
        AimbotFOVCircle.Visible = true
    else
        AimbotFOVCircle.Visible = false
    end
end)

-- ═══════════════════════════════════════════════════════════════
-- MENU TOGGLE (INSERT KEY)
-- ═══════════════════════════════════════════════════════════════

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if input.KeyCode == Enum.KeyCode.Insert then
        MainFrame.Visible = not MainFrame.Visible
    end
end)

print("[SniperDuels] Script loaded successfully! Press INSERT to toggle menu")

-- ═══════════════════════════════════════════════════════════════
-- ESP FUNCTIONALITY
-- ═══════════════════════════════════════════════════════════════

-- Function to create ESP for a player
local function CreateESP(player)
    if ESPObjects[player] then return end
    
    local espData = {
        Box = nil,
        Skeleton = {},
        HealthBar = nil,
        HealthBarBG = nil,
        Username = nil
    }
    
    -- Create Box ESP
    espData.Box = Drawing.new("Square")
    espData.Box.Visible = false
    espData.Box.Color = BoxESPColor
    espData.Box.Thickness = ESPThickness
    espData.Box.Transparency = 1
    espData.Box.Filled = false
    
    -- Create Skeleton ESP lines (13 lines for detailed skeleton)
    for i = 1, 13 do
        local line = Drawing.new("Line")
        line.Visible = false
        line.Color = SkeletonESPColor
        line.Thickness = ESPThickness
        line.Transparency = 1
        table.insert(espData.Skeleton, line)
    end
    
    -- Create Health Bar Background
    espData.HealthBarBG = Drawing.new("Square")
    espData.HealthBarBG.Visible = false
    espData.HealthBarBG.Color = Color3.fromRGB(0, 0, 0)
    espData.HealthBarBG.Thickness = 1
    espData.HealthBarBG.Transparency = 1
    espData.HealthBarBG.Filled = true
    
    -- Create Health Bar
    espData.HealthBar = Drawing.new("Square")
    espData.HealthBar.Visible = false
    espData.HealthBar.Color = Color3.fromRGB(0, 255, 0)
    espData.HealthBar.Thickness = 1
    espData.HealthBar.Transparency = 1
    espData.HealthBar.Filled = true
    
    -- Create Username Text
    espData.Username = Drawing.new("Text")
    espData.Username.Visible = false
    espData.Username.Color = UsernameESPColor
    espData.Username.Text = player.Name
    espData.Username.Size = 13
    espData.Username.Center = true
    espData.Username.Outline = true
    espData.Username.Transparency = 1
    
    ESPObjects[player] = espData
end

-- Function to remove ESP for a player
local function RemoveESP(player)
    if not ESPObjects[player] then return end
    
    local espData = ESPObjects[player]
    
    if espData.Box then 
        espData.Box.Visible = false
        espData.Box:Remove() 
    end
    if espData.Skeleton then
        for _, line in pairs(espData.Skeleton) do
            line.Visible = false
            line:Remove()
        end
    end
    if espData.HealthBar then 
        espData.HealthBar.Visible = false
        espData.HealthBar:Remove() 
    end
    if espData.HealthBarBG then 
        espData.HealthBarBG.Visible = false
        espData.HealthBarBG:Remove() 
    end
    if espData.Username then 
        espData.Username.Visible = false
        espData.Username:Remove() 
    end
    
    -- Clear body part cache
    if player.Character then
        ClearBodyPartCache(player.Character)
    end
    
    ESPObjects[player] = nil
end

-- Function to calculate bounding box from parts (optimized with better fitting)
local function GetBoundingBox(character, rootPart)
    if not character or not rootPart then return nil end
    
    -- Get key body parts for accurate box
    local head = character:FindFirstChild("Head")
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    
    if not head then return nil end
    
    -- Get all important parts to calculate proper bounds
    local parts = {}
    for _, part in pairs(character:GetChildren()) do
        if part:IsA("BasePart") then
            table.insert(parts, part)
        end
    end
    
    if #parts == 0 then return nil end
    
    -- Calculate actual bounding box from all parts
    local minX, minY = math.huge, math.huge
    local maxX, maxY = -math.huge, -math.huge
    local validPoints = 0
    
    for _, part in pairs(parts) do
        -- Get all 8 corners of the part's bounding box
        local cf = part.CFrame
        local size = part.Size
        
        local corners = {
            cf * CFrame.new(size.X/2, size.Y/2, size.Z/2),
            cf * CFrame.new(-size.X/2, size.Y/2, size.Z/2),
            cf * CFrame.new(size.X/2, -size.Y/2, size.Z/2),
            cf * CFrame.new(-size.X/2, -size.Y/2, size.Z/2),
            cf * CFrame.new(size.X/2, size.Y/2, -size.Z/2),
            cf * CFrame.new(-size.X/2, size.Y/2, -size.Z/2),
            cf * CFrame.new(size.X/2, -size.Y/2, -size.Z/2),
            cf * CFrame.new(-size.X/2, -size.Y/2, -size.Z/2)
        }
        
        for _, corner in pairs(corners) do
            local pos, onScreen = Camera:WorldToViewportPoint(corner.Position)
            if pos.Z > 0 then
                validPoints = validPoints + 1
                minX = math.min(minX, pos.X)
                minY = math.min(minY, pos.Y)
                maxX = math.max(maxX, pos.X)
                maxY = math.max(maxY, pos.Y)
            end
        end
    end
    
    if validPoints == 0 then return nil end
    
    -- Add padding for better coverage
    local padding = 5
    minX = minX - padding
    minY = minY - padding
    maxX = maxX + padding
    maxY = maxY + padding
    
    local width = maxX - minX
    local height = maxY - minY
    
    return {
        topLeft = Vector2.new(minX, minY),
        size = Vector2.new(width, height),
        center = Vector2.new((minX + maxX) / 2, (minY + maxY) / 2)
    }
end

-- Cache for body parts to reduce FindFirstChild calls
local bodyPartCache = {}

local function GetCachedBodyParts(character)
    if not bodyPartCache[character] then
        bodyPartCache[character] = {
            head = character:FindFirstChild("Head"),
            upperTorso = character:FindFirstChild("UpperTorso"),
            lowerTorso = character:FindFirstChild("LowerTorso"),
            leftUpperArm = character:FindFirstChild("LeftUpperArm"),
            leftLowerArm = character:FindFirstChild("LeftLowerArm"),
            leftHand = character:FindFirstChild("LeftHand"),
            rightUpperArm = character:FindFirstChild("RightUpperArm"),
            rightLowerArm = character:FindFirstChild("RightLowerArm"),
            rightHand = character:FindFirstChild("RightHand"),
            leftUpperLeg = character:FindFirstChild("LeftUpperLeg"),
            leftLowerLeg = character:FindFirstChild("LeftLowerLeg"),
            leftFoot = character:FindFirstChild("LeftFoot"),
            rightUpperLeg = character:FindFirstChild("RightUpperLeg"),
            rightLowerLeg = character:FindFirstChild("RightLowerLeg"),
            rightFoot = character:FindFirstChild("RightFoot"),
            -- R6 fallback
            torso = character:FindFirstChild("Torso"),
            leftArm = character:FindFirstChild("Left Arm"),
            rightArm = character:FindFirstChild("Right Arm"),
            leftLeg = character:FindFirstChild("Left Leg"),
            rightLeg = character:FindFirstChild("Right Leg")
        }
    end
    return bodyPartCache[character]
end

-- Clear cache when character is removed
local function ClearBodyPartCache(character)
    bodyPartCache[character] = nil
end

-- Function to update ESP for a player (optimized)
local function UpdateESP(player)
    if not ESPObjects[player] then return end
    
    local character = player.Character
    if not character then
        -- Hide ESP if no character
        local espData = ESPObjects[player]
        if espData.Box then espData.Box.Visible = false end
        for _, line in pairs(espData.Skeleton) do line.Visible = false end
        if espData.HealthBar then espData.HealthBar.Visible = false end
        if espData.HealthBarBG then espData.HealthBarBG.Visible = false end
        if espData.Username then espData.Username.Visible = false end
        return
    end
    
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local rootPart = character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("Torso") or character:FindFirstChild("Head")
    
    if not humanoid or not rootPart or humanoid.Health <= 0 then
        local espData = ESPObjects[player]
        if espData.Box then espData.Box.Visible = false end
        for _, line in pairs(espData.Skeleton) do line.Visible = false end
        if espData.HealthBar then espData.HealthBar.Visible = false end
        if espData.HealthBarBG then espData.HealthBarBG.Visible = false end
        if espData.Username then espData.Username.Visible = false end
        return
    end
    
    -- Distance check for optimization
    local distance = (rootPart.Position - Camera.CFrame.Position).Magnitude
    if distance > ESPMaxDistance then
        local espData = ESPObjects[player]
        if espData.Box then espData.Box.Visible = false end
        for _, line in pairs(espData.Skeleton) do line.Visible = false end
        if espData.HealthBar then espData.HealthBar.Visible = false end
        if espData.HealthBarBG then espData.HealthBarBG.Visible = false end
        if espData.Username then espData.Username.Visible = false end
        return
    end
    
    -- Team check
    if ESPTeamCheckEnabled and player.Team and LocalPlayer.Team and player.Team == LocalPlayer.Team then
        local espData = ESPObjects[player]
        if espData.Box then espData.Box.Visible = false end
        for _, line in pairs(espData.Skeleton) do line.Visible = false end
        if espData.HealthBar then espData.HealthBar.Visible = false end
        if espData.HealthBarBG then espData.HealthBarBG.Visible = false end
        if espData.Username then espData.Username.Visible = false end
        return
    end
    
    local espData = ESPObjects[player]
    
    -- Calculate bounding box
    local box = GetBoundingBox(character, rootPart)
    
    if not box then
        espData.Box.Visible = false
        for _, line in pairs(espData.Skeleton) do line.Visible = false end
        espData.HealthBar.Visible = false
        espData.HealthBarBG.Visible = false
        espData.Username.Visible = false
        return
    end
    
    -- Update Box ESP
    if ESPEnabled and BoxESPEnabled then
        espData.Box.Size = box.size
        espData.Box.Position = box.topLeft
        espData.Box.Visible = true
    else
        espData.Box.Visible = false
    end
    
    -- Update Skeleton ESP with detailed bones (R15 and R6 compatible)
    if ESPEnabled and SkeletonESPEnabled then
        -- Use cached body parts for performance
        local parts = GetCachedBodyParts(character)
        
        local connections = {}
        
        -- R15 skeleton (13 bones)
        if parts.upperTorso then
            connections = {
                {parts.head, parts.upperTorso},
                {parts.upperTorso, parts.lowerTorso},
                {parts.upperTorso, parts.leftUpperArm},
                {parts.leftUpperArm, parts.leftLowerArm},
                {parts.leftLowerArm, parts.leftHand},
                {parts.upperTorso, parts.rightUpperArm},
                {parts.rightUpperArm, parts.rightLowerArm},
                {parts.rightLowerArm, parts.rightHand},
                {parts.lowerTorso, parts.leftUpperLeg},
                {parts.leftUpperLeg, parts.leftLowerLeg},
                {parts.leftLowerLeg, parts.leftFoot},
                {parts.lowerTorso, parts.rightUpperLeg},
                {parts.rightUpperLeg, parts.rightLowerLeg},
            }
        -- R6 skeleton (5 bones)
        elseif parts.torso then
            connections = {
                {parts.head, parts.torso},
                {parts.torso, parts.leftArm},
                {parts.torso, parts.rightArm},
                {parts.torso, parts.leftLeg},
                {parts.torso, parts.rightLeg},
            }
        end
        
        for i, connection in ipairs(connections) do
            if connection[1] and connection[2] and espData.Skeleton[i] then
                local pos1, onScreen1 = Camera:WorldToViewportPoint(connection[1].Position)
                local pos2, onScreen2 = Camera:WorldToViewportPoint(connection[2].Position)
                
                if pos1.Z > 0 and pos2.Z > 0 then
                    espData.Skeleton[i].From = Vector2.new(pos1.X, pos1.Y)
                    espData.Skeleton[i].To = Vector2.new(pos2.X, pos2.Y)
                    espData.Skeleton[i].Visible = true
                else
                    espData.Skeleton[i].Visible = false
                end
            else
                if espData.Skeleton[i] then
                    espData.Skeleton[i].Visible = false
                end
            end
        end
        
        -- Hide unused skeleton lines
        for i = #connections + 1, #espData.Skeleton do
            if espData.Skeleton[i] then
                espData.Skeleton[i].Visible = false
            end
        end
    else
        for _, line in pairs(espData.Skeleton) do
            line.Visible = false
        end
    end
    
    -- Update Health Bar (on the left of box)
    if ESPEnabled and HealthBarESPEnabled then
        local healthPercent = humanoid.Health / humanoid.MaxHealth
        local barHeight = box.size.Y
        local barWidth = 4
        local barX = box.topLeft.X - barWidth - 4
        
        -- Background
        espData.HealthBarBG.Size = Vector2.new(barWidth, barHeight)
        espData.HealthBarBG.Position = Vector2.new(barX, box.topLeft.Y)
        espData.HealthBarBG.Visible = true
        
        -- Health bar
        espData.HealthBar.Size = Vector2.new(barWidth, barHeight * healthPercent)
        espData.HealthBar.Position = Vector2.new(barX, box.topLeft.Y + barHeight * (1 - healthPercent))
        
        -- Color based on health
        if healthPercent > 0.6 then
            espData.HealthBar.Color = Color3.fromRGB(0, 255, 0)
        elseif healthPercent > 0.3 then
            espData.HealthBar.Color = Color3.fromRGB(255, 255, 0)
        else
            espData.HealthBar.Color = Color3.fromRGB(255, 0, 0)
        end
        
        espData.HealthBar.Visible = true
    else
        espData.HealthBar.Visible = false
        espData.HealthBarBG.Visible = false
    end
    
    -- Update Username (on top of box)
    if ESPEnabled and UsernameESPEnabled then
        espData.Username.Position = Vector2.new(box.center.X, box.topLeft.Y - 15)
        espData.Username.Visible = true
    else
        espData.Username.Visible = false
    end
end

-- Create ESP for all players
for _, player in pairs(Players:GetPlayers()) do
    if player ~= LocalPlayer then
        CreateESP(player)
    end
end

-- Handle new players
Players.PlayerAdded:Connect(function(player)
    CreateESP(player)
end)

-- Handle players leaving
Players.PlayerRemoving:Connect(function(player)
    RemoveESP(player)
end)

-- Handle character respawns
for _, player in pairs(Players:GetPlayers()) do
    if player ~= LocalPlayer then
        player.CharacterAdded:Connect(function(character)
            -- Clear cache for new character
            ClearBodyPartCache(character)
            
            -- Small delay to ensure character is fully loaded
            task.wait(0.1)
            if ESPObjects[player] then
                -- Reset ESP visibility on respawn
                local espData = ESPObjects[player]
                if espData.Box then espData.Box.Visible = false end
                for _, line in pairs(espData.Skeleton) do line.Visible = false end
                if espData.HealthBar then espData.HealthBar.Visible = false end
                if espData.HealthBarBG then espData.HealthBarBG.Visible = false end
                if espData.Username then espData.Username.Visible = false end
            end
        end)
        
        -- Clear cache when character is removed
        player.CharacterRemoving:Connect(function(character)
            ClearBodyPartCache(character)
        end)
    end
end

-- Update ESP every frame (optimized with throttling)
local lastUpdate = 0
local updateInterval = 1/60 -- 60 FPS cap for ESP updates
local espConnection = nil

espConnection = RunService.RenderStepped:Connect(function()
    if not scriptRunning then return end
    
    local currentTime = tick()
    if currentTime - lastUpdate < updateInterval then return end
    lastUpdate = currentTime
    
    for player, _ in pairs(ESPObjects) do
        if player and player.Parent then
            UpdateESP(player)
        else
            RemoveESP(player)
        end
    end
end)

-- Toggle ESP
ToggleESP.Checkbox.MouseButton1Click:Connect(function()
    ToggleESP.IsOn = not ToggleESP.IsOn
    ESPEnabled = ToggleESP.IsOn
    
    if ToggleESP.IsOn then
        ToggleESP.Checkbox.BackgroundColor3 = ACCENT_COLOR
        ToggleESP.CheckMark.Position = UDim2.new(1, -19, 0.5, -8)
    else
        ToggleESP.Checkbox.BackgroundColor3 = BG_LIGHT
        ToggleESP.CheckMark.Position = UDim2.new(0, 3, 0.5, -8)
    end
end)

-- Toggle Box ESP
ToggleBox.Checkbox.MouseButton1Click:Connect(function()
    ToggleBox.IsOn = not ToggleBox.IsOn
    BoxESPEnabled = ToggleBox.IsOn
    
    if ToggleBox.IsOn then
        ToggleBox.Checkbox.BackgroundColor3 = ACCENT_COLOR
        ToggleBox.CheckMark.Position = UDim2.new(1, -19, 0.5, -8)
    else
        ToggleBox.Checkbox.BackgroundColor3 = BG_LIGHT
        ToggleBox.CheckMark.Position = UDim2.new(0, 3, 0.5, -8)
    end
end)

-- Toggle Skeleton ESP
ToggleSkeleton.Checkbox.MouseButton1Click:Connect(function()
    ToggleSkeleton.IsOn = not ToggleSkeleton.IsOn
    SkeletonESPEnabled = ToggleSkeleton.IsOn
    
    if ToggleSkeleton.IsOn then
        ToggleSkeleton.Checkbox.BackgroundColor3 = ACCENT_COLOR
        ToggleSkeleton.CheckMark.Position = UDim2.new(1, -19, 0.5, -8)
    else
        ToggleSkeleton.Checkbox.BackgroundColor3 = BG_LIGHT
        ToggleSkeleton.CheckMark.Position = UDim2.new(0, 3, 0.5, -8)
    end
end)

-- Toggle Health Bar
ToggleHealthBar.Checkbox.MouseButton1Click:Connect(function()
    ToggleHealthBar.IsOn = not ToggleHealthBar.IsOn
    HealthBarESPEnabled = ToggleHealthBar.IsOn
    
    if ToggleHealthBar.IsOn then
        ToggleHealthBar.Checkbox.BackgroundColor3 = ACCENT_COLOR
        ToggleHealthBar.CheckMark.Position = UDim2.new(1, -19, 0.5, -8)
    else
        ToggleHealthBar.Checkbox.BackgroundColor3 = BG_LIGHT
        ToggleHealthBar.CheckMark.Position = UDim2.new(0, 3, 0.5, -8)
    end
end)

-- Toggle Username ESP
ToggleUsername.Checkbox.MouseButton1Click:Connect(function()
    ToggleUsername.IsOn = not ToggleUsername.IsOn
    UsernameESPEnabled = ToggleUsername.IsOn
    
    if ToggleUsername.IsOn then
        ToggleUsername.Checkbox.BackgroundColor3 = ACCENT_COLOR
        ToggleUsername.CheckMark.Position = UDim2.new(1, -19, 0.5, -8)
    else
        ToggleUsername.Checkbox.BackgroundColor3 = BG_LIGHT
        ToggleUsername.CheckMark.Position = UDim2.new(0, 3, 0.5, -8)
    end
end)

-- Toggle ESP Team Check
ToggleESPTeamCheck.Checkbox.MouseButton1Click:Connect(function()
    ToggleESPTeamCheck.IsOn = not ToggleESPTeamCheck.IsOn
    ESPTeamCheckEnabled = ToggleESPTeamCheck.IsOn
    
    if ToggleESPTeamCheck.IsOn then
        ToggleESPTeamCheck.Checkbox.BackgroundColor3 = ACCENT_COLOR
        ToggleESPTeamCheck.CheckMark.Position = UDim2.new(1, -19, 0.5, -8)
    else
        ToggleESPTeamCheck.Checkbox.BackgroundColor3 = BG_LIGHT
        ToggleESPTeamCheck.CheckMark.Position = UDim2.new(0, 3, 0.5, -8)
    end
end)
