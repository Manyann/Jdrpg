extends PanelContainer
class_name MultiplayerPanel

# ============================================================
# multiplayer_panel.gd — Fenêtre « Multijoueur » de la zone (touche F2) :
# identifiant de ton monde, héberger / rejoindre, joueurs présents, chat.
# Interface construite par code ; toute la logique réseau est dans
# WorldSession.
# ============================================================

var _world_label: Label
var _status_label: Label
var _address_hint: Label
var _host_port: LineEdit
var _host_button: Button
var _join_address: LineEdit
var _join_port: LineEdit
var _join_world: LineEdit
var _join_button: Button
var _leave_button: Button
var _players_label: Label
var _chat_log: RichTextLabel
var _chat_input: LineEdit

func _ready() -> void:
	_build()
	WorldSession.players_changed.connect(_refresh)
	WorldSession.joined.connect(func(_id): _set_status("Connecté au monde %s." % WorldSession.world_id))
	WorldSession.join_failed.connect(func(reason): _set_status("Échec : %s" % reason))
	WorldSession.disconnected.connect(func(): _set_status("Déconnecté."))
	WorldSession.chat_received.connect(_on_chat)
	_refresh()

func _build() -> void:
	add_theme_stylebox_override("panel", UITheme.panel_style())
	custom_minimum_size = Vector2(440, 0)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	add_child(box)

	var header := HBoxContainer.new()
	box.add_child(header)
	header.add_child(UITheme.section_title("Multijoueur", 20))
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(spacer)
	var close := Button.new()
	close.text = "Fermer [F2]"
	close.pressed.connect(func(): visible = false)
	header.add_child(close)

	var world_row := HBoxContainer.new()
	world_row.add_theme_constant_override("separation", 8)
	box.add_child(world_row)
	_world_label = Label.new()
	_world_label.add_theme_color_override("font_color", UITheme.GOLD)
	world_row.add_child(_world_label)
	var copy := Button.new()
	copy.text = "Copier l'identifiant"
	copy.pressed.connect(func(): DisplayServer.clipboard_set(WorldManager.world_id))
	world_row.add_child(copy)

	_status_label = Label.new()
	_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	box.add_child(_status_label)

	box.add_child(HSeparator.new())
	box.add_child(UITheme.section_title("Héberger mon monde", 16))
	var host_row := HBoxContainer.new()
	host_row.add_theme_constant_override("separation", 6)
	box.add_child(host_row)
	var port_label := Label.new()
	port_label.text = "Port"
	host_row.add_child(port_label)
	_host_port = LineEdit.new()
	_host_port.text = str(WorldSession.DEFAULT_PORT)
	_host_port.custom_minimum_size = Vector2(80, 0)
	host_row.add_child(_host_port)
	_host_button = Button.new()
	_host_button.text = "Héberger"
	_host_button.pressed.connect(_on_host)
	host_row.add_child(_host_button)
	_address_hint = Label.new()
	_address_hint.add_theme_font_size_override("font_size", 12)
	_address_hint.autowrap_mode = TextServer.AUTOWRAP_WORD
	box.add_child(_address_hint)

	box.add_child(HSeparator.new())
	box.add_child(UITheme.section_title("Rejoindre un monde", 16))
	var join_row := HBoxContainer.new()
	join_row.add_theme_constant_override("separation", 6)
	box.add_child(join_row)
	_join_address = LineEdit.new()
	_join_address.placeholder_text = "Adresse de l'hôte"
	_join_address.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	join_row.add_child(_join_address)
	_join_port = LineEdit.new()
	_join_port.text = str(WorldSession.DEFAULT_PORT)
	_join_port.custom_minimum_size = Vector2(70, 0)
	join_row.add_child(_join_port)
	var join_row2 := HBoxContainer.new()
	join_row2.add_theme_constant_override("separation", 6)
	box.add_child(join_row2)
	_join_world = LineEdit.new()
	_join_world.placeholder_text = "Identifiant du monde (ex. K7QD2M)"
	_join_world.max_length = 12
	_join_world.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	join_row2.add_child(_join_world)
	_join_button = Button.new()
	_join_button.text = "Rejoindre"
	_join_button.pressed.connect(_on_join)
	join_row2.add_child(_join_button)

	_leave_button = Button.new()
	_leave_button.text = "Quitter la session"
	_leave_button.pressed.connect(func(): WorldSession.leave())
	box.add_child(_leave_button)

	box.add_child(HSeparator.new())
	box.add_child(UITheme.section_title("Joueurs", 16))
	_players_label = Label.new()
	_players_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	box.add_child(_players_label)

	_chat_log = RichTextLabel.new()
	_chat_log.custom_minimum_size = Vector2(0, 90)
	_chat_log.scroll_following = true
	_chat_log.fit_content = false
	box.add_child(_chat_log)
	_chat_input = LineEdit.new()
	_chat_input.placeholder_text = "Message (Entrée pour envoyer)"
	_chat_input.max_length = WorldSession.MAX_CHAT_LENGTH
	_chat_input.text_submitted.connect(func(text: String):
		WorldSession.send_chat(text)
		_chat_input.clear()
	)
	box.add_child(_chat_input)

func _refresh() -> void:
	var online := WorldSession.is_online()
	_world_label.text = "Ton monde : %s" % (WorldManager.world_id if WorldManager.world_id != "" else "—")
	_host_button.disabled = online
	_join_button.disabled = online
	_leave_button.visible = online
	_chat_input.editable = online
	if online:
		var lines: Array = []
		for peer in WorldSession.players.keys():
			var info: Dictionary = WorldSession.players[peer]
			var tag := " (hôte)" if peer == 1 else ""
			var me := " — toi" if peer == WorldSession.local_id() else ""
			lines.append("%s%s, %s niv. %d, %s%s" % [info.get("name", "?"), tag, info.get("race", ""), info.get("level", 1), info.get("zone", ""), me])
		_players_label.text = "\n".join(lines)
		if WorldSession.is_host():
			_set_status("Tu héberges le monde %s (%d/%d joueurs)." % [WorldSession.world_id, WorldSession.players.size(), WorldSession.MAX_PLAYERS])
	else:
		_players_label.text = "Hors ligne : tu joues seul."
	_address_hint.text = _address_text()

# Adresses locales à communiquer aux amis (réseau local ; pour Internet, il
# faut ouvrir le port sur la box).
func _address_text() -> String:
	var addresses: Array = []
	for address in IP.get_local_addresses():
		if address.count(".") == 3 and not address.begins_with("127.") and not address.begins_with("169.254."):
			addresses.append(address)
	if addresses.is_empty():
		return "Les autres joueurs ont besoin de ton adresse IP et du port."
	return "À donner aux amis avec l'identifiant : %s (réseau local ; via Internet, ouvre le port sur ta box)." % ", ".join(addresses)

func _set_status(text: String) -> void:
	_status_label.text = text

func _on_host() -> void:
	var port := int(_host_port.text)
	var err := WorldSession.host_world(port)
	if err != OK:
		_set_status("Impossible d'héberger sur le port %d (%s)." % [port, error_string(err)])

func _on_join() -> void:
	var port := int(_join_port.text)
	if not WorldId.is_valid(_join_world.text):
		_set_status("Identifiant invalide : %d caractères (lettres et chiffres)." % WorldId.LENGTH)
		return
	var err := WorldSession.join_world(_join_address.text, port, _join_world.text)
	if err != OK:
		_set_status("Connexion impossible (%s)." % error_string(err))
		return
	_set_status("Connexion en cours...")

func _on_chat(player_name: String, text: String) -> void:
	_chat_log.append_text("[b]%s[/b] : %s\n" % [player_name.replace("[", "(").replace("]", ")"), text.replace("[", "(").replace("]", ")")])
