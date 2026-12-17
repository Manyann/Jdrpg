extends Node2D
class_name Npc

# ============================================================
# npc.gd
# Personnage non-joueur statique, placé dans une zone (voir WorldMap,
# clé "npcs"). Affiche un dialogue (une ou plusieurs lignes) quand le
# joueur s'en approche et appuie sur E — voir zone.gd pour la logique
# de proximité/interaction.
# ============================================================

@export var npc_name: String = "PNJ"

## Lignes affichées une par une (E pour passer à la suivante, ou pour
## fermer sur la dernière). Tableau vide = pas de dialogue du tout —
## utile pour un marchand qui ouvre sa boutique directement.
@export var dialogue_lines: Array = []

# Stock d'une boutique : liste de {"kind": "weapon"/"armor"/
# "accessory"/"potion"/"arrow", "resource": Weapon/Armor/Accessory/
# Potion/Arrow}. Rempli au runtime par zone.gd (_roll_merchant_stock),
# PAS depuis les données statiques de WorldMap (le tirage dépend du
# type de ville + d'un jet aléatoire, voir ShopGenerator.roll_stock).
# Tableau vide = ce PNJ n'est pas un marchand. Si dialogue_lines n'est
# pas vide, la boutique s'ouvre automatiquement à la fin du dialogue.
var shop_stock: Array = []

## Catégories que ce marchand vend ET rachète (parmi "weapon", "armor",
## "accessory", "potion", "arrow"). Détermine son stock (voir
## zone.gd, _roll_merchant_stock) et les onglets de sa boutique.
@export var shop_kinds: Array = ["weapon", "armor", "accessory", "potion", "arrow"]

## Service rendu par ce PNJ en plus (ou à la place) d'une boutique :
## "" (aucun), "craft" (atelier d'alchimie : voir zone.gd, _open_craft)
## ou "quests" (tableau de quêtes : _open_quest_board). Ouvert à la fin
## du dialogue, comme une boutique.
@export var service: String = ""

## Titre affiché en haut de sa boutique.
@export var shop_title: String = "Boutique"

## Optionnel : nom d'une classe de UnitDatabase (ex: "Barbare") pour
## réutiliser son sprite en pose idle statique. Laisse vide pour un
## simple marqueur en losange coloré avec le nom au-dessus.
@export var sprite_template: String = ""

@export var marker_color: Color = Color(0.8, 0.65, 0.25)

## Planche de PNJ 8 directions (assets/sprites/npcs/<nom>.png, cellules de
## 128x128 : 8 lignes = directions S, SE, E, NE, N, NO, O, SO ; colonnes 1-4 =
## repos, 5-8 = parole). Prioritaire sur sprite_template. Le PNJ se tourne vers
## le joueur (face_toward) et bouge les mains en parlant (set_talking).
@export var sheet_name: String = ""

## Taille du PNJ en % d'un aventurier humain (sert à l'échelle de sa planche).
@export var height_percent: float = 100.0

const SHEET_DIR := "res://assets/sprites/npcs/"
const SHEET_CELL := 128
const SHEET_CHAR_HEIGHT := 100.0   # hauteur du personnage dans sa cellule (pieds à y = 116)
const SHEET_FEET_Y := 116.0
const HUMAN_HEIGHT_PX := 89.0      # hauteur d'un humain à l'écran en exploration

var _sprite: AnimatedSprite2D = null
var _direction_row: int = 0
var _talking: bool = false

func _ready() -> void:
	if sheet_name != "" and ResourceLoader.exists(SHEET_DIR + sheet_name + ".png"):
		_setup_sheet()
	elif sprite_template != "":
		_setup_sprite()
	queue_redraw()

# Construit les 16 animations de la planche : idle_0..7 et talk_0..7 (une par direction).
func _setup_sheet() -> void:
	var texture: Texture2D = load(SHEET_DIR + sheet_name + ".png")
	var frames := SpriteFrames.new()
	if frames.has_animation("default"):
		frames.remove_animation("default")
	for row in range(8):
		for kind in ["idle", "talk"]:
			var anim := "%s_%d" % [kind, row]
			frames.add_animation(anim)
			frames.set_animation_loop(anim, true)
			frames.set_animation_speed(anim, 4.0 if kind == "idle" else 7.0)
			for i in range(4):
				var column := i if kind == "idle" else 4 + i
				var atlas := AtlasTexture.new()
				atlas.atlas = texture
				atlas.region = Rect2(column * SHEET_CELL, row * SHEET_CELL, SHEET_CELL, SHEET_CELL)
				frames.add_frame(anim, atlas)
	var scale_factor := HUMAN_HEIGHT_PX * height_percent / 100.0 / SHEET_CHAR_HEIGHT
	_sprite = AnimatedSprite2D.new()
	_sprite.sprite_frames = frames
	_sprite.scale = Vector2(scale_factor, scale_factor)
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	# Le centre de la cellule est à 64 ; les pieds à 116 : on remonte pour qu'ils soient sur l'origine du PNJ.
	_sprite.position = Vector2(0, -(SHEET_FEET_Y - SHEET_CELL / 2.0) * scale_factor)
	add_child(_sprite)
	_refresh_animation()

# Ligne de la planche (0 = sud, puis sens horaire : SE, E, NE, N, NO, O, SO)
# pour regarder dans la direction `direction` (vecteur en pixels, y vers le bas).
static func direction_row(direction: Vector2) -> int:
	if direction.length_squared() < 0.0001:
		return 0
	var degrees := fposmod(rad_to_deg(atan2(direction.x, direction.y)), 360.0)
	return int(round(degrees / 45.0)) % 8

func face_toward(target: Vector2) -> void:
	var row := direction_row(target - position)
	if row != _direction_row:
		_direction_row = row
		_refresh_animation()

func set_talking(talking: bool) -> void:
	if talking != _talking:
		_talking = talking
		_refresh_animation()

func _refresh_animation() -> void:
	if _sprite == null or _sprite.sprite_frames == null:
		return
	var frame := _sprite.frame
	_sprite.play("%s_%d" % ["talk" if _talking else "idle", _direction_row])
	_sprite.frame = frame % 4  # Garde la phase : pas de saut visible en changeant de direction.

# Récupère la config sprite de la classe indiquée (voir UnitDatabase)
# et n'en garde que la pose idle de face (_s), suffisante pour un PNJ
# immobile — pas besoin des 8 directions ni des autres animations.
func _setup_sprite() -> void:
	var stats = UnitDatabase.get_base_stats(sprite_template)
	var sprite_data = stats.get("sprite", null)
	if sprite_data == null:
		return

	var sprite_path = sprite_data.get("path", "")
	if sprite_path == "" or not ResourceLoader.exists(sprite_path):
		return

	var sprite_sheet = load(sprite_path)
	var frame_size = Vector2i(sprite_data.get("frame_width", 32), sprite_data.get("frame_height", 32))
	var scale_factor = sprite_data.get("scale", 2.0)
	var y_offset = sprite_data.get("y_offset", 0.0)
	var animations = UnitDatabase.build_sprite_animations(sprite_template)

	var idle_config = animations.get("idle_s", null)
	if idle_config == null:
		return

	var frames := SpriteFrames.new()
	if frames.has_animation("default"):
		frames.remove_animation("default")

	frames.add_animation("idle")
	frames.set_animation_loop("idle", idle_config.get("loop", true))
	frames.set_animation_speed("idle", idle_config.get("fps", 6.0))

	for i in range(idle_config.get("frame_count", 1)):
		var col = idle_config.get("start_col", 0) + i
		var atlas := AtlasTexture.new()
		atlas.atlas = sprite_sheet
		atlas.region = Rect2(
			col * frame_size.x,
			idle_config.get("row", 0) * frame_size.y,
			frame_size.x,
			frame_size.y
		)
		frames.add_frame("idle", atlas)

	_sprite = AnimatedSprite2D.new()
	_sprite.sprite_frames = frames
	_sprite.animation = "idle"
	_sprite.scale = Vector2(scale_factor, scale_factor)

	var full_height = frame_size.y * scale_factor
	_sprite.position = Vector2(0, -full_height * 0.5 + y_offset)

	add_child(_sprite)
	_sprite.play()

func _draw() -> void:
	if _sprite != null:
		return  # Vrai sprite déjà affiché par-dessus.

	# Marqueur de repli : petit losange coloré + nom au-dessus.
	var points = PackedVector2Array([
		Vector2(0, -18), Vector2(14, 0), Vector2(0, 18), Vector2(-14, 0),
	])
	draw_colored_polygon(points, marker_color)

	var outline = points.duplicate()
	outline.append(points[0])
	draw_polyline(outline, Color.BLACK, 2.0, true)

	var font = ThemeDB.fallback_font
	draw_string(font, Vector2(-40, -26), npc_name, HORIZONTAL_ALIGNMENT_CENTER, 80, 14, Color.WHITE)

## Atelier proposé par ce PNJ quand son service est "craft" (voir
## WorkshopCatalog.WORKSHOPS) : "alchimie", "forge", "orfevrerie", "trappeur"
## ou "artisan".
var workshop: String = "alchimie"
