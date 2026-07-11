--!strict
--[[
	Splash & Dash — Bootstrap client
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = require(ReplicatedStorage.Shared.Remotes)

local UIController = require(script.Parent.Controllers.UIController)
local SkipPopupController = require(script.Parent.Controllers.SkipPopupController)
local FallCameraController = require(script.Parent.Controllers.FallCameraController)
local ShopController = require(script.Parent.Controllers.ShopController)
local StageUIController = require(script.Parent.Controllers.StageUIController)
local InputController = require(script.Parent.Controllers.InputController)
local SocialStressController = require(script.Parent.Controllers.SocialStressController)
local SoundManager = require(script.Parent.Modules.SoundManager)

print("[Splash & Dash] Démarrage client...")

Remotes.WaitForClient()

UIController:Init()
SoundManager:Init()
SkipPopupController:Init()
FallCameraController:Init()
ShopController:Init()
StageUIController:Init()
InputController:Init()
SocialStressController:Init()

print("[Splash & Dash] Client prêt")
