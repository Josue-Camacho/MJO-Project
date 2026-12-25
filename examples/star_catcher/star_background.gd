class_name StarCatcherBackground
extends Node2D
## Animated deep-space parallax background with gradient, nebula blobs, twinkling stars, and shooting stars.

const STAR_LAYERS := [
	{"count": 46, "speed": 10.0, "min_r": 0.7, "max_r": 1.3, "alpha": 0.28},
	{"count": 32, "speed": 26.0, "min_r": 1.1, "max_r": 1.9, "alpha": 0.48},
	{"count": 18, "speed": 58.0, "min_r": 1.6, "max_r": 2.6, "alpha": 0.74},
	{"count": 8, "speed": 118.0, "min_r": 2.2, "max_r": 3.4, "alpha": 0.94},
]

const DUST_COUNT := 14

const NEBULAS := [
	{"pos": Vector2(0.18, 0.22), "r": 220.0, "color": Color(0.24, 0.18, 0.56, 0.16)},
	{"pos": Vector2(0.84, 0.42), "r": 260.0, "color": Color(0.12, 0.36, 0.62, 0.13)},
	{"pos": Vector2(0.32, 0.78), "r": 240.0, "color": Color(0.38, 0.16, 0.48, 0.11)},
]

var speed_multiplier := 1.0
var time_elapsed := 0.0
var paused_motion := false

var _top_color := Color(0.03, 0.04, 0.11, 1.0)
var _mid_color := Color(0.06, 0.08, 0.20, 1.0)
var _bot_color := Color(0.09, 0.11, 0.26, 1.0)
var _nebulas: Array[Dictionary] = [
	{"pos": Vector2(0.18, 0.22), "r": 220.0, "color": Color(0.24, 0.18, 0.56, 0.16)},
	{"pos": Vector2(0.84, 0.42), "r": 260.0, "color": Color(0.12, 0.36, 0.62, 0.13)},
	{"pos": Vector2(0.32, 0.78), "r": 240.0, "color": Color(0.38, 0.16, 0.48, 0.11)},
]

var _stars: Array[Dictionary] = []
var _dust_streaks: Array[Dictionary] = []
var _planets: Array[Dictionary] = []
var _shooting_star: Dictionary = {}
var _shooting_cooldown := 3.5
var _viewport_size := Vector2(720.0, 1280.0)


func _ready() -> void:
	z_index = -10
	_viewport_size = get_viewport_rect().size
	_init_stars()


func set_galaxy_theme(top_c: Color, mid_c: Color, bot_c: Color, n1: Color, n2: Color, n3: Color) -> void:
	_top_color = top_c
	_mid_color = mid_c
	_bot_color = bot_c
	_nebulas[0]["color"] = n1
	_nebulas[1]["color"] = n2
	_nebulas[2]["color"] = n3
	queue_redraw()


func reset_default_theme() -> void:
	set_galaxy_theme(
		Color(0.03, 0.04, 0.11, 1.0),
		Color(0.06, 0.08, 0.20, 1.0),
		Color(0.09, 0.11, 0.26, 1.0),
		Color(0.24, 0.18, 0.56, 0.16),
		Color(0.12, 0.36, 0.62, 0.13),
		Color(0.38, 0.16, 0.48, 0.11)
	)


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

	_dust_streaks.clear()
	for i in DUST_COUNT:
		_dust_streaks.append({
			"pos": Vector2(rng.randf_range(0.0, _viewport_size.x), rng.randf_range(0.0, _viewport_size.y)),
			"speed": rng.randf_range(190.0, 320.0),
			"len": rng.randf_range(26.0, 64.0),
			"alpha": rng.randf_range(0.06, 0.16),
		})

	_planets = [
		{
			"pos": Vector2(_viewport_size.x * 0.78, _viewport_size.y * 0.24),
			"radius": 66.0,
			"speed": 6.5,
			"has_ring": true,
			"ring_tilt": -0.32,
			"base": Color(0.24, 0.36, 0.62, 0.42),
			"rim": Color(0.55, 0.80, 1.0, 0.34),
		},
		{
			"pos": Vector2(_viewport_size.x * 0.16, _viewport_size.y * 0.68),
			"radius": 34.0,
			"speed": 11.0,
			"has_ring": false,
			"ring_tilt": 0.0,
			"base": Color(0.45, 0.28, 0.56, 0.38),
			"rim": Color(0.82, 0.60, 0.96, 0.28),
		},
	]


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
		for streak in _dust_streaks:
			var spos: Vector2 = streak["pos"]
			spos.y += float(streak["speed"]) * speed_multiplier * delta
			if spos.y > _viewport_size.y + 80.0:
				spos.y = -80.0
				spos.x = randf_range(0.0, _viewport_size.x)
			streak["pos"] = spos
		for planet in _planets:
			var ppos: Vector2 = planet["pos"]
			ppos.y += float(planet["speed"]) * speed_multiplier * delta
			var pr: float = float(planet["radius"]) + 50.0
			if ppos.y > _viewport_size.y + pr:
				ppos.y = -pr
				ppos.x = randf_range(_viewport_size.x * 0.14, _viewport_size.x * 0.86)
			planet["pos"] = ppos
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
	var bands := 24
	var band_h := h / float(bands) + 1.0
	for i in bands:
		var t := float(i) / float(bands - 1)
		var col := _top_color.lerp(_mid_color, t * 2.0) if t < 0.5 else _mid_color.lerp(_bot_color, (t - 0.5) * 2.0)
		draw_rect(Rect2(0.0, float(i) * (h / float(bands)), w, band_h), col)

	# Soft drifting nebula clouds + volumetric core wisps
	for i in _nebulas.size():
		var nebula: Dictionary = _nebulas[i]
		var rel: Vector2 = nebula["pos"]
		var drift := Vector2(sin(time_elapsed * 0.15 + i * 2.1) * 22.0, cos(time_elapsed * 0.11 + i * 1.4) * 14.0)
		var center := Vector2(rel.x * w, rel.y * h) + drift
		var r: float = nebula["r"]
		var col: Color = nebula["color"]
		draw_circle(center, r * 1.22, Color(col.r, col.g, col.b, col.a * 0.25))
		draw_circle(center, r, Color(col.r, col.g, col.b, col.a * 0.45))
		draw_circle(center + Vector2(-r * 0.14, r * 0.08), r * 0.65, Color(col.r, col.g, col.b, col.a * 0.65))
		draw_circle(center + Vector2(r * 0.12, -r * 0.10), r * 0.35, Color(col.r, col.g, col.b, col.a * 0.9))

	# Distant 3D-shaded planets in deep parallax
	for planet in _planets:
		_draw_planet(planet)

	# Twinkling stars with subtle cross-flare on bright foreground stars
	for star in _stars:
		var twinkle := 0.72 + 0.28 * sin(time_elapsed * float(star["twinkle_speed"]) + float(star["phase"]))
		var col: Color = star["color"]
		col.a = float(star["base_alpha"]) * twinkle
		var pos: Vector2 = star["pos"]
		var r: float = star["radius"]
		if r > 2.2:
			draw_circle(pos, r * 2.4, Color(col.r, col.g, col.b, col.a * 0.18))
			var flare := r * (2.6 + 0.5 * twinkle)
			var flare_c := Color(col.r, col.g, col.b, col.a * 0.42)
			draw_line(pos - Vector2(flare, 0), pos + Vector2(flare, 0), flare_c, 1.1, true)
			draw_line(pos - Vector2(0, flare), pos + Vector2(0, flare), flare_c, 1.1, true)
		draw_circle(pos, r, col)

	# Foreground cosmic dust speed streaks for depth
	for streak in _dust_streaks:
		var spos: Vector2 = streak["pos"]
		var slen: float = float(streak["len"]) * clampf(speed_multiplier, 0.7, 2.2)
		var sa: float = float(streak["alpha"])
		draw_line(spos, spos + Vector2(0.0, slen), Color(0.75, 0.88, 1.0, sa), 1.4, true)

	# Occasional shooting star
	if not _shooting_star.is_empty():
		var pos: Vector2 = _shooting_star["pos"]
		var dir: Vector2 = _shooting_star["dir"]
		var ratio: float = 1.0 - float(_shooting_star["life"]) / float(_shooting_star["max_life"])
		var tail := pos - dir * 135.0
		draw_line(tail, pos, Color(0.55, 0.82, 1.0, 0.45 * ratio), 4.0, true)
		draw_line(pos - dir * 75.0, pos, Color(0.85, 0.96, 1.0, 0.85 * ratio), 2.2, true)
		draw_circle(pos, 4.0, Color(1.0, 1.0, 1.0, ratio))


func _draw_planet(planet: Dictionary) -> void:
	var pos: Vector2 = planet["pos"]
	var r: float = float(planet["radius"])
	var base: Color = planet["base"]
	var rim: Color = planet["rim"]
	var has_ring: bool = bool(planet["has_ring"])
	var tilt: float = float(planet["ring_tilt"])

	# Back half of planetary ring
	if has_ring:
		_draw_planet_ring_half(pos, r, tilt, rim, true)

	# Planet body (dark night side + lit crescent + atmospheric rim)
	draw_circle(pos, r * 1.15, Color(rim.r, rim.g, rim.b, rim.a * 0.22))
	draw_circle(pos, r, Color(base.r * 0.28, base.g * 0.28, base.b * 0.36, base.a + 0.22))
	draw_circle(pos + Vector2(-r * 0.16, -r * 0.16), r * 0.82, base)
	draw_circle(pos + Vector2(-r * 0.28, -r * 0.28), r * 0.48, Color(rim.r, rim.g, rim.b, rim.a * 0.55))
	draw_arc(pos, r, -PI * 0.95, -PI * 0.05, 28, Color(rim.r, rim.g, rim.b, rim.a * 0.72), 2.2, true)

	# Front half of planetary ring
	if has_ring:
		_draw_planet_ring_half(pos, r, tilt, rim, false)


func _draw_planet_ring_half(pos: Vector2, r: float, tilt: float, rim: Color, back: bool) -> void:
	var pts := PackedVector2Array()
	var start_a := PI if back else 0.0
	var end_a := TAU if back else PI
	var segs := 18
	for i in segs + 1:
		var a := lerpf(start_a, end_a, float(i) / float(segs))
		var local := Vector2(cos(a) * r * 1.78, sin(a) * r * 0.42).rotated(tilt)
		pts.append(pos + local)
	draw_polyline(pts, Color(rim.r, rim.g, rim.b, 0.22 if back else 0.42), 5.0, true)
	draw_polyline(pts, Color(1.0, 1.0, 1.0, 0.12 if back else 0.26), 1.8, true)
