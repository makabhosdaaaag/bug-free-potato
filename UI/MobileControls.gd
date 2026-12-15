class_name MobileControls
extends Control

# Every finger owns its action until that finger releases. Reference counts avoid
# releasing an action if a second finger is still holding the same direction.
const ACTION_LAYOUT := {
	&"move_left": Vector2(0.075, 0.835),
	&"move_right": Vector2(0.185, 0.835),
	&"ability_blast": Vector2(0.61, 0.59),
	&"ability_wave": Vector2(0.71, 0.59),
	&"ability_clone": Vector2(0.81, 0.59),
	&"ability_ultimate": Vector2(0.91, 0.59),
	&"jump": Vector2(0.92, 0.73),
	&"dash": Vector2(0.76, 0.85),
	&"attack": Vector2(0.92, 0.91)
}
const LABELS := {
	&"move_left": "◀",
	&"move_right": "▶",
	&"dash": "DASH",
	&"jump": "JUMP",
	&"attack": "ATTACK",
	&"ability_blast": "BLAST",
	&"ability_wave": "WAVE",
	&"ability_clone": "CLONE",
	&"ability_ultimate": "ULT"
}
var finger_actions: Dictionary = {}
var touch_counts: Dictionary = {}
var cooldowns: Dictionary = {}
var button_radius := 47.0
var run_hold_time := 0.0
var running_touch := false
var cooldown_redraw_timer := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(true)
	resized.connect(queue_redraw)
	button_radius = clampf(minf(size.x, size.y) * 0.067, 38.0, 58.0)


func _process(delta: float) -> void:
	var cooldown_active := false
	var cooldown_finished := false
	for action in cooldowns.keys():
		var previous := float(cooldowns[action])
		var remaining := maxf(0.0, previous - delta)
		cooldowns[action] = remaining
		cooldown_finished = cooldown_finished or (previous > 0.0 and remaining == 0.0)
		cooldown_active = cooldown_active or remaining > 0.0
	var redraw_cooldowns := false
	if cooldown_active:
		cooldown_redraw_timer -= delta
		if cooldown_redraw_timer <= 0.0:
			cooldown_redraw_timer = 0.1
			redraw_cooldowns = true
	else:
		cooldown_redraw_timer = 0.0
		redraw_cooldowns = cooldown_finished
	if redraw_cooldowns:
		queue_redraw()
	var moving_left := int(touch_counts.get(&"move_left", 0)) > 0
	var moving_right := int(touch_counts.get(&"move_right", 0)) > 0
	if moving_left != moving_right:
		run_hold_time += delta
	else:
		run_hold_time = 0.0
	if not running_touch and run_hold_time >= 0.28:
		running_touch = true
		Input.action_press(&"run")
	elif running_touch and run_hold_time == 0.0:
		running_touch = false
		Input.action_release(&"run")


func set_cooldown(action_name: StringName, duration: float) -> void:
	cooldowns[action_name] = duration
	queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		button_radius = clampf(minf(size.x, size.y) * 0.067, 38.0, 58.0)
		queue_redraw()


func _draw() -> void:
	for action in ACTION_LAYOUT:
		var center: Vector2 = _center_for(action)
		var radius := _radius_for(action)
		var held := int(touch_counts.get(action, 0)) > 0
		var fill := Color(0.04, 0.16, 0.27, 0.58 if not held else 0.83)
		var edge := Color("66eaff") if not held else Color("b5fbff")
		draw_circle(center, radius, fill)
		draw_arc(center, radius - 1.5, 0.0, TAU, 40, Color(edge, 0.86), 2.5, true)
		var font := ThemeDB.fallback_font
		var label := String(LABELS[action])
		var font_size := 14 if label.length() > 3 else 24
		if action in [&"attack", &"jump"]:
			font_size += 2
		var text_size := font.get_string_size(label, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size)
		draw_string(
			font,
			center - Vector2(text_size.x * 0.5, -font_size * 0.32),
			label,
			HORIZONTAL_ALIGNMENT_LEFT,
			-1,
			font_size,
			edge
		)
		var remaining := float(cooldowns.get(action, 0.0))
		if remaining > 0.0:
			var timer_text := "%.1f" % remaining
			var timer_size := font.get_string_size(timer_text, HORIZONTAL_ALIGNMENT_CENTER, -1, 13)
			draw_string(
				font,
				center - Vector2(timer_size.x * 0.5, -radius * 0.48),
				timer_text,
				HORIZONTAL_ALIGNMENT_LEFT,
				-1,
				13,
				Color("ffe679")
			)


func _center_for(action: StringName) -> Vector2:
	var relative: Vector2 = ACTION_LAYOUT[action]
	return Vector2(size.x * relative.x, size.y * relative.y)


func _radius_for(action: StringName) -> float:
	if action in [&"ability_blast", &"ability_wave", &"ability_clone", &"ability_ultimate"]:
		return button_radius * 0.72
	if action in [&"attack", &"jump"]:
		return button_radius * 1.16
	return button_radius


func _action_at(point: Vector2) -> StringName:
	var selected: StringName = &""
	var nearest := INF
	for action in ACTION_LAYOUT:
		var radius := _radius_for(action)
		var distance := point.distance_to(_center_for(action))
		if distance <= radius * 1.16 and distance < nearest:
			selected = action
			nearest = distance
	return selected


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed:
			var action := _action_at(touch.position)
			if action != &"":
				finger_actions[touch.index] = action
				_press_action(action)
				get_viewport().set_input_as_handled()
		else:
			if finger_actions.has(touch.index):
				_release_action(finger_actions[touch.index])
				finger_actions.erase(touch.index)
				get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag:
		var drag := event as InputEventScreenDrag
		if finger_actions.has(drag.index):
			# Capture through drags, so sliding off a button never sticks the input.
			get_viewport().set_input_as_handled()


func _press_action(action: StringName) -> void:
	var count := int(touch_counts.get(action, 0))
	touch_counts[action] = count + 1
	if count == 0:
		Input.action_press(action)
	queue_redraw()


func _release_action(action: StringName) -> void:
	var count := maxi(0, int(touch_counts.get(action, 0)) - 1)
	touch_counts[action] = count
	if count == 0:
		Input.action_release(action)
	queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED:
		_release_all_fingers()


func _release_all_fingers() -> void:
	for action in touch_counts:
		Input.action_release(action)
	touch_counts.clear()
	finger_actions.clear()
	if running_touch:
		Input.action_release(&"run")
	running_touch = false
	run_hold_time = 0.0
	for action in [
		&"attack",
		&"jump",
		&"special",
		&"dash",
		&"ability_blast",
		&"ability_wave",
		&"ability_clone",
		&"ability_ultimate"
	]:
		Input.action_release(action)
	queue_redraw()


func _exit_tree() -> void:
	_release_all_fingers()
