extends RefCounted
class_name WorkshopCatalog

# ============================================================
# workshop_catalog.gd — Les ateliers du village : qui peut y fabriquer et
# ce qu'on y fabrique.
#
# ACCÈS : un personnage peut fabriquer dans un atelier si sa RACE est dans
# la liste de l'atelier, ou si UN métier de sa filière (métier de base,
# puis évolutions choisies) y figure — un Ninja (Voleur > Rôdeur > Ninja)
# a donc accès à ce qui est ouvert au Rôdeur. Les autres peuvent entrer,
# regarder et acheter, mais pas fabriquer.
#
# RECETTES (PROVISOIRES, à corriger) :
#  - Alchimie : potions (voir Alchemy).
#  - Orfèvrerie : anneaux, colliers, talismans — ingrédients cités par
#    IngredientCatalog ("uses") + 1 métal ou gemme selon le type.
#  - Cabane de trappeur / tannerie : flèches et carreaux (lot de 5), capes,
#    capuchons et gants (ingrédients "uses"), armures de cuir (peaux).
#  - Forge : armes de mêlée, armures de mailles et de plaque (métaux).
#  - Atelier d'artisan : arcs, arbalètes, javelots, armes à feu, boucliers.
#  Métaux selon le PRIX de l'objet (voir metal_recipe). Les bâtons, grimoires,
#  robes et chapeaux ne sont fabriqués nulle part pour l'instant.
# ============================================================

const WORKSHOPS: Dictionary = {
	"alchimie": {
		"label": "Atelier d'alchimie",
		"races": ["Elfe Sylvain"],
		"metiers": ["PR", "EM", "RO", "HE", "AF", "MG"],
	},
	"forge": {
		"label": "Forge",
		"races": [],
		"metiers": ["FO", "FR", "IA", "DM"],
	},
	"orfevrerie": {
		"label": "Orfèvrerie",
		"races": [],
		"metiers": ["AT", "CO", "PI"],
	},
	"trappeur": {
		"label": "Cabane de trappeur",
		"races": [],
		"metiers": ["RO", "RA", "CM", "PI"],
	},
	"artisan": {
		"label": "Atelier d'artisan",
		"races": ["Homme des sables"],
		"metiers": ["AT", "IN"],
	},
}

const FORGE_WEAPONS: Array = ["Dagues", "Epées 1 main", "Haches 1 main", "Masses", "Haches à 2 mains", "Marteaux à 2 mains", "Lances"]
const ARTISAN_WEAPONS: Array = ["Arcs", "Arbalètes", "Javelots", "Armes à feu"]
const JEWEL_PREFIX_METAL: Dictionary = {"Serti": "or_brut", "Intaille": "quartz_taille", "Perle": "argent_brut", "Talisman": "bronze"}

# ---------- Accès ----------

static func label_of(workshop: String) -> String:
	return str(WORKSHOPS.get(workshop, {}).get("label", workshop))

static func can_use(workshop: String, race_name: String, metier_chain: Array) -> bool:
	var rule: Dictionary = WORKSHOPS.get(workshop, {})
	if rule.is_empty():
		return false
	if rule["races"].has(race_name):
		return true
	for code in metier_chain:
		if rule["metiers"].has(str(code)):
			return true
	return false

# "Elfe Sylvain, Prêtre, Herboriste..." : qui a accès (pour le message de refus).
static func access_text(workshop: String) -> String:
	var rule: Dictionary = WORKSHOPS.get(workshop, {})
	var names: Array = rule.get("races", []).duplicate()
	for code in rule.get("metiers", []):
		var m = MetierDatabase.build(str(code))
		names.append(m.metier_name if m != null else str(code))
	return ", ".join(names)

# ---------- Recettes ----------

# Métal(aux) nécessaires selon le prix de l'objet fabriqué ; `factor` double
# ou triple les quantités (plastron...).
static func metal_recipe(price: int, factor: int = 1) -> Dictionary:
	var recipe: Dictionary = {}
	if price <= 100:
		recipe = {"fer_brut": 2}
	elif price <= 250:
		recipe = {"bronze": 2}
	elif price <= 500:
		recipe = {"acier_simple": 2}
	elif price <= 800:
		recipe = {"acier_simple": 2, "argent_brut": 1}
	elif price <= 1200:
		recipe = {"acier_simple": 2, "or_brut": 1}
	else:
		recipe = {"acier_simple": 2, "mithril": 1}
	for id in recipe.keys():
		recipe[id] = int(recipe[id]) * factor
	return recipe

# Peaux nécessaires aux armures de cuir, selon le prix.
static func hide_recipe(price: int, factor: int = 1) -> Dictionary:
	var recipe: Dictionary = {}
	if price <= 50:
		recipe = {"fourrure_de_fennec": 2}
	elif price <= 150:
		recipe = {"fourrure_de_fennec": 1, "peau_tannee_d_ogre_bleu": 1}
	else:
		recipe = {"peau_tannee_d_ogre_bleu": 1, "fourrure_d_amarok": 1}
	for id in recipe.keys():
		recipe[id] = int(recipe[id]) * factor
	return recipe

static func _merge(a: Dictionary, b: Dictionary) -> Dictionary:
	var result := a.duplicate()
	for id in b.keys():
		result[id] = int(result.get(id, 0)) + int(b[id])
	return result

static func _entry(kind: String, data: Dictionary, recipe: Dictionary) -> Dictionary:
	return {
		"id": "%s|%s|%s" % [kind, data.get("category", ""), data.get("name", "")],
		"kind": kind,
		"data": data,
		"recipe": recipe,
	}

static func _is_leather(category: String) -> bool:
	return category.begins_with("Cuir")

static func _is_metal_armor(category: String) -> bool:
	return category.begins_with("Mailles") or category.begins_with("Plaque")

# Plastron : deux fois plus de matière ; "Ensemble" (prix 0) n'est pas fabriqué.
static func _armor_factor(armor_name: String) -> int:
	return 2 if armor_name.begins_with("Plastron") else 1

# Tout ce qu'on peut fabriquer dans l'atelier : [{"id","kind","data","recipe"}].
# L'alchimie liste les potions (même format, kind = "potion").
static func entries(workshop: String) -> Array:
	var result: Array = []
	match workshop:
		"alchimie":
			for craftable in Alchemy.craftable_potions():
				result.append(_entry("potion", craftable["data"], craftable["recipe"]))
		"forge":
			for data in WeaponCatalog.get_all():
				if FORGE_WEAPONS.has(data.get("category", "")) and int(data.get("price", 0)) > 0:
					result.append(_entry("weapon", data, metal_recipe(int(data["price"]))))
			for data in ArmorCatalog.get_all():
				if _is_metal_armor(str(data.get("category", ""))) and int(data.get("price", 0)) > 0:
					result.append(_entry("armor", data, metal_recipe(int(data["price"]), _armor_factor(str(data["name"])))))
		"orfevrerie":
			for data in AccessoryCatalog.get_all():
				if not ["Anneau", "Collier", "Talisman"].has(str(data.get("category", ""))):
					continue
				var base: Dictionary = IngredientCatalog.recipe_for_result(str(data["name"]))
				if base.is_empty():
					continue
				var metal := "argent_brut"
				for prefix in JEWEL_PREFIX_METAL.keys():
					if str(data["name"]).begins_with(prefix):
						metal = JEWEL_PREFIX_METAL[prefix]
				result.append(_entry("accessory", data, _merge(base, {metal: 1})))
		"trappeur":
			for data in ArrowCatalog.get_all():
				var base: Dictionary = IngredientCatalog.recipe_for_result(str(data["name"]))
				if not base.is_empty():
					result.append(_entry("arrow", data, base))
			for data in AccessoryCatalog.get_all():
				if not ["Cape", "Gant"].has(str(data.get("category", ""))):
					continue
				var base: Dictionary = IngredientCatalog.recipe_for_result(str(data["name"]))
				if not base.is_empty():
					result.append(_entry("accessory", data, base))
			for data in ArmorCatalog.get_all():
				if _is_leather(str(data.get("category", ""))) and int(data.get("price", 0)) > 0:
					result.append(_entry("armor", data, hide_recipe(int(data["price"]), _armor_factor(str(data["name"])))))
		"artisan":
			for data in WeaponCatalog.get_all():
				if ARTISAN_WEAPONS.has(data.get("category", "")) and int(data.get("price", 0)) > 0:
					result.append(_entry("weapon", data, metal_recipe(int(data["price"]))))
			for data in ArmorCatalog.get_all():
				if str(data.get("category", "")) == "Bouclier" and int(data.get("price", 0)) > 0:
					result.append(_entry("armor", data, metal_recipe(int(data["price"]))))
	return result

static func find_entry(workshop: String, entry_id: String) -> Dictionary:
	for entry in entries(workshop):
		if entry["id"] == entry_id:
			return entry
	return {}

# Construit l'objet fabriqué (Resource). Une fabrication de flèches donne un lot de 5.
static func build_item(entry: Dictionary):
	var data: Dictionary = entry["data"]
	match str(entry["kind"]):
		"weapon":
			return ShopGenerator.build_weapon_from_data(data)
		"armor":
			return ShopGenerator.build_armor_from_data(data)
		"accessory":
			return ShopGenerator.build_accessory_from_data(data)
		"arrow":
			return ShopGenerator.build_arrow_from_data(data)
		"potion":
			return ShopGenerator.build_potion_from_data(data)
	return null
