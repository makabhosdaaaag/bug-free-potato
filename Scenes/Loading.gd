extends Control


func _ready() -> void:
	var bg := ColorRect.new()
	bg.color = Color("080e24")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var title := Label.new()
	title.text = "NEON RONIN"
	title.add_theme_font_size_override("font_size", 54)
	title.add_theme_color_override("font_color", Color("67eaff"))
	title.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	title.position = Vector2(-220, -75)
	title.size = Vector2(440, 75)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(title)
	var loading := Label.new()
	loading.text = "INITIALIZING ARENA"
	loading.add_theme_font_size_override("font_size", 17)
	loading.add_theme_color_override("font_color", Color("b9d4e7"))
	loading.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	loading.position = Vector2(-160, 18)
	loading.size = Vector2(320, 36)
	loading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(loading)
	await get_tree().create_timer(0.65).timeout
	get_tree().change_scene_to_file("res://Scenes/MainMenu.tscn")
