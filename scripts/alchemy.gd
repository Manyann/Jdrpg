extends RefCounted
class_name Alchemy

# ============================================================
# alchemy.gd
# Recettes de l'atelier d'alchimie : transforme des ingrédients (voir
# IngredientCatalog) en potions (voir PotionCatalog). Une recette est
# un Dictionary {id d'ingrédient: quantité}.
#
# RÈGLE : seules les potions "functional" (soin / mana) ayant un prix sont
# fabricables, et seulement si au moins un ingrédient les cite dans sa
# liste "uses" (voir IngredientCatalog.recipe_for_result). Une recette
# demande 1 exemplaire de chaque ingrédient qui cite la potion : les
# quantités ne figurent pas dans les données sources.
# ============================================================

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
		var recipe = recipe_for(data)
		if recipe.is_empty():
			continue
		result.append({"data": data, "recipe": recipe})
	return result

static func recipe_for(potion_data: Dictionary) -> Dictionary:
	return IngredientCatalog.recipe_for_result(potion_data.get("name", ""))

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
		total += IngredientCatalog.buy_price(id, recipe[id])
	return total
