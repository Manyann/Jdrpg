extends RefCounted
class_name ItemSerializer

# ============================================================
# item_serializer.gd — Convertit les objets d'inventaire (Weapon, Armor,
# Accessory, Arrow, Potion : des Resource à propriétés simples) en
# dictionnaires JSON et inversement. Générique : toute propriété de script
# de type nombre / booléen / texte est conservée, donc un nouveau champ
# ajouté à ces classes est sauvegardé sans rien changer ici.
# ============================================================

const SIMPLE_TYPES: Array = [TYPE_INT, TYPE_FLOAT, TYPE_BOOL, TYPE_STRING]

static func to_dict(item: Resource) -> Dictionary:
	var result: Dictionary = {}
	if item == null:
		return result
	for prop in item.get_property_list():
		if int(prop["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE and int(prop["type"]) in SIMPLE_TYPES:
			result[prop["name"]] = item.get(prop["name"])
	return result

# `item` doit être un objet neuf du bon type (Weapon.new()...) ; seules les
# propriétés connues sont reprises (une propriété disparue est ignorée, une
# propriété nouvelle garde sa valeur par défaut).
static func fill(item: Resource, data: Dictionary) -> Resource:
	var known: Dictionary = {}
	for prop in item.get_property_list():
		if int(prop["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE and int(prop["type"]) in SIMPLE_TYPES:
			known[prop["name"]] = int(prop["type"])
	for key in data.keys():
		if not known.has(key):
			continue
		var value = data[key]
		match int(known[key]):
			TYPE_INT:
				item.set(key, int(value))
			TYPE_FLOAT:
				item.set(key, float(value))
			TYPE_BOOL:
				item.set(key, bool(value))
			TYPE_STRING:
				item.set(key, str(value))
	return item

static func weapon_from(data: Dictionary) -> Weapon:
	return fill(Weapon.new(), data) as Weapon

static func armor_from(data: Dictionary) -> Armor:
	return fill(Armor.new(), data) as Armor

static func accessory_from(data: Dictionary) -> Accessory:
	return fill(Accessory.new(), data) as Accessory

static func arrow_from(data: Dictionary) -> Arrow:
	return fill(Arrow.new(), data) as Arrow

static func potion_from(data: Dictionary) -> Potion:
	return fill(Potion.new(), data) as Potion

static func list_to_dicts(items: Array) -> Array:
	var result: Array = []
	for item in items:
		result.append(to_dict(item))
	return result
