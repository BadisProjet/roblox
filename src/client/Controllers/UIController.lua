--!strict
--[[
	Construction et gestion de toute l'interface utilisateur
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local UIController = {}
UIController.ScreenGui = nil :: ScreenGui?
UIController.HUD = {} :: { [string]: GuiObject }
UIController.Frames = {} :: { [string]: Frame }

function UIController:Init()
	self:BuildUI()
end

function UIController:BuildUI()
	if playerGui:FindFirstChild("SplashAndDashUI") then
		playerGui.SplashAndDashUI:Destroy()
	end

	local gui = Instance.new("ScreenGui")
	gui.Name = "SplashAndDashUI"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = playerGui
	self.ScreenGui = gui

	self:BuildHUD(gui)
	self:BuildSkipPopup(gui)
	self:BuildShop(gui)
	self:BuildQueueOverlay(gui)
	self:BuildRevengeBanner(gui)
	self:BuildSlideReward(gui)
end

function UIController:BuildHUD(parent: ScreenGui)
	local hud = Instance.new("Frame")
	hud.Name = "HUD"
	hud.Size = UDim2.new(1, 0, 0, 80)
	hud.BackgroundTransparency = 1
	hud.Parent = parent
	self.HUD.Container = hud

	local stageLabel = Instance.new("TextLabel")
	stageLabel.Name = "StageLabel"
	stageLabel.Size = UDim2.new(0, 300, 0, 30)
	stageLabel.Position = UDim2.new(0, 16, 0, 12)
	stageLabel.BackgroundTransparency = 1
	stageLabel.Text = "Étape: La Rambarde Rouillée"
	stageLabel.TextColor3 = Color3.new(1, 1, 1)
	stageLabel.TextXAlignment = Enum.TextXAlignment.Left
	stageLabel.Font = Enum.Font.GothamBold
	stageLabel.TextSize = 18
	stageLabel.Parent = hud
	self.HUD.StageLabel = stageLabel

	local coinsLabel = Instance.new("TextLabel")
	coinsLabel.Name = "CoinsLabel"
	coinsLabel.Size = UDim2.new(0, 200, 0, 30)
	coinsLabel.Position = UDim2.new(0, 16, 0, 42)
	coinsLabel.BackgroundTransparency = 1
	coinsLabel.Text = "🪙 0"
	coinsLabel.TextColor3 = Color3.fromRGB(255, 215, 0)
	coinsLabel.TextXAlignment = Enum.TextXAlignment.Left
	coinsLabel.Font = Enum.Font.GothamBold
	coinsLabel.TextSize = 20
	coinsLabel.Parent = hud
	self.HUD.CoinsLabel = coinsLabel

	local fallsLabel = Instance.new("TextLabel")
	fallsLabel.Name = "FallsLabel"
	fallsLabel.Size = UDim2.new(0, 200, 0, 30)
	fallsLabel.Position = UDim2.new(1, -216, 0, 12)
	fallsLabel.BackgroundTransparency = 1
	fallsLabel.Text = "Chutes: 0"
	fallsLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
	fallsLabel.TextXAlignment = Enum.TextXAlignment.Right
	fallsLabel.Font = Enum.Font.Gotham
	fallsLabel.TextSize = 16
	fallsLabel.Parent = hud
	self.HUD.FallsLabel = fallsLabel

	local serverFalls = Instance.new("TextLabel")
	serverFalls.Name = "ServerFallsLabel"
	serverFalls.Size = UDim2.new(0, 220, 0, 24)
	serverFalls.Position = UDim2.new(0.5, -110, 0, 12)
	serverFalls.BackgroundTransparency = 1
	serverFalls.Text = "Serveur: 0 chutes"
	serverFalls.TextColor3 = Color3.fromRGB(200, 150, 255)
	serverFalls.Font = Enum.Font.GothamBold
	serverFalls.TextSize = 14
	serverFalls.Parent = hud
	self.HUD.ServerFallsLabel = serverFalls

	local shopBtn = Instance.new("TextButton")
	shopBtn.Name = "ShopButton"
	shopBtn.Size = UDim2.new(0, 100, 0, 36)
	shopBtn.Position = UDim2.new(1, -116, 0, 44)
	shopBtn.BackgroundColor3 = Color3.fromRGB(255, 100, 50)
	shopBtn.Text = "SHOP"
	shopBtn.TextColor3 = Color3.new(1, 1, 1)
	shopBtn.Font = Enum.Font.GothamBold
	shopBtn.TextSize = 16
	shopBtn.Parent = hud
	self.HUD.ShopButton = shopBtn

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = shopBtn
end

function UIController:BuildSkipPopup(parent: ScreenGui)
	local frame = Instance.new("Frame")
	frame.Name = "SkipPopup"
	frame.Size = UDim2.new(0, 420, 0, 280)
	frame.Position = UDim2.new(0.5, -210, 0.5, -140)
	frame.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
	frame.Visible = false
	frame.Parent = parent
	self.Frames.SkipPopup = frame

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 16)
	corner.Parent = frame

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(255, 80, 80)
	stroke.Thickness = 3
	stroke.Parent = frame

	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.Size = UDim2.new(1, -20, 0, 40)
	title.Position = UDim2.new(0, 10, 0, 12)
	title.BackgroundTransparency = 1
	title.Text = "TU ES TOMBÉ!"
	title.TextColor3 = Color3.fromRGB(255, 80, 80)
	title.Font = Enum.Font.GothamBold
	title.TextSize = 28
	title.Parent = frame

	local subtitle = Instance.new("TextLabel")
	subtitle.Name = "Subtitle"
	subtitle.Size = UDim2.new(1, -20, 0, 60)
	subtitle.Position = UDim2.new(0, 10, 0, 52)
	subtitle.BackgroundTransparency = 1
	subtitle.Text = "47 min investies...\nSkip cette étape?"
	subtitle.TextColor3 = Color3.fromRGB(200, 200, 210)
	subtitle.Font = Enum.Font.Gotham
	subtitle.TextSize = 16
	subtitle.TextWrapped = true
	subtitle.Parent = frame

	local timer = Instance.new("TextLabel")
	timer.Name = "Timer"
	timer.Size = UDim2.new(1, -20, 0, 24)
	timer.Position = UDim2.new(0, 10, 0, 120)
	timer.BackgroundTransparency = 1
	timer.Text = "Offre expire dans 10s"
	timer.TextColor3 = Color3.fromRGB(255, 200, 50)
	timer.Font = Enum.Font.GothamBold
	timer.TextSize = 14
	timer.Parent = frame

	local skipBtn = Instance.new("TextButton")
	skipBtn.Name = "SkipButton"
	skipBtn.Size = UDim2.new(1, -40, 0, 50)
	skipBtn.Position = UDim2.new(0, 20, 0, 155)
	skipBtn.BackgroundColor3 = Color3.fromRGB(80, 200, 80)
	skipBtn.Text = "🚁 SKIP — 49 R$"
	skipBtn.TextColor3 = Color3.new(1, 1, 1)
	skipBtn.Font = Enum.Font.GothamBold
	skipBtn.TextSize = 20
	skipBtn.Parent = frame

	local skipCorner = Instance.new("UICorner")
	skipCorner.CornerRadius = UDim.new(0, 10)
	skipCorner.Parent = skipBtn

	local declineBtn = Instance.new("TextButton")
	declineBtn.Name = "DeclineButton"
	declineBtn.Size = UDim2.new(0.45, 0, 0, 36)
	declineBtn.Position = UDim2.new(0.025, 0, 0, 220)
	declineBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
	declineBtn.Text = "Non merci"
	declineBtn.TextColor3 = Color3.fromRGB(180, 180, 190)
	declineBtn.Font = Enum.Font.Gotham
	declineBtn.TextSize = 14
	declineBtn.Parent = frame

	local revengeBtn = Instance.new("TextButton")
	revengeBtn.Name = "RevengeButton"
	revengeBtn.Size = UDim2.new(0.45, 0, 0, 36)
	revengeBtn.Position = UDim2.new(0.525, 0, 0, 220)
	revengeBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
	revengeBtn.Text = "Vengeance 59 R$"
	revengeBtn.TextColor3 = Color3.new(1, 1, 1)
	revengeBtn.Font = Enum.Font.GothamBold
	revengeBtn.TextSize = 14
	revengeBtn.Visible = false
	revengeBtn.Parent = frame

	for _, btn in { declineBtn, revengeBtn } do
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, 8)
		c.Parent = btn
	end
end

function UIController:BuildShop(parent: ScreenGui)
	local frame = Instance.new("Frame")
	frame.Name = "Shop"
	frame.Size = UDim2.new(0, 500, 0, 450)
	frame.Position = UDim2.new(0.5, -250, 0.5, -225)
	frame.BackgroundColor3 = Color3.fromRGB(15, 15, 25)
	frame.Visible = false
	frame.Parent = parent
	self.Frames.Shop = frame

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 12)
	corner.Parent = frame

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, 0, 0, 40)
	title.BackgroundTransparency = 1
	title.Text = "SHOP — Splash & Dash"
	title.TextColor3 = Color3.new(1, 1, 1)
	title.Font = Enum.Font.GothamBold
	title.TextSize = 22
	title.Parent = frame

	local closeBtn = Instance.new("TextButton")
	closeBtn.Name = "CloseButton"
	closeBtn.Size = UDim2.new(0, 36, 0, 36)
	closeBtn.Position = UDim2.new(1, -44, 0, 4)
	closeBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
	closeBtn.Text = "X"
	closeBtn.TextColor3 = Color3.new(1, 1, 1)
	closeBtn.Font = Enum.Font.GothamBold
	closeBtn.TextSize = 18
	closeBtn.Parent = frame

	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = "ProductList"
	scroll.Size = UDim2.new(1, -20, 1, -50)
	scroll.Position = UDim2.new(0, 10, 0, 45)
	scroll.BackgroundTransparency = 1
	scroll.ScrollBarThickness = 6
	scroll.CanvasSize = UDim2.new(0, 0, 0, 800)
	scroll.Parent = frame

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 8)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = scroll
end

function UIController:BuildQueueOverlay(parent: ScreenGui)
	local frame = Instance.new("Frame")
	frame.Name = "QueueOverlay"
	frame.Size = UDim2.new(0, 300, 0, 80)
	frame.Position = UDim2.new(0.5, -150, 0, 100)
	frame.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
	frame.BackgroundTransparency = 0.2
	frame.Visible = false
	frame.Parent = parent
	self.Frames.QueueOverlay = frame

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = frame

	local label = Instance.new("TextLabel")
	label.Name = "QueueLabel"
	label.Size = UDim2.new(1, -10, 1, -10)
	label.Position = UDim2.new(0, 5, 0, 5)
	label.BackgroundTransparency = 1
	label.Text = "File d'attente: 03:00"
	label.TextColor3 = Color3.new(1, 1, 1)
	label.Font = Enum.Font.GothamBold
	label.TextSize = 20
	label.Parent = frame
end

function UIController:BuildRevengeBanner(parent: ScreenGui)
	local frame = Instance.new("Frame")
	frame.Name = "RevengeBanner"
	frame.Size = UDim2.new(0, 350, 0, 50)
	frame.Position = UDim2.new(0.5, -175, 0, 90)
	frame.BackgroundColor3 = Color3.fromRGB(180, 30, 30)
	frame.Visible = false
	frame.Parent = parent
	self.Frames.RevengeBanner = frame

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = frame

	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = "Tu as été poussé par X!"
	label.TextColor3 = Color3.new(1, 1, 1)
	label.Font = Enum.Font.GothamBold
	label.TextSize = 16
	label.Parent = frame
end

function UIController:BuildSlideReward(parent: ScreenGui)
	local label = Instance.new("TextLabel")
	label.Name = "SlideRewardLabel"
	label.Size = UDim2.new(0, 400, 0, 60)
	label.Position = UDim2.new(0.5, -200, 0.4, 0)
	label.BackgroundTransparency = 1
	label.Text = "+250 🪙"
	label.TextColor3 = Color3.fromRGB(255, 215, 0)
	label.Font = Enum.Font.GothamBold
	label.TextSize = 48
	label.Visible = false
	label.Parent = parent
	self.HUD.SlideRewardLabel = label
end

function UIController:ShowFrame(name: string, visible: boolean)
	local frame = self.Frames[name]
	if frame then
		frame.Visible = visible
		if visible and name == "SkipPopup" then
			frame.Size = UDim2.new(0, 0, 0, 0)
			frame.Position = UDim2.new(0.5, 0, 0.5, 0)
			TweenService:Create(frame, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
				Size = UDim2.new(0, 420, 0, 280),
				Position = UDim2.new(0.5, -210, 0.5, -140),
			}):Play()
		end
	end
end

function UIController:GetSkipPopup(): Frame?
	return self.Frames.SkipPopup
end

function UIController:GetShop(): Frame?
	return self.Frames.Shop
end

return UIController
