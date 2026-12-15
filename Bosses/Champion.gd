extends "res://Enemies/Grunt.gd"


# The fifth-wave champion uses the shared enemy AI and collision contract with
# a larger health pool, heavier contact damage, and unique silhouette.
func _ready() -> void:
	is_boss = true
	super._ready()
