extends Control


func _ready() -> void:
	var bg := ColorRect.new()
	bg.color = Color("080e24")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var title := Label.new()
	title.text = "NEON RONIN"
	title.position = Vector2(80, 70)
	title.add_theme_font_size_override("font_size", 48)
	title.add_theme_color_override("font_color", Color("65eaff"))
	add_child(title)
	var description := Label.new()
	description.text = (
		"An original offline arena action game.\n\nFight through ten handcrafted circuits, "
		+ "master five abilities, and customize a neon-lit ronin with earned rewards."
		+ "\n\nDesigned for landscape Android play.\nBuilt with Godot 4."
	)
	description.position = Vector2(85, 170)
	description.size = Vector2(780, 340)
	description.add_theme_font_size_override("font_size", 25)
	description.add_theme_color_override("font_color", Color("bfd6e8"))
	add_child(description)
	var back := Button.new()
	back.text = "BACK TO MENU"
	back.position = Vector2(80, 590)
	back.size = Vector2(230, 58)
	back.pressed.connect(func(): get_tree().change_scene_to_file("res://Scenes/MainMenu.tscn"))
	add_child(back)
