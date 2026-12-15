extends RefCounted
class_name CharacterCreator

# ============================================================
# character_creator.gd
# Logique de création du personnage du MONDE OUVERT : UN seul
# personnage, de niveau 1. Réutilise les règles de la Tour de l'infini
# (races, 6 caractéristiques, minimums/maximums de race, métiers de base
# permis, PV/EA de départ) en s'appuyant sur TowerManager, dont
# team[0] sert de brouillon. Rien de ce qui concerne l'équipe, les 16
# points de niveaux ou l'or de la Tour n'est utilisé.
#
# L'écran (character_creation.gd) ne fait que de l'affichage ; tout ce
# qui est règle est ici. Résultat final : build_data() -> à passer à
# WorldManager.create_character().
# ============================================================

const INDEX := 0
const PRETRE_CODE := "PR"
const PRETRE_ORDERS: Array = ["Ordre de l'harmonie", "Ordre du néant", "Ordre du cycle éternel"]
const MAX_NAME_LENGTH := 20

var character_name: String = "Aventurier"

# Repart d'un brouillon neuf : 1 personnage de niveau 1, première race.
func begin() -> void:
	TowerManager.reset()
	TowerManager.add_character()

func _c():
	return TowerManager.team[INDEX]

# ----- Race -----

func races() -> Array:
	return TowerManager.get_available_races()

func race() -> String:
	return _c().race_name

func set_race(race_name: String) -> void:
	TowerManager.set_race(INDEX, race_name)

# ----- Caractéristiques -----

func stat_keys() -> Array:
	return TowerManager.STAT_KEYS

func stat_label(stat: String) -> String:
	return TowerManager.STAT_LABELS.get(stat, stat)

func stat_value(stat: String) -> int:
	return TowerManager.get_stat_value(INDEX, stat)

func stats() -> Dictionary:
	return TowerManager.get_stats(INDEX)

func points_unspent() -> int:
	return TowerManager.get_stat_points_unspent(INDEX)

func points_pool() -> int:
	return TowerManager.get_stat_pool(INDEX)

func pool_breakdown() -> String:
	return TowerManager.get_stat_pool_breakdown(INDEX)

func increase_block_reason(stat: String) -> String:
	return TowerManager.get_stat_increase_block_reason(INDEX, stat)

func decrease_block_reason(stat: String) -> String:
	return TowerManager.get_stat_decrease_block_reason(INDEX, stat)

func increase(stat: String) -> void:
	TowerManager.increase_stat(INDEX, stat)

func decrease(stat: String) -> void:
	TowerManager.decrease_stat(INDEX, stat)

# Remet toutes les caractéristiques à leur valeur de départ (métier conservé
# s'il reste valide).
func reset_stats() -> void:
	for stat in TowerManager.STAT_KEYS:
		_c().stat_points[stat] = 0
	TowerManager.revalidate_metiers(INDEX)

# ----- Métier (de base seulement : le niveau 1 n'a pas d'évolution) -----

# [{"code", "name", "available", "missing"}] : les métiers interdits à la
# race sont absents, ceux dont les caractéristiques ne suffisent pas sont
# marqués indisponibles avec ce qui manque.
func metier_choices() -> Array:
	return TowerManager.get_base_metier_choices(INDEX)

func metier() -> String:
	return _c().metier_code_l1

# "" = aucun métier. Renvoie false si refusé.
func set_metier(code: String) -> bool:
	return TowerManager.set_metier(INDEX, 1, code)

func has_pretre() -> bool:
	return metier() == PRETRE_CODE

func pretre_order() -> String:
	return _c().pretre_order

func set_pretre_order(order: String) -> void:
	TowerManager.set_pretre_order(INDEX, order)

# ----- Aperçu et validation -----

# {"hp", "ea", "detail"} : PV/EA de départ et leur détail.
func preview() -> Dictionary:
	return TowerManager.get_hp_ea_progression(INDEX)

# "" = le personnage peut être validé, sinon la raison.
func invalid_reason() -> String:
	if character_name.strip_edges() == "":
		return "Donne un nom à ton personnage."
	if race() == "":
		return "Choisis une race."
	if points_unspent() < 0:
		return "Trop de points répartis."
	return ""

# Avertissement (non bloquant) : points de caractéristiques non dépensés.
func warning() -> String:
	var left := points_unspent()
	if left > 0:
		return "%d point(s) de caractéristiques non dépensé(s)." % left
	return ""

# Données prêtes pour WorldManager.create_character().
func build_data() -> Dictionary:
	var progression := preview()
	return {
		"name": character_name.strip_edges().substr(0, MAX_NAME_LENGTH),
		"race": race(),
		"metier": metier(),
		"stats": stats(),
		"pretre_order": pretre_order() if has_pretre() else TowerManager.DEFAULT_PRETRE_ORDER,
		"base_hp": int(progression["hp"]),
		"base_ea": int(progression["ea"]),
	}
