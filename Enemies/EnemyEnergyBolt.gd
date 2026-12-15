class_name EnemyEnergyBolt
extends Node2D

const MAX_LIFE := 2.6
var source: Node2D
var target: Node2D
var direction := Vector2.RIGHT
var speed := 420.0
var damage := 8
var difficulty_level := 1
var age := 0.0


func _ready() -> void:
	z_index = 4


func _physics_process(delta: float) -> void:
	age += delta
	global_position += direction * speed * delta
	queue_redraw()
	if age >= MAX_LIFE or global_position.x < -40.0 or global_position.x > 1320.0:
		queue_free()
		return
	if (
		is_instance_valid(target)
		and global_position.distance_to(target.global_position + Vector2(0, -40)) < 29.0
	):
		var away := (
			signf(target.global_position.x - source.global_position.x)
			if is_instance_valid(source)
			else -signf(direction.x)
		)
		target.call("take_damage", damage, away, 190.0 + difficulty_level * 5.0)
		_spawn_hit()
		queue_free()


func _draw() -> void:
	var tail := -direction * 22.0
	draw_line(tail, Vector2.ZERO, Color("ff64d6", 0.42), 8.0, true)
	draw_line(tail, Vector2.ZERO, Color("ffa6ed", 0.72), 3.0, true)
	draw_circle(Vector2.ZERO, 8.0, Color("ffb4f0"))
	draw_circle(Vector2.ZERO, 4.0, Color("fff6ff"))
	draw_arc(Vector2.ZERO, 11.0, 0.0, TAU, 24, Color("ff68d7", 0.75), 2.0, true)


func _spawn_hit() -> void:
	var effect: CombatEffect = preload("res://Effects/CombatEffect.gd").new()
	effect.effect_type = CombatEffect.Type.HIT
	get_parent().add_child(effect)
	effect.global_position = global_position
