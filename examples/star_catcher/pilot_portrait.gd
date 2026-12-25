class_name StarCatcherPilotPortrait
extends Control
## Vector portrait of the protagonist: Comandante Nova (rebel space pilot).

enum Mood { NORMAL, DETERMINED, VICTORY }

var mood := Mood.NORMAL
var _time := 0.0


func _init(initial_mood := Mood.NORMAL) -> void:
	mood = initial_mood
	custom_minimum_size = Vector2(128, 128)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func set_mood(new_mood: Mood) -> void:
	mood = new_mood
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	if is_visible_in_tree():
		queue_redraw()


func _draw() -> void:
	var c := size * 0.5
	var r := minf(size.x, size.y) * 0.45
	var glow_col := Color("ffe81f") if mood == Mood.VICTORY else Color("38bdf8")

	# Metallic portrait ring
	draw_circle(c, r + 4.0, Color("090d18"))
	draw_arc(c, r + 3.0, 0.0, TAU, 36, glow_col, 3.0, true)
	draw_circle(c, r, Color("142038"))

	# Subtle animated background glow
	var pulse := 0.8 + 0.2 * sin(_time * 3.0)
	draw_circle(c + Vector2(0, -4), r * 0.72, Color(glow_col.r, glow_col.g, glow_col.b, 0.14 * pulse))

	# Shoulders & pilot flight suit (rebel orange-gold / navy trim)
	var suit := Color("ea580c") if mood != Mood.VICTORY else Color("f59e0b")
	draw_colored_polygon(
		PackedVector2Array([
			c + Vector2(-r * 0.72, r * 0.78),
			c + Vector2(-r * 0.56, r * 0.30),
			c + Vector2(r * 0.56, r * 0.30),
			c + Vector2(r * 0.72, r * 0.78),
		]),
		suit
	)
	# Chest strap & gold badge
	draw_rect(Rect2(c + Vector2(-r * 0.28, r * 0.30), Vector2(r * 0.14, r * 0.48)), Color("e2e8f0"))
	draw_rect(Rect2(c + Vector2(r * 0.14, r * 0.30), Vector2(r * 0.14, r * 0.48)), Color("e2e8f0"))
	draw_circle(c + Vector2(0, r * 0.52), 5.0, Color("ffe81f"))

	# Helmet dome
	var hc := c + Vector2(0, -r * 0.08)
	draw_circle(hc, r * 0.54, Color("cbd5e1"))
	draw_circle(hc + Vector2(-3, -4), r * 0.48, Color("f8fafc"))
	# Rebel-style stripe on helmet
	draw_rect(Rect2(hc + Vector2(-7, -r * 0.53), Vector2(14, r * 0.32)), Color("f59e0b"))
	draw_circle(hc + Vector2(0, -r * 0.36), 4.5, Color("38bdf8"))

	# Side comms headset + antenna
	draw_rect(Rect2(hc + Vector2(-r * 0.60, -8), Vector2(10, 24)), Color("475569"))
	draw_rect(Rect2(hc + Vector2(r * 0.60 - 10, -8), Vector2(10, 24)), Color("475569"))
	draw_line(hc + Vector2(r * 0.56, -4), hc + Vector2(r * 0.66, -r * 0.45), Color("94a3b8"), 2.5, true)
	draw_circle(hc + Vector2(r * 0.66, -r * 0.45), 3.0, Color("ffe81f") if int(_time * 2.5) % 2 == 0 else Color("38bdf8"))

	# Face area
	draw_circle(hc + Vector2(0, 6), r * 0.35, Color("f1c27d"))

	# Visor across eyes
	var visor_y := hc.y - 4.0
	var visor_col := Color(0.16, 0.72, 0.98, 0.78)
	if mood == Mood.DETERMINED:
		visor_col = Color(0.98, 0.74, 0.14, 0.80)
	elif mood == Mood.VICTORY:
		visor_col = Color(0.24, 0.92, 0.58, 0.80)
	draw_colored_polygon(
		PackedVector2Array([
			Vector2(hc.x - r * 0.36, visor_y - 9.0),
			Vector2(hc.x + r * 0.36, visor_y - 9.0),
			Vector2(hc.x + r * 0.30, visor_y + 10.0),
			Vector2(hc.x, visor_y + 13.0),
			Vector2(hc.x - r * 0.30, visor_y + 10.0),
		]),
		visor_col
	)
	# Visor highlight streak
	draw_line(Vector2(hc.x - r * 0.24, visor_y - 4.0), Vector2(hc.x + r * 0.08, visor_y + 6.0), Color(1, 1, 1, 0.65), 3.0, true)

	# Mouth expression
	var mouth_c := hc + Vector2(0, 19.0)
	match mood:
		Mood.VICTORY:
			draw_arc(mouth_c - Vector2(0, 3), 9.0, 0.15, PI - 0.15, 12, Color("5a3220"), 2.8, true)
		Mood.DETERMINED:
			draw_line(mouth_c + Vector2(-8, 1), mouth_c + Vector2(8, -1), Color("5a3220"), 2.6, true)
		_:
			draw_arc(mouth_c - Vector2(0, 4), 7.5, 0.25, PI - 0.25, 10, Color("5a3220"), 2.4, true)
