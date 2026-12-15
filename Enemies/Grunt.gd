class_name ArenaGrunt
extends CharacterBody2D

signal defeated(points: int)
const GRAVITY := 1850.0
const DETECTION_RANGE := 1050.0
const RESCAN_INTERVAL := 0.22
const SEPARATION_RADIUS := 54.0
const TYPE_NAMES := ["BASIC SHADOW", "FAST SHADOW", "HEAVY SHADOW", "RANGED ENERGY", "ELITE SHADOW"]
const BASE_STATS := [
	{"health": 58, "speed": 118.0, "range": 74.0, "damage": 9, "interval": 1.05},
	{"health": 42, "speed": 205.0, "range": 58.0, "damage": 7, "interval": 0.62},
	{"health": 145, "speed": 68.0, "range": 92.0, "damage": 19, "interval": 1.55},
	{"health": 48, "speed": 105.0, "range": 315.0, "damage": 8, "interval": 1.7},
	{"health": 94, "speed": 158.0, "range": 88.0, "damage": 13, "interval": 0.86}
]
@export var is_boss := false
@export_range(0, 4) var enemy_type := 0
@export_range(1, 30) var difficulty_level := 1

var health := 55
var max_health := 55
var speed := 115.0
var preferred_range := 75.0
var contact_damage := 9
var attack_interval := 1.0
var attack_cooldown := 0.0
var hit_stun := 0.0
var detection_timer := 0.0
var separation_timer := 0.0
var separation_force := 0.0
var detected := false
var special_timer := 0.0
var burst_timer := 0.0
var special_attack_active := false
var special_hit_player := false
var defeating := false
var player: Node2D
var collision_shape: CollisionShape2D
var health_fill: ColorRect


func _ready() -> void:
	add_to_group("enemies")
	_configure_stats()
	collision_layer = 2
	collision_mask = 1 | 2 | 4
	floor_snap_length = 8.0
	collision_shape = CollisionShape2D.new()
	var capsule := CapsuleShape2D.new()
	capsule.radius = 21.0 if not is_boss else 34.0
	capsule.height = 75.0 if not is_boss else 118.0
	collision_shape.shape = capsule
	collision_shape.position.y = -capsule.height * 0.5
	add_child(collision_shape)
	var rig := preload("res://Animations/StickmanVisual.gd").new()
	rig.name = "VisualRig"
	rig.is_enemy = true
	rig.enemy_type = enemy_type
	rig.scale_factor = 1.45 if is_boss else (1.18 if enemy_type == 2 else 1.0)
	add_child(rig)
	var health_back := ColorRect.new()
	health_back.position = Vector2(-34, -capsule.height - 16)
	health_back.size = Vector2(68, 7)
	health_back.color = Color(0.04, 0.06, 0.1, 0.9)
	add_child(health_back)
	health_fill = ColorRect.new()
	health_fill.size = Vector2(68, 7)
	health_fill.color = Color("ff557f")
	health_back.add_child(health_fill)
	player = get_tree().get_first_node_in_group("player")


func _configure_stats() -> void:
	var archetype: Dictionary = BASE_STATS[clampi(enemy_type, 0, BASE_STATS.size() - 1)]
	var scale := 1.0 + float(maxi(0, difficulty_level - 1)) * 0.105
	health = int(float(archetype["health"]) * scale)
	speed = float(archetype["speed"]) * (1.0 + float(maxi(0, difficulty_level - 1)) * 0.022)
	preferred_range = float(archetype["range"])
	contact_damage = int(
		float(archetype["damage"]) * (1.0 + float(maxi(0, difficulty_level - 1)) * 0.06)
	)
	attack_interval = maxf(
		0.42, float(archetype["interval"]) * (1.0 - float(maxi(0, difficulty_level - 1)) * 0.018)
	)
	if is_boss:
		health = int(360 * scale)
		speed = 90.0 + difficulty_level * 1.7
		preferred_range = 105.0
		contact_damage = 18 + difficulty_level
		attack_interval = 1.15
	max_health = health


func _physics_process(delta: float) -> void:
	if defeating:
		return
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	hit_stun = maxf(0.0, hit_stun - delta)
	special_timer = maxf(0.0, special_timer - delta)
	burst_timer = maxf(0.0, burst_timer - delta)
	detection_timer -= delta
	separation_timer -= delta
	if detection_timer <= 0.0:
		detection_timer = RESCAN_INTERVAL
		detected = (
			is_instance_valid(player)
			and global_position.distance_to(player.global_position) <= DETECTION_RANGE
		)
	if separation_timer <= 0.0:
		separation_timer = 0.18
		_refresh_separation()
	if not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player")
		detected = is_instance_valid(player)
	var dx := 0.0
	if detected and is_instance_valid(player):
		dx = player.global_position.x - global_position.x
	if hit_stun <= 0.0 and detected:
		_run_archetype_ai(dx, delta)
	elif hit_stun <= 0.0:
		velocity.x = move_toward(velocity.x, 0.0, speed * 2.0 * delta)
	if hit_stun <= 0.0 and absf(separation_force) > 0.0:
		velocity.x += separation_force * delta * 4.0
	if special_attack_active:
		_update_lunge_hit()
	velocity.y = minf(velocity.y + GRAVITY * delta, 1300.0)
	move_and_slide()
	position.x = clampf(position.x, 38.0, 1242.0)
	(get_node("VisualRig") as StickmanVisual).set_motion(velocity.x, int(signf(dx)))


func _refresh_separation() -> void:
	var push := 0.0
	for other in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(other) or other == self or not other is Node2D:
			continue
		var neighbor := other as Node2D
		var offset := global_position - neighbor.global_position
		if absf(offset.y) > 88.0 or absf(offset.x) >= SEPARATION_RADIUS:
			continue
		var away := signf(offset.x)
		if away == 0.0:
			away = 1.0 if get_instance_id() > neighbor.get_instance_id() else -1.0
		push += away * (SEPARATION_RADIUS - absf(offset.x)) / SEPARATION_RADIUS
	separation_force = clampf(push, -1.0, 1.0) * speed * 0.9


func _run_archetype_ai(dx: float, delta: float) -> void:
	var distance := absf(dx)
	var face := signf(dx)
	if face == 0.0:
		face = 1.0
	if enemy_type == 1 and burst_timer > 0.0:
		velocity.x = face * speed * 1.7
		return
	if enemy_type == 4 and special_attack_active:
		velocity.x = face * (480.0 if not is_boss else 590.0)
		return
	match enemy_type:
		0, 1, 2:
			if distance > preferred_range:
				velocity.x = face * speed
			else:
				velocity.x = 0.0
				_try_melee_attack(face)
			if (
				enemy_type == 1
				and distance > preferred_range
				and distance < 270.0
				and special_timer <= 0.0
			):
				burst_timer = 0.24
				velocity.x = face * speed * 1.7
				special_timer = 1.35
		3:
			if distance > preferred_range + 55.0:
				velocity.x = face * speed
			elif distance < preferred_range - 48.0:
				velocity.x = -face * speed * 0.82
			else:
				velocity.x = move_toward(velocity.x, 0.0, speed * delta * 4.0)
			if distance < 680.0 and attack_cooldown <= 0.0:
				_fire_energy_bolt()
		4:
			if distance > preferred_range:
				velocity.x = face * speed
			else:
				velocity.x = 0.0
				_try_melee_attack(face)
			if distance > 145.0 and distance < 380.0 and special_timer <= 0.0:
				special_attack_active = true
				special_hit_player = false
				special_timer = 2.6
				velocity.x = face * (480.0 if not is_boss else 590.0)
				attack_cooldown = maxf(attack_cooldown, 0.65)


func _try_melee_attack(face: float) -> void:
	if attack_cooldown > 0.0 or not is_instance_valid(player):
		return
	player.call("take_damage", contact_damage, -face, 210.0 if enemy_type != 2 else 310.0)
	attack_cooldown = attack_interval


func _fire_energy_bolt() -> void:
	attack_cooldown = attack_interval
	var bolt: EnemyEnergyBolt = preload("res://Enemies/EnemyEnergyBolt.gd").new()
	bolt.damage = contact_damage
	bolt.source = self
	bolt.target = player
	bolt.difficulty_level = difficulty_level
	var launch_position := global_position + Vector2(0, -46.0)
	bolt.direction = (player.global_position + Vector2(0, -42.0) - launch_position).normalized()
	bolt.global_position = launch_position
	get_parent().add_child(bolt)


func _update_lunge_hit() -> void:
	if not special_attack_active:
		return
	if (
		is_instance_valid(player)
		and not special_hit_player
		and global_position.distance_to(player.global_position) < 62.0
	):
		special_hit_player = true
		player.call(
			"take_damage",
			contact_damage + 5,
			signf(player.global_position.x - global_position.x),
			270.0
		)
	if special_timer <= 2.35:
		special_attack_active = false


func take_damage(
	amount: int, knockback_direction: float = 0.0, knockback_force: float = 0.0
) -> void:
	if defeating:
		return
	health -= amount
	if is_instance_valid(health_fill):
		health_fill.size.x = 68.0 * clampf(float(health) / float(max_health), 0.0, 1.0)
	hit_stun = 0.16 if enemy_type != 2 else 0.09
	if knockback_direction != 0.0:
		var resistance := 0.48 if enemy_type == 2 or is_boss else 1.0
		velocity.x = signf(knockback_direction) * knockback_force * resistance
		velocity.y = minf(velocity.y, -knockback_force * 0.12 * resistance)
	(get_node("VisualRig") as StickmanVisual).trigger_damage()
	AudioManager.play_sfx("enemy")
	if is_instance_valid(player):
		player.call("add_energy", 3.0)
	var hit: CombatEffect = preload("res://Effects/CombatEffect.gd").new()
	hit.effect_type = CombatEffect.Type.HIT
	get_parent().add_child(hit)
	hit.global_position = global_position + Vector2(0, -42)
	if health <= 0:
		_defeat()


func _defeat() -> void:
	defeating = true
	remove_from_group("enemies")
	collision_layer = 0
	collision_mask = 0
	collision_shape.set_deferred("disabled", true)
	if is_instance_valid(player):
		player.call("add_energy", 10.0)
	if is_boss:
		SaveSystem.award_boss_reward("champion")
	else:
		SaveSystem.award_enemy_reward(enemy_type)
	defeated.emit(250 if is_boss else 100 + enemy_type * 15)
	var rig := get_node("VisualRig") as StickmanVisual
	rig.play("damage", true)
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(rig, "modulate", Color(0.75, 0.3, 1.0, 0.0), 0.28)
	tween.tween_property(rig, "scale", Vector2(0.2, 0.2), 0.28)
	get_tree().create_timer(0.3).timeout.connect(queue_free)
