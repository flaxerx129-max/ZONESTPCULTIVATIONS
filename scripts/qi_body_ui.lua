--// SERVICES
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

print("UI STARTED")

------------------------------------------------
-- CHARACTER SAFE
------------------------------------------------
local function getHRP()
	local char = Player.Character or Player.CharacterAdded:Wait()
	return char:WaitForChild("HumanoidRootPart")
end

------------------------------------------------
-- ZONES
------------------------------------------------
local qiZones = workspace:WaitForChild("QiZones")
local bodyZones = workspace:WaitForChild("BodyZones")

------------------------------------------------
-- RESET UI
------------------------------------------------
local old = PlayerGui:FindFirstChild("QiBodyUI")
if old then old:Destroy() end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "QiBodyUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.Parent = PlayerGui

------------------------------------------------
-- COLORS (DARK ALIVE PURPLE)
------------------------------------------------
local COLORS = {
	bg = Color3.fromRGB(15, 8, 25),
	header = Color3.fromRGB(75, 30, 140),
	button = Color3.fromRGB(60, 20, 110),
	glow = Color3.fromRGB(180, 90, 255),
	text = Color3.fromRGB(255, 255, 255)
}

------------------------------------------------
-- DRAG SYSTEM
------------------------------------------------
local function makeDraggable(frame, handle)
	local dragging = false
	local startPos, startInput

	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then

			dragging = true
			startInput = input.Position
			startPos = frame.Position
		end
	end)

	UIS.InputChanged:Connect(function(input)
		if not dragging then return end
		if input.UserInputType ~= Enum.UserInputType.MouseMovement
		and input.UserInputType ~= Enum.UserInputType.Touch then return end

		local delta = input.Position - startInput
		frame.Position = UDim2.new(
			startPos.X.Scale,
			startPos.X.Offset + delta.X,
			startPos.Y.Scale,
			startPos.Y.Offset + delta.Y
		)
	end)

	UIS.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
end

------------------------------------------------
-- NOTIFY (SLIDE)
------------------------------------------------
local function notify(text)
	local gui = Instance.new("ScreenGui")
	gui.Parent = PlayerGui

	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(0, 260, 0, 50)
	frame.Position = UDim2.new(1, 300, 0.12, 0)
	frame.BackgroundColor3 = Color3.fromRGB(40, 20, 70)
	frame.BorderSizePixel = 0
	frame.Parent = gui

	local stroke = Instance.new("UIStroke")
	stroke.Color = COLORS.glow
	stroke.Thickness = 2
	stroke.Parent = frame

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, 0, 1, 0)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = COLORS.text
	label.Font = Enum.Font.GothamBold
	label.TextSize = 14
	label.Parent = frame

	TweenService:Create(frame, TweenInfo.new(0.35), {
		Position = UDim2.new(1, -270, 0.12, 0)
	}):Play()

	task.delay(1.8, function()
		TweenService:Create(frame, TweenInfo.new(0.35), {
			Position = UDim2.new(1, 300, 0.12, 0)
		}):Play()

		task.wait(0.4)
		gui:Destroy()
	end)
end

------------------------------------------------
-- ALIVE EFFECT
------------------------------------------------
local function aliveButton(btn)
	if btn:GetAttribute("alive") then return end
	btn:SetAttribute("alive", true)

	task.spawn(function()
		local t = false
		while btn and btn.Parent do
			t = not t

			TweenService:Create(btn, TweenInfo.new(0.6), {
				BackgroundColor3 = t
					and Color3.fromRGB(130, 60, 220)
					or Color3.fromRGB(55, 18, 100)
			}):Play()

			task.wait(0.6)
		end
	end)
end

------------------------------------------------
-- STROKE GLOW
------------------------------------------------
local function addStroke(obj)
	local stroke = Instance.new("UIStroke")
	stroke.Color = COLORS.glow
	stroke.Thickness = 2
	stroke.Transparency = 0.25
	stroke.Parent = obj

	task.spawn(function()
		local t = false
		while obj and obj.Parent do
			t = not t
			TweenService:Create(stroke, TweenInfo.new(0.6), {
				Transparency = t and 0.05 or 0.35
			}):Play()
			task.wait(0.6)
		end
	end)
end

------------------------------------------------
-- LIST UI
------------------------------------------------
local function createList(title, pos)
	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(0, 270, 0, 350)
	frame.Position = pos
	frame.BackgroundColor3 = COLORS.bg
	frame.Parent = ScreenGui

	addStroke(frame)

	local top = Instance.new("Frame")
	top.Size = UDim2.new(1, 0, 0, 38)
	top.BackgroundColor3 = COLORS.header
	top.Parent = frame

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, 0, 1, 0)
	label.BackgroundTransparency = 1
	label.Text = title
	label.TextColor3 = COLORS.text
	label.Font = Enum.Font.GothamBold
	label.TextSize = 18
	label.Parent = top

	local list = Instance.new("ScrollingFrame")
	list.Size = UDim2.new(1, -10, 1, -45)
	list.Position = UDim2.new(0, 5, 0, 42)
	list.BackgroundTransparency = 1
	list.ScrollBarThickness = 6
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.Parent = frame

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 6)
	layout.Parent = list

	makeDraggable(frame, top)

	return list
end

------------------------------------------------
-- BUTTON (NO RARITY TEXT)
------------------------------------------------
local function addTeleportItem(parent, name, x, target)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 42)
	btn.BackgroundColor3 = COLORS.button
	btn.Text = name .. " (" .. x .. "x)"
	btn.TextColor3 = COLORS.text
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 16
	btn.Parent = parent

	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
	addStroke(btn)
	aliveButton(btn)

	btn.MouseButton1Click:Connect(function()
		local hrp = getHRP()
		if hrp and target then
			hrp.CFrame = target.CFrame + Vector3.new(0, 3, 0)
			notify("⚡ " .. name)
		end
	end)
end

------------------------------------------------
-- DATA (SORTED LOW → HIGH)
------------------------------------------------
local qiData = {
	{"GOLD CORE", 2},
	{"MAHAYANA", 6},
	{"TRUE IMMORTAL", 15},
	{"EMPYREAN", 35},
	{"PRIMORDIAL SAGE", 67},
	{"CREATOR LORD", 111},
	{"ZENITH", 187},
	{"HEAVENS WILL", 256},
	{"BEYOND HEAVENS", 321},
}

local bodyData = {
	{"BODY FORGING", 2},
	{"BODY REFINEMENT", 5},
	{"BODY UNIFICATION", 12},
	{"TRUE BODY", 43},
	{"WORLD BODY", 77},
}

------------------------------------------------
-- BUILD UI
------------------------------------------------
local qiList = createList("QI REALM", UDim2.new(0, 50, 0, 80))
local bodyList = createList("BODY REALM", UDim2.new(0, 350, 0, 80))

------------------------------------------------
-- GENERATE
------------------------------------------------
for _, v in ipairs(qiData) do
	local zone = qiZones:FindFirstChild(tostring(v[2]))
	if zone then
		addTeleportItem(qiList, v[1], v[2], zone)
	end
end

for _, v in ipairs(bodyData) do
	local zone = bodyZones:FindFirstChild(tostring(v[2]))
	if zone then
		addTeleportItem(bodyList, v[1], v[2], zone)
	end
end
