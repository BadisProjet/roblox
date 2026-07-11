--!strict
--[[
	Caméra chute, slow-mo, kill cam
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = require(ReplicatedStorage.Shared.Remotes)
local CameraEffects = require(script.Parent.Parent.Modules.CameraEffects)
local SoundManager = require(script.Parent.Parent.Modules.SoundManager)
local UIController = require(script.Parent.UIController)

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

local FallCameraController = {}

function FallCameraController:Init()
	CameraEffects:Init(camera)

	Remotes.RagdollStarted.OnClientEvent:Connect(function(fellPlayer: Player, _position: Vector3, magnitude: number)
		if fellPlayer == player then
			SoundManager:Play("Fall")
			CameraEffects:FallEffect(camera, magnitude)
		end
	end)

	Remotes.TrollAction.OnClientEvent:Connect(function(action: string, ...)
		if action == "Push" then
			local args = { ... }
			local victimUserId = args[1]
			local attackerUserId = args[2]
			if victimUserId == player.UserId and type(attackerUserId) == "number" then
				self:ShowKillCam(attackerUserId)
			end
		elseif action == "Taser" then
			local args = { ... }
			if args[1] == player.UserId then
				SoundManager:Play("Taser")
				CameraEffects:ScreenShake(camera, 1.5, 0.5)
			end
		end
	end)

	Remotes.ServerEvent.OnClientEvent:Connect(function(eventType: string, ...)
		if eventType == "ScreenShake" then
			local args = { ... }
			CameraEffects:ScreenShake(camera, 2, args[1] or 10)
		elseif eventType == "MeteorShower" then
			CameraEffects:ScreenShake(camera, 1, 20)
		end
	end)
end

function FallCameraController:ShowKillCam(attackerUserId: number)
	local attacker = Players:GetPlayerByUserId(attackerUserId)
	if not attacker or not attacker.Character then
		return
	end

	local banner = UIController.Frames.RevengeBanner
	if banner then
		local label = banner:FindFirstChild("Label") :: TextLabel?
		if label then
			label.Text = string.format("Tu as été poussé par %s!", attacker.DisplayName)
		end
		banner.Visible = true
		task.delay(4, function()
			banner.Visible = false
		end)
	end

	CameraEffects:KillCam(camera, attacker.Character, 2, function()
		-- restore camera to player
	end)
end

return FallCameraController
