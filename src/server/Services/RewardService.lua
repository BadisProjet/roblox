--!strict
--[[
	Récompenses toboggan et checkpoints
]]

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")

local Constants = require(game.ReplicatedStorage.Shared.Constants)
local Remotes = require(game.ReplicatedStorage.Shared.Remotes)

local DataService = require(script.Parent.DataService)
local StageService = require(script.Parent.StageService)
local SocialStressService = require(script.Parent.SocialStressService)

local RewardService = {}
RewardService._slideDebounces = {} :: { [Player]: boolean }

function RewardService:Init()
	for _, trigger in CollectionService:GetTagged(Constants.TAG_SLIDE_TRIGGER) do
		self:ConnectSlideTrigger(trigger)
	end

	CollectionService:GetInstanceAddedSignal(Constants.TAG_SLIDE_TRIGGER):Connect(function(trigger)
		self:ConnectSlideTrigger(trigger)
	end)

	for _, checkpoint in CollectionService:GetTagged(Constants.TAG_CHECKPOINT) do
		self:ConnectCheckpoint(checkpoint)
	end

	CollectionService:GetInstanceAddedSignal(Constants.TAG_CHECKPOINT):Connect(function(checkpoint)
		self:ConnectCheckpoint(checkpoint)
	end)
end

function RewardService:ConnectCheckpoint(checkpoint: Instance)
	if not checkpoint:IsA("BasePart") then
		return
	end

	checkpoint.Touched:Connect(function(hit)
		local character = hit.Parent
		if not character then
			return
		end
		local player = Players:GetPlayerFromCharacter(character)
		if not player then
			return
		end

		local checkpointId = checkpoint:GetAttribute("CheckpointId")
		if type(checkpointId) ~= "string" then
			return
		end

		local data = DataService:GetData(player)
		if not data then
			return
		end

		if data.LastCheckpoint ~= checkpointId then
			StageService:SetCheckpoint(player, checkpointId)
			SocialStressService:OnPlayerProgress(player)
		end
	end)
end

function RewardService:ConnectSlideTrigger(trigger: Instance)
	if not trigger:IsA("BasePart") then
		return
	end

	trigger.Touched:Connect(function(hit)
		local character = hit.Parent
		if not character then
			return
		end
		local player = Players:GetPlayerFromCharacter(character)
		if not player then
			return
		end

		self:AwardSlideReward(player)
	end)
end

function RewardService:AwardSlideReward(player: Player)
	if self._slideDebounces[player] then
		return
	end
	self._slideDebounces[player] = true

	local baseReward = Constants.SLIDE_COIN_REWARD
	if player:GetAttribute("HasDoubleSlideReward") then
		baseReward = Constants.SLIDE_COIN_REWARD_VIP
	end

	local slidesCompleted = 0
	DataService:UpdateData(player, function(data)
		data.Coins += baseReward
		data.Stats.SlidesCompleted += 1
		slidesCompleted = data.Stats.SlidesCompleted
		data.LastCheckpoint = "Ascension_Start"
		data.CurrentStage = "Ascension"
		data.LastCheckpointTime = os.time()
		data.ConsecutiveFalls = 0
	end)

	SocialStressService:OnSlideComplete(player, slidesCompleted)

	Remotes.SlideReward:FireClient(player, baseReward)
	StageService:SyncStageToClient(player)

	task.delay(5, function()
		self._slideDebounces[player] = nil
		if player.Parent then
			StageService:SpawnAtCheckpoint(player)
		end
	end)
end

return RewardService
