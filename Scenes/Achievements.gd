extends Control

const ACHIEVEMENTS := [
	["first_blood", "First Blood", "Defeat your first enemy", 25, 1],
	["combo_artist", "Combo Artist", "Land the final strike of a three-hit combo", 45, 1],
	["shadow_hunter", "Shadow Hunter", "Defeat 25 enemies", 100, 2],
	["first_boss", "Giant Slayer", "Defeat your first named boss", 75, 2],
	["first_level", "Circuit Runner", "Clear the first level", 45, 1],
	["first_clear", "New Horizon", "Clear any level for the first time", 60, 1],
	["arena_legend", "Arena Legend", "Defeat 100 enemies", 250, 5],
	["circuit_master", "Circuit Master", "Clear all ten levels", 300, 8]
]


func _ready() -> void:
	var background := ColorRect.new()
	background.color = Color("080e24")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	var title := _label("ACHIEVEMENTS", 40, Color("65eaff"))
	title.position = Vector2(64, 38)
	add_child(title)
	var wallet := _label(
		"COINS %d    GEMS %d" % [SaveSystem.coins, SaveSystem.gems], 20, Color("ffe679")
	)
	wallet.position = Vector2(830, 48)
	add_child(wallet)
	for index in range(ACHIEVEMENTS.size()):
		var item: Array = ACHIEVEMENTS[index]
		var column := index % 2
		var row := index / 2
		var card := ColorRect.new()
		card.color = Color(0.07, 0.16, 0.26, 0.94)
		card.position = Vector2(75 + column * 585, 130 + row * 112)
		card.size = Vector2(540, 92)
		add_child(card)
		var claimed := bool(SaveSystem.achievements.get(item[0], false))
		var name := _label(
			"%s   %s" % ["✓" if claimed else "◇", item[1]],
			19,
			Color("b5fbff") if claimed else Color.WHITE
		)
		name.position = card.position + Vector2(18, 10)
		add_child(name)
		var details := _label(
			"%s   •   Reward: %d coins, %d gems" % [item[2], item[3], item[4]], 14, Color("b9d4e7")
		)
		details.position = card.position + Vector2(18, 45)
		add_child(details)
	var back := Button.new()
	back.text = "BACK TO SHOP"
	back.position = Vector2(70, 610)
	back.size = Vector2(220, 58)
	back.pressed.connect(func(): get_tree().change_scene_to_file("res://Scenes/Shop.tscn"))
	add_child(back)


func _label(text: String, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	return label
