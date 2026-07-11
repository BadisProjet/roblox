--!strict
--[[
	Pop-up d'achat skip au moment exact de la chute — revenue driver #1
]]

local MarketplaceService = game:GetService("MarketplaceService")

local Constants = require(game.ReplicatedStorage.Shared.Constants)
local ProductCatalog = require(game.ReplicatedStorage.Shared.ProductCatalog)
local Remotes = require(game.ReplicatedStorage.Shared.Remotes)
local Util = require(game.ReplicatedStorage.Shared.Util)

local UIController = require(script.Parent.UIController)
local SoundManager = require(script.Parent.Parent.Modules.SoundManager)

local SkipPopupController = {}
SkipPopupController._active = false
SkipPopupController._timerThread = nil :: thread?

function SkipPopupController:Init()
	Remotes.FallTriggered.OnClientEvent:Connect(function(payload)
		self:Show(payload)
	end)

	local popup = UIController:GetSkipPopup()
	if not popup then
		return
	end

	local skipBtn = popup:FindFirstChild("SkipButton") :: TextButton?
	local declineBtn = popup:FindFirstChild("DeclineButton") :: TextButton?
	local revengeBtn = popup:FindFirstChild("RevengeButton") :: TextButton?

	if skipBtn then
		skipBtn.MouseButton1Click:Connect(function()
			self:OnSkipPurchase()
		end)
	end

	if declineBtn then
		declineBtn.MouseButton1Click:Connect(function()
			self:OnDecline()
		end)
	end

	if revengeBtn then
		revengeBtn.MouseButton1Click:Connect(function()
			self:OnRevengePurchase()
		end)
	end

	MarketplaceService.PromptProductPurchaseFinished:Connect(function(_player, _productId, wasPurchased)
		if wasPurchased then
			self:Hide()
		end
	end)
end

function SkipPopupController:Show(payload: any)
	if self._active then
		self:Hide()
	end

	self._active = true
	SoundManager:Play("SkipPopup")
	SoundManager:Play("Heartbeat")

	local popup = UIController:GetSkipPopup()
	if not popup then
		return
	end

	local title = popup:FindFirstChild("Title") :: TextLabel?
	local subtitle = popup:FindFirstChild("Subtitle") :: TextLabel?
	local timer = popup:FindFirstChild("Timer") :: TextLabel?
	local skipBtn = popup:FindFirstChild("SkipButton") :: TextButton?
	local revengeBtn = popup:FindFirstChild("RevengeButton") :: TextButton?

	if title then
		title.Text = "TU ES TOMBÉ!"
	end

	if subtitle then
		local mins = math.floor((payload.TimeInvested or 0) / 60)
		subtitle.Text = string.format(
			"%d min investies sur \"%s\"\nChute #%d — Skip cette étape?",
			mins,
			payload.StageName or payload.StageId,
			payload.TotalFalls or 0
		)
	end

	if skipBtn then
		skipBtn.Text = string.format("🚁 SKIP — %d R$", payload.DisplayPrice or Constants.SKIP_BASE_PRICE_DISPLAY)
	end

	if revengeBtn then
		local hasAttacker = payload.AttackerUserId ~= nil
		revengeBtn.Visible = hasAttacker
		if hasAttacker then
			revengeBtn.Text = string.format("⚡ Vengeance vs %s — %d R$", payload.AttackerName or "???", ProductCatalog.DevProducts.RevengeToken.PriceRobux)
		end
	end

	UIController:ShowFrame("SkipPopup", true)
	self:StartTimer(timer)
end

function SkipPopupController:StartTimer(timerLabel: TextLabel?)
	if self._timerThread then
		task.cancel(self._timerThread)
	end

	local remaining = Constants.SKIP_OFFER_DURATION
	self._timerThread = task.spawn(function()
		while remaining > 0 and self._active do
			if timerLabel then
				timerLabel.Text = string.format("Offre expire dans %ds", remaining)
			end
			task.wait(1)
			remaining -= 1
		end
		if self._active then
			self:OnDecline()
		end
	end)
end

function SkipPopupController:Hide()
	self._active = false
	SoundManager:Stop("Heartbeat")
	if self._timerThread then
		task.cancel(self._timerThread)
		self._timerThread = nil
	end
	UIController:ShowFrame("SkipPopup", false)
end

function SkipPopupController:OnSkipPurchase()
	local product = ProductCatalog.DevProducts.HelicopterSkip
	if product.Id <= 0 then
		Remotes.PurchasePrompt:FireServer("HelicopterSkip")
		self:Hide()
		return
	end
	MarketplaceService:PromptProductPurchase(game.Players.LocalPlayer, product.Id)
	self:Hide()
end

function SkipPopupController:OnRevengePurchase()
	local product = ProductCatalog.DevProducts.RevengeToken
	if product.Id <= 0 then
		Remotes.PurchasePrompt:FireServer("RevengeToken")
		return
	end
	MarketplaceService:PromptProductPurchase(game.Players.LocalPlayer, product.Id)
end

function SkipPopupController:OnDecline()
	Remotes.SkipOfferResponse:FireServer(false)
	self:Hide()
end

return SkipPopupController
