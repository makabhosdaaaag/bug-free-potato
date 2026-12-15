extends "res://Abilities/AbilityBase.gd"

const EFFECT = preload("res://Effects/CombatEffect.gd")


func _init() -> void:
	id = &"energy_wave"
	input_action = &"ability_wave"
	energy_cost = 27.0
	cooldown = 5.0


func cast(player: CharacterBody2D, level: int) -> bool:
	var radius := 235.0 + level * 18.0
	add_effect(player, EFFECT, EFFECT.Type.WAVE, player.global_position + Vector2(0, -40))
	for enemy in player.get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(enemy) and enemy is Node2D and enemy.has_method("take_damage"):
			var target := enemy as Node2D
			if player.global_position.distance_to(target.global_position) <= radius:
				var direction := signf(target.global_position.x - player.global_position.x)
				target.call(
					"take_damage", int(get_power(34.0, level)), direction, 430.0 + level * 35.0
				)
	return true
