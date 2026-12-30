-- LocalScript: StarterPlayer > StarterPlayerScripts
-- Training/debug visuals for NPC models tagged "TrainingTarget" only.
-- Does not target player characters or control the camera.

local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

local MAX_DISTANCE = 500
local circleRadius = 120
local aimPartName = "Head"
local tracerOrigin = "Top"
local espEnabled = true
local tracerEnabled = true

local colors = {
	Color3.fromRGB(70, 220, 255),
	Color3.fromRGB(100, 255, 120),
	Color3.fromRGB(255, 190, 60),
	Color3.fromRGB(255, 100, 150),
}
local colorIndex = 1

-- UI
local gui = Instance.new("ScreenGui")
gui.Name = "TrainingDebugMenu"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = player:WaitForChild("PlayerGui")

local icon = Instance.new("TextButton")
icon.Name = "OpenButton"
icon.Size = UDim2.fromOffset(48, 48)
icon.Position = UDim2.new(1, -62, 0.55, -24)
icon.Text = "◎"
icon.TextScaled = true
icon.BackgroundColor3 = Color3.fromRGB(35, 40, 50)
icon.TextColor3 = Color3.new(1, 1, 1)
icon.Parent = gui
Instance.new("UICorner", icon).CornerRadius = UDim.new(1, 0)

local menu = Instance.new("Frame")
menu.Name = "Menu"
menu.Size = UDim2.fromOffset(230, 330)
menu.Position = UDim2.new(1, -245, 0.55, -165)
menu.BackgroundColor3 = Color3.fromRGB(25, 28, 36)
menu.Visible = false
menu.Parent = gui
Instance.new("UICorner", menu).CornerRadius = UDim.new(0, 10)

local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 8)
padding.PaddingLeft = UDim.new(0, 8)
padding.PaddingRight = UDim.new(0, 8)
padding.PaddingBottom = UDim.new(0, 8)
padding.Parent = menu

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 5)
layout.Parent = menu

local function makeButton(label, callback)
	local button = Instance.new("TextButton")
	button.Size = UDim2.new(1, 0, 0, 34)
	button.BackgroundColor3 = Color3.fromRGB(48, 54, 67)
	button.TextColor3 = Color3.new(1, 1, 1)
	button.TextScaled = true
	button.Font = Enum.Font.Gotham
	button.Text = label
	button.Parent = menu
	Instance.new("UICorner", button).CornerRadius = UDim.new(0, 6)
	button.Activated:Connect(callback)
	return button
end

local espButton
local tracerButton
local pointButton
local originButton
local rangeButton
local radiusButton
local colorButton

espButton = makeButton("", function()
	espEnabled = not espEnabled
end)

tracerButton = makeButton("", function()
	tracerEnabled = not tracerEnabled
end)

pointButton = makeButton("", function()
	aimPartName = (aimPartName == "Head") and "Body" or "Head"
end)

originButton = makeButton("", function()
	tracerOrigin = (tracerOrigin == "Top") and "Middle" or "Top"
end)

rangeButton = makeButton("NPC range: 500  (- / +)", function() end)
makeButton("Range -", function()
	MAX_DISTANCE = math.max(50, MAX_DISTANCE - 50)
end)
makeButton("Range +", function()
	MAX_DISTANCE = math.min(2000, MAX_DISTANCE + 50)
end)

radiusButton = makeButton("", function() end)
makeButton("Circle size -", function()
	circleRadius = math.max(30, circleRadius - 10)
end)
makeButton("Circle size +", function()
	circleRadius = math.min(400, circleRadius + 10)
end)

colorButton = makeButton("", function()
	colorIndex = (colorIndex % #colors) + 1
end)

icon.Activated:Connect(function()
	menu.Visible = not menu.Visible
end)

-- On-screen training circle
local circle = Instance.new("Frame")
circle.Name = "TrainingCircle"
circle.AnchorPoint = Vector2.new(0.5, 0.5)
circle.BackgroundTransparency = 1
circle.Parent = gui
Instance.new("UICorner", circle).CornerRadius = UDim.new(1, 0)

local circleStroke = Instance.new("UIStroke")
circleStroke.Thickness = 2
circleStroke.Parent = circle

-- Screen-space tracer and target-point marker
local tracer = Instance.new("Frame")
tracer.Name = "TrainingTracer"
tracer.AnchorPoint = Vector2.new(0, 0.5)
tracer.BorderSizePixel = 0
tracer.Size = UDim2.fromOffset(0, 2)
tracer.Visible = false
tracer.Parent = gui

local marker = Instance.new("Frame")
marker.Name = "TargetPointMarker"
marker.AnchorPoint = Vector2.new(0.5, 0.5)
marker.Size = UDim2.fromOffset(10, 10)
marker.Visible = false
marker.Parent = gui
Instance.new("UICorner", marker).CornerRadius = UDim.new(1, 0)

local highlights = {}

local function getTargetPart(model)
	if aimPartName == "Head" then
		return model:FindFirstChild("Head")
			or model:FindFirstChild("HumanoidRootPart")
	end

	return model:FindFirstChild("UpperTorso")
		or model:FindFirstChild("Torso")
		or model:FindFirstChild("HumanoidRootPart")
end

local function isTrainingNPC(model)
	if not model:IsA("Model") then
		return false
	end

	-- Explicitly exclude player characters.
	if Players:GetPlayerFromCharacter(model) then
		return false
	end

	return model:FindFirstChildOfClass("Humanoid") ~= nil
		and model:FindFirstChild("HumanoidRootPart") ~= nil
end

RunService.RenderStepped:Connect(function()
	camera = workspace.CurrentCamera
	if not camera then
		return
	end

	local view = camera.ViewportSize
	local screenCenter = Vector2.new(view.X / 2, view.Y / 2)
	local currentColor = colors[colorIndex]

	circle.Position = UDim2.fromOffset(screenCenter.X, screenCenter.Y)
	circle.Size = UDim2.fromOffset(circleRadius * 2, circleRadius * 2)
	circleStroke.Color = currentColor

	espButton.Text = "NPC highlights: " .. (espEnabled and "ON" or "OFF")
	tracerButton.Text = "NPC tracers: " .. (tracerEnabled and "ON" or "OFF")
	pointButton.Text = "Marker point: " .. aimPartName
	originButton.Text = "Tracer origin: " .. tracerOrigin
	rangeButton.Text = "NPC range: " .. MAX_DISTANCE
	radiusButton.Text = "Circle radius: " .. circleRadius
	colorButton.Text = "Change visual color"

	local nearestModel = nil
	local nearestScreenPoint = nil
	local nearestScreenDistance = math.huge
	local seen = {}

	for _, model in ipairs(CollectionService:GetTagged("TrainingTarget")) do
		if isTrainingNPC(model) then
			seen[model] = true

			local root = model:FindFirstChild("HumanoidRootPart")
			local targetPart = getTargetPart(model)
			local distance = (root.Position - camera.CFrame.Position).Magnitude

			local highlight = highlights[model]
			if not highlight then
				highlight = Instance.new("Highlight")
				highlight.Name = "TrainingTargetHighlight"
				highlight.Adornee = model
				highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
				highlight.Parent = model
				highlights[model] = highlight
			end

			highlight.FillColor = currentColor
			highlight.OutlineColor = currentColor
			highlight.Enabled = espEnabled and distance <= MAX_DISTANCE

			if targetPart and distance <= MAX_DISTANCE then
				local point, onScreen = camera:WorldToViewportPoint(targetPart.Position)
				if onScreen and point.Z > 0 then
					local point2D = Vector2.new(point.X, point.Y)
					local fromCenter = (point2D - screenCenter).Magnitude

					if fromCenter <= circleRadius
						and fromCenter < nearestScreenDistance then
						nearestModel = model
						nearestScreenPoint = point2D
						nearestScreenDistance = fromCenter
					end

					if tracerEnabled then
						local startPoint
						if tracerOrigin == "Top" then
							startPoint = Vector2.new(view.X / 2, 0)
						else
							startPoint = screenCenter
						end

						local delta = point2D - startPoint
						tracer.Position = UDim2.fromOffset(startPoint.X, startPoint.Y)
						tracer.Size = UDim2.fromOffset(delta.Magnitude, 2)
						tracer.Rotation = math.deg(math.atan2(delta.Y, delta.X))
						tracer.BackgroundColor3 = currentColor
						tracer.Visible = true
					end
				end
			end
		end
	end

	-- Clean up highlights for removed or untagged NPCs.
	for model, highlight in pairs(highlights) do
		if not seen[model] then
			highlight:Destroy()
			highlights[model] = nil
		end
	end

	if not tracerEnabled or not nearestModel then
		tracer.Visible = false
	end

	if nearestScreenPoint then
		marker.Position = UDim2.fromOffset(nearestScreenPoint.X, nearestScreenPoint.Y)
		marker.BackgroundColor3 = currentColor
		marker.Visible = espEnabled
	else
		marker.Visible = false
	end
end)
