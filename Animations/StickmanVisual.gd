class_name StickmanVisual
extends Node2D

## Resolution-independent, shared procedural character rig. Draws a small fixed
## set of vector primitives rather than allocating sprite sheets at runtime.
enum Motion { IDLE, WALK, RUN, JUMP, LAND, ATTACK, DAMAGE, VICTORY }
const STATE_NAMES := ["idle", "walk", "run", "jump", "landing", "attack", "damage", "victory"]
@export var is_enemy := false
@export var is_boss := false
@export_range(0, 2) var boss_style := 0
@export_range(0, 4) var enemy_type := 0
@export var scale_factor := 1.0
@export var accent := Color("50e8ff")
@export var body_color := Color("070b12")
var skin_style := 0
var animation_theme: StringName = &"classic"
var animation_speed_multiplier := 1.0
var trail_color := Color("55eaff")
var state: Motion = Motion.IDLE
var elapsed := 0.0
var state_time := 0.0
var move_speed := 0.0
var facing := 1
var hit_blink := 0.0
var attack_style := 0
var aerial_attack := false


func play(state_name: StringName, force := false) -> void:
	var index := STATE_NAMES.find(String(state_name))
	if index < 0:
		return
	if int(state) == index and not force:
		return
	state = index
	state_time = 0.0
	queue_redraw()


func set_motion(horizontal_speed: float, look_direction: int) -> void:
	move_speed = absf(horizontal_speed)
	if look_direction != 0:
		facing = signi(look_direction)
	if state in [Motion.ATTACK, Motion.DAMAGE, Motion.VICTORY, Motion.JUMP, Motion.LAND]:
		return
	var desired := Motion.IDLE
	if move_speed > 250.0:
		desired = Motion.RUN
	elif move_speed > 10.0:
		desired = Motion.WALK
	play(STATE_NAMES[desired])


func _process(delta: float) -> void:
	elapsed += delta
	state_time += delta
	hit_blink = maxf(0.0, hit_blink - delta)
	if state == Motion.ATTACK and state_time >= 0.3:
		play("idle", true)
	elif state == Motion.DAMAGE and state_time >= 0.26:
		play("idle", true)
	elif state == Motion.LAND and state_time >= 0.22:
		play("idle", true)
	queue_redraw()


func trigger_damage() -> void:
	hit_blink = 0.18
	play("damage", true)


func play_attack_combo(combo_index: int, aerial: bool) -> void:
	attack_style = clampi(combo_index, 0, 2)
	aerial_attack = aerial
	play("attack", true)


func apply_customization(
	skin_id: StringName, effect_id: StringName, animation_id: StringName
) -> void:
	var skin: Dictionary = CustomizationCatalog.get_skin(skin_id)
	var animation: Dictionary = CustomizationCatalog.get_animation(animation_id)
	var effect: Dictionary = CustomizationCatalog.get_effect(effect_id)
	trail_color = effect.get("color", Color("55eaff"))
	body_color = skin.get("body", Color("070b12"))
	accent = skin.get("accent", Color("50e8ff"))
	skin_style = int(skin.get("style", 0))
	animation_theme = animation_id
	animation_speed_multiplier = float(animation.get("speed", 1.0))
	queue_redraw()


func _draw() -> void:
	var phase := elapsed * (10.0 if state == Motion.RUN else 6.2) * animation_speed_multiplier
	var stride := sin(phase)
	var bob := 0.0
	var lean := 0.0
	var arm_front := 0.0
	var arm_back := 0.0
	var leg_front := stride * 0.34 if state in [Motion.WALK, Motion.RUN] else 0.0
	var leg_back := -stride * 0.34 if state in [Motion.WALK, Motion.RUN] else 0.0
	var crouch := 0.0
	match state:
		Motion.IDLE:
			bob = sin(elapsed * 2.2 * animation_speed_multiplier) * 1.1
		Motion.WALK:
			bob = absf(stride) * 2.3
			arm_front = -stride * 0.28
			arm_back = stride * 0.28
		Motion.RUN:
			bob = absf(stride) * 4.0
			lean = 0.12
			arm_front = -stride * 0.54
			arm_back = stride * 0.54
		Motion.JUMP:
			bob = -17.0 + minf(state_time * 25.0, 8.0)
			leg_front = 0.38
			leg_back = -0.44
			lean = -0.08
		Motion.LAND:
			crouch = maxf(0.0, 1.0 - state_time / 0.22) * 0.42
			bob = crouch * 9.0
		Motion.ATTACK:
			if attack_style == 0:
				arm_front = -0.92 if state_time < 0.12 else 0.72
			elif attack_style == 1:
				arm_front = 1.2 if state_time < 0.14 else -0.45
			else:
				arm_front = 1.8 if state_time < 0.18 else -0.9
			lean = -0.12 if state_time < 0.12 else 0.2
			leg_front = 0.42 if aerial_attack else 0.12
		Motion.DAMAGE:
			lean = 0.32
			arm_front = -0.8
			arm_back = -0.65
		Motion.VICTORY:
			arm_front = -2.15
			arm_back = -2.15
			bob = sin(elapsed * 4.0) * 3.0
	# Draw mirrored geometry in local coordinates for consistent pose math.
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(float(facing) * scale_factor, scale_factor))
	var origin_y := bob + crouch * 9.0
	var color := _accent_color()
	var body := body_color if not is_enemy else Color("090b11")
	if hit_blink > 0.0:
		body = Color("ffffff")
	var head := Vector2(0, -78 + origin_y)
	var shoulder := Vector2(0, -59 + origin_y)
	var hip := Vector2(0, -24 + origin_y + crouch * 5.0)
	var front_shoulder := shoulder + Vector2(1, 0)
	var hand_front := front_shoulder + Vector2(20 + arm_front * 15, 18 + arm_front * 10)
	var hand_back := shoulder + Vector2(-19 - arm_back * 13, 18 - arm_back * 10)
	var foot_front := hip + Vector2(13 + leg_front * 37, 24 + absf(leg_front) * 12)
	var foot_back := hip + Vector2(-12 + leg_back * 37, 24 + absf(leg_back) * 12)
	# Optional animation themes are inexpensive vector overlays.
	if not is_enemy and animation_theme == &"afterimage" and state == Motion.RUN:
		var echo := Vector2(-float(facing) * 14.0, -2.0)
		_draw_rig(
			shoulder + echo,
			hip + echo,
			hand_front + echo,
			hand_back + echo,
			foot_front + echo,
			foot_back + echo,
			Color(accent, 0.22),
			5.0
		)
	# Thin outer aura and crisp dark core create a readable silhouette.
	var aura_width := 8.0 if not is_enemy else 7.0
	_draw_rig(shoulder, hip, hand_front, hand_back, foot_front, foot_back, color, aura_width + 3.0)
	_draw_rig(shoulder, hip, hand_front, hand_back, foot_front, foot_back, body, aura_width)
	_draw_head(head, body, color)
	_draw_signature(color, hand_front, head)
	if not is_enemy and animation_theme == &"pulse":
		var pulse_radius := 18.0 + 2.0 * sin(elapsed * 4.0)
		draw_arc(head, pulse_radius, 0.0, TAU, 28, Color(accent, 0.38), 2.0, true)
	if state == Motion.ATTACK and state_time < 0.2:
		var slash := Vector2(33, -52 + origin_y)
		draw_arc(slash, 38, -1.0, 1.15, 16, Color(color, 0.9), 3.0, true)
	draw_set_transform(Vector2.ZERO)


func _draw_rig(
	shoulder: Vector2,
	hip: Vector2,
	hand_front: Vector2,
	hand_back: Vector2,
	foot_front: Vector2,
	foot_back: Vector2,
	color: Color,
	thickness: float
) -> void:
	var round := true
	draw_line(shoulder, hip, color, thickness, round)
	draw_line(shoulder + Vector2(0, 2), hand_back, color, thickness * 0.72, round)
	draw_line(shoulder + Vector2(0, 2), hand_front, color, thickness * 0.72, round)
	draw_line(hip, foot_back, color, thickness * 0.78, round)
	draw_line(hip, foot_front, color, thickness * 0.78, round)


func _draw_head(point: Vector2, body: Color, glow: Color) -> void:
	draw_circle(point, 15.0, glow)
	draw_circle(point, 12.0, body)
	if is_enemy:
		draw_line(point + Vector2(4, -1), point + Vector2(10, -3), glow, 2.4, true)


func _draw_signature(glow: Color, hand: Vector2, head: Vector2) -> void:
	if is_boss:
		match boss_style:
			0:
				draw_arc(head + Vector2(0, -3), 22.0, PI, TAU, 28, glow, 5.0, true)
				draw_line(Vector2(-25, -57), Vector2(-15, -63), glow, 5.0, true)
				draw_line(Vector2(15, -63), Vector2(25, -57), glow, 5.0, true)
				draw_circle(Vector2(0, -42), 7.0, glow)
			1:
				draw_colored_polygon(
					PackedVector2Array([Vector2(-18, -57), Vector2(-33, -77), Vector2(-8, -62)]),
					glow
				)
				draw_colored_polygon(
					PackedVector2Array([Vector2(18, -57), Vector2(33, -77), Vector2(8, -62)]), glow
				)
				draw_line(Vector2(-25, -45), Vector2(25, -45), glow, 6.0, true)
				draw_circle(Vector2(0, -38), 9.0, Color(glow, 0.8))
			2:
				draw_arc(head + Vector2(0, 0), 29.0, 0.0, TAU, 36, glow, 4.0, true)
				draw_line(Vector2(-7, -56), Vector2(-28, -75), glow, 5.0, true)
				draw_line(Vector2(7, -56), Vector2(28, -75), glow, 5.0, true)
				draw_colored_polygon(
					PackedVector2Array(
						[Vector2(-9, -35), Vector2(0, -48), Vector2(9, -35), Vector2(0, -28)]
					),
					glow
				)
		return
	if is_enemy:
		match enemy_type:
			0:
				# Alloy: angular shoulder plates.
				draw_colored_polygon(
					PackedVector2Array([Vector2(-9, -57), Vector2(-18, -52), Vector2(-11, -45)]),
					glow
				)
				draw_colored_polygon(
					PackedVector2Array([Vector2(9, -57), Vector2(18, -52), Vector2(11, -45)]), glow
				)
			1:
				# Wraith: floating hood and twin eye marks.
				draw_arc(head + Vector2(0, 2), 18, PI, TAU, 16, glow, 3.0, true)
				draw_circle(head + Vector2(-4, 1), 1.8, glow)
				draw_circle(head + Vector2(4, 1), 1.8, glow)
			2:
				# Volt: bright energy bands at wrists.
				draw_circle(hand, 4.0, glow)
				draw_line(Vector2(-8, -34), Vector2(8, -34), glow, 3.0, true)
			3:
				# Brute: broad shoulder blades and heavy gauntlet.
				draw_line(Vector2(-12, -56), Vector2(-21, -48), glow, 5.0, true)
				draw_line(Vector2(12, -56), Vector2(21, -48), glow, 5.0, true)
				draw_circle(hand, 7.0, glow)
			4:
				# Rift: asymmetric horn silhouette and chest core.
				draw_colored_polygon(
					PackedVector2Array(
						[head + Vector2(-8, -8), head + Vector2(-15, -23), head + Vector2(-1, -11)]
					),
					glow
				)
				draw_circle(Vector2(0, -43), 4.0, glow)
	else:
		# Original, proportion-matched skin details; color and glow stay data-driven.
		match skin_style:
			1:
				draw_circle(Vector2(0, -43), 6.0, Color(glow, 0.8))
				draw_line(Vector2(-11, -56), Vector2(-18, -47), glow, 3.0, true)
			2:
				draw_colored_polygon(
					PackedVector2Array([Vector2(-7, -62), Vector2(0, -73), Vector2(7, -62)]), glow
				)
				draw_line(Vector2(-9, -37), Vector2(9, -37), glow, 3.0, true)
			3:
				draw_line(Vector2(-8, -46), Vector2(8, -46), glow, 3.0, true)
				draw_line(Vector2(-8, -38), Vector2(8, -38), glow, 3.0, true)
			_:
				draw_line(Vector2(12, -40), Vector2(21, -48), glow, 3.2, true)
				draw_circle(Vector2(0, -43), 3.1, glow)


func _accent_color() -> Color:
	if is_boss:
		var boss_colors := [Color("62eaff"), Color("ff526f"), Color("c26bff")]
		return boss_colors[clampi(boss_style, 0, boss_colors.size() - 1)]
	if not is_enemy:
		return accent
	var colors := [
		Color("ffae54"), Color("b67aff"), Color("5df0b5"), Color("ff596e"), Color("f85bff")
	]
	return colors[clampi(enemy_type, 0, colors.size() - 1)]
