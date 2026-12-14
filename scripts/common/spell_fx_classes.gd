extends RefCounted
class_name SpellFxClasses

# Généré : animations des classes (Walkyrie, Elfe, Barde, Archéologue, Forgeur, Conservateur, Mage).
# Fichiers dans res://assets/vfx/classes/ (voir SpellFx.make_frames).

const SPELLS := {
	"Soin des blessures légères": {
		"impact": {
			"file": "classes/walkyrie_01_soin_blessures_legeres_imp.png",
			"frames": 8,
			"w": 88,
			"h": 60,
			"cx": -1.5,
			"cy": -0.5,
			"fps": 10,
			"scale": 1.52,
			"uw": 82
		},
		"projectile": {
			"file": "classes/walkyrie_01_soin_blessures_legeres_proj.png",
			"frames": 4,
			"w": 48,
			"h": 48,
			"cx": -0.5,
			"cy": -0.5,
			"fps": 12,
			"scale": 1.0,
			"uw": 42
		}
	},
	"Rayon de lumière": {
		"impact": {
			"file": "classes/walkyrie_02_rayon_de_lumiere_imp.png",
			"frames": 8,
			"w": 82,
			"h": 60,
			"cx": 0.0,
			"cy": -1.5,
			"fps": 10,
			"scale": 1.54,
			"uw": 81
		},
		"projectile": {
			"file": "classes/walkyrie_02_rayon_de_lumiere_proj.png",
			"frames": 4,
			"w": 64,
			"h": 56,
			"cx": -1.0,
			"cy": -0.5,
			"fps": 12,
			"scale": 1.0,
			"uw": 59
		}
	},
	"Laser purificateur": {
		"beam": {
			"file": "classes/walkyrie_03_laser_purificateur_zone.png",
			"frames": 8,
			"w": 148,
			"h": 77,
			"cx": -0.5,
			"cy": 0.5,
			"fps": 8,
			"scale": 2.2,
			"uw": 148
		}
	},
	"Courroux du ciel": {
		"impact": {
			"file": "classes/walkyrie_04_courroux_du_ciel_imp.png",
			"frames": 8,
			"w": 87,
			"h": 60,
			"cx": -2.0,
			"cy": -0.5,
			"fps": 10,
			"scale": 1.69,
			"uw": 74
		},
		"projectile": {
			"file": "classes/walkyrie_04_courroux_du_ciel_proj.png",
			"frames": 4,
			"w": 48,
			"h": 48,
			"cx": -0.5,
			"cy": -1.0,
			"fps": 12,
			"scale": 1.0,
			"uw": 18
		}
	},
	"Arme céleste": {
		"impact": {
			"file": "classes/walkyrie_05_arme_celeste_imp.png",
			"frames": 8,
			"w": 86,
			"h": 52,
			"cx": -1.0,
			"cy": -1.5,
			"fps": 10,
			"scale": 1.87,
			"uw": 67
		},
		"projectile": {
			"file": "classes/walkyrie_05_arme_celeste_proj.png",
			"frames": 4,
			"w": 56,
			"h": 48,
			"cx": -0.5,
			"cy": -0.5,
			"fps": 12,
			"scale": 1.0,
			"uw": 50
		}
	},
	"Protection divine": {
		"impact": {
			"file": "classes/walkyrie_06_protection_divine_imp.png",
			"frames": 8,
			"w": 84,
			"h": 39,
			"cx": 0.0,
			"cy": -0.5,
			"fps": 10,
			"scale": 2.0,
			"uw": 61
		}
	},
	"Soin des blessures majeures": {
		"impact": {
			"file": "classes/walkyrie_07_soin_blessures_majeures_imp.png",
			"frames": 8,
			"w": 84,
			"h": 51,
			"cx": -0.5,
			"cy": -0.5,
			"fps": 10,
			"scale": 1.56,
			"uw": 80
		},
		"projectile": {
			"file": "classes/walkyrie_07_soin_blessures_majeures_proj.png",
			"frames": 4,
			"w": 56,
			"h": 48,
			"cx": -1.0,
			"cy": -0.5,
			"fps": 12,
			"scale": 1.0,
			"uw": 49
		}
	},
	"Bouclier de paix": {
		"impact": {
			"file": "classes/walkyrie_08_bouclier_de_paix_imp.png",
			"frames": 8,
			"w": 83,
			"h": 39,
			"cx": 0.0,
			"cy": -0.5,
			"fps": 10,
			"scale": 1.6,
			"uw": 78
		}
	},
	"Jugement divin": {
		"impact": {
			"file": "classes/walkyrie_09_jugement_divin_imp.png",
			"frames": 8,
			"w": 84,
			"h": 37,
			"cx": -0.5,
			"cy": -0.5,
			"fps": 10,
			"scale": 1.64,
			"uw": 76
		}
	},
	"Grâce du ciel": {
		"impact": {
			"file": "classes/walkyrie_10_grace_du_ciel_imp.png",
			"frames": 8,
			"w": 85,
			"h": 38,
			"cx": -1.0,
			"cy": -0.5,
			"fps": 10,
			"scale": 1.69,
			"uw": 74
		}
	},
	"Soin de la forêt": {
		"impact": {
			"file": "classes/elfe_11_soin_de_la_foret_imp.png",
			"frames": 8,
			"w": 85,
			"h": 55,
			"cx": -1.0,
			"cy": -0.5,
			"fps": 10,
			"scale": 1.89,
			"uw": 66
		},
		"projectile": {
			"file": "classes/elfe_11_soin_de_la_foret_proj.png",
			"frames": 4,
			"w": 48,
			"h": 48,
			"cx": -1.0,
			"cy": -1.0,
			"fps": 12,
			"scale": 1.0,
			"uw": 45
		}
	},
	"Restauration de la nature": {
		"impact": {
			"file": "classes/elfe_12_restauration_de_la_nature_imp.png",
			"frames": 8,
			"w": 83,
			"h": 56,
			"cx": -2.0,
			"cy": 2.0,
			"fps": 10,
			"scale": 1.84,
			"uw": 68
		},
		"projectile": {
			"file": "classes/elfe_12_restauration_de_la_nature_proj.png",
			"frames": 4,
			"w": 48,
			"h": 48,
			"cx": -0.5,
			"cy": -1.0,
			"fps": 12,
			"scale": 1.0,
			"uw": 36
		}
	},
	"Purge": {
		"impact": {
			"file": "classes/elfe_13_purge_imp.png",
			"frames": 8,
			"w": 83,
			"h": 60,
			"cx": -1.5,
			"cy": -0.5,
			"fps": 10,
			"scale": 1.62,
			"uw": 77
		}
	},
	"Soin sylvestre": {
		"impact": {
			"file": "classes/elfe_14_soin_sylvestre_imp.png",
			"frames": 8,
			"w": 82,
			"h": 65,
			"cx": -1.0,
			"cy": -0.5,
			"fps": 10,
			"scale": 1.62,
			"uw": 75
		},
		"projectile": {
			"file": "classes/elfe_14_soin_sylvestre_proj.png",
			"frames": 4,
			"w": 64,
			"h": 64,
			"cx": -1.0,
			"cy": -1.0,
			"fps": 12,
			"scale": 1.0,
			"uw": 57
		}
	},
	"Tapis de ronce": {
		"impact": {
			"file": "classes/elfe_15_tapis_de_ronce_imp.png",
			"frames": 8,
			"w": 83,
			"h": 61,
			"cx": -1.0,
			"cy": -0.5,
			"fps": 10,
			"scale": 1.56,
			"uw": 80
		}
	},
	"Lasso de lianes": {
		"impact": {
			"file": "classes/elfe_16_lasso_de_lianes_imp.png",
			"frames": 8,
			"w": 82,
			"h": 70,
			"cx": -0.5,
			"cy": -0.5,
			"fps": 10,
			"scale": 1.5,
			"uw": 82
		},
		"projectile": {
			"file": "classes/elfe_16_lasso_de_lianes_proj.png",
			"frames": 4,
			"w": 64,
			"h": 48,
			"cx": -1.0,
			"cy": -1.0,
			"fps": 12,
			"scale": 1.0,
			"uw": 59
		}
	},
	"Revitalisation": {
		"impact": {
			"file": "classes/elfe_17_revitalisation_imp.png",
			"frames": 8,
			"w": 83,
			"h": 72,
			"cx": -0.5,
			"cy": -0.5,
			"fps": 10,
			"scale": 1.46,
			"uw": 73
		}
	},
	"Ent protecteur des sylvains": {
		"impact": {
			"file": "classes/elfe_18_ent_protecteur_zone.png",
			"frames": 8,
			"w": 200,
			"h": 105,
			"cx": -1.0,
			"cy": -0.5,
			"fps": 8,
			"scale": 2.2,
			"uw": 179
		}
	},
	"Fortissimo": {
		"impact": {
			"file": "classes/barde_19_fortissimo_imp.png",
			"frames": 8,
			"w": 82,
			"h": 54,
			"cx": -1.5,
			"cy": -0.5,
			"fps": 10,
			"scale": 1.64,
			"uw": 76
		},
		"projectile": {
			"file": "classes/barde_19_fortissimo_proj.png",
			"frames": 4,
			"w": 48,
			"h": 48,
			"cx": -0.5,
			"cy": -1.0,
			"fps": 12,
			"scale": 1.0,
			"uw": 46
		}
	},
	"Legato": {
		"impact": {
			"file": "classes/barde_20_legato_imp.png",
			"frames": 8,
			"w": 82,
			"h": 48,
			"cx": -1.0,
			"cy": -0.5,
			"fps": 10,
			"scale": 1.92,
			"uw": 65
		},
		"projectile": {
			"file": "classes/barde_20_legato_proj.png",
			"frames": 4,
			"w": 56,
			"h": 48,
			"cx": -1.0,
			"cy": -1.0,
			"fps": 12,
			"scale": 1.0,
			"uw": 53
		}
	},
	"Maestoso": {
		"impact": {
			"file": "classes/barde_21_maestoso_imp.png",
			"frames": 8,
			"w": 82,
			"h": 50,
			"cx": -0.5,
			"cy": -0.5,
			"fps": 10,
			"scale": 1.52,
			"uw": 82
		},
		"projectile": {
			"file": "classes/barde_21_maestoso_proj.png",
			"frames": 4,
			"w": 48,
			"h": 48,
			"cx": -0.5,
			"cy": -0.5,
			"fps": 12,
			"scale": 1.0,
			"uw": 48
		}
	},
	"Molto": {
		"impact": {
			"file": "classes/barde_22_molto_imp.png",
			"frames": 8,
			"w": 82,
			"h": 50,
			"cx": -1.0,
			"cy": -0.5,
			"fps": 10,
			"scale": 1.58,
			"uw": 79
		},
		"projectile": {
			"file": "classes/barde_22_molto_proj.png",
			"frames": 4,
			"w": 56,
			"h": 48,
			"cx": -1.0,
			"cy": -0.5,
			"fps": 12,
			"scale": 1.0,
			"uw": 55
		}
	},
	"Adagio": {
		"impact": {
			"file": "classes/barde_23_adagio_res.png",
			"frames": 6,
			"w": 78,
			"h": 57,
			"cx": -0.5,
			"cy": -0.5,
			"fps": 9,
			"scale": 1.79,
			"uw": 70
		},
		"prep": {
			"file": "classes/barde_23_adagio_prep.png",
			"frames": 7,
			"w": 66,
			"h": 57,
			"cx": -1.5,
			"cy": -0.5,
			"fps": 8,
			"scale": 1.98,
			"uw": 50
		}
	},
	"Tranquillo": {
		"impact": {
			"file": "classes/barde_24_tranquillo_imp.png",
			"frames": 8,
			"w": 82,
			"h": 41,
			"cx": 0.5,
			"cy": -0.5,
			"fps": 10,
			"scale": 2.0,
			"uw": 60
		},
		"projectile": {
			"file": "classes/barde_24_tranquillo_proj.png",
			"frames": 4,
			"w": 48,
			"h": 48,
			"cx": -1.0,
			"cy": -1.0,
			"fps": 12,
			"scale": 1.0,
			"uw": 39
		}
	},
	"Meno": {
		"impact": {
			"file": "classes/barde_25_meno_imp.png",
			"frames": 8,
			"w": 82,
			"h": 42,
			"cx": -0.5,
			"cy": -0.5,
			"fps": 10,
			"scale": 1.95,
			"uw": 64
		},
		"projectile": {
			"file": "classes/barde_25_meno_proj.png",
			"frames": 4,
			"w": 48,
			"h": 48,
			"cx": -0.5,
			"cy": -1.0,
			"fps": 12,
			"scale": 1.0,
			"uw": 24
		}
	},
	"Rubato": {
		"impact": {
			"file": "classes/barde_26_rubato_imp.png",
			"frames": 8,
			"w": 82,
			"h": 42,
			"cx": -1.0,
			"cy": -0.5,
			"fps": 10,
			"scale": 2.0,
			"uw": 59
		},
		"projectile": {
			"file": "classes/barde_26_rubato_proj.png",
			"frames": 4,
			"w": 48,
			"h": 48,
			"cx": -1.0,
			"cy": -0.5,
			"fps": 12,
			"scale": 1.0,
			"uw": 45
		}
	},
	"Vivace": {
		"impact": {
			"file": "classes/barde_27_vivace_imp.png",
			"frames": 8,
			"w": 82,
			"h": 36,
			"cx": -1.0,
			"cy": -0.5,
			"fps": 10,
			"scale": 2.0,
			"uw": 61
		}
	},
	"Slancio": {
		"impact": {
			"file": "classes/barde_28_slancio_imp.png",
			"frames": 8,
			"w": 82,
			"h": 39,
			"cx": -2.0,
			"cy": -0.5,
			"fps": 10,
			"scale": 1.92,
			"uw": 65
		},
		"projectile": {
			"file": "classes/barde_28_slancio_proj.png",
			"frames": 4,
			"w": 48,
			"h": 48,
			"cx": -1.0,
			"cy": -0.5,
			"fps": 12,
			"scale": 1.0,
			"uw": 43
		}
	},
	"Subito": {
		"impact": {
			"file": "classes/barde_29_subito_imp.png",
			"frames": 8,
			"w": 82,
			"h": 27,
			"cx": -2.0,
			"cy": -0.5,
			"fps": 10,
			"scale": 2.0,
			"uw": 59
		}
	},
	"Parchemin de Griffe Spectrale": {
		"impact": {
			"file": "classes/archeo_30_griffe_spectrale_imp.png",
			"frames": 9,
			"w": 90,
			"h": 50,
			"cx": -1.0,
			"cy": 0.0,
			"fps": 10,
			"scale": 1.71,
			"uw": 73
		},
		"projectile": {
			"file": "classes/archeo_30_griffe_spectrale_proj.png",
			"frames": 5,
			"w": 64,
			"h": 48,
			"cx": -1.0,
			"cy": -0.5,
			"fps": 12,
			"scale": 1.0,
			"uw": 57
		},
		"cast": {
			"file": "classes/archeo_30_griffe_spectrale_cast.png",
			"frames": 4,
			"w": 64,
			"h": 48,
			"cx": -0.5,
			"cy": -0.5,
			"fps": 8,
			"scale": 0.8,
			"uw": 62
		}
	},
	"Manuscrit de l'Esprit Berzerk": {
		"impact": {
			"file": "classes/archeo_31_esprit_berzerk_imp.png",
			"frames": 6,
			"w": 66,
			"h": 52,
			"cx": -0.5,
			"cy": -0.5,
			"fps": 10,
			"scale": 2.0,
			"uw": 60
		},
		"projectile": {
			"file": "classes/archeo_31_esprit_berzerk_proj.png",
			"frames": 5,
			"w": 96,
			"h": 48,
			"cx": -1.0,
			"cy": -1.0,
			"fps": 12,
			"scale": 1.0,
			"uw": 89
		},
		"cast": {
			"file": "classes/archeo_31_esprit_berzerk_cast.png",
			"frames": 4,
			"w": 64,
			"h": 48,
			"cx": -1.0,
			"cy": -0.5,
			"fps": 8,
			"scale": 0.8,
			"uw": 57
		}
	},
	"Traité du Stimulant de combat": {
		"impact": {
			"file": "classes/archeo_32_stimulant_de_combat_imp.png",
			"frames": 8,
			"w": 93,
			"h": 53,
			"cx": -2.5,
			"cy": -0.5,
			"fps": 10,
			"scale": 1.58,
			"uw": 79
		},
		"projectile": {
			"file": "classes/archeo_32_stimulant_de_combat_proj.png",
			"frames": 6,
			"w": 48,
			"h": 48,
			"cx": -0.5,
			"cy": -1.0,
			"fps": 12,
			"scale": 1.0,
			"uw": 38
		},
		"cast": {
			"file": "classes/archeo_32_stimulant_de_combat_cast.png",
			"frames": 4,
			"w": 56,
			"h": 48,
			"cx": -0.5,
			"cy": -1.0,
			"fps": 8,
			"scale": 0.8,
			"uw": 54
		}
	},
	"Essai sur la protection magique": {
		"impact": {
			"file": "classes/archeo_33_protection_magique_imp.png",
			"frames": 5,
			"w": 81,
			"h": 60,
			"cx": -1.0,
			"cy": -0.5,
			"fps": 10,
			"scale": 1.64,
			"uw": 76
		},
		"projectile": {
			"file": "classes/archeo_33_protection_magique_proj.png",
			"frames": 6,
			"w": 48,
			"h": 48,
			"cx": -1.0,
			"cy": -0.5,
			"fps": 12,
			"scale": 1.0,
			"uw": 39
		},
		"cast": {
			"file": "classes/archeo_33_protection_magique_cast.png",
			"frames": 4,
			"w": 64,
			"h": 56,
			"cx": -1.0,
			"cy": -0.5,
			"fps": 8,
			"scale": 0.8,
			"uw": 61
		}
	},
	"Traité sur la Revitalisation": {
		"impact": {
			"file": "classes/archeo_34_revitalisation_imp.png",
			"frames": 10,
			"w": 119,
			"h": 53,
			"cx": -0.5,
			"cy": -0.5,
			"fps": 10,
			"scale": 1.13,
			"uw": 111
		},
		"cast": {
			"file": "classes/archeo_34_revitalisation_cast.png",
			"frames": 4,
			"w": 72,
			"h": 48,
			"cx": -1.0,
			"cy": -1.0,
			"fps": 8,
			"scale": 0.8,
			"uw": 71
		}
	},
	"Parchemin de grande Griffe Spectrale": {
		"impact": {
			"file": "classes/archeo_35_grande_griffe_spectrale_imp.png",
			"frames": 8,
			"w": 97,
			"h": 62,
			"cx": -1.0,
			"cy": -0.5,
			"fps": 10,
			"scale": 1.42,
			"uw": 88
		},
		"projectile": {
			"file": "classes/archeo_35_grande_griffe_spectrale_proj.png",
			"frames": 5,
			"w": 80,
			"h": 56,
			"cx": -1.0,
			"cy": -0.5,
			"fps": 12,
			"scale": 1.0,
			"uw": 75
		},
		"cast": {
			"file": "classes/archeo_35_grande_griffe_spectrale_cast.png",
			"frames": 4,
			"w": 64,
			"h": 56,
			"cx": -1.0,
			"cy": -1.0,
			"fps": 8,
			"scale": 0.8,
			"uw": 57
		}
	},
	"Parchemin de Croc de la mort": {
		"impact": {
			"file": "classes/archeo_36_croc_de_la_mort_imp.png",
			"frames": 8,
			"w": 200,
			"h": 61,
			"cx": 2.0,
			"cy": -0.5,
			"fps": 10,
			"scale": 0.68,
			"uw": 185
		},
		"cast": {
			"file": "classes/archeo_36_croc_de_la_mort_cast.png",
			"frames": 4,
			"w": 64,
			"h": 56,
			"cx": -0.5,
			"cy": -0.5,
			"fps": 8,
			"scale": 0.8,
			"uw": 62
		}
	},
	"Contrat de l'Ame du Berserk": {
		"impact": {
			"file": "classes/archeo_37_ame_du_berserk_imp.png",
			"frames": 7,
			"w": 114,
			"h": 51,
			"cx": -1.5,
			"cy": -0.5,
			"fps": 10,
			"scale": 1.23,
			"uw": 102
		},
		"cast": {
			"file": "classes/archeo_37_ame_du_berserk_cast.png",
			"frames": 4,
			"w": 64,
			"h": 48,
			"cx": -1.0,
			"cy": -1.0,
			"fps": 8,
			"scale": 0.8,
			"uw": 59
		}
	},
	"Contrat de Damoclès": {
		"impact": {
			"file": "classes/archeo_38_damocles_res.png",
			"frames": 5,
			"w": 87,
			"h": 60,
			"cx": 0.5,
			"cy": -0.5,
			"fps": 9,
			"scale": 1.51,
			"uw": 83
		},
		"prep": {
			"file": "classes/archeo_38_damocles_prep.png",
			"frames": 5,
			"w": 88,
			"h": 60,
			"cx": -1.0,
			"cy": -0.5,
			"fps": 8,
			"scale": 1.75,
			"uw": 69
		},
		"cast": {
			"file": "classes/archeo_38_damocles_cast.png",
			"frames": 4,
			"w": 56,
			"h": 56,
			"cx": -0.5,
			"cy": -0.5,
			"fps": 8,
			"scale": 0.8,
			"uw": 56
		}
	},
	"Rune de protection": {
		"impact": {
			"file": "classes/forgeur_39_rune_protection_imp.png",
			"frames": 8,
			"w": 91,
			"h": 161,
			"cx": -0.5,
			"cy": -0.5,
			"fps": 10,
			"scale": 0.65,
			"uw": 91
		},
		"cast": {
			"file": "classes/forgeur_39_rune_protection_cast.png",
			"frames": 4,
			"w": 64,
			"h": 104,
			"cx": -1.0,
			"cy": -0.5,
			"fps": 8,
			"scale": 0.8,
			"uw": 61
		}
	},
	"Rune de protection magique": {
		"impact": {
			"file": "classes/forgeur_40_rune_protection_magique_imp.png",
			"frames": 8,
			"w": 89,
			"h": 162,
			"cx": -1.0,
			"cy": -1.0,
			"fps": 10,
			"scale": 0.65,
			"uw": 84
		},
		"cast": {
			"file": "classes/forgeur_40_rune_protection_magique_cast.png",
			"frames": 4,
			"w": 64,
			"h": 96,
			"cx": -1.0,
			"cy": -0.5,
			"fps": 8,
			"scale": 0.8,
			"uw": 59
		}
	},
	"Rune de combat": {
		"impact": {
			"file": "classes/forgeur_41_rune_combat_imp.png",
			"frames": 8,
			"w": 92,
			"h": 161,
			"cx": -0.5,
			"cy": -0.5,
			"fps": 10,
			"scale": 0.65,
			"uw": 92
		},
		"cast": {
			"file": "classes/forgeur_41_rune_combat_cast.png",
			"frames": 4,
			"w": 56,
			"h": 104,
			"cx": -0.5,
			"cy": -1.0,
			"fps": 8,
			"scale": 0.8,
			"uw": 54
		}
	},
	"Rune d'invulnérabilité": {
		"impact": {
			"file": "classes/forgeur_42_rune_invulnerabilite_imp.png",
			"frames": 7,
			"w": 130,
			"h": 139,
			"cx": -1.5,
			"cy": -2.5,
			"fps": 10,
			"scale": 0.78,
			"uw": 128
		},
		"cast": {
			"file": "classes/forgeur_42_rune_invulnerabilite_cast.png",
			"frames": 4,
			"w": 64,
			"h": 80,
			"cx": -1.0,
			"cy": -1.0,
			"fps": 8,
			"scale": 0.8,
			"uw": 59
		}
	},
	"Traité sur la restauration des EA": {
		"impact": {
			"file": "classes/conserv_43_restauration_ea_imp.png",
			"frames": 8,
			"w": 93,
			"h": 150,
			"cx": -1.0,
			"cy": 0.0,
			"fps": 10,
			"scale": 0.74,
			"uw": 86
		},
		"projectile": {
			"file": "classes/conserv_43_restauration_ea_proj.png",
			"frames": 6,
			"w": 56,
			"h": 104,
			"cx": -1.0,
			"cy": -1.0,
			"fps": 12,
			"scale": 1.0,
			"uw": 49
		},
		"cast": {
			"file": "classes/conserv_43_restauration_ea_cast.png",
			"frames": 4,
			"w": 72,
			"h": 120,
			"cx": -0.5,
			"cy": -0.5,
			"fps": 8,
			"scale": 0.8,
			"uw": 68
		}
	},
	"Traité sur les Gantelets du Berserk": {
		"impact": {
			"file": "classes/conserv_44_gantelets_berserk_imp.png",
			"frames": 8,
			"w": 87,
			"h": 157,
			"cx": -0.5,
			"cy": -2.0,
			"fps": 10,
			"scale": 0.68,
			"uw": 77
		},
		"cast": {
			"file": "classes/conserv_44_gantelets_berserk_cast.png",
			"frames": 4,
			"w": 72,
			"h": 104,
			"cx": -1.0,
			"cy": -0.5,
			"fps": 8,
			"scale": 0.8,
			"uw": 67
		}
	},
	"Essai sur la cryogénisation": {
		"impact": {
			"file": "classes/conserv_45_cryogenisation_imp.png",
			"frames": 8,
			"w": 60,
			"h": 156,
			"cx": -0.5,
			"cy": -1.5,
			"fps": 10,
			"scale": 0.75,
			"uw": 60
		},
		"cast": {
			"file": "classes/conserv_45_cryogenisation_cast.png",
			"frames": 4,
			"w": 72,
			"h": 104,
			"cx": -0.5,
			"cy": -1.0,
			"fps": 8,
			"scale": 0.8,
			"uw": 68
		}
	},
	"Cryogénisation": {
		"impact": {
			"file": "classes/conserv_45_cryogenisation_imp.png",
			"frames": 8,
			"w": 60,
			"h": 156,
			"cx": -0.5,
			"cy": -1.5,
			"fps": 10,
			"scale": 0.75,
			"uw": 60
		},
		"cast": {
			"file": "classes/conserv_45_cryogenisation_cast.png",
			"frames": 4,
			"w": 72,
			"h": 104,
			"cx": -0.5,
			"cy": -1.0,
			"fps": 8,
			"scale": 0.8,
			"uw": 68
		}
	},
	"Parchemin de fracture sysmique": {
		"beam": {
			"file": "classes/conserv_46_fracture_sysmique_zone.png",
			"frames": 15,
			"w": 77,
			"h": 149,
			"cx": -0.5,
			"cy": 1.0,
			"fps": 8,
			"scale": 2.11,
			"uw": 77
		},
		"cast": {
			"file": "classes/conserv_46_fracture_sysmique_cast.png",
			"frames": 4,
			"w": 72,
			"h": 96,
			"cx": -1.0,
			"cy": -1.0,
			"fps": 8,
			"scale": 0.8,
			"uw": 67
		}
	},
	"Soin mineur": {
		"impact": {
			"file": "classes/mage_04_soin_mineur_imp.png",
			"frames": 8,
			"w": 141,
			"h": 150,
			"cx": -2.0,
			"cy": -9.5,
			"fps": 10,
			"scale": 1.01,
			"uw": 112
		},
		"projectile": {
			"file": "classes/mage_04_soin_mineur_proj.png",
			"frames": 4,
			"w": 96,
			"h": 48,
			"cx": -1.0,
			"cy": -1.0,
			"fps": 12,
			"scale": 1.0,
			"uw": 89
		}
	},
	"Restauration PA": {
		"impact": {
			"file": "classes/mage_05_restauration_pa_imp.png",
			"frames": 8,
			"w": 132,
			"h": 145,
			"cx": -2.0,
			"cy": -3.0,
			"fps": 10,
			"scale": 0.82,
			"uw": 101
		},
		"projectile": {
			"file": "classes/mage_05_restauration_pa_proj.png",
			"frames": 4,
			"w": 88,
			"h": 72,
			"cx": -1.0,
			"cy": -1.0,
			"fps": 12,
			"scale": 1.0,
			"uw": 87
		}
	},
	"Soin majeur": {
		"impact": {
			"file": "classes/mage_07_soin_majeur_imp.png",
			"frames": 8,
			"w": 133,
			"h": 145,
			"cx": -0.5,
			"cy": -6.0,
			"fps": 10,
			"scale": 0.82,
			"uw": 115
		},
		"projectile": {
			"file": "classes/mage_07_soin_majeur_proj.png",
			"frames": 4,
			"w": 96,
			"h": 64,
			"cx": -0.5,
			"cy": -0.5,
			"fps": 12,
			"scale": 1.0,
			"uw": 96
		}
	},
	"Ras de marée": {
		"beam": {
			"file": "classes/mage_08_ras_maree_beam.png",
			"frames": 8,
			"w": 188,
			"h": 145,
			"cx": -0.5,
			"cy": -4.5,
			"fps": 10,
			"scale": 0.66,
			"uw": 188
		}
	},
	"Eclair en chaine": {
		"beam": {
			"file": "classes/mage_37_eclair_chaine_beam.png",
			"frames": 1,
			"w": 570,
			"h": 110,
			"cx": -4.0,
			"cy": 0.0,
			"fps": 3,
			"scale": 0.5,
			"uw": 563
		},
		"impact": {
			"file": "classes/mage_37_eclair_chaine_imp.png",
			"frames": 6,
			"w": 91,
			"h": 110,
			"cx": -0.5,
			"cy": -10.0,
			"fps": 10,
			"scale": 1.15,
			"uw": 77
		},
		"prep": {
			"file": "classes/mage_37_eclair_chaine_prep.png",
			"frames": 5,
			"w": 86,
			"h": 110,
			"cx": -6.0,
			"cy": -1.5,
			"fps": 8,
			"scale": 1.5,
			"uw": 61
		}
	},
	"Invisibilité": {
		"impact": {
			"file": "classes/mage_57_invisibilite_imp.png",
			"frames": 7,
			"w": 93,
			"h": 82,
			"cx": -1.0,
			"cy": -3.0,
			"fps": 10,
			"scale": 1.4,
			"uw": 72
		}
	},
	"Intangibilité": {
		"impact": {
			"file": "classes/mage_58_intangibilite_imp.png",
			"frames": 5,
			"w": 88,
			"h": 93,
			"cx": -0.5,
			"cy": -0.5,
			"fps": 10,
			"scale": 1.18,
			"uw": 76
		},
		"prep": {
			"file": "classes/mage_58_intangibilite_prep.png",
			"frames": 6,
			"w": 93,
			"h": 93,
			"cx": -0.5,
			"cy": 1.0,
			"fps": 8,
			"scale": 1.31,
			"uw": 77
		}
	},
	"Marchant de sable": {
		"impact": {
			"file": "classes/mage_59_marchand_sable_imp.png",
			"frames": 9,
			"w": 125,
			"h": 95,
			"cx": 0.5,
			"cy": -3.5,
			"fps": 10,
			"scale": 1.21,
			"uw": 101
		},
		"prep": {
			"file": "classes/mage_59_marchand_sable_prep.png",
			"frames": 5,
			"w": 107,
			"h": 95,
			"cx": -1.5,
			"cy": 4.5,
			"fps": 8,
			"scale": 1.44,
			"uw": 85
		}
	},
	"Sablage": {
		"impact": {
			"file": "classes/mage_61_sablage_imp.png",
			"frames": 8,
			"w": 115,
			"h": 85,
			"cx": -2.5,
			"cy": -1.5,
			"fps": 10,
			"scale": 1.47,
			"uw": 85
		},
		"prep": {
			"file": "classes/mage_61_sablage_prep.png",
			"frames": 5,
			"w": 135,
			"h": 85,
			"cx": -3.5,
			"cy": -2.0,
			"fps": 8,
			"scale": 1.11,
			"uw": 113
		}
	},
	"Renforcement d'armes": {
		"impact": {
			"file": "classes/mage_62_renforcement_armes_imp.png",
			"frames": 8,
			"w": 126,
			"h": 110,
			"cx": -1.0,
			"cy": -0.5,
			"fps": 10,
			"scale": 0.95,
			"uw": 101
		},
		"prep": {
			"file": "classes/mage_62_renforcement_armes_prep.png",
			"frames": 5,
			"w": 122,
			"h": 110,
			"cx": -6.5,
			"cy": 6.5,
			"fps": 8,
			"scale": 1.09,
			"uw": 102
		}
	},
	"Epée de Damocles": {
		"impact": {
			"file": "classes/mage_63_damocles_res.png",
			"frames": 7,
			"w": 101,
			"h": 103,
			"cx": -1.5,
			"cy": -3.0,
			"fps": 9,
			"scale": 1.07,
			"uw": 91
		},
		"prep": {
			"file": "classes/mage_63_damocles_prep.png",
			"frames": 8,
			"w": 108,
			"h": 103,
			"cx": -1.5,
			"cy": -3.0,
			"fps": 8,
			"scale": 1.07,
			"uw": 82
		}
	},
	"Détection de zone": {
		"impact": {
			"file": "classes/mage_65_detection_zone_imp.png",
			"frames": 9,
			"w": 150,
			"h": 105,
			"cx": -0.5,
			"cy": 1.5,
			"fps": 10,
			"scale": 0.91,
			"uw": 138
		}
	},
	"Onde de choc": {
		"beam": {
			"file": "classes/mage_66_onde_choc_beam.png",
			"frames": 6,
			"w": 497,
			"h": 130,
			"cx": -0.5,
			"cy": 6.0,
			"fps": 10,
			"scale": 0.5,
			"uw": 497
		},
		"impact": {
			"file": "classes/mage_66_onde_choc_imp.png",
			"frames": 6,
			"w": 296,
			"h": 130,
			"cx": -2.0,
			"cy": -0.5,
			"fps": 10,
			"scale": 0.5,
			"uw": 289
		}
	},
	"Arges": {
		"beam": {
			"file": "classes/mage_arges_beam.png",
			"frames": 6,
			"w": 220,
			"h": 123,
			"cx": 1.5,
			"cy": 20.0,
			"fps": 10,
			"scale": 0.6,
			"uw": 210
		},
		"impact": {
			"file": "classes/mage_arges_imp.png",
			"frames": 6,
			"w": 139,
			"h": 123,
			"cx": 1.0,
			"cy": 2.5,
			"fps": 10,
			"scale": 0.9,
			"uw": 118
		}
	},
	"Brontes": {
		"impact": {
			"file": "classes/mage_brontes_imp.png",
			"frames": 8,
			"w": 184,
			"h": 147,
			"cx": -5.0,
			"cy": 12.5,
			"fps": 10,
			"scale": 0.74,
			"uw": 169
		},
		"prep": {
			"file": "classes/mage_brontes_prep.png",
			"frames": 6,
			"w": 143,
			"h": 147,
			"cx": 2.5,
			"cy": 10.5,
			"fps": 8,
			"scale": 0.84,
			"uw": 131
		}
	},
	"Steropes": {
		"impact": {
			"file": "classes/mage_steropes_imp.png",
			"frames": 8,
			"w": 166,
			"h": 144,
			"cx": -0.5,
			"cy": -0.5,
			"fps": 10,
			"scale": 0.73,
			"uw": 166
		},
		"prep": {
			"file": "classes/mage_steropes_prep.png",
			"frames": 6,
			"w": 147,
			"h": 144,
			"cx": 0.5,
			"cy": -0.5,
			"fps": 8,
			"scale": 0.73,
			"uw": 145
		}
	},
	"Volée de glace": {
		"impact": {
			"file": "classes/mage_volee_glace_zone.png",
			"frames": 8,
			"w": 1172,
			"h": 182,
			"cx": 0.5,
			"cy": -0.5,
			"fps": 8,
			"scale": 0.6,
			"uw": 1170
		}
	},
	"Frappe puissante": {
		"impact": {
			"file": "classes/cl_01_frappe_puissante_imp.png",
			"frames": 8,
			"w": 84,
			"h": 57,
			"cx": 1.5,
			"cy": -1.5,
			"fps": 10,
			"scale": 1.91,
			"uw": 64
		}
	},
	"Tourbillon": {
		"zone": {
			"file": "classes/cl_02_tourbillon_zone.png",
			"frames": 9,
			"w": 110,
			"h": 44,
			"cx": -0.5,
			"cy": 0.5,
			"fps": 8,
			"scale": 2.2,
			"uw": 100
		},
		"impact": {
			"file": "classes/cl_02_tourbillon_imp.png",
			"frames": 6,
			"w": 99,
			"h": 44,
			"cx": -1.0,
			"cy": -0.5,
			"fps": 10,
			"scale": 1.36,
			"uw": 92
		},
		"cast": {
			"file": "classes/cl_02_tourbillon_zone.png",
			"frames": 9,
			"w": 110,
			"h": 44,
			"cx": -0.5,
			"cy": 0.5,
			"fps": 8,
			"scale": 0.9,
			"uw": 100
		}
	},
	"Raaah": {
		"impact": {
			"file": "classes/cl_03_raaah_imp.png",
			"frames": 8,
			"w": 91,
			"h": 51,
			"cx": -1.0,
			"cy": -1.0,
			"fps": 10,
			"scale": 1.56,
			"uw": 80
		}
	},
	"GRRRRRBLBLBL": {
		"impact": {
			"file": "classes/cl_04_grrr_imp.png",
			"frames": 13,
			"w": 156,
			"h": 59,
			"cx": 0.0,
			"cy": -1.0,
			"fps": 10,
			"scale": 1.02,
			"uw": 123
		}
	},
	"Doigt d'honneur": {
		"impact": {
			"file": "classes/cl_05_doigt_honneur_imp.png",
			"frames": 6,
			"w": 161,
			"h": 48,
			"cx": -0.5,
			"cy": -0.5,
			"fps": 10,
			"scale": 0.78,
			"uw": 161
		},
		"projectile": {
			"file": "classes/cl_05_doigt_honneur_proj.png",
			"frames": 4,
			"w": 48,
			"h": 48,
			"cx": -1.0,
			"cy": -0.5,
			"fps": 12,
			"scale": 1.0,
			"uw": 47
		}
	},
	"Coup de bouclier": {
		"impact": {
			"file": "classes/cl_06_coup_de_bouclier_imp.png",
			"frames": 8,
			"w": 159,
			"h": 46,
			"cx": 0.0,
			"cy": -0.5,
			"fps": 10,
			"scale": 0.87,
			"uw": 144
		}
	},
	"Tortue": {
		"impact": {
			"file": "classes/cl_07_tortue_imp.png",
			"frames": 8,
			"w": 104,
			"h": 45,
			"cx": -1.0,
			"cy": 1.5,
			"fps": 10,
			"scale": 1.47,
			"uw": 85
		}
	},
	"Un pour tous": {
		"impact": {
			"file": "classes/cl_08_un_pour_tous_imp.png",
			"frames": 5,
			"w": 149,
			"h": 43,
			"cx": -1.5,
			"cy": -1.0,
			"fps": 10,
			"scale": 0.94,
			"uw": 133
		},
		"projectile": {
			"file": "classes/cl_08_un_pour_tous_proj.png",
			"frames": 4,
			"w": 80,
			"h": 48,
			"cx": -0.5,
			"cy": -0.5,
			"fps": 12,
			"scale": 1.0,
			"uw": 74
		}
	},
	"Peinture de guerre": {
		"impact": {
			"file": "classes/cl_09_peinture_de_guerre_imp.png",
			"frames": 8,
			"w": 204,
			"h": 46,
			"cx": 0.5,
			"cy": -1.0,
			"fps": 10,
			"scale": 0.66,
			"uw": 188
		},
		"projectile": {
			"file": "classes/cl_09_peinture_de_guerre_proj.png",
			"frames": 4,
			"w": 72,
			"h": 48,
			"cx": -0.5,
			"cy": -1.0,
			"fps": 12,
			"scale": 1.0,
			"uw": 66
		}
	},
	"Maquillage": {
		"impact": {
			"file": "classes/cl_10_maquillage_imp.png",
			"frames": 8,
			"w": 124,
			"h": 49,
			"cx": -5.5,
			"cy": -1.5,
			"fps": 10,
			"scale": 1.25,
			"uw": 100
		}
	},
	"Purification": {
		"impact": {
			"file": "classes/cl_11_purification_imp.png",
			"frames": 8,
			"w": 109,
			"h": 39,
			"cx": -2.5,
			"cy": -1.5,
			"fps": 10,
			"scale": 1.47,
			"uw": 85
		}
	},
	"Bouclier de Foi": {
		"impact": {
			"file": "classes/cl_12_bouclier_de_foi_imp.png",
			"frames": 8,
			"w": 94,
			"h": 50,
			"cx": -6.0,
			"cy": -0.5,
			"fps": 10,
			"scale": 1.58,
			"uw": 79
		}
	},
	"Permutation": {
		"impact": {
			"file": "classes/cl_13_permutation_imp.png",
			"frames": 7,
			"w": 106,
			"h": 32,
			"cx": 0.5,
			"cy": -1.5,
			"fps": 10,
			"scale": 1.52,
			"uw": 82
		}
	},
	"Substitution": {
		"impact": {
			"file": "classes/cl_14_substitution_imp.png",
			"frames": 7,
			"w": 115,
			"h": 50,
			"cx": -1.0,
			"cy": 2.0,
			"fps": 10,
			"scale": 1.1,
			"uw": 114
		}
	},
	"Porte étendard": {
		"impact": {
			"file": "classes/cl_15_porte_etendard_imp.png",
			"frames": 6,
			"w": 116,
			"h": 49,
			"cx": -4.5,
			"cy": -1.0,
			"fps": 10,
			"scale": 1.64,
			"uw": 76
		}
	},
	"Salve": {
		"impact": {
			"file": "classes/cl_16_salve_imp.png",
			"frames": 5,
			"w": 107,
			"h": 36,
			"cx": -5.5,
			"cy": -0.5,
			"fps": 10,
			"scale": 1.67,
			"uw": 75
		},
		"projectile": {
			"file": "classes/cl_16_salve_proj.png",
			"frames": 3,
			"w": 48,
			"h": 48,
			"cx": -1.0,
			"cy": -0.5,
			"fps": 12,
			"scale": 1.0,
			"uw": 47
		},
		"cast": {
			"file": "classes/cl_16_salve_cast.png",
			"frames": 5,
			"w": 104,
			"h": 48,
			"cx": -0.5,
			"cy": -1.0,
			"fps": 8,
			"scale": 0.8,
			"uw": 100
		}
	},
	"Invoque un Méca Doc": {
		"impact": {
			"file": "classes/cl_17_meca_doc_summon.png",
			"frames": 7,
			"w": 126,
			"h": 44,
			"cx": -4.0,
			"cy": -1.5,
			"fps": 7,
			"scale": 1.2,
			"uw": 83
		}
	},
	"Invoque un Méca Tanker": {
		"impact": {
			"file": "classes/cl_18_meca_tanker_summon.png",
			"frames": 7,
			"w": 119,
			"h": 46,
			"cx": 0.0,
			"cy": 0.0,
			"fps": 7,
			"scale": 1.22,
			"uw": 82
		}
	},
	"Invoque un Méca Combat": {
		"impact": {
			"file": "classes/cl_19_meca_combat_summon.png",
			"frames": 7,
			"w": 122,
			"h": 47,
			"cx": 1.5,
			"cy": -1.5,
			"fps": 7,
			"scale": 1.22,
			"uw": 82
		}
	},
	"Invoque un Méca Support": {
		"impact": {
			"file": "classes/cl_20_meca_support_summon.png",
			"frames": 7,
			"w": 118,
			"h": 57,
			"cx": 2.0,
			"cy": -1.5,
			"fps": 7,
			"scale": 1.27,
			"uw": 79
		}
	},
	"Aura de feu": {
		"impact": {
			"file": "classes/mage_01b_aura_de_feu_imp.png",
			"frames": 7,
			"w": 98,
			"h": 103,
			"cx": -2.5,
			"cy": -0.5,
			"fps": 10,
			"scale": 1.02,
			"uw": 86
		},
		"projectile": {
			"file": "classes/mage_01b_aura_de_feu_proj.png",
			"frames": 4,
			"w": 64,
			"h": 48,
			"cx": -1.0,
			"cy": -1.0,
			"fps": 12,
			"scale": 1.0,
			"uw": 61
		}
	},
	"Boule de feu mineure": {
		"impact": {
			"file": "classes/mage_00a_boule_feu_mineure_imp.png",
			"frames": 8,
			"w": 141,
			"h": 100,
			"cx": -1.0,
			"cy": -4.0,
			"fps": 10,
			"scale": 1.06,
			"uw": 118
		},
		"projectile": {
			"file": "classes/mage_00a_boule_feu_mineure_proj.png",
			"frames": 4,
			"w": 96,
			"h": 48,
			"cx": -1.0,
			"cy": -1.0,
			"fps": 12,
			"scale": 1.0,
			"uw": 91
		}
	},
	"Boule de feu majeure": {
		"impact": {
			"file": "classes/mage_00b_boule_feu_majeure_imp.png",
			"frames": 8,
			"w": 260,
			"h": 103,
			"cx": 0.0,
			"cy": -0.5,
			"fps": 10,
			"scale": 0.5,
			"uw": 259
		},
		"projectile": {
			"file": "classes/mage_00b_boule_feu_majeure_proj.png",
			"frames": 4,
			"w": 112,
			"h": 80,
			"cx": -0.5,
			"cy": -0.5,
			"fps": 12,
			"scale": 1.0,
			"uw": 106
		}
	},
	"Cone de feu": {
		"beam": {
			"file": "classes/mage_00c_cone_de_feu_beam.png",
			"frames": 8,
			"w": 379,
			"h": 125,
			"cx": 0.0,
			"cy": -0.5,
			"fps": 10,
			"scale": 0.5,
			"uw": 378
		}
	},
	"Feu follet": {
		"impact": {
			"file": "classes/mage_00d_feu_follet_imp.png",
			"frames": 8,
			"w": 169,
			"h": 90,
			"cx": 2.0,
			"cy": -6.0,
			"fps": 10,
			"scale": 0.79,
			"uw": 158
		},
		"prep": {
			"file": "classes/mage_00d_feu_follet_prep.png",
			"frames": 6,
			"w": 94,
			"h": 90,
			"cx": -2.5,
			"cy": -2.0,
			"fps": 8,
			"scale": 1.3,
			"uw": 82
		},
		"projectile": {
			"file": "classes/mage_00d_feu_follet_proj.png",
			"frames": 4,
			"w": 56,
			"h": 48,
			"cx": -0.5,
			"cy": -1.0,
			"fps": 12,
			"scale": 1.0,
			"uw": 52
		}
	},
	"Phoenix": {
		"impact": {
			"file": "classes/mage_02_phoenix_res.png",
			"frames": 8,
			"w": 187,
			"h": 150,
			"cx": -1.0,
			"cy": -0.5,
			"fps": 9,
			"scale": 0.68,
			"uw": 184
		},
		"prep": {
			"file": "classes/mage_02_phoenix_prep_prep.png",
			"frames": 6,
			"w": 249,
			"h": 111,
			"cx": -0.5,
			"cy": 1.5,
			"fps": 8,
			"scale": 0.6,
			"uw": 207
		}
	},
	"Prométhée (Elementaire de feu)": {
		"impact": {
			"file": "classes/mage_03_promethee_res.png",
			"frames": 8,
			"w": 185,
			"h": 165,
			"cx": -1.0,
			"cy": -0.5,
			"fps": 9,
			"scale": 0.64,
			"uw": 180
		},
		"prep": {
			"file": "classes/mage_03_prometheee_prep_prep.png",
			"frames": 6,
			"w": 247,
			"h": 113,
			"cx": 0.0,
			"cy": -1.0,
			"fps": 8,
			"scale": 0.55,
			"uw": 228
		}
	},
	"Alizé": {
		"impact": {
			"file": "classes/mage_10_alize_imp.png",
			"frames": 8,
			"w": 87,
			"h": 79,
			"cx": -1.0,
			"cy": 1.0,
			"fps": 10,
			"scale": 1.46,
			"uw": 76
		},
		"projectile": {
			"file": "classes/mage_10_alize_proj.png",
			"frames": 4,
			"w": 64,
			"h": 56,
			"cx": -1.0,
			"cy": -0.5,
			"fps": 12,
			"scale": 1.0,
			"uw": 59
		}
	},
	"Mistral": {
		"impact": {
			"file": "classes/mage_11_mistral_res.png",
			"frames": 6,
			"w": 149,
			"h": 71,
			"cx": -0.5,
			"cy": -0.5,
			"fps": 9,
			"scale": 0.84,
			"uw": 149
		},
		"prep": {
			"file": "classes/mage_11_mistral_prep.png",
			"frames": 6,
			"w": 80,
			"h": 71,
			"cx": -1.5,
			"cy": 0.0,
			"fps": 8,
			"scale": 1.5,
			"uw": 74
		}
	},
	"Zéphir": {
		"impact": {
			"file": "classes/mage_12_zephir_imp.png",
			"frames": 8,
			"w": 98,
			"h": 72,
			"cx": -3.5,
			"cy": -0.5,
			"fps": 10,
			"scale": 1.46,
			"uw": 80
		},
		"projectile": {
			"file": "classes/mage_12_zephir_proj.png",
			"frames": 4,
			"w": 56,
			"h": 48,
			"cx": -0.5,
			"cy": -0.5,
			"fps": 12,
			"scale": 1.0,
			"uw": 50
		}
	},
	"Libeccio": {
		"impact": {
			"file": "classes/mage_13_libeccio_imp.png",
			"frames": 8,
			"w": 110,
			"h": 71,
			"cx": -2.0,
			"cy": -1.0,
			"fps": 10,
			"scale": 1.17,
			"uw": 107
		},
		"projectile": {
			"file": "classes/mage_13_libeccio_proj.png",
			"frames": 4,
			"w": 72,
			"h": 64,
			"cx": -0.5,
			"cy": -0.5,
			"fps": 12,
			"scale": 1.0,
			"uw": 68
		}
	},
	"Suêtes": {
		"impact": {
			"file": "classes/mage_14_suetes_imp.png",
			"frames": 7,
			"w": 140,
			"h": 71,
			"cx": 0.5,
			"cy": -0.5,
			"fps": 10,
			"scale": 0.96,
			"uw": 130
		},
		"projectile": {
			"file": "classes/mage_14_suetes_proj.png",
			"frames": 4,
			"w": 56,
			"h": 48,
			"cx": -0.5,
			"cy": -0.5,
			"fps": 12,
			"scale": 1.0,
			"uw": 56
		}
	},
	"Bise": {
		"impact": {
			"file": "classes/mage_15_bise_res.png",
			"frames": 6,
			"w": 86,
			"h": 82,
			"cx": -1.0,
			"cy": 0.0,
			"fps": 9,
			"scale": 1.3,
			"uw": 83
		},
		"prep": {
			"file": "classes/mage_15_bise_prep.png",
			"frames": 6,
			"w": 92,
			"h": 82,
			"cx": -0.5,
			"cy": 0.5,
			"fps": 8,
			"scale": 1.38,
			"uw": 86
		}
	},
	"Eurus": {
		"impact": {
			"file": "classes/mage_16_eurus_res.png",
			"frames": 9,
			"w": 96,
			"h": 90,
			"cx": -1.0,
			"cy": -0.5,
			"fps": 9,
			"scale": 1.17,
			"uw": 95
		},
		"prep": {
			"file": "classes/mage_16_eurus_prep.png",
			"frames": 6,
			"w": 101,
			"h": 90,
			"cx": -0.5,
			"cy": -2.5,
			"fps": 8,
			"scale": 1.22,
			"uw": 101
		}
	},
	"Armure de terre": {
		"impact": {
			"file": "classes/mage_17_armure_de_terre_imp.png",
			"frames": 8,
			"w": 85,
			"h": 99,
			"cx": -1.0,
			"cy": 1.5,
			"fps": 10,
			"scale": 1.15,
			"uw": 78
		},
		"projectile": {
			"file": "classes/mage_17_armure_de_terre_proj.png",
			"frames": 4,
			"w": 64,
			"h": 64,
			"cx": -1.0,
			"cy": -0.5,
			"fps": 12,
			"scale": 1.0,
			"uw": 59
		}
	},
	"Poings de terre": {
		"impact": {
			"file": "classes/mage_18_poings_de_terre_imp.png",
			"frames": 9,
			"w": 121,
			"h": 94,
			"cx": -1.0,
			"cy": 0.5,
			"fps": 10,
			"scale": 1.14,
			"uw": 110
		}
	},
	"Soldat de terre": {
		"impact": {
			"file": "classes/mage_19_soldat_de_terre_summon.png",
			"frames": 9,
			"w": 142,
			"h": 93,
			"cx": 0.0,
			"cy": -0.5,
			"fps": 7,
			"scale": 0.74,
			"uw": 135
		}
	},
	"Pluie de pierre": {
		"impact": {
			"file": "classes/mage_20_pluie_de_pierre_imp.png",
			"frames": 10,
			"w": 159,
			"h": 92,
			"cx": 0.0,
			"cy": -0.5,
			"fps": 10,
			"scale": 0.8,
			"uw": 156
		}
	},
	"Golem de pierre": {
		"impact": {
			"file": "classes/mage_21_golem_de_pierre_summon.png",
			"frames": 9,
			"w": 147,
			"h": 101,
			"cx": 0.0,
			"cy": -0.5,
			"fps": 7,
			"scale": 0.7,
			"uw": 142
		}
	},
	"Météore": {
		"impact": {
			"file": "classes/mage_22_meteore_imp.png",
			"frames": 8,
			"w": 98,
			"h": 100,
			"cx": -0.5,
			"cy": -0.5,
			"fps": 10,
			"scale": 1.05,
			"uw": 98
		},
		"projectile": {
			"file": "classes/mage_22_meteore_proj.png",
			"frames": 4,
			"w": 64,
			"h": 72,
			"cx": -0.5,
			"cy": -0.5,
			"fps": 12,
			"scale": 1.0,
			"uw": 58
		}
	},
	"Evaporation d'eau": {
		"impact": {
			"file": "classes/mage_23_evaporation_deau_imp.png",
			"frames": 8,
			"w": 189,
			"h": 115,
			"cx": -1.5,
			"cy": -0.5,
			"fps": 10,
			"scale": 0.69,
			"uw": 181
		}
	},
	"Jet d'eau brulante": {
		"impact": {
			"file": "classes/mage_24_jet_deau_brulante_imp.png",
			"frames": 9,
			"w": 79,
			"h": 117,
			"cx": -0.5,
			"cy": -0.5,
			"fps": 10,
			"scale": 0.91,
			"uw": 79
		},
		"projectile": {
			"file": "classes/mage_24_jet_deau_brulante_proj.png",
			"frames": 4,
			"w": 72,
			"h": 112,
			"cx": -0.5,
			"cy": -1.0,
			"fps": 12,
			"scale": 1.0,
			"uw": 72
		}
	},
	"Nuage de vapeur": {
		"impact": {
			"file": "classes/mage_25_nuage_de_vapeur_imp.png",
			"frames": 8,
			"w": 186,
			"h": 117,
			"cx": -1.5,
			"cy": -0.5,
			"fps": 10,
			"scale": 0.68,
			"uw": 184
		}
	},
	"Evaporation de l'eau d'un corps": {
		"impact": {
			"file": "classes/mage_26_evaporation_corps_res.png",
			"frames": 8,
			"w": 158,
			"h": 117,
			"cx": -0.5,
			"cy": -0.5,
			"fps": 9,
			"scale": 0.79,
			"uw": 158
		},
		"prep": {
			"file": "classes/mage_26_evaporation_corps_prep.png",
			"frames": 6,
			"w": 98,
			"h": 117,
			"cx": -0.5,
			"cy": -0.5,
			"fps": 8,
			"scale": 0.9,
			"uw": 98
		}
	},
	"Geyser": {
		"impact": {
			"file": "classes/mage_27_geyser_res.png",
			"frames": 9,
			"w": 95,
			"h": 135,
			"cx": -0.5,
			"cy": -0.5,
			"fps": 9,
			"scale": 0.78,
			"uw": 95
		},
		"prep": {
			"file": "classes/mage_27_geyser_prep.png",
			"frames": 6,
			"w": 103,
			"h": 135,
			"cx": -0.5,
			"cy": -0.5,
			"fps": 8,
			"scale": 0.78,
			"uw": 103
		}
	},
	"Bombe volcanique": {
		"impact": {
			"file": "classes/mage_28_bombe_volcanique_imp.png",
			"frames": 9,
			"w": 130,
			"h": 96,
			"cx": -1.0,
			"cy": -0.5,
			"fps": 10,
			"scale": 0.97,
			"uw": 129
		},
		"projectile": {
			"file": "classes/mage_28_bombe_volcanique_proj.png",
			"frames": 4,
			"w": 72,
			"h": 72,
			"cx": -0.5,
			"cy": -1.0,
			"fps": 12,
			"scale": 1.0,
			"uw": 68
		}
	},
	"Erèbe": {
		"prep": {
			"file": "classes/mage_29_erebe_prep.png",
			"frames": 6,
			"w": 122,
			"h": 99,
			"cx": -0.5,
			"cy": -0.5,
			"fps": 8,
			"scale": 1.02,
			"uw": 122
		}
	},
	"Hephaistos": {
		"impact": {
			"file": "classes/mage_30_hephaistos_imp.png",
			"frames": 9,
			"w": 175,
			"h": 94,
			"cx": -1.5,
			"cy": -0.5,
			"fps": 10,
			"scale": 0.8,
			"uw": 157
		}
	},
	"Nuée ardente": {
		"beam": {
			"file": "classes/mage_31_nuee_ardente_beam.png",
			"frames": 10,
			"w": 141,
			"h": 94,
			"cx": -0.5,
			"cy": -0.5,
			"fps": 10,
			"scale": 0.89,
			"uw": 141
		},
		"prep": {
			"file": "classes/mage_31_nuee_ardente_prep.png",
			"frames": 5,
			"w": 122,
			"h": 94,
			"cx": -0.5,
			"cy": -0.5,
			"fps": 8,
			"scale": 1.02,
			"uw": 122
		}
	},
	"Pluie pyroclastique": {
		"impact": {
			"file": "classes/mage_32_pluie_pyroclastique_imp.png",
			"frames": 10,
			"w": 177,
			"h": 91,
			"cx": -2.5,
			"cy": -0.5,
			"fps": 10,
			"scale": 0.78,
			"uw": 161
		}
	},
	"Royaume des enfers": {
		"impact": {
			"file": "classes/mage_33_royaume_des_enfers_zone.png",
			"frames": 9,
			"w": 131,
			"h": 114,
			"cx": -0.5,
			"cy": -0.5,
			"fps": 8,
			"scale": 2.2,
			"uw": 131
		},
		"prep": {
			"file": "classes/mage_33_royaume_des_enfers_prep.png",
			"frames": 7,
			"w": 73,
			"h": 114,
			"cx": -0.5,
			"cy": 0.5,
			"fps": 8,
			"scale": 0.95,
			"uw": 73
		}
	},
	"Enchantement": {
		"prep": {
			"file": "classes/mage_34_enchantement_prep.png",
			"frames": 6,
			"w": 79,
			"h": 137,
			"cx": 0.0,
			"cy": -3.0,
			"fps": 8,
			"scale": 1.05,
			"uw": 68
		}
	},
	"Vajra": {
		"prep": {
			"file": "classes/mage_35_vajra_prep.png",
			"frames": 6,
			"w": 79,
			"h": 150,
			"cx": -2.5,
			"cy": -0.5,
			"fps": 8,
			"scale": 0.7,
			"uw": 63
		}
	},
	"Flash": {
		"impact": {
			"file": "classes/mage_36_flash_imp.png",
			"frames": 9,
			"w": 85,
			"h": 131,
			"cx": -1.0,
			"cy": 0.5,
			"fps": 10,
			"scale": 0.87,
			"uw": 80
		}
	},
	"Immobilisation": {
		"impact": {
			"file": "classes/mage_40_immobilisation_imp.png",
			"frames": 9,
			"w": 102,
			"h": 91,
			"cx": -0.5,
			"cy": 0.0,
			"fps": 10,
			"scale": 1.17,
			"uw": 100
		}
	},
	"Pont végétal": {
		"impact": {
			"file": "classes/mage_42_pont_vegetal_imp.png",
			"frames": 9,
			"w": 126,
			"h": 93,
			"cx": -0.5,
			"cy": -0.5,
			"fps": 10,
			"scale": 0.99,
			"uw": 126
		}
	},
	"Jet de poussiere": {
		"impact": {
			"file": "classes/mage_45_jet_de_poussiere_imp.png",
			"frames": 8,
			"w": 77,
			"h": 115,
			"cx": -0.5,
			"cy": -0.5,
			"fps": 10,
			"scale": 0.91,
			"uw": 77
		},
		"projectile": {
			"file": "classes/mage_45_jet_de_poussiere_proj.png",
			"frames": 4,
			"w": 80,
			"h": 112,
			"cx": -0.5,
			"cy": -0.5,
			"fps": 12,
			"scale": 1.0,
			"uw": 76
		}
	},
	"Ecran de poussiere": {
		"beam": {
			"file": "classes/mage_46_ecran_de_poussiere_beam.png",
			"frames": 10,
			"w": 165,
			"h": 126,
			"cx": -0.5,
			"cy": -0.5,
			"fps": 10,
			"scale": 0.76,
			"uw": 165
		}
	},
	"Jet de poussiere majeur": {
		"impact": {
			"file": "classes/mage_47_jet_de_poussiere_majeur_imp.png",
			"frames": 8,
			"w": 78,
			"h": 119,
			"cx": -0.5,
			"cy": -0.5,
			"fps": 10,
			"scale": 0.88,
			"uw": 78
		},
		"projectile": {
			"file": "classes/mage_47_jet_de_poussiere_majeur_proj.png",
			"frames": 4,
			"w": 80,
			"h": 120,
			"cx": -0.5,
			"cy": -1.0,
			"fps": 12,
			"scale": 1.0,
			"uw": 74
		}
	},
	"Particule de poussiere": {
		"beam": {
			"file": "classes/mage_48_particule_de_poussiere_beam.png",
			"frames": 9,
			"w": 171,
			"h": 111,
			"cx": -2.5,
			"cy": -0.5,
			"fps": 10,
			"scale": 0.75,
			"uw": 167
		}
	},
	"Nuage de poussière": {
		"impact": {
			"file": "classes/mage_49_nuage_de_poussiere_zone.png",
			"frames": 8,
			"w": 102,
			"h": 124,
			"cx": -0.5,
			"cy": -0.5,
			"fps": 8,
			"scale": 2.2,
			"uw": 102
		},
		"prep": {
			"file": "classes/mage_49_nuage_de_poussiere_prep.png",
			"frames": 6,
			"w": 71,
			"h": 124,
			"cx": -0.5,
			"cy": 4.0,
			"fps": 8,
			"scale": 0.91,
			"uw": 71
		}
	},
	"Pic de glace": {
		"impact": {
			"file": "classes/mage_50_pic_de_glace_imp.png",
			"frames": 8,
			"w": 76,
			"h": 86,
			"cx": -0.5,
			"cy": 2.5,
			"fps": 10,
			"scale": 1.31,
			"uw": 74
		},
		"projectile": {
			"file": "classes/mage_50_pic_de_glace_proj.png",
			"frames": 4,
			"w": 72,
			"h": 72,
			"cx": -0.5,
			"cy": -1.0,
			"fps": 12,
			"scale": 1.0,
			"uw": 72
		}
	},
	"Sol de glace": {
		"prep": {
			"file": "classes/mage_51_sol_de_glace_prep.png",
			"frames": 7,
			"w": 111,
			"h": 93,
			"cx": -1.0,
			"cy": 1.5,
			"fps": 8,
			"scale": 1.14,
			"uw": 110
		}
	},
	"Gel de l'eau": {
		"impact": {
			"file": "classes/mage_52_gel_de_leau_zone.png",
			"frames": 8,
			"w": 123,
			"h": 77,
			"cx": -0.5,
			"cy": 0.0,
			"fps": 8,
			"scale": 2.2,
			"uw": 123
		}
	},
	"Yeti": {
		"impact": {
			"file": "classes/mage_54_yeti_summon.png",
			"frames": 8,
			"w": 120,
			"h": 91,
			"cx": -2.0,
			"cy": -0.5,
			"fps": 7,
			"scale": 0.85,
			"uw": 117
		}
	},
	"Ere glaciaire": {
		"impact": {
			"file": "classes/mage_55_ere_glaciaire_zone.png",
			"frames": 8,
			"w": 115,
			"h": 124,
			"cx": -0.5,
			"cy": -0.5,
			"fps": 8,
			"scale": 2.2,
			"uw": 115
		},
		"prep": {
			"file": "classes/mage_55_ere_glaciaire_prep.png",
			"frames": 6,
			"w": 70,
			"h": 124,
			"cx": -0.5,
			"cy": -0.5,
			"fps": 8,
			"scale": 0.85,
			"uw": 70
		}
	},
	"Clone de brûme": {
		"impact": {
			"file": "classes/mage_56_clone_de_brume_summon.png",
			"frames": 8,
			"w": 187,
			"h": 217,
			"cx": -0.5,
			"cy": 4.0,
			"fps": 7,
			"scale": 0.6,
			"uw": 183
		}
	},
	"Homme de sable": {
		"impact": {
			"file": "classes/mage_60_homme_de_sable_summon.png",
			"frames": 8,
			"w": 90,
			"h": 199,
			"cx": -0.5,
			"cy": -0.5,
			"fps": 7,
			"scale": 0.65,
			"uw": 90
		}
	},
	"Armure de trythil": {
		"impact": {
			"file": "classes/mage_64_armure_de_trythil_res.png",
			"frames": 6,
			"w": 85,
			"h": 186,
			"cx": -0.5,
			"cy": -0.5,
			"fps": 9,
			"scale": 0.56,
			"uw": 85
		},
		"prep": {
			"file": "classes/mage_64_armure_de_trythil_prep.png",
			"frames": 8,
			"w": 74,
			"h": 186,
			"cx": -0.5,
			"cy": -0.5,
			"fps": 8,
			"scale": 0.56,
			"uw": 74
		}
	},
	"Fracture sysmique": {
		"impact": {
			"file": "classes/mage_67_fracture_sysmique_zone.png",
			"frames": 9,
			"w": 129,
			"h": 145,
			"cx": -0.5,
			"cy": -0.5,
			"fps": 8,
			"scale": 2.07,
			"uw": 129
		}
	},
	"Jeune Ent": {
		"impact": {
			"file": "classes/mage_43_44_ent_summon.png",
			"frames": 8,
			"w": 89,
			"h": 123,
			"cx": -1.0,
			"cy": 1.0,
			"fps": 7,
			"scale": 1.1,
			"uw": 86
		}
	},
	"Ent adulte": {
		"impact": {
			"file": "classes/mage_43_44_ent_summon2.png",
			"frames": 9,
			"w": 83,
			"h": 123,
			"cx": -0.5,
			"cy": -0.5,
			"fps": 7,
			"scale": 1.06,
			"uw": 83
		}
	}
}

const LOOPS := {
	"walkyrie_06_protection_divine_loop": {
		"file": "classes/walkyrie_06_protection_divine_loop.png",
		"frames": 6,
		"w": 81,
		"h": 39,
		"scale": 1.28,
		"oy": -6
	},
	"walkyrie_08_bouclier_de_paix_loop": {
		"file": "classes/walkyrie_08_bouclier_de_paix_loop.png",
		"frames": 5,
		"w": 103,
		"h": 39,
		"scale": 0.73,
		"oy": -6
	},
	"elfe_15_tapis_de_ronce_loop": {
		"file": "classes/elfe_15_tapis_de_ronce_loop.png",
		"frames": 6,
		"w": 80,
		"h": 61,
		"scale": 0.96,
		"oy": -6
	},
	"elfe_16_lasso_de_lianes_loop": {
		"file": "classes/elfe_16_lasso_de_lianes_loop.png",
		"frames": 6,
		"w": 80,
		"h": 70,
		"scale": 1.02,
		"oy": -6
	},
	"elfe_17_revitalisation_loop": {
		"file": "classes/elfe_17_revitalisation_loop.png",
		"frames": 6,
		"w": 80,
		"h": 72,
		"scale": 0.96,
		"oy": -6
	},
	"barde_23_adagio_loop": {
		"file": "classes/barde_23_adagio_loop.png",
		"frames": 6,
		"w": 81,
		"h": 57,
		"scale": 0.97,
		"oy": -6
	},
	"barde_26_rubato_loop": {
		"file": "classes/barde_26_rubato_loop.png",
		"frames": 6,
		"w": 80,
		"h": 42,
		"scale": 1.4,
		"oy": -6
	},
	"barde_27_vivace_loop": {
		"file": "classes/barde_27_vivace_loop.png",
		"frames": 6,
		"w": 80,
		"h": 36,
		"scale": 1.07,
		"oy": -6
	},
	"barde_29_subito_loop": {
		"file": "classes/barde_29_subito_loop.png",
		"frames": 6,
		"w": 80,
		"h": 27,
		"scale": 1.4,
		"oy": -6
	},
	"archeo_31_esprit_berzerk_loop": {
		"file": "classes/archeo_31_esprit_berzerk_loop.png",
		"frames": 5,
		"w": 72,
		"h": 52,
		"scale": 1.08,
		"oy": -6
	},
	"archeo_33_protection_magique_loop": {
		"file": "classes/archeo_33_protection_magique_loop.png",
		"frames": 4,
		"w": 90,
		"h": 60,
		"scale": 0.81,
		"oy": -6
	},
	"archeo_37_ame_du_berserk_loop": {
		"file": "classes/archeo_37_ame_du_berserk_loop.png",
		"frames": 5,
		"w": 84,
		"h": 51,
		"scale": 0.88,
		"oy": -6
	},
	"forgeur_39_rune_protection_loop": {
		"file": "classes/forgeur_39_rune_protection_loop.png",
		"frames": 6,
		"w": 91,
		"h": 161,
		"scale": 0.66,
		"oy": -6
	},
	"forgeur_40_rune_protection_magique_loop": {
		"file": "classes/forgeur_40_rune_protection_magique_loop.png",
		"frames": 6,
		"w": 81,
		"h": 162,
		"scale": 0.63,
		"oy": -6
	},
	"forgeur_41_rune_combat_loop": {
		"file": "classes/forgeur_41_rune_combat_loop.png",
		"frames": 6,
		"w": 91,
		"h": 161,
		"scale": 0.55,
		"oy": -6
	},
	"forgeur_42_rune_invulnerabilite_loop": {
		"file": "classes/forgeur_42_rune_invulnerabilite_loop.png",
		"frames": 5,
		"w": 94,
		"h": 139,
		"scale": 0.61,
		"oy": -6
	},
	"conserv_44_gantelets_berserk_loop": {
		"file": "classes/conserv_44_gantelets_berserk_loop.png",
		"frames": 6,
		"w": 77,
		"h": 157,
		"scale": 0.64,
		"oy": -6
	},
	"conserv_45_cryogenisation_loop": {
		"file": "classes/conserv_45_cryogenisation_loop.png",
		"frames": 5,
		"w": 60,
		"h": 156,
		"scale": 0.61,
		"oy": -6
	},
	"mage_57_invisibilite_loop": {
		"file": "classes/mage_57_invisibilite_loop.png",
		"frames": 7,
		"w": 93,
		"h": 82,
		"scale": 0.91,
		"oy": -6
	},
	"mage_58_intangibilite_loop": {
		"file": "classes/mage_58_intangibilite_loop.png",
		"frames": 5,
		"w": 106,
		"h": 93,
		"scale": 0.76,
		"oy": -6
	},
	"cl_01_frappe_puissante_loop": {
		"file": "classes/cl_01_frappe_puissante_loop.png",
		"frames": 4,
		"w": 84,
		"h": 57,
		"scale": 1.07,
		"oy": -6
	},
	"cl_03_raaah_loop": {
		"file": "classes/cl_03_raaah_loop.png",
		"frames": 8,
		"w": 169,
		"h": 51,
		"scale": 0.42,
		"oy": -6
	},
	"cl_05_doigt_honneur_loop": {
		"file": "classes/cl_05_doigt_honneur_loop.png",
		"frames": 6,
		"w": 97,
		"h": 48,
		"scale": 0.66,
		"oy": -6
	},
	"cl_06_coup_de_bouclier_loop": {
		"file": "classes/cl_06_coup_de_bouclier_loop.png",
		"frames": 7,
		"w": 94,
		"h": 46,
		"scale": 0.93,
		"oy": -6
	},
	"cl_07_tortue_loop": {
		"file": "classes/cl_07_tortue_loop.png",
		"frames": 6,
		"w": 103,
		"h": 45,
		"scale": 0.78,
		"oy": -6
	},
	"mage_01b_aura_de_feu_loop": {
		"file": "classes/mage_01b_aura_de_feu_loop.png",
		"frames": 6,
		"w": 90,
		"h": 103,
		"scale": 0.78,
		"oy": -6
	},
	"mage_10_alize_loop": {
		"file": "classes/mage_10_alize_loop.png",
		"frames": 6,
		"w": 94,
		"h": 79,
		"scale": 0.81,
		"oy": -6
	},
	"mage_11_mistral_loop": {
		"file": "classes/mage_11_mistral_loop.png",
		"frames": 6,
		"w": 64,
		"h": 71,
		"scale": 1.4,
		"oy": -6
	},
	"mage_12_zephir_loop": {
		"file": "classes/mage_12_zephir_loop.png",
		"frames": 6,
		"w": 83,
		"h": 72,
		"scale": 1.05,
		"oy": -6
	},
	"mage_15_bise_loop": {
		"file": "classes/mage_15_bise_loop.png",
		"frames": 5,
		"w": 80,
		"h": 82,
		"scale": 0.83,
		"oy": -6
	},
	"mage_17_armure_de_terre_loop": {
		"file": "classes/mage_17_armure_de_terre_loop.png",
		"frames": 6,
		"w": 75,
		"h": 99,
		"scale": 0.95,
		"oy": -6
	},
	"mage_18_poings_de_terre_loop": {
		"file": "classes/mage_18_poings_de_terre_loop.png",
		"frames": 6,
		"w": 77,
		"h": 94,
		"scale": 0.89,
		"oy": -6
	},
	"mage_24_jet_deau_brulante_loop": {
		"file": "classes/mage_24_jet_deau_brulante_loop.png",
		"frames": 6,
		"w": 66,
		"h": 117,
		"scale": 0.74,
		"oy": -6
	},
	"mage_34_enchantement_loop": {
		"file": "classes/mage_34_enchantement_loop.png",
		"frames": 6,
		"w": 79,
		"h": 137,
		"scale": 0.72,
		"oy": -6
	},
	"mage_40_immobilisation_loop": {
		"file": "classes/mage_40_immobilisation_loop.png",
		"frames": 6,
		"w": 87,
		"h": 91,
		"scale": 0.75,
		"oy": -6
	},
	"mage_42_pont_vegetal_loop": {
		"file": "classes/mage_42_pont_vegetal_loop.png",
		"frames": 6,
		"w": 128,
		"h": 93,
		"scale": 0.5,
		"oy": -6
	},
	"mage_45_jet_de_poussiere_loop": {
		"file": "classes/mage_45_jet_de_poussiere_loop.png",
		"frames": 6,
		"w": 81,
		"h": 115,
		"scale": 0.73,
		"oy": -6
	},
	"mage_47_jet_de_poussiere_majeur_loop": {
		"file": "classes/mage_47_jet_de_poussiere_majeur_loop.png",
		"frames": 6,
		"w": 81,
		"h": 119,
		"scale": 0.71,
		"oy": -6
	},
	"mage_49_nuage_de_poussiere_loop": {
		"file": "classes/mage_49_nuage_de_poussiere_loop.png",
		"frames": 6,
		"w": 69,
		"h": 124,
		"scale": 0.75,
		"oy": -6
	},
	"mage_55_ere_glaciaire_loop": {
		"file": "classes/mage_55_ere_glaciaire_loop.png",
		"frames": 6,
		"w": 54,
		"h": 124,
		"scale": 0.69,
		"oy": -6
	},
	"mage_64_armure_de_trythil_loop": {
		"file": "classes/mage_64_armure_de_trythil_loop.png",
		"frames": 5,
		"w": 75,
		"h": 186,
		"scale": 0.49,
		"oy": -6
	}
}

# Boucles liées aux états : "key" est cherché dans le nom des effets actifs de l'unité
# (minuscules, "contient" ; préfixe "=" = nom exact).
const STATE_LOOPS := [{
	"id": "walkyrie_06_protection_divine_loop",
	"key": "protection divine"
}, {
	"id": "walkyrie_08_bouclier_de_paix_loop",
	"key": "bouclier de paix"
}, {
	"id": "elfe_15_tapis_de_ronce_loop",
	"key": "tapis de ronce"
}, {
	"id": "elfe_16_lasso_de_lianes_loop",
	"key": "lasso de lianes"
}, {
	"id": "elfe_17_revitalisation_loop",
	"key": "revitalisation (+2 courage, +2 force)"
}, {
	"id": "barde_23_adagio_loop",
	"key": "adagio"
}, {
	"id": "barde_26_rubato_loop",
	"key": "rubato"
}, {
	"id": "barde_27_vivace_loop",
	"key": "vivace"
}, {
	"id": "barde_29_subito_loop",
	"key": "subito"
}, {
	"id": "archeo_31_esprit_berzerk_loop",
	"key": "esprit berzerk"
}, {
	"id": "archeo_33_protection_magique_loop",
	"key": "protection magique (+2 armure magique)"
}, {
	"id": "archeo_37_ame_du_berserk_loop",
	"key": "berserk (-4 parade"
}, {
	"id": "forgeur_39_rune_protection_loop",
	"key": "rune de protection ("
}, {
	"id": "forgeur_40_rune_protection_magique_loop",
	"key": "rune de protection magique ("
}, {
	"id": "forgeur_41_rune_combat_loop",
	"key": "rune de combat ("
}, {
	"id": "forgeur_42_rune_invulnerabilite_loop",
	"key": "rune d'invulnérabilité ("
}, {
	"id": "conserv_44_gantelets_berserk_loop",
	"key": "gantelets du berserk"
}, {
	"id": "conserv_45_cryogenisation_loop",
	"key": "cryogénisation"
}, {
	"id": "mage_57_invisibilite_loop",
	"key": "invisibilité"
}, {
	"id": "mage_58_intangibilite_loop",
	"key": "intangibilité"
}, {
	"id": "cl_01_frappe_puissante_loop",
	"key": "frappe puissante"
}, {
	"id": "cl_03_raaah_loop",
	"key": "raaah"
}, {
	"id": "cl_05_doigt_honneur_loop",
	"key": "doigt d'honneur"
}, {
	"id": "cl_06_coup_de_bouclier_loop",
	"key": "coup de bouclier"
}, {
	"id": "cl_07_tortue_loop",
	"key": "tortue"
}, {
	"id": "mage_01b_aura_de_feu_loop",
	"key": "aura de feu"
}, {
	"id": "mage_10_alize_loop",
	"key": "alizé"
}, {
	"id": "mage_11_mistral_loop",
	"key": "mistral"
}, {
	"id": "mage_12_zephir_loop",
	"key": "zéphir"
}, {
	"id": "mage_15_bise_loop",
	"key": "bise"
}, {
	"id": "mage_17_armure_de_terre_loop",
	"key": "armure de terre"
}, {
	"id": "mage_18_poings_de_terre_loop",
	"key": "poings de terre"
}, {
	"id": "mage_24_jet_deau_brulante_loop",
	"key": "brûlure (jet d'eau"
}, {
	"id": "mage_34_enchantement_loop",
	"key": "enchantement"
}, {
	"id": "mage_40_immobilisation_loop",
	"key": "immobilisation"
}, {
	"id": "mage_42_pont_vegetal_loop",
	"key": "pont végétal"
}, {
	"id": "mage_45_jet_de_poussiere_loop",
	"key": "=jet de poussiere"
}, {
	"id": "mage_47_jet_de_poussiere_majeur_loop",
	"key": "jet de poussiere majeur"
}, {
	"id": "mage_49_nuage_de_poussiere_loop",
	"key": "nuage de poussière"
}, {
	"id": "mage_55_ere_glaciaire_loop",
	"key": "ere glaciaire"
}, {
	"id": "mage_64_armure_de_trythil_loop",
	"key": "armure de trythil"
}]
