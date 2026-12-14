extends RefCounted
class_name EnemySprites

# ============================================================
# enemy_sprites.gd — feuilles de sprites des ennemis (et des invocations).
#
# Une feuille par créature : res://assets/sprites/ennemis/<cle>.png
# Cellules de 112 x 128 px, 8 rangées (s, se, e, ne, n, nw, w, sw), animations
# de gauche à droite : idle 0-3 · walk 4-9 · attack 10-15 · ranged_attack 16-21
# · cast 22-27 · hurt 28-29 · death 30-34. Pieds à FOOT_PX du bas de la cellule.
#
# La clé est celle des tokens (TokenDatabase) : d'abord le nom de l'unité
# ("Orc chef" -> orc_chef), puis l'alias des tokens, puis le nom simplifié.
# Une créature qui n'a pas de feuille mais dont le token est une race
# ("Barbare", "Nain", "Ogre"...) prend le sprite de cette race (RaceSprites).
# Sans feuille ni race : rien ne change (token / ancien sprite).
# ============================================================

const DIR := "res://assets/sprites/ennemis/"
const FRAME := Vector2i(112, 128)
const FOOT_PX := 8
const SCALE := 0.56  # Taille de base ; chaque feuille a déjà sa taille naturelle.

const SHEETS: Dictionary = {
	"meca_healer": {"death": 5, "head": 90},
	"soldat_de_terre": {"death": 5, "head": 95},
	"phoenix": {"death": 5, "head": 107},
	"pharaon": {"death": 5, "head": 111},
	"golem_de_cristal": {"death": 5, "head": 112},
	"chien_sauvage": {"death": 5, "head": 94},
	"golem_de_pierre": {"death": 5, "head": 114},
	"hyppogriffe": {"death": 5, "head": 118},
	"loup": {"death": 5, "head": 99},
	"mille_pattes": {"death": 5, "head": 99},
	"yeti": {"death": 5, "head": 115},
	"elementaire_de_feu": {"death": 5, "head": 116},
	"gorgone": {"death": 5, "head": 115},
	"goule": {"death": 5, "head": 101},
	"yukiona": {"death": 5, "head": 114},
	"bouc": {"death": 5, "head": 104},
	"rat": {"death": 5, "head": 71},
	"ours": {"death": 5, "head": 92},
	"chaman_orc": {"death": 5, "head": 93},
	"orc_chef": {"death": 5, "head": 89},
	"vouivre": {"death": 5, "head": 114},
	"mage_de_feu": {"death": 5, "head": 107},
	"balrog": {"death": 5, "head": 81},
	"brigand": {"death": 5, "head": 84},
	"guerrier_maudit": {"death": 5, "head": 110},
	"coyote": {"death": 5, "head": 104},
	"faucheur": {"death": 5, "head": 113},
	"gardien_de_pyramide": {"death": 5, "head": 112},
	"ent": {"death": 5, "head": 120},
	"gobelin": {"death": 5, "head": 60},
	"archer_gobelin": {"death": 5, "head": 71},
	"homme_de_sable": {"death": 5, "head": 104},
	"squelette": {"death": 5, "head": 100},
	"jaguard": {"death": 5, "head": 90},
	"olskul": {"death": 5, "head": 108},
	"mage_de_sable": {"death": 5, "head": 111},
	"mercenaire": {"death": 5, "head": 89},
	"prospecteur_nain": {"death": 5, "head": 87},
	"momie": {"death": 5, "head": 100},
	"chupacabra": {"death": 5, "head": 101},
	"meca_buffer": {"death": 5, "head": 91},
	"petit_singe": {"death": 5, "head": 73},
	"clone_de_brume": {"death": 5, "head": 111},
	"sphinx": {"death": 5, "head": 116},
	"troll_berzerk": {"death": 5, "head": 113},
	"indigene": {"death": 5, "head": 110},
	"bruleur": {"death": 5, "head": 91},
	"elementaire_de_pierre": {"death": 5, "head": 109},
	"meca_dps_epee": {"death": 5, "head": 94},
	"meca_tanker": {"death": 5, "head": 90},
	"dragon": {"death": 5, "head": 84},
}

const RACE_BY_KEY: Dictionary = {
	"humain": "Humain", "barbare": "Barbare", "nain": "Nain", "haut_elfe": "Haut Elfe",
	"demi_elfe": "Demi Elfe", "elfe_sylvain": "Elfe Sylvain", "elfe_noir": "Elfe Noir",
	"orque": "Orque", "demi_orque": "Demi Orque", "ogre": "Ogre", "centaure": "Centaure",
	"homme_des_sables": "Homme des sables", "hobbit": "Hobbit", "walkyrie": "Walkyrie",
	"samurai": "Samurai",
}

# Nom d'unité -> clé candidate (sans numéro de doublon, ex. "Gobelin 2").
static func _base_name(unit_name: String) -> String:
	var tail := unit_name.rfind(" ")
	if tail > 0 and unit_name.substr(tail + 1).is_valid_int():
		return unit_name.substr(0, tail)
	return unit_name

static func key_for(unit_name: String) -> String:
	var base: String = _base_name(unit_name)
	var direct: String = TokenDatabase.slug(base)
	if SHEETS.has(direct) or RACE_BY_KEY.has(direct):
		return direct
	if TokenDatabase.ALIASES.has(base):
		return str(TokenDatabase.ALIASES[base])
	return direct

static func has_sheet(key: String) -> bool:
	return SHEETS.has(key) and ResourceLoader.exists(DIR + key + ".png")

static func build_animations(death_frames: int) -> Dictionary:
	return RaceSprites.build_animations(death_frames)

# Pose le sprite sur `unit` d'après son nom de gabarit. Renvoie true si un
# sprite (ennemi ou race) a été appliqué.
static func apply(unit, template_name: String) -> bool:
	var key: String = key_for(template_name)
	if has_sheet(key):
		var cfg: Dictionary = SHEETS[key]
		if unit._sprite != null:
			unit._sprite.queue_free()
			unit._sprite = null
		unit.sprite_sheet = load(DIR + key + ".png")
		unit.sprite_frame_size = FRAME
		unit.sprite_scale = SCALE
		unit.sprite_y_offset = FOOT_PX * SCALE
		unit.sprite_head_height = float(cfg["head"])
		unit.sprite_smooth = true
		unit.sprite_animations = build_animations(int(cfg["death"]))
		if unit.is_inside_tree():
			unit._setup_sprite()
		unit.queue_redraw()
		return true
	if RACE_BY_KEY.has(key):
		return RaceSprites.apply(unit, str(RACE_BY_KEY[key]))
	return false
