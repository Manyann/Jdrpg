extends RefCounted
class_name WorldId

# ============================================================
# world_id.gd — Identifiant de monde : 6 caractères faciles à dicter
# (lettres et chiffres sans I, O, 0, 1 qui se confondent), par ex. « K7QD2M ».
# Créé avec le personnage (voir WorldManager.create_character) ; les
# autres joueurs le saisissent pour rejoindre le même monde (voir
# WorldSession.join_world).
# ============================================================

const LENGTH := 6
const ALPHABET := "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"

static func generate() -> String:
	var result := ""
	for i in range(LENGTH):
		result += ALPHABET[randi() % ALPHABET.length()]
	return result

# Remet un identifiant saisi à la main sous sa forme canonique (majuscules,
# sans espaces ni tirets).
static func normalize(text: String) -> String:
	return text.strip_edges().to_upper().replace(" ", "").replace("-", "")

static func is_valid(text: String) -> bool:
	var id := normalize(text)
	if id.length() != LENGTH:
		return false
	for i in range(id.length()):
		if ALPHABET.find(id[i]) < 0:
			return false
	return true
