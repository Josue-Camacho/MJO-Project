class_name StarCatcherHazardLayer
extends Node2D
## Renders level-specific environmental mechanics: narrow asteroid walls, volumetric cosmic fog, and no-shield alert.

const NARROW_WALL_WIDTH := 145.0

var narrow_target := 0.0
var narrow_amount := 0.0
var fog_target := 0.0
var fog_amount := 0.0
var no_shield_active := false
var accent_color := Color("38bdf8")

var _time := 0.0
var _scroll_y := 0.0
var _fog_blobs: Array[Dictionary] = []
var _viewport_size := Vector2(720.0, 1280.0)


func _ready() -> void:
	z_index = 15
	_viewport_size = get_viewport_rect().size
	_init_fog()


func _init_fog() -> void:
	_fog_blobs.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = 4207
	for i in 16:
		_fog_blobs.append({
			"x": rng.randf_range(0.05, 0.95),
			"y": rng.randf_range(160.0, 760.0),
			"r": rng.randf_range(95.0, 175.0),
			"speed": rng.randf_range(24.0, 56.0) * (-1.0 if i % 2 == 0 else 1.0),
			"phase": rng.randf_range(0.0, TAU),
		})


func reset_hazards() -> void:
	narrow_target = 0.0
	narrow_amount = 0.0
	fog_target = 0.0
	fog_amount = 0.0
	no_shield_active = false
	queue_redraw()


func _process(delta: float) -> void:
	_viewport_size = get_viewport_rect().size
	_time += delta
	_scroll_y = fmod(_scroll_y + delta * 180.0, 160.0)
	narrow_amount = move_toward(narrow_amount, narrow_target, delta * 1.8)
	fog_amount = move_toward(fog_amount, fog_target, delta * 1.2)
	if narrow_amount > 0.005 or fog_amount > 0.005 or no_shield_active:
		queue_redraw()


func _draw() -> void:
	var w := _viewport_size.x
	var h := _viewport_size.y

	# 1. Volumetric cosmic fog banks
	if fog_amount > 0.005:
		for blob in _fog_blobs:
			var bx := fmod(float(blob["x"]) * w + _time * float(blob["speed"]) + w * 2.0, w + 240.0) - 120.0
			var by := float(blob["y"]) + sin(_time * 0.9 + float(blob["phase"])) * 18.0
			var br := float(blob["r"])
			var base_c := Color(0.72, 0.80, 0.92).lerp(accent_color, 0.35)
			draw_circle(Vector2(bx, by), br * 1.15, Color(base_c.r, base_c.g, base_c.b, 0.22 * fog_amount))
			draw_circle(Vector2(bx + 18.0, by - 10.0), br * 0.78, Color(base_c.r, base_c.g, base_c.b, 0.28 * fog_amount))
			draw_circle(Vector2(bx - 14.0, by + 12.0), br * 0.48, Color(1.0, 1.0, 1.0, 0.14 * fog_amount))

	# 2. Narrow corridor 2.5D asteroid & laser walls
	if narrow_amount > 0.005:
		var wall_w := NARROW_WALL_WIDTH * narrow_amount
		var rock_dark := Color("2b1818")
		var rock_mid := Color("593432")
		var rock_lit := Color("87534e")
		var laser_c := Color("ff5252")

		# Left wall
		draw_rect(Rect2(0.0, 0.0, wall_w, h), rock_dark)
		draw_rect(Rect2(wall_w - 22.0, 0.0, 22.0, h), rock_mid)
		# Right wall
		draw_rect(Rect2(w - wall_w, 0.0, wall_w, h), rock_dark)
		draw_rect(Rect2(w - wall_w, 0.0, 22.0, h), rock_mid)

		# Scrolling 2.5D jagged wall teeth
		var seg_h := 80.0
		var rows := int(ceil(h / seg_h)) + 2
		for i in range(-1, rows):
			var y0 := float(i) * seg_h + _scroll_y - seg_h
			var jag := 12.0 if i % 2 == 0 else 24.0
			# Left tooth
			var l_pts := PackedVector2Array([
				Vector2(wall_w - 18.0, y0),
				Vector2(wall_w + jag, y0 + seg_h * 0.5),
				Vector2(wall_w - 18.0, y0 + seg_h),
			])
			draw_colored_polygon(l_pts, rock_lit)
			# Right tooth
			var r_pts := PackedVector2Array([
				Vector2(w - wall_w + 18.0, y0),
				Vector2(w - wall_w - jag, y0 + seg_h * 0.5),
				Vector2(w - wall_w + 18.0, y0 + seg_h),
			])
			draw_colored_polygon(r_pts, rock_mid)

		# Pulsing laser hazard boundary
		var pulse := 0.65 + 0.35 * sin(_time * 8.0)
		draw_line(Vector2(wall_w, 0.0), Vector2(wall_w, h), Color(laser_c.r, laser_c.g, laser_c.b, 0.85 * pulse), 4.0, true)
		draw_line(Vector2(w - wall_w, 0.0), Vector2(w - wall_w, h), Color(laser_c.r, laser_c.g, laser_c.b, 0.85 * pulse), 4.0, true)
		draw_line(Vector2(wall_w + 4.0, 0.0), Vector2(wall_w + 4.0, h), Color(1.0, 0.85, 0.85, 0.45 * pulse), 2.0, true)
		draw_line(Vector2(w - wall_w - 4.0, 0.0), Vector2(w - wall_w - 4.0, h), Color(1.0, 0.85, 0.85, 0.45 * pulse), 2.0, true)
