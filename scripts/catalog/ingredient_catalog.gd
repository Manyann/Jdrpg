extends RefCounted
class_name IngredientCatalog

# ============================================================
# ingredient_catalog.gd
# Ingrédients vendus par l'alchimiste et consommés par les recettes
# (voir alchemy.gd). Chaque ingrédient : id (clé stable utilisée dans
# WorldManager.party_ingredients et dans les recettes), name, price (Or).
# ============================================================

const ITEMS: Array = [
	{"id": "fiole", "name": "Fiole vide", "price": 3},
	{"id": "herbe", "name": "Herbe médicinale", "price": 4},
	{"id": "cristal", "name": "Cristal de mana", "price": 6},
]

static func get_all() -> Array:
	return ITEMS

static func get_data(id: String) -> Dictionary:
	for item in ITEMS:
		if item["id"] == id:
			return item
	return {}

static func name_of(id: String) -> String:
	return get_data(id).get("name", id)


# ------------------------------------------------------------
# Butin de combat
# ------------------------------------------------------------
# Chances (en %) qu'UN ennemi vaincu lâche chaque ingrédient. Un ennemi
# absent de DROPS utilise DEFAULT_DROPS. Les quantités lâchées sont
# tirées entre 1 et max_amount (par défaut 1).
const DEFAULT_DROPS: Dictionary = {"herbe": 35, "fiole": 25, "cristal": 10}

const DROPS: Dictionary = {
	"Orc": {"herbe": 45, "fiole": 30, "cristal": 8},
}

static func drop_table_for(enemy_name: String) -> Dictionary:
	return DROPS.get(enemy_name, DEFAULT_DROPS)

# Tire le butin d'ingrédients pour une liste de noms d'ennemis vaincus.
# Renvoie {id_ingrédient: quantité}. `bonus_percent` s'ajoute à chaque
# chance (ex. bonus de métier).
static func roll_loot(enemy_names: Array, bonus_percent: int = 0) -> Dictionary:
	var loot: Dictionary = {}
	for enemy_name in enemy_names:
		var table = drop_table_for(str(enemy_name))
		for id in table.keys():
			if randi() % 100 < int(table[id]) + bonus_percent:
				loot[id] = loot.get(id, 0) + 1
	return loot

# Texte lisible : "2x Herbe médicinale, 1x Fiole vide".
static func loot_text(loot: Dictionary) -> String:
	var parts: Array = []
	for id in loot.keys():
		parts.append("%dx %s" % [loot[id], name_of(id)])
	return ", ".join(parts)
