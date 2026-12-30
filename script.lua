
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "FloatingMenu"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

-- Floating icon
local icon = Instance.new("TextButton")
icon.Name = "FloatingIcon"
icon.Size = UDim2.fromOffset(55, 55)
icon.Position = UDim2.new(0, 25, 0.5, -25)
icon.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
icon.Text = "≡"
icon.TextSize = 30
icon.TextColor3 = Color3.fromRGB(255,255,255)
icon.Parent = gui

Instance.new("UICorner", icon).CornerRadius =
    UDim.new(1, 0)

-- Main menu
local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(260, 190)
frame.Position = UDim2.new(0.5, -130, 0.5, -95)
frame.BackgroundColor3 = Color3.fromRGB(22, 22, 30)
frame.Visible = false
frame.Parent = gui

Instance.new("UICorner", frame).CornerRadius =
    UDim.new(0, 12)

-- Title
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -45, 0, 45)
title.Position = UDim2.fromOffset(12, 0)
title.BackgroundTransparency = 1
title.Text = "CONTROL PANEL"
title.TextColor3 = Color3.fromRGB(255,255,255)
title.Font = Enum.Font.GothamBold
title.TextSize = 17
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = frame

-- Close button
local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(35, 35)
close.Position = UDim2.new(1, -40, 0, 5)
close.BackgroundTransparency = 1
close.Text = "✕"
close.TextColor3 = Color3.fromRGB(255,100,100)
close.TextSize = 20
close.Parent = frame

-- Example toggle
local enabled = false

local toggle = Instance.new("TextButton")
toggle.Size = UDim2.new(1, -24, 0, 42)
toggle.Position = UDim2.fromOffset(12, 65)
toggle.BackgroundColor3 = Color3.fromRGB(40, 40, 52)
toggle.TextColor3 = Color3.new(1,1,1)
toggle.Font = Enum.Font.GothamBold
toggle.TextSize = 14
toggle.Parent = frame

Instance.new("UICorner", toggle).CornerRadius =
    UDim.new(0, 8)

local function updateToggle()
    toggle.Text = enabled and "FEATURE: ON" or "FEATURE: OFF"
    toggle.BackgroundColor3 = enabled
        and Color3.fromRGB(30, 140, 90)
        or Color3.fromRGB(40, 40, 52)
end

toggle.MouseButton1Click:Connect(function()
    enabled = not enabled
    updateToggle()
end)

updateToggle()

-- Open / close animation
local function setMenu(visible)
    if visible then
        frame.Visible = true
        frame.Size = UDim2.fromOffset(240, 170)

        TweenService:Create(frame,
            TweenInfo.new(0.2, Enum.EasingStyle.Back),
            {Size = UDim2.fromOffset(260, 190)}
        ):Play()
    else
        frame.Visible = false
    end
end

icon.MouseButton1Click:Connect(function()
    setMenu(not frame.Visible)
end)

close.MouseButton1Click:Connect(function()
    setMenu(false)
end)

-- Drag floating icon
local dragging = false
local dragStart, startPos

icon.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = icon.Position
    end
end)

game:GetService("UserInputService").InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart
        icon.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

game:GetService("UserInputService").InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)
