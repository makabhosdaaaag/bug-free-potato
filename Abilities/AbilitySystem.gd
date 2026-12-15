class_name AbilitySystem
extends Node

signal cooldown_started(action_name: StringName, duration: float)
signal ability_used(ability_id: StringName, level: int)
signal ability_failed(ability_id: StringName, reason: String)

const BLAST_SCRIPT = preload("res://Abilities/EnergyBlast.gd")
const WAVE_SCRIPT = preload("res://Abilities/EnergyWave.gd")
const DASH_SCRIPT = preload("res://Abilities/LightningDash.gd")
const CLONE_SCRIPT = preload("res://Abilities/ShadowClone.gd")
const ULTIMATE_SCRIPT = preload("res://Abilities/UltimateExplosion.gd")
var abilities: Dictionary = {}
var cooldowns: Dictionary = {}
var levels: Dictionary = {}


func _ready() -> void:
	for script in [BLAST_SCRIPT, WAVE_SCRIPT, DASH_SCRIPT, CLONE_SCRIPT, ULTIMATE_SCRIPT]:
		var ability: AbilityBase = script.new()
		abilities[ability.id] = ability
		levels[ability.id] = 1
		cooldowns[ability.id] = 0.0


func _process(delta: float) -> void:
	for key in cooldowns.keys():
		cooldowns[key] = maxf(0.0, float(cooldowns[key]) - delta)


func activate(ability_id: StringName, player: CharacterBody2D) -> bool:
	var ability: AbilityBase = abilities.get(ability_id)
	if ability == null:
		ability_failed.emit(ability_id, "unavailable")
		return false
	if float(cooldowns.get(ability_id, 0.0)) > 0.0:
		ability_failed.emit(ability_id, "cooldown")
		return false
	if float(player.call("get_energy")) < ability.energy_cost:
		ability_failed.emit(ability_id, "energy")
		return false
	var level := int(levels.get(ability_id, 1))
	ability.power_multiplier = float(player.call("get_ability_power_multiplier"))
	if not ability.cast(player, level):
		return false
	player.call("spend_energy", ability.energy_cost)
	AudioManager.play_sfx("energy")
	cooldowns[ability_id] = ability.cooldown
	cooldown_started.emit(ability.input_action, ability.cooldown)
	ability_used.emit(ability_id, level)
	return true


func upgrade(ability_id: StringName, new_level: int) -> bool:
	if not abilities.has(ability_id):
		return false
	var ability: AbilityBase = abilities[ability_id]
	var level := clampi(new_level, 1, ability.max_level)
	levels[ability_id] = level
	return true


func get_level(ability_id: StringName) -> int:
	return int(levels.get(ability_id, 1))


func get_cooldown_remaining(ability_id: StringName) -> float:
	return float(cooldowns.get(ability_id, 0.0))
