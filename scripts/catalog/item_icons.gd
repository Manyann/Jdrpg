extends RefCounted
class_name ItemIcons

# ============================================================
# item_icons.gd — Icônes 64x64 des ingrédients, métaux/gemmes et potions
# (assets/icons/ingredients/<id>.png, assets/icons/potions/<nom>.png).
# Renvoie null quand une icône manque : l'interface s'affiche alors sans.
# ============================================================

const DIR := "res://assets/icons/"

static var _cache: Dictionary = {}

static func _load(path: String) -> Texture2D:
	if not _cache.has(path):
		_cache[path] = load(path) if ResourceLoader.exists(path) else null
	return _cache[path]

# Nom sans accents ni ponctuation, en minuscules, séparé par _ (même règle que le découpage des planches).
static func slug(text: String) -> String:
	var lowered := text.replace("\u2019", "'").replace("\u2122", "").to_lower()
	var map := {"é": "e", "è": "e", "ê": "e", "ë": "e", "à": "a", "â": "a", "ù": "u", "û": "u", "ô": "o", "î": "i", "ï": "i", "ç": "c", "œ": "oe"}
	for accent in map.keys():
		lowered = lowered.replace(accent, map[accent])
	var result := ""
	var last_sep := true
	for ch in lowered:
		var code := ch.unicode_at(0)
		if (code >= 97 and code <= 122) or (code >= 48 and code <= 57):
			result += ch
			last_sep = false
		elif not last_sep:
			result += "_"
			last_sep = true
	return result.trim_suffix("_")

# Ingrédient, métal ou gemme (id de IngredientCatalog).
static func ingredient(id: String) -> Texture2D:
	return _load("%singredients/%s.png" % [DIR, id])

static func potion(potion_name: String) -> Texture2D:
	return _load("%spotions/%s.png" % [DIR, slug(potion_name)])

# Objet quelconque (Potion...) : icône de potion si on en a une, sinon null.
static func for_item(item) -> Texture2D:
	if item is Potion:
		return potion(item.potion_name)
	return null
