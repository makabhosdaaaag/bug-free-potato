extends Node2D

const PLAYER_SCRIPT = preload("res://Player/Player.gd")
const ENEMY_CLASSES := [
	preload("res://Enemies/BasicShadow.gd"),
	preload("res://Enemies/FastShadow.gd"),
	preload("res://Enemies/HeavyShadow.gd"),
	preload("res://Enemies/RangedEnergy.gd"),
	preload("res://Enemies/EliteShadow.gd")
]
const PLATFORM_SCRIPT = preload("res://Maps/ArenaPlatform.gd")
const LEVEL_CATALOG = preload("res://Resources/LevelCatalog.gd")
const BOSS_SCRIPTS := {
	"neon_warden": preload("res://Bosses/NeonWarden.gd"),
	"rift_behemoth": preload("res://Bosses/RiftBehemoth.gd"),
	"eclipse_sovereign": preload("res://Bosses/EclipseSovereign.gd")
}
const WAVE_BREAK_DURATION := 4.0
var player: RoninPlayer
var level_number := 1
var level_data: Dictionary = {}
var level_wave_count := 0
var current_wave_enemies := 0
var boss_spawned := false
var rewards_paid := false
var score := 0
var wave := 0
var spawn_timer := 0.8
var remaining := 0
var wave_break_timer := -1.0
var ended := false
var paused := false
var ui: CanvasLayer
var status_label: Label
var score_label: Label
var currency_label: Label
var health_bar: ProgressBar
var energy_bar: ProgressBar
var combo_label: Label
var wave_label: Label
var enemies_left_label: Label
var boss_panel: ColorRect
var boss_name_label: Label
var boss_health_bar: ProgressBar
var boss_phase_label: Label
var mobile_controls: MobileControls
var pause_controls: Array[Control] = []
var spawned_this_wave := 0


func _notification(what: int) -> void:
	if (
		what == NOTIFICATION_APPLICATION_PAUSED
		and not paused
		and not ended
		and is_instance_valid(mobile_controls)
	):
		_toggle_pause()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	AudioManager.return_to_game = false
	AudioManager.play_music("game")
	level_number = SaveSystem.selected_level
	if not SaveSystem.is_level_unlocked(level_number):
		get_tree().change_scene_to_file("res://Scenes/LevelSelect.tscn")
		return
	level_data = LEVEL_CATALOG.get_level(level_number)
	level_wave_count = level_data.get("enemy_count", []).size()
	var backdrop := preload("res://Maps/ArenaBackdrop.gd").new()
	backdrop.name = "ArenaBackdrop"
	backdrop.z_index = -10
	add_child(backdrop)
	_build_world()
	_build_ui()
	SaveSystem.wallet_changed.connect(_on_wallet_changed)
	SaveSystem.achievement_unlocked.connect(_on_achievement_unlocked)
	_on_wallet_changed(SaveSystem.coins, SaveSystem.gems)
	start_wave()


func _build_world() -> void:
	var floor := PLATFORM_SCRIPT.new()
	floor.name = "Ground"
	floor.platform_size = Vector2(1280, 70)
	floor.top_surface = false
	floor.position = Vector2(640, 665)
	add_child(floor)
	for platform_data in [Vector3(330, 535, 230), Vector3(950, 535, 230)]:
		var platform := PLATFORM_SCRIPT.new()
		platform.platform_size = Vector2(platform_data.z, 24)
		platform.top_surface = true
		platform.position = Vector2(platform_data.x, platform_data.y)
		add_child(platform)
	player = PLAYER_SCRIPT.new()
	player.position = Vector2(640, 632)
	player.health_changed.connect(_on_health_changed)
	player.energy_changed.connect(_on_energy_changed)
	player.hit_landed.connect(_on_hit_landed)
	player.ability_failed.connect(_on_ability_failed)
	player.defeated.connect(_on_player_defeated)
	add_child(player)


func _build_ui() -> void:
	ui = CanvasLayer.new()
	add_child(ui)
	var panel := ColorRect.new()
	panel.color = Color(0.015, 0.025, 0.07, 0.8)
	panel.size = Vector2(1280, 94)
	ui.add_child(panel)
	var title := _label("NEON RONIN", 29, Color("65eaff"))
	title.position = Vector2(28, 17)
	ui.add_child(title)
	score_label = _label("SCORE  0", 22, Color.WHITE)
	score_label.position = Vector2(285, 18)
	ui.add_child(score_label)
	currency_label = _label("¢ 0   ◆ 0", 15, Color("ffe679"))
	currency_label.position = Vector2(285, 54)
	ui.add_child(currency_label)
	health_bar = ProgressBar.new()
	health_bar.position = Vector2(925, 30)
	health_bar.size = Vector2(255, 26)
	health_bar.max_value = 100
	health_bar.value = 100
	health_bar.show_percentage = false
	ui.add_child(health_bar)
	energy_bar = ProgressBar.new()
	energy_bar.position = Vector2(925, 63)
	energy_bar.size = Vector2(255, 12)
	energy_bar.max_value = 100
	energy_bar.value = 100
	energy_bar.show_percentage = false
	ui.add_child(energy_bar)
	var hp := _label("VITALS", 16, Color("b8d2e8"))
	hp.position = Vector2(845, 32)
	ui.add_child(hp)
	var energy_text := _label("ENERGY", 12, Color("63e9ff"))
	energy_text.position = Vector2(845, 60)
	ui.add_child(energy_text)
	wave_label = _label("WAVE 00", 18, Color("65eaff"))
	wave_label.position = Vector2(510, 12)
	wave_label.size = Vector2(150, 28)
	ui.add_child(wave_label)
	enemies_left_label = _label("ENEMIES LEFT 0", 15, Color("d5e7f2"))
	enemies_left_label.position = Vector2(510, 49)
	enemies_left_label.size = Vector2(180, 24)
	ui.add_child(enemies_left_label)
	combo_label = _label("", 18, Color("ffe679"))
	combo_label.position = Vector2(700, 34)
	combo_label.size = Vector2(150, 30)
	combo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ui.add_child(combo_label)
	status_label = _label("", 26, Color("ffe679"))
	status_label.position = Vector2(390, 103)
	status_label.size = Vector2(500, 48)
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ui.add_child(status_label)
	var pause_btn := _button("Ⅱ", Vector2(1195, 19), Vector2(55, 55))
	pause_btn.pressed.connect(_toggle_pause)
	ui.add_child(pause_btn)
	mobile_controls = preload("res://UI/MobileControls.gd").new()
	mobile_controls.name = "MobileControls"
	mobile_controls.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mobile_controls.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(mobile_controls)
	player.cooldown_started.connect(mobile_controls.set_cooldown)
	boss_panel = ColorRect.new()
	boss_panel.color = Color(0.025, 0.04, 0.1, 0.9)
	boss_panel.position = Vector2(420, 158)
	boss_panel.size = Vector2(440, 58)
	boss_panel.visible = false
	ui.add_child(boss_panel)
	boss_name_label = _label("BOSS", 17, Color("ff70d7"))
	boss_name_label.position = Vector2(436, 162)
	boss_name_label.size = Vector2(300, 25)
	boss_name_label.visible = false
	ui.add_child(boss_name_label)
	boss_phase_label = _label("PHASE 1", 14, Color("cbb5ff"))
	boss_phase_label.position = Vector2(752, 163)
	boss_phase_label.size = Vector2(95, 22)
	boss_phase_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	boss_phase_label.visible = false
	ui.add_child(boss_phase_label)
	boss_health_bar = ProgressBar.new()
	boss_health_bar.position = Vector2(16, 32)
	boss_health_bar.size = Vector2(408, 16)
	boss_health_bar.max_value = 100
	boss_health_bar.show_percentage = false
	boss_panel.add_child(boss_health_bar)


func _label(text: String, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	return label


func _button(text: String, pos: Vector2, dimensions: Vector2) -> TouchButton:
	var button := TouchButton.new()
	button.text = text
	button.position = pos
	button.size = dimensions
	button.action_name = &""
	button.add_theme_font_size_override("font_size", 25)
	button.add_theme_color_override("font_color", Color.WHITE)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.12, 0.27, 0.43, 0.78)
	style.border_color = Color("59dfff")
	style.set_border_width_all(2)
	style.set_corner_radius_all(18)
	button.add_theme_stylebox_override("normal", style)
	button.add_theme_stylebox_override("pressed", style)
	return button


func start_wave() -> void:
	wave += 1
	wave_break_timer = -1.0
	(get_node("ArenaBackdrop") as ArenaBackdrop).set_theme(int(level_data.get("theme", 0)))
	current_wave_enemies = int(level_data["enemy_count"][wave - 1])
	var boss_id := LEVEL_CATALOG.boss_for_level(level_number)
	var is_boss_wave := wave == level_wave_count and boss_id != &""
	remaining = current_wave_enemies + (1 if is_boss_wave else 0)
	spawned_this_wave = 0
	boss_spawned = false
	wave_label.text = "LEVEL %02d  •  WAVE %d/%d" % [level_number, wave, level_wave_count]
	status_label.text = "BOSS INCOMING" if is_boss_wave else "WAVE %d  •  INCOMING" % wave
	spawn_timer = 0.65
	_update_enemy_count()


func _process(delta: float) -> void:
	if ended or paused:
		return
	if remaining > 0:
		spawn_timer -= delta
		if spawn_timer <= 0.0:
			spawn_enemy()
			remaining -= 1
			spawn_timer = maxf(0.42, 0.82 - wave * 0.018)
			_update_enemy_count()
	elif (
		get_tree().get_nodes_in_group("enemies").is_empty()
		and get_tree().get_nodes_in_group("bosses").is_empty()
	):
		if wave >= level_wave_count:
			_complete_level()
		elif wave_break_timer < 0.0:
			wave_break_timer = WAVE_BREAK_DURATION
			status_label.text = "WAVE CLEARED  •  BREAK"
		else:
			wave_break_timer = maxf(0.0, wave_break_timer - delta)
			status_label.text = "NEXT WAVE IN  %.1f" % wave_break_timer
			if wave_break_timer <= 0.0:
				start_wave()
	_update_enemy_count()


func _update_enemy_count() -> void:
	if not is_instance_valid(enemies_left_label):
		return
	var alive := 0
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(enemy):
			alive += 1
	enemies_left_label.text = "ENEMIES LEFT  %d" % (alive + remaining)


func _spawn_position(index: int) -> Vector2:
	var lane := index / 2
	var left_side := index % 2 == 0
	var x := 88.0 + float(lane) * 72.0 if left_side else 1192.0 - float(lane) * 72.0
	if absf(x - player.global_position.x) < 185.0:
		x = 1185.0 - float(lane) * 66.0 if left_side else 95.0 + float(lane) * 66.0
	return Vector2(clampf(x, 55.0, 1225.0), 632.0)


func spawn_enemy() -> void:
	var boss_id := LEVEL_CATALOG.boss_for_level(level_number)
	var is_boss_wave := wave == level_wave_count and boss_id != &""
	if is_boss_wave and not boss_spawned:
		_spawn_boss(boss_id)
		boss_spawned = true
		spawned_this_wave += 1
		return
	var class_index := (level_number + wave + spawned_this_wave - 2) % ENEMY_CLASSES.size()
	var enemy: ArenaGrunt = ENEMY_CLASSES[class_index].new()
	enemy.difficulty_level = level_number + wave - 1
	enemy.position = _spawn_position(spawned_this_wave)
	spawned_this_wave += 1
	enemy.defeated.connect(_on_enemy_defeated)
	add_child(enemy)


func _spawn_boss(boss_id: StringName) -> void:
	AudioManager.play_music("boss")
	AudioManager.play_sfx("boss")
	var boss_script: Script = BOSS_SCRIPTS.get(String(boss_id))
	if boss_script == null:
		push_error("Boss id is missing from the boss registry: %s" % boss_id)
		return
	var boss: ArenaBoss = boss_script.new()
	boss.difficulty_level = level_number + wave - 1
	boss.position = Vector2(90.0 if player.global_position.x > 640.0 else 1190.0, 632.0)
	boss.defeated.connect(_on_enemy_defeated)
	boss.boss_health_changed.connect(_on_boss_health_changed)
	boss.phase_changed.connect(_on_boss_phase_changed)
	boss.boss_defeated.connect(_on_boss_defeated)
	boss_spawned = true
	add_child(boss)
	boss_panel.visible = true
	boss_name_label.visible = true
	boss_phase_label.visible = true
	boss_name_label.text = boss.boss_name
	boss_phase_label.text = "PHASE 1"
	status_label.text = "%s  •  ENTERS THE ARENA" % boss.boss_name


func _on_enemy_defeated(points: int) -> void:
	score += points
	score_label.text = "SCORE  %d" % score


func _on_boss_health_changed(current: int, maximum: int, phase: int) -> void:
	boss_health_bar.max_value = maximum
	boss_health_bar.value = current
	boss_phase_label.text = "PHASE %d" % phase


func _on_boss_phase_changed(phase: int) -> void:
	boss_phase_label.text = "PHASE %d" % phase
	status_label.text = "BOSS PHASE %d" % phase


func _on_boss_defeated(_boss_id: StringName) -> void:
	AudioManager.play_music("game")
	boss_panel.visible = false
	boss_name_label.visible = false
	boss_phase_label.visible = false
	status_label.text = "BOSS DEFEATED"


func _complete_level() -> void:
	if ended:
		return
	ended = true
	AudioManager.play_sfx("victory")
	player.set_physics_process(false)
	player.play_visual_state("victory")
	boss_panel.visible = false
	var first_clear := not bool(SaveSystem.completed_levels.get(str(level_number), false))
	var coin_reward := 90 + level_number * 35 if first_clear else 0
	var gem_reward := 1 + int(floor(float(level_number) / 3.0)) if first_clear else 0
	var coins_before := SaveSystem.coins
	var gems_before := SaveSystem.gems
	SaveSystem.complete_level(level_number, coin_reward, gem_reward)
	coin_reward = SaveSystem.coins - coins_before
	gem_reward = SaveSystem.gems - gems_before
	status_label.text = "LEVEL %02d COMPLETE" % level_number
	var panel := ColorRect.new()
	panel.color = Color(0.025, 0.04, 0.1, 0.97)
	panel.position = Vector2(345, 225)
	panel.size = Vector2(590, 300)
	ui.add_child(panel)
	var title := _label(level_data["name"], 32, Color("65eaff"))
	title.position = Vector2(405, 250)
	title.size = Vector2(470, 46)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ui.add_child(title)
	var reward_text := "REWARDS   +%d CREDITS     +%d SHARDS" % [coin_reward, gem_reward]
	if not first_clear:
		reward_text = "LEVEL CLEAR   •   FIRST-CLEAR REWARDS ALREADY CLAIMED"
	var rewards := _label(reward_text, 18, Color("ffe679"))
	rewards.position = Vector2(380, 310)
	rewards.size = Vector2(520, 42)
	rewards.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ui.add_child(rewards)
	var select := _button("LEVEL SELECT", Vector2(390, 400), Vector2(220, 64))
	select.pressed.connect(func(): get_tree().change_scene_to_file("res://Scenes/LevelSelect.tscn"))
	ui.add_child(select)
	if level_number < SaveSystem.MAX_LEVEL:
		var next := _button("NEXT LEVEL", Vector2(630, 400), Vector2(220, 64))
		next.pressed.connect(_start_next_level)
		ui.add_child(next)
	else:
		var menu := _button("MAIN MENU", Vector2(630, 400), Vector2(220, 64))
		menu.pressed.connect(func(): get_tree().change_scene_to_file("res://Scenes/MainMenu.tscn"))
		ui.add_child(menu)


func _start_next_level() -> void:
	var next_level := level_number + 1
	if SaveSystem.select_level(next_level):
		get_tree().change_scene_to_file("res://Scenes/Game.tscn")


func _on_health_changed(current: int, maximum: int) -> void:
	if is_instance_valid(health_bar):
		health_bar.max_value = maximum
		health_bar.value = current


func _on_energy_changed(current: float, maximum: float) -> void:
	if is_instance_valid(energy_bar):
		energy_bar.max_value = maximum
		energy_bar.value = current


func _on_wallet_changed(current_coins: int, current_gems: int) -> void:
	if is_instance_valid(currency_label):
		currency_label.text = "¢ %d   ◆ %d" % [current_coins, current_gems]


func _on_achievement_unlocked(
	achievement_id: StringName, coin_reward: int, gem_reward: int
) -> void:
	status_label.text = (
		"ACHIEVEMENT  •  %s  •  +%d¢  +%d◆"
		% [String(achievement_id).replace("_", " ").to_upper(), coin_reward, gem_reward]
	)


func _on_hit_landed(_damage: int, combo: int) -> void:
	SaveSystem.record_combo(combo)
	combo_label.text = "COMBO  ×%d" % combo
	combo_label.modulate = Color("ffffff")
	var tween := create_tween()
	tween.tween_interval(0.7)
	tween.tween_property(combo_label, "modulate", Color(1, 1, 1, 0), 0.3)


func _on_ability_failed(_ability_id: StringName, reason: String) -> void:
	if reason == "energy":
		status_label.text = "ENERGY TOO LOW"
		var tween := create_tween()
		tween.tween_interval(0.8)
		tween.tween_callback(func(): status_label.text = "")


func _on_player_defeated() -> void:
	ended = true
	mobile_controls.visible = false
	AudioManager.play_sfx("defeat")
	SaveSystem.submit_score(score)
	status_label.text = "RUN ENDED  •  SCORE %d  •  BEST %d" % [score, SaveSystem.best_score]
	var retry := _button("PLAY AGAIN", Vector2(515, 330), Vector2(250, 78))
	retry.pressed.connect(func(): get_tree().reload_current_scene())
	ui.add_child(retry)
	var menu := _button("MENU", Vector2(555, 422), Vector2(170, 65))
	menu.pressed.connect(func(): get_tree().change_scene_to_file("res://Scenes/MainMenu.tscn"))
	ui.add_child(menu)


func _toggle_pause() -> void:
	if paused:
		_resume_game()
		return
	paused = true
	get_tree().paused = true
	status_label.text = "PAUSED"
	mobile_controls.visible = false
	_build_pause_menu()


func _build_pause_menu() -> void:
	for control in pause_controls:
		if is_instance_valid(control):
			control.queue_free()
	pause_controls.clear()
	var shade := ColorRect.new()
	shade.color = Color(0.015, 0.025, 0.07, 0.88)
	shade.position = Vector2(0, 94)
	shade.size = Vector2(1280, 626)
	shade.process_mode = Node.PROCESS_MODE_ALWAYS
	ui.add_child(shade)
	pause_controls.append(shade)
	var card := ColorRect.new()
	card.color = Color(0.035, 0.08, 0.15, 1.0)
	card.position = Vector2(375, 180)
	card.size = Vector2(530, 440)
	card.process_mode = Node.PROCESS_MODE_ALWAYS
	ui.add_child(card)
	pause_controls.append(card)
	var heading := _label("PAUSED", 32, Color("65eaff"))
	heading.position = Vector2(420, 205)
	heading.process_mode = Node.PROCESS_MODE_ALWAYS
	ui.add_child(heading)
	pause_controls.append(heading)
	_add_pause_button("RESUME", Vector2(535, 270), _resume_game)
	_add_pause_button(
		"RESTART RUN",
		Vector2(535, 345),
		func():
			get_tree().paused = false
			get_tree().reload_current_scene()
	)
	_add_pause_button("SETTINGS", Vector2(535, 420), _open_pause_settings)
	_add_pause_button(
		"MAIN MENU",
		Vector2(535, 495),
		func():
			get_tree().paused = false
			get_tree().change_scene_to_file("res://Scenes/MainMenu.tscn")
	)


func _open_pause_settings() -> void:
	for control in pause_controls:
		if is_instance_valid(control):
			control.queue_free()
	pause_controls.clear()
	var shade := ColorRect.new()
	shade.color = Color(0.015, 0.025, 0.07, 0.88)
	shade.position = Vector2(0, 94)
	shade.size = Vector2(1280, 626)
	shade.process_mode = Node.PROCESS_MODE_ALWAYS
	ui.add_child(shade)
	pause_controls.append(shade)
	var title := _label("AUDIO SETTINGS", 29, Color("65eaff"))
	title.position = Vector2(430, 245)
	title.process_mode = Node.PROCESS_MODE_ALWAYS
	ui.add_child(title)
	pause_controls.append(title)
	for row in range(2):
		var caption := _label("MUSIC" if row == 0 else "SOUND EFFECTS", 17, Color.WHITE)
		caption.position = Vector2(430, 315 + row * 92)
		caption.process_mode = Node.PROCESS_MODE_ALWAYS
		ui.add_child(caption)
		pause_controls.append(caption)
		var slider := HSlider.new()
		slider.position = Vector2(570, 310 + row * 92)
		slider.size = Vector2(300, 40)
		slider.min_value = 0.0
		slider.max_value = 1.0
		slider.step = 0.01
		slider.value = AudioManager.music_volume if row == 0 else AudioManager.sfx_volume
		slider.process_mode = Node.PROCESS_MODE_ALWAYS
		if row == 0:
			slider.value_changed.connect(_set_music_volume)
		else:
			slider.value_changed.connect(_set_sfx_volume)
		ui.add_child(slider)
		pause_controls.append(slider)
	_add_pause_button("BACK TO PAUSE", Vector2(535, 500), _build_pause_menu)


func _set_music_volume(value: float) -> void:
	AudioManager.set_music_volume(value)
	SaveSystem.music_volume = value
	SaveSystem.save_data()


func _set_sfx_volume(value: float) -> void:
	AudioManager.set_sfx_volume(value)
	SaveSystem.sfx_volume = value
	SaveSystem.save_data()


func _add_pause_button(text: String, position: Vector2, callback: Callable) -> void:
	var button := _button(text, position, Vector2(210, 58))
	button.process_mode = Node.PROCESS_MODE_ALWAYS
	button.add_theme_font_size_override("font_size", 18)
	button.pressed.connect(callback)
	ui.add_child(button)
	pause_controls.append(button)


func _resume_game() -> void:
	get_tree().paused = false
	paused = false
	mobile_controls.visible = true
	status_label.text = ""
	for control in pause_controls:
		if is_instance_valid(control):
			control.queue_free()
	pause_controls.clear()
