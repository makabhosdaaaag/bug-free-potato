class_name TouchButton
extends Button

@export var action_name: StringName


func _ready() -> void:
	button_down.connect(_press_action)
	button_up.connect(_release_action)
	focus_mode = Control.FOCUS_NONE


func _press_action() -> void:
	if action_name != &"":
		Input.action_press(action_name)


func _release_action() -> void:
	if action_name != &"":
		Input.action_release(action_name)


func _exit_tree() -> void:
	if action_name != &"" and Input.is_action_pressed(action_name):
		Input.action_release(action_name)
