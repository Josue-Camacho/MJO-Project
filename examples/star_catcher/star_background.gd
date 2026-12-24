class_name StarCatcherBackground
extends Node2D
## Animated deep-space parallax background with gradient, nebula blobs, twinkling stars, and shooting stars.

const STAR_LAYERS := [
	{"count": 38, "speed": 18.0, "min_r": 0.9, "max_r": 1.6, "alpha": 0.35},
	{"count": 24, "speed": 42.0, "min_r": 1.4, "max_r": 2.4, "alpha": 0.62},
	{"count": 12, "speed": 85.0, "min_r": 2.0, "max_r": 3.2, "alpha": 0.90},
]

const NEBULAS := [
	{"pos": Vector2(0.18, 0.22), "r": 220.0, "color": Color(0.24, 0.18, 0.56, 0.16)},
	{"pos": Vector2(0.84, 0.42), "r": 260.0, "color": Color(0.12, 0.36, 0.62, 0.13)},
	{"pos": Vector2(0.32, 0.78), "r": 240.0, "color": Color(0.38, 0.16, 0.48, 0.11)},
]

var speed_multiplier := 1.0
var time_elapsed := 0.0
var paused_motion := false

var _stars: Array[Dictionary] = []
var _shooting_star: Dictionary = {}
var _shooting_cooldown := 3.5
var _viewport_size := Vector2(720.0, 1280.0)


func _ready() -> void:
	z_index = -10
	_viewport_size = get_viewport_rect().size
	_init_stars()


func _init_stars() -> void:
	_stars.clear()
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	for layer in STAR_LAYERS:
		for i in layer["count"]:
			var tint_roll := rng.randf()
			var col := Color(0.92, 0.95, 1.0)
			if tint_roll < 0.2:
				col = Color(0.68, 0.85, 1.0)
			elif tint_roll < 0.34:
				col = Color(1.0, 0.92, 0.72)
			_stars.append({
				"pos": Vector2(rng.randf_range(0.0, _viewport_size.x), rng.randf_range(0.0, _viewport_size.y)),
				"speed": float(layer["speed"]) * rng.randf_range(0.85, 1.18),
				"radius": rng.randf_range(float(layer["min_r"]), float(layer["max_r"])),
				"base_alpha": float(layer["alpha"]),
				"phase": rng.randf_range(0.0, TAU),
				"twinkle_speed": rng.randf_range(1.4, 3.8),
				"color": col,
			})


func _process(delta: float) -> void:
	_viewport_size = get_viewport_rect().size
	if not paused_motion:
		time_elapsed += delta
		for star in _stars:
			var pos: Vector2 = star["pos"]
			pos.y += float(star["speed"]) * speed_multiplier * delta
			if pos.y > _viewport_size.y + 8.0:
				pos.y = -8.0
				pos.x = randf_range(0.0, _viewport_size.x)
			star["pos"] = pos
		_update_shooting_star(delta)
	queue_redraw()


func _update_shooting_star(delta: float) -> void:
	if _shooting_star.is_empty():
		_shooting_cooldown -= delta
		if _shooting_cooldown <= 0.0:
			_shooting_cooldown = randf_range(4.5, 9.5)
			var start_x := randf_range(_viewport_size.x * 0.1, _viewport_size.x * 0.85)
			var start_y := randf_range(40.0, _viewport_size.y * 0.35)
			var dir := Vector2(randf_range(-0.65, 0.65), 1.0).normalized()
			if absf(dir.x) < 0.2:
				dir.x = 0.4
				dir = dir.normalized()
			_shooting_star = {
				"pos": Vector2(start_x, start_y),
				"dir": dir,
				"speed": randf_range(760.0, 1020.0),
				"life": 0.0,
				"max_life": 0.65,
			}
	else:
		var life: float = _shooting_star["life"] + delta
		if life >= float(_shooting_star["max_life"]):
			_shooting_star.clear()
		else:
			_shooting_star["life"] = life
			_shooting_star["pos"] = _shooting_star["pos"] + _shooting_star["dir"] * float(_shooting_star["speed"]) * delta


func _draw() -> void:
	var w := _viewport_size.x
	var h := _viewport_size.y

	# Deep space vertical gradient bands
	var top_color := Color(0.03, 0.04, 0.11, 1.0)
	var mid_color := Color(0.06, 0.08, 0.20, 1.0)
	var bot_color := Color(0.09, 0.11, 0.26, 1.0)
	var bands := 18
	var band_h := h / float(bands) + 1.0
	for i in bands:
		var t := float(i) / float(bands - 1)
		var col := top_color.lerp(mid_color, t * 2.0) if t < 0.5 else mid_color.lerp(bot_color, (t - 0.5) * 2.0)
		draw_rect(Rect2(0.0, float(i) * (h / float(bands)), w, band_h), col)

	# Soft drifting nebula clouds
	for i in NEBULAS.size():
		var nebula: Dictionary = NEBULAS[i]
		var rel: Vector2 = nebula["pos"]
		var drift := Vector2(sin(time_elapsed * 0.15 + i * 2.1) * 18.0, cos(time_elapsed * 0.11 + i * 1.4) * 12.0)
		var center := Vector2(rel.x * w, rel.y * h) + drift
		var r: float = nebula["r"]
		var col: Color = nebula["color"]
		draw_circle(center, r, Color(col.r, col.g, col.b, col.a * 0.45))
		draw_circle(center, r * 0.65, Color(col.r, col.g, col.b, col.a * 0.65))
		draw_circle(center, r * 0.35, Color(col.r, col.g, col.b, col.a * 0.9))

	# Twinkling stars
	for star in _stars:
		var twinkle := 0.72 + 0.28 * sin(time_elapsed * float(star["twinkle_speed"]) + float(star["phase"]))
		var col: Color = star["color"]
		col.a = float(star["base_alpha"]) * twinkle
		var pos: Vector2 = star["pos"]
		var r: float = star["radius"]
		if r > 2.2:
			draw_circle(pos, r * 2.0, Color(col.r, col.g, col.b, col.a * 0.22))
		draw_circle(pos, r, col)

	# Occasional shooting star
	if not _shooting_star.is_empty():
		var pos: Vector2 = _shooting_star["pos"]
		var dir: Vector2 = _shooting_star["dir"]
		var ratio: float = 1.0 - float(_shooting_star["life"]) / float(_shooting_star["max_life"])
		var tail := pos - dir * 110.0
		draw_line(tail, pos, Color(0.75, 0.92, 1.0, 0.75 * ratio), 2.8, true)
		draw_circle(pos, 3.6, Color(1.0, 1.0, 1.0, ratio))
