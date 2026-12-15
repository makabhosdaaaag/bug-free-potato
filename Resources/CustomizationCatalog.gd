class_name CustomizationCatalog
extends RefCounted

const SKINS := {
	"ronin":
	{
		"name": "Midnight Ronin",
		"body": Color("070b12"),
		"accent": Color("50e8ff"),
		"price": 0,
		"currency": "coins",
		"style": 0
	},
	"chromatic":
	{
		"name": "Chromatic",
		"body": Color("10162c"),
		"accent": Color("ff62cf"),
		"price": 180,
		"currency": "coins",
		"style": 1
	},
	"solar":
	{
		"name": "Solar Ronin",
		"body": Color("24150b"),
		"accent": Color("ffad4c"),
		"price": 250,
		"currency": "coins",
		"style": 2
	},
	"jade":
	{
		"name": "Jade Phantom",
		"body": Color("09231c"),
		"accent": Color("62ffc0"),
		"price": 320,
		"currency": "coins",
		"style": 3
	}
}
const EFFECTS := {
	"none": {"name": "Standard Aura", "color": Color("55eaff"), "price": 0, "currency": "gems"},
	"ember": {"name": "Ember Trail", "color": Color("ff784c"), "price": 2, "currency": "gems"},
	"prism": {"name": "Prism Burst", "color": Color("e477ff"), "price": 3, "currency": "gems"},
	"verdant": {"name": "Verdant Pulse", "color": Color("5bffc4"), "price": 4, "currency": "gems"}
}
const ANIMATIONS := {
	"classic": {"name": "Classic Flow", "speed": 1.0, "price": 0, "currency": "gems"},
	"pulse": {"name": "Pulse Motion", "speed": 1.2, "price": 2, "currency": "gems"},
	"afterimage": {"name": "Afterimage", "speed": 0.88, "price": 3, "currency": "gems"}
}
const UPGRADE_NAMES := {
	"max_health": "Maximum Health",
	"movement_speed": "Movement Speed",
	"energy_capacity": "Energy Capacity",
	"attack_damage": "Basic Attack Damage",
	"ability_power": "Special Ability Power",
	"energy_regen": "Energy Regeneration"
}
const UPGRADE_BASE_COST := {
	"max_health": 80,
	"movement_speed": 95,
	"energy_capacity": 85,
	"attack_damage": 110,
	"ability_power": 120,
	"energy_regen": 100
}


static func get_skin(item_id: StringName) -> Dictionary:
	return SKINS.get(String(item_id), SKINS["ronin"])


static func get_effect(item_id: StringName) -> Dictionary:
	return EFFECTS.get(String(item_id), EFFECTS["none"])


static func get_animation(item_id: StringName) -> Dictionary:
	return ANIMATIONS.get(String(item_id), ANIMATIONS["classic"])


static func get_effect_color(item_id: StringName) -> Color:
	return get_effect(item_id).get("color", Color("55eaff"))


static func get_upgrade_cost(upgrade_id: StringName, target_level: int) -> int:
	var base: int = UPGRADE_BASE_COST.get(String(upgrade_id), 100)
	return int(round(float(base) * pow(float(target_level), 1.38)))
