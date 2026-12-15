extends "res://Abilities/AbilityBase.gd"

const EFFECT = preload("res://Effects/CombatEffect.gd")


func _init() -> void:
	id = &"ultimate_explosion"
	input_action = &"ability_ultimate"
	energy_cost = 65.0
	cooldown = 18.0


func cast(player: CharacterBody2D, level: int) -> bool:
	var effect := add_effect(
		player, EFFECT, EFFECT.Type.ULTIMATE, player.global_position + Vector2(0, -38)
	)
	effect.radius = 390.0 + level * 24.0
	for enemy in player.get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(enemy) and enemy is Node2D and enemy.has_method("take_damage"):
			var target := enemy as Node2D
			if player.global_position.distance_to(target.global_position) <= effect.radius:
				var direction := signf(target.global_position.x - player.global_position.x)
				target.call(
					"take_damage", int(get_power(84.0, level)), direction, 730.0 + level * 45.0
				)
	return true
