extends "res://Abilities/AbilityBase.gd"


func _init() -> void:
	id = &"lightning_dash"
	input_action = &"dash"
	energy_cost = 12.0
	cooldown = 1.25


func cast(player: CharacterBody2D, level: int) -> bool:
	player.call("start_lightning_dash", level, power_multiplier)
	return true
