extends RefCounted
class_name SpellFx

# ============================================================
# spell_fx.gd — correspondance NOM DE SORT -> animations.
# Les planches sont dans res://assets/vfx/pretre/ (une bande horizontale
# par animation : frames côte à côte, w x h px chacune).
#
# Clés par sort :
#  - "impact"     : jouée une fois sur CHAQUE cible touchée
#  - "projectile" : jouée en boucle, vole du lanceur vers la cible
#                   (l'impact démarre à l'arrivée)
# "requires": "infection" = l'impact ne se joue que sur une cible infectée.
# Les boucles (restent sur l'unité tant que l'effet dure) et les terrains
# sont déclarés plus bas et pilotés par HexGrid (_update_fx_loops,
# _spawn_terrain_fx, _start_night_fx).
# Pour ajouter un autre sort : ajouter une entrée dans SPELLS, c'est tout.
# ============================================================

const DIR := "res://assets/vfx/pretre/"

const SPELLS := {
 "Baiser de chaleur": {
  "impact": {
   "file": "pretre_01_baiser_de_chaleur.png",
   "cx": -0.5,
   "cy": 12.0,
   "frames": 6,
   "w": 112,
   "h": 128,
   "fps": 10,
   "scale": 1.0
  },
  "projectile": {
   "file": "pretre_01_baiser_de_chaleur_projectile.png",
   "frames": 4,
   "w": 64,
   "h": 64,
   "fps": 12,
   "scale": 1.0
  }
 },
 "Bronzage": {
  "impact": {
   "file": "pretre_02_bronzage.png",
   "cx": -1.0,
   "cy": 4.5,
   "frames": 6,
   "w": 112,
   "h": 128,
   "fps": 10,
   "scale": 1.0
  }
 },
 "Brûlure": {
  "impact": {
   "file": "pretre_03_brulure.png",
   "cx": -1.0,
   "cy": 7.5,
   "frames": 6,
   "w": 112,
   "h": 128,
   "fps": 10,
   "scale": 1.0
  },
  "projectile": {
   "file": "pretre_03_brulure_projectile.png",
   "frames": 5,
   "w": 64,
   "h": 64,
   "fps": 12,
   "scale": 1.0
  }
 },
 "Lumière apaisante": {
  "impact": {
   "file": "pretre_04_lumiere_apaisante.png",
   "cx": -0.5,
   "cy": 3.0,
   "frames": 6,
   "w": 112,
   "h": 128,
   "fps": 10,
   "scale": 1.0
  }
 },
 "Disque de lumière": {
  "impact": {
   "file": "pretre_05_disque_de_lumiere.png",
   "cx": -1.0,
   "cy": -0.5,
   "frames": 6,
   "w": 112,
   "h": 128,
   "fps": 10,
   "scale": 1.0
  },
  "projectile": {
   "file": "pretre_05_disque_de_lumiere_projectile.png",
   "frames": 4,
   "w": 64,
   "h": 64,
   "fps": 12,
   "scale": 1.0
  }
 },
 "Être de lumière": {
  "impact": {
   "file": "pretre_06_etre_de_lumiere.png",
   "cx": -0.5,
   "cy": 6.5,
   "frames": 6,
   "w": 112,
   "h": 128,
   "fps": 10,
   "scale": 1.0
  }
 },
 "Alternative": {
  "impact": {
   "file": "pretre_08_alternative.png",
   "cx": -0.5,
   "cy": 6.0,
   "frames": 6,
   "w": 112,
   "h": 128,
   "fps": 10,
   "scale": 1.0
  }
 },
 "Croissant de lune": {
  "impact": {
   "file": "pretre_09_croissant_de_lune.png",
   "cx": -1.0,
   "cy": 10.0,
   "frames": 5,
   "w": 112,
   "h": 128,
   "fps": 10,
   "scale": 1.0
  },
  "projectile": {
   "file": "pretre_09_croissant_de_lune_projectile.png",
   "frames": 6,
   "w": 64,
   "h": 64,
   "fps": 12,
   "scale": 1.0
  }
 },
 "Pleine lune": {
  "impact": {
   "file": "pretre_10_pleine_lune.png",
   "cx": -0.5,
   "cy": -0.5,
   "frames": 6,
   "w": 112,
   "h": 128,
   "fps": 10,
   "scale": 1.0
  }
 },
 "Attrape lumière": {
  "impact": {
   "file": "pretre_12_attrape_lumiere.png",
   "cx": -1.0,
   "cy": 8.0,
   "frames": 5,
   "w": 112,
   "h": 128,
   "fps": 10,
   "scale": 1.0
  }
 },
 "Frappe du néant": {
  "impact": {
   "file": "pretre_13_frappe_du_neant.png",
   "cx": -0.5,
   "cy": -0.5,
   "frames": 6,
   "w": 112,
   "h": 128,
   "fps": 10,
   "scale": 1.0
  }
 },
 "Aspiration du néant": {
  "impact": {
   "file": "pretre_14_aspiration_du_neant.png",
   "cx": -0.5,
   "cy": 6.5,
   "frames": 5,
   "w": 112,
   "h": 128,
   "fps": 10,
   "scale": 1.0
  }
 },
 "Plan parallèle": {
  "impact": {
   "file": "pretre_15_plan_parallele.png",
   "cx": -0.5,
   "cy": 7.5,
   "frames": 5,
   "w": 112,
   "h": 128,
   "fps": 10,
   "scale": 1.0
  }
 },
 "Soin": {
  "impact": {
   "file": "pretre_16_soin.png",
   "cx": -1.0,
   "cy": -3.5,
   "frames": 6,
   "w": 112,
   "h": 128,
   "fps": 10,
   "scale": 1.0
  },
  "projectile": {
   "file": "pretre_16_soin_projectile.png",
   "frames": 4,
   "w": 64,
   "h": 64,
   "fps": 12,
   "scale": 1.0
  }
 },
 "Soin de groupe": {
  "impact": {
   "file": "pretre_17_soin_de_groupe.png",
   "cx": -1.0,
   "cy": -4.0,
   "frames": 5,
   "w": 112,
   "h": 128,
   "fps": 10,
   "scale": 1.0
  }
 },
 "Scalpel": {
  "impact": {
   "file": "pretre_18_scalpel.png",
   "cx": -0.5,
   "cy": 8.0,
   "frames": 5,
   "w": 112,
   "h": 128,
   "fps": 10,
   "scale": 1.0
  },
  "projectile": {
   "file": "pretre_18_scalpel_projectile.png",
   "frames": 6,
   "w": 64,
   "h": 64,
   "fps": 12,
   "scale": 1.0
  }
 },
 "Infection": {
  "impact": {
   "file": "pretre_19_infection.png",
   "cx": 0.0,
   "cy": -8.0,
   "frames": 5,
   "w": 112,
   "h": 128,
   "fps": 10,
   "scale": 1.0
  },
  "projectile": {
   "file": "pretre_19_infection_projectile.png",
   "frames": 4,
   "w": 64,
   "h": 64,
   "fps": 12,
   "scale": 1.0
  }
 },
 "Nécrose": {
  "impact": {
   "file": "pretre_20_necrose.png",
   "cx": -0.5,
   "cy": -6.5,
   "frames": 5,
   "w": 112,
   "h": 128,
   "fps": 10,
   "scale": 1.0,
   "requires": "infection"
  }
 },
 "Invoque un faucheur": {
  "impact": {
   "file": "pretre_21_invoque_faucheur.png",
   "cx": -0.5,
   "cy": -4.0,
   "frames": 5,
   "w": 112,
   "h": 128,
   "fps": 6,
   "scale": 1.0
  }
 },
 "Le mana devient de la vie": {
  "impact": {
   "file": "pretre_22_mana_devient_vie.png",
   "cx": -1.0,
   "cy": -11.5,
   "frames": 5,
   "w": 112,
   "h": 128,
   "fps": 10,
   "scale": 1.0
  },
  "projectile": {
   "file": "pretre_22_mana_devient_vie_projectile.png",
   "frames": 4,
   "w": 64,
   "h": 64,
   "fps": 12,
   "scale": 1.0
  }
 }
}

# Boucles liées à l'état d'une unité (voir HexGrid._fx_loop_wanted).
const LOOPS := {
 "etre_de_lumiere": {
  "file": "pretre_06_etre_de_lumiere_loop.png",
  "frames": 6,
  "w": 53,
  "h": 44
 },
 "attrape_lumiere": {
  "file": "pretre_12_attrape_lumiere_loop.png",
  "frames": 7,
  "w": 55,
  "h": 36
 },
 "aspiration_du_neant_prep": {
  "file": "pretre_14_aspiration_du_neant_prep_loop.png",
  "frames": 6,
  "w": 66,
  "h": 24
 },
 "aspiration_du_neant_aura": {
  "file": "pretre_14_aspiration_du_neant_aura_loop.png",
  "frames": 6,
  "w": 66,
  "h": 27
 },
 "plan_parallele": {
  "file": "pretre_15_plan_parallele_loop.png",
  "frames": 5,
  "w": 62,
  "h": 26
 },
 "infection_icone": {
  "file": "pretre_19_infection_icone_loop.png",
  "frames": 3,
  "w": 45,
  "h": 33
 }
}

const TERRAINS := {
 "equilibre_parfait": {
  "file": "pretre_07_equilibre_parfait_terrain.png",
  "frames": 6,
  "w": 118,
  "h": 78
 },
 "noirceur": {
  "file": "pretre_11_noirceur_terrain.png",
  "frames": 5,
  "w": 79,
  "h": 41
 }
}

# Sorts à effet de terrain entier. "manual" = déclenché à la main par
# HexGrid (le sort décide lui-même de la teinte).
const TERRAIN_SPELLS := {
	"Équilibre parfait": {"terrain": "equilibre_parfait", "fps": 5.0, "tint": Color(1, 1, 1, 1)},
	"Invoque la balance de l'univers": {"terrain": "equilibre_parfait", "fps": 5.0, "manual": true},
}

# Sorts sans planche dédiée : on emprunte projectile / impact à d'autres sorts.
const BORROW := {}

static func get_fx(spell_name: String) -> Dictionary:
	if SPELLS.has(spell_name):
		return SPELLS[spell_name]
	if BORROW.has(spell_name):
		var b: Dictionary = BORROW[spell_name]
		var out := {}
		var pj: Dictionary = SpellFxClasses.SPELLS.get(String(b["projectile"]), {}).get("projectile", {})
		var im: Dictionary = SpellFxClasses.SPELLS.get(String(b["impact"]), {}).get("impact", {})
		if not pj.is_empty():
			var p := pj.duplicate()
			p["scale"] = float(p.get("scale", 1.0)) * (1.0 + 0.5 * float(b["k"]))
			out["projectile"] = p
		if not im.is_empty():
			var i := im.duplicate()
			i["scale"] = float(i.get("scale", 1.0)) * float(b["k"])
			out["impact"] = i
		return out
	return SpellFxClasses.SPELLS.get(spell_name, {})

static func has_fx(spell_name: String) -> bool:
	return SPELLS.has(spell_name) or TERRAIN_SPELLS.has(spell_name) or SpellFxClasses.SPELLS.has(spell_name) or BORROW.has(spell_name)

# Boucle d'état par identifiant (priorité aux boucles du Prêtre).
static func get_loop(id: String) -> Dictionary:
	if LOOPS.has(id):
		return LOOPS[id]
	return SpellFxClasses.LOOPS.get(id, {})

# Construit les SpriteFrames d'une bande ("file", "frames", "w", "h", "fps").
# Renvoie null si le fichier n'existe pas (les animations manquantes sont
# simplement ignorées, jamais d'erreur en combat).
static func make_frames(entry: Dictionary, looped: bool, fps_override: float = -1.0) -> SpriteFrames:
	var fname: String = String(entry.get("file", ""))
	var path: String = DIR + fname
	if fname.begins_with("classes/"):
		# Tolère plusieurs emplacements du dossier (selon où le zip a été dézippé).
		var base: String = fname.substr(8)
		path = ""
		for d in ["res://assets/vfx/classes/", "res://assets/vfx/assets_vfx_classes/", "res://assets/vfx/pretre/", "res://assets/vfx/", "res://assets/vfx/classes/assets_vfx_classes/", "res://assets_vfx_classes/"]:
			if ResourceLoader.exists(d + base):
				path = d + base
				break
	if path == "" or not ResourceLoader.exists(path):
		if fname != "":
			push_warning("SpellFx : planche introuvable : " + fname)
		return null
	var tex: Texture2D = load(path)
	if tex == null:
		return null
	var frames := SpriteFrames.new()
	if frames.has_animation("default"):
		frames.remove_animation("default")
	frames.add_animation("play")
	frames.set_animation_loop("play", looped)
	frames.set_animation_speed("play", fps_override if fps_override > 0.0 else float(entry.get("fps", 10.0)))
	var w: int = int(entry.get("w", 64))
	var h: int = int(entry.get("h", 64))
	for i in range(int(entry.get("frames", 1))):
		var atlas := AtlasTexture.new()
		atlas.atlas = tex
		atlas.region = Rect2(i * w, 0, w, h)
		frames.add_frame("play", atlas)
	return frames
