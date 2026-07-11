--!strict
--[[
	Gestion persistante des données joueur via DataStoreService
]]

local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")

local Constants = require(game.ReplicatedStorage.Shared.Constants)
local Util = require(game.ReplicatedStorage.Shared.Util)

export type PlayerData = typeof(Util.GetDefaultPlayerData())

local DataService = {}
DataService._profiles = {} :: { [Player]: PlayerData }
DataService._store = nil :: DataStore? 
DataService._receiptStore = nil :: DataStore?

function DataService:Init()
	if RunService:IsStudio() then
		warn("[DataService] Studio mode — DataStore peut échouer sans API Services activés")
	end

	local ok, store = pcall(function()
		return DataStoreService:GetDataStore(Constants.DATASTORE_NAME, Constants.DATASTORE_SCOPE)
	end)

	if ok then
		self._store = store
	else
		warn("[DataService] DataStore indisponible:", store)
	end

	local ok2, receiptStore = pcall(function()
		return DataStoreService:GetDataStore(Constants.DATASTORE_NAME .. "_Receipts", Constants.DATASTORE_SCOPE)
	end)

	if ok2 then
		self._receiptStore = receiptStore
	end

	Players.PlayerAdded:Connect(function(player)
		self:LoadPlayer(player)
	end)

	Players.PlayerRemoving:Connect(function(player)
		self:SaveAndRelease(player)
	end)

	for _, player in Players:GetPlayers() do
		task.spawn(function()
			self:LoadPlayer(player)
		end)
	end

	game:BindToClose(function()
		for player in self._profiles do
			self:SaveAndRelease(player)
		end
	end)
end

function DataService:LoadPlayer(player: Player)
	local data = Util.DeepCopy(Util.GetDefaultPlayerData())
	data.SessionStartTime = os.time()
	data.LastCheckpointTime = os.time()

	if self._store then
		local key = "Player_" .. player.UserId
		local ok, result = pcall(function()
			return self._store:GetAsync(key)
		end)

		if ok and type(result) == "table" then
			for k, v in result do
				if k == "Stats" and type(v) == "table" then
					for sk, sv in v do
						data.Stats[sk] = sv
					end
				elseif k == "Settings" and type(v) == "table" then
					for sk, sv in v do
						data.Settings[sk] = sv
					end
				elseif k ~= "SessionStartTime" and k ~= "LastCheckpointTime" then
					(data :: any)[k] = v
				end
			end
		elseif not ok then
			warn("[DataService] Load failed for", player.Name, result)
		end
	end

	self._profiles[player] = data
	player:SetAttribute("DataLoaded", true)
end

function DataService:SaveAndRelease(player: Player)
	local data = self._profiles[player]
	if not data then
		return
	end

	if self._store then
		local key = "Player_" .. player.UserId
		local saveData = Util.DeepCopy(data)
		saveData.SessionStartTime = nil
		saveData.LastCheckpointTime = nil

		local ok, err = pcall(function()
			self._store:SetAsync(key, saveData)
		end)

		if not ok then
			warn("[DataService] Save failed for", player.Name, err)
		end
	end

	self._profiles[player] = nil
end

function DataService:GetData(player: Player): PlayerData?
	return self._profiles[player]
end

function DataService:WaitForData(player: Player): PlayerData
	while not self._profiles[player] do
		if not player.Parent then
			error("[DataService] Player left before data loaded")
		end
		task.wait(0.1)
	end
	return self._profiles[player]
end

function DataService:UpdateData(player: Player, updater: (PlayerData) -> ())
	local data = self._profiles[player]
	if not data then
		return
	end
	updater(data)
end

function DataService:IsReceiptProcessed(purchaseId: string): boolean
	if not self._receiptStore then
		return false
	end

	local ok, result = pcall(function()
		return self._receiptStore:GetAsync(purchaseId)
	end)

	return ok and result == true
end

function DataService:MarkReceiptProcessed(purchaseId: string)
	if not self._receiptStore then
		return
	end

	pcall(function()
		self._receiptStore:SetAsync(purchaseId, true)
	end)
end

return DataService
