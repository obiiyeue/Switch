--[[
    ╔═══════════════════════════════════════════════════════════╗
    ║           ElowZ Sw - Premium Edition                      ║
    ║           Advanced Blox Fruits Script                     ║
    ║           Version: 2.0                                    ║
    ╚═══════════════════════════════════════════════════════════╝
]]

-- Services
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local VirtualInputManager = game:GetService("VirtualInputManager")

-- Variables
local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

-- Global Settings
_G.AutoFarm_Bone = false
_G.AcceptQuestC = false
_G.Auto_Random_Bone = false
_G.Seriality = false
_G.FastAttackDelay = 0.111
_G.AutoClick = false
_G.AntiAFK = false

-- UI Configuration
local UIConfig = {
    AvatarID = "rbxassetid://16060333448",
    ToggleButtonSize = 50,
    UIScale = 1,
    Colors = {
        Primary = Color3.fromRGB(58, 134, 255),
        Secondary = Color3.fromRGB(45, 105, 200),
        Background = Color3.fromRGB(25, 25, 35),
        Surface = Color3.fromRGB(35, 35, 50),
        Text = Color3.fromRGB(255, 255, 255),
        TextDim = Color3.fromRGB(180, 180, 200),
        Success = Color3.fromRGB(76, 175, 80),
        Accent = Color3.fromRGB(255, 193, 7),
        Danger = Color3.fromRGB(244, 67, 54)
    }
}

-- Create ScreenGui
local function CreateScreenGui()
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "ElowZPremiumUI"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    ScreenGui.IgnoreGuiInset = true
    
    local success = pcall(function()
        ScreenGui.Parent = CoreGui
    end)
    if not success then
        ScreenGui.Parent = PlayerGui
    end
    
    return ScreenGui
end

-- Create Blur Overlay
local function CreateBlurOverlay(parent)
    local BlurFrame = Instance.new("Frame")
    BlurFrame.Name = "BlurOverlay"
    BlurFrame.Size = UDim2.new(1, 0, 1, 0)
    BlurFrame.Position = UDim2.new(0, 0, 0, 0)
    BlurFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    BlurFrame.BackgroundTransparency = 1
    BlurFrame.Visible = false
    BlurFrame.ZIndex = 1
    BlurFrame.Parent = parent
    
    return BlurFrame
end

-- Create Toggle Button
local function CreateToggleButton(parent)
    local ToggleButton = Instance.new("ImageButton")
    ToggleButton.Name = "ToggleButton"
    ToggleButton.Size = UDim2.new(0, UIConfig.ToggleButtonSize, 0, UIConfig.ToggleButtonSize)
    ToggleButton.Position = UDim2.new(0, 15, 1, -UIConfig.ToggleButtonSize - 15)
    ToggleButton.BackgroundColor3 = UIConfig.Colors.Primary
    ToggleButton.BorderSizePixel = 0
    ToggleButton.ZIndex = 10
    ToggleButton.Image = UIConfig.AvatarID
    ToggleButton.Parent = parent
    
    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(1, 0)
    Corner.Parent = ToggleButton
    
    local Border = Instance.new("UIStroke")
    Border.Color = Color3.fromRGB(255, 255, 255)
    Border.Thickness = 2
    Border.Transparency = 0.5
    Border.Parent = ToggleButton
    
    return ToggleButton
end

-- Create Main Frame
local function CreateMainFrame(parent)
    local MainFrame = Instance.new("Frame")
    MainFrame.Name = "MainFrame"
    MainFrame.Size = UDim2.new(0, 600, 0, 450)
    MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
    MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
    MainFrame.BackgroundColor3 = UIConfig.Colors.Background
    MainFrame.BorderSizePixel = 0
    MainFrame.Visible = false
    MainFrame.ZIndex = 2
    MainFrame.ClipsDescendants = true
    MainFrame.Parent = parent
    
    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 12)
    Corner.Parent = MainFrame
    
    local Border = Instance.new("UIStroke")
    Border.Color = UIConfig.Colors.Primary
    Border.Thickness = 2
    Border.Transparency = 0.3
    Border.Parent = MainFrame
    
    return MainFrame
end

-- Create Header
local function CreateHeader(parent)
    local Header = Instance.new("Frame")
    Header.Name = "Header"
    Header.Size = UDim2.new(1, 0, 0, 60)
    Header.BackgroundColor3 = UIConfig.Colors.Surface
    Header.BorderSizePixel = 0
    Header.ZIndex = 3
    Header.Parent = parent
    
    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 12)
    Corner.Parent = Header
    
    local CornerFix = Instance.new("Frame")
    CornerFix.Size = UDim2.new(1, 0, 0, 12)
    CornerFix.Position = UDim2.new(0, 0, 1, -12)
    CornerFix.BackgroundColor3 = UIConfig.Colors.Surface
    CornerFix.BorderSizePixel = 0
    CornerFix.ZIndex = 3
    CornerFix.Parent = Header
    
    local Title = Instance.new("TextLabel")
    Title.Name = "Title"
    Title.Size = UDim2.new(1, -40, 1, 0)
    Title.Position = UDim2.new(0, 20, 0, 0)
    Title.BackgroundTransparency = 1
    Title.Text = "ElowZ Sw - Premium"
    Title.TextColor3 = UIConfig.Colors.Primary
    Title.TextSize = 22
    Title.Font = Enum.Font.GothamBold
    Title.TextXAlignment = Enum.TextXAlignment.Center
    Title.ZIndex = 4
    Title.Parent = Header
    
    local Gradient = Instance.new("UIGradient")
    Gradient.Color = ColorSequence.new{
        ColorSequenceKeypoint.new(0, Color3.fromRGB(100, 200, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(58, 134, 255))
    }
    Gradient.Rotation = 90
    Gradient.Parent = Title
    
    return Header
end

-- Create Tab Container
local function CreateTabContainer(parent)
    local TabContainer = Instance.new("Frame")
    TabContainer.Name = "TabContainer"
    TabContainer.Size = UDim2.new(1, -40, 0, 45)
    TabContainer.Position = UDim2.new(0, 20, 0, 70)
    TabContainer.BackgroundTransparency = 1
    TabContainer.ZIndex = 3
    TabContainer.Parent = parent
    
    return TabContainer
end

-- Create Tab Button
local function CreateTabButton(parent, text, position, icon)
    local TabButton = Instance.new("TextButton")
    TabButton.Name = text .. "Tab"
    TabButton.Size = UDim2.new(0, 130, 0, 38)
    TabButton.Position = position
    TabButton.BackgroundColor3 = UIConfig.Colors.Surface
    TabButton.BorderSizePixel = 0
    TabButton.Text = icon .. " " .. text
    TabButton.TextColor3 = UIConfig.Colors.TextDim
    TabButton.TextSize = 13
    TabButton.Font = Enum.Font.GothamMedium
    TabButton.ZIndex = 4
    TabButton.Parent = parent
    
    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 6)
    Corner.Parent = TabButton
    
    return TabButton
end

-- Create Toggle Option
local function CreateToggle(parent, text, yPosition, callback)
    local ToggleFrame = Instance.new("Frame")
    ToggleFrame.Name = text .. "Toggle"
    ToggleFrame.Size = UDim2.new(1, -40, 0, 45)
    ToggleFrame.Position = UDim2.new(0, 20, 0, yPosition)
    ToggleFrame.BackgroundColor3 = UIConfig.Colors.Surface
    ToggleFrame.BorderSizePixel = 0
    ToggleFrame.ZIndex = 4
    ToggleFrame.Parent = parent
    
    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 8)
    Corner.Parent = ToggleFrame
    
    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, -60, 1, 0)
    Label.Position = UDim2.new(0, 15, 0, 0)
    Label.BackgroundTransparency = 1
    Label.Text = text
    Label.TextColor3 = UIConfig.Colors.Text
    Label.TextSize = 14
    Label.Font = Enum.Font.Gotham
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.ZIndex = 5
    Label.Parent = ToggleFrame
    
    local ToggleSwitch = Instance.new("Frame")
    ToggleSwitch.Name = "Switch"
    ToggleSwitch.Size = UDim2.new(0, 45, 0, 25)
    ToggleSwitch.Position = UDim2.new(1, -60, 0.5, 0)
    ToggleSwitch.AnchorPoint = Vector2.new(0, 0.5)
    ToggleSwitch.BackgroundColor3 = Color3.fromRGB(60, 60, 75)
    ToggleSwitch.BorderSizePixel = 0
    ToggleSwitch.ZIndex = 5
    ToggleSwitch.Parent = ToggleFrame
    
    local SwitchCorner = Instance.new("UICorner")
    SwitchCorner.CornerRadius = UDim.new(1, 0)
    SwitchCorner.Parent = ToggleSwitch
    
    local ToggleCircle = Instance.new("Frame")
    ToggleCircle.Name = "Circle"
    ToggleCircle.Size = UDim2.new(0, 19, 0, 19)
    ToggleCircle.Position = UDim2.new(0, 3, 0.5, 0)
    ToggleCircle.AnchorPoint = Vector2.new(0, 0.5)
    ToggleCircle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    ToggleCircle.BorderSizePixel = 0
    ToggleCircle.ZIndex = 6
    ToggleCircle.Parent = ToggleSwitch
    
    local CircleCorner = Instance.new("UICorner")
    CircleCorner.CornerRadius = UDim.new(1, 0)
    CircleCorner.Parent = ToggleCircle
    
    local toggled = false
    
    local Button = Instance.new("TextButton")
    Button.Size = UDim2.new(1, 0, 1, 0)
    Button.BackgroundTransparency = 1
    Button.Text = ""
    Button.ZIndex = 7
    Button.Parent = ToggleFrame
    
    Button.MouseButton1Click:Connect(function()
        toggled = not toggled
        
        local tweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        
        if toggled then
            TweenService:Create(ToggleSwitch, tweenInfo, {BackgroundColor3 = UIConfig.Colors.Success}):Play()
            TweenService:Create(ToggleCircle, tweenInfo, {Position = UDim2.new(1, -22, 0.5, 0)}):Play()
        else
            TweenService:Create(ToggleSwitch, tweenInfo, {BackgroundColor3 = Color3.fromRGB(60, 60, 75)}):Play()
            TweenService:Create(ToggleCircle, tweenInfo, {Position = UDim2.new(0, 3, 0.5, 0)}):Play()
        end
        
        if callback then
            callback(toggled)
        end
    end)
    
    return ToggleFrame
end

-- Create Button
local function CreateButton(parent, text, yPosition, callback)
    local ButtonFrame = Instance.new("Frame")
    ButtonFrame.Name = text .. "Button"
    ButtonFrame.Size = UDim2.new(1, -40, 0, 45)
    ButtonFrame.Position = UDim2.new(0, 20, 0, yPosition)
    ButtonFrame.BackgroundColor3 = UIConfig.Colors.Primary
    ButtonFrame.BorderSizePixel = 0
    ButtonFrame.ZIndex = 4
    ButtonFrame.Parent = parent
    
    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 8)
    Corner.Parent = ButtonFrame
    
    local Button = Instance.new("TextButton")
    Button.Size = UDim2.new(1, 0, 1, 0)
    Button.BackgroundTransparency = 1
    Button.Text = text
    Button.TextColor3 = UIConfig.Colors.Text
    Button.TextSize = 14
    Button.Font = Enum.Font.GothamBold
    Button.ZIndex = 5
    Button.Parent = ButtonFrame
    
    Button.MouseButton1Click:Connect(function()
        local tweenInfo = TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        TweenService:Create(ButtonFrame, tweenInfo, {BackgroundColor3 = UIConfig.Colors.Secondary}):Play()
        task.wait(0.1)
        TweenService:Create(ButtonFrame, tweenInfo, {BackgroundColor3 = UIConfig.Colors.Primary}):Play()
        
        if callback then
            callback()
        end
    end)
    
    return ButtonFrame
end

-- Create Content Frame
local function CreateContentFrame(parent, name)
    local Content = Instance.new("ScrollingFrame")
    Content.Name = name
    Content.Size = UDim2.new(1, -40, 1, -140)
    Content.Position = UDim2.new(0, 20, 0, 125)
    Content.BackgroundTransparency = 1
    Content.BorderSizePixel = 0
    Content.ScrollBarThickness = 4
    Content.ScrollBarImageColor3 = UIConfig.Colors.Primary
    Content.CanvasSize = UDim2.new(0, 0, 0, 400)
    Content.Visible = false
    Content.ZIndex = 3
    Content.Parent = parent
    
    return Content
end

-- Create Section Title
local function CreateSectionTitle(parent, text, yPos)
    local SectionTitle = Instance.new("TextLabel")
    SectionTitle.Name = "SectionTitle"
    SectionTitle.Size = UDim2.new(1, 0, 0, 30)
    SectionTitle.Position = UDim2.new(0, 0, 0, yPos)
    SectionTitle.BackgroundTransparency = 1
    SectionTitle.Text = text
    SectionTitle.TextColor3 = UIConfig.Colors.Accent
    SectionTitle.TextSize = 16
    SectionTitle.Font = Enum.Font.GothamBold
    SectionTitle.TextXAlignment = Enum.TextXAlignment.Left
    SectionTitle.ZIndex = 5
    SectionTitle.Parent = parent
    
    return SectionTitle
end

-- Initialize UI
local ScreenGui = CreateScreenGui()
local BlurOverlay = CreateBlurOverlay(ScreenGui)
local ToggleButton = CreateToggleButton(ScreenGui)
local MainFrame = CreateMainFrame(ScreenGui)
local Header = CreateHeader(MainFrame)
local TabContainer = CreateTabContainer(MainFrame)

-- Create Tabs
local FarmTab = CreateTabButton(TabContainer, "Farm", UDim2.new(0, 0, 0, 0), "⚔️")
local CombatTab = CreateTabButton(TabContainer, "Combat", UDim2.new(0, 140, 0, 0), "⚡")
local SettingsTab = CreateTabButton(TabContainer, "Settings", UDim2.new(0, 280, 0, 0), "⚙️")
local CreditsTab = CreateTabButton(TabContainer, "Credits", UDim2.new(0, 420, 0, 0), "👤")

-- Create Content Frames
local FarmContent = CreateContentFrame(MainFrame, "FarmContent")
local CombatContent = CreateContentFrame(MainFrame, "CombatContent")
local SettingsContent = CreateContentFrame(MainFrame, "SettingsContent")
local CreditsContent = CreateContentFrame(MainFrame, "CreditsContent")

-- Farm Tab Content
CreateSectionTitle(FarmContent, "⚔️ Auto Farm Bone & Quest", 10)
CreateToggle(FarmContent, "🦴 Auto Farm Bone", 50, function(value)
    _G.AutoFarm_Bone = value
end)
CreateToggle(FarmContent, "📜 Auto Accept Quest Bone", 105, function(value)
    _G.AcceptQuestC = value
end)
CreateToggle(FarmContent, "🎲 Auto Random Bone (Trade)", 160, function(value)
    _G.Auto_Random_Bone = value
end)

-- Combat Tab Content
CreateSectionTitle(CombatContent, "⚡Setup Enhancements", 10)
CreateToggle(CombatContent, "⚡ Fast Attack (3-10x Speed)", 50, function(value)
    _G.Seriality = value
end)
CreateToggle(CombatContent, "🖱️ Auto Click (Infinite)", 105, function(value)
    _G.AutoClick = value
end)

-- Settings Tab Content
CreateSectionTitle(SettingsContent, "⚙️ General", 10)
CreateToggle(SettingsContent, "💤 Anti AFK (24/7 Farm)", 50, function(value)
    _G.AntiAFK = value
end)
CreateButton(SettingsContent, "🌐 Hop Server (Random)", 110, function()
    local PlaceId = game.PlaceId
    local servers = {}
    
    pcall(function()
        local url = "https://games.roblox.com/v1/games/"..PlaceId.."/servers/Public?sortOrder=Asc&limit=100"
        local response = game:HttpGet(url)
        local data = HttpService:JSONDecode(response)
        
        for _, server in pairs(data.data) do
            if server.id ~= game.JobId then
                table.insert(servers, server.id)
            end
        end
        
        if #servers > 0 then
            local randomServer = servers[math.random(1, #servers)]
            TeleportService:TeleportToPlaceInstance(PlaceId, randomServer, Player)
        end
    end)
end)
CreateButton(SettingsContent, "👥 Hop Low Player Server (≤5)", 170, function()
    local PlaceId = game.PlaceId
    local lowPlayerServers = {}
    
    pcall(function()
        local url = "https://games.roblox.com/v1/games/"..PlaceId.."/servers/Public?sortOrder=Asc&limit=100"
        local response = game:HttpGet(url)
        local data = HttpService:JSONDecode(response)
        
        for _, server in pairs(data.data) do
            if server.playing <= 5 and server.id ~= game.JobId then
                table.insert(lowPlayerServers, server.id)
            end
        end
        
        if #lowPlayerServers > 0 then
            local randomServer = lowPlayerServers[math.random(1, #lowPlayerServers)]
            TeleportService:TeleportToPlaceInstance(PlaceId, randomServer, Player)
        end
    end)
end)

-- Credits Tab Content
CreateSectionTitle(CreditsContent, "👤 Creator Information", 10)
local DiscordLabel = Instance.new("TextLabel")
DiscordLabel.Size = UDim2.new(1, 0, 0, 60)
DiscordLabel.Position = UDim2.new(0, 0, 0, 50)
DiscordLabel.BackgroundColor3 = UIConfig.Colors.Surface
DiscordLabel.BorderSizePixel = 0
DiscordLabel.Text = "💬 Discord\n\nJoin our community!"
DiscordLabel.TextColor3 = UIConfig.Colors.Text
DiscordLabel.TextSize = 16
DiscordLabel.Font = Enum.Font.GothamMedium
DiscordLabel.ZIndex = 5
DiscordLabel.Parent = CreditsContent

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 8)
Corner.Parent = DiscordLabel

-- Tab System
local currentTab = FarmContent
FarmContent.Visible = true
FarmTab.BackgroundColor3 = UIConfig.Colors.Primary
FarmTab.TextColor3 = UIConfig.Colors.Text

local function SwitchTab(tab, content)
    if currentTab then
        currentTab.Visible = false
    end
    
    for _, tabButton in pairs(TabContainer:GetChildren()) do
        if tabButton:IsA("TextButton") then
            tabButton.BackgroundColor3 = UIConfig.Colors.Surface
            tabButton.TextColor3 = UIConfig.Colors.TextDim
        end
    end
    
    tab.BackgroundColor3 = UIConfig.Colors.Primary
    tab.TextColor3 = UIConfig.Colors.Text
    content.Visible = true
    currentTab = content
end

FarmTab.MouseButton1Click:Connect(function() SwitchTab(FarmTab, FarmContent) end)
CombatTab.MouseButton1Click:Connect(function() SwitchTab(CombatTab, CombatContent) end)
SettingsTab.MouseButton1Click:Connect(function() SwitchTab(SettingsTab, SettingsContent) end)
CreditsTab.MouseButton1Click:Connect(function() SwitchTab(CreditsTab, CreditsContent) end)

-- UI Toggle Logic
local UIOpen = false

local function ToggleUI()
    UIOpen = not UIOpen
    
    local tweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    
    if UIOpen then
        MainFrame.Visible = true
        BlurOverlay.Visible = true
        
        MainFrame.Size = UDim2.new(0, 0, 0, 0)
        TweenService:Create(MainFrame, tweenInfo, {Size = UDim2.new(0, 600, 0, 450)}):Play()
        TweenService:Create(BlurOverlay, tweenInfo, {BackgroundTransparency = 0.3}):Play()
    else
        TweenService:Create(MainFrame, tweenInfo, {Size = UDim2.new(0, 0, 0, 0)}):Play()
        TweenService:Create(BlurOverlay, tweenInfo, {BackgroundTransparency = 1}):Play()
        
        task.wait(0.3)
        MainFrame.Visible = false
        BlurOverlay.Visible = false
    end
end

ToggleButton.MouseButton1Click:Connect(ToggleUI)
BlurOverlay.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 and UIOpen then
        ToggleUI()
    end
end)

-- ═══════════════════════════════════════════════════════════
-- HELPER FUNCTIONS
-- ═══════════════════════════════════════════════════════════

local function _tp(cframe)
    if not Player.Character or not Player.Character:FindFirstChild("HumanoidRootPart") then return end
    Player.Character.HumanoidRootPart.CFrame = cframe
end

local function GetConnectionEnemies(mobList)
    local nearestMob = nil
    local nearestDistance = math.huge
    
    for _, mob in pairs(game:GetService("Workspace").Enemies:GetChildren()) do
        if table.find(mobList, mob.Name) and mob:FindFirstChild("Humanoid") and mob.Humanoid.Health > 0 then
            local distance = (mob.HumanoidRootPart.Position - Player.Character.HumanoidRootPart.Position).Magnitude
            if distance < nearestDistance then
                nearestDistance = distance
                nearestMob = mob
            end
        end
    end
    
    return nearestMob
end

local function IsEntityAlive(entity)
    if not entity then return false end
    local humanoid = entity:FindFirstChild("Humanoid")
    return humanoid and humanoid.Health > 0
end

local function GetEnemiesInRange(character, range)
    local enemies = {}
    if not character or not character:FindFirstChild("HumanoidRootPart") then
        return enemies
    end
    
    local playerPos = character.HumanoidRootPart.Position
    
    for _, enemy in pairs(workspace.Enemies:GetChildren()) do
        local rootPart = enemy:FindFirstChild("HumanoidRootPart")
        if rootPart and IsEntityAlive(enemy) then
            if (rootPart.Position - playerPos).Magnitude <= range then
                table.insert(enemies, enemy)
            end
        end
    end
    
    return enemies
end

-- Attack Module
local Attack = {}

function Attack.Kill(target, active)
    if not active or not target or not target:FindFirstChild("Humanoid") then return end
    
    local args = {
        [1] = "Combat",
        [2] = target
    }
    
    game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer(unpack(args))
end

-- ═══════════════════════════════════════════════════════════
-- FAST ATTACK SYSTEM
-- ═══════════════════════════════════════════════════════════

function AttackNoCoolDown()
    local success = pcall(function()
        local character = Player.Character
        if not character then return end
        
        local equippedWeapon = character:FindFirstChildOfClass("Tool")
        if not equippedWeapon then return end
        
        local enemiesInRange = GetEnemiesInRange(character, 60)
        if #enemiesInRange == 0 then return end
        
        local storage = game:GetService("ReplicatedStorage")
        local modules = storage:FindFirstChild("Modules")
        if not modules then return end
        
        local attackEvent = modules:WaitForChild("Net", 1):WaitForChild("RE/RegisterAttack", 1)
        local hitEvent = modules:WaitForChild("Net", 1):WaitForChild("RE/RegisterHit", 1)
        
        if not attackEvent or not hitEvent then return end
        
        local targets = {}
        local mainTarget = nil
        
        for _, enemy in ipairs(enemiesInRange) do
            if not enemy:GetAttribute("IsBoat") then
                local hitParts = {
                    "HumanoidRootPart", "UpperTorso", "Head",
                    "RightUpperArm", "LeftUpperArm", "RightHand", "LeftHand"
                }
                
                local hitPart = nil
                for _, partName in ipairs(hitParts) do
                    hitPart = enemy:FindFirstChild(partName)
                    if hitPart then break end
                end
                
                hitPart = hitPart or enemy.PrimaryPart
                
                if hitPart then
                    table.insert(targets, {enemy, hitPart})
                    mainTarget = hitPart
                end
            end
        end
        
        if not mainTarget then return end
        
        attackEvent:FireServer(0)
        
        local playerScripts = Player:FindFirstChild("PlayerScripts")
        if not playerScripts then return end
        
        local localScript = playerScripts:FindFirstChildOfClass("LocalScript")
        if not localScript then return end
        
        local hitFunction
        if getsenv then
            local ok, env = pcall(getsenv, localScript)
            if ok and env then
                hitFunction = env._G.SendHitsToServer
            end
        end
        
        local ok, combatThread = pcall(function()
            return require(modules.Flags).COMBAT_REMOTE_THREAD
        end)
        
        if ok and combatThread and hitFunction then
            hitFunction(mainTarget, targets)
        elseif ok and not combatThread then
            hitEvent:FireServer(mainTarget, targets)
        end
    end)
end

-- Tắt Camera Shake
pcall(function()
    require(game.ReplicatedStorage.Util.CameraShaker):Stop()
end)

-- Fast Attack Loops
local lastAttack = 0

spawn(function()
    while task.wait() do
        pcall(function()
            if _G.Seriality then
                local now = tick()
                if now - lastAttack >= _G.FastAttackDelay then
                    AttackNoCoolDown()
                    lastAttack = now
                end
            end
        end)
    end
end)

spawn(function()
    RunService.Heartbeat:Connect(function()
        pcall(function()
            if _G.Seriality then
                AttackNoCoolDown()
            end
        end)
    end)
end)

spawn(function()
    while wait(0.05) do
        pcall(function()
            if _G.Seriality then
                AttackNoCoolDown()
            end
        end)
    end
end)

-- Blox Fruit Skills Support
spawn(function()
    RunService.Heartbeat:Connect(function()
        pcall(function()
            if not _G.Seriality then return end
            if not Player.Character then return end
            
            local tool = Player.Character:FindFirstChildOfClass("Tool")
            if not tool then return end
            
            if tool.ToolTip == "Blox Fruit" then
                local enemies = workspace.Enemies:GetChildren()
                local hasEnemy = false
                
                for _, enemy in pairs(enemies) do
                    if enemy:FindFirstChild("HumanoidRootPart") and IsEntityAlive(enemy) then
                        if (enemy.HumanoidRootPart.Position - Player.Character.HumanoidRootPart.Position).Magnitude <= 50 then
                            hasEnemy = true
                            break
                        end
                    end
                end
                
                if hasEnemy then
                    local remote = tool:FindFirstChild("LeftClickRemote")
                    if remote then
                        for _, conn in pairs(getconnections(tool.Activated)) do
                            if type(conn.Function) == "function" then
                                getupvalues(conn.Function)
                            end
                        end
                        remote:FireServer(Vector3.new(0.01, -500, 0.01), 1, true)
                        remote:FireServer(false)
                    end
                end
            end
        end)
    end)
end)

-- ═══════════════════════════════════════════════════════════
-- AUTO CLICK SYSTEM
-- ═══════════════════════════════════════════════════════════

spawn(function()
    while task.wait(0.05) do
        pcall(function()
            if _G.AutoClick then
                local screenSize = workspace.CurrentCamera.ViewportSize
                local clickX = screenSize.X / 2
                local clickY = screenSize.Y / 2
                
                VirtualInputManager:SendMouseButtonEvent(clickX, clickY, 0, true, game, 0)
                task.wait(0.01)
                VirtualInputManager:SendMouseButtonEvent(clickX, clickY, 0, false, game, 0)
            end
        end)
    end
end)

-- ═══════════════════════════════════════════════════════════
-- ANTI AFK SYSTEM
-- ═══════════════════════════════════════════════════════════

local VirtualUser = game:GetService("VirtualUser")

Player.Idled:Connect(function()
    if _G.AntiAFK then
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end
end)

spawn(function()
    while task.wait(300) do -- Mỗi 5 phút
        if _G.AntiAFK then
            pcall(function()
                VirtualUser:CaptureController()
                VirtualUser:ClickButton2(Vector2.new())
            end)
        end
    end
end)

-- ═══════════════════════════════════════════════════════════
-- AUTO FARM BONE SYSTEM
-- ═══════════════════════════════════════════════════════════

spawn(function()
    while task.wait() do
        if _G.AutoFarm_Bone then
            pcall(function()
                local player = game.Players.LocalPlayer
                local questUI = player.PlayerGui.Main.Quest
                local root = player.Character.HumanoidRootPart
                
                local BonesTable = {
                    "Reborn Skeleton",
                    "Living Zombie",
                    "Demonic Soul",
                    "Posessed Mummy"
                }

                if _G.AcceptQuestC and not questUI.Visible then
                    local questPos = CFrame.new(-9516.99, 172.01, 6078.46)
                    
                    repeat task.wait()
                        _tp(questPos)
                    until (questPos.Position - root.Position).Magnitude < 10 or not _G.AutoFarm_Bone or questUI.Visible
                    
                    local randomQuest = math.random(1, 4)
                    local questData = {
                        [1] = {"StartQuest", "HauntedQuest2", 2},
                        [2] = {"StartQuest", "HauntedQuest2", 1},
                        [3] = {"StartQuest", "HauntedQuest1", 1},
                        [4] = {"StartQuest", "HauntedQuest1", 2}
                    }
                    game.ReplicatedStorage.Remotes.CommF_:InvokeServer(unpack(questData[randomQuest]))
                    task.wait(0.5)
                end

                local target = GetConnectionEnemies(BonesTable)
                
                if target and target:FindFirstChild("Humanoid") and target.Humanoid.Health > 0 then
                    repeat task.wait()
                        if _G.AutoFarm_Bone then
                            _tp(target.HumanoidRootPart.CFrame * CFrame.new(0, 5, 0))
                            Attack.Kill(target, _G.AutoFarm_Bone)
                        end
                    until not _G.AutoFarm_Bone or not target.Parent or target.Humanoid.Health <= 0 or (_G.AcceptQuestC and not questUI.Visible)
                else
                    _tp(CFrame.new(-9495.68, 453.58, 5977.34))
                end
            end)
        end
    end
end)

-- Auto Random Bone
spawn(function()
    while task.wait(0.5) do
        if _G.Auto_Random_Bone then
            pcall(function()
                game.ReplicatedStorage.Remotes.CommF_:InvokeServer("Bones", "Buy", 1, 1)
            end)
        end
    end
end)

-- ═══════════════════════════════════════════════════════════
-- NOTIFICATION SYSTEM
-- ═══════════════════════════════════════════════════════════

local function Notify(title, text, duration)
    game:GetService("StarterGui"):SetCore("SendNotification", {
        Title = title,
        Text = text,
        Duration = duration or 3
    })
end

Notify("ElowZ Sw - Premium", "Script loaded successfully! ✅", 5)

print("╔═══════════════════════════════════════════════════════════╗")
print("║           ElowZ Sw - Premium Edition                      ║")
print("║           Version: 2.0                                    ║")
print("╚═══════════════════════════════════════════════════════════╝")
print("")
print("✅ Features Loaded:")
print("   🦴 Auto Farm Bone")
print("   📜 Auto Accept Quest")
print("   🎲 Auto Random Bone")
print("   ⚡ Fast Attack (3-10x)")
print("   🖱️ Auto Click")
print("   💤 Anti AFK")
print("   🌐 Server Hop")
print("")
print("🎮 Controls:")
print("   • Click avatar button to open UI")
print("   • Toggle features from UI tabs")
print("")
print("👤 Created by: Discord Community")
print("═══════════════════════════════════════════════════════════")
