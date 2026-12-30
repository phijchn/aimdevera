
-- Flight Test GUI
-- Place in StarterPlayerScripts as a LocalScript

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local flying = false
local speed = 50
local connection

local gui = Instance.new("ScreenGui")
gui.Name = "FlightTester"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(220, 150)
frame.Position = UDim2.new(0.5, -110, 0.5, -75)
frame.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
frame.Parent = gui

local toggle = Instance.new("TextButton")
toggle.Size = UDim2.new(1, -20, 0, 40)
toggle.Position = UDim2.fromOffset(10, 10)
toggle.Text = "FLY: OFF"
toggle.Parent = frame

local speedButton = Instance.new("TextButton")
speedButton.Size = UDim2.new(1, -20, 0, 40)
speedButton.Position = UDim2.fromOffset(10, 60)
speedButton.Text = "Speed: 50"
speedButton.Parent = frame

local function stopFly()
    flying = false
    if connection then
        connection:Disconnect()
        connection = nil
    end
end

local function startFly()
    local character = player.Character
    if not character then return end

    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local root = character:FindFirstChild("HumanoidRootPart")
    if not humanoid or not root then return end

    flying = true

    connection = RunService.Heartbeat:Connect(function()
        if not flying or not root.Parent then
            stopFly()
            return
        end

        local move = humanoid.MoveDirection
        root.AssemblyLinearVelocity =
            Vector3.new(move.X * speed, 0, move.Z * speed)
    end)
end

toggle.MouseButton1Click:Connect(function()
    if flying then
        stopFly()
        toggle.Text = "FLY: OFF"
    else
        startFly()
        toggle.Text = "FLY: ON"
    end
end)

speedButton.MouseButton1Click:Connect(function()
    speed = speed + 10
    if speed > 150 then speed = 10 end
    speedButton.Text = "Speed: " .. speed
end)

player.CharacterAdded:Connect(function()
    stopFly()
    toggle.Text = "FLY: OFF"
end)
