extends Node

signal achievement_unlocked(achievement_id: StringName, coins_awarded: int, gems_awarded: int)
signal wallet_changed(coins: int, gems: int)

const SAVE_PATH := "user://neon_ronin.save"
const VERSION := 3
const MAX_LEVEL := 10
const MAX_UPGRADE_LEVEL := 5
var best_score := 0
var sound_enabled := true
var music_volume := 0.55
var sfx_volume := 0.75
var unlocked_level := 1
var selected_level := 1
var coins := 0
var gems := 0
var completed_levels: Dictionary = {}
var upgrade_levels: Dictionary = {
	"max_health": 0,
	"movement_speed": 0,
	"energy_capacity": 0,
	"attack_damage": 0,
	"ability_power": 0,
	"energy_regen": 0
}
var owned_items: Dictionary = {"skins": ["ronin"], "effects": ["none"], "animations": ["classic"]}
var equipped_items: Dictionary = {"skin": "ronin", "effect": "none", "animation": "classic"}
var achievements: Dictionary = {}
var defeated_bosses: Dictionary = {}
var total_kills := 0
var save_timer: Timer


func _ready() -> void:
	load_data()
	save_timer = Timer.new()
	save_timer.one_shot = true
	save_timer.wait_time = 0.75
	save_timer.process_mode = Node.PROCESS_MODE_ALWAYS
	save_timer.timeout.connect(save_data)
	add_child(save_timer)


func load_data() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return
	var data: Variant = file.get_var(false)
	if (
		not data is Dictionary
		or int(data.get("version", 0)) < 1
		or int(data.get("version", 0)) > VERSION
	):
		return
	best_score = maxi(0, int(data.get("best_score", 0)))
	sound_enabled = bool(data.get("sound_enabled", true))
	music_volume = clampf(float(data.get("music_volume", 0.55)), 0.0, 1.0)
	sfx_volume = clampf(float(data.get("sfx_volume", 0.75)), 0.0, 1.0)
	unlocked_level = clampi(int(data.get("unlocked_level", 1)), 1, MAX_LEVEL)
	coins = maxi(0, int(data.get("coins", 0)))
	gems = maxi(0, int(data.get("gems", 0)))
	total_kills = maxi(0, int(data.get("total_kills", 0)))
	completed_levels = _dictionary_or_default(data.get("completed_levels", {}), {})
	achievements = _dictionary_or_default(data.get("achievements", {}), {})
	defeated_bosses = _dictionary_or_default(data.get("defeated_bosses", {}), {})
	var saved_upgrades := _dictionary_or_default(data.get("upgrade_levels", {}), {})
	for key in upgrade_levels:
		upgrade_levels[key] = clampi(int(saved_upgrades.get(key, 0)), 0, MAX_UPGRADE_LEVEL)
	var saved_owned := _dictionary_or_default(data.get("owned_items", {}), {})
	for key in owned_items:
		var values: Variant = saved_owned.get(key, owned_items[key])
		if values is Array:
			owned_items[key] = values
	var saved_equipped := _dictionary_or_default(data.get("equipped_items", {}), {})
	for key in equipped_items:
		var value := str(saved_equipped.get(key, equipped_items[key]))
		if is_item_owned(key + "s" if key != "effect" else "effects", value):
			equipped_items[key] = value
	_ensure_defaults()


func _dictionary_or_default(value: Variant, fallback: Dictionary) -> Dictionary:
	return value if value is Dictionary else fallback.duplicate(true)


func _queue_save() -> void:
	if is_instance_valid(save_timer):
		save_timer.start()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_data()


func save_data() -> void:
	if is_instance_valid(save_timer):
		save_timer.stop()
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_warning("Could not save game data: %s" % FileAccess.get_open_error())
		return
	file.store_var(
		{
			"version": VERSION,
			"best_score": best_score,
			"sound_enabled": sound_enabled,
			"music_volume": music_volume,
			"sfx_volume": sfx_volume,
			"unlocked_level": unlocked_level,
			"coins": coins,
			"gems": gems,
			"completed_levels": completed_levels,
			"upgrade_levels": upgrade_levels,
			"owned_items": owned_items,
			"equipped_items": equipped_items,
			"achievements": achievements,
			"defeated_bosses": defeated_bosses,
			"total_kills": total_kills
		},
		false
	)


func _notify_wallet() -> void:
	wallet_changed.emit(coins, gems)


func _ensure_defaults() -> void:
	for category in owned_items:
		if not owned_items[category] is Array:
			owned_items[category] = []
		var default_item := String(
			(
				equipped_items["skin"]
				if category == "skins"
				else (
					equipped_items["effect"]
					if category == "effects"
					else equipped_items["animation"]
				)
			)
		)
		if not owned_items[category].has(default_item):
			owned_items[category].append(default_item)


func is_level_unlocked(level: int) -> bool:
	return level >= 1 and level <= unlocked_level and level <= MAX_LEVEL


func select_level(level: int) -> bool:
	if not is_level_unlocked(level):
		return false
	selected_level = level
	return true


func complete_level(level: int, coin_reward: int, gem_reward: int) -> bool:
	if level < 1 or level > MAX_LEVEL or level > unlocked_level:
		return false
	var key := str(level)
	if not completed_levels.has(key):
		coins += maxi(0, coin_reward)
		gems += maxi(0, gem_reward)
		completed_levels[key] = true
		_grant_achievement("first_clear", 60, 1)
		if level == 1:
			_grant_achievement("first_level", 45, 1)
	unlocked_level = mini(MAX_LEVEL, maxi(unlocked_level, level + 1))
	if completed_levels.size() >= MAX_LEVEL:
		_grant_achievement("circuit_master", 300, 8)
	save_data()
	_notify_wallet()
	return true


func award_enemy_reward(enemy_type: int) -> void:
	total_kills += 1
	var coin_rewards := [7, 10, 16, 12, 22]
	coins += coin_rewards[clampi(enemy_type, 0, coin_rewards.size() - 1)]
	if total_kills == 1:
		_grant_achievement("first_blood", 25, 1)
	elif total_kills == 25:
		_grant_achievement("shadow_hunter", 100, 2)
	elif total_kills == 100:
		_grant_achievement("arena_legend", 250, 5)
	if total_kills % 15 == 0:
		gems += 1
	_queue_save()
	_notify_wallet()


func award_boss_reward(boss_id: String) -> void:
	if defeated_bosses.has(boss_id):
		return
	defeated_bosses[boss_id] = true
	coins += 110
	gems += 3
	_grant_achievement("first_boss", 75, 2)
	save_data()
	_notify_wallet()


func record_combo(combo_count: int) -> void:
	if combo_count >= 3 and _grant_achievement("combo_artist", 45, 1):
		_queue_save()
		_notify_wallet()


func _grant_achievement(achievement_id: String, coin_reward: int, gem_reward: int) -> bool:
	if achievements.has(achievement_id):
		return false
	achievements[achievement_id] = true
	coins += coin_reward
	gems += gem_reward
	achievement_unlocked.emit(StringName(achievement_id), coin_reward, gem_reward)
	return true


func get_upgrade_level(upgrade_id: StringName) -> int:
	return int(upgrade_levels.get(String(upgrade_id), 0))


func get_upgrade_cost(upgrade_id: StringName) -> int:
	return CustomizationCatalog.get_upgrade_cost(upgrade_id, get_upgrade_level(upgrade_id) + 1)


func purchase_upgrade(upgrade_id: StringName) -> bool:
	var key := String(upgrade_id)
	if not CustomizationCatalog.UPGRADE_BASE_COST.has(key):
		return false
	var current := get_upgrade_level(upgrade_id)
	if current >= MAX_UPGRADE_LEVEL:
		return false
	var cost := get_upgrade_cost(upgrade_id)
	if coins < cost:
		return false
	coins -= cost
	upgrade_levels[key] = current + 1
	save_data()
	_notify_wallet()
	return true


func is_item_owned(category: String, item_id: String) -> bool:
	var items: Array = owned_items.get(category, [])
	return items.has(item_id)


func get_equipped(category: String) -> StringName:
	return StringName(equipped_items.get(category, ""))


func get_item_cost(category: String, item_id: String) -> Dictionary:
	var catalog: Dictionary
	match category:
		"skins":
			catalog = CustomizationCatalog.SKINS
		"effects":
			catalog = CustomizationCatalog.EFFECTS
		"animations":
			catalog = CustomizationCatalog.ANIMATIONS
		_:
			return {"affordable": false, "currency": "", "amount": 0}
	if not catalog.has(item_id):
		return {"affordable": false, "currency": "", "amount": 0}
	var item: Dictionary = catalog[item_id]
	var currency: String = item["currency"]
	var amount := int(item["price"])
	var affordable := coins >= amount if currency == "coins" else gems >= amount
	return {"affordable": affordable, "currency": currency, "amount": amount}


func purchase_or_equip_item(category: String, item_id: String) -> bool:
	var catalog: Dictionary
	var equipped_key: String
	match category:
		"skins":
			catalog = CustomizationCatalog.SKINS
			equipped_key = "skin"
		"effects":
			catalog = CustomizationCatalog.EFFECTS
			equipped_key = "effect"
		"animations":
			catalog = CustomizationCatalog.ANIMATIONS
			equipped_key = "animation"
		_:
			return false
	if not catalog.has(item_id):
		return false
	var item: Dictionary = catalog[item_id]
	if not is_item_owned(category, item_id):
		var currency: String = item["currency"]
		var price := int(item["price"])
		if currency == "coins":
			if coins < price:
				return false
			coins -= price
		else:
			if gems < price:
				return false
			gems -= price
		owned_items[category].append(item_id)
	equipped_items[equipped_key] = item_id
	save_data()
	_notify_wallet()
	return true


func submit_score(score: int) -> void:
	if score > best_score:
		best_score = score
		save_data()
