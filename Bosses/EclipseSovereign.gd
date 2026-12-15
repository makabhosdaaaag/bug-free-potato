class_name EclipseSovereign
extends "res://Bosses/BossBase.gd"

var teleport_timer := 2.7
var teleport_attack_pending := false
var volley_step := 0


func _ready() -> void:
	boss_id = &"eclipse_sovereign"
	boss_name = "ECLIPSE SOVEREIGN"
	boss_style = 2
	super._ready()


func _boss_step(delta: float) -> void:
	var dx := player.global_position.x - global_position.x
	var distance := absf(dx)
	var direction := signf(dx)
	if direction == 0.0:
		direction = 1.0
	teleport_timer -= delta
	if distance > 330.0:
		velocity.x = direction * speed * phase_speed_multiplier
	elif distance < 210.0:
		velocity.x = -direction * speed * 0.7 * phase_speed_multiplier
	else:
		velocity.x = move_toward(velocity.x, 0.0, speed * delta * 5.0)
	if teleport_timer <= 0.0:
		_teleport_strike(direction)
		teleport_timer = maxf(1.15, 2.8 - phase * 0.58)
	if teleport_attack_pending:
		teleport_attack_pending = false
		_fire_orb_volley()
		return
	if attack_cooldown <= 0.0:
		_fire_orb_volley()


func _teleport_strike(direction: float) -> void:
	var old_position := global_position
	spawn_boss_effect(CombatEffect.Type.CLONE, old_position)
	var opposite := -direction
	var arrival_x := clampf(
		player.global_position.x - opposite * (270.0 + phase * 24.0), 65.0, 1215.0
	)
	global_position.x = arrival_x
	var rig := get_node("VisualRig") as StickmanVisual
	rig.facing = int(-opposite)
	spawn_boss_effect(CombatEffect.Type.WAVE, global_position + Vector2(0, -50))
	if absf(player.global_position.x - global_position.x) < 105.0:
		player.call("take_damage", 18 + phase * 7, opposite, 320.0)
	play_boss_attack(phase - 1)
	teleport_attack_pending = true


func _fire_orb_volley() -> void:
	if not is_instance_valid(player):
		return
	var count := 1 if phase == 1 else (3 if phase == 2 else 7)
	var launch := global_position + Vector2(0, -66.0)
	var aim := (player.global_position + Vector2(0, -42.0) - launch).normalized()
	var spread := 0.13 if phase == 2 else 0.105
	for i in range(count):
		var offset := (float(i) - float(count - 1) * 0.5) * spread
		fire_energy_shot(aim.rotated(offset), 13 + phase * 5, 490.0 + phase * 45.0)
	attack_cooldown = maxf(0.52, 1.45 - phase * 0.28)
	volley_step += 1
