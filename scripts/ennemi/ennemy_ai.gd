extends RefCounted
class_name EnemyAI

# ============================================================
# enemy_ai.gd — IA des unités ennemies (Tour de l'infini).
#
# Principe : l'IA joue EXACTEMENT comme le joueur, via les mêmes fonctions
# de HexGrid — get_reachable_cells + move_unit pour se déplacer (en
# dépensant des PM), enter_targeting_mode puis _handle_spell_target_click
# pour attaquer. Portée, ligne de vue, coût en EA et nombre d'actions par
# tour sont donc vérifiés par le jeu lui-même : aucune règle n'est
# réécrite ici, l'IA ne peut pas tricher.
#
# Comportement (volontairement simple, à enrichir) :
#  1. Elle regarde, pour chaque case où elle peut aller (PM disponibles) et
#     chaque ennemi, quelle attaque serait possible depuis cette case.
#  2. Elle choisit la meilleure : un coup qui TUE d'abord, puis le plus de
#     dégâts, en se déplaçant le moins possible ; un tireur préfère rester
#     loin. Elle va à cette case, puis attaque.
#  3. Si aucune attaque n'est possible ce tour-ci, elle se rapproche de
#     l'ennemi le plus proche (par le chemin réel, obstacles compris).
#
# Règles de bon sens (voir _choose_plan) :
#  - Une unité dont l'attaque PRINCIPALE est à distance (arc, sorts...) ne
#    s'engage jamais au corps à corps de son plein gré : elle n'entre pas dans
#    une case adjacente à un adversaire, préfère les cases éloignées, et ne
#    frappe au contact qu'en dernier recours (déjà au contact, rien d'autre).
#  - Un sort de vol de vie n'est pas joué quand l'unité a tous ses PV (sauf
#    s'il ne lui reste aucune autre attaque) ; sinon sa valeur compte aussi les
#    PV qu'il lui rendrait.
#
# Elle n'utilise que des attaques simples : l'attaque de son arme et les
# sorts de dégâts à cible unique. Soins, invocations, sorts à sélecteur,
# sorts de terrain... ne sont pas joués (voir _is_simple_attack).
# ============================================================

## Pause entre deux gestes de l'IA, pour que le joueur voie ce qui se passe.
const STEP_DELAY: float = 0.45

## Garde-fou : jamais plus de ce nombre de déplacements/actions par tour.
const MAX_ITERATIONS: int = 6

## Nombre maximum d'actions jouées par tour (2 avec l'Ambidextrie).
const MAX_ACTIONS: int = 3

# Joue le tour complet de `unit`. Coroutine : à appeler avec `await`. Ne
# termine PAS le tour (c'est TurnManager qui le fait ensuite).
static func play_turn(grid, unit, tree: SceneTree) -> void:
	await tree.create_timer(STEP_DELAY).timeout

	# Provocation ciblée (Doigt d'honneur) : ce tour-ci, seul son provocateur
	# est une cible valide ; chaque tour joué en consomme un.
	unit.forced_target_now = null
	if unit.taunt_turns_remaining > 0:
		if is_instance_valid(unit.taunt_source) and unit.taunt_source.current_hp > 0:
			unit.forced_target_now = unit.taunt_source
		unit.taunt_turns_remaining -= 1

	# Incantation qui vient de se terminer : l'IA choisit la cible maintenant.
	if unit.pending_spell != null and grid._casting_spell == unit.pending_spell:
		_resolve_pending(grid, unit)
		return

	var actions_done := 0
	for iteration in range(MAX_ITERATIONS):
		if not _can_continue(grid, unit):
			return

		# Une fois qu'elle a attaqué, l'IA ne se déplace plus "pour rien".
		var plan: Dictionary = _choose_plan(grid, unit, actions_done == 0)
		if plan.is_empty():
			return

		if plan["destination"] != unit.hex_coord:
			if not _move(grid, unit, plan["destination"], int(plan["cost"])):
				return
			await tree.create_timer(STEP_DELAY).timeout
			if not _can_continue(grid, unit):
				return

		if plan["spell"] == null:
			return  # Elle s'est seulement rapprochée.

		if not _act(grid, unit, plan["spell"], plan["target"]):
			return
		actions_done += 1
		await tree.create_timer(STEP_DELAY * 1.5).timeout
		if actions_done >= MAX_ACTIONS:
			return

# Vrai tant que l'unité peut encore jouer : elle est vivante, c'est
# toujours son tour, et le combat n'est pas terminé.
static func _can_continue(grid, unit) -> bool:
	if not is_instance_valid(grid) or not is_instance_valid(unit):
		return false
	return unit.current_hp > 0 and not grid.combat_ended and grid.active_unit == unit

# ---------- Choix du plan ----------

# Meilleure suite de gestes : {"destination", "cost", "spell", "target"}
# ("spell" vaut null pour un simple déplacement), ou {} s'il n'y a rien à
# faire. `allow_pure_move` : autoriser de se déplacer sans attaquer.
static func _choose_plan(grid, unit, allow_pure_move: bool) -> Dictionary:
	var targets: Array = _get_targets(grid, unit)
	if targets.is_empty():
		return {}

	var spells: Array = _usable_attack_spells(unit)

	# Vol de vie inutile à pleine santé : on le retire s'il reste une autre attaque.
	if unit.current_hp >= unit.max_hp:
		var without_drain: Array = spells.filter(func(sp): return not _is_lifesteal(sp))
		if not without_drain.is_empty():
			spells = without_drain

	# Unité à distance : elle ne va pas au corps à corps de son plein gré.
	var ranged_primary: bool = _is_ranged_primary(unit)
	var foes: Array = _get_foes(grid, unit)

	# Cases atteignables ce tour-ci (coût = nombre de PM), position actuelle comprise.
	var reachable: Dictionary = grid.get_reachable_cells(unit.hex_coord, unit.current_pm)
	var cells: Dictionary = {unit.hex_coord: 0}
	for coord in reachable:
		if _is_known_trap_cell(grid, coord, unit):
			continue  # Piège adverse repéré : on ne marche pas dessus.
		cells[coord] = int(reachable[coord])

	var best: Dictionary = {}
	var best_score: float = -INF
	var supports: Array = _usable_support_spells(unit)
	var allies: Array = _get_allies(grid, unit)
	for cell in cells:
		var foe_distance: int = _nearest_foe_distance(grid, cell, foes)
		for support in supports:
			var option: Dictionary = _best_support_option(grid, unit, support, cell, allies, foes)
			if option.is_empty():
				continue
			var support_score: float = float(option["score"]) - 0.4 * float(cells[cell])
			if support_score > best_score:
				best_score = support_score
				best = {"destination": cell, "cost": int(cells[cell]), "spell": support, "target": option["target"]}
		# Une unité à distance n'avance pas au contact d'un adversaire.
		if ranged_primary and cell != unit.hex_coord and foe_distance <= 1:
			continue
		for spell in spells:
			if spell.target_mode != Spell.TargetMode.ZONE:
				continue
			var zone: Dictionary = _best_zone_anchor(grid, unit, spell, cell, targets)
			if zone.is_empty():
				continue
			var zone_score: float = float(zone["score"]) - 0.4 * float(cells[cell])
			if ranged_primary:
				zone_score += _ranged_position_score(spell, foe_distance)
			if zone_score > best_score:
				best_score = zone_score
				best = {"destination": cell, "cost": int(cells[cell]), "spell": spell, "target": zone["anchor"]}
		for target in targets:
			var distance: int = grid.hex_distance(cell, target.hex_coord)
			for spell in spells:
				if spell.target_mode == Spell.TargetMode.ZONE:
					continue
				if distance < spell.min_range or distance > spell.max_range:
					continue
				if not grid.has_line_of_sight(cell, target.hex_coord):
					continue
				var score: float = _score_attack(spell, target, distance, int(cells[cell]))
				score += _lifesteal_bonus(unit, spell)
				if ranged_primary:
					score += _ranged_position_score(spell, foe_distance)
				if score > best_score:
					best_score = score
					best = {"destination": cell, "cost": int(cells[cell]), "spell": spell, "target": target}

	if not best.is_empty():
		return best
	if not allow_pure_move:
		return {}
	return _approach_plan(grid, unit, targets, cells, foes if ranged_primary else [])

# Valeur d'une attaque : un coup qui tue passe avant tout, puis les dégâts ;
# on retranche un peu pour chaque PM dépensé et pour les PV de la cible
# (à dégâts égaux, on finit le plus faible) ; un tireur gagne à rester loin.
static func _score_attack(spell, target, distance: int, move_cost: int) -> float:
	var damage: float = _estimate_damage(spell)
	var score: float = damage - 0.4 * float(move_cost) - 0.05 * float(target.current_hp)
	if damage >= float(target.current_hp):
		score += 1000.0
	if spell.max_range > 1:
		score += 0.3 * float(distance)
	return score

# ---------- Style de combat ----------

# Vrai si l'attaque PRINCIPALE de l'unité est à distance : sa meilleure attaque
# à distance (arme ou sort, EA ignorée) fait au moins 80 % de sa meilleure
# attaque de mêlée. Un archer, un mage à dague : oui. Un guerrier : non.
static func _is_ranged_primary(unit) -> bool:
	var best_melee: float = 0.0
	var best_ranged: float = 0.0
	for spell in unit.spells:
		if not _is_simple_attack(spell):
			continue
		var damage: float = _estimate_damage(spell)
		if spell.max_range > 1:
			best_ranged = maxf(best_ranged, damage)
		else:
			best_melee = maxf(best_melee, damage)
	return best_ranged > 0.0 and best_ranged >= 0.8 * best_melee

# Sort dont l'effet est de voler de la vie (Drain de vie...).
static func _is_lifesteal(spell) -> bool:
	return bool(spell.get("transfers_damage_to_ally"))

# Valeur ajoutée d'un vol de vie : la moitié des PV réellement récupérables.
static func _lifesteal_bonus(unit, spell) -> float:
	if not _is_lifesteal(spell):
		return 0.0
	var missing: int = maxi(0, unit.max_hp - unit.current_hp)
	return 0.5 * minf(_estimate_damage(spell), float(missing))

# Adversaires vivants de l'unité (sans filtre de visibilité : pour garder ses
# distances, peu importe qu'ils soient ciblables).
static func _get_foes(grid, unit) -> Array:
	var foes: Array = []
	for other in grid.get_all_units():
		if other.team != unit.team and other.current_hp > 0:
			foes.append(other)
	return foes

# Distance (en cases) de `cell` à l'adversaire le plus proche (99 s'il n'y en a pas).
static func _nearest_foe_distance(grid, cell: Vector2i, foes: Array) -> int:
	var nearest: int = 99
	for foe in foes:
		nearest = mini(nearest, grid.hex_distance(cell, foe.hex_coord))
	return nearest

# Bonus/malus de position d'une unité à distance : attaquer loin des adversaires
# est mieux ; au contact, c'est très mal vu, et une attaque de mêlée n'est qu'un
# dernier recours.
static func _ranged_position_score(spell, foe_distance: int) -> float:
	var score: float = 0.6 * float(mini(foe_distance, 4))
	if foe_distance <= 1:
		score -= 8.0
	if spell.max_range <= 1:
		score -= 40.0
	return score

# Ennemis de cette unité qu'elle peut viser (vivants, pas invisibles).
static func _get_targets(grid, unit) -> Array:
	var targets: Array = []
	for other in grid.get_all_units():
		if other.team != unit.team and other.current_hp > 0 and not other.is_untargetable and grid.can_interact(unit, other):
			targets.append(other)

	# Doigt d'honneur : la cible n'a d'yeux que pour son provocateur (s'il est
	# toujours visible).
	var forced = unit.forced_target_now
	if forced != null and is_instance_valid(forced) and forced.current_hp > 0 and not forced.is_untargetable:
		return [forced]

	# Provocation (Méca Tanker) : s'il y a des provocateurs, eux seuls sont
	# visés — l'IA les attaque, ou s'en rapproche si elle ne peut pas les
	# atteindre ce tour-ci.
	var taunters: Array = targets.filter(func(t): return t.is_taunting)
	return taunters if not taunters.is_empty() else targets

# Se rapprocher de l'ennemi le plus proche quand aucune attaque n'est
# possible : on choisit, parmi les cases atteignables, celle dont le CHEMIN
# jusqu'à lui est le plus court (obstacles pris en compte, contrairement à
# la distance à vol d'oiseau, qui bloquerait derrière un mur).
static func _approach_plan(grid, unit, targets: Array, cells: Dictionary, avoid_contact_foes: Array = []) -> Dictionary:
	var nearest = targets[0]
	for target in targets:
		if grid.hex_distance(unit.hex_coord, target.hex_coord) < grid.hex_distance(unit.hex_coord, nearest.hex_coord):
			nearest = target

	var field: Dictionary = _distance_field(grid, nearest.hex_coord)
	var best_cell: Vector2i = unit.hex_coord
	var best_distance: int = int(field.get(unit.hex_coord, 9999))
	var best_cost: int = 0
	for cell in cells:
		# Unité à distance : on ne se rapproche jamais jusqu'au contact.
		if not avoid_contact_foes.is_empty() and cell != unit.hex_coord and _nearest_foe_distance(grid, cell, avoid_contact_foes) <= 1:
			continue
		var d: int = int(field.get(cell, 9999))
		var cost: int = int(cells[cell])
		# Strictement plus près que sur place ; à chemin égal, le moins cher en PM.
		if d < best_distance or (d == best_distance and best_cell != unit.hex_coord and cost < best_cost):
			best_cell = cell
			best_distance = d
			best_cost = cost

	if best_cell == unit.hex_coord:
		return {}  # Déjà au plus près : rien de mieux à faire.
	return {"destination": best_cell, "cost": int(cells[best_cell]), "spell": null, "target": nearest}

# Distance de marche (en cases) de chaque case praticable jusqu'à `source`,
# par un parcours en largeur. Les unités ne comptent pas comme obstacles :
# elles bougent, un mur non.
static func _distance_field(grid, source: Vector2i) -> Dictionary:
	var distance: Dictionary = {source: 0}
	var frontier: Array = [source]
	while not frontier.is_empty():
		var next_frontier: Array = []
		for coord in frontier:
			for direction in range(6):
				var neighbor: Vector2i = grid.hex_neighbor(coord, direction)
				if distance.has(neighbor) or not grid._cells.has(neighbor):
					continue
				if not grid._cells[neighbor]["is_walkable"]:
					continue
				distance[neighbor] = int(distance[coord]) + 1
				next_frontier.append(neighbor)
		frontier = next_frontier
	return distance

# ---------- Attaques disponibles ----------

# Attaques que l'IA sait jouer ET que l'unité peut lancer maintenant :
# action disponible ce tour, EA suffisante.
static func _usable_attack_spells(unit) -> Array:
	var usable: Array = []
	for spell in unit.spells:
		if not _is_simple_attack(spell):
			continue
		if spell.charges == 0:
			continue  # Plus de charge pour ce combat.
		if unit.is_weakened and not spell.is_weapon_attack:
			continue  # Affaibli : aucun sort.
		if not unit.can_perform_action(spell):
			continue
		if unit.current_ea < spell.get_effective_ea_cost(unit):
			continue
		usable.append(spell)
	return usable

# Vrai pour l'attaque d'une arme et pour un sort de dégâts à cible unique,
# sans mécanisme particulier. Tout ce qui demande un sélecteur (coût en PV,
# en PA, en Rage ; Substitution), une incantation différée, une invocation,
# un sort de terrain, un coût initial ou en Gloire est laissé de côté : l'IA
# l'ignore plutôt que de risquer de bloquer le combat.
static func _is_simple_attack(spell) -> bool:
	if spell.is_heal or spell.is_summon or spell.cast_delay > 0:
		return false
	if spell.target_mode != Spell.TargetMode.SINGLE_ENEMY and not (spell.target_mode == Spell.TargetMode.ZONE and spell.charges != 0):
		return false
	if spell.is_initial_cost or spell.is_ev_cost_spell or spell.is_pa_cost_spell or spell.is_rage_cost_spell:
		return false
	if spell.is_prestidigitateur_substitution or spell.gloire_cost > 0:
		return false
	if spell.creates_obstacle_line or spell.creates_bridge_line or spell.removes_obstacle_type >= 0:
		return false
	return spell.is_weapon_attack or _estimate_damage(spell) > 0.0

# Dégâts moyens d'une attaque : la valeur fixe du sort, ou la moyenne de ses dés.
static func _estimate_damage(spell) -> float:
	# Les dés du sort priment : « damage » vaut 15 par défaut et fausserait tout.
	var total: float = 0.0
	var dice = spell.get("dice_terms")
	if dice != null:
		for term in dice:
			total += float(term.get("count", 0)) * (float(term.get("sides", 0)) + 1.0) / 2.0 + float(term.get("modifier", 0))
	if total > 0.0:
		return total
	return float(spell.damage)

# ---------- Gestes ----------

# Déplace l'unité en dépensant ses PM, comme le clic du joueur (voir
# HexGrid._unhandled_input) : move_unit ne fait que poser l'unité.
static func _move(grid, unit, destination: Vector2i, cost: int) -> bool:
	if not grid.move_unit(unit, destination):
		return false
	unit.current_pm -= cost
	grid.spawn_floating_text(unit.position, "-%d PM" % cost, Color(0.4, 0.75, 1.0))
	return true

# Lance `spell` sur `target` par le chemin du joueur : ouverture du ciblage
# (qui vérifie EA et action disponible), puis clic sur la case de la cible
# (qui vérifie portée et ligne de vue). Renvoie vrai si une action a bien été
# dépensée — c'est le compteur d'actions de l'unité qui fait foi.
static func _act(grid, unit, spell, target) -> bool:
	var actions_before: int = unit.actions_used_this_turn
	var aim: Vector2i = target if target is Vector2i else target.hex_coord
	grid.enter_targeting_mode(spell)
	if grid._casting_spell == spell and grid._spell_range_cells.has(aim):
		grid._handle_spell_target_click(aim)
	if grid._casting_spell != null:
		grid.cancel_targeting_mode()  # Le sort n'est pas parti : on ne laisse pas un ciblage ouvert.
	var done: bool = unit.actions_used_this_turn > actions_before
	if done and spell.charges > 0:
		spell.charges -= 1
	if done and spell.is_summon:
		var casts: Dictionary = unit.get_meta("ai_casts", {})
		casts[spell.spell_name] = int(casts.get(spell.spell_name, 0)) + 1
		unit.set_meta("ai_casts", casts)
	return done

# Meilleure ancre d'un sort de zone lancé depuis `cell` : {"anchor", "score"}
# ou {} si rien d'intéressant. La zone touche tout le monde : les dégâts sur
# les alliés (et sur le lanceur) sont retranchés, et au moins un adversaire
# doit être touché.
static func _best_zone_anchor(grid, unit, spell, cell: Vector2i, targets: Array) -> Dictionary:
	var damage: float = _estimate_damage(spell)
	var anchors: Array = []
	for t in targets:
		for offset in [Vector2i.ZERO] + grid.DIRECTIONS:
			var a: Vector2i = t.hex_coord + offset
			if grid._cells.has(a) and not anchors.has(a):
				anchors.append(a)
	var best: Dictionary = {}
	var best_score: float = -INF
	for anchor in anchors:
		var distance: int = grid.hex_distance(cell, anchor)
		if distance < spell.min_range or distance > spell.max_range:
			continue
		if not grid.has_line_of_sight(cell, anchor):
			continue
		var zone_cells: Array = grid._get_zone_cells(cell, anchor, spell)
		var score := 0.0
		var foes_hit := 0
		for victim in grid._get_units_in_cells(zone_cells):
			if victim.current_hp <= 0:
				continue
			var hypothetical_self: bool = victim == unit
			if victim.team == unit.team or hypothetical_self:
				score -= 1.5 * minf(damage, float(victim.current_hp))
			else:
				foes_hit += 1
				score += minf(damage, float(victim.current_hp))
				if damage >= float(victim.current_hp):
					score += 1000.0
		if foes_hit == 0:
			continue
		if score > best_score:
			best_score = score
			best = {"anchor": anchor, "score": score}
	return best


# ---------- Soutien : soins, buffs, invocations ----------

# Piège d'une autre équipe que l'unité connaît déjà (détecté) : à éviter.
static func _is_known_trap_cell(grid, cell: Vector2i, unit) -> bool:
	for t in grid._traps:
		if not bool(t.get("armed", false)) or int(t["team"]) == int(unit.team):
			continue
		if not grid._trap_known_to_team(t, unit.team):
			continue
		if t["coord"] == cell:
			return true
		if t["def"].trigger == TrapDef.Trigger.PROXIMITY_LINE and grid._in_trap_line(t, cell):
			return true
	return false

static func _get_allies(grid, unit) -> Array:
	var allies: Array = []
	for other in grid.get_all_units():
		if other.team == unit.team and other.current_hp > 0:
			allies.append(other)
	return allies

# Sorts de soutien que l'IA sait jouer : soin / buff sur soi ou un allié,
# invocation (au plus une par sort et par combat). Même garde-fous que
# _is_simple_attack : rien qui demande un sélecteur ou un mécanisme à part.
static func _usable_support_spells(unit) -> Array:
	var usable: Array = []
	if unit.is_weakened:
		return usable
	for spell in unit.spells:
		if spell.is_weapon_attack or spell.charges == 0:
			continue
		if spell.is_initial_cost or spell.is_ev_cost_spell or spell.is_pa_cost_spell or spell.is_rage_cost_spell:
			continue
		if spell.is_prestidigitateur_substitution or spell.gloire_cost > 0 or spell.is_parallel_plane:
			continue
		if spell.creates_obstacle_line or spell.creates_bridge_line or spell.removes_obstacle_type >= 0:
			continue
		if spell.is_trap_spell or spell.is_disarm_skill or spell.is_detect_skill:
			continue
		if spell.get("is_walkyrie_resurrection") or spell.get("is_pretre_resurrection"):
			continue
		if spell.is_summon:
			if spell.is_meca_summon or spell.is_soldat_porte_etendard:
				continue
			if int(Dictionary(unit.get_meta("ai_casts", {})).get(spell.spell_name, 0)) >= 1:
				continue
		elif spell.target_mode == Spell.TargetMode.SELF or spell.target_mode == Spell.TargetMode.SINGLE_ALLY:
			if not spell.is_heal and spell.effect_to_apply == null:
				continue
		else:
			continue
		if not unit.can_perform_action(spell):
			continue
		if unit.current_ea < spell.get_effective_ea_cost(unit):
			continue
		usable.append(spell)
	return usable

# Vrai si `target` porte déjà l'effet que ce sort poserait.
static func _has_effect(target, spell) -> bool:
	if spell.effect_to_apply == null:
		return false
	for e in target.active_effects:
		if e.effect_name == spell.effect_to_apply.effect_name:
			return true
	return false

# Meilleure utilisation d'un sort de soutien depuis `cell` : {"target", "score"}
# (target = unité alliée, ou case pour une invocation) ou {} si inutile.
static func _best_support_option(grid, unit, spell, cell: Vector2i, allies: Array, foes: Array) -> Dictionary:
	if spell.is_summon:
		var spot: Variant = _summon_spot(grid, spell, cell, foes)
		if spot == null:
			return {}
		return {"target": spot, "score": 18.0}

	var best: Dictionary = {}
	var best_score: float = -INF
	for ally in allies:
		var distance: int = grid.hex_distance(cell, ally.hex_coord)
		if spell.target_mode == Spell.TargetMode.SELF:
			if ally != unit:
				continue
		else:
			if distance < (0 if ally == unit else spell.min_range) or distance > spell.max_range:
				continue
			if ally != unit and not grid.has_line_of_sight(cell, ally.hex_coord):
				continue
		var score := -INF
		if spell.is_heal:
			var missing: int = ally.max_hp - ally.current_hp
			var ratio: float = float(ally.current_hp) / maxf(1.0, float(ally.max_hp))
			if missing > 0 and ratio <= 0.6:
				score = minf(_estimate_damage(spell), float(missing)) * 1.2 + (10.0 if ratio <= 0.35 else 0.0)
		elif not _has_effect(ally, spell):
			score = 16.0 if ally == unit else 14.0
		if score > best_score:
			best_score = score
			best = {"target": ally, "score": score}
	return best

# Case libre à portée pour une invocation : la plus proche des adversaires.
static func _summon_spot(grid, spell, cell: Vector2i, foes: Array) -> Variant:
	var best: Variant = null
	var best_distance: int = 9999
	var in_range: Dictionary = grid.get_cells_in_range(cell, maxi(1, spell.min_range), spell.max_range)
	for coord in in_range:
		if not grid._cells.has(coord) or not grid._cells[coord]["is_walkable"] or grid.is_occupied(coord):
			continue
		var d: int = _nearest_foe_distance(grid, coord, foes)
		if d < best_distance:
			best_distance = d
			best = coord
	return best

# Fin d'incantation : choisit la cible du sort et la valide par un clic, comme
# le joueur. Si rien n'est possible, la canalisation est abandonnée.
static func _resolve_pending(grid, unit) -> void:
	var spell = unit.pending_spell
	var foes: Array = _get_foes(grid, unit)
	var aim: Variant = null
	if spell.is_summon:
		var best_distance := 9999
		for coord in grid._spell_range_cells:
			if grid.is_occupied(coord) or not grid._cells[coord]["is_walkable"]:
				continue
			var d: int = _nearest_foe_distance(grid, coord, foes)
			if d < best_distance:
				best_distance = d
				aim = coord
	elif spell.target_mode == Spell.TargetMode.ZONE:
		var zone: Dictionary = _best_zone_anchor(grid, unit, spell, unit.hex_coord, _get_targets(grid, unit))
		if not zone.is_empty():
			aim = zone["anchor"]
	elif spell.target_mode == Spell.TargetMode.SINGLE_ENEMY:
		var lowest := 99999
		for t in _get_targets(grid, unit):
			if grid._spell_range_cells.has(t.hex_coord) and t.current_hp < lowest:
				lowest = t.current_hp
				aim = t.hex_coord
	elif spell.target_mode == Spell.TargetMode.SINGLE_ALLY:
		var worst := 2.0
		for a in _get_allies(grid, unit):
			var ratio: float = float(a.current_hp) / maxf(1.0, float(a.max_hp))
			if grid._spell_range_cells.has(a.hex_coord) and ratio < worst:
				worst = ratio
				aim = a.hex_coord
	if aim != null:
		grid._handle_spell_target_click(aim)
	if grid._casting_spell != null:
		grid.cancel_targeting_mode()
		unit.clear_channeling()  # Cible introuvable : l'incantation se dissipe.
