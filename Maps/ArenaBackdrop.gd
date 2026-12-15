class_name ArenaBackdrop
extends Node2D

## Procedural, low-draw-call arena backdrops. Five themes share the same
## silhouettes and are switched by data, keeping device memory use minimal.
enum Theme { NEON_CITY, FROST_REACTOR, VOID_TEMPLE, SOLAR_FORGE, SKY_RUINS }
const THEMES := [
	{"sky": Color("080d25"), "low": Color("142148"), "glow": Color("34d9ff"), "name": "NEON CITY"},
	{
		"sky": Color("071526"),
		"low": Color("16334a"),
		"glow": Color("7beaff"),
		"name": "FROST REACTOR"
	},
	{
		"sky": Color("100b24"),
		"low": Color("281746"),
		"glow": Color("b477ff"),
		"name": "VOID TEMPLE"
	},
	{
		"sky": Color("21101b"),
		"low": Color("48232b"),
		"glow": Color("ff9857"),
		"name": "SOLAR FORGE"
	},
	{"sky": Color("10152d"), "low": Color("243352"), "glow": Color("9dbaff"), "name": "SKY RUINS"}
]

@export var theme: Theme = Theme.NEON_CITY


func set_theme(value: int) -> void:
	theme = clampi(value, 0, THEMES.size() - 1)
	queue_redraw()


func _draw() -> void:
	var data: Dictionary = THEMES[int(theme)]
	var sky: Color = data["sky"]
	var low: Color = data["low"]
	var glow: Color = data["glow"]
	draw_rect(Rect2(0, 0, 1280, 720), sky)
	# Layered horizon band and distant geometric skyline.
	draw_rect(Rect2(0, 385, 1280, 250), low)
	for i in range(16):
		var x := float(i * 93 - 25)
		var h := float(85 + ((i * 37) % 145))
		var width := float(45 + ((i * 19) % 35))
		draw_rect(Rect2(x, 485 - h, width, h), sky.lightened(0.1))
		for w in range(2):
			for r in range(3):
				draw_rect(
					Rect2(x + 9 + w * 18, 500 - h + r * 20, 5, 7),
					Color(glow, 0.12 + 0.08 * float((r + w) % 2))
				)
	# Atmospheric rings and slow scan beams, deliberately sparse for mobile.
	var pulse := 0.5
	draw_arc(Vector2(1010, 282), 105 + pulse * 4, 0, TAU, 72, Color(glow, 0.17), 2.0, true)
	draw_arc(Vector2(1010, 282), 122, 0, TAU, 72, Color(glow, 0.08), 1.0, true)
	draw_line(Vector2(0, 626), Vector2(1280, 626), Color(glow, 0.5), 2.0, true)
	# Theme-specific landmark, kept to a few primitives.
	match theme:
		Theme.NEON_CITY:
			draw_rect(Rect2(560, 248, 145, 9), Color(glow, 0.65))
			draw_line(Vector2(580, 248), Vector2(600, 222), Color(glow, 0.4), 2.0)
		Theme.FROST_REACTOR:
			draw_arc(Vector2(640, 348), 58, 0, TAU, 48, Color(glow, 0.36), 7.0, true)
			draw_arc(Vector2(640, 348), 35, 0, TAU, 40, Color(glow, 0.2), 2.0, true)
		Theme.VOID_TEMPLE:
			for i in range(4):
				draw_line(
					Vector2(450 + i * 125, 430), Vector2(450 + i * 125, 285), Color(glow, 0.16), 7.0
				)
			draw_line(Vector2(440, 285), Vector2(840, 285), Color(glow, 0.35), 3.0)
		Theme.SOLAR_FORGE:
			draw_circle(Vector2(660, 375), 75, Color(glow, 0.12))
			draw_arc(Vector2(660, 375), 88, 0, TAU, 60, Color(glow, 0.4), 3.0, true)
		Theme.SKY_RUINS:
			for i in range(5):
				draw_line(
					Vector2(430 + i * 90, 335), Vector2(405 + i * 90, 430), Color(glow, 0.25), 5.0
				)
	# Floor runner marks.
	for i in range(18):
		var x := float(i * 78)
		draw_line(Vector2(x, 652), Vector2(x + 25, 652), Color(glow, 0.22), 2.0, true)
