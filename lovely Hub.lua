local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")
local VirtualUser = game:GetService("VirtualUser")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GuiService = game:GetService("GuiService")

local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local Camera = Workspace.CurrentCamera

local getHuiFn = (type(gethui) == "function") and gethui or nil
local setClipboardFn = (type(setclipboard) == "function") and setclipboard or ((type(toclipboard) == "function") and toclipboard or nil)
local fireSignalFn = (type(firesignal) == "function") and firesignal or nil
local hookMetaFn = (type(hookmetamethod) == "function") and hookmetamethod or nil
local getNamecallFn = (type(getnamecallmethod) == "function") and getnamecallmethod or nil
local checkCallerFn = (type(checkcaller) == "function") and checkcaller or function() return false end
local newCClosureFn = (type(newcclosure) == "function") and newcclosure or function(fn) return fn end
local getCustomAssetFn = (type(getcustomasset) == "function") and getcustomasset or ((type(getsynasset) == "function") and getsynasset or nil)

local VirtualInputManager = nil
pcall(function()
	VirtualInputManager = game:GetService("VirtualInputManager")
end)

local FishingRemotes = ReplicatedStorage:WaitForChild("FishingRemotes", 10)
local CastRemote = FishingRemotes and FishingRemotes:FindFirstChild("Cast")
local InputRemote = FishingRemotes and FishingRemotes:FindFirstChild("Input")
local StateRemote = FishingRemotes and FishingRemotes:FindFirstChild("State")
local TickRemote = FishingRemotes and FishingRemotes:FindFirstChild("Tick")
local GarageRemote = FishingRemotes and FishingRemotes:FindFirstChild("Garage")
local function getGuiParent()
	if getHuiFn then
		local ok, hui = pcall(getHuiFn)
		if ok and hui then
			return hui
		end
	end
	local okCore, coreRes = pcall(function()
		local folder = Instance.new("Folder")
		folder.Parent = CoreGui
		folder:Destroy()
		return CoreGui
	end)
	if okCore and coreRes then
		return coreRes
	end
	return PlayerGui
end

local function cleanupOldHub()
	if _G.ProScriptRHConnections then
		for _, conn in ipairs(_G.ProScriptRHConnections) do
			pcall(function()
				conn:Disconnect()
			end)
		end
	end
	_G.ProScriptRHConnections = {}

	local searchRoots = { PlayerGui }
	if getHuiFn then
		pcall(function()
			table.insert(searchRoots, getHuiFn())
		end)
	end
	pcall(function()
		table.insert(searchRoots, CoreGui)
	end)

	for _, root in ipairs(searchRoots) do
		pcall(function()
			if root and root:FindFirstChild("ProScriptHub") then
				root.ProScriptHub:Destroy()
			end
		end)
	end

	if Lighting:FindFirstChild("ProScriptBlur") then
		Lighting.ProScriptBlur:Destroy()
	end
end

cleanupOldHub()

local Connections = _G.ProScriptRHConnections
local function trackConnection(conn)
	table.insert(Connections, conn)
	return conn
end

local GuiParent = getGuiParent()
local Config = {
	AutoFish = false,
	AutoHookTap = true,
	HooksetDelay = 0.05,
	CastDistance = "ไกล (Far)",
	CastHold = 0.55,
	AutoReelLure = true,
	ReelSpeed = 0.7,
	AutoJerk = true,
	JerkDelay = 1.5,
	SmartFight = true,
	MaxTension = 0.85,
	AutoSteer = true,
	FastTug = true,
	NoReelTug = true,
	ReelBelowTension = 0.5,
	AutoSell = false,
	SellThreshold = 15,
	TweenSpeed = 65,
	BossAlert = true,
	RadarMode = false,
	ESPMaster = false,
	FishSchoolESP = false,
	ESPNameDist = true,
	ESPColor = Color3.fromRGB(62, 225, 130),
	ESPRainbow = false,
	ESPMaxDist = 2000,
	SpeedBoost = false,
	WalkSpeed = 36,
	HighJump = false,
	JumpPower = 80,
	InfiniteJump = false,
	Noclip = false,
	FlyMode = false,
	FlySpeed = 50,
	ReduceEffects = false,
	LowGraphics = false,
	FPSBoost = false,
	AntiBan = true,
	AntiAFK = true,
	UIBlur = false,
	UITransparency = 0.04,
	LightSoftTheme = false,
	UIFontScale = 100
}

local Theme = {
	Background = Color3.fromRGB(13, 18, 15),
	Sidebar = Color3.fromRGB(17, 24, 20),
	ColumnBg = Color3.fromRGB(20, 29, 24),
	CardBg = Color3.fromRGB(26, 38, 31),
	CardHover = Color3.fromRGB(32, 47, 38),
	CardStroke = Color3.fromRGB(40, 64, 47),
	AccentLight = Color3.fromRGB(72, 232, 134),
	AccentDark = Color3.fromRGB(38, 194, 101),
	Stroke = Color3.fromRGB(48, 86, 62),
	TextPrimary = Color3.fromRGB(242, 252, 245),
	TextSecondary = Color3.fromRGB(168, 202, 178),
	DangerBg = Color3.fromRGB(64, 22, 28),
	DangerHover = Color3.fromRGB(220, 48, 60),
	DangerStroke = Color3.fromRGB(235, 75, 85),
	DangerIcon = Color3.fromRGB(255, 105, 115)
}

local ESPColors = {
	{ Name = "เขียว", Color = Color3.fromRGB(62, 235, 130) },
	{ Name = "เหลือง", Color = Color3.fromRGB(255, 215, 65) },
	{ Name = "แดง", Color = Color3.fromRGB(255, 70, 80) },
	{ Name = "ฟ้า", Color = Color3.fromRGB(55, 195, 255) },
	{ Name = "ม่วง", Color = Color3.fromRGB(185, 105, 255) },
	{ Name = "ชมพู", Color3.fromRGB(255, 105, 195) },
	{ Name = "ส้ม", Color = Color3.fromRGB(255, 145, 50) },
	{ Name = "ขาว", Color = Color3.fromRGB(255, 255, 255) }
}

local Typography = {
	FontHeading = Enum.Font.GothamBlack,
	FontBold = Enum.Font.GothamBold,
	FontMedium = Enum.Font.GothamMedium,
	TitleSize = 17,
	SubTitleSize = 12,
	SectionHeader = 15,
	TabText = 14,
	ItemTitle = 14,
	ItemDesc = 12,
	ControlText = 12,
	ProfileTitle = 13,
	ProfileSub = 11
}

local TweenFast = TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
local TweenSmooth = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local function playTween(obj, info, props)
	if not obj or not obj.Parent then
		return nil
	end
	local tw = TweenService:Create(obj, info, props)
	tw:Play()
	return tw
end

local BlurEffectObj = Instance.new("BlurEffect")
BlurEffectObj.Name = "ProScriptBlur"
BlurEffectObj.Size = 12
BlurEffectObj.Enabled = Config.UIBlur
BlurEffectObj.Parent = Lighting
local MainGui = Instance.new("ScreenGui")
MainGui.Name = "ProScriptHub"
MainGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
MainGui.DisplayOrder = 999999999
MainGui.ResetOnSpawn = false
MainGui.IgnoreGuiInset = true
pcall(function()
	if syn and syn.protect_gui then
		syn.protect_gui(MainGui)
	end
end)
MainGui.Parent = GuiParent

local DefaultIconAsset = "rbxassetid://10723414902"
local LogoUrl = "https://i.postimg.cc/BQHJQMyH/loko-kemm-ng-P-re-xng-por-Hub-(1).png"

local function makeDraggable(handleObj, targetObj, onClickCallback)
	local dragging = false
	local dragInput = nil
	local dragStartPos = nil
	local startTargetPos = nil
	local movedDistance = 0

	trackConnection(handleObj.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStartPos = input.Position
			startTargetPos = targetObj.Position
			movedDistance = 0

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
					if onClickCallback and movedDistance < 10 then
						onClickCallback()
					end
				end
			end)
		end
	end))

	trackConnection(handleObj.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end))

	trackConnection(UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStartPos
			movedDistance = delta.Magnitude
			playTween(targetObj, TweenInfo.new(0.06, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
				Position = UDim2.new(
					startTargetPos.X.Scale,
					startTargetPos.X.Offset + delta.X,
					startTargetPos.Y.Scale,
					startTargetPos.Y.Offset + delta.Y
				)
			})
		end
	end))
end

local ThemeGroups = { Main = {}, Sub = {}, Cards = {} }
local ScaledLabels = {}

local function registerTextSize(labelObj, baseSize)
	labelObj.TextSize = baseSize
	table.insert(ScaledLabels, { Instance = labelObj, BaseSize = baseSize })
end

local function applyFontScale(scalePercent)
	Config.UIFontScale = scalePercent
	local factor = scalePercent / 100
	for _, entry in ipairs(ScaledLabels) do
		if entry.Instance and entry.Instance.Parent then
			entry.Instance.TextSize = math.clamp(math.floor((entry.BaseSize * factor) + 0.5), 10, 25)
		end
	end
end

local function applyTransparency(alpha)
	Config.UITransparency = alpha
	local subAlpha = math.clamp(alpha * 0.85, 0, 0.88)
	local cardAlpha = math.clamp(alpha * 0.65, 0, 0.82)

	for _, obj in ipairs(ThemeGroups.Main) do
		playTween(obj, TweenSmooth, { BackgroundTransparency = alpha })
	end
	for _, obj in ipairs(ThemeGroups.Sub) do
		playTween(obj, TweenSmooth, { BackgroundTransparency = subAlpha })
	end
	for _, obj in ipairs(ThemeGroups.Cards) do
		playTween(obj, TweenSmooth, { BackgroundTransparency = cardAlpha })
	end
end
local DefaultOpenPos = UDim2.new(0, 9, 0.25, 0)

local OpenButton = Instance.new("TextButton")
OpenButton.Name = "OpenButton"
OpenButton.Parent = MainGui
OpenButton.AnchorPoint = Vector2.new(0, 0.5)
OpenButton.BackgroundColor3 = Theme.Background
OpenButton.BackgroundTransparency = 0.04
OpenButton.Position = DefaultOpenPos
OpenButton.Size = UDim2.new(0, 56, 0, 56)
OpenButton.AutoButtonColor = false
OpenButton.Text = ""
OpenButton.ZIndex = 200

Instance.new("UICorner", OpenButton).CornerRadius = UDim.new(1, 0)

local OpenStroke = Instance.new("UIStroke")
OpenStroke.Color = Theme.AccentLight
OpenStroke.Thickness = 2.2
OpenStroke.Transparency = 0.08
OpenStroke.Parent = OpenButton

local OpenIcon = Instance.new("ImageLabel")
OpenIcon.Parent = OpenButton
OpenIcon.BackgroundTransparency = 1
OpenIcon.Position = UDim2.new(0, 3, 0, 3)
OpenIcon.Size = UDim2.new(1, -6, 1, -6)
OpenIcon.Image = DefaultIconAsset
OpenIcon.ScaleType = Enum.ScaleType.Fit
OpenIcon.ZIndex = 201
Instance.new("UICorner", OpenIcon).CornerRadius = UDim.new(1, 0)

local OpenBadge = Instance.new("Frame")
OpenBadge.Parent = OpenButton
OpenBadge.BackgroundColor3 = Theme.AccentLight
OpenBadge.Position = UDim2.new(1, -14, 1, -14)
OpenBadge.Size = UDim2.new(0, 12, 0, 12)
OpenBadge.ZIndex = 202
Instance.new("UICorner", OpenBadge).CornerRadius = UDim.new(1, 0)

local OpenBadgeStroke = Instance.new("UIStroke")
OpenBadgeStroke.Color = Theme.Background
OpenBadgeStroke.Thickness = 2
OpenBadgeStroke.Parent = OpenBadge

local DefaultW, DefaultH = 730, 450
local MinW, MinH = 540, 330
local MaxW, MaxH = 960, 600

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Parent = MainGui
MainFrame.BackgroundColor3 = Theme.Background
MainFrame.BackgroundTransparency = Config.UITransparency
MainFrame.BorderSizePixel = 0
MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
MainFrame.Size = UDim2.new(0, DefaultW, 0, DefaultH)
MainFrame.ClipsDescendants = true
MainFrame.Visible = true
MainFrame.Active = true
MainFrame.ZIndex = 100
table.insert(ThemeGroups.Main, MainFrame)

local WindowScale = Instance.new("UIScale")
WindowScale.Parent = MainFrame

local function computeWindowScale()
	local vp = (Camera and Camera.ViewportSize) or Vector2.new(1280, 720)
	local ratioW = (vp.X - 24) / DefaultW
	local ratioH = (vp.Y - 24) / DefaultH
	local ratio = math.min(ratioW, ratioH)
	if ratio < 1 then
		return math.clamp(ratio, 0.48, 1)
	end
	return 1
end

local currentScale = computeWindowScale()
WindowScale.Scale = currentScale

trackConnection(Camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
	currentScale = computeWindowScale()
	if MainFrame.Visible then
		WindowScale.Scale = currentScale
	end
end))

Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 14)

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Theme.Stroke
MainStroke.Thickness = 1.8
MainStroke.Transparency = 0.15
MainStroke.Parent = MainFrame

local isWindowOpen = true
local isMinimized = false

local function setWindowOpen(state)
	isWindowOpen = state
	currentScale = computeWindowScale()
	if state then
		MainFrame.Visible = true
		WindowScale.Scale = currentScale * 0.92
		playTween(WindowScale, TweenFast, { Scale = currentScale })
		playTween(OpenButton, TweenSmooth, { Size = UDim2.new(0, 56, 0, 56) })
		playTween(OpenBadge, TweenSmooth, { BackgroundColor3 = Theme.AccentLight })
		if Config.UIBlur and not isMinimized then
			BlurEffectObj.Enabled = true
			playTween(BlurEffectObj, TweenFast, { Size = 12 })
		end
	else
		playTween(WindowScale, TweenSmooth, { Scale = currentScale * 0.92 })
		playTween(OpenButton, TweenSmooth, { Size = UDim2.new(0, 50, 0, 50) })
		playTween(OpenBadge, TweenSmooth, { BackgroundColor3 = Theme.DangerHover })
		if Config.UIBlur then
			playTween(BlurEffectObj, TweenSmooth, { Size = 0 })
			task.delay(0.15, function()
				if not isWindowOpen then
					BlurEffectObj.Enabled = false
				end
			end)
		end
		task.delay(0.15, function()
			if not isWindowOpen then
				MainFrame.Visible = false
			end
		end)
	end
end

makeDraggable(OpenButton, OpenButton, function()
	setWindowOpen(not isWindowOpen)
end)
local TopBar = Instance.new("Frame")
TopBar.Name = "TopBar"
TopBar.Parent = MainFrame
TopBar.BackgroundColor3 = Theme.Sidebar
TopBar.BackgroundTransparency = Config.UITransparency * 0.85
TopBar.BorderSizePixel = 0
TopBar.Size = UDim2.new(1, 0, 0, 56)
TopBar.Active = true
table.insert(ThemeGroups.Sub, TopBar)

Instance.new("UICorner", TopBar).CornerRadius = UDim.new(0, 14)

local TopBarFill = Instance.new("Frame")
TopBarFill.Parent = TopBar
TopBarFill.BackgroundColor3 = Theme.Sidebar
TopBarFill.BackgroundTransparency = Config.UITransparency * 0.85
TopBarFill.BorderSizePixel = 0
TopBarFill.Position = UDim2.new(0, 0, 1, -14)
TopBarFill.Size = UDim2.new(1, 0, 0, 14)
table.insert(ThemeGroups.Sub, TopBarFill)

local TopBarDivider = Instance.new("Frame")
TopBarDivider.Parent = TopBar
TopBarDivider.BackgroundColor3 = Theme.Stroke
TopBarDivider.BackgroundTransparency = 0.55
TopBarDivider.BorderSizePixel = 0
TopBarDivider.Position = UDim2.new(0, 0, 1, -1)
TopBarDivider.Size = UDim2.new(1, 0, 0, 1)

makeDraggable(TopBar, MainFrame)

local HeaderLogo = Instance.new("ImageLabel")
HeaderLogo.Parent = TopBar
HeaderLogo.BackgroundColor3 = Theme.CardBg
HeaderLogo.Position = UDim2.new(0, 14, 0.5, -19)
HeaderLogo.Size = UDim2.new(0, 38, 0, 38)
HeaderLogo.Image = DefaultIconAsset
Instance.new("UICorner", HeaderLogo).CornerRadius = UDim.new(1, 0)

local HeaderLogoStroke = Instance.new("UIStroke")
HeaderLogoStroke.Color = Theme.AccentLight
HeaderLogoStroke.Thickness = 1.5
HeaderLogoStroke.Parent = HeaderLogo

task.spawn(function()
	pcall(function()
		if getCustomAssetFn and writefile and isfile then
			local fileName = "ProScript_Logo_V3.png"
			if not isfile(fileName) then
				writefile(fileName, game:HttpGet(LogoUrl))
			end
			local asset = getCustomAssetFn(fileName)
			if asset then
				OpenIcon.Image = asset
				HeaderLogo.Image = asset
			end
		end
	end)
end)

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Parent = TopBar
TitleLabel.BackgroundTransparency = 1
TitleLabel.Position = UDim2.new(0, 62, 0, 8)
TitleLabel.Size = UDim2.new(1, -175, 0, 22)
TitleLabel.Font = Typography.FontHeading
TitleLabel.Text = "เรื่องโปร Hub | River Hunter"
TitleLabel.TextColor3 = Theme.TextPrimary
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
registerTextSize(TitleLabel, Typography.TitleSize)

local DiscordText = "ช่องนี้เรื่องโปร | ดิสคอร์ด: https://discord.gg/gZpkSgmR8"
local SubTitleBtn = Instance.new("TextButton")
SubTitleBtn.Parent = TopBar
SubTitleBtn.BackgroundTransparency = 1
SubTitleBtn.Position = UDim2.new(0, 62, 0, 30)
SubTitleBtn.Size = UDim2.new(1, -175, 0, 18)
SubTitleBtn.Font = Typography.FontMedium
SubTitleBtn.Text = DiscordText
SubTitleBtn.TextColor3 = Theme.AccentLight
SubTitleBtn.TextXAlignment = Enum.TextXAlignment.Left
registerTextSize(SubTitleBtn, Typography.SubTitleSize)

SubTitleBtn.MouseButton1Click:Connect(function()
	pcall(function()
		if setClipboardFn then
			setClipboardFn("https://discord.gg/gZpkSgmR8")
			SubTitleBtn.Text = "คัดลอกลิงก์ดิสคอร์ดเรียบร้อยแล้ว!"
			task.wait(1.5)
			SubTitleBtn.Text = DiscordText
		end
	end)
end)

local MinButton = Instance.new("TextButton")
MinButton.Name = "MinimizeButton"
MinButton.Parent = TopBar
MinButton.BackgroundColor3 = Theme.CardBg
MinButton.BackgroundTransparency = 0.1
MinButton.Position = UDim2.new(1, -92, 0.5, -17)
MinButton.Size = UDim2.new(0, 34, 0, 34)
MinButton.AutoButtonColor = false
MinButton.Text = ""
Instance.new("UICorner", MinButton).CornerRadius = UDim.new(0, 9)

local MinStroke = Instance.new("UIStroke")
MinStroke.Color = Theme.Stroke
MinStroke.Thickness = 1.2
MinStroke.Transparency = 0.25
MinStroke.Parent = MinButton

local MinBarH = Instance.new("Frame")
MinBarH.Name = "MinBarH"
MinBarH.Parent = MinButton
MinBarH.AnchorPoint = Vector2.new(0.5, 0.5)
MinBarH.BackgroundColor3 = Theme.TextPrimary
MinBarH.BorderSizePixel = 0
MinBarH.Position = UDim2.new(0.5, 0, 0.5, 0)
MinBarH.Size = UDim2.new(0, 14, 0, 2.5)
Instance.new("UICorner", MinBarH).CornerRadius = UDim.new(1, 0)

local MinBarV = Instance.new("Frame")
MinBarV.Name = "MinBarV"
MinBarV.Parent = MinButton
MinBarV.AnchorPoint = Vector2.new(0.5, 0.5)
MinBarV.BackgroundColor3 = Theme.TextPrimary
MinBarV.BorderSizePixel = 0
MinBarV.Position = UDim2.new(0.5, 0, 0.5, 0)
MinBarV.Size = UDim2.new(0, 2.5, 0, 0)
MinBarV.Visible = false
Instance.new("UICorner", MinBarV).CornerRadius = UDim.new(1, 0)

MinButton.MouseEnter:Connect(function()
	playTween(MinButton, TweenSmooth, { BackgroundColor3 = Theme.AccentDark })
	playTween(MinBarH, TweenSmooth, { BackgroundColor3 = Theme.Background })
	playTween(MinBarV, TweenSmooth, { BackgroundColor3 = Theme.Background })
end)

MinButton.MouseLeave:Connect(function()
	playTween(MinButton, TweenSmooth, { BackgroundColor3 = Theme.CardBg })
	playTween(MinBarH, TweenSmooth, { BackgroundColor3 = Theme.TextPrimary })
	playTween(MinBarV, TweenSmooth, { BackgroundColor3 = Theme.TextPrimary })
end)

local CloseButton = Instance.new("TextButton")
CloseButton.Name = "CloseButton"
CloseButton.Parent = TopBar
CloseButton.BackgroundColor3 = Theme.DangerBg
CloseButton.BackgroundTransparency = 0.08
CloseButton.Position = UDim2.new(1, -48, 0.5, -17)
CloseButton.Size = UDim2.new(0, 34, 0, 34)
CloseButton.AutoButtonColor = false
CloseButton.Text = ""
Instance.new("UICorner", CloseButton).CornerRadius = UDim.new(0, 9)

local CloseStroke = Instance.new("UIStroke")
CloseStroke.Color = Theme.DangerStroke
CloseStroke.Thickness = 1.3
CloseStroke.Transparency = 0.15
CloseStroke.Parent = CloseButton

local XLine1 = Instance.new("Frame")
XLine1.Name = "XLine1"
XLine1.Parent = CloseButton
XLine1.AnchorPoint = Vector2.new(0.5, 0.5)
XLine1.BackgroundColor3 = Theme.DangerIcon
XLine1.BorderSizePixel = 0
XLine1.Position = UDim2.new(0.5, 0, 0.5, 0)
XLine1.Size = UDim2.new(0, 16, 0, 2.5)
XLine1.Rotation = 45
Instance.new("UICorner", XLine1).CornerRadius = UDim.new(1, 0)

local XLine2 = Instance.new("Frame")
XLine2.Name = "XLine2"
XLine2.Parent = CloseButton
XLine2.AnchorPoint = Vector2.new(0.5, 0.5)
XLine2.BackgroundColor3 = Theme.DangerIcon
XLine2.BorderSizePixel = 0
XLine2.Position = UDim2.new(0.5, 0, 0.5, 0)
XLine2.Size = UDim2.new(0, 16, 0, 2.5)
XLine2.Rotation = -45
Instance.new("UICorner", XLine2).CornerRadius = UDim.new(1, 0)

CloseButton.MouseEnter:Connect(function()
	playTween(CloseButton, TweenSmooth, { BackgroundColor3 = Theme.DangerHover })
	playTween(XLine1, TweenSmooth, { BackgroundColor3 = Color3.fromRGB(255, 255, 255) })
	playTween(XLine2, TweenSmooth, { BackgroundColor3 = Color3.fromRGB(255, 255, 255) })
end)

CloseButton.MouseLeave:Connect(function()
	playTween(CloseButton, TweenSmooth, { BackgroundColor3 = Theme.DangerBg })
	playTween(XLine1, TweenSmooth, { BackgroundColor3 = Theme.DangerIcon })
	playTween(XLine2, TweenSmooth, { BackgroundColor3 = Theme.DangerIcon })
end)
local BodyFrame = Instance.new("Frame")
BodyFrame.Name = "BodyFrame"
BodyFrame.Parent = MainFrame
BodyFrame.BackgroundTransparency = 1
BodyFrame.Position = UDim2.new(0, 0, 0, 56)
BodyFrame.Size = UDim2.new(1, 0, 1, -56)

local ResizeHandle = Instance.new("TextButton")
ResizeHandle.Name = "ResizeHandle"
ResizeHandle.Parent = MainFrame
ResizeHandle.BackgroundTransparency = 1
ResizeHandle.Position = UDim2.new(1, -24, 1, -24)
ResizeHandle.Size = UDim2.new(0, 24, 0, 24)
ResizeHandle.AutoButtonColor = false
ResizeHandle.Text = ""
ResizeHandle.ZIndex = 115

local ResizeGrip1 = Instance.new("Frame")
ResizeGrip1.Parent = ResizeHandle
ResizeGrip1.AnchorPoint = Vector2.new(0.5, 0.5)
ResizeGrip1.BackgroundColor3 = Theme.AccentLight
ResizeGrip1.BorderSizePixel = 0
ResizeGrip1.Position = UDim2.new(0.6, 0, 0.6, 0)
ResizeGrip1.Rotation = -45
ResizeGrip1.Size = UDim2.new(0, 12, 0, 2)

local ResizeGrip2 = Instance.new("Frame")
ResizeGrip2.Parent = ResizeHandle
ResizeGrip2.AnchorPoint = Vector2.new(0.5, 0.5)
ResizeGrip2.BackgroundColor3 = Theme.AccentLight
ResizeGrip2.BorderSizePixel = 0
ResizeGrip2.Position = UDim2.new(0.75, 0, 0.75, 0)
ResizeGrip2.Rotation = -45
ResizeGrip2.Size = UDim2.new(0, 6, 0, 2)

local savedWindowSize = UDim2.new(0, DefaultW, 0, DefaultH)

MinButton.MouseButton1Click:Connect(function()
	isMinimized = not isMinimized
	if isMinimized then
		savedWindowSize = MainFrame.Size
		BodyFrame.Visible = false
		ResizeHandle.Visible = false
		TopBarDivider.Visible = false
		TopBarFill.Visible = false
		MinBarV.Visible = true
		playTween(MinBarV, TweenSmooth, { Size = UDim2.new(0, 2.5, 0, 14) })
		playTween(MainFrame, TweenFast, { Size = UDim2.new(0, savedWindowSize.X.Offset, 0, 56) })
		if Config.UIBlur then
			playTween(BlurEffectObj, TweenSmooth, { Size = 0 })
		end
	else
		playTween(MinBarV, TweenSmooth, { Size = UDim2.new(0, 2.5, 0, 0) })
		task.delay(0.12, function()
			if not isMinimized then
				MinBarV.Visible = false
			end
		end)
		TopBarDivider.Visible = true
		TopBarFill.Visible = true
		playTween(MainFrame, TweenFast, { Size = savedWindowSize })
		if Config.UIBlur then
			BlurEffectObj.Enabled = true
			playTween(BlurEffectObj, TweenFast, { Size = 12 })
		end
		task.delay(0.15, function()
			if not isMinimized then
				BodyFrame.Visible = true
				ResizeHandle.Visible = true
			end
		end)
	end
end)

CloseButton.MouseButton1Click:Connect(function()
	playTween(CloseButton, TweenSmooth, { BackgroundColor3 = Theme.DangerHover })
	task.delay(0.15, function()
		playTween(CloseButton, TweenSmooth, { BackgroundColor3 = Theme.DangerBg })
	end)
	setWindowOpen(false)
end)

local Sidebar = Instance.new("Frame")
Sidebar.Name = "Sidebar"
Sidebar.Parent = BodyFrame
Sidebar.BackgroundColor3 = Theme.Sidebar
Sidebar.BackgroundTransparency = Config.UITransparency * 0.85
Sidebar.BorderSizePixel = 0
Sidebar.Position = UDim2.new(0, 10, 0, 10)
Sidebar.Size = UDim2.new(0, 176, 1, -20)
table.insert(ThemeGroups.Sub, Sidebar)

Instance.new("UICorner", Sidebar).CornerRadius = UDim.new(0, 11)

local SidebarStroke = Instance.new("UIStroke")
SidebarStroke.Color = Theme.Stroke
SidebarStroke.Thickness = 1.1
SidebarStroke.Transparency = 0.3
SidebarStroke.Parent = Sidebar

local TabScroll = Instance.new("ScrollingFrame")
TabScroll.Parent = Sidebar
TabScroll.Active = true
TabScroll.BackgroundTransparency = 1
TabScroll.BorderSizePixel = 0
TabScroll.Position = UDim2.new(0, 8, 0, 8)
TabScroll.Size = UDim2.new(1, -16, 1, -68)
TabScroll.CanvasSize = UDim2.new(0, 0, 0, 280)
TabScroll.ScrollBarThickness = 2
TabScroll.ScrollBarImageColor3 = Theme.AccentLight

local TabLayout = Instance.new("UIListLayout")
TabLayout.Parent = TabScroll
TabLayout.SortOrder = Enum.SortOrder.LayoutOrder
TabLayout.Padding = UDim.new(0, 6)

trackConnection(TabLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	TabScroll.CanvasSize = UDim2.new(0, 0, 0, TabLayout.AbsoluteContentSize.Y + 12)
end))

local ProfileCard = Instance.new("Frame")
ProfileCard.Parent = Sidebar
ProfileCard.BackgroundColor3 = Theme.CardBg
ProfileCard.BackgroundTransparency = Config.UITransparency * 0.65
ProfileCard.Position = UDim2.new(0, 8, 1, -54)
ProfileCard.Size = UDim2.new(1, -16, 0, 46)
table.insert(ThemeGroups.Cards, ProfileCard)

Instance.new("UICorner", ProfileCard).CornerRadius = UDim.new(0, 9)

local ProfileStroke = Instance.new("UIStroke")
ProfileStroke.Color = Theme.CardStroke
ProfileStroke.Thickness = 1
ProfileStroke.Transparency = 0.35
ProfileStroke.Parent = ProfileCard

local AvatarImage = Instance.new("ImageLabel")
AvatarImage.Parent = ProfileCard
AvatarImage.BackgroundColor3 = Theme.Background
AvatarImage.Position = UDim2.new(0, 7, 0.5, -16)
AvatarImage.Size = UDim2.new(0, 32, 0, 32)
AvatarImage.Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(LocalPlayer.UserId) .. "&w=150&h=150"
Instance.new("UICorner", AvatarImage).CornerRadius = UDim.new(1, 0)

local MaskedName = string.sub(LocalPlayer.Name, 1, 3) .. "***"
local ProfileName = Instance.new("TextLabel")
ProfileName.Parent = ProfileCard
ProfileName.BackgroundTransparency = 1
ProfileName.Position = UDim2.new(0, 46, 0, 6)
ProfileName.Size = UDim2.new(1, -52, 0, 17)
ProfileName.Font = Typography.FontBold
ProfileName.Text = MaskedName
ProfileName.TextColor3 = Theme.TextPrimary
ProfileName.TextXAlignment = Enum.TextXAlignment.Left
registerTextSize(ProfileName, Typography.ProfileTitle)

local StatusLabel = Instance.new("TextLabel")
StatusLabel.Parent = ProfileCard
StatusLabel.BackgroundTransparency = 1
StatusLabel.Position = UDim2.new(0, 46, 0, 23)
StatusLabel.Size = UDim2.new(1, -52, 0, 16)
StatusLabel.Font = Typography.FontMedium
StatusLabel.Text = "สถานะ: พร้อมตกปลา"
StatusLabel.TextColor3 = Theme.AccentLight
StatusLabel.TextXAlignment = Enum.TextXAlignment.Left
registerTextSize(StatusLabel, Typography.ProfileSub)

local PagesHolder = Instance.new("Frame")
PagesHolder.Name = "PagesHolder"
PagesHolder.Parent = BodyFrame
PagesHolder.BackgroundTransparency = 1
PagesHolder.Position = UDim2.new(0, 196, 0, 10)
PagesHolder.Size = UDim2.new(1, -206, 1, -20)
local Tabs = {}

local function createTab(tabTitle, orderIndex, leftHeader, rightHeader)
	local tabBtn = Instance.new("TextButton")
	tabBtn.Name = tabTitle .. "Tab"
	tabBtn.Parent = TabScroll
	tabBtn.BackgroundColor3 = Theme.CardBg
	tabBtn.BackgroundTransparency = Config.UITransparency * 0.65
	tabBtn.BorderSizePixel = 0
	tabBtn.Size = UDim2.new(1, 0, 0, 40)
	tabBtn.AutoButtonColor = false
	tabBtn.Text = ""
	tabBtn.LayoutOrder = orderIndex
	table.insert(ThemeGroups.Cards, tabBtn)

	Instance.new("UICorner", tabBtn).CornerRadius = UDim.new(0, 8)

	local pill = Instance.new("Frame")
	pill.Parent = tabBtn
	pill.AnchorPoint = Vector2.new(0, 0.5)
	pill.BackgroundColor3 = Theme.TextSecondary
	pill.Position = UDim2.new(0, 10, 0.5, 0)
	pill.Size = UDim2.new(0, 4, 0, 14)
	Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

	local tabLabel = Instance.new("TextLabel")
	tabLabel.Parent = tabBtn
	tabLabel.BackgroundTransparency = 1
	tabLabel.Position = UDim2.new(0, 22, 0, 0)
	tabLabel.Size = UDim2.new(1, -28, 1, 0)
	tabLabel.Font = Typography.FontBold
	tabLabel.Text = tabTitle
	tabLabel.TextColor3 = Theme.TextSecondary
	tabLabel.TextXAlignment = Enum.TextXAlignment.Left
	registerTextSize(tabLabel, Typography.TabText)

	local page = Instance.new("Frame")
	page.Name = tabTitle .. "Page"
	page.Parent = PagesHolder
	page.BackgroundTransparency = 1
	page.Size = UDim2.new(1, 0, 1, 0)
	page.Visible = false

	local function makeColumn(sectionTitle, pos, size)
		local col = Instance.new("Frame")
		col.Parent = page
		col.BackgroundColor3 = Theme.ColumnBg
		col.BackgroundTransparency = Config.UITransparency * 0.85
		col.Position = pos
		col.Size = size
		table.insert(ThemeGroups.Sub, col)

		Instance.new("UICorner", col).CornerRadius = UDim.new(0, 11)

		local colStroke = Instance.new("UIStroke")
		colStroke.Color = Theme.Stroke
		colStroke.Thickness = 1.1
		colStroke.Transparency = 0.3
		colStroke.Parent = col

		local head = Instance.new("TextLabel")
		head.Parent = col
		head.BackgroundTransparency = 1
		head.Position = UDim2.new(0, 14, 0, 9)
		head.Size = UDim2.new(1, -28, 0, 22)
		head.Font = Typography.FontHeading
		head.Text = sectionTitle
		head.TextColor3 = Theme.AccentLight
		head.TextXAlignment = Enum.TextXAlignment.Left
		registerTextSize(head, Typography.SectionHeader)

		local sep = Instance.new("Frame")
		sep.Parent = col
		sep.BackgroundColor3 = Theme.Stroke
		sep.BackgroundTransparency = 0.55
		sep.BorderSizePixel = 0
		sep.Position = UDim2.new(0, 12, 0, 34)
		sep.Size = UDim2.new(1, -24, 0, 1)

		local scroll = Instance.new("ScrollingFrame")
		scroll.Parent = col
		scroll.Active = true
		scroll.BackgroundTransparency = 1
		scroll.BorderSizePixel = 0
		scroll.Position = UDim2.new(0, 8, 0, 40)
		scroll.Size = UDim2.new(1, -16, 1, -48)
		scroll.CanvasSize = UDim2.new(0, 0, 0, 400)
		scroll.ScrollBarThickness = 2
		scroll.ScrollBarImageColor3 = Theme.AccentLight

		local layout = Instance.new("UIListLayout")
		layout.Parent = scroll
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Padding = UDim.new(0, 6)

		trackConnection(layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
			scroll.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 14)
		end))

		return scroll
	end

	local leftCol = makeColumn(leftHeader, UDim2.new(0, 0, 0, 0), UDim2.new(0.5, -5, 1, 0))
	local rightCol = makeColumn(rightHeader, UDim2.new(0.5, 5, 0, 0), UDim2.new(0.5, -5, 1, 0))

	local entry = {
		Button = tabBtn,
		Label = tabLabel,
		Pill = pill,
		Page = page,
		Left = leftCol,
		Right = rightCol
	}
	table.insert(Tabs, entry)

	tabBtn.MouseButton1Click:Connect(function()
		for _, other in ipairs(Tabs) do
			other.Page.Visible = false
			playTween(other.Button, TweenSmooth, { BackgroundColor3 = Theme.CardBg })
			playTween(other.Label, TweenSmooth, { TextColor3 = Theme.TextSecondary })
			playTween(other.Pill, TweenSmooth, { BackgroundColor3 = Theme.TextSecondary, Size = UDim2.new(0, 4, 0, 14) })
		end
		page.Visible = true
		page.Position = UDim2.new(0, 0, 0, 5)
		playTween(page, TweenFast, { Position = UDim2.new(0, 0, 0, 0) })
		playTween(tabBtn, TweenSmooth, { BackgroundColor3 = Theme.AccentDark })
		playTween(tabLabel, TweenSmooth, { TextColor3 = Theme.Background })
		playTween(pill, TweenSmooth, { BackgroundColor3 = Theme.Background, Size = UDim2.new(0, 4, 0, 22) })
	end)

	return entry
end

local function addToggle(parent, title, desc, defaultVal, callback)
	local card = Instance.new("Frame")
	card.Parent = parent
	card.BackgroundColor3 = Theme.CardBg
	card.BackgroundTransparency = Config.UITransparency * 0.65
	card.Size = UDim2.new(1, 0, 0, 62)
	table.insert(ThemeGroups.Cards, card)

	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)

	local stroke = Instance.new("UIStroke")
	stroke.Color = Theme.CardStroke
	stroke.Thickness = 1
	stroke.Transparency = 0.4
	stroke.Parent = card

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Parent = card
	titleLbl.BackgroundTransparency = 1
	titleLbl.Position = UDim2.new(0, 12, 0, 7)
	titleLbl.Size = UDim2.new(1, -66, 0, 20)
	titleLbl.Font = Typography.FontBold
	titleLbl.Text = title
	titleLbl.TextColor3 = Theme.TextPrimary
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	registerTextSize(titleLbl, Typography.ItemTitle)

	local descLbl = Instance.new("TextLabel")
	descLbl.Parent = card
	descLbl.BackgroundTransparency = 1
	descLbl.Position = UDim2.new(0, 12, 0, 28)
	descLbl.Size = UDim2.new(1, -66, 0, 28)
	descLbl.Font = Typography.FontMedium
	descLbl.Text = desc
	descLbl.TextColor3 = Theme.TextSecondary
	descLbl.TextWrapped = true
	descLbl.TextXAlignment = Enum.TextXAlignment.Left
	descLbl.TextYAlignment = Enum.TextYAlignment.Top
	registerTextSize(descLbl, Typography.ItemDesc)

	local active = defaultVal or false

	local toggleBtn = Instance.new("TextButton")
	toggleBtn.Parent = card
	toggleBtn.BackgroundColor3 = active and Theme.AccentDark or Theme.Sidebar
	toggleBtn.Position = UDim2.new(1, -50, 0.5, -11)
	toggleBtn.Size = UDim2.new(0, 40, 0, 22)
	toggleBtn.AutoButtonColor = false
	toggleBtn.Text = ""
	Instance.new("UICorner", toggleBtn).CornerRadius = UDim.new(1, 0)

	local toggleStroke = Instance.new("UIStroke")
	toggleStroke.Color = active and Theme.AccentLight or Theme.Stroke
	toggleStroke.Thickness = 1
	toggleStroke.Transparency = 0.35
	toggleStroke.Parent = toggleBtn

	local knob = Instance.new("Frame")
	knob.Parent = toggleBtn
	knob.BackgroundColor3 = active and Theme.Background or Theme.TextSecondary
	knob.Position = active and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9)
	knob.Size = UDim2.new(0, 18, 0, 18)
	Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

	toggleBtn.MouseButton1Click:Connect(function()
		active = not active
		local targetPos = active and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9)
		local targetBg = active and Theme.AccentDark or Theme.Sidebar
		local targetKnobColor = active and Theme.Background or Theme.TextSecondary
		local targetStrokeColor = active and Theme.AccentLight or Theme.Stroke

		playTween(toggleBtn, TweenFast, { BackgroundColor3 = targetBg })
		playTween(toggleStroke, TweenFast, { Color = targetStrokeColor })
		playTween(knob, TweenFast, { Position = targetPos, BackgroundColor3 = targetKnobColor })
		if callback then
			callback(active)
		end
	end)
end

local function addSlider(parent, title, minVal, maxVal, defaultVal, isFloat, callback)
	local card = Instance.new("Frame")
	card.Parent = parent
	card.BackgroundColor3 = Theme.CardBg
	card.BackgroundTransparency = Config.UITransparency * 0.65
	card.Size = UDim2.new(1, 0, 0, 58)
	table.insert(ThemeGroups.Cards, card)

	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)

	local stroke = Instance.new("UIStroke")
	stroke.Color = Theme.CardStroke
	stroke.Thickness = 1
	stroke.Transparency = 0.4
	stroke.Parent = card

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Parent = card
	titleLbl.BackgroundTransparency = 1
	titleLbl.Position = UDim2.new(0, 12, 0, 7)
	titleLbl.Size = UDim2.new(0.68, 0, 0, 20)
	titleLbl.Font = Typography.FontBold
	titleLbl.Text = title
	titleLbl.TextColor3 = Theme.TextPrimary
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	registerTextSize(titleLbl, Typography.ItemTitle)

	local valueLbl = Instance.new("TextLabel")
	valueLbl.Parent = card
	valueLbl.BackgroundTransparency = 1
	valueLbl.Position = UDim2.new(0.68, 0, 0, 7)
	valueLbl.Size = UDim2.new(0.32, -12, 0, 20)
	valueLbl.Font = Typography.FontHeading
	valueLbl.Text = isFloat and string.format("%.2f", defaultVal) or tostring(defaultVal)
	valueLbl.TextColor3 = Theme.AccentLight
	valueLbl.TextXAlignment = Enum.TextXAlignment.Right
	registerTextSize(valueLbl, Typography.ItemTitle)

	local track = Instance.new("TextButton")
	track.Parent = card
	track.BackgroundColor3 = Theme.Sidebar
	track.Position = UDim2.new(0, 12, 0, 36)
	track.Size = UDim2.new(1, -24, 0, 8)
	track.AutoButtonColor = false
	track.Text = ""
	Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

	local initRatio = math.clamp((defaultVal - minVal) / (maxVal - minVal), 0, 1)

	local fill = Instance.new("Frame")
	fill.Parent = track
	fill.BackgroundColor3 = Theme.AccentDark
	fill.Size = UDim2.new(initRatio, 0, 1, 0)
	Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

	local thumb = Instance.new("Frame")
	thumb.Parent = track
	thumb.BackgroundColor3 = Theme.AccentLight
	thumb.Position = UDim2.new(initRatio, -7, 0.5, -7)
	thumb.Size = UDim2.new(0, 14, 0, 14)
	Instance.new("UICorner", thumb).CornerRadius = UDim.new(1, 0)

	local sliding = false

	local function updateSlider(input)
		local absX = track.AbsolutePosition.X
		local absW = track.AbsoluteSize.X
		if absW <= 0 then
			return
		end
		local alpha = math.clamp((input.Position.X - absX) / absW, 0, 1)
		local finalVal
		if isFloat then
			finalVal = math.floor(((minVal + ((maxVal - minVal) * alpha)) * 100) + 0.5) / 100
			valueLbl.Text = string.format("%.2f", finalVal)
		else
			finalVal = math.floor(minVal + ((maxVal - minVal) * alpha) + 0.5)
			valueLbl.Text = tostring(finalVal)
		end
		playTween(fill, TweenInfo.new(0.06, Enum.EasingStyle.Sine), { Size = UDim2.new(alpha, 0, 1, 0) })
		playTween(thumb, TweenInfo.new(0.06, Enum.EasingStyle.Sine), { Position = UDim2.new(alpha, -7, 0.5, -7) })
		if callback then
			callback(finalVal)
		end
	end

	trackConnection(track.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			sliding = true
			parent.ScrollingEnabled = false
			updateSlider(input)
		end
	end))

	trackConnection(UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			if sliding then
				sliding = false
				parent.ScrollingEnabled = true
			end
		end
	end))

	trackConnection(UserInputService.InputChanged:Connect(function(input)
		if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			updateSlider(input)
		end
	end))
end

local function addSegmented(parent, title, optA, optB, callback)
	local card = Instance.new("Frame")
	card.Parent = parent
	card.BackgroundColor3 = Theme.CardBg
	card.BackgroundTransparency = Config.UITransparency * 0.65
	card.Size = UDim2.new(1, 0, 0, 64)
	table.insert(ThemeGroups.Cards, card)

	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)

	local stroke = Instance.new("UIStroke")
	stroke.Color = Theme.CardStroke
	stroke.Thickness = 1
	stroke.Transparency = 0.4
	stroke.Parent = card

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Parent = card
	titleLbl.BackgroundTransparency = 1
	titleLbl.Position = UDim2.new(0, 12, 0, 6)
	titleLbl.Size = UDim2.new(1, -24, 0, 20)
	titleLbl.Font = Typography.FontBold
	titleLbl.Text = title
	titleLbl.TextColor3 = Theme.TextPrimary
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	registerTextSize(titleLbl, Typography.ItemTitle)

	local holder = Instance.new("Frame")
	holder.Parent = card
	holder.BackgroundColor3 = Theme.Sidebar
	holder.Position = UDim2.new(0, 12, 0, 30)
	holder.Size = UDim2.new(1, -24, 0, 26)
	Instance.new("UICorner", holder).CornerRadius = UDim.new(0, 6)

	local btnA = Instance.new("TextButton")
	btnA.Parent = holder
	btnA.BackgroundColor3 = Theme.AccentDark
	btnA.Size = UDim2.new(0.5, 0, 1, 0)
	btnA.AutoButtonColor = false
	btnA.Font = Typography.FontBold
	btnA.Text = optA
	btnA.TextColor3 = Theme.Background
	registerTextSize(btnA, Typography.ControlText)
	Instance.new("UICorner", btnA).CornerRadius = UDim.new(0, 6)

	local btnB = Instance.new("TextButton")
	btnB.Parent = holder
	btnB.BackgroundColor3 = Theme.Sidebar
	btnB.Position = UDim2.new(0.5, 0, 0, 0)
	btnB.Size = UDim2.new(0.5, 0, 1, 0)
	btnB.AutoButtonColor = false
	btnB.Font = Typography.FontBold
	btnB.Text = optB
	btnB.TextColor3 = Theme.TextSecondary
	registerTextSize(btnB, Typography.ControlText)
	Instance.new("UICorner", btnB).CornerRadius = UDim.new(0, 6)

	btnA.MouseButton1Click:Connect(function()
		playTween(btnA, TweenSmooth, { BackgroundColor3 = Theme.AccentDark, TextColor3 = Theme.Background })
		playTween(btnB, TweenSmooth, { BackgroundColor3 = Theme.Sidebar, TextColor3 = Theme.TextSecondary })
		if callback then
			callback(optA)
		end
	end)

	btnB.MouseButton1Click:Connect(function()
		playTween(btnB, TweenSmooth, { BackgroundColor3 = Theme.AccentDark, TextColor3 = Theme.Background })
		playTween(btnA, TweenSmooth, { BackgroundColor3 = Theme.Sidebar, TextColor3 = Theme.TextSecondary })
		if callback then
			callback(optB)
		end
	end)
end

local function addColorPicker(parent, title, palette, callback)
	local card = Instance.new("Frame")
	card.Parent = parent
	card.BackgroundColor3 = Theme.CardBg
	card.BackgroundTransparency = Config.UITransparency * 0.65
	card.Size = UDim2.new(1, 0, 0, 68)
	table.insert(ThemeGroups.Cards, card)

	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)

	local stroke = Instance.new("UIStroke")
	stroke.Color = Theme.CardStroke
	stroke.Thickness = 1
	stroke.Transparency = 0.4
	stroke.Parent = card

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Parent = card
	titleLbl.BackgroundTransparency = 1
	titleLbl.Position = UDim2.new(0, 12, 0, 6)
	titleLbl.Size = UDim2.new(0.65, 0, 0, 20)
	titleLbl.Font = Typography.FontBold
	titleLbl.Text = title
	titleLbl.TextColor3 = Theme.TextPrimary
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	registerTextSize(titleLbl, Typography.ItemTitle)

	local selectedLbl = Instance.new("TextLabel")
	selectedLbl.Parent = card
	selectedLbl.BackgroundTransparency = 1
	selectedLbl.Position = UDim2.new(0.65, 0, 0, 6)
	selectedLbl.Size = UDim2.new(0.35, -12, 0, 20)
	selectedLbl.Font = Typography.FontBold
	selectedLbl.Text = palette[1].Name
	selectedLbl.TextColor3 = palette[1].Color
	selectedLbl.TextXAlignment = Enum.TextXAlignment.Right
	registerTextSize(selectedLbl, Typography.ControlText)

	local swatchRow = Instance.new("Frame")
	swatchRow.Parent = card
	swatchRow.BackgroundTransparency = 1
	swatchRow.Position = UDim2.new(0, 12, 0, 32)
	swatchRow.Size = UDim2.new(1, -24, 0, 26)

	local rowLayout = Instance.new("UIListLayout")
	rowLayout.Parent = swatchRow
	rowLayout.FillDirection = Enum.FillDirection.Horizontal
	rowLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
	rowLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	rowLayout.Padding = UDim.new(0, 6)

	local strokes = {}
	for idx, item in ipairs(palette) do
		local swatch = Instance.new("TextButton")
		swatch.Parent = swatchRow
		swatch.BackgroundColor3 = item.Color
		swatch.Size = UDim2.new(0, 22, 0, 22)
		swatch.AutoButtonColor = false
		swatch.Text = ""
		Instance.new("UICorner", swatch).CornerRadius = UDim.new(1, 0)

		local swStroke = Instance.new("UIStroke")
		swStroke.Color = Color3.fromRGB(255, 255, 255)
		swStroke.Thickness = (idx == 1) and 2.2 or 0
		swStroke.Parent = swatch
		table.insert(strokes, swStroke)

		swatch.MouseButton1Click:Connect(function()
			for _, s in ipairs(strokes) do
				s.Thickness = 0
			end
			swStroke.Thickness = 2.2
			selectedLbl.Text = item.Name
			selectedLbl.TextColor3 = item.Color
			if callback then
				callback(item.Color)
			end
		end)
	end
end

local function addButton(parent, title, btnText, callback)
	local card = Instance.new("Frame")
	card.Parent = parent
	card.BackgroundColor3 = Theme.CardBg
	card.BackgroundTransparency = Config.UITransparency * 0.65
	card.Size = UDim2.new(1, 0, 0, 48)
	table.insert(ThemeGroups.Cards, card)

	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)

	local stroke = Instance.new("UIStroke")
	stroke.Color = Theme.CardStroke
	stroke.Thickness = 1
	stroke.Transparency = 0.4
	stroke.Parent = card

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Parent = card
	titleLbl.BackgroundTransparency = 1
	titleLbl.Position = UDim2.new(0, 12, 0, 0)
	titleLbl.Size = UDim2.new(0.58, 0, 1, 0)
	titleLbl.Font = Typography.FontBold
	titleLbl.Text = title
	titleLbl.TextColor3 = Theme.TextPrimary
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	registerTextSize(titleLbl, Typography.ItemTitle)

	local actionBtn = Instance.new("TextButton")
	actionBtn.Parent = card
	actionBtn.BackgroundColor3 = Theme.AccentDark
	actionBtn.Position = UDim2.new(0.58, 0, 0.5, -14)
	actionBtn.Size = UDim2.new(0.42, -12, 0, 28)
	actionBtn.AutoButtonColor = false
	actionBtn.Font = Typography.FontBold
	actionBtn.Text = btnText
	actionBtn.TextColor3 = Theme.Background
	registerTextSize(actionBtn, Typography.ControlText)
	Instance.new("UICorner", actionBtn).CornerRadius = UDim.new(0, 6)

	actionBtn.MouseButton1Click:Connect(function()
		playTween(actionBtn, TweenSmooth, { BackgroundColor3 = Theme.AccentLight })
		task.delay(0.14, function()
			playTween(actionBtn, TweenSmooth, { BackgroundColor3 = Theme.AccentDark })
		end)
		if callback then
			callback(actionBtn)
		end
	end)
end
local function startTweenTo(targetCFrame) end
local function cancelTween() end
local function triggerHookset() end

local TabAutoFish = createTab("ออโต้ตกปลา", 1, "ระบบโยนเบ็ดและตวัดเบ็ด", "ระบบสู้ปลาและขายปลา")
local TabTween = createTab("ทวีนเดินทาง", 2, "จุดหมายในแผนที่ (Tween)", "แม่น้ำ บ้าน และยานพาหนะ")
local TabESP = createTab("มองทะลุ & บอส", 3, "บอสแม่น้ำและฝูงปลา", "ปรับแต่ง ESP ผู้เล่น")
local TabPlayer = createTab("ตัวละคร & FPS", 4, "การเคลื่อนไหวและกระโดด", "รางวัลสมุดปลา & บูสต์ FPS")
local TabSettings = createTab("ตั้งค่าเมนู", 5, "ปรับแต่งธีมและกันแบน", "จัดการหน้าต่างและเครดิต")
addToggle(TabAutoFish.Left, "เปิด/ปิด ออโต้ตกปลา (Auto Fish)", "โยนเบ็ด กรอสาย ตวัดเบ็ด สู้ปลา และดึงขึ้นฝั่งอัตโนมัติ", Config.AutoFish, function(val)
	Config.AutoFish = val
	StatusLabel.Text = val and "สถานะ: กำลังออโต้ตกปลา" or "สถานะ: พร้อมตกปลา"
end)

addToggle(TabAutoFish.Left, "กดตวัด & สู้ปลาอัตโนมัติ (PC & มือถือ)", "จำลองการแตะ/คลิกปุ่มตกปลาและส่งคำสั่งทันทีที่ปลาติดเบ็ด", Config.AutoHookTap, function(val)
	Config.AutoHookTap = val
end)

addSlider(TabAutoFish.Left, "ดีเลย์ตวัดเบ็ด (วินาที)", 0, 1.5, Config.HooksetDelay, true, function(val)
	Config.HooksetDelay = val
end)

addSegmented(TabAutoFish.Left, "ระยะโยนเบ็ด (Cast Distance)", "ไกล (Far)", "กลาง (Medium)", function(selected)
	Config.CastDistance = selected
	Config.CastHold = (selected == "ไกล (Far)") and 0.55 or 0.36
end)

addSlider(TabAutoFish.Left, "เวลาชาร์จโยนเบ็ด (วินาที)", 0.1, 1, Config.CastHold, true, function(val)
	Config.CastHold = val
end)

addToggle(TabAutoFish.Left, "กรอสายขณะล่อปลา (Auto Reel)", "กรอสายเข้าช้าๆ เพื่อล่อปลามากินเหยื่อ", Config.AutoReelLure, function(val)
	Config.AutoReelLure = val
end)

addSlider(TabAutoFish.Left, "ความเร็วกรอสายล่อปลา", 0.1, 3, Config.ReelSpeed, true, function(val)
	Config.ReelSpeed = val
end)

addToggle(TabAutoFish.Left, "กระตุกเหยื่ออัตโนมัติ (Auto Jerk)", "กระตุกเหยื่อปลอมเป็นจังหวะระหว่างล่อปลา", Config.AutoJerk, function(val)
	Config.AutoJerk = val
end)

addSlider(TabAutoFish.Left, "ดีเลย์กระตุกเหยื่อ (วินาที)", 0.3, 5, Config.JerkDelay, true, function(val)
	Config.JerkDelay = val
end)

addToggle(TabAutoFish.Right, "กันสายขาดอัจฉริยะ (Smart Fight)", "หยุดดึงและผ่อนรอกทันทีเมื่อแรงตึงสายสูงหรือปลาคลั่ง", Config.SmartFight, function(val)
	Config.SmartFight = val
end)

addSlider(TabAutoFish.Right, "เกณฑ์แรงตึงสายสูงสุด", 0.5, 0.95, Config.MaxTension, true, function(val)
	Config.MaxTension = val
end)

addToggle(TabAutoFish.Right, "เอียงคันเบ็ดอัตโนมัติ (Auto Steer)", "เอียงคันเบ็ดซ้าย-ขวาตามทิศทางปลาและปลดตออัตโนมัติ", Config.AutoSteer, function(val)
	Config.AutoSteer = val
end)

addToggle(TabAutoFish.Right, "ดึงสู้ปลารัวความเร็วสูง (Fast Tug)", "เร่งจังหวะดึงสู้ปลาเมื่อแรงตึงสายอยู่ในระดับปลอดภัย", Config.FastTug, function(val)
	Config.FastTug = val
end)

addToggle(TabAutoFish.Right, "ดึงสู้โดยไม่กรอสายพร้อมกัน", "สลับกรอเฉพาะตอนสายหย่อน ลดแรงตึงป้องกันสายขาด", Config.NoReelTug, function(val)
	Config.NoReelTug = val
end)

addToggle(TabAutoFish.Right, "ขายปลาอัตโนมัติ (Auto Sell)", "ส่งคำสั่งขายปลาทั้งหมดเมื่อจำนวนปลาในถังถึงเป้า", Config.AutoSell, function(val)
	Config.AutoSell = val
end)

addSlider(TabAutoFish.Right, "จำนวนปลาในถังก่อนขาย", 1, 30, Config.SellThreshold, false, function(val)
	Config.SellThreshold = val
end)

addButton(TabAutoFish.Right, "ขายปลาในถังทั้งหมด", "ขายปลาทันที", function(btn)
	if InputRemote then
		InputRemote:FireServer("sell", { all = true })
		btn.Text = "ขายสำเร็จ!"
		task.wait(1.2)
		btn.Text = "ขายปลาทันที"
	end
end)
local Waypoints = {
	Market = Vector3.new(-21.6, 7.4, 197.8),
	Pier = Vector3.new(-8.6, 4.5, 73.1),
	Noodle = Vector3.new(29.6, 3.5, 180),
	Coffee = Vector3.new(-366.7, 18.4, -161),
	Reservoir = Vector3.new(0, 10, -450),
	Dam = Vector3.new(0, 16, -160),
	MainRiver = Vector3.new(0, 5, 800),
	Downstream = Vector3.new(0, 5, 1200)
}

addSlider(TabTween.Left, "ความเร็วการทวีน (Studs/วิ)", 20, 150, Config.TweenSpeed, false, function(val)
	Config.TweenSpeed = val
end)

addButton(TabTween.Left, "ตลาดปลา (Fish Market)", "ทวีนไป", function()
	startTweenTo(CFrame.new(Waypoints.Market))
end)

addButton(TabTween.Left, "ท่าเรือแพตกปลา (Bait Pier)", "ทวีนไป", function()
	startTweenTo(CFrame.new(Waypoints.Pier))
end)

addButton(TabTween.Left, "ร้านก๋วยเตี๋ยวริมน้ำ", "ทวีนไป", function()
	startTweenTo(CFrame.new(Waypoints.Noodle))
end)

addButton(TabTween.Left, "ร้านกาแฟริมทาง (Coffee Shop)", "ทวีนไป", function()
	startTweenTo(CFrame.new(Waypoints.Coffee))
end)

addButton(TabTween.Left, "อ่างเก็บน้ำ (Reservoir)", "ทวีนไป", function()
	startTweenTo(CFrame.new(Waypoints.Reservoir))
end)

addButton(TabTween.Left, "สันเขื่อน (Dam Crest)", "ทวีนไป", function()
	startTweenTo(CFrame.new(Waypoints.Dam))
end)

addButton(TabTween.Right, "แม่น้ำสายหลัก (Main River)", "ทวีนไป", function()
	startTweenTo(CFrame.new(Waypoints.MainRiver))
end)

addButton(TabTween.Right, "แม่น้ำตอนล่าง (Downstream)", "ทวีนไป", function()
	startTweenTo(CFrame.new(Waypoints.Downstream))
end)

addButton(TabTween.Right, "บ้านของฉัน (My Plot)", "ทวีนกลับบ้าน", function()
	local plotId = LocalPlayer:GetAttribute("Plot")
	local town = Workspace:FindFirstChild("Town")
	local plots = town and town:FindFirstChild("Plots")
	local myPlot = plots and plots:FindFirstChild("Plot" .. tostring(plotId))
	if myPlot then
		startTweenTo(myPlot:GetPivot() + Vector3.new(0, 3, 0))
	end
end)

addButton(TabTween.Right, "ยกเลิกการทวีนกลางทาง", "หยุดทวีน", function()
	cancelTween()
end)

addButton(TabTween.Right, "เรียกเรือหางยาว (Longtail)", "เสกเรือ", function()
	if GarageRemote then
		GarageRemote:FireServer("boat", "longtail")
	end
end)

addButton(TabTween.Right, "เก็บเรือเข้าโรงเก็บ", "เก็บเรือ", function()
	if GarageRemote then
		GarageRemote:FireServer("boatAway")
	end
end)

addButton(TabTween.Right, "เรียกช้างมารับ (Elephant)", "เรียกช้าง", function()
	if GarageRemote then
		GarageRemote:FireServer("elephantCome")
	end
end)

addToggle(TabESP.Left, "แจ้งเตือนบอสแม่น้ำเกิด", "แสดงแถบแจ้งเตือนเมื่อบอสเกิดหรือเข้าใกล้รัศมี", Config.BossAlert, function(val)
	Config.BossAlert = val
end)

addToggle(TabESP.Left, "เปิดเรดาร์ตรวจคุณภาพน้ำ", "เปิดระบบเรดาร์ค้นหาฝูงปลาในน้ำ", Config.RadarMode, function(val)
	Config.RadarMode = val
	if InputRemote then
		InputRemote:FireServer("radarSwap", val)
	end
end)

addToggle(TabESP.Left, "ไฮไลท์ฝูงปลา (Fish Schools)", "เรืองแสงตำแหน่งฝูงปลาและจุดปลาชุกชุมในแม่น้ำ", Config.FishSchoolESP, function(val)
	Config.FishSchoolESP = val
end)

addToggle(TabESP.Left, "มองทะลุผู้เล่น (Player ESP)", "แสดงกรอบ ไฮไลท์ ชื่อ และระยะห่างผู้เล่นทุกคน", Config.ESPMaster, function(val)
	Config.ESPMaster = val
end)

addColorPicker(TabESP.Right, "เลือกสี ESP และไฮไลท์", ESPColors, function(col)
	Config.ESPColor = col
end)

addToggle(TabESP.Right, "โหมดสีรุ้ง (Rainbow ESP)", "ไล่เฉดสี RGB อัตโนมัติทั้งกรอบและไฮไลท์", Config.ESPRainbow, function(val)
	Config.ESPRainbow = val
end)

addToggle(TabESP.Right, "แสดงชื่อและระยะห่าง (เมตร)", "แสดงชื่อผู้เล่นและระยะห่างเหนือศีรษะ", Config.ESPNameDist, function(val)
	Config.ESPNameDist = val
end)

addSlider(TabESP.Right, "ระยะมองทะลุสูงสุด (เมตร)", 100, 3000, Config.ESPMaxDist, false, function(val)
	Config.ESPMaxDist = val
end)
addToggle(TabPlayer.Left, "วิ่งไวพิเศษ (Speed Boost)", "เพิ่มความเร็วการเดินและวิ่งของตัวละคร", Config.SpeedBoost, function(val)
	Config.SpeedBoost = val
	if not val then
		local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.WalkSpeed = 16
		end
	end
end)

addSlider(TabPlayer.Left, "ระดับความเร็ววิ่ง", 16, 150, Config.WalkSpeed, false, function(val)
	Config.WalkSpeed = val
end)

addToggle(TabPlayer.Left, "กระโดดสูงพิเศษ (High Jump)", "เพิ่มแรงกระโดดของตัวละคร", Config.HighJump, function(val)
	Config.HighJump = val
	if not val then
		local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.JumpPower = 50
		end
	end
end)

addSlider(TabPlayer.Left, "ระดับความสูงกระโดด", 50, 220, Config.JumpPower, false, function(val)
	Config.JumpPower = val
end)

addToggle(TabPlayer.Left, "กระโดดไม่จำกัด (Inf Jump)", "กระโดดกลางอากาศได้ต่อเนื่องทั้งมือถือและคอม", Config.InfiniteJump, function(val)
	Config.InfiniteJump = val
end)

addToggle(TabPlayer.Left, "เดินทะลุกำแพง (Noclip)", "เดินทะลุสิ่งกีดขวาง ต้นไม้ และรั้วได้ทั้งหมด", Config.Noclip, function(val)
	Config.Noclip = val
end)

addToggle(TabPlayer.Left, "โหมดบินอิสระ (Fly Mode)", "บินสำรวจตามทิศทางกล้องได้ทั้งมือถือและคอม", Config.FlyMode, function(val)
	Config.FlyMode = val
end)

addSlider(TabPlayer.Left, "ความเร็วการบิน", 15, 150, Config.FlySpeed, false, function(val)
	Config.FlySpeed = val
end)

local FishBookIds = {
	"chado", "barb", "catfish", "channa", "kasong", "plajad",
	"redtilapia", "tilapia", "featherback", "pacu", "peacockbass", "carp", "gourami"
}

addButton(TabPlayer.Right, "รับรางวัลสมุดปลาทั้งหมด", "กดรับทั้งหมด", function(btn)
	if InputRemote then
		for _, fishId in ipairs(FishBookIds) do
			InputRemote:FireServer("bookClaim", fishId)
			task.wait(0.04)
		end
		btn.Text = "รับสำเร็จ!"
		task.wait(1.3)
		btn.Text = "กดรับทั้งหมด"
	end
end)

addToggle(TabPlayer.Right, "ลดเอฟเฟกต์ (ลดแลค)", "ปิดอนุภาค ควัน และเอฟเฟกต์ฟุ้งกระจายในแมพ", Config.ReduceEffects, function(val)
	Config.ReduceEffects = val
	if val then
		for _, desc in ipairs(Workspace:GetDescendants()) do
			if desc:IsA("ParticleEmitter") or desc:IsA("Smoke") or desc:IsA("Fire") or desc:IsA("Sparkles") then
				desc.Enabled = false
			end
		end
	end
end)

addToggle(TabPlayer.Right, "ลดกราฟิกพื้นผิว (Low Graphics)", "ปรับวัสดุแมพให้เรียบเนียนและปิดเงาเพิ่มความลื่น", Config.LowGraphics, function(val)
	Config.LowGraphics = val
	if val then
		Lighting.GlobalShadows = false
		for _, desc in ipairs(Workspace:GetDescendants()) do
			if desc:IsA("BasePart") and not (LocalPlayer.Character and desc:IsDescendantOf(LocalPlayer.Character)) then
				desc.Material = Enum.Material.SmoothPlastic
				desc.Reflectance = 0
			elseif desc:IsA("Decal") or desc:IsA("Texture") then
				desc.Transparency = 1
			end
		end
	else
		Lighting.GlobalShadows = true
	end
end)

addToggle(TabPlayer.Right, "บูสต์ FPS สูงสุด (FPS Boost)", "ปิดหมอกและเอฟเฟกต์แสงโพสต์เพื่อเพิ่มเฟรมเรตสูงสุด", Config.FPSBoost, function(val)
	Config.FPSBoost = val
	if val then
		Lighting.FogEnd = 8999999488
		for _, child in ipairs(Lighting:GetChildren()) do
			if child:IsA("PostEffect") and child.Name ~= "ProScriptBlur" then
				child.Enabled = false
			end
		end
	end
end)

addSlider(TabSettings.Left, "ขนาดตัวอักษร (%)", 90, 125, Config.UIFontScale, false, function(val)
	applyFontScale(val)
end)

addSlider(TabSettings.Left, "ความโปร่งใสพื้นหลัง (%)", 0, 80, 4, false, function(val)
	applyTransparency(val / 100)
end)

addToggle(TabSettings.Left, "เบลอฉากหลังขณะเปิดเมนู", "เปิดเอฟเฟกต์เบลอภาพพื้นหลังเพื่อความสมูทสบายตา", Config.UIBlur, function(val)
	Config.UIBlur = val
	BlurEffectObj.Enabled = val and isWindowOpen and not isMinimized
	if BlurEffectObj.Enabled then
		playTween(BlurEffectObj, TweenFast, { Size = 12 })
	end
end)

addToggle(TabSettings.Left, "โหมดธีมสีซอฟต์สบายตา", "ปรับสีพื้นหลังเมนูให้สว่างและนุ่มนวลขึ้น", Config.LightSoftTheme, function(val)
	Config.LightSoftTheme = val
	if val then
		Theme.Background = Color3.fromRGB(22, 32, 26)
		Theme.Sidebar = Color3.fromRGB(27, 40, 33)
		Theme.ColumnBg = Color3.fromRGB(31, 46, 37)
		Theme.CardBg = Color3.fromRGB(38, 56, 46)
	else
		Theme.Background = Color3.fromRGB(13, 18, 15)
		Theme.Sidebar = Color3.fromRGB(17, 24, 20)
		Theme.ColumnBg = Color3.fromRGB(20, 29, 24)
		Theme.CardBg = Color3.fromRGB(26, 38, 31)
	end

	playTween(MainFrame, TweenFast, { BackgroundColor3 = Theme.Background })
	playTween(OpenButton, TweenFast, { BackgroundColor3 = Theme.Background })
	for _, subObj in ipairs(ThemeGroups.Sub) do
		playTween(subObj, TweenFast, { BackgroundColor3 = Theme.Sidebar })
	end
	for _, cardObj in ipairs(ThemeGroups.Cards) do
		if cardObj ~= Tabs[1].Button then
			playTween(cardObj, TweenFast, { BackgroundColor3 = Theme.CardBg })
		end
	end
end)

addToggle(TabSettings.Left, "กันแบนและกันโหวตเตะ (Anti-Ban)", "บล็อกคำสั่ง VoteKick, AdminPoll และ Kick อัตโนมัติ", Config.AntiBan, function(val)
	Config.AntiBan = val
end)

addToggle(TabSettings.Left, "ป้องกันหลุดเมื่ออยู่นิ่ง (Anti-AFK)", "ขยับสถานะจำลองอัตโนมัติไม่ให้โดนเตะออกจากเซิร์ฟ", Config.AntiAFK, function(val)
	Config.AntiAFK = val
end)

addButton(TabSettings.Right, "ช่องยูทูป: ช่องนี้เรื่องโปร", "เรื่องโปร Hub", function() end)

addButton(TabSettings.Right, "ดิสคอร์ดกลุ่มพูดคุย", "คัดลอกลิงก์", function(btn)
	pcall(function()
		if setClipboardFn then
			setClipboardFn("https://discord.gg/gZpkSgmR8")
			btn.Text = "คัดลอกแล้ว!"
			task.wait(1.5)
			btn.Text = "คัดลอกลิงก์"
		end
	end)
end)

addButton(TabSettings.Right, "รีเซ็ตตำแหน่งปุ่มเปิด/ปิด", "ซ้ายบนกลางๆ", function()
	playTween(OpenButton, TweenFast, { Position = DefaultOpenPos })
end)

addButton(TabSettings.Right, "คืนค่าขนาดหน้าต่าง", "ขนาดมาตรฐาน", function()
	playTween(MainFrame, TweenFast, { Size = UDim2.new(0, DefaultW, 0, DefaultH) })
	savedWindowSize = UDim2.new(0, DefaultW, 0, DefaultH)
end)

addButton(TabSettings.Right, "ปิดสคริปต์ถาวร", "ลบเมนู", function()
	Config.AutoFish = false
	cancelTween()
	for _, conn in ipairs(Connections) do
		pcall(function()
			conn:Disconnect()
		end)
	end
	_G.ProScriptRHConnections = {}
	if BlurEffectObj then
		BlurEffectObj:Destroy()
	end
	MainGui:Destroy()
end)

if Tabs[1] then
	Tabs[1].Page.Visible = true
	Tabs[1].Button.BackgroundColor3 = Theme.AccentDark
	Tabs[1].Label.TextColor3 = Theme.Background
	Tabs[1].Pill.BackgroundColor3 = Theme.Background
	Tabs[1].Pill.Size = UDim2.new(0, 4, 0, 22)
end
local resizing = false
local resizeInput = nil
local resizeStartPos = nil
local resizeStartSize = nil

trackConnection(ResizeHandle.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		resizing = true
		resizeStartPos = input.Position
		resizeStartSize = MainFrame.Size
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				resizing = false
			end
		end)
	end
end))

trackConnection(ResizeHandle.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		resizeInput = input
	end
end))

trackConnection(UserInputService.InputChanged:Connect(function(input)
	if input == resizeInput and resizing and not isMinimized then
		local delta = input.Position - resizeStartPos
		local scaleVal = (WindowScale.Scale > 0) and WindowScale.Scale or 1
		local newW = math.clamp(resizeStartSize.X.Offset + (delta.X / scaleVal), MinW, MaxW)
		local newH = math.clamp(resizeStartSize.Y.Offset + (delta.Y / scaleVal), MinH, MaxH)
		MainFrame.Size = UDim2.new(0, newW, 0, newH)
		savedWindowSize = MainFrame.Size
	end
end))

pcall(function()
	if hookMetaFn and getNamecallFn then
		local origNamecall = nil
		origNamecall = hookMetaFn(game, "__namecall", newCClosureFn(function(self, ...)
			if Config.AntiBan and not checkCallerFn() then
				local method = getNamecallFn()
				if (method == "Kick" or method == "Ban") and self == LocalPlayer then
					return nil
				end
				if (method == "FireServer" or method == "InvokeServer") and typeof(self) == "Instance" then
					if self.Name == "VoteKick" or self.Name == "AdminPoll" then
						return nil
					end
				end
			end
			return origNamecall(self, ...)
		end))
	end
end)

trackConnection(LocalPlayer.Idled:Connect(function()
	if Config.AntiAFK then
		pcall(function()
			VirtualUser:CaptureController()
			VirtualUser:ClickButton2(Vector2.new(0, 0))
		end)
	end
end))

local function findFishingButtons()
	local buttons = {}
	local fishingUi = PlayerGui:FindFirstChild("FishingUI")
	if fishingUi then
		local reelFrame = fishingUi:FindFirstChild("Reel")
		local mainBtn = reelFrame and reelFrame:FindFirstChild("Main")
		if mainBtn and mainBtn:IsA("GuiButton") then
			table.insert(buttons, mainBtn)
		end
		for _, desc in ipairs(fishingUi:GetDescendants()) do
			if desc:IsA("GuiButton") and desc.Visible and desc ~= mainBtn then
				local lowerName = string.lower(desc.Name)
				if string.find(lowerName, "main") or string.find(lowerName, "strike") or string.find(lowerName, "hook") or string.find(lowerName, "pull") or string.find(lowerName, "tap") or string.find(lowerName, "cast") or string.find(lowerName, "reel") then
					table.insert(buttons, desc)
				end
			end
		end
	end
	return buttons
end

local function tapFishingAction(holdSec)
	local holdTime = holdSec or 0.02
	local buttons = findFishingButtons()
	local primaryBtn = buttons[1]

	if fireSignalFn and #buttons > 0 then
		for _, btn in ipairs(buttons) do
			pcall(function()
				fireSignalFn(btn.MouseButton1Down)
			end)
			pcall(function()
				fireSignalFn(btn.InputBegan, { UserInputType = Enum.UserInputType.Touch })
			end)
		end
	end

	local posX, posY
	if primaryBtn and primaryBtn.AbsoluteSize.X > 0 then
		local inset = Vector2.new(0, 0)
		pcall(function()
			inset = GuiService:GetGuiInset()
		end)
		posX = primaryBtn.AbsolutePosition.X + (primaryBtn.AbsoluteSize.X * 0.5) + inset.X
		posY = primaryBtn.AbsolutePosition.Y + (primaryBtn.AbsoluteSize.Y * 0.5) + inset.Y
	else
		local vp = (Camera and Camera.ViewportSize) or Vector2.new(1280, 720)
		posX = vp.X * 0.5
		posY = vp.Y * 0.72
	end

	if VirtualInputManager then
		pcall(function()
			VirtualInputManager:SendMouseButtonEvent(posX, posY, 0, true, game, 0)
		end)
		pcall(function()
			VirtualInputManager:SendTouchEvent(1, 0, posX, posY)
		end)
	end

	pcall(function()
		VirtualUser:CaptureController()
		VirtualUser:Button1Down(Vector2.new(posX, posY))
	end)

	if holdTime > 0 then
		task.wait(holdTime)
	end

	if fireSignalFn and #buttons > 0 then
		for _, btn in ipairs(buttons) do
			pcall(function()
				fireSignalFn(btn.MouseButton1Up)
			end)
			pcall(function()
				fireSignalFn(btn.MouseButton1Click)
			end)
			pcall(function()
				fireSignalFn(btn.Activated)
			end)
		end
	end

	if VirtualInputManager then
		pcall(function()
			VirtualInputManager:SendMouseButtonEvent(posX, posY, 0, false, game, 0)
		end)
		pcall(function()
			VirtualInputManager:SendTouchEvent(1, 2, posX, posY)
		end)
	end

	pcall(function()
		VirtualUser:Button1Up(Vector2.new(posX, posY))
	end)
end

local function tapKeyCode(keyCode)
	if VirtualInputManager then
		pcall(function()
			VirtualInputManager:SendKeyEvent(true, keyCode, false, game)
			task.wait(0.02)
			VirtualInputManager:SendKeyEvent(false, keyCode, false, game)
		end)
	end
end
local FightState = {
	phase = "idle",
	tension = 0,
	fishStamina = 1,
	playerStamina = 1,
	isBurst = false,
	isSurge = false,
	isSnagged = false,
	gaveUp = false,
	lateralDir = 0,
	snagDir = 0,
	lastTick = 0
}

if TickRemote then
	trackConnection(TickRemote.OnClientEvent:Connect(function(payload)
		if typeof(payload) == "table" then
			if payload.ph then FightState.phase = payload.ph end
			if typeof(payload.te) == "number" then FightState.tension = payload.te end
			if typeof(payload.fs) == "number" then FightState.fishStamina = payload.fs end
			if typeof(payload.ps) == "number" then FightState.playerStamina = payload.ps end
			if payload.bu ~= nil then FightState.isBurst = (payload.bu == true) end
			if payload.sw ~= nil then FightState.isSurge = (payload.sw == true) end
			if payload.sn ~= nil then FightState.isSnagged = (payload.sn == true) end
			if payload.gu ~= nil then FightState.gaveUp = (payload.gu == true) end
			if typeof(payload.ld) == "number" then FightState.lateralDir = payload.ld end
			if typeof(payload.sd) == "number" then FightState.snagDir = payload.sd end
			FightState.lastTick = os.clock()
			if (payload.ph == "strike" or payload.ph == "bite") and Config.AutoFish then
				triggerHookset()
			end
		end
	end))
end

local lastHookClock = 0
local hookingInProgress = false

function triggerHookset()
	local now = os.clock()
	if hookingInProgress or (now - lastHookClock) < 0.22 then
		return
	end
	hookingInProgress = true
	lastHookClock = now

	task.spawn(function()
		local delaySec = Config.HooksetDelay or 0.05
		if delaySec > 0 then
			task.wait(delaySec)
		end
		if InputRemote then
			pcall(function() InputRemote:FireServer("hookset") end)
			pcall(function() InputRemote:FireServer("strike") end)
		end
		if Config.AutoHookTap then
			tapFishingAction(0.04)
			tapKeyCode(Enum.KeyCode.E)
		end
		task.wait(0.12)
		hookingInProgress = false
	end)
end

if StateRemote then
	trackConnection(StateRemote.OnClientEvent:Connect(function(kind, data)
		if (kind == "strike" or kind == "bite") and Config.AutoFish then
			triggerHookset()
		end
		if Config.BossAlert then
			if kind == "announce" and typeof(data) == "table" and data.k == "announce.outBoss" then
				local pInfo = data.p
				local bossName = (pInfo and tostring(pInfo.boss)) or "บอส"
				local zoneName = (pInfo and tostring(pInfo.zone)) or "แม่น้ำ"
				StatusLabel.Text = "พบ " .. bossName .. " @ " .. zoneName
			elseif kind == "bossTrack" and typeof(data) == "table" and data.id then
				StatusLabel.Text = "พบบอส: " .. tostring(data.id)
			end
		end
	end))
end

trackConnection(LocalPlayer:GetAttributeChangedSignal("FishPhase"):Connect(function()
	local phaseAttr = LocalPlayer:GetAttribute("FishPhase")
	if (phaseAttr == "strike" or phaseAttr == "bite") and Config.AutoFish then
		triggerHookset()
	end
end))

local function performCast()
	local hold = math.clamp(tonumber(Config.CastHold) or 0.55, 0.08, 1.5)
	tapFishingAction(hold)
end

local currentSteerDir = 0
local function setSteerDirection(dir)
	if currentSteerDir == dir then
		return
	end
	currentSteerDir = dir
	if InputRemote then
		pcall(function()
			InputRemote:FireServer("steer", dir)
		end)
	end
	if VirtualInputManager then
		pcall(function()
			if dir > 0 then
				VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.A, false, game)
				VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.D, false, game)
			elseif dir < 0 then
				VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.D, false, game)
				VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.A, false, game)
			else
				VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.A, false, game)
				VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.D, false, game)
			end
		end)
	end
end

local lastTugTap = 0
local function pullAndReel(tugInterval, forceReel)
	if InputRemote then
		if not Config.NoReelTug or forceReel then
			pcall(function()
				InputRemote:FireServer("pull", tugInterval)
				InputRemote:FireServer("reel", 1)
			end)
		else
			local safeToReel = (FightState.tension <= Config.ReelBelowTension)
				and not FightState.isBurst
				and not FightState.isSurge
				and not FightState.isSnagged
			if safeToReel then
				pcall(function()
					InputRemote:FireServer("reel", 1)
				end)
			else
				pcall(function()
					InputRemote:FireServer("pull", tugInterval)
					InputRemote:FireServer("reel", 0)
				end)
			end
		end
	end

	if Config.AutoHookTap then
		local now = os.clock()
		local interval = Config.FastTug and 0.08 or 0.14
		if (now - lastTugTap) >= interval then
			lastTugTap = now
			task.spawn(function()
				tapFishingAction(0.015)
			end)
		end
	end
end

local lastLureAction = 0
local lastCastAttempt = 0

task.spawn(function()
	while MainGui.Parent do
		task.wait(0.05)
		if not Config.AutoFish then
			if currentSteerDir ~= 0 then
				setSteerDirection(0)
			end
		else
			local char = LocalPlayer.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local root = char and char:FindFirstChild("HumanoidRootPart")

			if hum and root and hum.Health > 0 then
				local rod = char:FindFirstChild("คันเบ็ด") or char:FindFirstChildOfClass("Tool")
				if not rod then
					local bpRod = LocalPlayer.Backpack:FindFirstChild("คันเบ็ด")
					if not bpRod then
						for _, tool in ipairs(LocalPlayer.Backpack:GetChildren()) do
							if tool:IsA("Tool") and (string.find(tool.Name, "เบ็ด") or string.find(string.lower(tool.Name), "rod")) then
								bpRod = tool
								break
							end
						end
					end
					if bpRod then
						pcall(function()
							hum:EquipTool(bpRod)
						end)
						task.wait(0.35)
					end
				end

				local phase = LocalPlayer:GetAttribute("FishPhase") or FightState.phase or "idle"
				local now = os.clock()

				if Config.AutoSell and phase == "idle" then
					local bucketCount = tonumber(LocalPlayer:GetAttribute("BucketN")) or 0
					if bucketCount >= Config.SellThreshold and InputRemote then
						pcall(function()
							InputRemote:FireServer("sell", { all = true })
						end)
						task.wait(0.8)
					end
				end

				if phase == "idle" then
					if currentSteerDir ~= 0 then
						setSteerDirection(0)
					end
					if (now - lastCastAttempt) > 1.25 then
						lastCastAttempt = now
						performCast()
					end
				elseif phase == "flight" or phase == "pending" then
					lastLureAction = now
					if currentSteerDir ~= 0 then
						setSteerDirection(0)
					end
				elseif phase == "lure" then
					if currentSteerDir ~= 0 then
						setSteerDirection(0)
					end
					if Config.AutoJerk and (now - lastLureAction) >= Config.JerkDelay then
						lastLureAction = now
						if InputRemote then
							pcall(function()
								InputRemote:FireServer("jerk")
							end)
						end
						tapKeyCode(Enum.KeyCode.E)
					end
					if InputRemote then
						local lureReelSpd = Config.AutoReelLure and Config.ReelSpeed or 0
						pcall(function()
							InputRemote:FireServer("reel", lureReelSpd)
						end)
					end
				elseif phase == "strike" or phase == "bite" then
					triggerHookset()
				elseif phase == "fight" then
					if Config.AutoSteer then
						if FightState.isSnagged then
							if FightState.snagDir < 0 then
								setSteerDirection(-1)
							elseif FightState.snagDir > 0 then

                  local activeTween = nil
local tweening = false
local tweenBodyVel = nil
local tweenNoclipConn = nil

function cancelTween()
	if activeTween then
		pcall(function()
			activeTween:Cancel()
		end)
		activeTween = nil
	end
	tweening = false
	if tweenBodyVel and tweenBodyVel.Parent then
		tweenBodyVel:Destroy()
		tweenBodyVel = nil
	end
	if tweenNoclipConn then
		tweenNoclipConn:Disconnect()
		tweenNoclipConn = nil
	end
	local char = LocalPlayer.Character
	if char and not Config.Noclip then
		for _, part in ipairs(char:GetDescendants()) do
			if part:IsA("BasePart") then
				part.CanCollide = true
			end
		end
	end
end

function startTweenTo(goalCFrame)
	local char = LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not root or not hum then
		return
	end

	cancelTween()
	local speed = Config.TweenSpeed or 65
	local dist = (goalCFrame.Position - root.Position).Magnitude
	local duration = math.max(0.2, dist / speed)

	tweenBodyVel = Instance.new("BodyVelocity")
	tweenBodyVel.Velocity = Vector3.new(0, 0, 0)
	tweenBodyVel.MaxForce = Vector3.new(1000000, 1000000, 1000000)
	tweenBodyVel.Parent = root

	tweening = true
	tweenNoclipConn = RunService.Stepped:Connect(function()
		if not tweening or not char then
			if tweenNoclipConn then
				tweenNoclipConn:Disconnect()
				tweenNoclipConn = nil
			end
			return
		end
		for _, part in ipairs(char:GetDescendants()) do
			if part:IsA("BasePart") then
				part.CanCollide = false
			end
		end
	end)

	local twInfo = TweenInfo.new(duration, Enum.EasingStyle.Linear)
	activeTween = TweenService:Create(root, twInfo, { CFrame = goalCFrame })
	activeTween.Completed:Connect(function()
		cancelTween()
	end)
	activeTween:Play()
end

trackConnection(UserInputService.JumpRequest:Connect(function()
	if Config.InfiniteJump then
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then
			hum:ChangeState(Enum.HumanoidStateType.Jumping)
		end
	end
end))

local ESPContainer = Instance.new("Frame")
ESPContainer.Name = "ProScriptESPContainer"
ESPContainer.Parent = MainGui
ESPContainer.BackgroundTransparency = 1
ESPContainer.Size = UDim2.new(1, 0, 1, 0)
ESPContainer.ZIndex = 1

local PlayerESPEntries = {}

local function createPlayerESP(plr)
	local holder = Instance.new("Frame")
	holder.Name = plr.Name .. "_ESP"
	holder.Parent = ESPContainer
	holder.BackgroundTransparency = 1
	holder.Size = UDim2.new(1, 0, 1, 0)
	holder.Visible = false

	local box = Instance.new("Frame")
	box.Name = "Box"
	box.Parent = holder
	box.BackgroundTransparency = 1
	box.BorderSizePixel = 0

	local boxStroke = Instance.new("UIStroke")
	boxStroke.Color = Config.ESPColor
	boxStroke.Thickness = 1.6
	boxStroke.Parent = box

	local nameLbl = Instance.new("TextLabel")
	nameLbl.Name = "NameDist"
	nameLbl.Parent = box
	nameLbl.BackgroundTransparency = 1
	nameLbl.Position = UDim2.new(0.5, -110, 0, -19)
	nameLbl.Size = UDim2.new(0, 220, 0, 16)
	nameLbl.Font = Typography.FontBold
	nameLbl.TextColor3 = Theme.TextPrimary
	nameLbl.TextStrokeTransparency = 0.15
	nameLbl.TextSize = 12

	PlayerESPEntries[plr] = {
		Holder = holder,
		Box = box,
		BoxStroke = boxStroke,
		NameLbl = nameLbl
	}
end

trackConnection(Players.PlayerRemoving:Connect(function(plr)
	if PlayerESPEntries[plr] then
		if PlayerESPEntries[plr].Holder then
			PlayerESPEntries[plr].Holder:Destroy()
		end
		PlayerESPEntries[plr] = nil
	end
end))

local function getActiveESPColor()
	if Config.ESPRainbow then
		return Color3.fromHSV((tick() * 0.28) % 1, 0.85, 1)
	end
	return Config.ESPColor
end

local flyBodyVel = nil
local flyBodyGyro = nil

trackConnection(RunService.RenderStepped:Connect(function()
	if not MainGui.Parent then
		return
	end
	Camera = Workspace.CurrentCamera
	if not Camera then
		return
	end

	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")

	if char and hum and root then
		if Config.Noclip then
			for _, part in ipairs(char:GetDescendants()) do
				if part:IsA("BasePart") and part.CanCollide then
					part.CanCollide = false
				end
			end
		end

		if Config.SpeedBoost and not hum.SeatPart then
			hum.WalkSpeed = Config.WalkSpeed
		end

		if Config.HighJump then
			hum.UseJumpPower = true
			hum.JumpPower = Config.JumpPower
		end

		if Config.FlyMode then
			hum.PlatformStand = true
			if not flyBodyVel or flyBodyVel.Parent ~= root then
				flyBodyVel = Instance.new("BodyVelocity")
				flyBodyVel.MaxForce = Vector3.new(8999999488, 8999999488, 8999999488)
				flyBodyVel.Velocity = Vector3.new(0, 0, 0)
				flyBodyVel.Parent = root
			end
			if not flyBodyGyro or flyBodyGyro.Parent ~= root then
				flyBodyGyro = Instance.new("BodyGyro")
				flyBodyGyro.MaxTorque = Vector3.new(8999999488, 8999999488, 8999999488)
				flyBodyGyro.P = 90000
				flyBodyGyro.Parent = root
			end
			flyBodyGyro.CFrame = Camera.CFrame
			local moveDir = hum.MoveDirection
			if moveDir.Magnitude > 0 then
				local forwardSign = (moveDir:Dot(Camera.CFrame.LookVector) >= 0) and 1 or -1
				flyBodyVel.Velocity = ((Camera.CFrame.LookVector * forwardSign) + moveDir).Unit * Config.FlySpeed
			else
				flyBodyVel.Velocity = Vector3.new(0, 0, 0)
			end
		else
			if flyBodyVel then
				flyBodyVel:Destroy()
				flyBodyVel = nil
			end
			if flyBodyGyro then
				flyBodyGyro:Destroy()
				flyBodyGyro = nil
			end
			if hum.PlatformStand then
				hum.PlatformStand = false
			end
		end
	end

	local activeCol = getActiveESPColor()
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			if not PlayerESPEntries[plr] then
				createPlayerESP(plr)
			end
			local entry = PlayerESPEntries[plr]
			local pChar = plr.Character
			local pRoot = pChar and pChar:FindFirstChild("HumanoidRootPart")
			local pHum = pChar and pChar:FindFirstChildOfClass("Humanoid")

			if Config.ESPMaster and pRoot and (not pHum or pHum.Health > 0) then
				local rawDist = root and (pRoot.Position - root.Position).Magnitude or (pRoot.Position - Camera.CFrame.Position).Magnitude
				local meters = math.floor(rawDist * 0.28)
				local screenPos, onScreen = Camera:WorldToViewportPoint(pRoot.Position)

				if onScreen and screenPos.Z > 0.5 and meters <= Config.ESPMaxDist then
					entry.Holder.Visible = true
					local boxH = math.clamp((1 / (screenPos.Z * math.tan(math.rad(Camera.FieldOfView * 0.5)) * 2)) * 1000, 18, 360)
					local boxW = math.clamp(boxH * 0.62, 12, 240)
					entry.Box.Position = UDim2.new(0, screenPos.X - (boxW / 2), 0, screenPos.Y - (boxH / 2))
					entry.Box.Size = UDim2.new(0, boxW, 0, boxH)
					entry.BoxStroke.Color = activeCol
					entry.NameLbl.Visible = Config.ESPNameDist
					entry.NameLbl.TextColor3 = activeCol
					entry.NameLbl.Text = string.format("%s (%d ม.)", plr.DisplayName or plr.Name, meters)
				else
					entry.Holder.Visible = false
				end
			else
				entry.Holder.Visible = false
			end
		end
	end
end))

local function setHighlight(targetObj, colorVal, enabledFlag)
	if not targetObj or not targetObj.Parent then
		return
	end
	local hl = targetObj:FindFirstChild("ProScriptHL")
	if enabledFlag then
		if not hl then
			hl = Instance.new("Highlight")
			hl.Name = "ProScriptHL"
			hl.FillTransparency = 0.6
			hl.OutlineTransparency = 0.1
			hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
			hl.Parent = targetObj
		end
		hl.FillColor = colorVal
		hl.OutlineColor = colorVal
		hl.Enabled = true
	elseif hl then
		hl:Destroy()
	end
end

task.spawn(function()
	while MainGui.Parent do
		local activeCol = getActiveESPColor()
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer and plr.Character then
				setHighlight(plr.Character, activeCol, Config.ESPMaster)
			end
		end

		local fishFolder = Workspace:FindFirstChild("WaterStyleFX") or Workspace:FindFirstChild("FishingFX")
		if fishFolder then
			for _, child in ipairs(fishFolder:GetChildren()) do
				if child:IsA("Model") or child:IsA("BasePart") then
					setHighlight(child, Color3.fromRGB(55, 215, 255), Config.FishSchoolESP)
				end
			end
		end

		task.wait(0.45)
	end
end)
                  
