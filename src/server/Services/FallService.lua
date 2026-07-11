--!strict
--[[
	Détection des chutes, trigger skip pop-up, respawn
]]

local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")

local Constants = require(game.ReplicatedStorage.Shared.Constants)
local StageConfig = require(game.ReplicatedStorage.Shared.StageConfig)
local Remotes = require(game.ReplicatedStorage.Shared.Remotes)
local Util = require(game.ReplicatedStorage.Shared.Util)

local DataService = require(script.Parent.DataService)
local RagdollService = require(script.Parent.RagdollService)
local StageService = require(script.Parent.StageService)
local SocialStressService = require(script.Parent.SocialStressService)

local FallService = {}
FallService._fallDebounces = {} :: { [Player]: boolean }
FallService._lastAttacker = {} :: { [Player]: Player }

function FallService:Init()
	for _, zone in CollectionService:GetTagged(Constants.TAG_KILL_ZONE) do
		self:ConnectKillZone(zone)
	end

	CollectionService:GetInstanceAddedSignal(Constants.TAG_KILL_ZONE):Connect(function(zone)
		self:ConnectKillZone(zone)
	end)

	Remotes.SkipOfferResponse.OnServerEvent:Connect(function(player, accepted: boolean)
		self:OnSkipResponse(player, accepted)
	end)
end

function FallService:ConnectKillZone(zone: Instance)
	if not zone:IsA("BasePart") then
		return
	end

	zone.Touched:Connect(function(hit)
		local character = hit.Parent
		if not character then
			return
		end
		local player = Players:GetPlayerFromCharacter(character)
		if not player then
			return
		end
		self:OnPlayerFell(player, zone)
	end)
end

function FallService:CalculateSeverity(player: Player): number
	local data = DataService:GetData(player)
	if not data then
		return 0
	end

	local timeSinceCheckpoint = os.time() - (data.LastCheckpointTime or os.time())
	local timeFactor = Util.Clamp(timeSinceCheckpoint / 120, 0, 1)

	local stageOrder = Constants.STAGE_ORDER[data.CurrentStage] or 1
	local stageFactor = Util.Clamp(stageOrder / 5, 0, 1)

	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local heightFactor = 0.3
	if root then
		heightFactor = Util.Clamp(root.Position.Y / 200, 0, 1)
	end

	return timeFactor * 0.5 + stageFactor * 0.3 + heightFactor * 0.2
end

function FallService:GetDynamicSkipPrice(player: Player): number
	local data = DataService:GetData(player)
	if not data then
		return Constants.SKIP_BASE_PRICE_DISPLAY
	end

	local bonus = math.min(data.SkipRefusalCount * Constants.SKIP_PRICE_INCREMENT, Constants.SKIP_PRICE_MAX_BONUS)
	return Constants.SKIP_BASE_PRICE_DISPLAY + bonus
end

function FallService:OnPlayerFell(player: Player, _killZone: Instance)
	if self._fallDebounces[player] then
		return
	end
	if RagdollService:IsRagdolled(player) then
		return
	end

	local egoUntil = player:GetAttribute("EgoShieldUntil")
	if type(egoUntil) == "number" and os.time() < egoUntil then
		player:SetAttribute("EgoShieldUntil", nil)
		SocialStressService:Whisper(player, "Bouclier Égo consumé — chute annulée!", "Success")
		return
	end

	self._fallDebounces[player] = true

	local data = DataService:GetData(player)
	if not data then
		self._fallDebounces[player] = nil
		return
	end

	local severity = self:CalculateSeverity(player)
	local timeSinceCheckpoint = os.time() - (data.LastCheckpointTime or os.time())

	DataService:UpdateData(player, function(d)
		d.TotalFalls += 1
	end)

	SocialStressService:OnPlayerFell(player)

	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local fallHeight = root and root.Position.Y or 0

	RagdollService:EnableRagdoll(player, Vector3.new(math.random(-25, 25), math.random(5, 20), math.random(-25, 25)))

	local attacker = self._lastAttacker[player]
	local showSkipPopup = severity >= Constants.FALL_SEVERITY_THRESHOLD
		and timeSinceCheckpoint >= Constants.MIN_TIME_FOR_SKIP_POPUP

	if showSkipPopup then
		local stage = StageConfig.GetStageById(data.CurrentStage)
		Remotes.FallTriggered:FireClient(player, {
			StageId = data.CurrentStage,
			StageName = stage and stage.DisplayName or data.CurrentStage,
			Severity = severity,
			DisplayPrice = self:GetDynamicSkipPrice(player),
			TimeInvested = data.TotalTimeSeconds + (os.time() - data.SessionStartTime),
			TotalFalls = data.TotalFalls + 1,
			AttackerUserId = attacker and attacker.UserId or nil,
			AttackerName = attacker and attacker.DisplayName or nil,
			FallHeight = fallHeight,
		})
	end

	task.delay(Constants.RESPAWN_DELAY, function()
		if player.Parent and not player:GetAttribute("SkipPurchased") then
			StageService:SpawnAtCheckpoint(player)
		end
		player:SetAttribute("SkipPurchased", nil)
		RagdollService:DisableRagdoll(player)
		self._fallDebounces[player] = nil
	end)
end

function FallService:OnSkipResponse(player: Player, accepted: boolean)
	if accepted then
		return
	end

	DataService:UpdateData(player, function(data)
		data.SkipRefusalCount += 1
	end)
end

function FallService:RegisterAttacker(victim: Player, attacker: Player)
	self._lastAttacker[victim] = attacker
	victim:SetAttribute("LastAttackerUserId", attacker.UserId)
end

function FallService:GetLastAttacker(victim: Player): Player?
	return self._lastAttacker[victim]
end

function FallService:ManualFall(player: Player)
	self:OnPlayerFell(player, workspace :: any)
end

return FallService
