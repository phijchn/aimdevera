local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer

-- Flight settings
local speed = 30
local minSpeed = 10
local maxSpeed = 100
local speedStep = 5

local flying = false
local upHeld = false
local downHeld = false
local heldUpInput
local heldDownInput

local bodyVelocity
local bodyGyro
local flightHumanoid
local previousAutoRotate

-- Build a simple GUI
local gui = Instance.new("ScreenGui")
gui.Name = "MobileFlyGui"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.Size = UDim2.fromOffset(250, 205)
panel.Position = UDim2.new(1, -16, 1, -16)
panel.AnchorPoint = Vector2.new(1, 1)
panel.BackgroundColor3 = Color3.fromRGB(35, 38, 45)
panel.BackgroundTransparency = 0.1
panel.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = panel

local function makeButton(text, position, size)
	local button = Instance.new("TextButton")
	button.Size = size
	button.Position = position
	button.BackgroundColor3 = Color3.fromRGB(65, 72, 85)
	button.TextColor3 = Color3.new(1, 1, 1)
	button.TextScaled = true
	button.Font = Enum.Font.GothamBold
	button.Text = text
	button.Parent = panel

	local buttonCorner = Instance.new("UICorner")
	buttonCorner.CornerRadius = UDim.new(0, 8)
	buttonCorner.Parent = button

	return button
end

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -16, 0, 28)
title.Position = UDim2.fromOffset(8, 6)
title.BackgroundTransparency = 1
title.Text = "FLIGHT"
title.TextColor3 = Color3.new(1, 1, 1)
title.TextScaled = true
title.Font = Enum.Font.GothamBold
title.Parent = panel

local toggleButton = makeButton("Fly: OFF", UDim2.fromOffset(10, 40), UDim2.new(1, -20, 0, 38))
local speedLabel = Instance.new("TextLabel")
speedLabel.Size = UDim2.fromOffset(95, 36)
speedLabel.Position = UDim2.fromOffset(78, 86)
speedLabel.BackgroundTransparency = 1
speedLabel.TextColor3 = Color3.new(1, 1, 1)
speedLabel.TextScaled = true
speedLabel.Font = Enum.Font.Gotham
speedLabel.Parent = panel

local slowerButton = makeButton("−", UDim2.fromOffset(10, 86), UDim2.fromOffset(60, 36))
local fasterButton = makeButton("+", UDim2.fromOffset(180, 86), UDim2.fromOffset(60, 36))

local upButton = makeButton("▲ Rise", UDim2.fromOffset(10, 133), UDim2.fromOffset(110, 58))
local downButton = makeButton("▼ Descend", UDim2.fromOffset(130, 133), UDim2.fromOffset(110, 58))

local function updateSpeedLabel()
	speedLabel.Text = "Speed: " .. speed
end

updateSpeedLabel()

local function stopFlying()
	flying = false

	if bodyVelocity then
		bodyVelocity:Destroy()
		bodyVelocity = nil
	end

	if bodyGyro then
		bodyGyro:Destroy()
		bodyGyro = nil
	end

	if flightHumanoid and flightHumanoid.Parent then
		flightHumanoid.PlatformStand = false
		flightHumanoid.AutoRotate = previousAutoRotate
		flightHumanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
	end

	flightHumanoid = nil
	toggleButton.Text = "Fly: OFF"
	toggleButton.BackgroundColor3 = Color3.fromRGB(65, 72, 85)
end

local function startFlying()
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")

	if not humanoid or not root then
		return
	end

	flightHumanoid = humanoid
	previousAutoRotate = humanoid.AutoRotate
	humanoid.AutoRotate = false
	humanoid.PlatformStand = true
	humanoid:ChangeState(Enum.HumanoidStateType.Physics)

	bodyVelocity = Instance.new("BodyVelocity")
	bodyVelocity.MaxForce = Vector3.new(1e6, 1e6, 1e6)
	bodyVelocity.P = 1e4
	bodyVelocity.Parent = root

	bodyGyro = Instance.new("BodyGyro")
	bodyGyro.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
	bodyGyro.P = 9e4
	bodyGyro.D = 1e3
	bodyGyro.Parent = root

	flying = true
	toggleButton.Text = "Fly: ON"
	toggleButton.BackgroundColor3 = Color3.fromRGB(45, 145, 85)
end

toggleButton.Activated:Connect(function()
	if flying then
		stopFlying()
	else
		startFlying()
	end
end)

slowerButton.Activated:Connect(function()
	speed = math.max(minSpeed, speed - speedStep)
	updateSpeedLabel()
end)

fasterButton.Activated:Connect(function()
	speed = math.min(maxSpeed, speed + speedStep)
	updateSpeedLabel()
end)

local function bindHold(button, direction)
	button.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch
			or input.UserInputType == Enum.UserInputType.MouseButton1 then
			if direction == "up" then
				upHeld = true
				heldUpInput = input
			else
				downHeld = true
				heldDownInput = input
			end
		end
	end)

	button.InputEnded:Connect(function(input)
		if direction == "up" and input == heldUpInput then
			upHeld = false
			heldUpInput = nil
		elseif direction == "down" and input == heldDownInput then
			downHeld = false
			heldDownInput = nil
		end
	end)
end

bindHold(upButton, "up")
bindHold(downButton, "down")

-- Prevent a hold from sticking if the finger or mouse is released outside its button.
UserInputService.InputEnded:Connect(function(input)
	if input == heldUpInput then
		upHeld = false
		heldUpInput = nil
	elseif input == heldDownInput then
		downHeld = false
		heldDownInput = nil
	end
end)

RunService.RenderStepped:Connect(function()
	if not flying or not bodyVelocity or not bodyGyro or not flightHumanoid then
		return
	end

	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then
		stopFlying()
		return
	end

	-- Uses the normal Roblox movement controls/virtual joystick.
	local vertical = (upHeld and 1 or 0) - (downHeld and 1 or 0)
	local direction = flightHumanoid.MoveDirection + Vector3.new(0, vertical, 0)

	if direction.Magnitude > 1 then
		direction = direction.Unit
	end

	bodyVelocity.Velocity = direction * speed

	-- Face the direction the camera is looking, without tilting the character.
	local look = workspace.CurrentCamera.CFrame.LookVector
	local flatLook = Vector3.new(look.X, 0, look.Z)
	if flatLook.Magnitude > 0.01 then
		bodyGyro.CFrame = CFrame.lookAt(root.Position, root.Position + flatLook.Unit)
	end
end)

player.CharacterAdded:Connect(function()
	stopFlying()
	upHeld = false
	downHeld = false
end)
