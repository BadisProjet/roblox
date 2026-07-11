--!strict
--[[
	Actions troll — huile, taser, push
]]

local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")

local Constants = require(game.ReplicatedStorage.Shared.Constants)
local Remotes = require(game.ReplicatedStorage.Shared.Remotes)
local Util = require(game.ReplicatedStorage.Shared.Util)

local RagdollService = require(script.Parent.RagdollService)
local FallService = require(script.Parent.FallService)
local AntiExploitService = require(script.Parent.AntiExploitService)
local SocialStressService = require(script.Parent.SocialStressService)

local TrollService = {}
TrollService._pushCooldowns = {} :: { [Player]: number }

function TrollService:Init()
	Remotes.RequestPush.OnServerEvent:Connect(function(player, targetUserId: number)
		self:OnPushRequest(player, targetUserId)
	end)

	Remotes.SetTaserTarget.OnServerEvent:Connect(function(player, targetUserId: number)
		if type(targetUserId) == "number" then
			player:SetAttribute("TaserTargetUserId", targetUserId)
		end
	end)

	Remotes.TrollAction.OnServerEvent:Connect(function(player, action: string, ...)
		if action == "FreePush" then
			local args = { ... }
			local targetUserId = args[1]
			if type(targetUserId) == "number" then
				local target = Players:GetPlayerByUserId(targetUserId)
				if target then
					self:PushPlayer(player, target, false)
				end
			end
		end
	end)
end

function TrollService:HasImmunity(player: Player): boolean
	return player:GetAttribute("HasTrollImmunity") == true
end

function TrollService:HasEgoShield(player: Player): boolean
	local untilTime = player:GetAttribute("EgoShieldUntil")
	return type(untilTime) == "number" and os.time() < untilTime
end

function TrollService:ConsumeEgoShield(player: Player)
	player:SetAttribute("EgoShieldUntil", nil)
	SocialStressService:Whisper(player, "Bouclier Égo consumé — tu es safe!", "Success")
end

function TrollService:ApplyEgoShield(player: Player)
	player:SetAttribute("EgoShieldUntil", os.time() + Constants.EGO_SHIELD_DURATION)
	Remotes.TrollAction:FireAllClients("EgoShield", player.UserId, Constants.EGO_SHIELD_DURATION)
end

function TrollService:ApplyFogOfWar(player: Player)
	local targetUserId = player:GetAttribute("TaserTargetUserId")
	if type(targetUserId) ~= "number" then
		return
	end
	local target = Players:GetPlayerByUserId(targetUserId)
	if not target or not target.Character then
		return
	end
	local root = target.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return
	end
	Remotes.ServerEvent:FireAllClients("FogTarget", root.Position, Constants.FOG_DURATION)
end

function TrollService:TeleportToTarget(player: Player): boolean
	local targetUserId = player:GetAttribute("TaserTargetUserId")
	if type(targetUserId) ~= "number" then
		return false
	end
	local target = Players:GetPlayerByUserId(targetUserId)
	if not target or not target.Character then
		return false
	end
	if not AntiExploitService:ValidatePlayerDistance(player, target, 200) then
		return false
	end
	local targetRoot = target.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local playerChar = player.Character
	local playerRoot = playerChar and playerChar:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not targetRoot or not playerRoot then
		return false
	end
	playerRoot.CFrame = targetRoot.CFrame * CFrame.new(0, 0, 5)
	return true
end

function TrollService:PlaceOil(player: Player)
	local character = player.Character
	if not character then
		return
	end

	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return
	end

	local oil = Instance.new("Part")
	oil.Name = "OilSpill"
	oil.Size = Vector3.new(12, 0.5, 12)
	oil.Anchored = true
	oil.CanCollide = true
	oil.Color = Color3.fromRGB(20, 20, 20)
	oil.Material = Enum.Material.Glass
	oil.Transparency = 0.3
	oil.CFrame = CFrame.new(root.Position.X, root.Position.Y - 2.5, root.Position.Z)
	oil.CustomPhysicalProperties = PhysicalProperties.new(0.7, Constants.OIL_FRICTION, 0.1, 1, 1)
	oil.Parent = workspace:FindFirstChild("Map") or workspace

	CollectionService:AddTag(oil, Constants.TAG_OIL_SURFACE)
	Debris:AddItem(oil, Constants.OIL_DURATION)

	Remotes.TrollAction:FireAllClients("OilPlaced", root.Position)
end

function TrollService:TaserPlayer(attacker: Player, target: Player): boolean
	if self:HasImmunity(target) then
		return false
	end
	if not AntiExploitService:ValidatePlayerDistance(attacker, target, 80) then
		return false
	end

	RagdollService:EnableRagdoll(target, Vector3.new(0, 5, 0))
	FallService:RegisterAttacker(target, attacker)

	Remotes.TrollAction:FireAllClients("Taser", target.UserId, attacker.UserId)

	task.delay(Constants.TASER_DURATION, function()
		if target.Parent then
			RagdollService:DisableRagdoll(target)
		end
	end)

	return true
end

function TrollService:PushPlayer(attacker: Player, target: Player, isRevenge: boolean): boolean
	if self:HasImmunity(target) then
		return false
	end
	if not AntiExploitService:ValidatePlayerDistance(attacker, target, 25) then
		return false
	end

	local hasGlove = attacker:GetAttribute("HasBoxingGlove") == true
	if not hasGlove and not isRevenge then
		local lastPush = self._pushCooldowns[attacker] or 0
		if os.time() - lastPush < Constants.PUSH_COOLDOWN_FREE then
			return false
		end
		self._pushCooldowns[attacker] = os.time()
	end

	local attackerChar = attacker.Character
	local targetChar = target.Character
	if not attackerChar or not targetChar then
		return false
	end

	local attackerRoot = attackerChar:FindFirstChild("HumanoidRootPart") :: BasePart?
	local targetRoot = targetChar:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not attackerRoot or not targetRoot then
		return false
	end

	local direction = (targetRoot.Position - attackerRoot.Position).Unit
	local force = hasGlove and Constants.PUSH_FORCE_GLOVE or Constants.PUSH_FORCE
	targetRoot.AssemblyLinearVelocity = direction * force + Vector3.new(0, force * 0.3, 0)

	FallService:RegisterAttacker(target, attacker)
	Remotes.TrollAction:FireAllClients("Push", target.UserId, attacker.UserId, force)

	return true
end

function TrollService:OnPushRequest(player: Player, targetUserId: number)
	local target = Players:GetPlayerByUserId(targetUserId)
	if not target then
		return
	end
	self:PushPlayer(player, target, false)
end

return TrollService
