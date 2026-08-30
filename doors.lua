-- DOORS HELPER
-- Full UI + Entity Alert + Entity ESP + Item ESP + Visuals + FOV + Speed

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local Old = PlayerGui:FindFirstChild("DoorsHelperUI")
if Old then
    Old:Destroy()
end

-- SETTINGS
local FOV = 70
local EntityAlert = true
local ItemAlert = true
local EntityESP = true
local ItemESP = true
local RemoveFog = false
local FullBright = false
local NoShadows = false

-- SPEED
local SpeedBoost = false
local WalkSpeed = 16

-- ORIGINAL LIGHTING
local OriginalFogStart = Lighting.FogStart
local OriginalFogEnd = Lighting.FogEnd
local OriginalBrightness = Lighting.Brightness
local OriginalAmbient = Lighting.Ambient
local OriginalOutdoorAmbient = Lighting.OutdoorAmbient
local OriginalGlobalShadows = Lighting.GlobalShadows

-- ENTITY NAMES
local EntityNames = {
    "Rush", "Ambush", "Seek", "Figure", "Eyes",
    "Screech", "Dupe", "Halt", "Hide", "Jack",
    "Timothy", "Dread", "Void", "Snare", "Shadow",
    "Glitch", "Giggle", "Gloombat", "Grumble",
    "Queen Grumble", "Louie", "Blitz", "Lookman",
    "Haste", "A-60", "A-90", "A-120",
    "Groundskeeper", "Eyestalk", "Bramble",
    "Surge", "Mandrake", "Monument", "Caws",
    "Grampy", "Greed", "Jeff The Killer",
    "Subspace Tripmine", "Noob Figure",
    "John Doe Figure", "Soyjack", "DRAKOBLOXXER",
    "Rush Clones", "Retro Rush", "Retro Ambush",
    "Retro Figure", "Retro Eyes", "Retro Screech",
    "Jeep Seek", "Seeking Wall", "Frozen Ambush",
    "Snow Seek", "Krampus Figure", "Subzero Screech",
    "Treaters", "Jack-o'-Lantern",
    "Glitch Fragment", "RNIUSHCg==",
    "AR0XMBUSH", "SCJVEREECH"
}

local Items = {
    "Key", "Lever", "Lockpick", "Crucifix",
    "Vitamins", "Flashlight", "Candle",
    "Lighter", "Battery", "Vial", "Herb", "Bandage"
}

local function MakeLookup(List)
    local Result = {}
    for _, Name in ipairs(List) do
        Result[string.lower(Name)] = true
    end
    return Result
end

local Entities = MakeLookup(EntityNames)
local ItemList = MakeLookup(Items)

-- NOTIFICATION
local function Notify(Title, Text)
    pcall(function()
        StarterGui:SetCore("SendNotification", {
            Title = "⚠ " .. Title,
            Text = Text,
            Duration = 5,
            Icon = "rbxassetid://13264701341"
        })
    end)
end

-- GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "DoorsHelperUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.Parent = PlayerGui

local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 450, 0, 280)
Main.Position = UDim2.new(0.5, -225, 0.5, -140)
Main.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
Main.BorderSizePixel = 0
Main.Parent = ScreenGui

Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 8)

local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0, 120, 1, 0)
Sidebar.BackgroundColor3 = Color3.fromRGB(24, 24, 29)
Sidebar.BorderSizePixel = 0
Sidebar.Parent = Main

Instance.new("UICorner", Sidebar).CornerRadius = UDim.new(0, 8)

local Logo = Instance.new("TextLabel")
Logo.Size = UDim2.new(1, 0, 0, 50)
Logo.BackgroundTransparency = 1
Logo.Text = "DOORS\nHELPER"
Logo.TextColor3 = Color3.fromRGB(255, 255, 255)
Logo.TextSize = 14
Logo.Font = Enum.Font.GothamBold
Logo.Parent = Sidebar

local Content = Instance.new("Frame")
Content.Position = UDim2.new(0, 120, 0, 0)
Content.Size = UDim2.new(1, -120, 1, 0)
Content.BackgroundTransparency = 1
Content.Parent = Main

local Search = Instance.new("TextBox")
Search.Position = UDim2.new(0, 15, 0, 10)
Search.Size = UDim2.new(1, -65, 0, 32)
Search.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
Search.BorderSizePixel = 0
Search.PlaceholderText = "Search..."
Search.Text = ""
Search.TextColor3 = Color3.fromRGB(255, 255, 255)
Search.PlaceholderColor3 = Color3.fromRGB(150, 150, 155)
Search.TextSize = 13
Search.Font = Enum.Font.Gotham
Search.Parent = Content

Instance.new("UICorner", Search).CornerRadius = UDim.new(0, 6)

local Close = Instance.new("TextButton")
Close.Position = UDim2.new(1, -42, 0, 10)
Close.Size = UDim2.new(0, 27, 0, 32)
Close.BackgroundColor3 = Color3.fromRGB(55, 55, 60)
Close.BorderSizePixel = 0
Close.Text = "X"
Close.TextColor3 = Color3.fromRGB(255, 255, 255)
Close.TextSize = 14
Close.Font = Enum.Font.GothamBold
Close.Parent = Content

Instance.new("UICorner", Close).CornerRadius = UDim.new(0, 6)

-- PAGES
local PageHolder = Instance.new("Frame")
PageHolder.Position = UDim2.new(0, 12, 0, 50)
PageHolder.Size = UDim2.new(1, -24, 1, -60)
PageHolder.BackgroundTransparency = 1
PageHolder.Parent = Content

local Pages = {}

local function CreatePage(Name)
    local Page = Instance.new("ScrollingFrame")
    Page.Name = Name
    Page.Size = UDim2.new(1, 0, 1, 0)
    Page.BackgroundTransparency = 1
    Page.BorderSizePixel = 0
    Page.ScrollBarThickness = 3
    Page.CanvasSize = UDim2.new(0, 0, 0, 0)
    Page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    Page.Visible = false
    Page.Parent = PageHolder

    local Layout = Instance.new("UIListLayout")
    Layout.Padding = UDim.new(0, 6)
    Layout.Parent = Page

    Pages[Name] = Page
    return Page
end

local EntitiesPage = CreatePage("Entities")
local GeneralPage = CreatePage("General")
local VisualsPage = CreatePage("Visuals")
local InfoPage = CreatePage("Info")

local function AddTitle(Page, Text)
    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, -5, 0, 25)
    Label.BackgroundTransparency = 1
    Label.Text = Text
    Label.TextColor3 = Color3.fromRGB(255, 255, 255)
    Label.TextSize = 16
    Label.Font = Enum.Font.GothamBold
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Page
end

local function AddButton(Page, Text, Callback)
    local Button = Instance.new("TextButton")
    Button.Size = UDim2.new(1, -5, 0, 38)
    Button.BackgroundColor3 = Color3.fromRGB(45, 45, 52)
    Button.BorderSizePixel = 0
    Button.Text = Text
    Button.TextColor3 = Color3.fromRGB(255, 255, 255)
    Button.TextSize = 13
    Button.Font = Enum.Font.Gotham
    Button.Parent = Page

    Instance.new("UICorner", Button).CornerRadius = UDim.new(0, 6)

    Button.MouseButton1Click:Connect(function()
        Callback(Button)
    end)

    return Button
end

-- ENTITIES PAGE
AddTitle(EntitiesPage, "Entity Settings")

AddButton(EntitiesPage, "Entity Alert: ON", function(Button)
    EntityAlert = not EntityAlert
    Button.Text = "Entity Alert: " .. (EntityAlert and "ON" or "OFF")
end)

AddButton(EntitiesPage, "Entity ESP: ON", function(Button)
    EntityESP = not EntityESP
    Button.Text = "Entity ESP: " .. (EntityESP and "ON" or "OFF")
end)

AddButton(EntitiesPage, "Test Notification", function()
    Notify("ENTITY DETECTED!", "Entity detection is working")
end)

-- GENERAL PAGE
AddTitle(GeneralPage, "General")

AddButton(GeneralPage, "Item Alert: ON", function(Button)
    ItemAlert = not ItemAlert
    Button.Text = "Item Alert: " .. (ItemAlert and "ON" or "OFF")
end)

AddButton(GeneralPage, "Item ESP: ON", function(Button)
    ItemESP = not ItemESP
    Button.Text = "Item ESP: " .. (ItemESP and "ON" or "OFF")
end)

-- SPEED BOOST BUTTON
AddButton(GeneralPage, "Speed Boost: OFF", function(Button)
    SpeedBoost = not SpeedBoost
    Button.Text = "Speed Boost: " .. (SpeedBoost and "ON" or "OFF")
end)

-- SPEED SLIDER
local SpeedHolder = Instance.new("Frame")
SpeedHolder.Size = UDim2.new(1, -5, 0, 65)
SpeedHolder.BackgroundColor3 = Color3.fromRGB(40, 40, 47)
SpeedHolder.BorderSizePixel = 0
SpeedHolder.Parent = GeneralPage

Instance.new("UICorner", SpeedHolder).CornerRadius = UDim.new(0, 6)

local SpeedLabel = Instance.new("TextLabel")
SpeedLabel.Position = UDim2.new(0, 10, 0, 5)
SpeedLabel.Size = UDim2.new(1, -20, 0, 20)
SpeedLabel.BackgroundTransparency = 1
SpeedLabel.Text = "Walk Speed: 16 / 100"
SpeedLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
SpeedLabel.TextSize = 13
SpeedLabel.Font = Enum.Font.Gotham
SpeedLabel.TextXAlignment = Enum.TextXAlignment.Left
SpeedLabel.Parent = SpeedHolder

local SpeedBar = Instance.new("Frame")
SpeedBar.Position = UDim2.new(0, 10, 0, 38)
SpeedBar.Size = UDim2.new(1, -20, 0, 12)
SpeedBar.BackgroundColor3 = Color3.fromRGB(70, 70, 78)
SpeedBar.BorderSizePixel = 0
SpeedBar.Parent = SpeedHolder

Instance.new("UICorner", SpeedBar).CornerRadius = UDim.new(1, 0)

local SpeedFill = Instance.new("Frame")
SpeedFill.Size = UDim2.new((16 - 1) / 99, 0, 1, 0)
SpeedFill.BackgroundColor3 = Color3.fromRGB(120, 80, 255)
SpeedFill.BorderSizePixel = 0
SpeedFill.Parent = SpeedBar

Instance.new("UICorner", SpeedFill).CornerRadius = UDim.new(1, 0)

local SpeedSliding = false

local function SetSpeed(Value)
    WalkSpeed = math.clamp(math.floor(Value), 1, 100)

    SpeedFill.Size = UDim2.new(
        (WalkSpeed - 1) / 99,
        0, 1, 0
    )

    SpeedLabel.Text = "Walk Speed: " .. WalkSpeed .. " / 100"
end

SpeedBar.InputBegan:Connect(function(Input)
    if Input.UserInputType == Enum.UserInputType.MouseButton1
        or Input.UserInputType == Enum.UserInputType.Touch then
        SpeedSliding = true
    end
end)

UserInputService.InputChanged:Connect(function(Input)
    if SpeedSliding then
        local Percent = math.clamp(
            (Input.Position.X - SpeedBar.AbsolutePosition.X)
            / SpeedBar.AbsoluteSize.X,
            0, 1
        )

        SetSpeed(1 + Percent * 99)
    end
end)

UserInputService.InputEnded:Connect(function()
    SpeedSliding = false
end)

-- FOV
local FOVHolder = Instance.new("Frame")
FOVHolder.Size = UDim2.new(1, -5, 0, 65)
FOVHolder.BackgroundColor3 = Color3.fromRGB(40, 40, 47)
FOVHolder.BorderSizePixel = 0
FOVHolder.Parent = GeneralPage

Instance.new("UICorner", FOVHolder).CornerRadius = UDim.new(0, 6)

local FOVLabel = Instance.new("TextLabel")
FOVLabel.Position = UDim2.new(0, 10, 0, 5)
FOVLabel.Size = UDim2.new(1, -20, 0, 20)
FOVLabel.BackgroundTransparency = 1
FOVLabel.Text = "Field of View: 70 / 120"
FOVLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
FOVLabel.TextSize = 13
FOVLabel.Font = Enum.Font.Gotham
FOVLabel.TextXAlignment = Enum.TextXAlignment.Left
FOVLabel.Parent = FOVHolder

local Bar = Instance.new("Frame")
Bar.Position = UDim2.new(0, 10, 0, 38)
Bar.Size = UDim2.new(1, -20, 0, 12)
Bar.BackgroundColor3 = Color3.fromRGB(70, 70, 78)
Bar.BorderSizePixel = 0
Bar.Parent = FOVHolder

Instance.new("UICorner", Bar).CornerRadius = UDim.new(1, 0)

local Fill = Instance.new("Frame")
Fill.Size = UDim2.new((70 - 1) / 119, 0, 1, 0)
Fill.BackgroundColor3 = Color3.fromRGB(120, 80, 255)
Fill.BorderSizePixel = 0
Fill.Parent = Bar

Instance.new("UICorner", Fill).CornerRadius = UDim.new(1, 0)

local Sliding = false

local function SetFOV(Value)
    FOV = math.clamp(math.floor(Value), 1, 120)

    if Workspace.CurrentCamera then
        Workspace.CurrentCamera.FieldOfView = FOV
    end

    Fill.Size = UDim2.new((FOV - 1) / 119, 0, 1, 0)
    FOVLabel.Text = "Field of View: " .. FOV .. " / 120"
end

Bar.InputBegan:Connect(function(Input)
    if Input.UserInputType == Enum.UserInputType.MouseButton1
        or Input.UserInputType == Enum.UserInputType.Touch then
        Sliding = true
    end
end)

UserInputService.InputChanged:Connect(function(Input)
    if Sliding then
        local Percent = math.clamp(
            (Input.Position.X - Bar.AbsolutePosition.X)
            / Bar.AbsoluteSize.X,
            0, 1
        )

        SetFOV(1 + Percent * 119)
    end
end)

UserInputService.InputEnded:Connect(function()
    Sliding = false
end)

-- VISUALS
AddTitle(VisualsPage, "Visual Settings")

AddButton(VisualsPage, "Remove Fog: OFF", function(Button)
    RemoveFog = not RemoveFog

    if RemoveFog then
        Lighting.FogStart = 0
        Lighting.FogEnd = 100000
    else
        Lighting.FogStart = OriginalFogStart
        Lighting.FogEnd = OriginalFogEnd
    end

    Button.Text = "Remove Fog: " .. (RemoveFog and "ON" or "OFF")
end)

AddButton(VisualsPage, "Full Bright: OFF", function(Button)
    FullBright = not FullBright

    if FullBright then
        Lighting.Brightness = 2
        Lighting.Ambient = Color3.fromRGB(255, 255, 255)
        Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
    else
        Lighting.Brightness = OriginalBrightness
        Lighting.Ambient = OriginalAmbient
        Lighting.OutdoorAmbient = OriginalOutdoorAmbient
    end

    Button.Text = "Full Bright: " .. (FullBright and "ON" or "OFF")
end)

AddButton(VisualsPage, "No Shadows: OFF", function(Button)
    NoShadows = not NoShadows
    Lighting.GlobalShadows = not NoShadows
    Button.Text = "No Shadows: " .. (NoShadows and "ON" or "OFF")
end)

-- INFO
AddTitle(InfoPage, "Information")

local Info = Instance.new("TextLabel")
Info.Size = UDim2.new(1, -5, 0, 100)
Info.BackgroundColor3 = Color3.fromRGB(40, 40, 47)
Info.Text = "DOORS HELPER\n\nPlace ID: "
    .. game.PlaceId
    .. "\nEntity detection: ENABLED"
Info.TextColor3 = Color3.fromRGB(220, 220, 220)
Info.TextSize = 13
Info.Font = Enum.Font.Gotham
Info.Parent = InfoPage

Instance.new("UICorner", Info).CornerRadius = UDim.new(0, 6)

-- NAVIGATION
local NavButtons = {}

local function OpenPage(Name)
    for PageName, Page in pairs(Pages) do
        Page.Visible = PageName == Name
    end

    for _, Button in pairs(NavButtons) do
        Button.BackgroundColor3 = Color3.fromRGB(24, 24, 29)
    end

    if NavButtons[Name] then
        NavButtons[Name].BackgroundColor3 = Color3.fromRGB(55, 55, 62)
    end
end

local function CreateNav(Name, Order)
    local Button = Instance.new("TextButton")

    Button.Size = UDim2.new(1, -12, 0, 38)
    Button.Position = UDim2.new(0, 6, 0, 55 + ((Order - 1) * 43))
    Button.BackgroundColor3 = Color3.fromRGB(24, 24, 29)
    Button.BorderSizePixel = 0
    Button.Text = Name
    Button.TextColor3 = Color3.fromRGB(220, 220, 220)
    Button.TextSize = 13
    Button.Font = Enum.Font.Gotham
    Button.Parent = Sidebar

    Instance.new("UICorner", Button).CornerRadius = UDim.new(0, 5)

    Button.MouseButton1Click:Connect(function()
        OpenPage(Name)
    end)

    NavButtons[Name] = Button
end

CreateNav("Entities", 1)
CreateNav("General", 2)
CreateNav("Visuals", 3)
CreateNav("Info", 4)

OpenPage("Entities")

-- ESP
local ESPObjects = {}
local Alerted = {}

local function GetPart(Object)
    if Object:IsA("Model") then
        return Object.PrimaryPart
            or Object:FindFirstChild("HumanoidRootPart")
            or Object:FindFirstChildWhichIsA("BasePart")
    end

    if Object:IsA("BasePart") then
        return Object
    end
end

local function CreateESP(Object, Type)
    if ESPObjects[Object] then
        return
    end

    local Part = GetPart(Object)
    if not Part then return end

    local Billboard = Instance.new("BillboardGui")
    Billboard.Name = "DoorsHelperESP"
    Billboard.Size = UDim2.new(0, 170, 0, 35)
    Billboard.StudsOffset = Vector3.new(0, 2, 0)
    Billboard.AlwaysOnTop = true
    Billboard.Adornee = Part
    Billboard.Parent = PlayerGui

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, 0, 1, 0)
    Label.BackgroundTransparency = 1
    Label.TextColor3 = Color3.fromRGB(255, 255, 255)
    Label.TextStrokeTransparency = 0
    Label.TextSize = 14
    Label.Font = Enum.Font.GothamBold
    Label.Parent = Billboard

    ESPObjects[Object] = {
        Billboard = Billboard,
        Label = Label,
        Type = Type
    }
end

local function MatchName(Name, Lookup)
    local LowerName = string.lower(Name)

    if Lookup[LowerName] then
        return true
    end

    for KnownName in pairs(Lookup) do
        if string.find(LowerName, KnownName, 1, true) then
            return true
        end
    end

    return false
end

local function CheckObject(Object)
    if not Object:IsA("Model") and not Object:IsA("BasePart") then
        return
    end

    if MatchName(Object.Name, Entities) then
        if EntityAlert and not Alerted[Object] then
            Alerted[Object] = true
            Notify("ENTITY DETECTED!", Object.Name .. " is nearby!")
        end

        if EntityESP then
            CreateESP(Object, "Entity")
        end

        return
    end

    if MatchName(Object.Name, ItemList) then
        if ItemAlert and not Alerted[Object] then
            Alerted[Object] = true
            Notify("ITEM FOUND!", Object.Name .. " detected!")
        end

        if ItemESP then
            CreateESP(Object, "Item")
        end
    end
end

Workspace.DescendantAdded:Connect(function(Object)
    CheckObject(Object)

    if Object:IsA("Model") then
        for _, Child in ipairs(Object:GetDescendants()) do
            CheckObject(Child)
        end
    end
end)

Workspace.DescendantRemoving:Connect(function(Object)
    if ESPObjects[Object] then
        ESPObjects[Object].Billboard:Destroy()
        ESPObjects[Object] = nil
    end

    Alerted[Object] = nil
end)

for _, Object in ipairs(Workspace:GetDescendants()) do
    CheckObject(Object)
end

-- UPDATE FOV + SPEED + ESP
RunService.RenderStepped:Connect(function()
    local Camera = Workspace.CurrentCamera

    if Camera then
        Camera.FieldOfView = FOV
    end

    local Character = Player.Character
    local Root = Character and Character:FindFirstChild("HumanoidRootPart")
    local Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")

    -- SPEED BOOST
    if Humanoid and SpeedBoost then
        Humanoid.WalkSpeed = WalkSpeed
    end

    if not Root then return end

    for Object, Data in pairs(ESPObjects) do
        if not Object.Parent then
            if Data.Billboard then
                Data.Billboard:Destroy()
            end

            ESPObjects[Object] = nil
        else
            local Part = GetPart(Object)

            if Part then
                local Distance = math.floor(
                    (Root.Position - Part.Position).Magnitude
                )

                local Enabled =
                    (Data.Type == "Entity" and EntityESP)
                    or (Data.Type == "Item" and ItemESP)

                Data.Billboard.Enabled = Enabled
                Data.Label.Text = Object.Name .. " [" .. Distance .. "m]"
            end
        end
    end
end)

-- DRAG UI
local Dragging = false
local DragStart
local StartPosition

Logo.Active = true

Logo.InputBegan:Connect(function(Input)
    if Input.UserInputType == Enum.UserInputType.MouseButton1
        or Input.UserInputType == Enum.UserInputType.Touch then

        Dragging = true
        DragStart = Input.Position
        StartPosition = Main.Position
    end
end)

UserInputService.InputChanged:Connect(function(Input)
    if Dragging then
        local Delta = Input.Position - DragStart

        Main.Position = UDim2.new(
            StartPosition.X.Scale,
            StartPosition.X.Offset + Delta.X,
            StartPosition.Y.Scale,
            StartPosition.Y.Offset + Delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function()
    Dragging = false
end)

-- OPEN / CLOSE UI
local OpenButton = Instance.new("TextButton")
OpenButton.Size = UDim2.new(0, 90, 0, 35)
OpenButton.Position = UDim2.new(0, 10, 0.5, -18)
OpenButton.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
OpenButton.Text = "OPEN UI"
OpenButton.TextColor3 = Color3.fromRGB(255, 255, 255)
OpenButton.TextSize = 12
OpenButton.Font = Enum.Font.GothamBold
OpenButton.Visible = false
OpenButton.Parent = ScreenGui

Instance.new("UICorner", OpenButton).CornerRadius = UDim.new(0, 6)

Close.MouseButton1Click:Connect(function()
    Main.Visible = false
    OpenButton.Visible = true
end)

OpenButton.MouseButton1Click:Connect(function()
    Main.Visible = true
    OpenButton.Visible = false
end)

SetFOV(70)

Notify("DOORS HELPER", "Loaded succ
