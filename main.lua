-- 1. Load Rayfield
local Rayfield = loadstring(game:HttpGet('https://sirius.menu'))()

-- 2. Create Window
local Window = Rayfield:CreateWindow({
    Name = "My Mobile Script",
    LoadingTitle = "Loading Interface...",
    LoadingSubtitle = "by Me",
    ConfigurationSaving = {
        Enabled = false
    }
})

-- 3. Create Tab
local MainTab = Window:CreateTab("Main", 4483362458)

-- 4. WalkSpeed Slider
MainTab:CreateSlider({
    Name = "WalkSpeed",
    Range = {16, 100},
    Increment = 1,
    Suffix = "Speed",
    CurrentValue = 16,
    Flag = "Slider1",

    Callback = function(Value)
        local player = game:GetService("Players").LocalPlayer
        local humanoid = player.Character and
            player.Character:FindFirstChildOfClass("Humanoid")

        if humanoid then
            humanoid.WalkSpeed = Value
        end
    end,
})

-- 5. Fly System
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local flying = false
local flySpeed = 50

local flyConnection
local attachment
local velocity
local orientation

local function stopFlying()
    flying = false

    if flyConnection then
        flyConnection:Disconnect()
        flyConnection = nil
    end

    if velocity then velocity:Destroy() velocity = nil end
    if orientation then orientation:Destroy() orientation = nil end
    if attachment then attachment:Destroy() attachment = nil end
end

local function startFlying()
    local character = player.Character
    if not character then return end

    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local root = character:FindFirstChild("HumanoidRootPart")

    if not humanoid or not root then return end

    stopFlying()
    flying = true

    attachment = Instance.new("Attachment")
    attachment.Parent = root

    velocity = Instance.new("LinearVelocity")
    velocity.Attachment0 = attachment
    velocity.RelativeTo = Enum.ActuatorRelativeTo.World
    velocity.MaxForce = math.huge
    velocity.VectorVelocity = Vector3.zero
    velocity.Parent = root

    orientation = Instance.new("AlignOrientation")
    orientation.Attachment0 = attachment
    orientation.Mode = Enum.OrientationAlignmentMode.OneAttachment
    orientation.MaxTorque = math.huge
    orientation.Responsiveness = 15
    orientation.Parent = root

    flyConnection = RunService.Heartbeat:Connect(function()
        if not flying or not root.Parent then
            stopFlying()
            return
        end

        local camera = workspace.CurrentCamera
        local move = humanoid.MoveDirection

        velocity.VectorVelocity = move * flySpeed
        orientation.CFrame = camera.CFrame.Rotation
    end)
end

MainTab:CreateToggle({
    Name = "Fly Mode",
    CurrentValue = false,
    Flag = "FlyToggle",

    Callback = function(Value)
        if Value then
            startFlying()
        else
            stopFlying()
        end
    end
})

-- 6. Fly Speed Slider
MainTab:CreateSlider({
    Name = "Fly Speed",
    Range = {10, 150},
    Increment = 5,
    Suffix = "Speed",
    CurrentValue = 50,
    Flag = "FlySpeed",

    Callback = function(Value)
        flySpeed = Value
    end,
})

-- 7. Cleanup after respawn
player.CharacterAdded:Connect(function()
    stopFlying()
end)
