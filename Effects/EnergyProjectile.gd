class_name EnergyProjectile
extends Node2D

const LIFE := 1.35
const HIT_RADIUS := 34.0
var direction := 1
var speed := 820.0
var damage := 24
var knockback := 240.0
var effect_color := Color("48dcff")
var age := 0.0


func _ready() -> void:
	z_index = 2


func _physics_process(delta: float) -> void:
	age += delta
	position.x += float(direction) * speed * delta
	queue_redraw()
	if age >= LIFE or position.x < -80 or position.x > 1360:
		queue_free()
		return
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if (
			not is_instance_valid(enemy)
			or not enemy is Node2D
			or not enemy.has_method("take_damage")
		):
			continue
		var target := enemy as Node2D
		if global_position.distance_to(target.global_position + Vector2(0, -43)) <= HIT_RADIUS:
			target.call("take_damage", damage, direction, knockback)
			_spawn_impact()
			queue_free()
			return


func _draw() -> void:
	var fade := 1.0 - age / LIFE
	for i in range(5):
		var p := Vector2(-direction * float(i) * 8.0, 0)
		draw_circle(p, 11.0 - i * 1.3, Color(effect_color, fade * (0.12 + 0.1 * float(5 - i))))
	draw_circle(Vector2.ZERO, 10.0, Color("b5ffff"))
	draw_circle(Vector2.ZERO, 6.0, effect_color)


func _spawn_impact() -> void:
	var impact: CombatEffect = preload("res://Effects/CombatEffect.gd").new()
	impact.effect_type = CombatEffect.Type.HIT
	get_parent().add_child(impact)
	impact.global_position = global_position
