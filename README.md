# Splash & Dash

Jeu Roblox **Social Stress Obby / Troll** — monétisation par Developer Products, génération de map au runtime, ragdoll, skip pop-up et systèmes troll complets.

## Prérequis

- [Roblox Studio](https://create.roblox.com/)
- [Rojo 7](https://rojo.space/) (via Aftman recommandé)
- Compte Creator Roblox avec accès aux Dev Products / Gamepasses

## Installation rapide

```bash
# 1. Installer les outils (Aftman)
aftman install

# 2. (Optionnel) Dépendances Wally
wally install

# 3. Lancer Rojo
rojo serve
```

Dans Roblox Studio : plugin **Rojo** → **Connect** (port 34872 par défaut).

## Test en Studio

1. Ouvrir une place vide (Baseplate suffit — la map est générée automatiquement)
2. Connecter Rojo
3. **Play** (F5)
4. Activer **Game Settings → Security → Enable Studio Access to API Services** pour DataStore
5. Les Dev Products avec `Id = 0` sont **gratuits en Studio** (skip, taser, etc.)

## Configuration monétisation (production)

Éditer `src/shared/ProductCatalog.lua` et remplacer tous les `Id = 0` par les vrais IDs depuis le [Creator Dashboard](https://create.roblox.com/dashboard/creations) :

| Produit | Clé | Prix suggéré |
|---------|-----|--------------|
| Billet Hélicoptère | `HelicopterSkip` | 49 R$ |
| Seau d'Huile | `OilBucket` | 15 R$ |
| Taser Ciblé | `Taser` | 25 R$ |
| Pluie de Météorites | `MeteorShower` | 35 R$ |
| Seconde Chance | `SecondChance` | 79 R$ |
| Token Vengeance | `RevengeToken` | 59 R$ |
| Mode Chaos | `ChaosMode` | 99 R$ |
| Coupe-File VIP | `VIPSkipQueue` | 199 R$ |
| Bottes Anti-Gravité | `AntiGravityBoots` | 149 R$ |
| Gant de Boxe | `BoxingGlove` | 299 R$ |
| Double Récompense | `DoubleSlideReward` | 349 R$ |
| Immunité Troll | `TrollImmunity` | 399 R$ |

## Contrôles

| Touche | Action |
|--------|--------|
| **E** | Pousser un joueur (cooldown 5 min gratuit, illimité avec Gant de Boxe) |
| **T** | Cibler un joueur pour le Taser (puis acheter dans le Shop) |
| **SHOP** (HUD) | Ouvrir la boutique |

## Architecture

```
src/
├── shared/          → ReplicatedStorage.Shared
│   ├── Constants.lua
│   ├── ProductCatalog.lua
│   ├── StageConfig.lua
│   ├── Remotes.lua
│   └── Util.lua
├── server/          → ServerScriptService
│   ├── Main.server.lua
│   ├── Modules/MapBuilder.lua
│   └── Services/    (Data, Stage, Fall, Ragdoll, Monetization, Troll, VIP, Event, Reward, AntiExploit)
└── client/          → StarterPlayerScripts
    ├── ClientMain.client.lua
    ├── Controllers/ (UI, SkipPopup, Camera, Shop, Stage, Input)
    └── Modules/     (CameraEffects, SoundManager)
```

## Boucle de gameplay

1. **Ascension** — chemin glissant, chutes fréquentes → pop-up skip
2. **File d'attente** — 3 min (30s VIP), barrière physique
3. **Labyrinthe aérien** — plateformes mobiles
4. **Sommet** — zone récompense
5. **Toboggan** — +250 pièces (×2 avec gamepass), retour au début

## Systèmes clés

- **Skip Pop-up** : déclenché après chute si sévérité ≥ 0.35 et temps ≥ 30s sur l'étape
- **ProcessReceipt** : handler central dans `MonetizationService.lua`
- **Ragdoll** : activé à chaque chute + impulsion aléatoire (clips TikTok)
- **DataStore** : persistance coins, chutes, checkpoints

## Publication

1. Configurer tous les Product IDs
2. `rojo build -o SplashAndDash.rbxlx`
3. Ouvrir le fichier dans Studio, publier sur Roblox
4. Activer les achats dans Game Settings

## Licence

Projet privé — usage commercial Roblox autorisé par le propriétaire.
