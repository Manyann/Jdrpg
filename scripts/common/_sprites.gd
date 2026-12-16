extends RefCounted
class_name RaceSprites

# ============================================================
# race_sprites.gd — feuilles de sprites des races jouables.
#
# Une feuille par race : res://assets/sprites/races/<fichier>.png
# Cellules de 88 x 88 px, 8 rangées (directions s, se, e, ne, n, nw, w, sw —
# voir UnitDatabase.DIRECTION_ROWS), animations de gauche à droite :
#   idle 0-3 · walk 4-9 · attack 10-15 · ranged_attack 16-21 · cast 22-27
#   hurt 28-29 · death 30-34 (5 images ; 6 pour le Barbare).
# Les pieds du personnage sont à FOOT_PX pixels du bas de la cellule.
# "scale" ramène chaque race à sa taille relative (Hobbit petit, Ogre grand),
# "head" = hauteur (px non mis à l'échelle) entre les pieds et le haut de la
# tête, pour placer le nom au-dessus du personnage.
#
# ============================================================

const DIR := "res://assets/sprites/races/"
const FRAME := Vector2i(88, 88)
const FOOT_PX := 8

const SHEETS: Dictionary = {
	"Humain":           {"file": "humain.png",           "death": 5, "scale": 0.740, "head": 80},
	"Barbare":          {"file": "barbare.png",          "death": 6, "scale": 0.747, "head": 74},
	"Nain":             {"file": "nain.png",             "death": 5, "scale": 0.659, "head": 66},
	"Haut Elfe":        {"file": "haut_elfe.png",        "death": 5, "scale": 0.852, "head": 68},
	"Demi Elfe":        {"file": "demi_elfe.png",        "death": 5, "scale": 0.767, "head": 72},
	"Elfe Sylvain":     {"file": "elfe_sylvain.png",     "death": 5, "scale": 0.805, "head": 72},
	"Elfe Noir":        {"file": "elfe_noir.png",        "death": 5, "scale": 0.840, "head": 69},
	"Orque":            {"file": "orque.png",            "death": 5, "scale": 0.856, "head": 71},
	"Demi Orque":       {"file": "demi_orque.png",       "death": 5, "scale": 0.840, "head": 69},
	"Ogre":             {"file": "ogre.png",             "death": 5, "scale": 1.06, "head": 65},
	"Centaure":         {"file": "centaure.png",         "death": 5, "scale": 0.747, "head": 75},
	"Homme des sables": {"file": "homme_des_sables.png", "death": 5, "scale": 0.812, "head": 68},
	"Hobbit":           {"file": "hobbit.png",           "death": 5, "scale": 0.632, "head": 61},
	"Walkyrie":         {"file": "walkyrie.png",         "death": 5, "scale": 0.789, "head": 70},
	"Samurai":          {"file": "samurai.png",          "death": 5, "scale": 0.789, "head": 71},
}

static func has_sheet(race_name: String) -> bool:
	return SHEETS.has(race_name) and ResourceLoader.exists(DIR + str(SHEETS[race_name]["file"]))

# Dictionnaire d'animations au format de CombatUnit.sprite_animations
# ("<action>_<direction>" -> {row, start_col, frame_count, fps, loop}).
static func build_animations(death_frames: int) -> Dictionary:
	var actions := {
		"idle":          {"start_col": 0,  "frame_count": 4, "fps": 4.0,  "loop": true},
		"walk":          {"start_col": 4,  "frame_count": 6, "fps": 10.0, "loop": true},
		"attack":        {"start_col": 10, "frame_count": 6, "fps": 12.0, "loop": false},
		"ranged_attack": {"start_col": 16, "frame_count": 6, "fps": 12.0, "loop": false},
		"cast":          {"start_col": 22, "frame_count": 6, "fps": 10.0, "loop": false},
		"hurt":          {"start_col": 28, "frame_count": 2, "fps": 8.0,  "loop": false},
		"death":         {"start_col": 30, "frame_count": death_frames, "fps": 8.0, "loop": false},
	}
	var result: Dictionary = {}
	for action_name in actions.keys():
		var cfg: Dictionary = actions[action_name]
		for dir_code in UnitDatabase.DIRECTION_ROWS.keys():
			result["%s_%s" % [action_name, dir_code]] = {
				"row": UnitDatabase.DIRECTION_ROWS[dir_code],
				"start_col": cfg["start_col"],
				"frame_count": cfg["frame_count"],
				"fps": cfg["fps"],
				"loop": cfg["loop"],
			}
	return result

# Remplace le sprite de `unit` par celui de sa race. Renvoie false (et ne
# touche à rien) si la race n'a pas encore de feuille.
static func apply(unit, race_name: String) -> bool:
	if not has_sheet(race_name):
		if SHEETS.has(race_name):
			push_warning("RaceSprites : feuille introuvable '%s%s' (à placer dans res://assets/sprites/races/)." % [DIR, SHEETS[race_name]["file"]])
		return false
	var cfg: Dictionary = SHEETS[race_name]
	if unit._sprite != null:  # Déjà construit (unité déjà dans l'arbre) : on repart de zéro.
		unit._sprite.queue_free()
		unit._sprite = null
	unit.sprite_sheet = load(DIR + str(cfg["file"]))
	unit.sprite_frame_size = FRAME
	unit.sprite_scale = float(cfg["scale"])
	unit.sprite_y_offset = FOOT_PX * float(cfg["scale"])  # Pieds au centre de l'hexagone.
	unit.sprite_head_height = float(cfg["head"])
	unit.sprite_smooth = true
	unit.sprite_animations = build_animations(int(cfg["death"]))
	if unit.is_inside_tree():
		unit._setup_sprite()
	unit.queue_redraw()
	return true


# ---------- Exploration ----------

# Facteur appliqué à l'échelle de combat d'une race pour l'avatar de la zone
# d'exploration : un Humain y mesure environ 90 px de haut (la tuile fait
# 128x64 px). Les écarts de taille entre races sont conservés.
const EXPLORER_SCALE := 1.5

# Hauteur à l'écran (pieds -> sommet de la tête) de l'avatar d'exploration
# d'une race, 0.0 si elle n'a pas de feuille. Sert à placer le nom au-dessus.
static func explorer_head_height(race_name: String) -> float:
	if not SHEETS.has(race_name):
		return 0.0
	var cfg: Dictionary = SHEETS[race_name]
	return float(cfg["head"]) * float(cfg["scale"]) * EXPLORER_SCALE

# Remplace le sprite d'un ExplorerAvatar par celui de la race. Renvoie false
# (et ne touche à rien) si la race n'a pas de feuille.
static func apply_to_avatar(avatar, race_name: String) -> bool:
	if not has_sheet(race_name):
		return false
	var cfg: Dictionary = SHEETS[race_name]
	var scale := float(cfg["scale"]) * EXPLORER_SCALE
	if avatar._sprite != null:  # Déjà construit : on repart de zéro.
		avatar._sprite.queue_free()
		avatar._sprite = null
	avatar.sprite_sheet = load(DIR + str(cfg["file"]))
	avatar.sprite_frame_size = FRAME
	avatar.sprite_scale = scale
	avatar.sprite_y_offset = FOOT_PX * scale  # Pieds au point de l'avatar.
	avatar.sprite_smooth = true
	avatar.sprite_animations = build_animations(int(cfg["death"]))
	if avatar.is_inside_tree():
		avatar._setup_sprite()
	avatar.queue_redraw()
	return true
