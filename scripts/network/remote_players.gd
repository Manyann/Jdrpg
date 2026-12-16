extends Node2D
class_name RemotePlayers

# ============================================================
# remote_players.gd — Affiche, dans une zone d'exploration, les autres
# joueurs de la session (voir WorldSession.players) qui s'y trouvent :
# même avatar que le joueur local, nom au-dessus, déplacement lissé.
# Ajouté en enfant de la zone par zone.gd.
# ============================================================

const SMOOTHING := 12.0
const IDLE_DISTANCE := 2.0
const COMBAT_SUFFIX := "  [combat]"

var zone_name: String = ""
# Fabrique d'avatar : Callable(race: String) -> ExplorerAvatar (voir
# Zone._make_avatar_node) ; l'avatar prend l'apparence de la race du joueur.
var avatar_factory: Callable

# peer_id -> {"avatar": ExplorerAvatar, "label": Label, "moving": bool}
var _nodes: Dictionary = {}

func _process(delta: float) -> void:
	var present: Dictionary = {}
	if WorldSession.is_online():
		for peer in WorldSession.remote_players().keys():
			var info: Dictionary = WorldSession.players[peer]
			if info.get("zone", "") == zone_name:
				present[peer] = info

	for peer in present.keys():
		if not _nodes.has(peer):
			_spawn(peer, present[peer])
		_update(peer, present[peer], delta)

	for peer in _nodes.keys():
		if not present.has(peer):
			_nodes[peer]["avatar"].queue_free()
			_nodes.erase(peer)

func _spawn(peer: int, info: Dictionary) -> void:
	var avatar: ExplorerAvatar = avatar_factory.call(str(info.get("race", "")))
	avatar.position = info.get("pos", Vector2.ZERO)
	add_child(avatar)
	var label := Label.new()
	label.add_theme_font_size_override("font_size", 13)
	label.add_theme_color_override("font_color", Color(0.75, 0.95, 1.0))
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	label.add_theme_constant_override("outline_size", 5)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.custom_minimum_size = Vector2(160, 0)
	var head := RaceSprites.explorer_head_height(str(info.get("race", "")))
	label.position = Vector2(-80, -(head if head > 0.0 else 128.0) - 28.0)
	avatar.add_child(label)
	_nodes[peer] = {"avatar": avatar, "label": label, "moving": false}

func _update(peer: int, info: Dictionary, delta: float) -> void:
	var entry: Dictionary = _nodes[peer]
	var avatar: ExplorerAvatar = entry["avatar"]
	var target: Vector2 = info.get("pos", avatar.position)
	var distance := avatar.position.distance_to(target)
	if distance > IDLE_DISTANCE:
		avatar.face_direction(target)
		avatar.position = avatar.position.lerp(target, clampf(SMOOTHING * delta, 0.0, 1.0))
		if not entry["moving"]:
			avatar.play_animation("walk")
			entry["moving"] = true
	elif entry["moving"]:
		avatar.play_animation("idle")
		entry["moving"] = false
	var suffix := COMBAT_SUFFIX if info.get("state", "") == WorldSession.STATE_COMBAT else ""
	entry["label"].text = "%s%s" % [info.get("name", "?"), suffix]

# Nombre d'avatars distants actuellement affichés (tests).
func displayed_count() -> int:
	return _nodes.size()
