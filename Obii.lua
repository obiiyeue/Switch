
--========================================--
--       YMIR | STOP TWEEN V1
--       Emergency Movement Control
--========================================--

repeat task.wait() until game:IsLoaded()

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

--========================================--
-- TWEEN MANAGER
--========================================--

_G.YmirTweenManager = _G.YmirTweenManager or {}

local Manager = _G.YmirTweenManager

Manager.ActiveTweens = Manager.ActiveTweens or {}
Manager.Stopped = false

function Manager:Register(tween)
    if Manager.Stopped then
        return false
    end

    if not tween then
        return false
    end

    Manager.ActiveTweens[tween] = true
    return true
end

function Manager:Unregister(tween)
    if tween then
        Manager.ActiveTweens[tween] = nil
    end
end

function Manager:Play(tween)
    if not tween or Manager.Stopped then
        return false
    end

    Manager:Register(tween)

    local success = pcall(function()
        tween:Play()
    end)

    return success
end

function Manager:StopAll()
    Manager.Stopped = true

    for tween in pairs(Manager.ActiveTweens) do
        pcall(function()
            tween:Cancel()
        end)

        Manager.ActiveTweens[tween] = nil
    end
end

function Manager:Resume()
    Manager.Stopped = false
end

function Manager:IsStopped()
    return Manager.Stopped
end

--========================================--
-- UI
--========================================--

local OldUI = PlayerGui:FindFirstChild("YmirStopTween")

if OldUI then
    OldUI:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "YmirStopTween"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.DisplayOrder = 999999
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = PlayerGui

local Main = Instance.new("Frame")
Main.Name = "StopTween"
Main.Size = UDim2.fromOffset(158, 43)
Main.Position = UDim2.new(0, 15, 0, 90)
Main.BackgroundColor3 = Color3.fromRGB(22, 23, 32)
Main.BorderSizePixel = 0
Main.Active = true
Main.Parent = ScreenGui

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 10)
Corner.Parent = Main

local Stroke = Instance.new("UIStroke")
Stroke.Color = Color3.fromRGB(135, 95, 220)
Stroke.Thickness = 1.3
Stroke.Parent = Main

local Button = Instance.new("TextButton")
Button.Size = UDim2.fromScale(1, 1)
Button.BackgroundTransparency = 1
Button.Text = ""
Button.Parent = Main

local Icon = Instance.new("TextLabel")
Icon.Size = UDim2.fromOffset(35, 43)
Icon.Position = UDim2.fromOffset(5, 0)
Icon.BackgroundTransparency = 1
Icon.Text = "■"
Icon.TextColor3 = Color3.fromRGB(255, 75, 95)
Icon.TextSize = 19
Icon.Font = Enum.Font.GothamBold
Icon.Parent = Main

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -42, 1, 0)
Title.Position = UDim2.fromOffset(39, 0)
Title.BackgroundTransparency = 1
Title.Text = "STOP TWEEN"
Title.TextColor3 = Color3.fromRGB(245, 245, 255)
Title.TextSize = 13
Title.Font = Enum.Font.GothamBold
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Main

--========================================--
-- DRAG SYSTEM
--========================================--

local dragging = false
local dragStart
local startPosition

Main.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then

        dragging = true
        dragStart = input.Position
        startPosition = Main.Position

        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging then
        if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then

            local delta = input.Position - dragStart

            Main.Position = UDim2.new(
                startPosition.X.Scale,
                startPosition.X.Offset + delta.X,
                startPosition.Y.Scale,
                startPosition.Y.Offset + delta.Y
            )
        end
    end
end)

--========================================--
-- STOP BUTTON
--========================================--

Button.Activated:Connect(function()

    Manager:StopAll()

    Title.Text = "TWEEN STOPPED"
    Title.TextColor3 = Color3.fromRGB(255, 85, 105)

    Icon.Text = "✓"

    Stroke.Color = Color3.fromRGB(255, 75, 95)

    task.delay(1.5, function()
        if ScreenGui.Parent then
            Title.Text = "STOP TWEEN"
            Title.TextColor3 = Color3.fromRGB(245, 245, 255)
            Icon.Text = "■"
            Stroke.Color = Color3.fromRGB(135, 95, 220)
        end
    end)

end)

print("[YMIR] STOP TWEEN LOADED")
