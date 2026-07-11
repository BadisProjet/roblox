--!strict
--[[
	Stress social — Mur de la Honte, chuchotements, streak rage, compteur serveur
]]

local Players = game:GetService("Players")

local Constants = require(game.ReplicatedStorage.Shared.Constants)
local Remotes = require(game.ReplicatedStorage.Shared.Remotes)

local DataService = require(script.Parent.DataService)

export type ShameEntry = { Name: string, UserId: number, Time: number }

local SocialStressService = {}
SocialStressService._wallOfShame = {} :: { ShameEntry }
SocialStressService._serverFallCount = 0
SocialStressService._legends = {} :: { { Name: string, Slides: number } }

function SocialStressService:Init()
	Players.PlayerRemoving:Connect(function(player)
		for i, entry in self._wallOfShame do
			if entry.UserId == player.UserId then
				table.remove(self._wallOfShame, i)
				break
			end
		end
	end)
end

function SocialStressService:OnPlayerFell(player: Player)
	self._serverFallCount += 1

	local entry: ShameEntry = {
		Name = player.DisplayName,
		UserId = player.UserId,
		Time = os.time(),
	}
	table.insert(self._wallOfShame, 1, entry)
	while #self._wallOfShame > Constants.WALL_OF_SHAME_SIZE do
		table.remove(self._wallOfShame)
	end

	local consecutive = 0
	DataService:UpdateData(player, function(data)
		data.ConsecutiveFalls = (data.ConsecutiveFalls or 0) + 1
		consecutive = data.ConsecutiveFalls
	end)

	self:BroadcastSocialState()

	if consecutive >= Constants.RAGE_STREAK_THRESHOLD then
		Remotes.RagePackOffer:FireClient(player, {
			Streak = consecutive,
			DiscountPercent = Constants.RAGE_PACK_DISCOUNT,
			Products = { "HelicopterSkip", "RevengeToken", "SecondChance" },
			ExpiresIn = Constants.RAGE_PACK_DURATION,
		})
		DataService:UpdateData(player, function(data)
			data.ConsecutiveFalls = 0
		end)
	end
end

function SocialStressService:OnPlayerProgress(player: Player)
	DataService:UpdateData(player, function(data)
		data.ConsecutiveFalls = 0
	end)
end

function SocialStressService:OnPlayerSkipped(player: Player)
	for _, other in Players:GetPlayers() do
		if other ~= player then
			Remotes.WhisperMessage:FireClient(other, {
				Text = string.format("%s vient de SKIP devant toi 👀", player.DisplayName),
				Type = "Skip",
			})
		end
	end
	self:Whisper(player, "Tu as passé devant tout le monde. Ils ont vu.", "Success")
end

function SocialStressService:OnSlideComplete(player: Player, slides: number)
	local data = DataService:GetData(player)
	if not data then
		return
	end

	table.insert(self._legends, 1, { Name = player.DisplayName, Slides = slides })
	while #self._legends > 5 do
		table.remove(self._legends)
	end

	for _, other in Players:GetPlayers() do
		if other ~= player then
			Remotes.WhisperMessage:FireClient(other, {
				Text = string.format("%s a terminé le toboggan! 😤", player.DisplayName),
				Type = "Legend",
			})
		end
	end

	self:BroadcastSocialState()
end

function SocialStressService:Whisper(player: Player, text: string, msgType: string?)
	Remotes.WhisperMessage:FireClient(player, {
		Text = text,
		Type = msgType or "Info",
	})
end

function SocialStressService:BroadcastSocialState()
	self:UpdateWorldBoards()
	Remotes.SocialUpdate:FireAllClients({
		ServerFalls = self._serverFallCount,
		WallOfShame = self._wallOfShame,
		Legends = self._legends,
	})
end

function SocialStressService:UpdateWorldBoards()
	local map = workspace:FindFirstChild("Map")
	if not map then
		return
	end

	local shameBoard = map:FindFirstChild("SocialHub") and map.SocialHub:FindFirstChild("WallOfShame")
	if shameBoard then
		local gui = shameBoard:FindFirstChildOfClass("SurfaceGui")
		local list = gui and gui:FindFirstChild("ShameList") :: TextLabel?
		if list then
			if #self._wallOfShame == 0 then
				list.Text = "Personne n'est tombé... encore."
			else
				local lines = {}
				for i, entry in self._wallOfShame do
					table.insert(lines, string.format("%d. %s", i, entry.Name))
				end
				list.Text = table.concat(lines, "\n")
			end
		end
	end

	local legendBoard = map:FindFirstChild("SocialHub") and map.SocialHub:FindFirstChild("WallOfLegends")
	if legendBoard then
		local gui = legendBoard:FindFirstChildOfClass("SurfaceGui")
		local list = gui and gui:FindFirstChild("LegendList") :: TextLabel?
		if list then
			if #self._legends == 0 then
				list.Text = "Sois le premier!"
			else
				local lines = {}
				for i, entry in self._legends do
					table.insert(lines, string.format("%d. %s (%d runs)", i, entry.Name, entry.Slides))
				end
				list.Text = table.concat(lines, "\n")
			end
		end
	end
end

function SocialStressService:GetRagePackPrice(basePrice: number): number
	local discount = 1 - (Constants.RAGE_PACK_DISCOUNT / 100)
	return math.floor(basePrice * discount)
end

function SocialStressService:ApplySpotlight(player: Player)
	if not player:GetAttribute("HasSpotlight") then
		return
	end

	local character = player.Character
	if not character then
		return
	end

	local head = character:FindFirstChild("Head")
	if not head then
		return
	end

	local existing = head:FindFirstChild("SpotlightTag")
	if existing then
		return
	end

	local bb = Instance.new("BillboardGui")
	bb.Name = "SpotlightTag"
	bb.Size = UDim2.new(0, 120, 0, 30)
	bb.StudsOffset = Vector3.new(0, 2.5, 0)
	bb.AlwaysOnTop = true
	bb.Parent = head

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = "⭐ LÉGENDE"
	label.TextColor3 = Color3.fromRGB(255, 215, 0)
	label.Font = Enum.Font.GothamBold
	label.TextScaled = true
	label.Parent = bb
end

return SocialStressService
