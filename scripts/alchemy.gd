extends RefCounted
class_name Alchemy

# ============================================================
# alchemy.gd
# Recettes de l'atelier d'alchimie : transforme des ingrédients (voir
# IngredientCatalog) en potions (voir PotionCatalog). Une recette est
# un Dictionary {id d'ingrédient: quantité}.
#
# RÈGLE : seules les potions "functional" (soin / mana) ayant un prix sont
# fabricables.
# Une recette coûte une Fiole + assez d'Herbes (soin) ou de Cristaux
# (mana) pour valoir ~RECIPE_VALUE_RATIO du prix de la potion — fabriquer
# revient donc moins cher qu'acheter, au prix d'un détour par l'atelier.
# Ajuste RECIPE_VALUE_RATIO pour rééquilibrer d'un coup toutes les recettes.
# ============================================================

const RECIPE_VALUE_RATIO := 0.4

# Liste des potions fabricables : [{"data": dictionnaire du catalogue,
# "recipe": {id: quantité}}, ...], dans l'ordre du catalogue.
static func craftable_potions() -> Array:
	var result: Array = []
	for data in PotionCatalog.get_all():
		if not data.get("functional", false):
			continue
		# Prix 0 dans le catalogue = potion non commercialisable (butin,
		# objet spécial) : pas de recette.
		if data.get("price", 0) <= 0:
			continue
		result.append({"data": data, "recipe": recipe_for(data)})
	return result

static func recipe_for(potion_data: Dictionary) -> Dictionary:
	var main_id = "cristal" if potion_data.has("mana_amount") else "herbe"
	var flask_price = IngredientCatalog.get_data("fiole").get("price", 3)
	var main_price = IngredientCatalog.get_data(main_id).get("price", 4)

	var budget = potion_data.get("price", 0) * RECIPE_VALUE_RATIO
	var main_count = max(1, int(round((budget - flask_price) / float(main_price))))

	return {"fiole": 1, main_id: main_count}

# Texte lisible d'une recette ("Fiole vide x1, Herbe médicinale x2").
static func recipe_text(recipe: Dictionary) -> String:
	var parts: Array = []
	for id in recipe.keys():
		parts.append("%s x%d" % [IngredientCatalog.name_of(id), recipe[id]])
	return ", ".join(parts)

# Coût total d'une recette au prix de l'alchimiste (information).
static func recipe_cost(recipe: Dictionary) -> int:
	var total := 0
	for id in recipe.keys():
		total += IngredientCatalog.get_data(id).get("price", 0) * recipe[id]
	return total
