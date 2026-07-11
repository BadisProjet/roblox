--!strict
--[[
	Monétisation — ProcessReceipt central + Gamepasses
]]

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local ProductCatalog = require(game.ReplicatedStorage.Shared.ProductCatalog)
local Remotes = require(game.ReplicatedStorage.Shared.Remotes)

local DataService = require(script.Parent.DataService)
local StageService = require(script.Parent.StageService)
local TrollService = require(script.Parent.TrollService)
local EventService = require(script.Parent.EventService)
local FallService = require(script.Parent.FallService)
local AntiExploitService = require(script.Parent.AntiExploitService)

local MonetizationService = {}
MonetizationService._handlers = {} :: { [number]: (Player, any) -> boolean }

function MonetizationService:Init()
	self:RegisterHandlers()

	MarketplaceService.ProcessReceipt = function(receiptInfo)
		return self:ProcessReceipt(receiptInfo)
	end

	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, gamePassId, wasPurchased)
		if wasPurchased then
			self:RefreshGamepasses(player)
		end
	end)

	Players.PlayerAdded:Connect(function(player)
		task.spawn(function()
			self:RefreshGamepasses(player)
		end)
	end)

	for _, player in Players:GetPlayers() do
		task.spawn(function()
			self:RefreshGamepasses(player)
		end)
	end

	Remotes.PurchasePrompt.OnServerEvent:Connect(function(player, productKey: string)
		self:PromptProduct(player, productKey)
	end)
end

function MonetizationService:RegisterHandlers()
	local products = ProductCatalog.DevProducts

	self._handlers[products.HelicopterSkip.Id] = function(player)
		return StageService:SkipToNextCheckpoint(player)
	end

	self._handlers[products.OilBucket.Id] = function(player)
		TrollService:PlaceOil(player)
		return true
	end

	self._handlers[products.Taser.Id] = function(player)
		local targetUserId = player:GetAttribute("TaserTargetUserId")
		if type(targetUserId) ~= "number" then
			return false
		end
		local target = Players:GetPlayerByUserId(targetUserId)
		if not target then
			return false
		end
		return TrollService:TaserPlayer(player, target)
	end

	self._handlers[products.MeteorShower.Id] = function(player)
		EventService:StartMeteorShower(player)
		return true
	end

	self._handlers[products.SecondChance.Id] = function(player)
		return StageService:SecondChanceRespawn(player)
	end

	self._handlers[products.RevengeToken.Id] = function(player)
		local attacker = FallService:GetLastAttacker(player)
		if not attacker then
			local uid = player:GetAttribute("LastAttackerUserId")
			if type(uid) == "number" then
				attacker = Players:GetPlayerByUserId(uid)
			end
		end
		if not attacker then
			return false
		end
		TrollService:TaserPlayer(player, attacker)
		task.defer(function()
			TrollService:PushPlayer(player, attacker, true)
		end)
		DataService:UpdateData(player, function(data)
			data.Stats.RevengePurchases += 1
		end)
		return true
	end

	self._handlers[products.ChaosMode.Id] = function(player)
		EventService:StartChaosMode(player)
		return true
	end
end

function MonetizationService:ProcessReceipt(receiptInfo): Enum.ProductPurchaseDecision
	local player = Players:GetPlayerByUserId(receiptInfo.PlayerId)
	if not player then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	if DataService:IsReceiptProcessed(receiptInfo.PurchaseId) then
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end

	if not AntiExploitService:CanPurchase(player) then
		warn("[Monetization] Rate limit:", player.Name)
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	local handler = self._handlers[receiptInfo.ProductId]
	if not handler then
		warn("[Monetization] Unknown product ID:", receiptInfo.ProductId)
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	local ok, result = pcall(handler, player, receiptInfo)
	if ok and result then
		DataService:MarkReceiptProcessed(receiptInfo.PurchaseId)
		AntiExploitService:RecordPurchase(player)
		DataService:UpdateData(player, function(data)
			data.Stats.ProductsPurchased += 1
		end)
		Remotes.PlayerDataUpdate:FireClient(player, DataService:GetData(player))
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end

	warn("[Monetization] Handler failed:", player.Name, receiptInfo.ProductId, result)
	return Enum.ProductPurchaseDecision.NotProcessedYet
end

function MonetizationService:RefreshGamepasses(player: Player)
	for key, pass in ProductCatalog.Gamepasses do
		if pass.Id <= 0 then
			continue
		end

		local ok, owns = pcall(function()
			return MarketplaceService:UserOwnsGamePassAsync(player.UserId, pass.Id)
		end)

		if ok and owns then
			player:SetAttribute("Has" .. key, true)
		end
	end

	StageService:ApplyGamepassBonuses(player)
end

function MonetizationService:PromptProduct(player: Player, productKey: string)
	local product = (ProductCatalog.DevProducts :: any)[productKey]
	if not product then
		warn("[Monetization] Unknown product:", productKey)
		return
	end

	if product.Id <= 0 then
		if RunService:IsStudio() then
			warn("[Monetization] Studio mode — grant gratuit:", productKey)
			self:GrantProduct(player, productKey)
		else
			warn("[Monetization] Product not configured:", productKey, "— Configure IDs in ProductCatalog.lua")
		end
		return
	end

	MarketplaceService:PromptProductPurchase(player, product.Id)
end

function MonetizationService:GrantProduct(player: Player, productKey: string)
	local product = (ProductCatalog.DevProducts :: any)[productKey]
	if not product then
		return
	end

	local handler = self._handlers[product.Id]
	if product.Id <= 0 then
		if productKey == "HelicopterSkip" then
			StageService:SkipToNextCheckpoint(player)
		elseif productKey == "OilBucket" then
			TrollService:PlaceOil(player)
		elseif productKey == "Taser" then
			local targetUserId = player:GetAttribute("TaserTargetUserId")
			if type(targetUserId) == "number" then
				local target = Players:GetPlayerByUserId(targetUserId)
				if target then
					TrollService:TaserPlayer(player, target)
				end
			end
		elseif productKey == "MeteorShower" then
			EventService:StartMeteorShower(player)
		elseif productKey == "SecondChance" then
			StageService:SecondChanceRespawn(player)
		elseif productKey == "RevengeToken" then
			local attacker = FallService:GetLastAttacker(player)
			if attacker then
				TrollService:TaserPlayer(player, attacker)
				TrollService:PushPlayer(player, attacker, true)
			end
		elseif productKey == "ChaosMode" then
			EventService:StartChaosMode(player)
		end
		Remotes.PlayerDataUpdate:FireClient(player, DataService:GetData(player))
		return
	end

	if handler then
		handler(player)
	end
end

function MonetizationService:PromptGamepass(player: Player, passKey: string)
	local pass = (ProductCatalog.Gamepasses :: any)[passKey]
	if not pass or pass.Id <= 0 then
		warn("[Monetization] Gamepass not configured:", passKey)
		return
	end

	MarketplaceService:PromptGamePassPurchase(player, pass.Id)
end

function MonetizationService:GetDynamicSkipPrice(player: Player): number
	return FallService:GetDynamicSkipPrice(player)
end

return MonetizationService
