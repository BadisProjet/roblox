--!strict
--[[
	HUD étape, coins, file d'attente, récompense toboggan
]]

local TweenService = game:GetService("TweenService")

local Remotes = require(game.ReplicatedStorage.Shared.Remotes)
local Util = require(game.ReplicatedStorage.Shared.Util)

local UIController = require(script.Parent.UIController)
local SoundManager = require(script.Parent.Parent.Modules.SoundManager)

local StageUIController = {}

function StageUIController:Init()
	Remotes.StageUpdate.OnClientEvent:Connect(function(data)
		self:UpdateHUD(data)
	end)

	Remotes.QueueUpdate.OnClientEvent:Connect(function(data)
		self:UpdateQueue(data)
	end)

	Remotes.SlideReward.OnClientEvent:Connect(function(amount)
		self:ShowSlideReward(amount)
	end)

	Remotes.PlayerDataUpdate.OnClientEvent:Connect(function(data)
		if data then
			self:UpdateHUD({
				StageId = data.CurrentStage,
				StageName = data.CurrentStage,
				Coins = data.Coins,
				TotalFalls = data.TotalFalls,
			})
		end
	end)
end

function StageUIController:UpdateHUD(data: any)
	local stageLabel = UIController.HUD.StageLabel :: TextLabel?
	local coinsLabel = UIController.HUD.CoinsLabel :: TextLabel?
	local fallsLabel = UIController.HUD.FallsLabel :: TextLabel?

	if stageLabel then
		stageLabel.Text = "Étape: " .. (data.StageName or data.StageId or "?")
	end

	if coinsLabel then
		coinsLabel.Text = "🪙 " .. tostring(data.Coins or 0)
	end

	if fallsLabel then
		fallsLabel.Text = "Chutes: " .. tostring(data.TotalFalls or 0)
	end

	if data.StageId == "Queue" then
		UIController:ShowFrame("QueueOverlay", true)
	else
		UIController:ShowFrame("QueueOverlay", false)
	end
end

function StageUIController:UpdateQueue(data: any)
	local overlay = UIController.Frames.QueueOverlay
	if not overlay then
		return
	end

	if data.Released then
		overlay.Visible = false
		return
	end

	overlay.Visible = true
	local label = overlay:FindFirstChild("QueueLabel") :: TextLabel?
	if label then
		local prefix = if data.IsVIP then "[VIP] " else ""
		label.Text = string.format("%sFile d'attente: %s", prefix, Util.FormatTime(data.TimeRemaining or 0))
	end
end

function StageUIController:ShowSlideReward(amount: number)
	SoundManager:Play("Slide")

	local label = UIController.HUD.SlideRewardLabel :: TextLabel?
	if not label then
		return
	end

	label.Text = string.format("+%d 🪙", amount)
	label.Visible = true
	label.TextTransparency = 0
	label.Position = UDim2.new(0.5, -200, 0.4, 0)

	TweenService:Create(label, TweenInfo.new(1.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Position = UDim2.new(0.5, -200, 0.3, 0),
		TextTransparency = 1,
	}):Play()

	task.delay(1.5, function()
		label.Visible = false
	end)
end

return StageUIController
