--!strict
--[[
	Boutique Dev Products + Gamepasses
]]

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")

local ProductCatalog = require(game.ReplicatedStorage.Shared.ProductCatalog)
local Remotes = require(game.ReplicatedStorage.Shared.Remotes)

local UIController = require(script.Parent.UIController)
local SoundManager = require(script.Parent.Parent.Modules.SoundManager)

local player = Players.LocalPlayer

local ShopController = {}
ShopController._productButtons = {} :: { TextButton }

function ShopController:Init()
	local shop = UIController:GetShop()
	if not shop then
		return
	end

	local closeBtn = shop:FindFirstChild("CloseButton") :: TextButton?
	if closeBtn then
		closeBtn.MouseButton1Click:Connect(function()
			self:Toggle(false)
		end)
	end

	local hudShopBtn = UIController.HUD.ShopButton :: TextButton?
	if hudShopBtn then
		hudShopBtn.MouseButton1Click:Connect(function()
			self:Toggle(true)
		end)
	end

	self:PopulateProducts()
end

function ShopController:PopulateProducts()
	local shop = UIController:GetShop()
	if not shop then
		return
	end

	local scroll = shop:FindFirstChild("ProductList") :: ScrollingFrame?
	if not scroll then
		return
	end

	local layoutOrder = 0

	local devHeader = self:CreateSectionHeader(scroll, "— DEV PRODUCTS —", layoutOrder)
	layoutOrder += 1

	for key, product in ProductCatalog.DevProducts do
		local btn = self:CreateProductButton(scroll, product.Name, product.Description, product.PriceRobux, layoutOrder, function()
			self:PurchaseProduct(key, product.Id)
		end)
		layoutOrder += 1
		table.insert(self._productButtons, btn)
	end

	self:CreateSectionHeader(scroll, "— GAMEPASSES —", layoutOrder)
	layoutOrder += 1

	for key, pass in ProductCatalog.Gamepasses do
		local btn = self:CreateProductButton(scroll, pass.Name, pass.Description, pass.PriceRobux, layoutOrder, function()
			self:PurchaseGamepass(key, pass.Id)
		end)
		layoutOrder += 1
		table.insert(self._productButtons, btn)
	end

	if scroll:FindFirstChildOfClass("UIListLayout") then
		local layout = scroll:FindFirstChildOfClass("UIListLayout") :: UIListLayout
		layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
			scroll.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 20)
		end)
		scroll.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 20)
	end
end

function ShopController:CreateSectionHeader(parent: Instance, text: string, order: number): TextLabel
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -10, 0, 30)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = Color3.fromRGB(150, 150, 160)
	label.Font = Enum.Font.GothamBold
	label.TextSize = 14
	label.LayoutOrder = order
	label.Parent = parent
	return label
end

function ShopController:CreateProductButton(
	parent: Instance,
	name: string,
	description: string,
	price: number,
	order: number,
	callback: () -> ()
): TextButton
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -10, 0, 70)
	btn.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
	btn.Text = ""
	btn.LayoutOrder = order
	btn.Parent = parent

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = btn

	local nameLabel = Instance.new("TextLabel")
	nameLabel.Size = UDim2.new(0.65, 0, 0, 24)
	nameLabel.Position = UDim2.new(0, 10, 0, 8)
	nameLabel.BackgroundTransparency = 1
	nameLabel.Text = name
	nameLabel.TextColor3 = Color3.new(1, 1, 1)
	nameLabel.Font = Enum.Font.GothamBold
	nameLabel.TextSize = 16
	nameLabel.TextXAlignment = Enum.TextXAlignment.Left
	nameLabel.Parent = btn

	local descLabel = Instance.new("TextLabel")
	descLabel.Size = UDim2.new(0.65, 0, 0, 30)
	descLabel.Position = UDim2.new(0, 10, 0, 32)
	descLabel.BackgroundTransparency = 1
	descLabel.Text = description
	descLabel.TextColor3 = Color3.fromRGB(160, 160, 170)
	descLabel.Font = Enum.Font.Gotham
	descLabel.TextSize = 12
	descLabel.TextXAlignment = Enum.TextXAlignment.Left
	descLabel.TextWrapped = true
	descLabel.Parent = btn

	local priceLabel = Instance.new("TextLabel")
	priceLabel.Size = UDim2.new(0.3, 0, 1, 0)
	priceLabel.Position = UDim2.new(0.68, 0, 0, 0)
	priceLabel.BackgroundTransparency = 1
	priceLabel.Text = string.format("%d R$", price)
	priceLabel.TextColor3 = Color3.fromRGB(80, 200, 120)
	priceLabel.Font = Enum.Font.GothamBold
	priceLabel.TextSize = 18
	priceLabel.Parent = btn

	btn.MouseButton1Click:Connect(callback)
	return btn
end

function ShopController:PurchaseProduct(key: string, productId: number)
	if productId <= 0 then
		Remotes.PurchasePrompt:FireServer(key)
		warn("[Shop] Product ID not configured:", key)
		return
	end
	SoundManager:Play("Purchase")
	MarketplaceService:PromptProductPurchase(player, productId)
end

function ShopController:PurchaseGamepass(key: string, passId: number)
	if passId <= 0 then
		warn("[Shop] Gamepass ID not configured:", key)
		return
	end
	SoundManager:Play("Purchase")
	MarketplaceService:PromptGamePassPurchase(player, passId)
end

function ShopController:Toggle(visible: boolean?)
	local shop = UIController:GetShop()
	if not shop then
		return
	end
	if visible == nil then
		visible = not shop.Visible
	end
	shop.Visible = visible
end

return ShopController
