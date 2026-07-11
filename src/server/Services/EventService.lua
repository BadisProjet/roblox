--!strict
--[[
	Événements serveur — météorites, chaos mode
]]

local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")

local Constants = require(game.ReplicatedStorage.Shared.Constants)
local Remotes = require(game.ReplicatedStorage.Shared.Remotes)

local EventService = {}
EventService._platformSpeedMult = 1

function EventService:Init()
	-- Rien à init
end

function EventService:ApplyLuckBoost(player: Player)
	player:SetAttribute("LuckBoostUntil", os.time() + Constants.LUCK_BOOST_DURATION)
	self._platformSpeedMult = 0.3
	Remotes.ServerEvent:FireAllClients("LuckBoost", player.DisplayName, Constants.LUCK_BOOST_DURATION)
	task.delay(Constants.LUCK_BOOST_DURATION, function()
		self._platformSpeedMult = 1
	end)
end

function EventService:StartWobblePlatforms()
	local CollectionService = game:GetService("CollectionService")
	for _, platform in CollectionService:GetTagged(Constants.TAG_WOBBLE_PLATFORM) do
		if platform:IsA("BasePart") then
			local baseCF = platform.CFrame
			task.spawn(function()
				local t = 0
				while platform.Parent do
					t += task.wait()
					local wobble = math.sin(t * 4) * Constants.WOBBLE_AMPLITUDE
					platform.CFrame = baseCF * CFrame.Angles(wobble, 0, wobble * 0.5)
				end
			end)
		end
	end
end

function EventService:StartMeteorShower(initiator: Player)
	Remotes.ServerEvent:FireAllClients("MeteorShower", initiator.DisplayName)

	for i = 1, 15 do
		task.delay(i * 0.8, function()
			self:SpawnMeteor()
		end)
	end
end

function EventService:SpawnMeteor()
	local map = workspace:FindFirstChild("Map")
	local origin = map and map:GetPivot().Position or Vector3.zero

	local x = origin.X + math.random(-60, 60)
	local z = origin.Z + math.random(-700, -200)
	local startY = origin.Y + 200

	local meteor = Instance.new("Part")
	meteor.Name = "Meteor"
	meteor.Size = Vector3.new(4, 4, 4)
	meteor.Shape = Enum.PartType.Ball
	meteor.Color = Color3.fromRGB(255, 100, 0)
	meteor.Material = Enum.Material.Neon
	meteor.Anchored = false
	meteor.CanCollide = true
	meteor.Position = Vector3.new(x, startY, z)
	meteor.Parent = workspace

	local bodyVel = Instance.new("BodyVelocity")
	bodyVel.Velocity = Vector3.new(0, -120, 0)
	bodyVel.MaxForce = Vector3.new(0, math.huge, 0)
	bodyVel.Parent = meteor

	meteor.Touched:Connect(function(hit)
		if hit.Name == "Meteor" then
			return
		end
		local explosion = Instance.new("Explosion")
		explosion.Position = meteor.Position
		explosion.BlastRadius = 8
		explosion.BlastPressure = 0
		explosion.Parent = workspace
		meteor:Destroy()
	end)

	Debris:AddItem(meteor, 10)
end

function EventService:StartChaosMode(initiator: Player)
	local effects = { "MeteorShower", "ScreenShake", "Fog" }
	local chosen = {}

	while #chosen < 3 do
		local pick = effects[math.random(1, #effects)]
		if not table.find(chosen, pick) then
			table.insert(chosen, pick)
		end
	end

	Remotes.ServerEvent:FireAllClients("ChaosMode", initiator.DisplayName, chosen)

	for _, effect in chosen do
		if effect == "MeteorShower" then
			self:StartMeteorShower(initiator)
		elseif effect == "ScreenShake" then
			Remotes.ServerEvent:FireAllClients("ScreenShake", 20)
		elseif effect == "Fog" then
			Remotes.ServerEvent:FireAllClients("Fog", 15)
		end
	end
end

function EventService:StartMovingPlatforms()
	local map = workspace:FindFirstChild("Map")
	if not map then
		return
	end

	for _, platform in map:GetDescendants() do
		if platform:IsA("BasePart") and platform:GetAttribute("IsMovingPlatform") then
			local startCF = platform.CFrame
			local amplitude = platform:GetAttribute("MoveAmplitude") or 15
			local axis = platform:GetAttribute("MoveAxis") or "X"
			local speed = platform:GetAttribute("MoveSpeed") or 2

			task.spawn(function()
				local t = 0
				while platform.Parent do
					t += task.wait()
					local speed = (platform:GetAttribute("MoveSpeed") or 2) * self._platformSpeedMult
					local amplitude = platform:GetAttribute("MoveAmplitude") or 15
					local axis = platform:GetAttribute("MoveAxis") or "X"
					local offset = math.sin(t * speed) * amplitude
					local delta = if axis == "X"
						then Vector3.new(offset, 0, 0)
						elseif axis == "Y" then Vector3.new(0, offset, 0)
						else Vector3.new(0, 0, offset)
					platform.CFrame = startCF + delta
				end
			end)
		end
	end
end

return EventService
