# Splash & Dash

Jeu Roblox **Social Stress Obby / Troll** — monétisation Dev Products, map auto-générée, ragdoll, skip pop-up, stress social.

## Démarrage rapide (5 min)

```bash
# Option A — script automatique
chmod +x scripts/build.sh && ./scripts/build.sh
# → Ouvre SplashAndDash.rbxlx dans Studio

# Option B — live sync
aftman install   # ou installe Rojo manuellement
rojo serve       # Studio → plugin Rojo → Connect → Play
```

**Studio :** Game Settings → Security → **Enable Studio Access to API Services**

Les achats avec `Id = 0` sont **gratuits en Studio** pour tester tout le jeu sans Robux.

---

## Checklist publication (à faire sur Roblox)

### 1. Créer les Dev Products

Creator Dashboard → ton jeu → **Monetization** → **Developer Products** → Create:

| Nom exact | Prix R$ | Clé dans `ProductCatalog.lua` |
|-----------|---------|--------------------------------|
| Billet Hélicoptère | 49 | `HelicopterSkip` |
| Seau d'Huile | 15 | `OilBucket` |
| Taser Ciblé | 25 | `Taser` |
| Pluie de Météorites | 35 | `MeteorShower` |
| Brouillard de Guerre | 19 | `FogOfWar` |
| Téléporteur Ami | 29 | `TeleportToFriend` |
| Bouclier Égo | 39 | `EgoShield` |
| Luck Boost | 15 | `LuckBoost` |
| Seconde Chance | 79 | `SecondChance` |
| Token Vengeance | 59 | `RevengeToken` |
| Mode Chaos | 99 | `ChaosMode` |

Copie chaque **Product ID** (nombre) dans `src/shared/ProductCatalog.lua`.

### 2. Créer les Gamepasses

**Monetization** → **Passes** → Create:

| Nom | Prix R$ | Clé |
|-----|---------|-----|
| Coupe-File VIP | 199 | `VIPSkipQueue` |
| Bottes Anti-Gravité | 149 | `AntiGravityBoots` |
| Gant de Boxe | 299 | `BoxingGlove` |
| Double Récompense | 349 | `DoubleSlideReward` |
| Immunité Troll | 399 | `TrollImmunity` |
| Spotlight Légende | 249 | `Spotlight` |

### 3. Publier

```bash
./scripts/build.sh
# Studio → File → Open SplashAndDash.rbxlx
# File → Publish to Roblox
```

### 4. Activer les achats

Game Settings → **Monetization** → vérifier que les passes/products sont liés à la place publiée.

---

## Contrôles

| Touche | Action |
|--------|--------|
| **E** | Pousser (cooldown 5 min / illimité avec Gant) |
| **T** | Cibler joueur (taser, TP, brouillard) |
| **SHOP** | Boutique complète |

## Boucle de gameplay

1. **Ascension** — glissant, plateformes tremblantes, faux checkpoint
2. **File d'attente** — 3 min (15s en Studio), barrière physique
3. **Labyrinthe aérien** — plateformes mobiles + ventilateur
4. **Sommet** — zone victoire
5. **Toboggan néon** — +250 pièces, retour au spawn

## Systèmes monétisation

- **Skip pop-up** à la chute (prix dynamique +20% si refus)
- **Pack Rage** après 5 chutes consécutives (-20%)
- **Mur de la Honte** + chuchotements sociaux
- **ProcessReceipt** central dans `MonetizationService.lua`

## Architecture

```
src/shared/     Constants, ProductCatalog, StageConfig, Remotes
src/server/     Main, MapBuilder, 11 Services
src/client/     7 Controllers, 2 Modules
scripts/        build.sh → SplashAndDash.rbxlx
```

## Thumbnail / TikTok

Filme : chute ragdoll → pop-up skip → push en chaîne → file d'attente → toboggan néon.
