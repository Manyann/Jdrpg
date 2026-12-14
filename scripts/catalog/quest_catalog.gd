extends RefCounted
class_name QuestCatalog

# ============================================================
# quest_catalog.gd
# Quêtes proposées sur le tableau de la caserne. Chaque quête :
# - id : clé stable (utilisée dans WorldManager.party_quests).
# - title / description : textes affichés.
# - type : "kill" (éliminer `count` ennemis nommés `target`, voir les noms
#   de classes UnitDatabase dans WorldMap.encounter_table) ou "victory"
#   (remporter `count` combats de rencontre, quels que soient les ennemis).
# - count : objectif à atteindre.
# - reward_gold / reward_xp : récompense versée au retour à la caserne.
# - min_level : niveau minimum du personnage pour l'accepter.
# ============================================================

const ITEMS: Array = [
	{
		"id": "premier_sang",
		"title": "Premier sang",
		"description": "Remporte un combat contre des créatures hostiles.",
		"type": "victory",
		"count": 1,
		"reward_gold": 30,
		"reward_xp": 20,
		"min_level": 1,
	},
	{
		"id": "chasse_aux_orcs",
		"title": "Chasse aux Orcs",
		"description": "Des Orcs rôdent dans la plaine et la forêt. Élimines-en 4.",
		"type": "kill",
		"target": "Orc",
		"count": 4,
		"reward_gold": 60,
		"reward_xp": 40,
		"min_level": 1,
	},
	{
		"id": "veteran_de_la_milice",
		"title": "Vétéran de la milice",
		"description": "Remporte 5 combats pour prouver ta valeur.",
		"type": "victory",
		"count": 5,
		"reward_gold": 120,
		"reward_xp": 80,
		"min_level": 2,
	},
	{
		"id": "nettoyage_de_la_foret",
		"title": "Nettoyage de la forêt",
		"description": "La forêt est infestée. Abats 8 Orcs.",
		"type": "kill",
		"target": "Orc",
		"count": 8,
		"reward_gold": 150,
		"reward_xp": 100,
		"min_level": 2,
	},
]

static func get_all() -> Array:
	return ITEMS

static func get_data(id: String) -> Dictionary:
	for quest in ITEMS:
		if quest["id"] == id:
			return quest
	return {}
