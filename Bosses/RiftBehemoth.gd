class_name RiftBehemoth
extends "res://Bosses/BossBase.gd"

var windup_timer := 0.0
var charge_timer := 0.0
var charge_hit := false
var second_slam_timer := -1.0


func _ready() -> void:
	boss_id = &"rift_behemoth"
	boss_name = "RIFT BEHEMOTH"
	boss_style = 1
	super._ready()


func _boss_step(delta: float) -> void:
	var dx := player.global_position.x - global_position.x
	var distance := absf(dx)
	var direction := signf(dx)
	if direction == 0.0:
		direction = 1.0
	if second_slam_timer >= 0.0:
		second_slam_timer -= delta
		if second_slam_timer <= 0.0:
			second_slam_timer = -1.0
			_ground_slam(0.72)
	if charge_timer > 0.0:
		charge_timer -= delta
		velocity.x = direction * (470.0 + phase * 85.0)
		if (
			not charge_hit
			and distance < 74.0
			and absf(player.global_position.y - global_position.y) < 125.0
		):
			charge_hit = true
			player.call("take_damage", 26 + phase * 8, direction, 380.0)
		if charge_timer <= 0.0:
			charge_timer = 0.0
			_ground_slam(1.0)
		return
	if windup_timer > 0.0:
		windup_timer -= delta
		velocity.x = move_toward(velocity.x, 0.0, 500.0 * delta)
		if windup_timer <= 0.0:
			_ground_slam(1.0)
		return
	if distance > preferred_range:
		velocity.x = direction * speed * phase_speed_multiplier
	else:
		velocity.x = move_toward(velocity.x, 0.0, speed * delta * 6.0)
	if attack_cooldown > 0.0:
		return
	play_boss_attack(phase - 1)
	attack_cooldown = maxf(1.0, 2.25 - phase * 0.3)
	if phase >= 2 and distance > 185.0:
		charge_timer = 0.48 if phase == 2 else 0.62
		charge_hit = false
	else:
		windup_timer = 0.34 if phase == 1 else 0.23


func _ground_slam(multiplier: float) -> void:
	spawn_boss_effect(CombatEffect.Type.WAVE, global_position + Vector2(0, -42))
	var radius := (175.0 + phase * 42.0) * multiplier
	if global_position.distance_to(player.global_position) <= radius:
		var direction := signf(player.global_position.x - global_position.x)
		player.call("take_damage", int((23 + phase * 8) * multiplier), direction, 460.0)
	if phase == 3 and multiplier >= 1.0:
		second_slam_timer = 0.38
