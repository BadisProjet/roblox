--!strict
--[[
	Gestion des sons client
]]

local SoundService = game:GetService("SoundService")

local SoundManager = {}
SoundManager._sounds = {} :: { [string]: Sound }

function SoundManager:Init()
	self._sounds.Fall = self:CreateSound("Fall", "rbxassetid://12222216", 0.6)
	self._sounds.SkipPopup = self:CreateSound("SkipPopup", "rbxassetid://12222225", 0.4)
	self._sounds.Purchase = self:CreateSound("Purchase", "rbxassetid://12222202", 0.5)
	self._sounds.Slide = self:CreateSound("Slide", "rbxassetid://12222067", 0.7)
	self._sounds.Taser = self:CreateSound("Taser", "rbxassetid://12222216", 0.8)
	self._sounds.Push = self:CreateSound("Push", "rbxassetid://12222216", 0.5)
	self._sounds.Heartbeat = self:CreateSound("Heartbeat", "rbxassetid://12222067", 0.3)
end

function SoundManager:CreateSound(name: string, id: string, volume: number): Sound
	local sound = Instance.new("Sound")
	sound.Name = name
	sound.SoundId = id
	sound.Volume = volume
	sound.Parent = SoundService
	return sound
end

function SoundManager:Play(name: string)
	local sound = self._sounds[name]
	if sound then
		sound:Play()
	end
end

function SoundManager:Stop(name: string)
	local sound = self._sounds[name]
	if sound then
		sound:Stop()
	end
end

return SoundManager
