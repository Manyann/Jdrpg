extends PanelContainer
class_name SavePanel

# ============================================================
# save_panel.gd — Fenêtre de sauvegarde / chargement du monde ouvert :
# la sauvegarde automatique (chargement seulement) et les emplacements
# manuels. Mode "full" : sauvegarder et charger (dans la zone, touche F3) ;
# mode "load" : charger seulement (écran de création, au lancement).
# La logique est dans WorldManager (save_to_slot / load_from_slot).
# ============================================================

signal closed

var mode: String = "full"

# Renvoie la position actuelle de l'avatar (Callable() -> Vector2), pour
# enregistrer l'endroit exact ; sans lui, le point d'arrivée de la zone.
var position_provider: Callable = Callable()

var _rows_box: VBoxContainer
var _status_label: Label
var _pending_overwrite_slot: int = -1

func _ready() -> void:
	add_theme_stylebox_override("panel", UITheme.panel_style())
	custom_minimum_size = Vector2(520, 0)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	add_child(box)

	var header := HBoxContainer.new()
	box.add_child(header)
	header.add_child(UITheme.section_title("Charger une partie" if mode == "load" else "Sauvegarde", 20))
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(spacer)
	var close := Button.new()
	close.text = "Fermer"
	close.pressed.connect(func():
		visible = false
		closed.emit()
	)
	header.add_child(close)

	_rows_box = VBoxContainer.new()
	_rows_box.add_theme_constant_override("separation", 6)
	box.add_child(_rows_box)

	_status_label = Label.new()
	_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	box.add_child(_status_label)

	visibility_changed.connect(func():
		if visible:
			_pending_overwrite_slot = -1
			refresh()
	)
	refresh()

func refresh() -> void:
	for child in _rows_box.get_children():
		child.queue_free()
	var slots: Array = range(0, WorldSave.SLOT_COUNT + 1)
	for slot in slots:
		_rows_box.add_child(_build_row(slot))

func _build_row(slot: int) -> Control:
	var info: Dictionary = WorldSave.summary(slot)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)

	var label := Label.new()
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.autowrap_mode = TextServer.AUTOWRAP_WORD
	if info.is_empty():
		label.text = "%s\n(vide)" % WorldSave.slot_label(slot)
	else:
		label.text = "%s\n%s, %s niv. %d, %s, %d Or  (%s)" % [
			WorldSave.slot_label(slot), info.get("name", "?"), info.get("race", ""),
			int(info.get("level", 1)), info.get("zone", ""), int(info.get("gold", 0)),
			info.get("saved_at", ""),
		]
	row.add_child(label)

	if mode == "full" and slot != WorldSave.AUTO_SLOT:
		var save := Button.new()
		save.text = "Écraser ?" if _pending_overwrite_slot == slot else "Sauvegarder"
		save.custom_minimum_size = Vector2(110, 0)
		save.disabled = not WorldManager.character_created
		save.pressed.connect(func(): _on_save(slot, not info.is_empty()))
		row.add_child(save)

	var load_button := Button.new()
	load_button.text = "Charger"
	load_button.custom_minimum_size = Vector2(90, 0)
	load_button.disabled = info.is_empty()
	load_button.pressed.connect(func(): _on_load(slot))
	row.add_child(load_button)
	return row

func _on_save(slot: int, occupied: bool) -> void:
	if occupied and _pending_overwrite_slot != slot:
		_pending_overwrite_slot = slot  # Demande une confirmation avant d'écraser.
		refresh()
		return
	_pending_overwrite_slot = -1
	var at := Vector2(-1, -1)
	if position_provider.is_valid():
		at = position_provider.call()
	var error := WorldManager.save_to_slot(slot, at)
	_status_label.text = "Partie sauvegardée (%s)." % WorldSave.slot_label(slot) if error == "" else error
	refresh()

func _on_load(slot: int) -> void:
	var error := WorldManager.load_from_slot(slot)
	if error != "":
		_status_label.text = error
		return
	WorldManager.reload_after_load()
