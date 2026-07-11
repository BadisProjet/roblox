--!strict
--[[
	File d'attente avec timer — VIP passe en 30s au lieu de 180s
]]

local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local PhysicsService = game:GetService("PhysicsService")

local RunService = game:GetService("RunService")

local Constants = require(game.ReplicatedStorage.Shared.Constants)
local Remotes = require(game.ReplicatedStorage.Shared.Remotes)

local DataService = require(script.Parent.DataService)
local StageService = require(script.Parent.StageService)

local VIPQueueService = {}
VIPQueueService._queueTimers = {} :: { [Player]: { start: number, duration: number, released: boolean } }
VIPQueueService._zones = {} :: { BasePart }

function VIPQueueService:Init()
	pcall(function()
		PhysicsService:RegisterCollisionGroup("QueueBlocked")
		PhysicsService:RegisterCollisionGroup("QueueGateGroup")
		PhysicsService:CollisionGroupSetCollidable("QueueBlocked", "QueueGateGroup", true)
		PhysicsService:CollisionGroupSetCollidable("QueueBlocked", "Default", true)
	end)

	for _, gate in CollectionService:GetTagged("QueueGate") do
		if gate:IsA("BasePart") then
			gate.CollisionGroup = "QueueGateGroup"
		end
	end

	for _, gate in CollectionService:GetTagged(Constants.TAG_VIP_GATE) do
		if gate:IsA("BasePart") then
			gate.Touched:Connect(function(hit)
				local player = self:GetPlayerFromHit(hit)
				if player and player:GetAttribute("HasVIPSkipQueue") then
					self:ReleasePlayer(player)
				end
			end)
		end
	end

	Players.PlayerAdded:Connect(function(player)
		player.CharacterAdded:Connect(function()
			local timer = self._queueTimers[player]
			if timer and not timer.released then
				task.wait(0.2)
				self:SetPlayerCollisionGroup(player, "QueueBlocked")
			end
		end)
	end)

	for _, zone in CollectionService:GetTagged("QueueZone") do
		if zone:IsA("BasePart") then
			table.insert(self._zones, zone)
			zone.Touched:Connect(function(hit)
				local player = self:GetPlayerFromHit(hit)
				if player then
					self:EnterQueue(player)
				end
			end)
		end
	end

	task.spawn(function()
		while true do
			self:TickQueue()
			task.wait(1)
		end
	end)
end

function VIPQueueService:GetPlayerFromHit(hit: BasePart): Player?
	local character = hit.Parent
	if not character then
		return nil
	end
	return Players:GetPlayerFromCharacter(character)
end

function VIPQueueService:GetWaitDuration(player: Player): number
	if player:GetAttribute("HasVIPSkipQueue") then
		if RunService:IsStudio() then
			return Constants.STUDIO_QUEUE_WAIT_SECONDS
		end
		return Constants.VIP_QUEUE_WAIT_SECONDS
	end
	if RunService:IsStudio() then
		return Constants.STUDIO_QUEUE_WAIT_SECONDS
	end
	return Constants.QUEUE_WAIT_SECONDS
end

function VIPQueueService:EnterQueue(player: Player)
	local data = DataService:GetData(player)
	if not data or data.CurrentStage ~= "Queue" then
		return
	end

	if self._queueTimers[player] and not self._queueTimers[player].released then
		return
	end

	local duration = self:GetWaitDuration(player)
	self._queueTimers[player] = {
		start = os.time(),
		duration = duration,
		released = player:GetAttribute("HasVIPSkipQueue") == true,
	}

	if player:GetAttribute("HasVIPSkipQueue") then
		self:ReleasePlayer(player)
		return
	end

	self:SetPlayerCollisionGroup(player, "QueueBlocked")
	self:SyncQueue(player)
end

function VIPQueueService:SetPlayerCollisionGroup(player: Player, groupName: string)
	local character = player.Character
	if not character then
		return
	end
	for _, part in character:GetDescendants() do
		if part:IsA("BasePart") then
			part.CollisionGroup = groupName
		end
	end
end

function VIPQueueService:TickQueue()
	for player, timer in self._queueTimers do
		if not player.Parent then
			self._queueTimers[player] = nil
			continue
		end

		if timer.released then
			continue
		end

		local elapsed = os.time() - timer.start
		if elapsed >= timer.duration then
			self:ReleasePlayer(player)
		else
			self:SyncQueue(player)
		end
	end
end

function VIPQueueService:ReleasePlayer(player: Player)
	local timer = self._queueTimers[player]
	if timer then
		timer.released = true
	end

	self:SetPlayerCollisionGroup(player, "Default")
	StageService:SetCheckpoint(player, "Queue_End")
	Remotes.QueueUpdate:FireClient(player, {
		Released = true,
		TimeRemaining = 0,
		IsVIP = player:GetAttribute("HasVIPSkipQueue") == true,
	})
end

function VIPQueueService:SyncQueue(player: Player)
	local timer = self._queueTimers[player]
	if not timer then
		return
	end

	local elapsed = os.time() - timer.start
	local remaining = math.max(0, timer.duration - elapsed)

	Remotes.QueueUpdate:FireClient(player, {
		Released = timer.released,
		TimeRemaining = remaining,
		TotalDuration = timer.duration,
		IsVIP = player:GetAttribute("HasVIPSkipQueue") == true,
	})
end

return VIPQueueService
