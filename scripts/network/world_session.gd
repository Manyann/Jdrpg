extends Node

# ============================================================
# world_session.gd — Autoload : session multijoueur d'un monde.
#
# Modèle : un joueur HÉBERGE son monde (il en est le serveur, identifié
# par WorldManager.world_id), les autres le REJOIGNENT avec l'adresse de
# l'hôte et l'identifiant du monde. L'hôte refuse tout identifiant qui
# n'est pas celui de son monde, un monde complet, ou une version
# différente du protocole.
#
# Ce qui est partagé : la liste des joueurs présents, leur zone, leur
# position (chacun voit les autres dans la même zone), leur état
# (exploration / combat) et un chat. Chaque joueur garde son propre
# personnage, son inventaire et ses combats (un combat reste solo).
#
# Hors ligne (statut "offline"), tout ici ne fait rien : le jeu solo est
# inchangé.
#
# INSTALLATION : Projet > Paramètres du projet > Autoload, ajouter
# ce script sous le nom « WorldSession » (déjà fait dans project.godot).
# ============================================================

signal players_changed
signal joined(world_id: String)
signal join_failed(reason: String)
signal disconnected
signal chat_received(player_name: String, text: String)

const DEFAULT_PORT := 7777
const MAX_PLAYERS := 4
const PROTOCOL_VERSION := 1
const MAX_NAME_LENGTH := 20
const MAX_CHAT_LENGTH := 200
const STATE_EXPLORE := "explore"
const STATE_COMBAT := "combat"

# "offline", "host" ou "client".
var status: String = "offline"

# Identifiant du monde de la session (celui de l'hôte).
var world_id: String = ""

# Joueurs présents : {peer_id: {"name", "race", "level", "zone", "pos": Vector2, "state"}}.
# L'hôte a toujours l'identifiant 1.
var players: Dictionary = {}

var _peer: ENetMultiplayerPeer = null

func _ready() -> void:
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	multiplayer.connection_failed.connect(_on_connection_failed)
	multiplayer.server_disconnected.connect(_on_server_disconnected)

func is_online() -> bool:
	return status != "offline"

func is_host() -> bool:
	return status == "host"

func local_id() -> int:
	return multiplayer.get_unique_id() if is_online() else 0

# Les autres joueurs (sans soi-même).
func remote_players() -> Dictionary:
	var result: Dictionary = {}
	for id in players.keys():
		if id != local_id():
			result[id] = players[id]
	return result

# ---------- Profil local ----------

func _local_profile() -> Dictionary:
	return {
		"name": WorldManager.party_character_name,
		"race": WorldManager.party_race_name,
		"level": WorldManager.party_level,
	}

func _clean_name(raw) -> String:
	var text := str(raw).strip_edges().substr(0, MAX_NAME_LENGTH)
	return text if text != "" else "Aventurier"

# Une race inconnue (client modifié, version différente) devient "" : l'avatar
# garde alors l'apparence par défaut.
func _clean_race(raw) -> String:
	var race_name := str(raw)
	return race_name if RaceDatabase.list_all_race_names().has(race_name) else ""

func _make_entry(profile: Dictionary, zone: String = "", pos: Vector2 = Vector2.ZERO) -> Dictionary:
	return {
		"name": _clean_name(profile.get("name", "")),
		"race": _clean_race(profile.get("race", "")),
		"level": int(profile.get("level", 1)),
		"zone": zone,
		"pos": pos,
		"state": STATE_EXPLORE,
	}

# ---------- Héberger / rejoindre / quitter ----------

# Ouvre le monde actuel aux autres joueurs. Renvoie OK ou l'erreur réseau.
func host_world(port: int = DEFAULT_PORT) -> Error:
	if is_online():
		return ERR_ALREADY_IN_USE
	if WorldManager.world_id == "":
		WorldManager.world_id = WorldId.generate()
	var peer := ENetMultiplayerPeer.new()
	var err := peer.create_server(port, MAX_PLAYERS - 1)
	if err != OK:
		return err
	_peer = peer
	multiplayer.multiplayer_peer = peer
	status = "host"
	world_id = WorldManager.world_id
	players.clear()
	players[1] = _make_entry(_local_profile(), WorldManager.current_zone_name, WorldManager.player_spawn_position)
	players_changed.emit()
	return OK

# Se connecte à l'hôte ; `joined` ou `join_failed` dira ce qu'il en est.
func join_world(address: String, port: int, wanted_world_id: String) -> Error:
	if is_online():
		return ERR_ALREADY_IN_USE
	if not WorldId.is_valid(wanted_world_id):
		return ERR_INVALID_PARAMETER
	if address.strip_edges() == "":
		return ERR_INVALID_PARAMETER
	var peer := ENetMultiplayerPeer.new()
	var err := peer.create_client(address.strip_edges(), port)
	if err != OK:
		return err
	_peer = peer
	multiplayer.multiplayer_peer = peer
	status = "client"
	world_id = WorldId.normalize(wanted_world_id)
	players.clear()
	return OK

func leave() -> void:
	if _peer != null:
		_peer.close()
	_peer = null
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	var was_online := status != "offline"
	status = "offline"
	world_id = ""
	players.clear()
	if was_online:
		disconnected.emit()
		players_changed.emit()

# ---------- Connexion (côté client) ----------

func _on_connected_to_server() -> void:
	_request_join.rpc_id(1, PROTOCOL_VERSION, world_id, _local_profile())

func _on_connection_failed() -> void:
	leave()
	join_failed.emit("Impossible de joindre l'hôte (adresse, port ou pare-feu).")

func _on_server_disconnected() -> void:
	leave()

# ---------- Messages ----------

@rpc("any_peer", "reliable")
func _request_join(version: int, wanted_world_id: String, profile: Dictionary) -> void:
	if not multiplayer.is_server():
		return
	var sender := multiplayer.get_remote_sender_id()
	var refusal := ""
	if version != PROTOCOL_VERSION:
		refusal = "Version du jeu différente de celle de l'hôte."
	elif WorldId.normalize(wanted_world_id) != world_id:
		refusal = "Cet identifiant ne correspond pas au monde de l'hôte."
	elif players.size() >= MAX_PLAYERS:
		refusal = "Le monde est complet (%d joueurs)." % MAX_PLAYERS
	if refusal != "":
		_join_refused.rpc_id(sender, refusal)
		# Laisse au message le temps de partir avant de couper.
		get_tree().create_timer(0.3).timeout.connect(func():
			if _peer != null:
				_peer.disconnect_peer(sender)
		)
		return
	var entry := _make_entry(profile)
	players[sender] = entry
	_join_accepted.rpc_id(sender, world_id, players)
	for other in players.keys():
		if other != 1 and other != sender:
			_player_added.rpc_id(other, sender, entry)
	players_changed.emit()

@rpc("authority", "reliable")
func _join_accepted(accepted_world_id: String, snapshot: Dictionary) -> void:
	world_id = accepted_world_id
	players = snapshot
	players_changed.emit()
	joined.emit(world_id)

@rpc("authority", "reliable")
func _join_refused(reason: String) -> void:
	leave()
	join_failed.emit(reason)

@rpc("authority", "reliable")
func _player_added(peer: int, entry: Dictionary) -> void:
	players[peer] = entry
	players_changed.emit()

@rpc("authority", "reliable")
func _player_removed(peer: int) -> void:
	players.erase(peer)
	players_changed.emit()

func _on_peer_disconnected(peer: int) -> void:
	if not multiplayer.is_server() or not players.has(peer):
		return
	players.erase(peer)
	for other in players.keys():
		if other != 1:
			_player_removed.rpc_id(other, peer)
	players_changed.emit()

# ---------- Position et état ----------

# À appeler par la zone (voir zone.gd) : ma zone, ma position, mon état.
func send_local_state(zone: String, pos: Vector2, state: String = STATE_EXPLORE) -> void:
	if not is_online() or not players.has(local_id()):
		return
	var mine: Dictionary = players[local_id()]
	mine["zone"] = zone
	mine["pos"] = pos
	mine["state"] = state
	if is_host():
		_relay_state(1, zone, pos, state)
	else:
		_report_state.rpc_id(1, zone, pos, state)

@rpc("any_peer", "unreliable_ordered")
func _report_state(zone: String, pos: Vector2, state: String) -> void:
	if not multiplayer.is_server():
		return
	var sender := multiplayer.get_remote_sender_id()
	if not players.has(sender):
		return
	if not WorldMap.ZONES.has(zone) or not is_finite(pos.x) or not is_finite(pos.y):
		return
	if state != STATE_EXPLORE and state != STATE_COMBAT:
		return
	var entry: Dictionary = players[sender]
	entry["zone"] = zone
	entry["pos"] = pos
	entry["state"] = state
	_relay_state(sender, zone, pos, state)

# Hôte : renvoie l'état d'un joueur à tous les autres clients.
func _relay_state(source: int, zone: String, pos: Vector2, state: String) -> void:
	for other in players.keys():
		if other != 1 and other != source:
			_state_update.rpc_id(other, source, zone, pos, state)

@rpc("authority", "unreliable_ordered")
func _state_update(peer: int, zone: String, pos: Vector2, state: String) -> void:
	if not players.has(peer):
		return
	var entry: Dictionary = players[peer]
	entry["zone"] = zone
	entry["pos"] = pos
	entry["state"] = state

# ---------- Chat ----------

func send_chat(text: String) -> void:
	var clean := text.strip_edges().substr(0, MAX_CHAT_LENGTH)
	if clean == "" or not is_online():
		return
	if is_host():
		_broadcast_chat(1, clean)
	else:
		_chat_to_host.rpc_id(1, clean)

@rpc("any_peer", "reliable")
func _chat_to_host(text: String) -> void:
	if not multiplayer.is_server():
		return
	var sender := multiplayer.get_remote_sender_id()
	if players.has(sender):
		_broadcast_chat(sender, text.strip_edges().substr(0, MAX_CHAT_LENGTH))

func _broadcast_chat(source: int, text: String) -> void:
	var author: String = players[source]["name"] if players.has(source) else "?"
	for other in players.keys():
		if other != 1:
			_chat_message.rpc_id(other, author, text)
	chat_received.emit(author, text)

@rpc("authority", "reliable")
func _chat_message(author: String, text: String) -> void:
	chat_received.emit(author, text)
