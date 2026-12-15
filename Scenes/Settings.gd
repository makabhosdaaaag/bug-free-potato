extends Control

var music_slider: HSlider
var sfx_slider: HSlider
var music_value: Label
var sfx_value: Label


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var bg := ColorRect.new()
	bg.color = Color("080e24")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var title := _label("AUDIO & SETTINGS", 38, Color("65eaff"))
	title.position = Vector2(80, 65)
	add_child(title)
	var card := PanelContainer.new()
	card.position = Vector2(260, 175)
	card.size = Vector2(760, 350)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.035, 0.075, 0.14, 0.96)
	panel_style.border_color = Color("347f9c")
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(18)
	card.add_theme_stylebox_override("panel", panel_style)
	add_child(card)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 30)
	list.add_theme_constant_override("margin_left", 32)
	list.add_theme_constant_override("margin_right", 32)
	list.add_theme_constant_override("margin_top", 35)
	card.add_child(list)
	music_slider = _add_slider(list, "MUSIC VOLUME", AudioManager.music_volume, true)
	sfx_slider = _add_slider(list, "SOUND EFFECTS", AudioManager.sfx_volume, false)
	var info := _label(
		"Offline audio is synthesized in-game. Changes save automatically.", 16, Color("b9d4e7")
	)
	list.add_child(info)
	var back := _button("BACK", Vector2(80, 600), Vector2(190, 58))
	back.pressed.connect(_back)
	add_child(back)
	var test := _button("TEST SOUND", Vector2(1010, 600), Vector2(220, 58))
	test.pressed.connect(func(): AudioManager.play_sfx("click"))
	add_child(test)


func _add_slider(parent: VBoxContainer, caption: String, initial: float, is_music: bool) -> HSlider:
	var row := VBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var line := HBoxContainer.new()
	var label := _label(caption, 18, Color.WHITE)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(label)
	var amount := _label("%d%%" % roundi(initial * 100.0), 18, Color("ffe679"))
	amount.custom_minimum_size.x = 65
	amount.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	line.add_child(amount)
	row.add_child(line)
	var slider := HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.01
	slider.value = initial
	row.add_child(slider)
	parent.add_child(row)
	slider.value_changed.connect(
		func(value: float):
			amount.text = "%d%%" % roundi(value * 100.0)
			if is_music:
				AudioManager.set_music_volume(value)
			else:
				AudioManager.set_sfx_volume(value)
			SaveSystem.music_volume = AudioManager.music_volume
			SaveSystem.sfx_volume = AudioManager.sfx_volume
			SaveSystem.save_data()
	)
	return slider


func _back() -> void:
	if AudioManager.return_to_game:
		AudioManager.return_to_game = false
		get_tree().paused = false
		get_tree().change_scene_to_file("res://Scenes/Game.tscn")
	else:
		get_tree().change_scene_to_file("res://Scenes/MainMenu.tscn")


func _label(text: String, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	return label


func _button(text: String, pos: Vector2, dimensions: Vector2) -> Button:
	var button := Button.new()
	button.text = text
	button.position = pos
	button.size = dimensions
	button.add_theme_font_size_override("font_size", 20)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.22, 0.34, 0.97)
	style.border_color = Color("59dfff")
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	button.add_theme_stylebox_override("normal", style)
	button.add_theme_stylebox_override("hover", style)
	return button
