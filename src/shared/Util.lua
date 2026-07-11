--!strict
--[[
	Splash & Dash — Utilitaires partagés
]]

local Util = {}

function Util.DeepCopy<T>(original: T): T
	if type(original) ~= "table" then
		return original
	end
	local copy = {} :: any
	for key, value in original :: any do
		copy[key] = Util.DeepCopy(value)
	end
	return copy :: T
end

function Util.GetDefaultPlayerData()
	return {
		Coins = 0,
		TotalFalls = 0,
		TotalTimeSeconds = 0,
		CurrentStage = "Ascension",
		LastCheckpoint = "Ascension_Start",
		SkipRefusalCount = 0,
		LastCheckpointTime = 0,
		SessionStartTime = 0,
		Stats = {
			SlidesCompleted = 0,
			RevengePurchases = 0,
			ProductsPurchased = 0,
		},
		ConsecutiveFalls = 0,
		Settings = {
			MusicEnabled = true,
		},
	}
end

function Util.FormatTime(seconds: number): string
	local mins = math.floor(seconds / 60)
	local secs = seconds % 60
	return string.format("%02d:%02d", mins, secs)
end

function Util.Clamp(value: number, min: number, max: number): number
	return math.max(min, math.min(max, value))
end

function Util.GetDistance(a: Vector3, b: Vector3): number
	return (a - b).Magnitude
end

function Util.IsStudio(): boolean
	return game:GetService("RunService"):IsStudio()
end

return Util
