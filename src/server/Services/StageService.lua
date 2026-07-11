--!strict
--[[
	Gestion des étapes, checkpoints et téléportation
]]

local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")

local Constants = require(game.ReplicatedStorage.Shared.Constants)
local StageConfig = require(game.ReplicatedStorage.Shared.StageConfig)
local Remotes = require(game.ReplicatedStorage.Shared.Remotes)

local DataService = require(script.Parent.DataService)

local StageService = {}
StageService._checkpointParts = {} :: { [string]: BasePart }

function StageService:Init()
	self:IndexCheckpoints()

	CollectionService:GetInstanceAddedSignal(Constants.TAG_CHECKPOINT):Connect(function(inst)
		self:RegisterCheckpoint(inst)
	end)

	for _, inst in CollectionService:GetTagged(Constants.TAG_CHECKPOINT) do
		self:RegisterCheckpoint(inst)
	end

	Players.PlayerAdded:Connect(function(player)
		player.CharacterAdded:Connect(function()
			task.wait(0.5)
			self:SpawnAtCheckpoint(player)
		end)
	end)
end

function StageService:RegisterCheckpoint(inst: Instance)
	if not inst:IsA("BasePart") then
		return
	end
	local id = inst:GetAttribute("CheckpointId")
	if type(id) == "string" then
		self._checkpointParts[id] = inst
	end
end

function StageService:IndexCheckpoints()
	for id, part in self._checkpointParts do
		-- keep
	end
end

function StageService:GetCheckpointPart(checkpointId: string): BasePart?
	return self._checkpointParts[checkpointId]
end

function StageService:SpawnAtCheckpoint(player: Player)
	local data = DataService:WaitForData(player)
	local checkpointId = data.LastCheckpoint
	local part = self:GetCheckpointPart(checkpointId)

	if not part then
		local cp = StageConfig.GetCheckpointById(checkpointId)
		if cp then
			self:TeleportToPosition(player, cp.Position + Vector3.new(0, 4, 0))
		end
		return
	end

	self:TeleportToPart(player, part)
	self:SyncStageToClient(player)
end

function StageService:TeleportToPart(player: Player, part: BasePart)
	local character = player.Character
	if not character then
		return
	end
	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if root then
		root.CFrame = part.CFrame + Vector3.new(0, 4, 0)
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
	end
end

function StageService:TeleportToPosition(player: Player, position: Vector3)
	local character = player.Character
	if not character then
		return
	end
	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if root then
		root.CFrame = CFrame.new(position)
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
	end
end

function StageService:SetCheckpoint(player: Player, checkpointId: string)
	local cp = StageConfig.GetCheckpointById(checkpointId)
	if not cp then
		return
	end

	DataService:UpdateData(player, function(data)
		data.LastCheckpoint = checkpointId
		data.CurrentStage = cp.StageId
		data.LastCheckpointTime = os.time()
	end)

	self:SyncStageToClient(player)
end

function StageService:SkipToNextCheckpoint(player: Player): boolean
	local data = DataService:GetData(player)
	if not data then
		return false
	end

	local nextCp = StageConfig.GetNextCheckpoint(data.LastCheckpoint)
	if not nextCp then
		return false
	end

	player:SetAttribute("SkipPurchased", true)
	self:SetCheckpoint(player, nextCp.Id)
	self:SpawnAtCheckpoint(player)
	return true
end

function StageService:SecondChanceRespawn(player: Player): boolean
	local data = DataService:GetData(player)
	if not data then
		return false
	end

	player:SetAttribute("SkipPurchased", true)
	self:SpawnAtCheckpoint(player)
	return true
end

function StageService:SyncStageToClient(player: Player)
	local data = DataService:GetData(player)
	if not data then
		return
	end

	local stage = StageConfig.GetStageById(data.CurrentStage)
	local timeSinceCheckpoint = os.time() - (data.LastCheckpointTime or os.time())

	Remotes.StageUpdate:FireClient(player, {
		StageId = data.CurrentStage,
		StageName = stage and stage.DisplayName or data.CurrentStage,
		CheckpointId = data.LastCheckpoint,
		Coins = data.Coins,
		TotalFalls = data.TotalFalls,
		TimeSinceCheckpoint = timeSinceCheckpoint,
		TotalTimeSeconds = data.TotalTimeSeconds,
	})
end

function StageService:ApplyGamepassBonuses(player: Player)
	local character = player.Character
	if not character then
		return
	end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end

	if player:GetAttribute("HasAntiGravityBoots") then
		humanoid.JumpPower = Constants.BASE_JUMP_POWER * Constants.ANTI_GRAVITY_JUMP_MULTIPLIER
		humanoid.JumpHeight = humanoid.JumpHeight * Constants.ANTI_GRAVITY_JUMP_MULTIPLIER
	else
		humanoid.JumpPower = Constants.BASE_JUMP_POWER
	end
end

return StageService
