extends RefCounted
class_name VillageArt

# ============================================================
# village_art.gd — Images du village (sol, décor, bâtiments).
#  - assets/village/terrain/NNN.png : tuiles de sol isométriques 128 px de large
#    (0-3 herbe, 4-7 pavés, 8-11 terre battue...).
#  - assets/village/<vegetation|mobilier|cloture|interactifs>/NNN.png : décor.
#  - assets/buildings/<nom>_closed.png / _open.png : bâtiments avec porte
#    fermée / ouverte (même cadre).
# Toutes les images manquantes donnent null : le jeu retombe sur son dessin
# par le code.
# ============================================================

const VILLAGE_DIR := "res://assets/village/"
const BUILDING_DIR := "res://assets/buildings/"

const GRASS_TILES: Array = [0, 1, 2, 3]
const STONE_TILES: Array = [4, 5, 6, 7]
const TILE_WIDTH := 128.0
const TILE_HEIGHT := 64.0   # hauteur de la face supérieure du losange

static var _cache: Dictionary = {}

static func _load(path: String) -> Texture2D:
	if not _cache.has(path):
		_cache[path] = load(path) if ResourceLoader.exists(path) else null
	return _cache[path]

static func decor_texture(sheet: String, index: int) -> Texture2D:
	return _load("%s%s/%03d.png" % [VILLAGE_DIR, sheet, index])

static func ground_texture(index: int) -> Texture2D:
	return _load("%sterrain/%03d.png" % [VILLAGE_DIR, index])

static func building_texture(building: String, open: bool) -> Texture2D:
	return _load("%s%s_%s.png" % [BUILDING_DIR, building, "open" if open else "closed"])

# Variante de tuile stable pour une case (même résultat à chaque chargement).
static func variant(col: int, row: int, count: int) -> int:
	return abs((col * 73856093) ^ (row * 19349663)) % count

# Sol d'une zone : herbe partout, pavés autour des `plazas` (centres de places pavées).
# Renvoie un Node2D (z_index -10) rempli de Sprite2D, à ajouter à la zone.
static func build_ground(width: float, height: float, plazas: Array) -> Node2D:
	var root := Node2D.new()
	root.name = "VillageGround"
	root.z_index = -10
	var rows := int(height / (TILE_HEIGHT / 2.0)) + 3
	var cols := int(width / TILE_WIDTH) + 2
	for r in range(-1, rows):
		for c in range(-1, cols):
			var origin := Vector2(c * TILE_WIDTH + (r % 2) * TILE_WIDTH / 2.0, r * TILE_HEIGHT / 2.0)
			var center := origin + Vector2(TILE_WIDTH, TILE_HEIGHT) / 2.0
			var tile_index: int = GRASS_TILES[variant(c, r, GRASS_TILES.size())]
			for plaza in plazas:
				var d: Vector2 = (center - plaza) / Vector2(110.0, 55.0)
				if d.length() <= 1.0:
					tile_index = STONE_TILES[variant(c, r, STONE_TILES.size())]
					break
			var texture := ground_texture(tile_index)
			if texture == null:
				continue
			var sprite := Sprite2D.new()
			sprite.texture = texture
			sprite.centered = false
			sprite.position = origin
			root.add_child(sprite)
	return root

# Un élément de décor posé sur le sol : `pos` est le point au pied de l'objet.
static func make_decor(sheet: String, index: int, pos: Vector2) -> Sprite2D:
	var texture := decor_texture(sheet, index)
	if texture == null:
		return null
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.centered = false
	sprite.offset = Vector2(-texture.get_width() / 2.0, -texture.get_height() + 4.0)
	sprite.position = pos
	sprite.add_to_group("village_decor")
	return sprite
