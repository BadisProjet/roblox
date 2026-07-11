--!strict
--[[
	Splash & Dash — Catalogue produits (remplacer les IDs par ceux du Creator Dashboard)
	https://create.roblox.com/dashboard/creations
]]

local ProductCatalog = {}

-- Developer Products (achats répétables)
ProductCatalog.DevProducts = {
	HelicopterSkip = {
		Id = 0, -- Remplacer: Billet Hélicoptère
		Name = "Billet Hélicoptère",
		Description = "Skip instantané de l'étape en cours",
		PriceRobux = 49,
	},
	OilBucket = {
		Id = 0, -- Remplacer: Seau d'Huile
		Name = "Seau d'Huile",
		Description = "Rend le sol glissant pendant 10 secondes",
		PriceRobux = 15,
	},
	Taser = {
		Id = 0, -- Remplacer: Taser Ciblé
		Name = "Taser Ciblé",
		Description = "Paralyse un joueur pendant 3 secondes",
		PriceRobux = 25,
	},
	MeteorShower = {
		Id = 0, -- Remplacer: Pluie de Météorites
		Name = "Pluie de Météorites",
		Description = "Chaos sur tout le serveur pendant 20 secondes",
		PriceRobux = 35,
	},
	SecondChance = {
		Id = 0, -- Remplacer: Seconde Chance
		Name = "Seconde Chance",
		Description = "Respawn au dernier checkpoint au lieu du début",
		PriceRobux = 79,
	},
	RevengeToken = {
		Id = 0, -- Remplacer: Token Vengeance
		Name = "Token Vengeance",
		Description = "Taser + poussée sur votre agresseur",
		PriceRobux = 59,
	},
	ChaosMode = {
		Id = 0, -- Remplacer: Mode Chaos
		Name = "Mode Chaos",
		Description = "Active 3 effets aléatoires sur le serveur",
		PriceRobux = 99,
	},
}

-- Gamepasses (achats permanents)
ProductCatalog.Gamepasses = {
	VIPSkipQueue = {
		Id = 0, -- Remplacer: Coupe-File VIP
		Name = "Coupe-File VIP",
		Description = "Attente réduite à 30s dans la file",
		PriceRobux = 199,
	},
	AntiGravityBoots = {
		Id = 0, -- Remplacer: Bottes Anti-Gravité
		Name = "Bottes Anti-Gravité",
		Description = "Saut x1.5 permanent",
		PriceRobux = 149,
	},
	BoxingGlove = {
		Id = 0, -- Remplacer: Gant de Boxe
		Name = "Gant de Boxe",
		Description = "Pousse les autres joueurs à volonté",
		PriceRobux = 299,
	},
	DoubleSlideReward = {
		Id = 0, -- Remplacer: Double Récompense
		Name = "Double Récompense Toboggan",
		Description = "x2 pièces au toboggan",
		PriceRobux = 349,
	},
	TrollImmunity = {
		Id = 0, -- Remplacer: Immunité Troll
		Name = "Immunité Troll",
		Description = "Résiste aux produits des autres joueurs",
		PriceRobux = 399,
	},
}

-- Lookup rapide ProductId -> handler key
ProductCatalog.ProductIdToKey = {} :: { [number]: string }

for key, product in ProductCatalog.DevProducts do
	if product.Id > 0 then
		ProductCatalog.ProductIdToKey[product.Id] = key
	end
end

ProductCatalog.GamepassIdToKey = {} :: { [number]: string }

for key, pass in ProductCatalog.Gamepasses do
	if pass.Id > 0 then
		ProductCatalog.GamepassIdToKey[pass.Id] = key
	end
end

return ProductCatalog
