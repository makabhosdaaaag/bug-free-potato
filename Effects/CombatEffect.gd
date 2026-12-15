class_name CombatEffect
extends Node2D

## Small reusable vector effects; no texture allocation or particle nodes required.
enum Type { HIT, WAVE, ULTIMATE, CLONE, TRAIL, SLASH }
const DURATION := {
	Type.HIT: 0.24,
	Type.WAVE: 0.58,
	Type.ULTIMATE: 0.82,
	Type.CLONE: 0.82,
	Type.TRAIL: 0.18,
	Type.SLASH: 0.22
}
var effect_type: int = Type.HIT
var effect_color := Color("55efff")
var age := 0.0
var radius := 0.0
var damage := 0
var knockback := 0.0
var direction := 1
var source_player: Node2D
var clone_attacked := false


func _ready() -> void:
	z_index = 3
	if effect_type == Type.CLONE:
		var rig := preload("res://Animations/StickmanVisual.gd").new()
		rig.name = "CloneRig"
		rig.accent = Color("cf70ff")
		rig.scale_factor = 1.12
		rig.facing = direction
		rig.modulate = Color(0.75, 0.32, 1.0, 0.52)
		add_child(rig)


func _process(delta: float) -> void:
	age += delta
	if effect_type == Type.CLONE and age >= 0.28 and not clone_attacked:
		clone_attacked = true
		_perform_clone_hit()
	queue_redraw()
	if age >= float(DURATION.get(effect_type, 0.3)):
		queue_free()


func _perform_clone_hit() -> void:
	var rig := get_node_or_null("CloneRig") as StickmanVisual
	if rig != null:
		rig.play("attack", true)
	if not is_instance_valid(source_player):
		return
	var nearest: Node2D
	var nearest_distance := 270.0
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if (
			not is_instance_valid(enemy)
			or not enemy is Node2D
			or not enemy.has_method("take_damage")
		):
			continue
		var target := enemy as Node2D
		var delta := target.global_position - global_position
		if (
			signf(delta.x) == float(direction)
			and absf(delta.y) < 120.0
			and delta.length() < nearest_distance
		):
			nearest = target
			nearest_distance = delta.length()
	if nearest != null:
		nearest.call("take_damage", damage, direction, knockback)
		var hit: CombatEffect = preload("res://Effects/CombatEffect.gd").new()
		hit.effect_type = Type.HIT
		get_parent().add_child(hit)
		hit.global_position = nearest.global_position + Vector2(0, -42)


func _draw() -> void:
	var life := clampf(age / float(DURATION.get(effect_type, 0.3)), 0.0, 1.0)
	match effect_type:
		Type.HIT:
			var fade := 1.0 - life
			for i in range(8):
				var angle := TAU * float(i) / 8.0
				var start := Vector2.from_angle(angle) * (5.0 + life * 7.0)
				var finish := Vector2.from_angle(angle) * (16.0 + life * 19.0)
				draw_line(start, finish, Color("adffff", fade), 2.5 * fade, true)
			draw_circle(Vector2.ZERO, 4.0 * fade, Color("70eaff", fade))
		Type.WAVE:
			var r := 48.0 + life * 285.0
			draw_arc(
				Vector2.ZERO,
				r,
				0.0,
				TAU,
				64,
				Color(effect_color, 1.0 - life * 0.8),
				6.0 * (1.0 - life * 0.55),
				true
			)
			draw_arc(
				Vector2.ZERO,
				r * 0.78,
				0.0,
				TAU,
				64,
				Color(effect_color.lightened(0.32), 0.75 * (1.0 - life)),
				2.5,
				true
			)
		Type.ULTIMATE:
			var r := 20.0 + life * radius
			draw_circle(Vector2.ZERO, r * 0.72, Color(0.18, 0.67, 1.0, 0.18 * (1.0 - life)))
			draw_arc(
				Vector2.ZERO,
				r,
				0.0,
				TAU,
				72,
				Color(effect_color.lightened(0.4), 1.0 - life * 0.72),
				8.0 * (1.0 - life * 0.7),
				true
			)
			draw_arc(
				Vector2.ZERO,
				r * 0.82,
				0.0,
				TAU,
				64,
				Color(effect_color.darkened(0.12), 0.85 * (1.0 - life)),
				3.0,
				true
			)
			for i in range(12):
				var ray := Vector2.from_angle(TAU * float(i) / 12.0)
				draw_line(
					ray * r * 0.57,
					ray * r * (0.9 + 0.06 * sin(age * 30.0 + i)),
					Color("e4ffff", 0.8 * (1.0 - life)),
					3.0,
					true
				)
		Type.CLONE:
			var alpha := 0.42 * (1.0 - life)
			draw_arc(
				Vector2(0, -42),
				52.0 + life * 14.0,
				-1.0,
				1.0,
				24,
				Color("d780ff", alpha),
				3.0,
				true
			)
		Type.TRAIL:
			var alpha := 1.0 - life
			for i in range(5):
				draw_line(
					Vector2(-direction * i * 12.0, -38 + i * 5.0),
					Vector2(-direction * (i + 1) * 12.0, -38 + (i + 1) * 5.0),
					Color(effect_color, alpha * (1.0 - float(i) * 0.13)),
					5.0 - i * 0.55,
					true
				)
		Type.SLASH:
			draw_arc(
				Vector2(direction * 15.0, -40),
				48.0 + life * 12.0,
				-1.1,
				1.15,
				24,
				Color(effect_color.lightened(0.25), 1.0 - life),
				7.0 * (1.0 - life * 0.5),
				true
			)
