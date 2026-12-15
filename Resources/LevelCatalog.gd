class_name LevelCatalog
extends RefCounted

const LEVELS := [
	{"name": "Neon Outskirts", "theme": 0, "enemy_count": [3, 4, 5], "boss": ""},
	{"name": "Frostline Relay", "theme": 1, "enemy_count": [4, 5, 6], "boss": ""},
	{"name": "Void Shrine", "theme": 2, "enemy_count": [4, 5, 5], "boss": "neon_warden"},
	{"name": "Solar Foundry", "theme": 3, "enemy_count": [5, 6, 7], "boss": ""},
	{"name": "Sky Ruins", "theme": 4, "enemy_count": [5, 7, 8], "boss": ""},
	{"name": "Rift Crucible", "theme": 2, "enemy_count": [6, 7, 6], "boss": "rift_behemoth"},
	{"name": "Afterglow District", "theme": 0, "enemy_count": [7, 8, 9], "boss": ""},
	{"name": "Black Sun Foundry", "theme": 3, "enemy_count": [7, 9, 10], "boss": ""},
	{"name": "Eclipse Citadel", "theme": 4, "enemy_count": [8, 9, 7], "boss": "eclipse_sovereign"},
	{
		"name": "The Last Circuit",
		"theme": 1,
		"enemy_count": [9, 10, 12],
		"boss": "eclipse_sovereign"
	}
]


static func get_level(level_number: int) -> Dictionary:
	if level_number < 1 or level_number > LEVELS.size():
		return {}
	return LEVELS[level_number - 1].duplicate(true)


static func level_count() -> int:
	return LEVELS.size()


static func boss_for_level(level_number: int) -> StringName:
	var config := get_level(level_number)
	return StringName(config.get("boss", ""))
