extends Control
class_name CharacterCreationScreen

# ============================================================
# character_creation.gd — Écran de création du personnage du monde
# ouvert (un seul personnage, niveau 1). Interface construite par code
# à _ready(), sur le modèle de l'écran de la Tour (tower_team_select.gd) :
# races à gauche, nom et caractéristiques au centre, métier et aperçu
# des PV/EA à droite. Toute la règle est dans CharacterCreator.
#
# « Commencer l'aventure » enregistre le personnage dans WorldManager
# (voir WorldManager.create_character) puis charge la zone de départ.
# ============================================================

const RACE_IMAGE_DIR := "res://assets/races/"
const GOLD := UITheme.GOLD
const NO_METIER_LABEL := "Aucun métier"

var _creator := CharacterCreator.new()

var _name_edit: LineEdit
var _race_buttons: Dictionary = {}
var _race_image: TextureRect
var _race_title: Label
var _points_label: Label
var _stat_rows: Dictionary = {}   # stat -> {"value": Label, "minus": Button, "plus": Button}
var _metier_box: VBoxContainer
var _pretre_box: HBoxContainer
var _pretre_option: OptionButton
var _preview_label: Label
var _warning_label: Label
var _validate_button: Button
var _load_button: Button
var _load_panel: SavePanel

func _ready() -> void:
	_creator.begin()
	_build_ui()
	_fit_to_viewport()
	get_viewport().size_changed.connect(_fit_to_viewport)
	_refresh()

func _fit_to_viewport() -> void:
	set_anchors_preset(Control.PRESET_TOP_LEFT)
	position = Vector2.ZERO
	size = get_viewport_rect().size

# ---------- Construction ----------

func _build_ui() -> void:
	theme = UITheme.build_theme()

	var background := ColorRect.new()
	background.color = Color(0.07, 0.06, 0.09)
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 24)
	add_child(margin)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 12)
	margin.add_child(root)

	var title_row := HBoxContainer.new()
	root.add_child(title_row)
	var title_spacer_left := Control.new()
	title_spacer_left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_row.add_child(title_spacer_left)
	title_row.add_child(UITheme.section_title("Création du personnage", 28))
	var title_spacer_right := Control.new()
	title_spacer_right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_row.add_child(title_spacer_right)
	_load_button = Button.new()
	_load_button.text = "Charger une partie"
	_load_button.disabled = not WorldSave.any_save_exists()
	_load_button.pressed.connect(func(): _load_panel.visible = true)
	title_row.add_child(_load_button)

	var columns := HBoxContainer.new()
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columns.add_theme_constant_override("separation", 14)
	root.add_child(columns)

	columns.add_child(_build_race_column())
	columns.add_child(_build_center_column())
	columns.add_child(_build_right_column())
	_build_load_panel()

	_warning_label = Label.new()
	_warning_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_warning_label.add_theme_color_override("font_color", Color(1.0, 0.75, 0.4))
	root.add_child(_warning_label)

	_validate_button = Button.new()
	_validate_button.text = "Commencer l'aventure"
	_validate_button.custom_minimum_size = Vector2(0, 48)
	_validate_button.add_theme_font_size_override("font_size", 20)
	UITheme.style_primary_button(_validate_button)
	_validate_button.pressed.connect(_on_validate)
	root.add_child(_validate_button)

func _build_load_panel() -> void:
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	_load_panel = SavePanel.new()
	_load_panel.mode = "load"
	_load_panel.visible = false
	center.add_child(_load_panel)

func _panel(min_width: int) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UITheme.panel_style())
	panel.custom_minimum_size = Vector2(min_width, 0)
	return panel

func _build_race_column() -> Control:
	var panel := _panel(240)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	panel.add_child(box)
	box.add_child(UITheme.section_title("Race"))
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	var group := ButtonGroup.new()
	for race_name in _creator.races():
		var button := Button.new()
		button.text = race_name
		button.toggle_mode = true
		button.button_group = group
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.pressed.connect(func():
			_creator.set_race(race_name)
			_refresh()
		)
		list.add_child(button)
		_race_buttons[race_name] = button
	return panel

func _build_center_column() -> Control:
	var panel := _panel(380)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)

	_race_title = UITheme.section_title("", 22)
	box.add_child(_race_title)

	_race_image = TextureRect.new()
	_race_image.custom_minimum_size = Vector2(0, 180)
	_race_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_race_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	box.add_child(_race_image)

	var name_row := HBoxContainer.new()
	name_row.add_theme_constant_override("separation", 8)
	box.add_child(name_row)
	var name_label := Label.new()
	name_label.text = "Nom"
	name_label.custom_minimum_size = Vector2(70, 0)
	name_row.add_child(name_label)
	_name_edit = LineEdit.new()
	_name_edit.text = _creator.character_name
	_name_edit.max_length = CharacterCreator.MAX_NAME_LENGTH
	_name_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_name_edit.text_changed.connect(func(text: String):
		_creator.character_name = text
		_refresh_validation()
	)
	name_row.add_child(_name_edit)

	var stats_header := HBoxContainer.new()
	box.add_child(stats_header)
	stats_header.add_child(UITheme.section_title("Caractéristiques", 18))
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stats_header.add_child(spacer)
	_points_label = Label.new()
	_points_label.add_theme_color_override("font_color", GOLD)
	stats_header.add_child(_points_label)

	for stat in _creator.stat_keys():
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		box.add_child(row)
		var label := Label.new()
		label.text = _creator.stat_label(stat)
		label.custom_minimum_size = Vector2(120, 0)
		row.add_child(label)
		var minus := Button.new()
		minus.text = "−"
		minus.custom_minimum_size = Vector2(36, 32)
		minus.pressed.connect(func():
			_creator.decrease(stat)
			_refresh()
		)
		row.add_child(minus)
		var value := Label.new()
		value.custom_minimum_size = Vector2(36, 0)
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		row.add_child(value)
		var plus := Button.new()
		plus.text = "+"
		plus.custom_minimum_size = Vector2(36, 32)
		plus.pressed.connect(func():
			_creator.increase(stat)
			_refresh()
		)
		row.add_child(plus)
		_stat_rows[stat] = {"value": value, "minus": minus, "plus": plus}

	var reset := Button.new()
	reset.text = "Réinitialiser les caractéristiques"
	reset.pressed.connect(func():
		_creator.reset_stats()
		_refresh()
	)
	box.add_child(reset)
	return panel

func _build_right_column() -> Control:
	var panel := _panel(340)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)

	box.add_child(UITheme.section_title("Métier"))
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 260)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	_metier_box = VBoxContainer.new()
	_metier_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_metier_box)

	_pretre_box = HBoxContainer.new()
	var order_label := Label.new()
	order_label.text = "Ordre"
	_pretre_box.add_child(order_label)
	_pretre_option = OptionButton.new()
	_pretre_option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for order in CharacterCreator.PRETRE_ORDERS:
		_pretre_option.add_item(order)
	_pretre_option.item_selected.connect(func(i: int):
		_creator.set_pretre_order(CharacterCreator.PRETRE_ORDERS[i])
	)
	_pretre_box.add_child(_pretre_option)
	box.add_child(_pretre_box)

	box.add_child(UITheme.section_title("Départ", 18))
	_preview_label = Label.new()
	_preview_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	_preview_label.add_theme_font_size_override("font_size", 14)
	box.add_child(_preview_label)
	return panel

# ---------- Rafraîchissement ----------

func _refresh() -> void:
	var race_name: String = _creator.race()
	for key in _race_buttons.keys():
		_race_buttons[key].set_pressed_no_signal(key == race_name)
	_race_title.text = race_name
	_race_image.texture = _race_texture(race_name)

	_points_label.text = "Points à répartir : %d" % _creator.points_unspent()
	_points_label.tooltip_text = _creator.pool_breakdown()

	for stat in _creator.stat_keys():
		var row: Dictionary = _stat_rows[stat]
		row["value"].text = str(_creator.stat_value(stat))
		var inc_reason: String = _creator.increase_block_reason(stat)
		var dec_reason: String = _creator.decrease_block_reason(stat)
		row["plus"].disabled = inc_reason != ""
		row["plus"].tooltip_text = inc_reason
		row["minus"].disabled = dec_reason != ""
		row["minus"].tooltip_text = dec_reason

	_rebuild_metiers()

	_pretre_box.visible = _creator.has_pretre()
	_pretre_option.select(maxi(0, CharacterCreator.PRETRE_ORDERS.find(_creator.pretre_order())))

	var preview: Dictionary = _creator.preview()
	_preview_label.text = "%d PV, %d EA\n%s" % [preview["hp"], preview["ea"], preview["detail"]]
	_refresh_validation()

func _rebuild_metiers() -> void:
	for child in _metier_box.get_children():
		child.queue_free()
	var group := ButtonGroup.new()
	_add_metier_button(group, "", NO_METIER_LABEL, true, "")
	for choice in _creator.metier_choices():
		_add_metier_button(group, choice["code"], choice["name"], choice["available"], choice["missing"])

func _add_metier_button(group: ButtonGroup, code: String, label: String, available: bool, missing: String) -> void:
	var button := Button.new()
	button.text = label
	button.toggle_mode = true
	button.button_group = group
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.disabled = not available
	button.tooltip_text = "" if available else "Il te manque : %s" % missing
	button.set_pressed_no_signal(_creator.metier() == code)
	button.pressed.connect(func():
		_creator.set_metier(code)
		_refresh()
	)
	_metier_box.add_child(button)

func _refresh_validation() -> void:
	var reason: String = _creator.invalid_reason()
	_validate_button.disabled = reason != ""
	_warning_label.text = reason if reason != "" else _creator.warning()

func _race_texture(race_name: String) -> Texture2D:
	var slug := race_name.to_lower().replace(" ", "_")
	for pair in [["é", "e"], ["è", "e"], ["ê", "e"], ["à", "a"], ["â", "a"], ["î", "i"], ["ô", "o"], ["ù", "u"], ["û", "u"], ["ç", "c"], ["œ", "oe"], ["'", "_"]]:
		slug = slug.replace(pair[0], pair[1])
	var path := "%s%s.png" % [RACE_IMAGE_DIR, slug]
	if ResourceLoader.exists(path):
		var resource = load(path)
		if resource is Texture2D:
			return resource
	return null

# ---------- Validation ----------

func _on_validate() -> void:
	if _creator.invalid_reason() != "":
		return
	WorldManager.create_character(_creator.build_data())
	get_tree().change_scene_to_file(WorldManager.zone_scene_path)
