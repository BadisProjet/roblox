--!strict
--[[
	Crée et expose les RemoteEvents / RemoteFunctions dans ReplicatedStorage.Shared.Remotes
	Doit être require côté serveur avant tout autre service.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Constants = require(script.Parent.Constants)

export type RemoteNames = {
	FallTriggered: RemoteEvent,
	SkipOfferResponse: RemoteEvent,
	StageUpdate: RemoteEvent,
	RagdollStarted: RemoteEvent,
	RagdollEnded: RemoteEvent,
	PurchasePrompt: RemoteEvent,
	TrollAction: RemoteEvent,
	QueueUpdate: RemoteEvent,
	ServerEvent: RemoteEvent,
	SlideReward: RemoteEvent,
	PlayerDataUpdate: RemoteEvent,
	RequestPush: RemoteEvent,
	SetTaserTarget: RemoteEvent,
	SocialUpdate: RemoteEvent,
	WhisperMessage: RemoteEvent,
	RagePackOffer: RemoteEvent,
	GetLeaderboard: RemoteFunction,
}

local Remotes = {} :: RemoteNames & { _folder: Folder? }

local REMOTE_EVENT_NAMES = {
	"FallTriggered",
	"SkipOfferResponse",
	"StageUpdate",
	"RagdollStarted",
	"RagdollEnded",
	"PurchasePrompt",
	"TrollAction",
	"QueueUpdate",
	"ServerEvent",
	"SlideReward",
	"PlayerDataUpdate",
	"RequestPush",
	"SetTaserTarget",
	"SocialUpdate",
	"WhisperMessage",
	"RagePackOffer",
}

local REMOTE_FUNCTION_NAMES = {
	"GetLeaderboard",
}

function Remotes.Create(): RemoteNames
	local shared = ReplicatedStorage:WaitForChild("Shared")
	local existing = shared:FindFirstChild(Constants.REMOTES_FOLDER)
	if existing then
		existing:Destroy()
	end

	local folder = Instance.new("Folder")
	folder.Name = Constants.REMOTES_FOLDER
	folder.Parent = shared

	for _, name in REMOTE_EVENT_NAMES do
		local remote = Instance.new("RemoteEvent")
		remote.Name = name
		remote.Parent = folder
		Remotes[name] = remote
	end

	for _, name in REMOTE_FUNCTION_NAMES do
		local remote = Instance.new("RemoteFunction")
		remote.Name = name
		remote.Parent = folder
		Remotes[name] = remote
	end

	Remotes._folder = folder
	return Remotes :: any
end

function Remotes.WaitForClient(): RemoteNames
	local shared = ReplicatedStorage:WaitForChild("Shared")
	local folder = shared:WaitForChild(Constants.REMOTES_FOLDER, 30)
	if not folder then
		error("[Remotes] Timeout waiting for remotes folder")
	end

	for _, name in REMOTE_EVENT_NAMES do
		Remotes[name] = folder:WaitForChild(name, 10) :: RemoteEvent
	end

	for _, name in REMOTE_FUNCTION_NAMES do
		Remotes[name] = folder:WaitForChild(name, 10) :: RemoteFunction
	end

	return Remotes :: any
end

return Remotes
