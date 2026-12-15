class_name ArenaBoss
extends "res://Enemies/Grunt.gd"

signal boss_health_changed(current: int, maximum: int, phase: int)
signal phase_changed(new_phase: int)
signal boss_defeated(boss_id: StringName)

@export var boss_id: StringName = &""
@export var boss_name := "SHADOW CHAMPION"
@export_range(0, 2) var boss_style := 0
var phase := 1
var phase_speed_multiplier := 1.0


func _ready() -> void:
	is_boss = true
	enemy_type = 4
	super._ready()
	add_to_group("bosses")
	var rig := get_node("VisualRig") as StickmanVisual
	rig.is_boss = true
	rig.boss_style = boss_style
	rig.scale_factor = 1.72
	boss_health_changed.emit(health, max_health, phase)


func _physics_process(delta: float) -> void:
	if defeating:
		return
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	hit_stun = maxf(0.0, hit_stun - delta)
	detection_timer -= delta
	if detection_timer <= 0.0:
		detection_timer = RESCAN_INTERVAL
		if is_instance_valid(player):
			detected = global_position.distance_to(player.global_position) <= DETECTION_RANGE
	if not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player")
		detected = is_instance_valid(player)
	if detected and hit_stun <= 0.0 and is_instance_valid(player):
		_boss_step(delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, 120.0 * delta)
	velocity.y = minf(velocity.y + GRAVITY * delta, 1300.0)
	move_and_slide()
	position.x = clampf(position.x, 44.0, 1236.0)
	var face := (
		int(signf(player.global_position.x - global_position.x)) if is_instance_valid(player) else 1
	)
	(get_node("VisualRig") as StickmanVisual).set_motion(velocity.x, face)


func _boss_step(_delta: float) -> void:
	if is_instance_valid(player):
		velocity.x = signf(player.global_position.x - global_position.x) * speed


func take_damage(
	amount: int, knockback_direction: float = 0.0, knockback_force: float = 0.0
) -> void:
	if defeating:
		return
	super.take_damage(amount, knockback_direction, knockback_force)
	if defeating:
		boss_health_changed.emit(0, max_health, phase)
		return
	var ratio := float(health) / float(max_health)
	var next_phase := 3 if ratio <= 0.30 else (2 if ratio <= 0.65 else 1)
	if next_phase != phase:
		phase = next_phase
		phase_speed_multiplier = 1.0 + 0.18 * float(phase - 1)
		phase_changed.emit(phase)
		(get_node("VisualRig") as StickmanVisual).play_attack_combo(phase - 1, false)
	boss_health_changed.emit(health, max_health, phase)


func fire_energy_shot(aim: Vector2, damage: int, shot_speed := 460.0) -> void:
	if not is_instance_valid(player):
		return
	var bolt: EnemyEnergyBolt = preload("res://Enemies/EnemyEnergyBolt.gd").new()
	bolt.damage = damage
	bolt.speed = shot_speed
	bolt.source = self
	bolt.target = player
	bolt.difficulty_level = difficulty_level
	bolt.direction = aim.normalized()
	var launch := global_position + Vector2(0, -66.0)
	bolt.global_position = launch
	get_parent().add_child(bolt)


func fire_targeted_shot(damage: int, shot_speed := 460.0) -> void:
	var launch := global_position + Vector2(0, -66.0)
	fire_energy_shot(player.global_position + Vector2(0, -42.0) - launch, damage, shot_speed)


func play_boss_attack(style: int = 0) -> void:
	(get_node("VisualRig") as StickmanVisual).play_attack_combo(style, false)


func spawn_boss_effect(effect_type: int, at_position: Vector2, effect_radius := 0.0) -> void:
	var effect: CombatEffect = preload("res://Effects/CombatEffect.gd").new()
	effect.effect_type = effect_type
	effect.radius = effect_radius
	get_parent().add_child(effect)
	effect.global_position = at_position


func _defeat() -> void:
	if defeating:
		return
	defeating = true
	remove_from_group("enemies")
	collision_layer = 0
	collision_mask = 0
	collision_shape.set_deferred("disabled", true)
	if is_instance_valid(player):
		player.call("add_energy", 25.0)
	SaveSystem.award_boss_reward(String(boss_id))
	defeated.emit(1200 + difficulty_level * 100)
	boss_defeated.emit(boss_id)
	var rig := get_node("VisualRig") as StickmanVisual
	rig.play("damage", true)
	spawn_boss_effect(CombatEffect.Type.ULTIMATE, global_position + Vector2(0, -48), 230.0)
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(rig, "modulate", Color(0.75, 0.3, 1.0, 0.0), 0.9)
	tween.tween_property(rig, "scale", Vector2(0.35, 0.35), 0.9)
	get_tree().create_timer(0.95).timeout.connect(_finish_boss_defeat)


func _finish_boss_defeat() -> void:
	remove_from_group("bosses")
	queue_free()
