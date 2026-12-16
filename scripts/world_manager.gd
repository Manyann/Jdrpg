extends Node

# ============================================================
# world_manager.gd
# Singleton (Autoload) qui garde en mémoire l'état du monde entre les
# changements de scène : zone actuelle, position du joueur, et bientôt
# la composition de l'équipe et les infos de retour après un combat.
#
# INSTALLATION (obligatoire pour que l'état survive au rechargement
# de scène lors d'un changement de zone) :
# 1. Project > Project Settings > onglet "Autoload".
# 2. Path : sélectionne ce fichier (world_manager.gd).
# 3. Node Name : laisse "WorldManager" (doit correspondre exactement,
#    c'est le nom utilisé partout dans le code : WorldManager.xxx).
# 4. Clique "Add".
# ============================================================

# Zone actuellement affichée, et position où le joueur doit apparaître
# dans cette zone (mise à jour à chaque changement de zone, voir
# travel_to_zone).
var current_zone_name: String = "Plaine"
var player_spawn_position: Vector2 = Vector2(400, 300)

# État du personnage hors combat (barre en bas de l'écran, façon
# Dofus). Initialisé une seule fois depuis UnitDatabase (voir
# ensure_party_initialized), puis persiste tel quel entre les zones —
# jusqu'à ce que le vrai combat soit branché et vienne le modifier.
var party_name: String = "Barbare"
var party_max_hp: int = 0
var party_current_hp: int = 0
var party_max_ea: int = 0
var party_current_ea: int = 0
var party_potions: Array = []

# Objets achetés (armes/armures/accessoires/flèches) — voir zone.gd,
# ShopGenerator. Contrairement aux potions, ces objets restent dans
# l'inventaire même une fois équipés (equipped_* n'est qu'une
# référence vers l'un d'entre eux, pas un retrait de la liste).
var party_weapons: Array = []
var party_armors: Array = []
var party_accessories: Array = []
var party_arrows: Array = []

# Quêtes du tableau de la caserne (voir QuestCatalog) : {id: {"state":
# "active" / "complete" / "done", "progress": int}}. Absente = jamais
# acceptée. "complete" = objectif atteint, récompense à récupérer à la
# caserne ; "done" = récompense déjà perçue.
var party_quests: Dictionary = {}

# Ingrédients d'alchimie possédés : {id d'ingrédient (voir
# IngredientCatalog): quantité}. Consommés à la fabrication d'une potion
# (voir Alchemy, zone.gd).
var party_ingredients: Dictionary = {}

# Équipement actuellement porté. Une seule arme et une seule armure à
# la fois, mais plusieurs accessoires possibles simultanément.
var party_equipped_weapon: Weapon = null
var party_equipped_armor: Armor = null
var party_equipped_accessories: Array = []

# Race choisie par le joueur — INDÉPENDAMMENT de la classe (party_name).
# "Humain" par défaut : la seule race sans aucun prérequis ni malus
# dans les données d'origine, un choix neutre raisonnable tant que
# rien ne demande explicitement au joueur de choisir.
var party_race_name: String = "Humain"

# Métier choisi par le joueur (voir metier.gd/MetierDatabase — Guerrier,
# Mage, Voleur, Prêtre... NE PAS confondre avec la race). S'ajoute EN
# PLUS de party_name, qui reste la classe "maison" (stats de base,
# sorts — voir UnitDatabase.TEMPLATES) : le métier n'apporte que ses
# bonus_* et ses compétences (voir CombatUnit.has_skill), sans
# remplacer le système de classe existant. "MG" (Mage, Sorcier) par
# défaut, cohérent avec party_name = "Mage".
var party_metier_short_code: String = "MG"

# Ordre choisi par le joueur SI son métier est Prêtre (voir
# CombatUnit.pretre_order / pretre_spell_catalog.gd) — sans effet pour
# tout autre métier. "Ordre de l'harmonie" par défaut : un choix
# neutre tant que rien ne demande explicitement au joueur de choisir.
var party_pretre_order: String = "Ordre de l'harmonie"

# Monnaie du joueur. Simple var (pas besoin de passer par
# ensure_party_initialized, elle persiste déjà naturellement tant que
# WorldManager reste en mémoire — pas de dépendance à UnitDatabase).
var party_gold: int = 50

# Niveau et expérience — pas encore alimenté par le combat (pas encore
# branché), mais la mécanique est prête : appelle add_experience()
# depuis n'importe où une fois les récompenses de combat en place.
# Niveau et expérience — pas encore alimenté par le combat (pas encore
# branché), mais la mécanique est prête : appelle add_experience()
# depuis n'importe où une fois les récompenses de combat en place.
# Passer du niveau N à N+1 demande N*100 XP.
var party_level: int = 1
var party_current_xp: int = 0
var party_xp_to_next_level: int = party_level * 100

var _party_initialized: bool = false

# ---------- Création du personnage (monde ouvert) ----------
# Un seul personnage de niveau 1, créé sur l'écran character_creation.tscn
# (voir CharacterCreator). Tant qu'il n'est pas créé, la zone d'exploration
# renvoie vers cet écran (voir needs_character_creation). Mettre
# creation_required à false pour lancer directement une zone (tests).
const STARTING_GOLD := 50
var creation_required: bool = true
var character_created: bool = false
var creation_scene_path: String = "res://scenes/character_creation.tscn"

# Identifiant du monde (voir WorldId), créé avec le personnage : c'est celui
# que les autres joueurs saisissent pour rejoindre ce monde quand on
# l'héberge (voir WorldSession.host_world).
var world_id: String = ""

# Nom du personnage (affichage) ; party_name reste le gabarit de classe qui
# fournit le sprite de combat.
var party_character_name: String = "Aventurier"

# Les 6 caractéristiques choisies à la création : {"courage": 10, ...}.
var party_stats: Dictionary = {}

# PV/EA de départ issus de la race et du métier (voir
# TowerManager.get_hp_ea_progression) : remplacent ceux du gabarit de classe.
var party_base_hp: int = 0
var party_base_ea: int = 0

# ---------- Montée de niveau (voir LevelUp) ----------
## Filière de métiers choisie, du métier de base (niveau 1) vers le plus avancé.
## party_metier_short_code est toujours le dernier (le métier actuel).
var party_metier_chain: Array = []
## Points gagnés en montant de niveau et pas encore dépensés.
var party_stat_points_free: int = 0     # +1 caractéristique (niveaux 2-5-8)
var party_combat_points_free: int = 0   # +1 attaque OU parade (niveaux 3-6-9)
var party_attack_bonus: int = 0
var party_parade_bonus: int = 0
var party_destin_points: int = 0        # niveaux 3-6 ; leur emploi viendra plus tard
## Tirage des dés de vie (remplaçable dans les tests pour fixer les résultats).
var level_rng := RandomNumberGenerator.new()
## Textes de la dernière montée de niveau, à afficher une fois (voir take_level_up_notes).
var level_up_notes: Array = []

signal leveled_up(new_level: int)

func needs_character_creation() -> bool:
	return creation_required and not character_created

# Enregistre le personnage créé et remet à neuf tout ce qui en dépend
# (niveau 1, or de départ, inventaires et quêtes vides). `data` vient de
# CharacterCreator.build_data().
func create_character(data: Dictionary) -> void:
	party_character_name = str(data.get("name", "Aventurier"))
	party_race_name = str(data.get("race", "Humain"))
	party_metier_short_code = str(data.get("metier", ""))
	party_pretre_order = str(data.get("pretre_order", party_pretre_order))
	party_stats = Dictionary(data.get("stats", {})).duplicate()
	party_base_hp = int(data.get("base_hp", 50))
	party_base_ea = int(data.get("base_ea", 6))
	party_metier_chain = [party_metier_short_code] if party_metier_short_code != "" else []
	party_stat_points_free = 0
	party_combat_points_free = 0
	party_attack_bonus = 0
	party_parade_bonus = 0
	party_destin_points = LevelUp.start_destin(party_race_name)
	level_up_notes = []

	party_level = 1
	party_current_xp = 0
	party_xp_to_next_level = party_level * 100
	party_gold = STARTING_GOLD
	party_weapons = []
	party_armors = []
	party_accessories = []
	party_arrows = []
	party_quests = {}
	party_ingredients = {}
	party_equipped_weapon = null
	party_equipped_armor = null
	party_equipped_accessories = []
	current_zone_name = "Plaine"
	player_spawn_position = Vector2(400, 300)

	if world_id == "":
		world_id = WorldId.generate()

	character_created = true
	_party_initialized = false
	ensure_party_initialized()

# Applique le personnage créé à une unité de combat fraîchement construite
# (même principe que HexGrid._build_tower_unit) : PV/EA, caractéristiques,
# sprite de la race, métier ; les sorts viennent de la race et du métier.
# Appelé AVANT la pose de l'équipement acheté.
func apply_character_to_unit(unit) -> void:
	unit.unit_name = party_character_name
	unit.base_max_hp = party_base_hp
	unit.base_max_ea = party_base_ea
	unit.progression_managed = true
	unit.base_max_pm = TowerManager.ADVENTURER_BASE_PM
	unit.base_attack_stat = TowerManager.ADVENTURER_BASE_ATTACK + party_attack_bonus
	unit.base_parade_stat = TowerManager.ADVENTURER_BASE_PARADE + party_parade_bonus
	unit.level = party_level
	unit.has_ambidextrie = false
	unit.spells = []
	unit.off_hand_weapon = null
	unit.equipped_weapon = null
	unit.equipped_armor = null
	unit.equipped_armor_pieces = []
	unit.base_courage = int(party_stats.get("courage", unit.base_courage))
	unit.base_intelligence_stat = int(party_stats.get("intelligence", unit.base_intelligence_stat))
	unit.base_charisme_stat = int(party_stats.get("charisme", unit.base_charisme_stat))
	unit.base_adresse_stat = int(party_stats.get("adresse", unit.base_adresse_stat))
	unit.base_force_stat = int(party_stats.get("force", unit.base_force_stat))
	unit.base_chance_stat = int(party_stats.get("chance", unit.base_chance_stat))
	if not party_metier_chain.is_empty():
		var top_first: Array = party_metier_chain.duplicate()
		top_first.reverse()  # Le métier actuel d'abord, puis ses ancêtres.
		unit.forced_metier_chain = top_first
	elif party_metier_short_code != "":
		unit.forced_metier_chain = [party_metier_short_code]
	RaceSprites.apply(unit, party_race_name)

# À appeler avant d'afficher la barre de statut (voir zone.gd) — ne
# fait rien si déjà initialisé, pour ne jamais réinitialiser les PV/EA
# du joueur à chaque changement de zone.
func ensure_party_initialized() -> void:
	if _party_initialized:
		return

	var stats = UnitDatabase.get_base_stats(party_name)
	party_max_hp = party_base_hp if character_created else stats.get("max_hp", 50)
	party_max_ea = party_base_ea if character_created else stats.get("max_ea", 6)
	party_potions = UnitDatabase.build_potions(party_name)

	_party_initialized = true

	recalculate_party_bonuses()  # Applique le bonus de la race par défaut (Humain) dès le départ.
	party_current_hp = party_max_hp
	party_current_ea = party_max_ea

# Ajoute de l'expérience et gère la/les montée(s) de niveau (au cas où
# un gros gain d'XP ferait passer plusieurs niveaux d'un coup). Passer
# du niveau N à N+1 demande N*100 XP (100 pour 1->2, 200 pour 2->3,
# 500 pour 5->6, etc.).
func add_experience(amount: int) -> void:
	party_current_xp += amount

	while party_level < LevelUp.MAX_LEVEL and party_current_xp >= party_xp_to_next_level:
		party_current_xp -= party_xp_to_next_level
		_gain_level()

# Un niveau de plus : 1D de vie, +1 caractéristique / attaque-parade / métier /
# destin selon le niveau (voir LevelUp). Les points sont dépensés ensuite par le
# joueur (increase_stat, spend_combat_point, choose_metier).
func _gain_level() -> void:
	party_level += 1
	party_xp_to_next_level = party_level * 100
	var notes: Array = ["Niveau %d !" % party_level]

	if character_created:
		var gain: Dictionary = LevelUp.roll_hp_gain(party_race_name, level_rng)
		party_base_hp += int(gain["hp"])
		notes.append("Vie : +%d PV (%s)" % [int(gain["hp"]), gain["text"]])
		var racial_stat: String = LevelUp.race_stat_at(party_race_name, party_level)
		if racial_stat != "":
			party_stats[racial_stat] = int(party_stats.get(racial_stat, 0)) + 1
			notes.append("Bonus de race : +1 %s" % TowerManager.STAT_LABELS.get(racial_stat, racial_stat))
		if LevelUp.stat_points_at(party_level) > 0:
			party_stat_points_free += 1
			notes.append("+1 point de caractéristique à répartir")
		if LevelUp.combat_points_at(party_level) > 0:
			party_combat_points_free += 1
			notes.append("+1 point d'attaque ou de parade à répartir")
		if LevelUp.metier_tier_at(party_level) > 0 and not party_metier_chain.is_empty():
			notes.append("Un nouveau métier peut être choisi")
		if LevelUp.destin_points_at(party_level) > 0:
			party_destin_points += 1
			notes.append("+1 point de destin")
		var hp_before := party_max_hp
		recalculate_party_bonuses()
		party_current_hp = mini(party_max_hp, party_current_hp + (party_max_hp - hp_before))  # La vie gagnée est aussi rendue.
	level_up_notes.append_array(notes)
	leveled_up.emit(party_level)

# Renvoie (et vide) les textes des montées de niveau depuis le dernier appel.
func take_level_up_notes() -> Array:
	var notes := level_up_notes
	level_up_notes = []
	return notes

# ----- Ateliers du village (voir WorkshopCatalog) -----

# Le personnage a-t-il accès à cet atelier ? Sans personnage créé (partie de
# test / ancienne partie), tout est ouvert.
func can_use_workshop(workshop: String) -> bool:
	if not character_created:
		return true
	return WorkshopCatalog.can_use(workshop, party_race_name, party_metier_chain)

# Fabrique l'objet `entry_id` de l'atelier : vérifie l'accès, consomme les
# ingrédients et range l'objet. Renvoie "" si tout va bien, sinon la raison.
func craft_item(workshop: String, entry_id: String) -> String:
	if not can_use_workshop(workshop):
		return "Réservé à : %s" % WorkshopCatalog.access_text(workshop)
	var entry: Dictionary = WorkshopCatalog.find_entry(workshop, entry_id)
	if entry.is_empty():
		return "Recette inconnue"
	var item = WorkshopCatalog.build_item(entry)
	if item == null:
		return "Objet non fabricable"
	if not has_ingredients(entry["recipe"]):
		return "Il manque des ingrédients"
	consume_ingredients(entry["recipe"])
	match str(entry["kind"]):
		"weapon":
			party_weapons.append(item)
		"armor":
			party_armors.append(item)
		"accessory":
			party_accessories.append(item)
		"arrow":
			party_arrows.append(item)
		"potion":
			party_potions.append(item)
	return ""

# Vrai s'il reste quelque chose à choisir (voir level_up_panel.gd).
func has_level_up_choices() -> bool:
	return party_stat_points_free > 0 or party_combat_points_free > 0 or pending_metier_tier() > 0

# ----- Caractéristiques (niveaux 2-5-8) -----

# Pourquoi on ne peut PAS augmenter `stat` ("" = on peut) : mêmes limites que
# la création (maximum de la race, plafond du niveau 13/14/15/16, limite d'un
# métier déjà choisi).
func stat_increase_block_reason(stat: String) -> String:
	if not character_created:
		return "Aucun personnage"
	if not TowerManager.STAT_KEYS.has(stat):
		return "Caractéristique inconnue"
	if party_stat_points_free <= 0:
		return "Aucun point à répartir"
	var value := int(party_stats.get(stat, 0))
	var race_cap: int = TowerManager.get_race_stat_cap(party_race_name, stat)
	if race_cap >= 0 and value >= race_cap:
		return "Maximum imposé par la race : %d" % race_cap
	if not TowerManager._is_level_cap_exempt(party_race_name, stat):
		var level_cap: int = TowerManager.get_level_stat_cap(party_level)
		if value >= level_cap:
			return "Limite du niveau %d : %d" % [party_level, level_cap]
	for code in party_metier_chain:
		var m = MetierDatabase.build(str(code))
		if m == null:
			continue
		for req in m.prereqs:
			if req.get("stat", "") == stat and req.get("type", "min") == "max" and value + 1 > int(req.get("value", 0)):
				return "Dépasserait la limite du métier %s" % m.metier_name
	return ""

func increase_stat(stat: String) -> bool:
	if stat_increase_block_reason(stat) != "":
		return false
	party_stats[stat] = int(party_stats.get(stat, 0)) + 1
	party_stat_points_free -= 1
	return true

# ----- Attaque / parade (niveaux 3-6-9) -----

func spend_combat_point(kind: String) -> bool:
	if not character_created or party_combat_points_free <= 0:
		return false
	match kind:
		"attack":
			party_attack_bonus += 1
		"parade":
			party_parade_bonus += 1
		_:
			return false
	party_combat_points_free -= 1
	return true

# ----- Métier (niveaux 4-7-10) -----

# Palier de métier (4, 7 ou 10) qu'il reste à choisir, 0 s'il n'y en a pas.
# Le choix reste ouvert tant qu'il n'est pas fait, même longtemps après le niveau.
func pending_metier_tier() -> int:
	if not character_created or party_metier_chain.is_empty():
		return 0
	var next_index := party_metier_chain.size()
	if next_index >= LevelUp.METIER_TIERS.size():
		return 0
	var tier := int(LevelUp.METIER_TIERS[next_index])
	return tier if party_level >= tier else 0

# Évolutions du métier actuel : [{"code","name","available","missing"}]. Celles
# que la race interdit sont absentes ; celles dont il manque des caractéristiques
# sont présentes mais indisponibles (available = false, "missing" dit lesquelles).
func metier_choices() -> Array:
	var result: Array = []
	if pending_metier_tier() == 0:
		return result
	var ancestors: Array = []
	for code in party_metier_chain:
		ancestors.append(MetierDatabase.build(str(code)))
	var current: String = str(party_metier_chain.back())
	for code in MetierDatabase.list_all_metier_short_codes():
		var m = MetierDatabase.build(code)
		if m == null or not m.parent_codes.has(current):
			continue
		if not TowerManager._is_metier_allowed(party_race_name, code):
			continue
		var chain: Array = ancestors.duplicate()
		chain.append(m)
		if not TowerManager._is_chain_possible(party_race_name, chain):
			continue
		var missing: String = TowerManager.get_unmet_prereq_text(party_stats, m.prereqs)
		result.append({"code": code, "name": m.metier_name, "available": missing == "", "missing": missing})
	return result

# Choisit le nouveau métier. Renvoie "" si tout va bien, sinon la raison du refus.
func choose_metier(code: String) -> String:
	if pending_metier_tier() == 0:
		return "Aucun métier à choisir pour l'instant"
	for choice in metier_choices():
		if choice["code"] != code:
			continue
		if not choice["available"]:
			return "Caractéristiques insuffisantes : %s" % choice["missing"]
		var m = MetierDatabase.build(code)
		var extra: Dictionary = TowerManager.METIER_EXTRA_BONUS.get(code, {})
		var hp_bonus: int = int(m.bonus_vie) + int(extra.get("hp", 0))
		var ea_bonus: int = int(m.bonus_mana) + int(extra.get("ea", 0))
		party_metier_chain.append(code)
		party_metier_short_code = code
		party_base_hp = maxi(1, party_base_hp + hp_bonus)
		party_base_ea = maxi(0, party_base_ea + ea_bonus)
		var hp_before := party_max_hp
		var ea_before := party_max_ea
		recalculate_party_bonuses()
		party_current_hp = clampi(party_current_hp + (party_max_hp - hp_before), 1, party_max_hp)
		party_current_ea = clampi(party_current_ea + (party_max_ea - ea_before), 0, party_max_ea)
		return ""
	return "Ce métier n'est pas proposé"

func add_gold(amount: int) -> void:
	party_gold += amount

func add_ingredient(id: String, amount: int = 1) -> void:
	party_ingredients[id] = party_ingredients.get(id, 0) + amount

func get_ingredient_count(id: String) -> int:
	return party_ingredients.get(id, 0)

# Vrai si tous les ingrédients de la recette (voir Alchemy.recipe_for) sont
# disponibles en quantité suffisante.
func has_ingredients(recipe: Dictionary) -> bool:
	for id in recipe.keys():
		if get_ingredient_count(id) < recipe[id]:
			return false
	return true

# Consomme les ingrédients d'une recette. Renvoie false (sans rien retirer)
# s'il en manque.
func consume_ingredients(recipe: Dictionary) -> bool:
	if not has_ingredients(recipe):
		return false
	for id in recipe.keys():
		party_ingredients[id] -= recipe[id]
		if party_ingredients[id] <= 0:
			party_ingredients.erase(id)
	return true

# ---------- Quêtes ----------

# "available" (jamais acceptée) / "active" / "complete" / "done".
func get_quest_state(id: String) -> String:
	return party_quests.get(id, {}).get("state", "available")

func get_quest_progress(id: String) -> int:
	return party_quests.get(id, {}).get("progress", 0)

# Accepte une quête disponible (niveau suffisant). Renvoie false sinon.
func accept_quest(id: String) -> bool:
	var data = QuestCatalog.get_data(id)
	if data.is_empty() or get_quest_state(id) != "available":
		return false
	if party_level < data.get("min_level", 1):
		return false
	party_quests[id] = {"state": "active", "progress": 0}
	return true

# À appeler à la fin d'un combat de rencontre GAGNÉ avec la liste des noms
# d'ennemis affrontés : fait avancer les quêtes actives et marque comme
# "complete" celles dont l'objectif est atteint.
func update_quest_progress(enemy_names: Array) -> void:
	for id in party_quests.keys():
		var quest = party_quests[id]
		if quest["state"] != "active":
			continue
		var data = QuestCatalog.get_data(id)
		var gained := 0
		match data.get("type", ""):
			"victory":
				gained = 1
			"kill":
				for enemy_name in enemy_names:
					if enemy_name == data.get("target", ""):
						gained += 1
		quest["progress"] = min(quest["progress"] + gained, data.get("count", 1))
		if quest["progress"] >= data.get("count", 1):
			quest["state"] = "complete"

# Verse la récompense d'une quête terminée. Renvoie false si elle n'est
# pas dans l'état "complete".
func claim_quest_reward(id: String) -> bool:
	if get_quest_state(id) != "complete":
		return false
	var data = QuestCatalog.get_data(id)
	add_gold(data.get("reward_gold", 0))
	add_experience(data.get("reward_xp", 0))
	party_quests[id]["state"] = "done"
	return true

# Dépense de l'or si possible. Renvoie false (et ne change rien) si le
# joueur n'a pas assez d'or — à toujours vérifier avant un achat.
func spend_gold(amount: int) -> bool:
	if party_gold < amount:
		return false
	party_gold -= amount
	return true

# Recalcule party_max_hp/party_max_ea à partir des stats de base de la
# classe + les bonus PV/EA de l'équipement actuellement porté. Les
# autres bonus (Attaque, Parade, Armure...) sont pleinement gérés côté
# combat (voir CombatUnit._recalculate_stats) mais n'ont pas encore
# d'affichage en exploration (aucune de ces stats n'y est montrée) —
# seuls PV/EA sont donc répercutés ici, pour un effet visible
# immédiat dans la barre de statut.
func recalculate_party_bonuses() -> void:
	var base_stats = UnitDatabase.get_base_stats(party_name)
	var bonus_hp = 0
	var bonus_ea = 0

	var equipment: Array = []
	if party_equipped_weapon != null:
		equipment.append(party_equipped_weapon)
	if party_equipped_armor != null:
		equipment.append(party_equipped_armor)
	for accessory in party_equipped_accessories:
		equipment.append(accessory)

	# Personnage créé : ses PV/EA de départ comptent déjà la race et le métier
	# (voir party_base_hp), seul l'équipement s'y ajoute.
	if not character_created:
		var race = RaceDatabase.build(party_race_name)
		if race != null:
			equipment.append(race)

		var metier = MetierDatabase.build(party_metier_short_code) if party_metier_short_code != "" else null
		if metier != null:
			equipment.append(metier)

	for item in equipment:
		bonus_hp += item.bonus_vie
		bonus_ea += item.bonus_mana

	party_max_hp = (party_base_hp if character_created else base_stats.get("max_hp", 50)) + bonus_hp
	party_max_ea = (party_base_ea if character_created else base_stats.get("max_ea", 6)) + bonus_ea
	party_current_hp = min(party_current_hp, party_max_hp)
	party_current_ea = min(party_current_ea, party_max_ea)

# Appelé par TurnManager à la fin d'un combat déclenché par une
# rencontre d'exploration (voir show_combat_end/_return_to_exploration
# dans turn_manager.gd). Synchronise l'état du joueur et revient à la
# zone d'exploration.
#
# `surviving_hp`/`surviving_ea` : PV/EA du personnage à la fin du
# combat (uniquement significatif en cas de victoire — en cas de
# défaite, l'unité du joueur a été détruite, on ne peut plus lire ses
# PV, donc ces deux paramètres sont ignorés et une valeur de
# réapparition par défaut est utilisée à la place).
func finish_encounter_combat(victory: bool, surviving_hp: int, surviving_ea: int, human_enemies_fought: int = 0) -> void:
	if victory:
		party_current_hp = min(surviving_hp, party_max_hp)
		party_current_ea = min(surviving_ea, party_max_ea)
		current_zone_name = return_zone_name
		player_spawn_position = return_position
		update_quest_progress(pending_encounter_enemies)

		# Premiers soins (PS) / Récupération (RE) : appliqués APRÈS la
		# survie des PV/EA de fin de combat — un vrai "en plus", pas un
		# remplacement. "Chaque personne du groupe" = notre unique
		# personnage suivi pour l'instant (pas de groupe multi-membres
		# côté exploration). Vérifie la race ET le métier (mêmes codes,
		# voir SkillDatabase).
		var codes: Array = []
		var race = RaceDatabase.build(party_race_name)
		if race != null:
			for c in race.inherited_skill_codes:
				codes.append(c.rstrip("*"))
		var metier = MetierDatabase.build(party_metier_short_code)
		if metier != null:
			for c in metier.inherited_skill_codes:
				codes.append(c.rstrip("*"))
		if codes.has("PS"):
			party_current_hp = min(party_current_hp + randi_range(1, 6) + 1, party_max_hp)
		if codes.has("RE"):
			party_current_ea = min(party_current_ea + randi_range(1, 6) + 1, party_max_ea)

		# Tout l'or de "butin" de fin de combat (récompense de base +
		# Larcin) est regroupé AVANT d'être versé, pour que le bonus du
		# Chasseur de trésor (+15%, voir plus bas) s'applique sur le
		# TOTAL — pas juste sur une des deux sources séparément.
		var loot_gold = 20  # Petite récompense de victoire — à ajuster/relier plus tard à la difficulté réelle des ennemis vaincus si besoin.

		# Larcin (Voleur) : +5 PO par ennemi HUMAIN affronté ce combat
		# (voir TurnManager.start_combat / HexGrid.human_enemies_fought).
		if party_metier_short_code == "VO" and human_enemies_fought > 0:
			var larcin_gold = human_enemies_fought * 5
			loot_gold += larcin_gold
			print("Larcin : +%d PO (%d ennemi(s) humain(s))." % [larcin_gold, human_enemies_fought])

		# Récit (Barde) / Récit épique (Ménestrel, 1D20 au lieu de 1D12 —
		# Ménestrel EST un Barde avancé, donc remplace Récit plutôt que
		# de s'y ajouter) : +1D en plus, après tout le reste (PS/RE compris).
		if party_metier_short_code == "BD" or party_metier_short_code == "ML":
			var recit_sides = 20 if party_metier_short_code == "ML" else 12
			var recit_ea = randi_range(1, recit_sides)
			party_current_ea = min(party_current_ea + recit_ea, party_max_ea)
			print("%s : +%d EA." % ["Récit épique" if party_metier_short_code == "ML" else "Récit", recit_ea])

		# Chasseur de trésor : +15% sur TOUT le butin d'or de fin de
		# combat (le total ci-dessus, Larcin compris).
		if party_metier_short_code == "CT":
			var bonus = int(round(loot_gold * 0.15))
			loot_gold += bonus
			print("Chasseur de trésor : +%d PO (+15%%)." % bonus)

		add_gold(loot_gold)
		add_experience(30)

		# Butin d'ingrédients / métaux / gemmes selon la zone du combat (voir
		# IngredientCatalog.roll_loot). Le Chasseur
		# de trésor (CT) a +10 points sur chaque chance.
		var ingredient_bonus = 10 if party_metier_short_code == "CT" else 0
		var ingredient_loot = IngredientCatalog.roll_loot(pending_encounter_enemies, return_zone_name, ingredient_bonus)
		for ingredient_id in ingredient_loot.keys():
			add_ingredient(ingredient_id, ingredient_loot[ingredient_id])
		last_loot_message = "Butin : %d Or" % loot_gold
		if not ingredient_loot.is_empty():
			last_loot_message += ", " + IngredientCatalog.loot_text(ingredient_loot)
	else:
		# Défaite : réapparition au village avec la moitié des PV, EA
		# pleine. Pas d'écran "Game Over" pour l'instant.
		current_zone_name = "Village"
		player_spawn_position = Vector2(400, 400)
		party_current_hp = int(party_max_hp / 2.0)
		party_current_ea = party_max_ea

	combat_from_encounter = false
	forced_placement_mode = ""
	pending_encounter_enemies = []

	var err = get_tree().change_scene_to_file(zone_scene_path)
	if err != OK:
		push_warning("WorldManager: impossible de charger '%s' (code erreur %d). Vérifie/ajuste zone_scene_path." % [zone_scene_path, err])

# Renseignés juste avant de déclencher un combat (rencontre) : quels
# ennemis affronter, et où revenir une fois le combat terminé. Pas
# encore lus par la scène de combat (à brancher à l'étape suivante).
var pending_encounter_enemies: Array = []

# Résumé du butin du dernier combat gagné, affiché une fois par la zone
# au retour de l'exploration (puis vidé).
var last_loot_message: String = ""
var return_zone_name: String = ""
var return_position: Vector2 = Vector2.ZERO

# ⚠️ À VÉRIFIER/AJUSTER : chemins réels de tes deux scènes dans ton
# projet. Si le mauvais chemin est utilisé, un avertissement clair
# s'affiche dans la console au lieu de planter — corrige ces deux
# lignes en conséquence.
var combat_scene_path: String = "res://scenes/combat.tscn"
var zone_scene_path: String = "res://scenes/zone.tscn"

# Vrai pendant qu'un combat est en cours suite à une rencontre
# d'exploration (par opposition à un lancement direct de la scène de
# combat pour la tester toute seule) — conditionne le retour
# automatique vers l'exploration à la fin du combat (voir
# TurnManager.show_combat_end/_return_to_exploration).
var combat_from_encounter: bool = false

# "classic" ou "ambush" — mode de placement forcé pour ce combat
# (tiré au sort dans start_encounter_combat, jamais "defense" pour une
# rencontre aléatoire). Vide = pas de mode forcé (choix manuel normal).
var forced_placement_mode: String = ""

# Déclenche le passage à la scène de combat suite à une rencontre
# d'exploration. Tire le mode de placement (20% Embuscade, 80%
# Classique) et prépare tout ce dont HexGrid/PlacementManager auront
# besoin au chargement (voir HexGrid._ready(), PlacementManager.start_placement_phase).
func start_encounter_combat(enemies: Array, from_zone: String, from_position: Vector2) -> void:
	pending_encounter_enemies = enemies
	return_zone_name = from_zone
	return_position = from_position
	combat_from_encounter = true
	forced_placement_mode = "ambush" if randf() < 0.2 else "classic"
	# Les autres joueurs voient que ce personnage est en combat.
	WorldSession.send_local_state(from_zone, from_position, WorldSession.STATE_COMBAT)

	var err = get_tree().change_scene_to_file(combat_scene_path)
	if err != OK:
		push_warning("WorldManager: impossible de charger '%s' (code erreur %d). Vérifie/ajuste combat_scene_path." % [combat_scene_path, err])
		combat_from_encounter = false  # On reste en exploration plutôt que de rester bloqué.

# Change la zone courante et la position d'arrivée du joueur. Appelé
# par zone.gd quand le joueur franchit un bord ; le script appelant
# doit ensuite recharger la scène (get_tree().reload_current_scene())
# pour que le changement prenne effet visuellement.
func travel_to_zone(zone_name: String, spawn_position: Vector2) -> void:
	current_zone_name = zone_name
	player_spawn_position = spawn_position

# ---------- Sauvegarde du monde ----------
# Fichiers JSON dans user://world_saves/ (voir WorldSave). Contenu : l'identifiant
# du monde, le personnage (race, métier, caractéristiques, niveau, PV/EA, or),
# la zone et la position, l'inventaire (potions, armes, armures, accessoires,
# flèches, ingrédients), l'équipement porté et les quêtes. Non sauvegardés :
# le stock des marchands (retiré à chaque chargement de zone) et la session
# multijoueur (WorldSession : on se reconnecte à la main).

func _equipped_ref(item, list: Array) -> Dictionary:
	if item == null:
		return {}
	var index := list.find(item)
	if index >= 0:
		return {"index": index}
	return {"data": ItemSerializer.to_dict(item)}

# `position` : position de l'avatar au moment de la sauvegarde (par défaut le
# point d'arrivée dans la zone).
func to_save_dict(position: Vector2 = Vector2(-1, -1)) -> Dictionary:
	var at := position if position.x >= 0.0 else player_spawn_position
	var accessory_refs: Array = []
	for accessory in party_equipped_accessories:
		accessory_refs.append(_equipped_ref(accessory, party_accessories))
	return {
		"version": WorldSave.VERSION,
		"world_id": world_id,
		"character": {
			"name": party_character_name,
			"race": party_race_name,
			"metier": party_metier_short_code,
			"metier_chain": party_metier_chain.duplicate(),
			"stat_points_free": party_stat_points_free,
			"combat_points_free": party_combat_points_free,
			"attack_bonus": party_attack_bonus,
			"parade_bonus": party_parade_bonus,
			"destin_points": party_destin_points,
			"pretre_order": party_pretre_order,
			"stats": party_stats.duplicate(),
			"base_hp": party_base_hp,
			"base_ea": party_base_ea,
			"level": party_level,
			"xp": party_current_xp,
			"hp": party_current_hp,
			"ea": party_current_ea,
			"gold": party_gold,
		},
		"position": {"zone": current_zone_name, "x": at.x, "y": at.y},
		"inventory": {
			"potions": ItemSerializer.list_to_dicts(party_potions),
			"weapons": ItemSerializer.list_to_dicts(party_weapons),
			"armors": ItemSerializer.list_to_dicts(party_armors),
			"accessories": ItemSerializer.list_to_dicts(party_accessories),
			"arrows": ItemSerializer.list_to_dicts(party_arrows),
			"ingredients": party_ingredients.duplicate(),
		},
		"equipped": {
			"weapon": _equipped_ref(party_equipped_weapon, party_weapons),
			"armor": _equipped_ref(party_equipped_armor, party_armors),
			"accessories": accessory_refs,
		},
		"quests": party_quests.duplicate(true),
		"summary": {
			"saved_at": Time.get_datetime_string_from_system(false, true),
			"name": party_character_name,
			"race": party_race_name,
			"metier": party_metier_short_code,
			"level": party_level,
			"zone": current_zone_name,
			"gold": party_gold,
			"world_id": world_id,
		},
	}

# Filière de métiers d'une sauvegarde : codes connus seulement, au plus un par
# palier atteint (4, 7, 10 selon le niveau) ; à défaut, le métier de base seul
# (anciennes sauvegardes).
func _load_metier_chain(raw, base_code: String, level: int) -> Array:
	var chain: Array = []
	if raw is Array:
		for code in raw:
			if MetierDatabase.build(str(code)) == null:
				break
			chain.append(str(code))
	var max_len := 1
	for tier in [4, 7, 10]:
		if level >= tier:
			max_len += 1
	if chain.size() > max_len:
		chain.resize(max_len)
	if chain.is_empty() and base_code != "":
		chain = [base_code]
	return chain

func _restore_equipped(ref, list: Array, builder: Callable):
	if not (ref is Dictionary) or ref.is_empty():
		return null
	if ref.has("index"):
		var index := int(ref["index"])
		return list[index] if index >= 0 and index < list.size() else null
	if ref.get("data") is Dictionary:
		return builder.call(ref["data"])
	return null

# Remplace l'état du monde par celui de `data`. Renvoie "" si tout va bien,
# sinon l'explication (l'état actuel n'est alors PAS modifié).
func load_save_dict(data: Dictionary) -> String:
	var character = data.get("character")
	var inventory = data.get("inventory", {})
	if not (character is Dictionary) or not (inventory is Dictionary):
		return "Sauvegarde invalide (personnage illisible)."

	var race_name := str(character.get("race", ""))
	if not RaceDatabase.list_all_race_names().has(race_name):
		return "Race inconnue dans la sauvegarde : « %s »." % race_name
	var metier_code := str(character.get("metier", ""))
	if metier_code != "" and not MetierDatabase.list_all_metier_short_codes().has(metier_code):
		return "Métier inconnu dans la sauvegarde : « %s »." % metier_code

	var stats: Dictionary = {}
	var saved_stats = character.get("stats", {})
	if not (saved_stats is Dictionary):
		return "Sauvegarde invalide (caractéristiques)."
	for stat in TowerManager.STAT_KEYS:
		stats[stat] = clampi(int(saved_stats.get(stat, TowerManager.get_stat_default(stat))), 1, 99)

	var where = data.get("position", {})
	var zone_name := str(where.get("zone", "Plaine")) if where is Dictionary else "Plaine"
	if not WorldMap.ZONES.has(zone_name):
		zone_name = "Plaine"
	var spawn := Vector2(float(where.get("x", 400)), float(where.get("y", 300))) if where is Dictionary else Vector2(400, 300)

	var potions: Array = []
	for entry in inventory.get("potions", []):
		if entry is Dictionary:
			potions.append(ItemSerializer.potion_from(entry))
	var weapons: Array = []
	for entry in inventory.get("weapons", []):
		if entry is Dictionary:
			weapons.append(ItemSerializer.weapon_from(entry))
	var armors: Array = []
	for entry in inventory.get("armors", []):
		if entry is Dictionary:
			armors.append(ItemSerializer.armor_from(entry))
	var accessories: Array = []
	for entry in inventory.get("accessories", []):
		if entry is Dictionary:
			accessories.append(ItemSerializer.accessory_from(entry))
	var arrows: Array = []
	for entry in inventory.get("arrows", []):
		if entry is Dictionary:
			arrows.append(ItemSerializer.arrow_from(entry))

	var ingredients: Dictionary = {}
	var saved_ingredients = inventory.get("ingredients", {})
	if saved_ingredients is Dictionary:
		for id in saved_ingredients.keys():
			if not IngredientCatalog.get_data(str(id)).is_empty() and int(saved_ingredients[id]) > 0:
				ingredients[str(id)] = int(saved_ingredients[id])

	var quests: Dictionary = {}
	var saved_quests = data.get("quests", {})
	if saved_quests is Dictionary:
		for id in saved_quests.keys():
			var entry = saved_quests[id]
			if QuestCatalog.get_data(str(id)).is_empty() or not (entry is Dictionary):
				continue
			var state := str(entry.get("state", ""))
			if state in ["active", "complete", "done"]:
				quests[str(id)] = {"state": state, "progress": maxi(0, int(entry.get("progress", 0)))}

	var equipped = data.get("equipped", {})
	if not (equipped is Dictionary):
		equipped = {}
	var equipped_accessories: Array = []
	for ref in equipped.get("accessories", []):
		var restored = _restore_equipped(ref, accessories, ItemSerializer.accessory_from)
		if restored != null:
			equipped_accessories.append(restored)

	var party_level_for_load := clampi(int(character.get("level", 1)), 1, LevelUp.MAX_LEVEL)

	# Tout est valide : on applique.
	party_character_name = str(character.get("name", "Aventurier"))
	party_race_name = race_name
	party_metier_chain = _load_metier_chain(character.get("metier_chain", []), metier_code, party_level_for_load)
	party_metier_short_code = party_metier_chain.back() if not party_metier_chain.is_empty() else metier_code
	party_stat_points_free = maxi(0, int(character.get("stat_points_free", 0)))
	party_combat_points_free = maxi(0, int(character.get("combat_points_free", 0)))
	party_attack_bonus = maxi(0, int(character.get("attack_bonus", 0)))
	party_parade_bonus = maxi(0, int(character.get("parade_bonus", 0)))
	party_destin_points = maxi(0, int(character.get("destin_points", 0)))
	level_up_notes = []
	party_pretre_order = str(character.get("pretre_order", party_pretre_order))
	party_stats = stats
	party_base_hp = maxi(1, int(character.get("base_hp", 30)))
	party_base_ea = maxi(0, int(character.get("base_ea", 6)))
	party_level = clampi(int(character.get("level", 1)), 1, LevelUp.MAX_LEVEL)
	party_current_xp = maxi(0, int(character.get("xp", 0)))
	party_xp_to_next_level = party_level * 100
	party_gold = maxi(0, int(character.get("gold", 0)))
	party_potions = potions
	party_weapons = weapons
	party_armors = armors
	party_accessories = accessories
	party_arrows = arrows
	party_ingredients = ingredients
	party_quests = quests
	party_equipped_weapon = _restore_equipped(equipped.get("weapon", {}), weapons, ItemSerializer.weapon_from)
	party_equipped_armor = _restore_equipped(equipped.get("armor", {}), armors, ItemSerializer.armor_from)
	party_equipped_accessories = equipped_accessories
	world_id = str(data.get("world_id", world_id))
	current_zone_name = zone_name
	player_spawn_position = spawn

	character_created = true
	_party_initialized = true
	party_current_hp = maxi(1, int(character.get("hp", party_base_hp)))
	party_current_ea = maxi(0, int(character.get("ea", party_base_ea)))
	recalculate_party_bonuses()  # Recalcule PV/EA max avec l'équipement, puis plafonne les PV/EA courants.
	combat_from_encounter = false
	pending_encounter_enemies = []
	last_loot_message = ""
	return ""

# Sauvegarde dans l'emplacement (1..SLOT_COUNT). Renvoie "" ou l'erreur.
func save_to_slot(slot: int, position: Vector2 = Vector2(-1, -1)) -> String:
	if not character_created:
		return "Rien à sauvegarder : aucun personnage."
	return WorldSave.write(slot, to_save_dict(position))

# Charge un emplacement. Renvoie "" si tout va bien, sinon l'erreur. À
# l'appelant de recharger la zone (voir reload_after_load).
func load_from_slot(slot: int) -> String:
	var result: Dictionary = WorldSave.read(slot)
	if not bool(result["ok"]):
		return str(result["error"])
	return load_save_dict(result["data"])

# Sauvegarde automatique (emplacement 0), à l'arrivée dans une zone.
func autosave(position: Vector2 = Vector2(-1, -1)) -> void:
	if not character_created:
		return
	var error: String = WorldSave.write(WorldSave.AUTO_SLOT, to_save_dict(position))
	if error != "":
		push_warning("WorldManager: sauvegarde automatique impossible : %s" % error)

# Recharge la scène d'exploration (après un chargement).
func reload_after_load() -> void:
	get_tree().change_scene_to_file(zone_scene_path)
