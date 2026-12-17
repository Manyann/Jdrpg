extends RefCounted
class_name WorldMap

# ============================================================
# world_map.gd
# Base de données des zones d'exploration (façon Dofus : le monde est
# découpé en écrans bornés reliés entre eux par leurs bords). Même
# principe que UnitDatabase pour les classes : une simple constante
# GDScript, facile à étendre sans toucher au reste du code.
#
# Chaque zone :
# - width/height : dimensions de l'écran, en pixels.
# - background_color : couleur de fond provisoire (en attendant de
#   vrais décors/tilesets).
# - exits : dictionnaire bord -> nom de zone ("north"/"south"/"east"/
#   "west"). Un bord sans sortie définie est infranchissable (le joueur
#   est simplement bloqué au bord).
# - obstacles : liste de Rect2 (en pixels, même repère que le
#   déplacement du joueur) infranchissables — rochers, etc. Rendus
#   visuellement avec les vraies tuiles du tileset (voir
#   _apply_obstacle_tiles dans zone.gd), pas juste un placeholder.
#   Le joueur glisse le long de leurs bords plutôt que de se bloquer
#   net (voir _try_move dans zone.gd).
# - encounter_chance : probabilité de rencontre à chaque "pas" (voir
#   ENCOUNTER_STEP_DIST dans zone.gd), en POURCENTAGE (0 à 100) —
#   0 = zone sûre, jamais de rencontre.
# - encounter_table : liste de compositions d'ennemis possibles (noms
#   de classes UnitDatabase) ; une composition est tirée au hasard à
#   chaque rencontre déclenchée.
# - display_name : nom affiché en haut à gauche (sinon le nom de la clé).
# - buildings : bâtiments dessinés dans la zone et infranchissables —
#   name, rect (Rect2, emprise au sol), color/roof_color, door_position
#   (Vector2). Si "door_target" est renseigné, la porte mène à cette
#   réapparaît dehors en ressortant, "door_label" = invite [E]).
# - interior : true pour une salle fermée (sol uni, pas d'herbe).
# - doors : portes supplémentaires {position, label, target, spawn}.
# ============================================================

# - npcs : liste de personnages non-joueurs statiques (voir npc.gd) —
#   name, position (Vector2 en pixels), dialogue (Array de lignes de
#   texte affichées une par une), sprite_template optionnel (nom d'une
#   classe UnitDatabase pour réutiliser son sprite en pose idle).
const ZONES: Dictionary = {
	"Plaine": {
		"width": 800,
		"height": 600,
		"background_color": Color(0.25, 0.4, 0.22),
		"exits": {"east": "Foret", "north": "Village"},
		"obstacles": [
			Rect2(560, 380, 130, 90),  # Un amas de rochers, à titre d'exemple.
		],
		"encounter_chance": 5,
		"encounter_table": [
			["Orc", "Orc"],
			["Orc", "Orc", "Orc"],
		],
	},
	"Foret": {
		"width": 800,
		"height": 600,
		"background_color": Color(0.12, 0.25, 0.12),
		"exits": {"west": "Plaine"},
		"encounter_chance": 10,
		"encounter_table": [
			["Orc", "Orc", "Orc"],
		],
	},
	# ---------- Le village : 4 zones reliées entre elles ----------
	#
	#   Village_Atelier  -- Village_Caserne
	#         |                  |
	#      Village    --  Village_Armurerie
	#         |
	#       Plaine
	#
	# "Village" (l'entrée, côté Plaine) accueille l'Hôtel de ville. Chaque
	# autre zone porte un bâtiment : Armurerie, Atelier d'alchimie, Caserne.
	"Village": {
		"display_name": "Village - Hôtel de ville",
		"ground": "village",
		# Décor : sheet + numéro de l'image (assets/village/<sheet>/NNN.png), pos = pied.
		"decor": [
			{"sheet": "vegetation", "index": 0, "pos": Vector2(50, 120)},
			{"sheet": "vegetation", "index": 5, "pos": Vector2(90, 60)},
			{"sheet": "vegetation", "index": 2, "pos": Vector2(760, 130)},
			{"sheet": "vegetation", "index": 4, "pos": Vector2(35, 560)},
			{"sheet": "vegetation", "index": 5, "pos": Vector2(760, 540)},
			{"sheet": "vegetation", "index": 3, "pos": Vector2(720, 60)},
			{"sheet": "vegetation", "index": 10, "pos": Vector2(150, 470)},
			{"sheet": "vegetation", "index": 12, "pos": Vector2(230, 540)},
			{"sheet": "vegetation", "index": 13, "pos": Vector2(330, 520)},
			{"sheet": "vegetation", "index": 24, "pos": Vector2(560, 470)},
			{"sheet": "vegetation", "index": 25, "pos": Vector2(600, 500)},
			{"sheet": "vegetation", "index": 27, "pos": Vector2(660, 440)},
			{"sheet": "vegetation", "index": 26, "pos": Vector2(90, 420)},
			{"sheet": "mobilier", "index": 3, "pos": Vector2(520, 380)},
			{"sheet": "mobilier", "index": 4, "pos": Vector2(610, 390)},
			{"sheet": "mobilier", "index": 31, "pos": Vector2(610, 520)},
			{"sheet": "mobilier", "index": 16, "pos": Vector2(500, 300)},
			{"sheet": "mobilier", "index": 17, "pos": Vector2(540, 305)},
			{"sheet": "mobilier", "index": 6, "pos": Vector2(350, 350)},
			{"sheet": "mobilier", "index": 6, "pos": Vector2(70, 370)},
			{"sheet": "mobilier", "index": 33, "pos": Vector2(330, 560)},
			{"sheet": "mobilier", "index": 34, "pos": Vector2(730, 390)},
			{"sheet": "mobilier", "index": 35, "pos": Vector2(730, 450)},
		],
		"width": 800,
		"height": 600,
		"background_color": Color(0.35, 0.32, 0.22),
		"exits": {"south": "Plaine", "east": "Village_Armurerie", "north": "Village_Atelier"},
		# Type de ville (voir ShopGenerator.SETTLEMENT_TYPES) : détermine
		# le handicap appliqué au stock de ses marchands.
		"settlement_type": "bourgade",
		"encounter_chance": 0,  # Zone sûre : pas de rencontres.
		"encounter_table": [],
		"buildings": [
			{
				"name": "Hôtel de ville",
				"rect": Rect2(80, 210, 260, 110),
				"color": Color(0.62, 0.58, 0.5),
				"roof_color": Color(0.3, 0.38, 0.55),
				"sprite": "hotel_de_ville",
				# Pas d'intérieur : on s'adresse à l'intendant devant la porte.
				"door_position": Vector2(210, 322),
			},
			{
				"name": "Orfèvrerie",
				"rect": Rect2(480, 70, 200, 130),
				"color": Color(0.6, 0.52, 0.38),
				"roof_color": Color(0.7, 0.55, 0.2),
				"door_position": Vector2(580, 200),
				"door_label": "Entrer dans l'orfèvrerie",
				"door_target": "Orfevrerie",
				"door_spawn": Vector2(400, 510),
			},
		],
		"npcs": [
			{
				"name": "Intendant",
				"position": Vector2(210, 372),
				"sprite": "npc_intendant",
				"height": 100,
				"dialogue": [
					"Bienvenue à l'hôtel de ville, voyageur.",
					"La mairie tient l'intendance du village : potions, flèches et autres consommables.",
					"Je t'en achète aussi, à moitié prix.",
				],
				# Marchand de consommables : achat ET revente de potions et de
				# flèches (stock tiré selon le type de ville, voir zone.gd).
				"is_merchant": true,
				"shop_kinds": ["potion", "arrow"],
				"shop_title": "Hôtel de ville - Intendance",
			},
			{
				"name": "Vieil Homme",
				"position": Vector2(440, 380),
				"sprite": "npc_vieil_homme",
				"height": 90,
				"dialogue": [
					"Bienvenue au village, voyageur.",
					"L'armurerie (et la forge) est à l'est, l'atelier d'alchimie (et la cabane du trappeur) au nord, la caserne (et l'atelier d'artisan) dans le coin nord-est. L'orfèvrerie est à côté de la mairie. Pour les consommables, vois l'intendant.",
					"Prends garde en Forêt : les Orcs y rôdent en nombre.",
				],
			},
		],
	},
	"Village_Armurerie": {
		"display_name": "Village - Quartier de l'armurerie",
		"ground": "village",
		# Décor : sheet + numéro de l'image (assets/village/<sheet>/NNN.png), pos = pied.
		"decor": [
			{"sheet": "vegetation", "index": 0, "pos": Vector2(60, 90)},
			{"sheet": "vegetation", "index": 2, "pos": Vector2(740, 90)},
			{"sheet": "vegetation", "index": 5, "pos": Vector2(60, 520)},
			{"sheet": "vegetation", "index": 4, "pos": Vector2(740, 550)},
			{"sheet": "vegetation", "index": 9, "pos": Vector2(120, 570)},
			{"sheet": "vegetation", "index": 35, "pos": Vector2(420, 150)},
			{"sheet": "vegetation", "index": 37, "pos": Vector2(700, 420)},
			{"sheet": "vegetation", "index": 10, "pos": Vector2(190, 530)},
			{"sheet": "vegetation", "index": 10, "pos": Vector2(640, 480)},
			{"sheet": "mobilier", "index": 14, "pos": Vector2(430, 420)},
			{"sheet": "mobilier", "index": 15, "pos": Vector2(470, 430)},
			{"sheet": "mobilier", "index": 16, "pos": Vector2(520, 460)},
			{"sheet": "mobilier", "index": 17, "pos": Vector2(560, 450)},
			{"sheet": "mobilier", "index": 18, "pos": Vector2(620, 470)},
			{"sheet": "mobilier", "index": 33, "pos": Vector2(380, 330)},
			{"sheet": "mobilier", "index": 35, "pos": Vector2(450, 330)},
			{"sheet": "mobilier", "index": 6, "pos": Vector2(330, 420)},
			{"sheet": "mobilier", "index": 24, "pos": Vector2(150, 500)},
		],
		"width": 800,
		"height": 600,
		"background_color": Color(0.35, 0.32, 0.22),
		"exits": {"west": "Village", "north": "Village_Caserne"},
		"settlement_type": "bourgade",
		"encounter_chance": 0,
		"encounter_table": [],
		"buildings": [
			{
				"name": "Armurerie",
				"rect": Rect2(470, 220, 230, 110),
				"color": Color(0.5, 0.45, 0.42),
				"roof_color": Color(0.45, 0.2, 0.18),
				"sprite": "armurerie",
				"door_position": Vector2(585, 332),
				"door_label": "Entrer dans l'armurerie",
				"door_target": "Armurerie",
				"door_spawn": Vector2(400, 510),
			},
			{
				"name": "Forge",
				"rect": Rect2(110, 200, 220, 140),
				"color": Color(0.4, 0.38, 0.38),
				"roof_color": Color(0.25, 0.22, 0.22),
				"door_position": Vector2(220, 340),
				"door_label": "Entrer dans la forge",
				"door_target": "Forge",
				"door_spawn": Vector2(400, 510),
			},
		],
	},
	"Village_Atelier": {
		"display_name": "Village - Quartier de l'alchimie",
		"ground": "village",
		# Décor : sheet + numéro de l'image (assets/village/<sheet>/NNN.png), pos = pied.
		"decor": [
			{"sheet": "vegetation", "index": 0, "pos": Vector2(50, 110)},
			{"sheet": "vegetation", "index": 2, "pos": Vector2(60, 540)},
			{"sheet": "vegetation", "index": 3, "pos": Vector2(740, 70)},
			{"sheet": "vegetation", "index": 4, "pos": Vector2(740, 560)},
			{"sheet": "vegetation", "index": 8, "pos": Vector2(420, 90)},
			{"sheet": "vegetation", "index": 19, "pos": Vector2(170, 440)},
			{"sheet": "vegetation", "index": 22, "pos": Vector2(250, 470)},
			{"sheet": "vegetation", "index": 23, "pos": Vector2(340, 450)},
			{"sheet": "vegetation", "index": 26, "pos": Vector2(420, 440)},
			{"sheet": "vegetation", "index": 28, "pos": Vector2(480, 480)},
			{"sheet": "vegetation", "index": 29, "pos": Vector2(560, 480)},
			{"sheet": "vegetation", "index": 30, "pos": Vector2(620, 520)},
			{"sheet": "vegetation", "index": 31, "pos": Vector2(690, 510)},
			{"sheet": "vegetation", "index": 18, "pos": Vector2(60, 420)},
			{"sheet": "vegetation", "index": 16, "pos": Vector2(130, 500)},
			{"sheet": "mobilier", "index": 9, "pos": Vector2(300, 360)},
			{"sheet": "mobilier", "index": 10, "pos": Vector2(380, 360)},
			{"sheet": "mobilier", "index": 11, "pos": Vector2(430, 320)},
			{"sheet": "mobilier", "index": 30, "pos": Vector2(420, 180)},
			{"sheet": "mobilier", "index": 32, "pos": Vector2(330, 560)},
			{"sheet": "mobilier", "index": 6, "pos": Vector2(360, 180)},
			{"sheet": "mobilier", "index": 19, "pos": Vector2(520, 230)},
		],
		"width": 800,
		"height": 600,
		"background_color": Color(0.35, 0.32, 0.22),
		"exits": {"south": "Village", "east": "Village_Caserne"},
		"settlement_type": "bourgade",
		"encounter_chance": 0,
		"encounter_table": [],
		"buildings": [
			{
				"name": "Atelier d'alchimie",
				"rect": Rect2(110, 230, 230, 110),
				"color": Color(0.45, 0.5, 0.42),
				"roof_color": Color(0.25, 0.45, 0.35),
				"sprite": "alchimie",
				"door_position": Vector2(225, 342),
				"door_label": "Entrer dans l'atelier",
				"door_target": "Atelier",
				"door_spawn": Vector2(400, 510),
			},
			{
				"name": "Cabane de trappeur",
				"rect": Rect2(480, 300, 220, 130),
				"color": Color(0.42, 0.32, 0.2),
				"roof_color": Color(0.3, 0.4, 0.22),
				"door_position": Vector2(590, 430),
				"door_label": "Entrer dans la cabane",
				"door_target": "Trappeur",
				"door_spawn": Vector2(400, 510),
			},
		],
	},
	"Village_Caserne": {
		"display_name": "Village - Quartier militaire",
		"ground": "village",
		# Décor : sheet + numéro de l'image (assets/village/<sheet>/NNN.png), pos = pied.
		"decor": [
			{"sheet": "vegetation", "index": 4, "pos": Vector2(60, 110)},
			{"sheet": "vegetation", "index": 4, "pos": Vector2(100, 90)},
			{"sheet": "vegetation", "index": 0, "pos": Vector2(740, 520)},
			{"sheet": "vegetation", "index": 5, "pos": Vector2(60, 540)},
			{"sheet": "vegetation", "index": 38, "pos": Vector2(420, 520)},
			{"sheet": "vegetation", "index": 36, "pos": Vector2(400, 470)},
			{"sheet": "vegetation", "index": 40, "pos": Vector2(460, 500)},
			{"sheet": "mobilier", "index": 35, "pos": Vector2(380, 330)},
			{"sheet": "mobilier", "index": 34, "pos": Vector2(420, 340)},
			{"sheet": "mobilier", "index": 26, "pos": Vector2(150, 480)},
			{"sheet": "mobilier", "index": 28, "pos": Vector2(210, 490)},
			{"sheet": "mobilier", "index": 25, "pos": Vector2(640, 420)},
			{"sheet": "mobilier", "index": 14, "pos": Vector2(560, 440)},
			{"sheet": "mobilier", "index": 16, "pos": Vector2(520, 470)},
			{"sheet": "mobilier", "index": 33, "pos": Vector2(330, 540)},
			{"sheet": "mobilier", "index": 6, "pos": Vector2(340, 380)},
			{"sheet": "mobilier", "index": 6, "pos": Vector2(700, 380)},
			{"sheet": "mobilier", "index": 29, "pos": Vector2(70, 380)},
		],
		"width": 800,
		"height": 600,
		"background_color": Color(0.35, 0.32, 0.22),
		"exits": {"west": "Village_Atelier", "south": "Village_Armurerie"},
		"settlement_type": "bourgade",
		"encounter_chance": 0,
		"encounter_table": [],
		"buildings": [
			{
				"name": "Caserne",
				"rect": Rect2(440, 190, 260, 110),
				"color": Color(0.48, 0.48, 0.52),
				"roof_color": Color(0.55, 0.2, 0.2),
				"sprite": "caserne",
				"door_position": Vector2(570, 302),
				"door_label": "Entrer dans la caserne",
				"door_target": "Caserne",
				"door_spawn": Vector2(400, 510),
			},
			{
				"name": "Atelier d'artisan",
				"rect": Rect2(100, 260, 220, 140),
				"color": Color(0.5, 0.4, 0.3),
				"roof_color": Color(0.4, 0.3, 0.45),
				"door_position": Vector2(210, 400),
				"door_label": "Entrer dans l'atelier d'artisan",
				"door_target": "AtelierArtisan",
				"door_spawn": Vector2(400, 510),
			},
		],
	},

	# ---------- Intérieurs (pas de rencontres, pas de sortie par les bords) ----------
	# "interior": true -> sol uni à la place de l'herbe. "doors" : portes
	# d'une zone (position, libellé, zone de destination, point d'arrivée).
	# Les portes des bâtiments extérieurs sont déduites de "buildings".
	"Armurerie": {
		"display_name": "Armurerie",
		"interior": true,
		"width": 800,
		"height": 600,
		"background_color": Color(0.28, 0.22, 0.18),
		"exits": {},
		"settlement_type": "bourgade",
		"encounter_chance": 0,
		"encounter_table": [],
		"doors": [
			{"position": Vector2(400, 565), "label": "Sortir", "target": "Village_Armurerie", "spawn": Vector2(585, 394)},
		],
		# Meubles : "props" (rect, color, label, solid=true par défaut).
		"props": [
			{"rect": Rect2(110, 60, 190, 44), "color": Color(0.35, 0.25, 0.15), "label": "Râtelier d'armes"},
			{"rect": Rect2(500, 60, 190, 44), "color": Color(0.35, 0.25, 0.15), "label": "Présentoir d'armures"},
			{"rect": Rect2(300, 250, 200, 30), "color": Color(0.5, 0.35, 0.2), "label": "Comptoir"},
		],
		"npcs": [
			{
				"name": "Armurier",
				"position": Vector2(400, 228),
				"sprite": "npc_armurier",
				"height": 105,
				"dialogue": [
					"Bienvenue à l'armurerie !",
					"Armes, armures, accessoires : j'achète comme je vends. Un objet racheté vaut la moitié de son prix.",
				],
				"is_merchant": true,
				"shop_kinds": ["weapon", "armor", "accessory"],
				"shop_title": "Armurerie",
			},
		],
	},
	"Atelier": {
		"display_name": "Atelier d'alchimie",
		"interior": true,
		"width": 800,
		"height": 600,
		"background_color": Color(0.2, 0.26, 0.22),
		"exits": {},
		"settlement_type": "bourgade",
		"encounter_chance": 0,
		"encounter_table": [],
		"doors": [
			{"position": Vector2(400, 565), "label": "Sortir", "target": "Village_Atelier", "spawn": Vector2(225, 404)},
		],
		"props": [
			{"rect": Rect2(100, 60, 170, 44), "color": Color(0.3, 0.22, 0.14), "label": "Étagère de fioles"},
			{"rect": Rect2(530, 60, 170, 44), "color": Color(0.3, 0.22, 0.14), "label": "Herbier"},
			{"rect": Rect2(150, 270, 90, 90), "color": Color(0.25, 0.3, 0.35), "label": "Chaudron"},
			{"rect": Rect2(300, 250, 200, 30), "color": Color(0.5, 0.35, 0.2), "label": "Paillasse"},
		],
		"npcs": [
			{
				"name": "Alchimiste",
				"position": Vector2(400, 228),
				"sprite": "npc_alchimiste",
				"height": 95,
				"dialogue": [
					"Bienvenue dans mon atelier !",
					"Apporte-moi des herbes et des cristaux, je t'en ferai de bonnes potions. Je vends aussi les ingrédients.",
				],
				"service": "craft",
			},
		],
	},
	"Forge": {
		"display_name": "Forge",
		"interior": true,
		"width": 800,
		"height": 600,
		"background_color": Color(0.24, 0.2, 0.2),
		"exits": {},
		"settlement_type": "bourgade",
		"encounter_chance": 0,
		"encounter_table": [],
		"doors": [
			{"position": Vector2(400, 565), "label": "Sortir", "target": "Village_Armurerie", "spawn": Vector2(220, 402)},
		],
		"props": [
			{"rect": Rect2(100, 60, 170, 44), "color": Color(0.3, 0.25, 0.22), "label": "Râtelier de marteaux"},
			{"rect": Rect2(530, 60, 170, 44), "color": Color(0.3, 0.25, 0.22), "label": "Réserve de métal"},
			{"rect": Rect2(150, 270, 90, 90), "color": Color(0.35, 0.2, 0.15), "label": "Fourneau"},
			{"rect": Rect2(300, 250, 200, 30), "color": Color(0.4, 0.4, 0.45), "label": "Enclume"},
		],
		"npcs": [
			{
				"name": "Forgeron",
				"position": Vector2(400, 228),
				"sprite": "npc_armurier",
				"height": 105,
				"dialogue": [
					"La forge est chaude, approche !",
					"Apporte-moi du métal : je forge armes et armures de mailles et de plaque. Seuls les forgerons et leurs semblables touchent à l'enclume.",
				],
				"service": "craft",
				"workshop": "forge",
			},
		],
	},
	"Orfevrerie": {
		"display_name": "Orfèvrerie",
		"interior": true,
		"width": 800,
		"height": 600,
		"background_color": Color(0.3, 0.26, 0.2),
		"exits": {},
		"settlement_type": "bourgade",
		"encounter_chance": 0,
		"encounter_table": [],
		"doors": [
			{"position": Vector2(400, 565), "label": "Sortir", "target": "Village", "spawn": Vector2(580, 262)},
		],
		"props": [
			{"rect": Rect2(100, 60, 170, 44), "color": Color(0.35, 0.28, 0.2), "label": "Vitrine de bijoux"},
			{"rect": Rect2(530, 60, 170, 44), "color": Color(0.35, 0.28, 0.2), "label": "Coffre de gemmes"},
			{"rect": Rect2(300, 250, 200, 30), "color": Color(0.5, 0.35, 0.2), "label": "Établi d'orfèvre"},
		],
		"npcs": [
			{
				"name": "Orfèvre",
				"position": Vector2(400, 228),
				"dialogue": [
					"Bienvenue dans mon échoppe.",
					"Anneaux, colliers, talismans : donne-moi des gemmes et de beaux ingrédients. Le métier d'orfèvre n'est pas pour tout le monde.",
				],
				"service": "craft",
				"workshop": "orfevrerie",
			},
		],
	},
	"Trappeur": {
		"display_name": "Cabane de trappeur",
		"interior": true,
		"width": 800,
		"height": 600,
		"background_color": Color(0.26, 0.22, 0.16),
		"exits": {},
		"settlement_type": "bourgade",
		"encounter_chance": 0,
		"encounter_table": [],
		"doors": [
			{"position": Vector2(400, 565), "label": "Sortir", "target": "Village_Atelier", "spawn": Vector2(590, 492)},
		],
		"props": [
			{"rect": Rect2(100, 60, 170, 44), "color": Color(0.35, 0.26, 0.16), "label": "Peaux en séchage"},
			{"rect": Rect2(530, 60, 170, 44), "color": Color(0.35, 0.26, 0.16), "label": "Carquois et pièges"},
			{"rect": Rect2(300, 250, 200, 30), "color": Color(0.45, 0.32, 0.2), "label": "Table de tannage"},
		],
		"npcs": [
			{
				"name": "Trappeur",
				"position": Vector2(400, 228),
				"dialogue": [
					"Chut, tu fais fuir le gibier.",
					"Je tanne les peaux et je fais des flèches. Le gibier, ça se connaît : seuls les gens de la nature peuvent m'aider à travailler.",
				],
				"service": "craft",
				"workshop": "trappeur",
			},
		],
	},
	"AtelierArtisan": {
		"display_name": "Atelier d'artisan",
		"interior": true,
		"width": 800,
		"height": 600,
		"background_color": Color(0.28, 0.24, 0.2),
		"exits": {},
		"settlement_type": "bourgade",
		"encounter_chance": 0,
		"encounter_table": [],
		"doors": [
			{"position": Vector2(400, 565), "label": "Sortir", "target": "Village_Caserne", "spawn": Vector2(210, 462)},
		],
		"props": [
			{"rect": Rect2(100, 60, 170, 44), "color": Color(0.35, 0.28, 0.2), "label": "Outils"},
			{"rect": Rect2(530, 60, 170, 44), "color": Color(0.35, 0.28, 0.2), "label": "Réserve de bois"},
			{"rect": Rect2(300, 250, 200, 30), "color": Color(0.5, 0.35, 0.2), "label": "Grand établi"},
		],
		"npcs": [
			{
				"name": "Maître artisan",
				"position": Vector2(400, 228),
				"dialogue": [
					"Du bois, du métal, de l'huile de coude : voilà mon atelier.",
					"Je fais des arcs, des arbalètes, des boucliers, des armes à feu. Il faut savoir travailler de ses mains.",
				],
				"service": "craft",
				"workshop": "artisan",
			},
		],
	},
	"Caserne": {
		"display_name": "Caserne",
		"interior": true,
		"width": 800,
		"height": 600,
		"background_color": Color(0.24, 0.24, 0.28),
		"exits": {},
		"settlement_type": "bourgade",
		"encounter_chance": 0,
		"encounter_table": [],
		"doors": [
			{"position": Vector2(400, 565), "label": "Sortir", "target": "Village_Caserne", "spawn": Vector2(570, 364)},
		],
		"props": [
			{"rect": Rect2(330, 60, 140, 46), "color": Color(0.45, 0.32, 0.18), "label": "Tableau de quêtes"},
			{"rect": Rect2(90, 70, 150, 40), "color": Color(0.3, 0.3, 0.34), "label": "Casiers d'équipement"},
			{"rect": Rect2(560, 70, 150, 40), "color": Color(0.3, 0.3, 0.34), "label": "Râtelier de lances"},
			{"rect": Rect2(120, 330, 140, 40), "color": Color(0.4, 0.28, 0.16), "label": "Table de garde"},
		],
		"npcs": [
			{
				# Pas de dialogue : [E] ouvre directement le tableau.
				"name": "Tableau de quêtes",
				"position": Vector2(400, 128),
				"service": "quests",
				"marker_color": Color(0.9, 0.75, 0.3),
			},
			{
				"name": "Sergent",
				"position": Vector2(560, 300),
				"sprite": "npc_sergent",
				"height": 105,
				"dialogue": [
					"Au rapport ! Je suis le sergent de la garde du village.",
					"Les Orcs sont de plus en plus audacieux. Regarde le tableau : on y affiche les missions et leur prime.",
					"Reviens ici une fois ta mission accomplie pour toucher ta récompense.",
				],
			},
		],
	},
}

# Renvoie les données d'une zone (dictionnaire vide si inconnue).
static func get_zone(zone_name: String) -> Dictionary:
	if ZONES.has(zone_name):
		return ZONES[zone_name]
	push_warning("WorldMap: zone inconnue '%s'." % zone_name)
	return {}
