class_name StarCatcherIconBadge
extends Control
## Small vector icon badge used for the menu legend and active power-up indicators.

enum IconKind { STAR, GOLD_STAR, SHIELD, HEART, MAGNET, SLOW_MO, ROCK, SPACE_COIN }

@export var icon_kind := IconKind.STAR


func _init(kind := IconKind.STAR) -> void:
	icon_kind = kind
	custom_minimum_size = Vector2(36, 36)


func _draw() -> void:
	var c := size * 0.5
	match icon_kind:
		IconKind.STAR:
			_draw_mini_star(c, 13.0, 5.8, Color("ffd54a"))
		IconKind.GOLD_STAR:
			draw_circle(c, 15.0, Color(1.0, 0.7, 0.15, 0.25))
			_draw_mini_star(c, 13.5, 6.2, Color("ffab00"))
		IconKind.ROCK:
			var pts := PackedVector2Array()
			for i in 8:
				var r := 12.5 if i % 2 == 0 else 9.5
				pts.append(c + Vector2.UP.rotated(i * TAU / 8.0) * r)
			draw_colored_polygon(pts, Color("a1605a"))
			draw_circle(c + Vector2(-3, -3), 2.6, Color("6e3f3a"))
		IconKind.SHIELD:
			draw_circle(c, 14.0, Color("0ea5e9"))
			draw_arc(c, 14.0, 0.0, TAU, 20, Color("7dd3fc"), 2.0, true)
			draw_colored_polygon(
				PackedVector2Array([c + Vector2(0, -8), c + Vector2(7, -4), c + Vector2(6, 3), c + Vector2(0, 8), c + Vector2(-6, 3), c + Vector2(-7, -4)]),
				Color("e0f2fe")
			)
		IconKind.HEART:
			draw_circle(c, 14.0, Color("e11d48"))
			draw_arc(c, 14.0, 0.0, TAU, 20, Color("fda4af"), 2.0, true)
			draw_circle(c + Vector2(-3.5, -2.0), 4.0, Color("fff1f2"))
			draw_circle(c + Vector2(3.5, -2.0), 4.0, Color("fff1f2"))
			draw_colored_polygon(PackedVector2Array([c + Vector2(-7.2, -0.5), c + Vector2(7.2, -0.5), c + Vector2(0, 7.8)]), Color("fff1f2"))
		IconKind.MAGNET:
			draw_circle(c, 14.0, Color("7c3aed"))
			draw_arc(c, 14.0, 0.0, TAU, 20, Color("d8b4fe"), 2.0, true)
			draw_arc(c + Vector2(0, 1), 5.5, 0.0, PI, 12, Color("f3e8ff"), 3.2, true)
			draw_line(c + Vector2(-5.5, -5.5), c + Vector2(-5.5, 1.5), Color("f3e8ff"), 3.2, false)
			draw_line(c + Vector2(5.5, -5.5), c + Vector2(5.5, 1.5), Color("f3e8ff"), 3.2, false)
		IconKind.SLOW_MO:
			draw_circle(c, 14.0, Color("059669"))
			draw_arc(c, 14.0, 0.0, TAU, 20, Color("6ee7b7"), 2.0, true)
			draw_arc(c, 7.5, 0.0, TAU, 18, Color("ecfdf5"), 2.0, true)
			draw_line(c, c + Vector2(0, -4.5), Color("ecfdf5"), 2.0, true)
			draw_line(c, c + Vector2(3.8, 2.0), Color("ecfdf5"), 2.0, true)
		IconKind.SPACE_COIN:
			draw_circle(c, 15.0, Color(0.76, 0.34, 1.0, 0.28))
			draw_circle(c, 12.5, Color("9333ea"))
			draw_circle(c, 9.2, Color("c084fc"))
			draw_arc(c, 12.5, 0.0, TAU, 20, Color("f5d0fe"), 2.0, true)
			draw_colored_polygon(
				PackedVector2Array([c + Vector2(0, -6.0), c + Vector2(4.5, 0), c + Vector2(0, 6.0), c + Vector2(-4.5, 0)]),
				Color("fdf4ff")
			)


func _draw_mini_star(center: Vector2, outer_r: float, inner_r: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 10:
		var r := outer_r if i % 2 == 0 else inner_r
		pts.append(center + Vector2.UP.rotated(i * TAU / 10.0) * r)
	draw_colored_polygon(pts, col)
