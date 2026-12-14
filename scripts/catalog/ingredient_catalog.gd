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
