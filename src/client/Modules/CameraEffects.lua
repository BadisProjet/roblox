--!strict
--[[
	Effets caméra — slow-mo FOV, shake, kill cam
]]

local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local Constants = require(game.ReplicatedStorage.Shared.Constants)

local CameraEffects = {}
CameraEffects._shakeConnection = nil :: RBXScriptConnection?
CameraEffects._defaultFOV = 70

function CameraEffects:Init(camera: Camera)
	self._defaultFOV = camera.FieldOfView
end

function CameraEffects:FOVPunch(camera: Camera, peakFOV: number, duration: number)
	local tweenIn = TweenService:Create(camera, TweenInfo.new(duration * 0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		FieldOfView = peakFOV,
	})
	local tweenOut = TweenService:Create(camera, TweenInfo.new(duration * 0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		FieldOfView = self._defaultFOV,
	})
	tweenIn:Play()
	tweenIn.Completed:Connect(function()
		tweenOut:Play()
	end)
end

function CameraEffects:FallEffect(camera: Camera, fallHeight: number)
	if fallHeight < Constants.RAGDOLL_MIN_FALL_HEIGHT then
		return
	end
	self:FOVPunch(camera, 85, 0.6)
end

function CameraEffects:ScreenShake(camera: Camera, intensity: number, duration: number)
	if self._shakeConnection then
		self._shakeConnection:Disconnect()
	end

	local start = os.clock()
	self._shakeConnection = RunService.RenderStepped:Connect(function()
		local elapsed = os.clock() - start
		if elapsed >= duration then
			if self._shakeConnection then
				self._shakeConnection:Disconnect()
				self._shakeConnection = nil
			end
			return
		end

		local decay = 1 - (elapsed / duration)
		local offset = Vector3.new(
			(math.random() - 0.5) * intensity * decay,
			(math.random() - 0.5) * intensity * decay,
			(math.random() - 0.5) * intensity * decay * 0.5
		)
		camera.CFrame = camera.CFrame * CFrame.new(offset)
	end)
end

function CameraEffects:KillCam(camera: Camera, targetCharacter: Model, duration: number, onComplete: (() -> ())?)
	local root = targetCharacter:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return
	end

	local start = os.clock()
	local conn: RBXScriptConnection
	conn = RunService.RenderStepped:Connect(function()
		local elapsed = os.clock() - start
		if elapsed >= duration or not root.Parent then
			conn:Disconnect()
			if onComplete then
				onComplete()
			end
			return
		end
		camera.CFrame = CFrame.new(root.Position + Vector3.new(0, 5, 10), root.Position)
	end)
end

return CameraEffects
