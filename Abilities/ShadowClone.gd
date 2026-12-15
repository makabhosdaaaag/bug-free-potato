extends "res://Abilities/AbilityBase.gd"

const EFFECT = preload("res://Effects/CombatEffect.gd")


func _init() -> void:
	id = &"shadow_clone"
	input_action = &"ability_clone"
	energy_cost = 32.0
	cooldown = 8.0


func cast(player: CharacterBody2D, level: int) -> bool:
	var facing := int(player.get("facing"))
	var effect := add_effect(
		player, EFFECT, EFFECT.Type.CLONE, player.global_position + Vector2(-facing * 34, 0)
	)
	effect.source_player = player
	effect.damage = int(get_power(35.0, level))
	effect.knockback = 360.0 + level * 30.0
	effect.direction = int(player.get("facing"))
	var rig := effect.get_node_or_null("CloneRig") as StickmanVisual
	if rig != null:
		rig.facing = effect.direction
	return true
