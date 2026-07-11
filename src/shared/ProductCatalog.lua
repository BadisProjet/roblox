--!strict
--[[
	Splash & Dash — Catalogue produits (remplacer les IDs par ceux du Creator Dashboard)
	https://create.roblox.com/dashboard/creations → Monetization → Dev Products / Passes
]]

local ProductCatalog = {}

-- Developer Products — prix calibrés pour achats impulsifs (9–99 R$)
ProductCatalog.DevProducts = {
	HelicopterSkip = {
		Id = 0,
		Name = "Billet Hélicoptère",
		Description = "Skip instantané de l'étape en cours",
		PriceRobux = 49,
	},
	OilBucket = {
		Id = 0,
		Name = "Seau d'Huile",
		Description = "Sol glissant 10s autour de toi",
		PriceRobux = 15,
	},
	Taser = {
		Id = 0,
		Name = "Taser Ciblé",
		Description = "Paralyse un joueur 3 secondes",
		PriceRobux = 25,
	},
	MeteorShower = {
		Id = 0,
		Name = "Pluie de Météorites",
		Description = "Chaos serveur 20 secondes",
		PriceRobux = 35,
	},
	FogOfWar = {
		Id = 0,
		Name = "Brouillard de Guerre",
		Description = "Aveugle une zone 15 secondes",
		PriceRobux = 19,
	},
	TeleportToFriend = {
		Id = 0,
		Name = "Téléporteur Ami",
		Description = "TP sur un joueur ciblé (T)",
		PriceRobux = 29,
	},
	EgoShield = {
		Id = 0,
		Name = "Bouclier Égo",
		Description = "Immunité chute 1 fois (30s)",
		PriceRobux = 39,
	},
	LuckBoost = {
		Id = 0,
		Name = "Luck Boost",
		Description = "Plateformes stables 60s pour toi",
		PriceRobux = 15,
	},
	SecondChance = {
		Id = 0,
		Name = "Seconde Chance",
		Description = "Respawn au dernier checkpoint",
		PriceRobux = 79,
	},
	RevengeToken = {
		Id = 0,
		Name = "Token Vengeance",
		Description = "Taser + push sur ton agresseur",
		PriceRobux = 59,
	},
	ChaosMode = {
		Id = 0,
		Name = "Mode Chaos",
		Description = "3 effets aléatoires sur le serveur",
		PriceRobux = 99,
	},
}

-- Gamepasses — revenus passifs
ProductCatalog.Gamepasses = {
	VIPSkipQueue = {
		Id = 0,
		Name = "Coupe-File VIP",
		Description = "File 30s + porte dorée",
		PriceRobux = 199,
	},
	AntiGravityBoots = {
		Id = 0,
		Name = "Bottes Anti-Gravité",
		Description = "Saut x1.5 permanent",
		PriceRobux = 149,
	},
	BoxingGlove = {
		Id = 0,
		Name = "Gant de Boxe",
		Description = "Push illimité x2 force",
		PriceRobux = 299,
	},
	DoubleSlideReward = {
		Id = 0,
		Name = "Double Récompense",
		Description = "x2 pièces au toboggan",
		PriceRobux = 349,
	},
	TrollImmunity = {
		Id = 0,
		Name = "Immunité Troll",
		Description = "Résiste aux produits ennemis",
		PriceRobux = 399,
	},
	Spotlight = {
		Id = 0,
		Name = "Spotlight Légende",
		Description = "Pseudo néon + Mur des Légendes",
		PriceRobux = 249,
	},
}

ProductCatalog.ProductIdToKey = {} :: { [number]: string }
ProductCatalog.GamepassIdToKey = {} :: { [number]: string }

for key, product in ProductCatalog.DevProducts do
	if product.Id > 0 then
		ProductCatalog.ProductIdToKey[product.Id] = key
	end
end

for key, pass in ProductCatalog.Gamepasses do
	if pass.Id > 0 then
		ProductCatalog.GamepassIdToKey[pass.Id] = key
	end
end

return ProductCatalog
