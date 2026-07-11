--!strict
--[[
	UI stress social — chuchotements, mur de la honte HUD, pack rage
]]

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local Remotes = require(game.ReplicatedStorage.Shared.Remotes)
local ProductCatalog = require(game.ReplicatedStorage.Shared.ProductCatalog)
local Constants = require(game.ReplicatedStorage.Shared.Constants)

local UIController = require(script.Parent.UIController)

local player = Players.LocalPlayer

local SocialStressController = {}

function SocialStressController:Init()
	self:BuildWhisperContainer()
	self:BuildRagePackPopup()

	Remotes.SocialUpdate.OnClientEvent:Connect(function(data)
		self:UpdateSocialHUD(data)
	end)

	Remotes.WhisperMessage.OnClientEvent:Connect(function(payload)
		self:ShowWhisper(payload.Text, payload.Type)
	end)

	Remotes.RagePackOffer.OnClientEvent:Connect(function(payload)
		self:ShowRagePack(payload)
	end)

	Remotes.ServerEvent.OnClientEvent:Connect(function(eventType: string, ...)
		if eventType == "FogTarget" then
			local args = { ... }
			self:ApplyLocalFog(args[1], args[2] or Constants.FOG_DURATION)
		elseif eventType == "LuckBoost" then
			local args = { ... }
			self:ShowWhisper(string.format("%s a activé Luck Boost — plateformes ralenties!", args[1]), "Warning")
		end
	end)
end

function SocialStressController:BuildWhisperContainer()
	local gui = UIController.ScreenGui
	if not gui then
		return
	end

	local container = Instance.new("Frame")
	container.Name = "WhisperContainer"
	container.Size = UDim2.new(0, 360, 0, 200)
	container.Position = UDim2.new(0.5, -180, 1, -220)
	container.BackgroundTransparency = 1
	container.Parent = gui

	local layout = Instance.new("UIListLayout")
	layout.VerticalAlignment = Enum.VerticalAlignment.Bottom
	layout.Padding = UDim.new(0, 6)
	layout.Parent = container

	UIController.Frames.WhisperContainer = container
end

function SocialStressController:ShowWhisper(text: string, msgType: string?)
	local container = UIController.Frames.WhisperContainer
	if not container then
		return
	end

	local colors = {
		Skip = Color3.fromRGB(255, 150, 50),
		Legend = Color3.fromRGB(255, 215, 0),
		Warning = Color3.fromRGB(255, 80, 80),
		Success = Color3.fromRGB(80, 255, 120),
		Info = Color3.fromRGB(180, 180, 200),
	}

	local toast = Instance.new("TextLabel")
	toast.Size = UDim2.new(1, 0, 0, 36)
	toast.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
	toast.BackgroundTransparency = 0.2
	toast.Text = "  " .. text
	toast.TextColor3 = colors[msgType or "Info"] or colors.Info
	toast.Font = Enum.Font.GothamBold
	toast.TextSize = 14
	toast.TextXAlignment = Enum.TextXAlignment.Left
	toast.Parent = container

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = toast

	task.delay(4, function()
		TweenService:Create(toast, TweenInfo.new(0.5), { TextTransparency = 1, BackgroundTransparency = 1 }):Play()
		task.delay(0.5, function()
			toast:Destroy()
		end)
	end)
end

function SocialStressController:UpdateSocialHUD(data: any)
	local fallsLabel = UIController.HUD.ServerFallsLabel :: TextLabel?
	if fallsLabel then
		fallsLabel.Text = string.format("Serveur: %d chutes", data.ServerFalls or 0)
	end
end

function SocialStressController:BuildRagePackPopup()
	local gui = UIController.ScreenGui
	if not gui then
		return
	end

	local frame = Instance.new("Frame")
	frame.Name = "RagePack"
	frame.Size = UDim2.new(0, 380, 0, 200)
	frame.Position = UDim2.new(0.5, -190, 0, 120)
	frame.BackgroundColor3 = Color3.fromRGB(50, 10, 10)
	frame.Visible = false
	frame.Parent = gui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 12)
	corner.Parent = frame

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -10, 0, 50)
	title.Position = UDim2.new(0, 5, 0, 8)
	title.BackgroundTransparency = 1
	title.Text = "🔥 PACK RAGE -20%"
	title.TextColor3 = Color3.fromRGB(255, 100, 50)
	title.Font = Enum.Font.GothamBold
	title.TextSize = 22
	title.Parent = frame

	local desc = Instance.new("TextLabel")
	desc.Name = "Desc"
	desc.Size = UDim2.new(1, -10, 0, 50)
	desc.Position = UDim2.new(0, 5, 0, 55)
	desc.BackgroundTransparency = 1
	desc.Text = "5 chutes d'affilée! Offre limitée."
	desc.TextColor3 = Color3.new(1, 1, 1)
	desc.Font = Enum.Font.Gotham
	desc.TextSize = 14
	desc.TextWrapped = true
	desc.Parent = frame

	local buyBtn = Instance.new("TextButton")
	buyBtn.Name = "BuyButton"
	buyBtn.Size = UDim2.new(0.9, 0, 0, 44)
	buyBtn.Position = UDim2.new(0.05, 0, 0, 120)
	buyBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
	buyBtn.Text = "ACHETER SKIP -20%"
	buyBtn.TextColor3 = Color3.new(1, 1, 1)
	buyBtn.Font = Enum.Font.GothamBold
	buyBtn.TextSize = 16
	buyBtn.Parent = frame

	local closeBtn = Instance.new("TextButton")
	closeBtn.Size = UDim2.new(0.9, 0, 0, 30)
	closeBtn.Position = UDim2.new(0.05, 0, 0, 165)
	closeBtn.BackgroundTransparency = 1
	closeBtn.Text = "Non merci (prix augmentera)"
	closeBtn.TextColor3 = Color3.fromRGB(180, 180, 190)
	closeBtn.Font = Enum.Font.Gotham
	closeBtn.TextSize = 12
	closeBtn.Parent = frame

	buyBtn.MouseButton1Click:Connect(function()
		local product = ProductCatalog.DevProducts.HelicopterSkip
		if product.Id <= 0 then
			Remotes.PurchasePrompt:FireServer("HelicopterSkip")
		else
			MarketplaceService:PromptProductPurchase(player, product.Id)
		end
		frame.Visible = false
	end)

	closeBtn.MouseButton1Click:Connect(function()
		frame.Visible = false
	end)

	UIController.Frames.RagePack = frame
end

function SocialStressController:ShowRagePack(payload: any)
	local frame = UIController.Frames.RagePack :: Frame?
	if not frame then
		return
	end

	local desc = frame:FindFirstChild("Desc") :: TextLabel?
	if desc then
		desc.Text = string.format(
			"%d chutes d'affilée! Pack Rage -%d%% pendant %ds",
			payload.Streak or 5,
			payload.DiscountPercent or Constants.RAGE_PACK_DISCOUNT,
			payload.ExpiresIn or Constants.RAGE_PACK_DURATION
		)
	end

	frame.Visible = true
	task.delay(payload.ExpiresIn or Constants.RAGE_PACK_DURATION, function()
		frame.Visible = false
	end)
end

function SocialStressController:ApplyLocalFog(position: Vector3, duration: number)
	local playerChar = player.Character
	local root = playerChar and playerChar:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root or (root.Position - position).Magnitude > 40 then
		return
	end

	local lighting = game:GetService("Lighting")
	local fog = lighting:FindFirstChild("_FogTemp") or Instance.new("ColorCorrectionEffect")
	fog.Name = "_FogTemp"
	fog.Brightness = -0.3
	fog.Parent = lighting

	task.delay(duration, function()
		fog:Destroy()
	end)
end

return SocialStressController
