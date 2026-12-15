extends "res://Abilities/AbilityBase.gd"

const PROJECTILE = preload("res://Effects/EnergyProjectile.gd")


func _init() -> void:
	id = &"energy_blast"
	input_action = &"ability_blast"
	energy_cost = 16.0
	cooldown = 1.1


func cast(player: CharacterBody2D, level: int) -> bool:
	var projectile: EnergyProjectile = PROJECTILE.new()
	projectile.damage = int(get_power(24.0, level))
	projectile.knockback = 240.0 + level * 22.0
	projectile.effect_color = CustomizationCatalog.get_effect_color(
		SaveSystem.get_equipped("effect")
	)
	projectile.direction = int(player.get("facing"))
	player.get_parent().add_child(projectile)
	projectile.global_position = (
		player.global_position + Vector2(projectile.direction * 38.0, -49.0)
	)
	return true
