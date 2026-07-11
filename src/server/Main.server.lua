--!strict
--[[
	Splash & Dash — Bootstrap serveur
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Constants = require(ReplicatedStorage.Shared.Constants)

local MapBuilder = require(script.Parent.Modules.MapBuilder)
local DataService = require(script.Parent.Services.DataService)
local RagdollService = require(script.Parent.Services.RagdollService)
local StageService = require(script.Parent.Services.StageService)
local FallService = require(script.Parent.Services.FallService)
local AntiExploitService = require(script.Parent.Services.AntiExploitService)
local TrollService = require(script.Parent.Services.TrollService)
local VIPQueueService = require(script.Parent.Services.VIPQueueService)
local EventService = require(script.Parent.Services.EventService)
local RewardService = require(script.Parent.Services.RewardService)
local MonetizationService = require(script.Parent.Services.MonetizationService)
local SocialStressService = require(script.Parent.Services.SocialStressService)

print("[Splash & Dash] Démarrage serveur...")

Remotes.Create()

MapBuilder:Build()
print("[Splash & Dash] Map générée")

DataService:Init()
RagdollService:Init()
AntiExploitService:Init()
StageService:Init()
FallService:Init()
TrollService:Init()
VIPQueueService:Init()
EventService:Init()
EventService:StartMovingPlatforms()
RewardService:Init()
MonetizationService:Init()
SocialStressService:Init()
EventService:StartWobblePlatforms()
SocialStressService:BroadcastSocialState()

Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function()
		task.wait(0.3)
		StageService:ApplyGamepassBonuses(player)
		MonetizationService:RefreshGamepasses(player)
		SocialStressService:ApplySpotlight(player)
	end)
end)

task.spawn(function()
	while true do
		task.wait(1)
		for _, player in Players:GetPlayers() do
			local data = DataService:GetData(player)
			if data then
				data.TotalTimeSeconds += 1
			end
		end
	end
end)

Remotes.GetLeaderboard.OnServerInvoke = function(_player)
	local leaderboard = {}
	for _, player in Players:GetPlayers() do
		local data = DataService:GetData(player)
		if data then
			table.insert(leaderboard, {
				Name = player.DisplayName,
				Falls = data.TotalFalls,
				Coins = data.Coins,
				Slides = data.Stats.SlidesCompleted,
			})
		end
	end
	table.sort(leaderboard, function(a, b)
		return a.Slides > b.Slides
	end)
	return leaderboard
end

print("[Splash & Dash] Serveur prêt — " .. #Constants.STAGES .. " étapes actives")
