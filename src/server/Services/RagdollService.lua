--!strict
--[[
	Ragdoll serveur — désactive Motor6D, applique impulsion pour clips
]]

local Players = game:GetService("Players")

local Remotes = require(game.ReplicatedStorage.Shared.Remotes)

local RagdollService = {}
RagdollService._active = {} :: { [Player]: boolean }
RagdollService._constraints = {} :: { [Player]: { Instance } }

function RagdollService:Init()
	-- Initialisé via Main.server.lua
end

function RagdollService:CreateConstraint(part0: BasePart, part1: BasePart, c0: CFrame, c1: CFrame): BallSocketConstraint
	local att0 = Instance.new("Attachment")
	att0.CFrame = c0
	att0.Parent = part0

	local att1 = Instance.new("Attachment")
	att1.CFrame = c1
	att1.Parent = part1

	local constraint = Instance.new("BallSocketConstraint")
	constraint.Attachment0 = att0
	constraint.Attachment1 = att1
	constraint.LimitsEnabled = true
	constraint.TwistLimitsEnabled = true
	constraint.Parent = part0

	return constraint
end

function RagdollService:EnableRagdoll(player: Player, impulse: Vector3?)
	if self._active[player] then
		return
	end

	local character = player.Character
	if not character then
		return
	end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end

	self._active[player] = true
	self._constraints[player] = {}

	humanoid.PlatformStand = true
	humanoid.AutoRotate = false
	humanoid:SetStateEnabled(Enum.HumanoidStateType.GettingUp, false)

	for _, motor in character:GetDescendants() do
		if motor:IsA("Motor6D") and motor.Part0 and motor.Part1 then
			motor.Enabled = false
			local constraint = self:CreateConstraint(motor.Part0, motor.Part1, motor.C0, motor.C1)
			table.insert(self._constraints[player], constraint)
			table.insert(self._constraints[player], constraint.Attachment0)
			table.insert(self._constraints[player], constraint.Attachment1)
		end
	end

	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if root then
		local vel = impulse or Vector3.new(math.random(-20, 20), math.random(8, 18), math.random(-20, 20))
		root.AssemblyLinearVelocity = vel
		Remotes.RagdollStarted:FireAllClients(player, root.Position, vel.Magnitude)
	end
end

function RagdollService:DisableRagdoll(player: Player)
	if not self._active[player] then
		return
	end

	self._active[player] = nil

	local character = player.Character
	if character then
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			humanoid.PlatformStand = false
			humanoid.AutoRotate = true
			humanoid:SetStateEnabled(Enum.HumanoidStateType.GettingUp, true)
			humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
		end

		for _, motor in character:GetDescendants() do
			if motor:IsA("Motor6D") then
				motor.Enabled = true
			end
		end
	end

	local constraints = self._constraints[player]
	if constraints then
		for _, inst in constraints do
			inst:Destroy()
		end
		self._constraints[player] = nil
	end

	Remotes.RagdollEnded:FireAllClients(player)
end

function RagdollService:IsRagdolled(player: Player): boolean
	return self._active[player] == true
end

return RagdollService
