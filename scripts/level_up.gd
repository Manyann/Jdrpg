extends RefCounted
class_name LevelUp

# ============================================================
# level_up.gd — Règles de MONTÉE DE NIVEAU du monde ouvert (niveaux 1 à 10).
# Données et tirages seulement ; l'état du personnage est dans WorldManager
# (party_*), qui applique ces règles dans add_experience() et expose les
# choix du joueur (augmenter une caractéristique, attaque/parade, métier).
#
# Par défaut, chaque niveau gagné donne :
#   - 1D de vie (DEFAULT_HP_DIE faces), sauf règle de race (RACE_HP_GAIN) ;
#   - niveaux 2-5-8  : +1 à une caractéristique au choix ;
#   - niveaux 3-6-9  : +1 en attaque OU en parade ;
#   - niveaux 4-7-10 : un nouveau métier de l'arbre (choix reporté tant
#     qu'il n'est pas fait : les caractéristiques peuvent manquer d'abord) ;
#   - niveaux 3-6    : +1 point de destin (leur emploi viendra plus tard).
# ============================================================

const MAX_LEVEL: int = 10

const STAT_LEVELS: Array = [2, 5, 8]
const COMBAT_LEVELS: Array = [3, 6, 9]
const METIER_TIERS: Array = [1, 4, 7, 10]   # 1 = métier de base, choisi à la création
const DESTIN_LEVELS: Array = [3, 6]

## Dé de vie par défaut (1D6) — PROVISOIRE : « 1D » n'est pas précisé.
const DEFAULT_HP_DIE: int = 6

## Gain de PV par niveau propre à une race (remplace 1D) : "dice" = faces des
## dés lancés, "flat" = bonus fixe. Tiré des special_traits de la race
## (« 1D+3EV au level up », « 1D6 +1D4EV », « +1D4EV »).
const RACE_HP_GAIN: Dictionary = {
	"Ogre": {"dice": [6], "flat": 3},
	"Walkyrie": {"dice": [6], "flat": 3},
	"Centaure": {"dice": [6, 4], "flat": 0},
	"Hobbit": {"dice": [4], "flat": 0},
}

## +1 automatique à une caractéristique à certains niveaux, par race
## (« +1CHA niveau 2 et 3 » des elfes, « +1 COU tous les 2 niveaux » du Hobbit).
const RACE_LEVEL_STAT: Dictionary = {
	"Haut Elfe": {2: "charisme", 3: "charisme"},
	"Elfe Sylvain": {2: "charisme", 3: "charisme"},
	"Elfe Noir": {2: "charisme", 3: "charisme"},
	"Demi Elfe": {2: "charisme"},
	"Hobbit": {2: "courage", 4: "courage", 6: "courage", 8: "courage", 10: "courage"},
}

## Points de destin de départ propres à une race (Hobbit : « minimum 1 »).
const RACE_START_DESTIN: Dictionary = {"Hobbit": 1}

static func stat_points_at(level: int) -> int:
	return 1 if STAT_LEVELS.has(level) else 0

static func combat_points_at(level: int) -> int:
	return 1 if COMBAT_LEVELS.has(level) else 0

static func destin_points_at(level: int) -> int:
	return 1 if DESTIN_LEVELS.has(level) else 0

static func start_destin(race_name: String) -> int:
	return int(RACE_START_DESTIN.get(race_name, 0))

# Palier de métier (4, 7 ou 10) atteint exactement à ce niveau, sinon 0.
static func metier_tier_at(level: int) -> int:
	return level if level in [4, 7, 10] else 0

# Tire le gain de PV d'un niveau pour cette race : {"hp": int, "text": "1D6 → 4"}.
static func roll_hp_gain(race_name: String, rng: RandomNumberGenerator) -> Dictionary:
	var rule: Dictionary = RACE_HP_GAIN.get(race_name, {"dice": [DEFAULT_HP_DIE], "flat": 0})
	var total: int = int(rule.get("flat", 0))
	var parts: Array = []
	for faces in rule["dice"]:
		total += rng.randi_range(1, int(faces))
		parts.append("1D%d" % int(faces))
	var label: String = " + ".join(parts)
	if int(rule.get("flat", 0)) != 0:
		label += " %+d" % int(rule["flat"])
	return {"hp": total, "text": "%s → %d" % [label, total]}

# Caractéristique gagnée automatiquement par la race en atteignant ce niveau ("" si aucune).
static func race_stat_at(race_name: String, level: int) -> String:
	return str(RACE_LEVEL_STAT.get(race_name, {}).get(level, ""))
