class_name RoninPlayer
extends CharacterBody2D

signal health_changed(current: int, maximum: int)
signal defeated
signal cooldown_started(action_name: StringName, duration: float)
signal energy_changed(current: float, maximum: float)
signal hit_landed(damage: int, combo: int)
signal ability_failed(ability_id: StringName, reason: String)

const BASE_WALK_SPEED := 270.0
const BASE_RUN_SPEED := 430.0
const GROUND_ACCEL := 2300.0
const AIR_ACCEL := 1350.0
const GROUND_FRICTION := 2600.0
const GRAVITY := 1850.0
const JUMP_SPEED := 690.0
const MAX_JUMPS := 2
const COYOTE_TIME := 0.11
const JUMP_BUFFER := 0.13
const DASH_SPEED := 850.0
const DASH_TIME := 0.15
const BASE_MAX_ENERGY := 100.0
const BASE_ENERGY_REGEN := 1.5
const BASE_MAX_HEALTH := 100
const ATTACK_RANGE := 160.0
const COMBO_RESET_TIME := 0.8
const DASH_TRAIL_INTERVAL := 0.035

var max_health := BASE_MAX_HEALTH
var health := BASE_MAX_HEALTH
var max_energy := BASE_MAX_ENERGY
var walk_speed := BASE_WALK_SPEED
var run_speed := BASE_RUN_SPEED
var energy_regen_rate := BASE_ENERGY_REGEN
var attack_damage_multiplier := 1.0
var ability_power_multiplier := 1.0
var facing := 1
var attack_timer := 0.0
var dash_timer := 0.0
var dash_trail_timer := 0.0
var combo_timer := 0.0
var combo_step := 0
var energy := BASE_MAX_ENERGY
var ability_system: AbilitySystem
var dash_hit_ids: Dictionary = {}
var dash_ability_level := 1
var dash_power_multiplier := 1.0
var coyote_timer := 0.0
var jump_buffer_timer := 0.0
var jumps_used := 0
var invulnerability := 0.0
var knockback_timer := 0.0
var previous_on_floor := false


func _ready() -> void:
	add_to_group("player")
	collision_layer = 1
	collision_mask = 2 | 4
	floor_snap_length = 8.0
	floor_max_angle = deg_to_rad(50.0)
	floor_stop_on_slope = true
	floor_constant_speed = true
	var shape := CollisionShape2D.new()
	var capsule := CapsuleShape2D.new()
	capsule.radius = 20
	capsule.height = 72
	shape.shape = capsule
	shape.position.y = -38
	add_child(shape)
	var health_level := SaveSystem.get_upgrade_level(&"max_health")
	var speed_level := SaveSystem.get_upgrade_level(&"movement_speed")
	var energy_level := SaveSystem.get_upgrade_level(&"energy_capacity")
	max_health = BASE_MAX_HEALTH + health_level * 18
	walk_speed = BASE_WALK_SPEED * (1.0 + speed_level * 0.035)
	run_speed = BASE_RUN_SPEED * (1.0 + speed_level * 0.035)
	max_energy = BASE_MAX_ENERGY + energy_level * 15.0
	attack_damage_multiplier = 1.0 + SaveSystem.get_upgrade_level(&"attack_damage") * 0.12
	ability_power_multiplier = 1.0 + SaveSystem.get_upgrade_level(&"ability_power") * 0.10
	energy_regen_rate = BASE_ENERGY_REGEN + SaveSystem.get_upgrade_level(&"energy_regen") * 0.45
	health = max_health
	energy = max_energy
	var rig := preload("res://Animations/StickmanVisual.gd").new()
	rig.name = "VisualRig"
	rig.apply_customization(
		SaveSystem.get_equipped("skin"),
		SaveSystem.get_equipped("effect"),
		SaveSystem.get_equipped("animation")
	)
	add_child(rig)
	ability_system = preload("res://Abilities/AbilitySystem.gd").new()
	ability_system.name = "AbilitySystem"
	add_child(ability_system)
	ability_system.cooldown_started.connect(_relay_cooldown_started)
	ability_system.ability_failed.connect(_relay_ability_failed)
	previous_on_floor = is_on_floor()
	health_changed.emit(health, max_health)
	energy_changed.emit(energy, max_energy)


func _physics_process(delta: float) -> void:
	attack_timer = maxf(0.0, attack_timer - delta)
	combo_timer = maxf(0.0, combo_timer - delta)
	invulnerability = maxf(0.0, invulnerability - delta)
	knockback_timer = maxf(0.0, knockback_timer - delta)
	add_energy(energy_regen_rate * delta)
	jump_buffer_timer = maxf(0.0, jump_buffer_timer - delta)
	if is_on_floor():
		coyote_timer = COYOTE_TIME
		jumps_used = 0
	else:
		coyote_timer = maxf(0.0, coyote_timer - delta)

	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer = JUMP_BUFFER
	if (
		jump_buffer_timer > 0.0
		and jumps_used < MAX_JUMPS
		and (coyote_timer > 0.0 or jumps_used > 0)
	):
		_perform_jump()

	var direction := Input.get_axis("move_left", "move_right")
	if direction != 0.0:
		facing = 1 if direction > 0.0 else -1
	if Input.is_action_just_pressed("dash"):
		_try_dash(direction)
	if Input.is_action_just_pressed("special") or Input.is_action_just_pressed("ability_wave"):
		_activate_ability(&"energy_wave")
	if Input.is_action_just_pressed("ability_blast"):
		_activate_ability(&"energy_blast")
	if Input.is_action_just_pressed("ability_clone"):
		_activate_ability(&"shadow_clone")
	if Input.is_action_just_pressed("ability_ultimate"):
		_activate_ability(&"ultimate_explosion")
	if Input.is_action_just_pressed("attack"):
		try_attack()

	var dashing_this_frame := dash_timer > 0.0
	if dash_timer > 0.0:
		dash_timer = maxf(0.0, dash_timer - delta)
		dash_trail_timer -= delta
		velocity.x = float(facing) * DASH_SPEED
		velocity.y = 0.0
		if dash_trail_timer <= 0.0:
			_spawn_combat_effect(4, global_position + Vector2(0, -40))
			dash_trail_timer = DASH_TRAIL_INTERVAL
	else:
		var running := Input.is_action_pressed("run")
		var target_speed := run_speed if running else walk_speed
		var acceleration := GROUND_ACCEL if is_on_floor() else AIR_ACCEL
		if knockback_timer > 0.0:
			velocity.x = move_toward(velocity.x, 0.0, 320.0 * delta)
		elif direction != 0.0:
			velocity.x = move_toward(velocity.x, direction * target_speed, acceleration * delta)
		else:
			var friction := GROUND_FRICTION if is_on_floor() else AIR_ACCEL * 0.55
			velocity.x = move_toward(velocity.x, 0.0, friction * delta)
		velocity.y = minf(velocity.y + GRAVITY * delta, 1300.0)

	move_and_slide()
	position.x = clampf(position.x, 45.0, 1235.0)
	if dashing_this_frame:
		_apply_dash_hits()
	var on_floor_now := is_on_floor()
	var rig := get_node("VisualRig") as StickmanVisual
	if on_floor_now and not previous_on_floor:
		rig.play("landing", true)
	elif (
		not on_floor_now
		and rig.state != StickmanVisual.Motion.JUMP
		and rig.state != StickmanVisual.Motion.DAMAGE
	):
		rig.play("jump", true)
	elif on_floor_now:
		rig.set_motion(velocity.x, facing)
	previous_on_floor = on_floor_now


func _perform_jump() -> void:
	velocity.y = -JUMP_SPEED if jumps_used == 0 else -JUMP_SPEED * 0.91
	jumps_used += 1
	coyote_timer = 0.0
	jump_buffer_timer = 0.0
	(get_node("VisualRig") as StickmanVisual).play("jump", true)


func _try_dash(direction: float) -> void:
	if direction != 0.0:
		facing = 1 if direction > 0.0 else -1
	_activate_ability(&"lightning_dash")


func start_lightning_dash(level: int = 1, power_multiplier: float = 1.0) -> void:
	dash_ability_level = level
	dash_power_multiplier = power_multiplier
	dash_timer = DASH_TIME
	dash_trail_timer = 0.0
	dash_hit_ids.clear()
	velocity = Vector2(float(facing) * DASH_SPEED, 0.0)


func _apply_dash_hits() -> void:
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if (
			not is_instance_valid(enemy)
			or not enemy is Node2D
			or not enemy.has_method("take_damage")
		):
			continue
		var target := enemy as Node2D
		var id := target.get_instance_id()
		if dash_hit_ids.has(id):
			continue
		if (
			absf(target.global_position.x - global_position.x) <= 48.0
			and absf(target.global_position.y - global_position.y) < 100.0
		):
			dash_hit_ids[id] = true
			var dash_damage := roundi(
				(30.0 + 8.0 * (dash_ability_level - 1)) * dash_power_multiplier
			)
			target.call(
				"take_damage", dash_damage, float(facing), 520.0 + dash_ability_level * 35.0
			)
			hit_landed.emit(dash_damage, 0)


func _activate_ability(ability_id: StringName) -> void:
	ability_system.activate(ability_id, self)


func _relay_cooldown_started(action_name: StringName, duration: float) -> void:
	cooldown_started.emit(action_name, duration)


func _relay_ability_failed(ability_id: StringName, reason: String) -> void:
	ability_failed.emit(ability_id, reason)


func get_energy() -> float:
	return energy


func get_ability_power_multiplier() -> float:
	return ability_power_multiplier


func spend_energy(amount: float) -> void:
	energy = maxf(0.0, energy - amount)
	energy_changed.emit(energy, max_energy)


func add_energy(amount: float) -> void:
	var previous := energy
	energy = clampf(energy + amount, 0.0, max_energy)
	if int(previous) != int(energy):
		energy_changed.emit(energy, max_energy)


func upgrade_ability(ability_id: StringName, level: int) -> bool:
	return ability_system.upgrade(ability_id, level)


func _spawn_combat_effect(effect_type: int, at_position: Vector2) -> void:
	var effect: CombatEffect = preload("res://Effects/CombatEffect.gd").new()
	effect.effect_type = effect_type
	effect.direction = facing
	effect.effect_color = (get_node("VisualRig") as StickmanVisual).trail_color
	get_parent().add_child(effect)
	effect.global_position = at_position


func try_attack() -> void:
	if attack_timer > 0.0:
		return
	if combo_timer <= 0.0:
		combo_step = 0
	else:
		combo_step = (combo_step + 1) % 3
	combo_timer = COMBO_RESET_TIME
	var aerial := not is_on_floor()
	var damage := roundi([22.0, 30.0, 42.0][combo_step] * attack_damage_multiplier)
	damage += 12 if aerial else 0
	var cooldown := [0.28, 0.31, 0.46][combo_step]
	attack_timer = cooldown
	AudioManager.play_sfx("attack")
	var rig := get_node("VisualRig") as StickmanVisual
	rig.play_attack_combo(combo_step, aerial)
	_spawn_combat_effect(5, global_position + Vector2(float(facing) * 42.0, -47.0))
	var nearest: Node2D
	var best_distance := ATTACK_RANGE
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if (
			not is_instance_valid(enemy)
			or not enemy is Node2D
			or not enemy.has_method("take_damage")
		):
			continue
		var target := enemy as Node2D
		var offset := target.global_position - global_position
		var in_front := offset.x * float(facing) >= -12.0
		var vertical_limit := 150.0 if aerial else 110.0
		if (
			in_front
			and absf(offset.x) <= ATTACK_RANGE
			and absf(offset.y) < vertical_limit
			and offset.length() < best_distance
		):
			nearest = target
			best_distance = offset.length()
	if nearest != null:
		var knock_dir := signf(nearest.global_position.x - global_position.x)
		if knock_dir == 0.0:
			knock_dir = float(facing)
		nearest.call(
			"take_damage", damage, knock_dir, 260.0 + combo_step * 95.0 + (100.0 if aerial else 0.0)
		)
		hit_landed.emit(damage, combo_step + 1)


func play_visual_state(state_name: StringName) -> void:
	(get_node("VisualRig") as StickmanVisual).play(state_name, true)


func take_damage(
	amount: int, knockback_direction: float = 0.0, knockback_force: float = 0.0
) -> void:
	if invulnerability > 0.0 or health <= 0:
		return
	health = maxi(0, health - amount)
	AudioManager.play_sfx("enemy")
	invulnerability = 0.45
	if knockback_direction != 0.0:
		velocity.x = signf(knockback_direction) * knockback_force
		velocity.y = minf(velocity.y, -knockback_force * 0.18)
		knockback_timer = 0.18
	(get_node("VisualRig") as StickmanVisual).trigger_damage()
	_spawn_combat_effect(0, global_position + Vector2(0, -42))
	health_changed.emit(health, max_health)
	if health == 0:
		set_physics_process(false)
		defeated.emit()
