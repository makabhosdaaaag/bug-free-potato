class_name ArenaPlatform
extends StaticBody2D

@export var platform_size := Vector2(1280, 70)
@export var top_surface := false
@export var glow := Color("35bdda")


func _ready() -> void:
	collision_layer = 4
	collision_mask = 0
	var collision := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = platform_size
	collision.shape = rectangle
	add_child(collision)


func _draw() -> void:
	var rect := Rect2(-platform_size * 0.5, platform_size)
	draw_rect(rect, Color("11192f") if top_surface else Color("10182d"))
	draw_line(
		Vector2(-platform_size.x * 0.5, -platform_size.y * 0.5),
		Vector2(platform_size.x * 0.5, -platform_size.y * 0.5),
		glow,
		3.0,
		true
	)
	for i in range(int(platform_size.x / 46.0)):
		var x := -platform_size.x * 0.5 + float(i) * 46.0 + 10.0
		draw_line(Vector2(x, 5), Vector2(x + 20, 5), Color(glow, 0.25), 2.0, true)
