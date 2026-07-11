--!strict
--[[
	Splash & Dash — Configuration des étapes et checkpoints
]]

local StageConfig = {}

export type CheckpointDef = {
	Id: string,
	StageId: string,
	Position: Vector3,
	IsStageStart: boolean?,
	IsStageEnd: boolean?,
}

export type StageDef = {
	Id: string,
	DisplayName: string,
	Order: number,
	Description: string,
}

StageConfig.Stages = {
	{
		Id = "Ascension",
		DisplayName = "La Rambarde Rouillée",
		Order = 1,
		Description = "Chemin étroit et glissant — une chute et c'est reparti au début",
	},
	{
		Id = "Queue",
		DisplayName = "La File d'Attente",
		Order = 2,
		Description = "Patience… ou paye pour passer devant",
	},
	{
		Id = "AerialMaze",
		DisplayName = "Labyrinthe Aérien",
		Order = 3,
		Description = "Plateformes mobiles en haute altitude",
	},
	{
		Id = "Summit",
		DisplayName = "Le Sommet",
		Order = 4,
		Description = "Tu y es presque…",
	},
	{
		Id = "Slide",
		DisplayName = "Toboggan de la Gloire",
		Order = 5,
		Description = "Récompense ultime — vitesse et pièces",
	},
} :: { StageDef }

-- Positions relatives au MapBuilder origin (0, 0, 0)
StageConfig.Checkpoints = {
	{ Id = "Ascension_Start", StageId = "Ascension", Position = Vector3.new(0, 5, 0), IsStageStart = true },
	{ Id = "Ascension_Mid", StageId = "Ascension", Position = Vector3.new(0, 45, -120) },
	{ Id = "Ascension_End", StageId = "Ascension", Position = Vector3.new(0, 80, -240), IsStageEnd = true },

	{ Id = "Queue_Start", StageId = "Queue", Position = Vector3.new(0, 82, -260), IsStageStart = true },
	{ Id = "Queue_End", StageId = "Queue", Position = Vector3.new(0, 82, -380), IsStageEnd = true },

	{ Id = "Aerial_Start", StageId = "AerialMaze", Position = Vector3.new(0, 100, -400), IsStageStart = true },
	{ Id = "Aerial_Mid", StageId = "AerialMaze", Position = Vector3.new(40, 130, -480) },
	{ Id = "Aerial_End", StageId = "AerialMaze", Position = Vector3.new(0, 160, -560), IsStageEnd = true },

	{ Id = "Summit_Start", StageId = "Summit", Position = Vector3.new(0, 165, -580), IsStageStart = true },
	{ Id = "Summit_End", StageId = "Summit", Position = Vector3.new(0, 180, -620), IsStageEnd = true },

	{ Id = "Slide_Start", StageId = "Slide", Position = Vector3.new(0, 185, -640), IsStageStart = true },
	{ Id = "Slide_End", StageId = "Slide", Position = Vector3.new(0, 5, -800), IsStageEnd = true },
} :: { CheckpointDef }

function StageConfig.GetStageById(stageId: string): StageDef?
	for _, stage in StageConfig.Stages do
		if stage.Id == stageId then
			return stage
		end
	end
	return nil
end

function StageConfig.GetCheckpointsForStage(stageId: string): { CheckpointDef }
	local result = {}
	for _, cp in StageConfig.Checkpoints do
		if cp.StageId == stageId then
			table.insert(result, cp)
		end
	end
	table.sort(result, function(a, b)
		return a.Position.Z > b.Position.Z
	end)
	return result
end

function StageConfig.GetNextStageId(currentStageId: string): string?
	local order = 0
	for _, stage in StageConfig.Stages do
		if stage.Id == currentStageId then
			order = stage.Order
			break
		end
	end
	for _, stage in StageConfig.Stages do
		if stage.Order == order + 1 then
			return stage.Id
		end
	end
	return nil
end

function StageConfig.GetCheckpointById(checkpointId: string): CheckpointDef?
	for _, cp in StageConfig.Checkpoints do
		if cp.Id == checkpointId then
			return cp
		end
	end
	return nil
end

function StageConfig.GetFirstCheckpointOfStage(stageId: string): CheckpointDef?
	local cps = StageConfig.GetCheckpointsForStage(stageId)
	for _, cp in cps do
		if cp.IsStageStart then
			return cp
		end
	end
	return cps[1]
end

function StageConfig.GetNextCheckpoint(checkpointId: string): CheckpointDef?
	local current = StageConfig.GetCheckpointById(checkpointId)
	if not current then
		return nil
	end

	local stageCheckpoints = StageConfig.GetCheckpointsForStage(current.StageId)
	for i, cp in stageCheckpoints do
		if cp.Id == checkpointId and stageCheckpoints[i + 1] then
			return stageCheckpoints[i + 1]
		end
	end

	local nextStageId = StageConfig.GetNextStageId(current.StageId)
	if nextStageId then
		return StageConfig.GetFirstCheckpointOfStage(nextStageId)
	end

	return nil
end

return StageConfig
