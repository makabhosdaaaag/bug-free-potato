extends Node


func start_run() -> void:
	get_tree().change_scene_to_file("res://Scenes/Game.tscn")


func open_menu() -> void:
	get_tree().change_scene_to_file("res://Scenes/MainMenu.tscn")
