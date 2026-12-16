extends PanelContainer
class_name LevelUpPanel

# ============================================================
# level_up_panel.gd — Fenêtre « Personnage » du monde ouvert (touche F4) :
# les gains de la dernière montée de niveau, puis les choix à faire — point de
# caractéristique (niveaux 2-5-8), attaque ou parade (3-6-9), nouveau métier
# (4-7-10, reste proposé tant qu'il n'est pas choisi) — et les points de
# destin. Toute la logique est dans WorldManager (voir LevelUp).
# ============================================================

signal closed
signal changed

var _box: VBoxContainer
var _notes: Array = []

func _ready() -> void:
	add_theme_stylebox_override("panel", UITheme.panel_style())
	custom_minimum_size = Vector2(560, 0)
	_box = VBoxContainer.new()
	_box.add_theme_constant_override("separation", 8)
	add_child(_box)
	visibility_changed.connect(func():
		if visible:
			_notes.append_array(WorldManager.take_level_up_notes())
			refresh()
	)
	refresh()

func refresh() -> void:
	if _box == null:
		return
	for child in _box.get_children():
		_box.remove_child(child)
		child.queue_free()

	var header := HBoxContainer.new()
	_box.add_child(header)
	header.add_child(UITheme.section_title("%s — niveau %d" % [WorldManager.party_character_name, WorldManager.party_level], 20))
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(spacer)
	var close := Button.new()
	close.text = "Fermer"
	close.pressed.connect(func():
		_notes = []
		visible = false
		closed.emit()
	)
	header.add_child(close)

	if not _notes.is_empty():
		var notes := Label.new()
		notes.text = "\n".join(_notes)
		notes.modulate = UITheme.TITLE
		notes.autowrap_mode = TextServer.AUTOWRAP_WORD
		_box.add_child(notes)

	_add_stats()
	_add_combat()
	_add_metier()

	var destin := Label.new()
	destin.text = "Points de destin : %d" % WorldManager.party_destin_points
	_box.add_child(destin)

func _section(text: String, pending: int = 0) -> void:
	var label := UITheme.section_title(text if pending <= 0 else "%s  (%d à répartir)" % [text, pending], 16)
	_box.add_child(label)

func _add_stats() -> void:
	_section("Caractéristiques", WorldManager.party_stat_points_free)
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 12)
	_box.add_child(grid)
	for stat in TowerManager.STAT_KEYS:
		var name_label := Label.new()
		name_label.text = TowerManager.STAT_LABELS.get(stat, stat)
		name_label.custom_minimum_size = Vector2(120, 0)
		grid.add_child(name_label)
		var value_label := Label.new()
		value_label.text = str(int(WorldManager.party_stats.get(stat, 0)))
		value_label.custom_minimum_size = Vector2(30, 0)
		grid.add_child(value_label)
		var button := Button.new()
		button.text = "+1"
		var reason: String = WorldManager.stat_increase_block_reason(stat)
		button.disabled = reason != ""
		button.tooltip_text = reason
		button.pressed.connect(func():
			WorldManager.increase_stat(stat)
			changed.emit()
			refresh()
		)
		grid.add_child(button)
		var why := Label.new()
		why.text = reason if WorldManager.party_stat_points_free > 0 else ""
		why.modulate = Color(0.7, 0.7, 0.7)
		grid.add_child(why)

func _add_combat() -> void:
	_section("Attaque et parade", WorldManager.party_combat_points_free)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	_box.add_child(row)
	_combat_button(row, "Attaque", TowerManager.ADVENTURER_BASE_ATTACK, WorldManager.party_attack_bonus, "attack")
	_combat_button(row, "Parade", TowerManager.ADVENTURER_BASE_PARADE, WorldManager.party_parade_bonus, "parade")

func _combat_button(row: HBoxContainer, label_text: String, base: int, bonus: int, kind: String) -> void:
	var label := Label.new()
	label.text = "%s : %d (+%d)" % [label_text, base + bonus, bonus]
	row.add_child(label)
	var button := Button.new()
	button.text = "+1"
	button.disabled = WorldManager.party_combat_points_free <= 0
	button.pressed.connect(func():
		WorldManager.spend_combat_point(kind)
		changed.emit()
		refresh()
	)
	row.add_child(button)

func _add_metier() -> void:
	var chain_names: Array = []
	for code in WorldManager.party_metier_chain:
		var m = MetierDatabase.build(str(code))
		chain_names.append(m.metier_name if m != null else str(code))
	var tier: int = WorldManager.pending_metier_tier()
	_section("Métier" if tier == 0 else "Métier — nouveau palier (niveau %d)" % tier)
	var current := Label.new()
	current.text = " → ".join(chain_names) if not chain_names.is_empty() else "Aucun"
	_box.add_child(current)
	if tier == 0:
		return
	var choices: Array = WorldManager.metier_choices()
	if choices.is_empty():
		var none := Label.new()
		none.text = "Aucune évolution possible pour ta race."
		_box.add_child(none)
		return
	for choice in choices:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		_box.add_child(row)
		var button := Button.new()
		button.text = str(choice["name"])
		button.custom_minimum_size = Vector2(190, 0)
		button.disabled = not choice["available"]
		var code: String = choice["code"]
		button.pressed.connect(func():
			var error: String = WorldManager.choose_metier(code)
			if error == "":
				_notes.append("Nouveau métier : %s" % MetierDatabase.build(code).metier_name)
			changed.emit()
			refresh()
		)
		row.add_child(button)
		if not choice["available"]:
			var missing := Label.new()
			missing.text = "Il manque : %s" % choice["missing"]
			missing.modulate = Color(0.85, 0.5, 0.4)
			row.add_child(missing)
