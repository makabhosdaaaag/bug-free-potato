extends Control

const CYAN := Color("66eaff")
const MUTED := Color("adc4d9")


func _ready() -> void:
	AudioManager.return_to_game = false
	AudioManager.play_music("menu")
	AudioManager.play_sfx("menu")
	var background := ColorRect.new()
	background.color = Color("070b19")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	var glow := ColorRect.new()
	glow.color = Color(0.02, 0.22, 0.36, 0.28)
	glow.anchor_left = 0.0
	glow.anchor_top = 0.55
	glow.anchor_right = 1.0
	glow.anchor_bottom = 1.0
	add_child(glow)
	var frame := Panel.new()
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.offset_left = 28
	frame.offset_top = 24
	frame.offset_right = -28
	frame.offset_bottom = -24
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.02, 0.05, 0.12, 0.12)
	style.border_color = Color(0.2, 0.72, 0.9, 0.22)
	style.set_border_width_all(1)
	style.set_corner_radius_all(24)
	frame.add_theme_stylebox_override("panel", style)
	add_child(frame)
	var eyebrow := _label("OFFLINE ARENA ACTION  /  SEASON 01", 15, Color("8ba9bf"))
	eyebrow.position = Vector2(88, 92)
	add_child(eyebrow)
	var title := _label("NEON\nRONIN", 86, CYAN)
	title.position = Vector2(82, 148)
	title.size = Vector2(510, 215)
	title.add_theme_color_override("font_shadow_color", Color(0.0, 0.75, 1.0, 0.3))
	title.add_theme_constant_override("shadow_offset_x", 0)
	title.add_theme_constant_override("shadow_offset_y", 4)
	add_child(title)
	var subtitle := _label("SURVIVE THE CIRCUIT. BECOME THE LEGEND.", 18, MUTED)
	subtitle.position = Vector2(91, 390)
	subtitle.size = Vector2(540, 32)
	add_child(subtitle)
	var stats := _label(
		(
			"BEST SCORE  %06d     •     CIRCUITS CLEARED  %02d/10"
			% [SaveSystem.best_score, SaveSystem.completed_levels.size()]
		),
		15,
		Color("ffe679")
	)
	stats.position = Vector2(91, 454)
	stats.size = Vector2(550, 30)
	add_child(stats)
	var wallet := _label(
		"¢  %d     ◆  %d" % [SaveSystem.coins, SaveSystem.gems], 17, Color("c8d8e8")
	)
	wallet.position = Vector2(91, 500)
	add_child(wallet)
	var buttons := [
		["PLAY", "Launch the next unlocked circuit", "play"],
		["LEVEL SELECT", "Choose a completed or unlocked level", "levels"],
		["CUSTOMIZE", "Skins, effects and animation themes", "shop"],
		["UPGRADE SHOP", "Improve your permanent combat stats", "shop"],
		["SETTINGS", "Music and sound effect volume", "settings"],
		["ABOUT", "Game information and controls", "about"]
	]
	for index in range(buttons.size()):
		var row: Array = buttons[index]
		var column := index / 3
		var row_index := index % 3
		var position := Vector2(690 + column * 260, 170 + row_index * 133)
		var button := _menu_button(String(row[0]), String(row[1]), position)
		button.pressed.connect(_navigate.bind(String(row[2])))
		add_child(button)
	var version := _label("NEON RONIN  •  OFFLINE READY", 12, Color("658098"))
	version.position = Vector2(92, 630)
	add_child(version)


func _navigate(destination: String) -> void:
	AudioManager.play_sfx("click")
	match destination:
		"play":
			SaveSystem.selected_level = SaveSystem.unlocked_level
			get_tree().change_scene_to_file("res://Scenes/Game.tscn")
		"levels":
			get_tree().change_scene_to_file("res://Scenes/LevelSelect.tscn")
		"shop":
			get_tree().change_scene_to_file("res://Scenes/Shop.tscn")
		"settings":
			get_tree().change_scene_to_file("res://Scenes/Settings.tscn")
		"about":
			get_tree().change_scene_to_file("res://Scenes/About.tscn")


func _menu_button(title: String, caption: String, position: Vector2) -> Button:
	var button := Button.new()
	button.text = "%s\n%s" % [title, caption]
	button.position = position
	button.size = Vector2(235, 104)
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.add_theme_font_size_override("font_size", 19)
	button.add_theme_color_override("font_color", Color.WHITE)
	button.add_theme_color_override("font_hover_color", CYAN)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.035, 0.11, 0.19, 0.94)
	normal.border_color = Color(0.16, 0.53, 0.7, 0.75)
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(15)
	normal.content_margin_left = 16
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.06, 0.19, 0.3, 0.98)
	hover.border_color = CYAN
	hover.set_border_width_all(2)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", hover)
	return button


func _label(text: String, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	return label
