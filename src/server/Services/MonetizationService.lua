--!strict
--[[
	Monétisation — ProcessReceipt central + handlers par clé produit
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
local SocialStressService = require(script.Parent.SocialStressService)

local MonetizationService = {}
MonetizationService._handlers = {} :: { [number]: (Player, any) -> boolean }

function MonetizationService:GetHandlersByKey(): { [string]: (Player) -> boolean }
	return {
		HelicopterSkip = function(player)
			local ok = StageService:SkipToNextCheckpoint(player)
			if ok then
				SocialStressService:OnPlayerSkipped(player)
			end
			return ok
		end,
		OilBucket = function(player)
			TrollService:PlaceOil(player)
			return true
		end,
		Taser = function(player)
			local targetUserId = player:GetAttribute("TaserTargetUserId")
			if type(targetUserId) ~= "number" then
				return false
			end
			local target = Players:GetPlayerByUserId(targetUserId)
			if not target then
				return false
			end
			return TrollService:TaserPlayer(player, target)
		end,
		MeteorShower = function(player)
			EventService:StartMeteorShower(player)
			return true
		end,
		FogOfWar = function(player)
			TrollService:ApplyFogOfWar(player)
			return true
		end,
		TeleportToFriend = function(player)
			return TrollService:TeleportToTarget(player)
		end,
		EgoShield = function(player)
			TrollService:ApplyEgoShield(player)
			return true
		end,
		LuckBoost = function(player)
			EventService:ApplyLuckBoost(player)
			return true
		end,
		SecondChance = function(player)
			return StageService:SecondChanceRespawn(player)
		end,
		RevengeToken = function(player)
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
		end,
		ChaosMode = function(player)
			EventService:StartChaosMode(player)
			return true
		end,
	}
end

function MonetizationService:Init()
	self:RegisterHandlers()

	MarketplaceService.ProcessReceipt = function(receiptInfo)
		return self:ProcessReceipt(receiptInfo)
	end

	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, _gamePassId, wasPurchased)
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
	local byKey = self:GetHandlersByKey()
	for key, product in ProductCatalog.DevProducts do
		local handler = byKey[key]
		if handler and product.Id > 0 then
			self._handlers[product.Id] = handler
		end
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
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	local productKey = ProductCatalog.ProductIdToKey[receiptInfo.ProductId]
	local handler = self._handlers[receiptInfo.ProductId]

	if not handler and productKey then
		handler = self:GetHandlersByKey()[productKey]
	end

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

	return Enum.ProductPurchaseDecision.NotProcessedYet
end

function MonetizationService:RefreshGamepasses(player: Player)
	for key, pass in ProductCatalog.Gamepasses do
		if pass.Id <= 0 then
			if RunService:IsStudio() and key == "VIPSkipQueue" then
				-- Décommenter pour tester VIP en Studio:
				-- player:SetAttribute("HasVIPSkipQueue", true)
			end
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
	SocialStressService:ApplySpotlight(player)
end

function MonetizationService:PromptProduct(player: Player, productKey: string)
	local product = (ProductCatalog.DevProducts :: any)[productKey]
	if not product then
		return
	end

	if product.Id <= 0 then
		if RunService:IsStudio() then
			self:GrantProduct(player, productKey)
		else
			warn("[Monetization] Configure ProductCatalog IDs before publishing")
		end
		return
	end

	MarketplaceService:PromptProductPurchase(player, product.Id)
end

function MonetizationService:GrantProduct(player: Player, productKey: string): boolean
	local handler = self:GetHandlersByKey()[productKey]
	if not handler then
		return false
	end

	local ok, result = pcall(handler, player)
	if ok and result then
		Remotes.PlayerDataUpdate:FireClient(player, DataService:GetData(player))
		return true
	end
	return false
end

function MonetizationService:PromptGamepass(player: Player, passKey: string)
	local pass = (ProductCatalog.Gamepasses :: any)[passKey]
	if not pass or pass.Id <= 0 then
		if RunService:IsStudio() then
			player:SetAttribute("Has" .. passKey, true)
			self:RefreshGamepasses(player)
		end
		return
	end
	MarketplaceService:PromptGamePassPurchase(player, pass.Id)
end

return MonetizationService
