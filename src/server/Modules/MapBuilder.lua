--!strict
--[[
	Construit la map complète Splash & Dash au runtime
]]

local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")

local Constants = require(game.ReplicatedStorage.Shared.Constants)
local StageConfig = require(game.ReplicatedStorage.Shared.StageConfig)

local MapBuilder = {}

function MapBuilder:Build()
	if workspace:FindFirstChild("Map") then
		workspace.Map:Destroy()
	end

	local map = Instance.new("Folder")
	map.Name = "Map"
	map.Parent = workspace

	self:SetupLighting()
	self:BuildSpawn(map)
	self:BuildAscension(map)
	self:BuildQueue(map)
	self:BuildAerialMaze(map)
	self:BuildSummit(map)
	self:BuildSlide(map)
	self:BuildCheckpoints(map)
	self:BuildKillZones(map)
	self:BuildSocialHub(map)
	self:StartAmbientParticles(map)

	return map
end

function MapBuilder:StartAmbientParticles(map: Folder)
	local anchor = self:CreatePart({
		Name = "ParticleAnchor",
		Size = Vector3.new(1, 1, 1),
		CFrame = CFrame.new(0, 100, -300),
		Transparency = 1,
		CanCollide = false,
		Parent = map,
	})

	local particles = Instance.new("ParticleEmitter")
	particles.Color = ColorSequence.new(Color3.fromRGB(100, 200, 255))
	particles.Size = NumberSequence.new(0.3, 0)
	particles.Lifetime = NumberRange.new(2, 4)
	particles.Rate = 15
	particles.Speed = NumberRange.new(2, 5)
	particles.SpreadAngle = Vector2.new(180, 180)
	particles.Parent = anchor
end

function MapBuilder:BuildSocialHub(map: Folder)
	local hub = Instance.new("Folder")
	hub.Name = "SocialHub"
	hub.Parent = map

	local shameBoard = self:CreatePart({
		Name = "WallOfShame",
		Size = Vector3.new(14, 10, 1),
		CFrame = CFrame.new(-18, 6, 15),
		Color = Color3.fromRGB(40, 20, 20),
		Material = Enum.Material.Slate,
		Parent = hub,
	})

	local shameGui = Instance.new("SurfaceGui")
	shameGui.Face = Enum.NormalId.Front
	shameGui.Parent = shameBoard

	local shameTitle = Instance.new("TextLabel")
	shameTitle.Size = UDim2.new(1, 0, 0, 40)
	shameTitle.BackgroundTransparency = 1
	shameTitle.Text = "MUR DE LA HONTE"
	shameTitle.TextColor3 = Color3.fromRGB(255, 80, 80)
	shameTitle.Font = Enum.Font.GothamBold
	shameTitle.TextScaled = true
	shameTitle.Parent = shameGui

	local shameList = Instance.new("TextLabel")
	shameList.Name = "ShameList"
	shameList.Size = UDim2.new(1, -10, 1, -50)
	shameList.Position = UDim2.new(0, 5, 0, 45)
	shameList.BackgroundTransparency = 1
	shameList.Text = "Personne n'est tombé... encore."
	shameList.TextColor3 = Color3.new(1, 1, 1)
	shameList.Font = Enum.Font.Gotham
	shameList.TextSize = 14
	shameList.TextYAlignment = Enum.TextYAlignment.Top
	shameList.TextWrapped = true
	shameList.Parent = shameGui

	local legendBoard = self:CreatePart({
		Name = "WallOfLegends",
		Size = Vector3.new(14, 10, 1),
		CFrame = CFrame.new(18, 6, 15),
		Color = Color3.fromRGB(30, 30, 20),
		Material = Enum.Material.Marble,
		Parent = hub,
	})

	local legendGui = Instance.new("SurfaceGui")
	legendGui.Face = Enum.NormalId.Front
	legendGui.Parent = legendBoard

	local legendTitle = Instance.new("TextLabel")
	legendTitle.Size = UDim2.new(1, 0, 0, 40)
	legendTitle.BackgroundTransparency = 1
	legendTitle.Text = "MUR DES LÉGENDES"
	legendTitle.TextColor3 = Color3.fromRGB(255, 215, 0)
	legendTitle.Font = Enum.Font.GothamBold
	legendTitle.TextScaled = true
	legendTitle.Parent = legendGui

	local legendList = Instance.new("TextLabel")
	legendList.Name = "LegendList"
	legendList.Size = UDim2.new(1, -10, 1, -50)
	legendList.Position = UDim2.new(0, 5, 0, 45)
	legendList.BackgroundTransparency = 1
	legendList.Text = "Sois le premier!"
	legendList.TextColor3 = Color3.new(1, 1, 1)
	legendList.Font = Enum.Font.Gotham
	legendList.TextSize = 14
	legendList.TextYAlignment = Enum.TextYAlignment.Top
	legendList.TextWrapped = true
	legendList.Parent = legendGui
end

function MapBuilder:SetupLighting()
	Lighting.ClockTime = 17
	Lighting.Brightness = 2
	Lighting.Ambient = Color3.fromRGB(70, 70, 90)
	Lighting.OutdoorAmbient = Color3.fromRGB(100, 100, 120)

	local bloom = Lighting:FindFirstChildOfClass("BloomEffect") or Instance.new("BloomEffect")
	bloom.Intensity = 0.8
	bloom.Size = 30
	bloom.Threshold = 0.6
	bloom.Parent = Lighting

	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
	atmosphere.Density = 0.35
	atmosphere.Offset = 0.2
	atmosphere.Color = Color3.fromRGB(180, 150, 255)
	atmosphere.Decay = Color3.fromRGB(120, 100, 200)
	atmosphere.Glare = 0.4
	atmosphere.Haze = 1.2
	atmosphere.Parent = Lighting

	local cc = Lighting:FindFirstChildOfClass("ColorCorrectionEffect") or Instance.new("ColorCorrectionEffect")
	cc.Saturation = 0.15
	cc.Contrast = 0.1
	cc.Parent = Lighting
end

function MapBuilder:CreatePart(props: {
	Name: string?,
	Size: Vector3,
	CFrame: CFrame,
	Color: Color3?,
	Material: Enum.Material?,
	Anchored: boolean?,
	CanCollide: boolean?,
	Transparency: number?,
	Parent: Instance,
}): Part
	local part = Instance.new("Part")
	part.Name = props.Name or "Part"
	part.Size = props.Size
	part.CFrame = props.CFrame
	part.Color = props.Color or Color3.fromRGB(120, 120, 130)
	part.Material = props.Material or Enum.Material.Concrete
	part.Anchored = if props.Anchored == nil then true else props.Anchored
	part.CanCollide = if props.CanCollide == nil then true else props.CanCollide
	part.Transparency = props.Transparency or 0
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = props.Parent
	return part
end

function MapBuilder:BuildSpawn(map: Folder)
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "Spawn"
	spawn.Size = Vector3.new(8, 1, 8)
	spawn.CFrame = CFrame.new(0, 1, 20)
	spawn.Color = Color3.fromRGB(80, 200, 120)
	spawn.Material = Enum.Material.Neon
	spawn.Anchored = true
	spawn.Neutral = true
	spawn.Parent = map

	local sign = self:CreatePart({
		Name = "WelcomeSign",
		Size = Vector3.new(12, 4, 1),
		CFrame = CFrame.new(0, 8, 28),
		Color = Color3.fromRGB(255, 200, 50),
		Material = Enum.Material.Neon,
		Parent = map,
	})

	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.Parent = sign

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = "SPLASH & DASH\nSocial Stress Obby"
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextScaled = true
	label.Font = Enum.Font.GothamBold
	label.Parent = gui
end

function MapBuilder:BuildAscension(map: Folder)
	local stage = Instance.new("Folder")
	stage.Name = "Stage1_Ascension"
	stage.Parent = map

	local startZ = 10
	local endZ = -240
	local segments = 12

	for i = 0, segments do
		local t = i / segments
		local z = startZ + (endZ - startZ) * t
		local y = 3 + t * 77
		local width = 6 - t * 1.5

		local platform = self:CreatePart({
			Name = "AscensionSegment_" .. i,
			Size = Vector3.new(width, 1, 22),
			CFrame = CFrame.new(math.sin(t * 6) * 3, y, z),
			Color = Color3.fromRGB(140, 90, 60),
			Material = Enum.Material.Metal,
			Parent = stage,
		})
		platform.CustomPhysicalProperties = PhysicalProperties.new(0.7, Constants.ASCENSION_FRICTION, 0.2, 1, 1)

		if i == 5 or i == 8 then
			platform:SetAttribute("IsWobble", true)
			CollectionService:AddTag(platform, Constants.TAG_WOBBLE_PLATFORM)
		end

		if i % 3 == 0 then
			local rail = self:CreatePart({
				Name = "Rail",
				Size = Vector3.new(0.5, 3, 22),
				CFrame = platform.CFrame * CFrame.new(width / 2 + 0.5, 2, 0),
				Color = Color3.fromRGB(100, 60, 40),
				Material = Enum.Material.CorrodedMetal,
				Parent = stage,
			})
			rail.CustomPhysicalProperties = PhysicalProperties.new(0.7, Constants.ASCENSION_FRICTION, 0.2, 1, 1)
		end
	end

	local fakeCheckpoint = self:CreatePart({
		Name = "FakeCheckpoint",
		Size = Vector3.new(3, 6, 0.5),
		CFrame = CFrame.new(0, 55, -150),
		Color = Color3.fromRGB(255, 215, 0),
		Material = Enum.Material.Neon,
		Parent = stage,
	})
	local fakeGui = Instance.new("BillboardGui")
	fakeGui.Size = UDim2.new(0, 100, 0, 40)
	fakeGui.StudsOffset = Vector3.new(0, 4, 0)
	fakeGui.Parent = fakeCheckpoint
	local fakeLabel = Instance.new("TextLabel")
	fakeLabel.Size = UDim2.fromScale(1, 1)
	fakeLabel.BackgroundTransparency = 1
	fakeLabel.Text = "CHECKPOINT?"
	fakeLabel.TextColor3 = Color3.fromRGB(255, 215, 0)
	fakeLabel.TextScaled = true
	fakeLabel.Font = Enum.Font.GothamBold
	fakeLabel.Parent = fakeGui
end

function MapBuilder:BuildQueue(map: Folder)
	local stage = Instance.new("Folder")
	stage.Name = "Stage2_Queue"
	stage.Parent = map

	local corridor = self:CreatePart({
		Name = "QueueCorridor",
		Size = Vector3.new(5, 6, 120),
		CFrame = CFrame.new(0, 85, -320),
		Color = Color3.fromRGB(60, 60, 70),
		Material = Enum.Material.SmoothPlastic,
		Parent = stage,
	})

	local queueZone = self:CreatePart({
		Name = "QueueZone",
		Size = Vector3.new(6, 8, 118),
		CFrame = corridor.CFrame,
		Transparency = 1,
		CanCollide = false,
		Parent = stage,
	})
	CollectionService:AddTag(queueZone, "QueueZone")

	for side = -1, 1, 2 do
		local rope = self:CreatePart({
			Name = "VIPRope",
			Size = Vector3.new(0.3, 5, 120),
			CFrame = CFrame.new(side * 5, 85, -320),
			Color = Color3.fromRGB(255, 200, 50),
			Material = Enum.Material.Neon,
			Parent = stage,
		})

		local vipGate = self:CreatePart({
			Name = "VIPGate",
			Size = Vector3.new(3, 7, 2),
			CFrame = CFrame.new(side * 8, 85, -280),
			Color = Color3.fromRGB(255, 215, 0),
			Material = Enum.Material.Neon,
			Parent = stage,
		})
		CollectionService:AddTag(vipGate, Constants.TAG_VIP_GATE)
	end

	local queueGate = self:CreatePart({
		Name = "QueueGate",
		Size = Vector3.new(6, 8, 2),
		CFrame = CFrame.new(0, 85, -375),
		Color = Color3.fromRGB(255, 50, 50),
		Material = Enum.Material.Neon,
		Transparency = 0.5,
		Parent = stage,
	})
	CollectionService:AddTag(queueGate, "QueueGate")

	local sign = self:CreatePart({
		Name = "QueueSign",
		Size = Vector3.new(8, 3, 1),
		CFrame = CFrame.new(0, 92, -260),
		Color = Color3.fromRGB(255, 80, 80),
		Material = Enum.Material.Neon,
		Parent = stage,
	})
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.new(0, 200, 0, 60)
	bb.StudsOffset = Vector3.new(0, 2, 0)
	bb.Parent = sign
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.BackgroundTransparency = 1
	lbl.Text = "FILE D'ATTENTE\n3 MIN (VIP: 30s)"
	lbl.TextColor3 = Color3.new(1, 1, 1)
	lbl.TextScaled = true
	lbl.Font = Enum.Font.GothamBold
	lbl.Parent = bb
end

function MapBuilder:BuildAerialMaze(map: Folder)
	local stage = Instance.new("Folder")
	stage.Name = "Stage3_AerialMaze"
	stage.Parent = map

	local positions = {
		{ pos = Vector3.new(0, 105, -420), move = false },
		{ pos = Vector3.new(20, 115, -440), move = true, axis = "X", amp = 12, speed = 1.5 },
		{ pos = Vector3.new(-15, 125, -460), move = true, axis = "Z", amp = 10, speed = 2 },
		{ pos = Vector3.new(30, 135, -480), move = true, axis = "Y", amp = 8, speed = 1.8 },
		{ pos = Vector3.new(0, 145, -500), move = false },
		{ pos = Vector3.new(-25, 155, -530), move = true, axis = "X", amp = 15, speed = 2.2 },
		{ pos = Vector3.new(10, 160, -560), move = false },
	}

	for i, data in positions do
		local platform = self:CreatePart({
			Name = "AerialPlatform_" .. i,
			Size = Vector3.new(8, 1, 8),
			CFrame = CFrame.new(data.pos),
			Color = Color3.fromRGB(80, 180, 255),
			Material = Enum.Material.Neon,
			Parent = stage,
		})

		if data.move then
			platform:SetAttribute("IsMovingPlatform", true)
			platform:SetAttribute("MoveAxis", data.axis or "X")
			platform:SetAttribute("MoveAmplitude", data.amp or 10)
			platform:SetAttribute("MoveSpeed", data.speed or 2)
			CollectionService:AddTag(platform, Constants.TAG_MOVING_PLATFORM)
		end
	end

	local fan = self:CreatePart({
		Name = "Fan",
		Size = Vector3.new(10, 1, 10),
		CFrame = CFrame.new(40, 130, -480),
		Color = Color3.fromRGB(200, 200, 200),
		Material = Enum.Material.Metal,
		CanCollide = false,
		Transparency = 0.5,
		Parent = stage,
	})

	local fanForce = Instance.new("VectorForce")
	fanForce.Force = Vector3.new(-5000, 0, 0)
	fanForce.RelativeTo = Enum.ActuatorRelativeTo.World
	fanForce.Attachment0 = Instance.new("Attachment")
	fanForce.Attachment0.Parent = fan
	fanForce.Parent = fan
end

function MapBuilder:BuildSummit(map: Folder)
	local stage = Instance.new("Folder")
	stage.Name = "Stage4_Summit"
	stage.Parent = map

	self:CreatePart({
		Name = "SummitPlatform",
		Size = Vector3.new(20, 2, 20),
		CFrame = CFrame.new(0, 172, -600),
		Color = Color3.fromRGB(255, 215, 0),
		Material = Enum.Material.Marble,
		Parent = stage,
	})

	local crown = self:CreatePart({
		Name = "Crown",
		Size = Vector3.new(4, 4, 4),
		CFrame = CFrame.new(0, 178, -600),
		Color = Color3.fromRGB(255, 200, 0),
		Material = Enum.Material.Neon,
		Parent = stage,
	})
	crown.Shape = Enum.PartType.Ball

	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.new(0, 250, 0, 80)
	bb.StudsOffset = Vector3.new(0, 6, 0)
	bb.Parent = crown
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.BackgroundTransparency = 1
	lbl.Text = "SOMMET\nToboggan →"
	lbl.TextColor3 = Color3.new(1, 1, 1)
	lbl.TextScaled = true
	lbl.Font = Enum.Font.GothamBold
	lbl.Parent = bb
end

function MapBuilder:BuildSlide(map: Folder)
	local stage = Instance.new("Folder")
	stage.Name = "Stage5_Slide"
	stage.Parent = map

	local slideStart = CFrame.new(0, 183, -635)
	local slideEnd = CFrame.new(0, 3, -780)

	for i = 0, 8 do
		local t = i / 8
		local pos = slideStart.Position:Lerp(slideEnd.Position, t)
		local part = self:CreatePart({
			Name = "SlideSegment_" .. i,
			Size = Vector3.new(10, 1, 20),
			CFrame = CFrame.new(pos) * CFrame.Angles(math.rad(25), 0, 0),
			Color = Color3.fromHSV(t * 0.8, 0.9, 1),
			Material = Enum.Material.Neon,
			Parent = stage,
		})
		part.CustomPhysicalProperties = PhysicalProperties.new(0.3, 0.1, 0, 1, 1)

		local pe = Instance.new("ParticleEmitter")
		pe.Color = ColorSequence.new(part.Color)
		pe.Size = NumberSequence.new(0.5, 0)
		pe.Lifetime = NumberRange.new(0.3, 0.6)
		pe.Rate = 30
		pe.Speed = NumberRange.new(5, 10)
		pe.Parent = part
	end

	local launchPad = self:CreatePart({
		Name = "SlideLaunch",
		Size = Vector3.new(8, 1, 8),
		CFrame = CFrame.new(0, 184, -632),
		Color = Color3.fromRGB(255, 255, 255),
		Material = Enum.Material.Neon,
		Parent = stage,
	})
	launchPad.CustomPhysicalProperties = PhysicalProperties.new(0.2, 0, 0, 1, 1)

	local rewardZone = self:CreatePart({
		Name = "SlideRewardZone",
		Size = Vector3.new(15, 10, 15),
		CFrame = CFrame.new(0, 3, -790),
		Transparency = 1,
		CanCollide = false,
		Parent = stage,
	})
	CollectionService:AddTag(rewardZone, Constants.TAG_SLIDE_TRIGGER)
end

function MapBuilder:BuildCheckpoints(map: Folder)
	local folder = Instance.new("Folder")
	folder.Name = "Checkpoints"
	folder.Parent = map

	for _, cp in StageConfig.Checkpoints do
		local part = self:CreatePart({
			Name = cp.Id,
			Size = Vector3.new(6, 1, 6),
			CFrame = CFrame.new(cp.Position),
			Color = Color3.fromRGB(80, 255, 120),
			Material = Enum.Material.Neon,
			Transparency = 0.4,
			CanCollide = true,
			Parent = folder,
		})
		part:SetAttribute("CheckpointId", cp.Id)
		part:SetAttribute("StageId", cp.StageId)
		CollectionService:AddTag(part, Constants.TAG_CHECKPOINT)

		local light = Instance.new("PointLight")
		light.Color = Color3.fromRGB(80, 255, 120)
		light.Brightness = 1
		light.Range = 12
		light.Parent = part
	end
end

function MapBuilder:BuildKillZones(map: Folder)
	local folder = Instance.new("Folder")
	folder.Name = "KillZones"
	folder.Parent = map

	local zones = {
		{ pos = Vector3.new(0, -10, -120), size = Vector3.new(200, 5, 400) },
		{ pos = Vector3.new(0, 50, -120), size = Vector3.new(80, 5, 300) },
		{ pos = Vector3.new(0, 70, -320), size = Vector3.new(30, 5, 150) },
		{ pos = Vector3.new(0, 90, -480), size = Vector3.new(100, 5, 200) },
	}

	for i, zone in zones do
		local part = self:CreatePart({
			Name = "KillZone_" .. i,
			Size = zone.size,
			CFrame = CFrame.new(zone.pos),
			Color = Color3.fromRGB(255, 0, 0),
			Transparency = 1,
			CanCollide = false,
			Parent = folder,
		})
		CollectionService:AddTag(part, Constants.TAG_KILL_ZONE)
	end
end

return MapBuilder
