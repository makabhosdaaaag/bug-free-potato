extends Control

const CATALOG = preload("res://Resources/CustomizationCatalog.gd")
const UPGRADE_ROWS := [
	["max_health", "+18 maximum HP per rank"],
	["movement_speed", "+3.5% walk and run speed"],
	["energy_capacity", "+15 maximum energy"],
	["attack_damage", "+12% basic combo damage"],
	["ability_power", "+10% special ability power"],
	["energy_regen", "+0.45 energy regenerated / sec"]
]
var content: Control
var wallet_label: Label
var status_label: Label


func _ready() -> void:
	var background := ColorRect.new()
	background.color = Color("080e24")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	var title := _label("RONIN ARMORY", 38, Color("65eaff"))
	title.position = Vector2(45, 28)
	add_child(title)
	wallet_label = _label("", 20, Color("ffe679"))
	wallet_label.position = Vector2(710, 38)
	wallet_label.size = Vector2(330, 35)
	add_child(wallet_label)
	var achievements := _button("ACHIEVEMENTS", Vector2(1050, 32), Vector2(180, 48))
	achievements.pressed.connect(
		func(): get_tree().change_scene_to_file("res://Scenes/Achievements.tscn")
	)
	add_child(achievements)
	content = Control.new()
	content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(content)
	status_label = _label("", 16, Color("ff8a9b"))
	status_label.position = Vector2(360, 635)
	status_label.size = Vector2(640, 28)
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(status_label)
	var back := _button("BACK TO LEVELS", Vector2(45, 625), Vector2(240, 55))
	back.pressed.connect(func(): get_tree().change_scene_to_file("res://Scenes/LevelSelect.tscn"))
	add_child(back)
	_refresh()


func _refresh() -> void:
	for child in content.get_children():
		child.free()
	wallet_label.text = "COINS  %d      GEMS  %d" % [SaveSystem.coins, SaveSystem.gems]
	var upgrade_title := _label("PERMANENT UPGRADES", 23, Color("b9d4e7"))
	upgrade_title.position = Vector2(48, 104)
	content.add_child(upgrade_title)
	for index in range(UPGRADE_ROWS.size()):
		var row_data: Array = UPGRADE_ROWS[index]
		var upgrade_id := StringName(row_data[0])
		var level := SaveSystem.get_upgrade_level(upgrade_id)
		var y := 148.0 + float(index) * 70.0
		var panel := ColorRect.new()
		panel.color = Color(0.05, 0.12, 0.21, 0.95)
		panel.position = Vector2(45, y)
		panel.size = Vector2(565, 61)
		content.add_child(panel)
		var name := String(CATALOG.UPGRADE_NAMES[String(upgrade_id)])
		var label := _label(
			"%s   LV %d/%d" % [name, level, SaveSystem.MAX_UPGRADE_LEVEL], 16, Color.WHITE
		)
		label.position = Vector2(58, y + 7)
		label.size = Vector2(335, 24)
		content.add_child(label)
		var detail := _label(String(row_data[1]), 12, Color("a9bfd1"))
		detail.position = Vector2(58, y + 34)
		detail.size = Vector2(335, 20)
		content.add_child(detail)
		var cost := SaveSystem.get_upgrade_cost(upgrade_id)
		var buy := _button(
			"MAXED" if level >= SaveSystem.MAX_UPGRADE_LEVEL else "UPGRADE  %d¢" % cost,
			Vector2(410, y + 13),
			Vector2(185, 38)
		)
		buy.disabled = level >= SaveSystem.MAX_UPGRADE_LEVEL
		buy.pressed.connect(_buy_upgrade.bind(upgrade_id))
		content.add_child(buy)

	var skins_title := _label("STICKMAN SKINS", 23, Color("b9d4e7"))
	skins_title.position = Vector2(660, 104)
	content.add_child(skins_title)
	var skin_ids := ["ronin", "chromatic", "solar", "jade"]
	for index in range(skin_ids.size()):
		var item_id: String = skin_ids[index]
		var data: Dictionary = CATALOG.SKINS[item_id]
		var x := 660.0 + float(index % 2) * 280.0
		var y := 148.0 + float(index / 2) * 91.0
		var owned := SaveSystem.is_item_owned("skins", item_id)
		var equipped := SaveSystem.get_equipped("skin") == StringName(item_id)
		content.add_child(
			_item_button(
				item_id,
				String(data["name"]),
				"skins",
				x,
				y,
				Vector2(260, 78),
				owned,
				equipped,
				data
			)
		)

	var effects_title := _label("VISUAL EFFECTS", 21, Color("b9d4e7"))
	effects_title.position = Vector2(660, 355)
	content.add_child(effects_title)
	var effect_ids := ["none", "ember", "prism", "verdant"]
	for index in range(effect_ids.size()):
		var item_id: String = effect_ids[index]
		var data: Dictionary = CATALOG.EFFECTS[item_id]
		var x := 660.0 + float(index) * 140.0
		var owned := SaveSystem.is_item_owned("effects", item_id)
		var equipped := SaveSystem.get_equipped("effect") == StringName(item_id)
		content.add_child(
			_item_button(
				item_id,
				String(data["name"]),
				"effects",
				x,
				390.0,
				Vector2(130, 82),
				owned,
				equipped,
				data
			)
		)

	var animation_title := _label("ANIMATION THEMES", 21, Color("b9d4e7"))
	animation_title.position = Vector2(660, 495)
	content.add_child(animation_title)
	var animation_ids := ["classic", "pulse", "afterimage"]
	for index in range(animation_ids.size()):
		var item_id: String = animation_ids[index]
		var data: Dictionary = CATALOG.ANIMATIONS[item_id]
		var x := 660.0 + float(index) * 185.0
		var owned := SaveSystem.is_item_owned("animations", item_id)
		var equipped := SaveSystem.get_equipped("animation") == StringName(item_id)
		content.add_child(
			_item_button(
				item_id,
				String(data["name"]),
				"animations",
				x,
				530.0,
				Vector2(170, 78),
				owned,
				equipped,
				data
			)
		)


func _item_button(
	item_id: String,
	title: String,
	category: String,
	x: float,
	y: float,
	dimensions: Vector2,
	owned: bool,
	equipped: bool,
	data: Dictionary
) -> Button:
	var currency := "¢" if data["currency"] == "coins" else "◆"
	var state := (
		"EQUIPPED"
		if equipped
		else ("EQUIP" if owned else "BUY  %d%s" % [int(data["price"]), currency])
	)
	var affordability := SaveSystem.get_item_cost(category, item_id)
	if not owned and not equipped:
		state = (
			"BUY  %d%s" % [int(data["price"]), currency]
			if affordability["affordable"]
			else "LOCKED  %d%s" % [int(data["price"]), currency]
		)
	var button := _button("%s\n%s" % [title, state], Vector2(x, y), dimensions)
	button.add_theme_font_size_override("font_size", 13)
	button.add_theme_color_override(
		"font_color", data.get("color", data.get("accent", Color.WHITE))
	)
	button.disabled = equipped
	button.pressed.connect(_buy_item.bind(category, item_id))
	return button


func _buy_upgrade(upgrade_id: StringName) -> void:
	if not SaveSystem.purchase_upgrade(upgrade_id):
		status_label.text = "NOT ENOUGH COINS — earn currency from fights and clears"
		return
	status_label.text = "UPGRADE PURCHASED — applies at the start of your next run"
	_refresh()


func _buy_item(category: String, item_id: String) -> void:
	if not SaveSystem.purchase_or_equip_item(category, item_id):
		status_label.text = "NOT ENOUGH CURRENCY"
		return
	status_label.text = "CUSTOMIZATION SAVED"
	_refresh()


func _label(text: String, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	return label


func _button(text: String, position: Vector2, dimensions: Vector2) -> Button:
	var button := Button.new()
	button.text = text
	button.position = position
	button.size = dimensions
	button.add_theme_font_size_override("font_size", 14)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.09, 0.23, 0.35, 0.98)
	style.border_color = Color("4bdcf6")
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	button.add_theme_stylebox_override("normal", style)
	button.add_theme_stylebox_override("hover", style)
	button.add_theme_stylebox_override("pressed", style)
	return button
