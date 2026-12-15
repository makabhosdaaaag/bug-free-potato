class_name AbilityBase
extends RefCounted

var id: StringName = &""
var input_action: StringName = &""
var energy_cost := 0.0
var cooldown := 0.0
var max_level := 5
var power_multiplier := 1.0


func cast(_player: CharacterBody2D, _level: int) -> bool:
	return false


func get_power(base: float, level: int) -> float:
	return base * (1.0 + 0.22 * float(maxi(0, level - 1))) * power_multiplier


func add_effect(
	player: Node2D, effect_script: Script, effect_type: int, at_position: Vector2
) -> Variant:
	var effect: Variant = effect_script.new()
	effect.effect_type = effect_type
	if player.is_in_group("player"):
		effect.effect_color = CustomizationCatalog.get_effect_color(
			SaveSystem.get_equipped("effect")
		)
	player.get_parent().add_child(effect)
	effect.global_position = at_position
	return effect
