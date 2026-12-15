class_name NeonWarden
extends "res://Bosses/BossBase.gd"


func _ready() -> void:
	boss_id = &"neon_warden"
	boss_name = "NEON WARDEN"
	boss_style = 0
	super._ready()


func _boss_step(delta: float) -> void:
	var dx := player.global_position.x - global_position.x
	var distance := absf(dx)
	var direction := signf(dx)
	if distance > 300.0:
		velocity.x = direction * speed * phase_speed_multiplier
	elif distance < 225.0:
		velocity.x = -direction * speed * 0.72 * phase_speed_multiplier
	else:
		velocity.x = move_toward(velocity.x, 0.0, speed * delta * 5.0)
	if attack_cooldown > 0.0:
		return
	play_boss_attack(phase - 1)
	if phase == 3 and distance < 210.0:
		spawn_boss_effect(CombatEffect.Type.WAVE, global_position + Vector2(0, -45))
		player.call("take_damage", 21, direction, 260.0)
	else:
		var count := 1 if phase == 1 else (3 if phase == 2 else 5)
		_fire_fan(count, 12 + phase * 5, 0.16 + phase * 0.035)
	attack_cooldown = maxf(0.78, 1.9 - phase * 0.34)


func _fire_fan(count: int, damage: int, spread: float) -> void:
	var launch := global_position + Vector2(0, -66.0)
	var aim := (player.global_position + Vector2(0, -42.0) - launch).normalized()
	var half := float(count - 1) * 0.5
	for i in range(count):
		var offset := (float(i) - half) * spread
		fire_energy_shot(aim.rotated(offset), damage, 445.0 + phase * 35.0)
