extends Control

const LEVEL_CATALOG = preload("res://Resources/LevelCatalog.gd")


func _ready() -> void:
	var bg := ColorRect.new()
	bg.color = Color("080e24")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var title := _label("SELECT YOUR CIRCUIT", 42, Color("67eaff"))
	title.position = Vector2(70, 38)
	add_child(title)
	var wallet := _label(
		"CREDITS  %d     SHARDS  %d" % [SaveSystem.coins, SaveSystem.gems], 20, Color("ffe679")
	)
	wallet.position = Vector2(780, 50)
	wallet.size = Vector2(420, 34)
	wallet.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(wallet)
	for index in range(LEVEL_CATALOG.level_count()):
		var number := index + 1
		var data: Dictionary = LEVEL_CATALOG.get_level(number)
		var unlocked := SaveSystem.is_level_unlocked(number)
		var completed := bool(SaveSystem.completed_levels.get(str(number), false))
		var button := Button.new()
		var column := index % 5
		var row := index / 5
		button.position = Vector2(72 + column * 232, 155 + row * 205)
		button.size = Vector2(205, 155)
		button.disabled = not unlocked
		var state := "CLEARED" if completed else ("AVAILABLE" if unlocked else "LOCKED")
		button.text = "LEVEL %02d\n%s\n%s" % [number, data["name"], state]
		button.add_theme_font_size_override("font_size", 18)
		button.add_theme_color_override("font_color", Color.WHITE if unlocked else Color("8390a9"))
		button.add_theme_stylebox_override("normal", _card_style(unlocked, completed))
		button.add_theme_stylebox_override("hover", _card_style(unlocked, completed))
		button.add_theme_stylebox_override("pressed", _card_style(unlocked, completed))
		button.pressed.connect(_select_level.bind(number))
		add_child(button)
	var back := Button.new()
	back.text = "BACK TO MENU"
	back.position = Vector2(70, 610)
	back.size = Vector2(200, 58)
	back.pressed.connect(func(): get_tree().change_scene_to_file("res://Scenes/MainMenu.tscn"))
	add_child(back)
	var note := _label(
		"Complete levels to unlock the next. Bosses guard levels 3, 6, 9 and 10.",
		16,
		Color("b9d4e7")
	)
	note.position = Vector2(330, 620)
	note.size = Vector2(570, 40)
	add_child(note)
	var shop := Button.new()
	shop.text = "SHOP / CUSTOMIZE"
	shop.position = Vector2(965, 610)
	shop.size = Vector2(245, 55)
	shop.pressed.connect(func(): get_tree().change_scene_to_file("res://Scenes/Shop.tscn"))
	add_child(shop)


func _select_level(number: int) -> void:
	if not SaveSystem.select_level(number):
		return
	get_tree().change_scene_to_file("res://Scenes/Game.tscn")


func _label(text: String, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	return label


func _card_style(unlocked: bool, completed: bool) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.07, 0.16, 0.26, 0.96) if unlocked else Color(0.055, 0.07, 0.12, 0.94)
	style.border_color = (
		Color("ffe679") if completed else (Color("59dfff") if unlocked else Color("354052"))
	)
	style.set_border_width_all(2)
	style.set_corner_radius_all(14)
	return style
