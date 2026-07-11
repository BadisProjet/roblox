--!strict
--[[
	Inputs joueur — push gratuit, ciblage taser
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Constants = require(ReplicatedStorage.Shared.Constants)

local player = Players.LocalPlayer
local mouse = player:GetMouse()

local InputController = {}
InputController._lastFreePush = 0

function InputController:Init()
	UserInputService.InputBegan:Connect(function(input, processed)
		if processed then
			return
		end

		if input.KeyCode == Enum.KeyCode.E then
			self:TryPush()
		elseif input.KeyCode == Enum.KeyCode.T then
			self:SetTaserTarget()
		end
	end)

	self:CreateMobileButtons()
end

function InputController:GetTargetPlayer(): Player?
	local target = mouse.Target
	if not target then
		return nil
	end

	local character = target:FindFirstAncestorOfClass("Model")
	if not character then
		return nil
	end

	return Players:GetPlayerFromCharacter(character)
end

function InputController:TryPush()
	local target = self:GetTargetPlayer()
	if not target or target == player then
		return
	end

	local hasGlove = player:GetAttribute("HasBoxingGlove") == true
	if not hasGlove then
		local now = os.time()
		if now - self._lastFreePush < Constants.PUSH_COOLDOWN_FREE then
			local remaining = Constants.PUSH_COOLDOWN_FREE - (now - self._lastFreePush)
			warn("[Push] Cooldown:", remaining, "s restantes — achète le Gant de Boxe!")
			return
		end
		self._lastFreePush = now
		Remotes.TrollAction:FireServer("FreePush", target.UserId)
	else
		Remotes.RequestPush:FireServer(target.UserId)
	end
end

function InputController:SetTaserTarget()
	local target = self:GetTargetPlayer()
	if target and target ~= player then
		Remotes.SetTaserTarget:FireServer(target.UserId)
		print("[Taser] Cible:", target.DisplayName)
	end
end

function InputController:CreateMobileButtons()
	local gui = player:WaitForChild("PlayerGui"):FindFirstChild("SplashAndDashUI")
	if not gui then
		return
	end

	local pushBtn = Instance.new("TextButton")
	pushBtn.Name = "PushButton"
	pushBtn.Size = UDim2.new(0, 80, 0, 80)
	pushBtn.Position = UDim2.new(1, -100, 1, -100)
	pushBtn.BackgroundColor3 = Color3.fromRGB(200, 60, 60)
	pushBtn.Text = "PUSH\n(E)"
	pushBtn.TextColor3 = Color3.new(1, 1, 1)
	pushBtn.Font = Enum.Font.GothamBold
	pushBtn.TextSize = 14
	pushBtn.Parent = gui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = pushBtn

	pushBtn.MouseButton1Click:Connect(function()
		self:TryPush()
	end)
end

return InputController
