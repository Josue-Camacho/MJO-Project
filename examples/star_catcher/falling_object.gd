class_name StarCatcherObject
extends Area2D
## Falling object: stars, bonus gold stars, rocks, and power-ups.

enum Kind { STAR, ROCK, GOLD_STAR, SHIELD, HEART, MAGNET, SLOW_MO, SPACE_COIN }

signal missed(object: StarCatcherObject)

var kind := Kind.STAR
var speed := 350.0
var horizontal_speed := 0.0
var sway_amount := 0.0
var sway_speed := 3.0
var spin_speed := 1.2
var speed_factor := 1.0
var motion_paused := false
var rock_scale := 1.0

var _time := 0.0
var _base_x := 0.0
var _rock_radii := PackedFloat32Array()


func _ready() -> void:
	_base_x = position.x
	if kind == Kind.ROCK:
		spin_speed = randf_range(-1.9, 1.9)
		if absf(spin_speed) < 0.5:
			spin_speed = 0.8
		_rock_radii.resize(9)
		for i in 9:
			_rock_radii[i] = randf_range(29.0, 41.0)
	elif kind == Kind.STAR or kind == Kind.GOLD_STAR:
		spin_speed = randf_range(1.1, 2.1)
	elif kind == Kind.SPACE_COIN:
		spin_speed = 0.0
		sway_amount = 22.0
		sway_speed = 3.8
	else:
		spin_speed = 0.0
		sway_amount = 18.0
		sway_speed = 3.2
	_sync_collision_radius()


func _sync_collision_radius() -> void:
	var shape_node := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if shape_node == null:
		return
	var circle := shape_node.shape as CircleShape2D
	if circle == null:
		return
	match kind:
		Kind.ROCK:
			circle.radius = 30.0 * rock_scale
		Kind.GOLD_STAR:
			circle.radius = 36.0
		Kind.STAR:
			circle.radius = 32.0
		Kind.SPACE_COIN:
			circle.radius = 34.0
		_:
			circle.radius = 34.0


func _physics_process(delta: float) -> void:
	if motion_paused:
		return
	_time += delta
	var eff_delta := delta * speed_factor
	position.y += speed * eff_delta
	if absf(horizontal_speed) > 0.01:
		_base_x += horizontal_speed * eff_delta
		var vw := get_viewport_rect().size.x
		if _base_x < 50.0 or _base_x > vw - 50.0:
			horizontal_speed = -horizontal_speed
			_base_x = clampf(_base_x, 50.0, vw - 50.0)
		position.x = _base_x
	elif sway_amount > 0.0:
		position.x = _base_x + sin(_time * sway_speed) * sway_amount

	if kind == Kind.STAR or kind == Kind.GOLD_STAR or kind == Kind.ROCK:
		rotation += spin_speed * eff_delta

	if position.y > get_viewport_rect().size.y + 60.0:
		missed.emit(self)
		queue_free()
		return

	queue_redraw()


func is_powerup() -> bool:
	return kind == Kind.SHIELD or kind == Kind.HEART or kind == Kind.MAGNET or kind == Kind.SLOW_MO


func _draw() -> void:
	match kind:
		Kind.STAR:
			_draw_star(38.0, 17.0, Color("ffd54a"), Color("fff59d"), Color(1.0, 0.84, 0.28, 0.26))
		Kind.GOLD_STAR:
			var pulse := 1.0 + sin(_time * 8.0) * 0.1
			draw_circle(Vector2.ZERO, 44.0 * pulse, Color(1.0, 0.65, 0.18, 0.25))
			draw_arc(Vector2.ZERO, 38.0 * pulse, 0.0, TAU, 28, Color(1.0, 0.9, 0.45, 0.72), 2.5, true)
			_draw_star(40.0, 19.0, Color("ffab00"), Color("fffde7"), Color(1.0, 0.72, 0.12, 0.35))
		Kind.ROCK:
			_draw_rock()
		Kind.SHIELD:
			_draw_badge(Color("0ea5e9"), Color("7dd3fc"))
			_draw_shield_icon()
		Kind.HEART:
			_draw_badge(Color("e11d48"), Color("fda4af"))
			_draw_heart_icon()
		Kind.MAGNET:
			_draw_badge(Color("7c3aed"), Color("d8b4fe"))
			_draw_magnet_icon()
		Kind.SLOW_MO:
			_draw_badge(Color("059669"), Color("6ee7b7"))
			_draw_clock_icon()
		Kind.SPACE_COIN:
			_draw_space_coin()


func _draw_star(outer_r: float, inner_r: float, fill: Color, core: Color, glow: Color) -> void:
	draw_circle(Vector2.ZERO, outer_r * 0.96, glow)
	var points := PackedVector2Array()
	var back_pts := PackedVector2Array()
	for i in 10:
		var r := outer_r if i % 2 == 0 else inner_r
		var pt := Vector2.UP.rotated(i * TAU / 10.0) * r
		points.append(pt)
		back_pts.append(pt + Vector2(3.0, 5.0))
	# 2.5D extruded underside
	draw_colored_polygon(back_pts, fill.darkened(0.45))

	# 2.5D faceted bevels meeting at a raised 3D apex
	var apex := Vector2(-1.8, -2.2)
	var lit := fill.lightened(0.24)
	var shade := fill.darkened(0.20)
	for i in 10:
		var p1 := points[i]
		var p2 := points[(i + 1) % 10]
		var facet_col := lit if i % 2 == 0 else shade
		draw_colored_polygon(PackedVector2Array([apex, p1, p2]), facet_col)

	var inner_pts := PackedVector2Array()
	for i in 10:
		var r := (outer_r * 0.50) if i % 2 == 0 else (inner_r * 0.46)
		inner_pts.append(apex + Vector2.UP.rotated(i * TAU / 10.0) * r)
	draw_colored_polygon(inner_pts, core)
	draw_circle(apex + Vector2(-2.5, -2.5), outer_r * 0.14, Color(1.0, 1.0, 1.0, 0.85))


func _draw_rock() -> void:
	var count := _rock_radii.size()
	if count == 0:
		count = 8
	var points := PackedVector2Array()
	var back_pts := PackedVector2Array()
	var depth_off := Vector2(5.5, 7.5) * rock_scale
	for i in count:
		var r := (_rock_radii[i] if i < _rock_radii.size() else (39.0 if i % 2 == 0 else 31.0)) * rock_scale
		var pt := Vector2.UP.rotated(i * TAU / float(count)) * r
		points.append(pt)
		back_pts.append(pt + depth_off)

	# 2.5D extruded rock thickness
	draw_colored_polygon(back_pts, Color("3e211e"))
	draw_colored_polygon(points, Color("8a524b"))

	# 2.5D directional faceted shading from a raised off-center ridge
	var ridge := Vector2(-4.0, -4.0) * rock_scale
	for i in count:
		var p1 := points[i]
		var p2 := points[(i + 1) % count]
		var mid := (p1 + p2) * 0.5
		var light_dot := mid.normalized().dot(Vector2(-0.65, -0.75))
		var facet_col := Color("8a524b")
		if light_dot > 0.25:
			facet_col = Color("c58b80")
		elif light_dot > -0.15:
			facet_col = Color("9f645c")
		else:
			facet_col = Color("5f3430")
		draw_colored_polygon(PackedVector2Array([ridge, p1, p2]), facet_col)

	var closed := points.duplicate()
	closed.append(points[0])
	draw_polyline(closed, Color("4b2723"), 2.4 * rock_scale, true)
	draw_line(points[0], points[1], Color("eab4a8"), 2.0 * rock_scale, true)

	# Glowing mineral fissure
	draw_line(Vector2(-12, 2) * rock_scale, Vector2(4, -5) * rock_scale, Color(1.0, 0.45, 0.24, 0.55), 2.2 * rock_scale, true)

	# 3D-shaded craters (lit lower-right rim + deep upper-left shadow)
	for crater in [
		{"pos": Vector2(-10, -8), "r": 8.0},
		{"pos": Vector2(11, 10), "r": 6.2},
		{"pos": Vector2(6, -13), "r": 4.2},
	]:
		var cp: Vector2 = crater["pos"] * rock_scale
		var cr: float = float(crater["r"]) * rock_scale
		draw_circle(cp + Vector2(1.2, 1.4) * rock_scale, cr, Color("b47a70"))
		draw_circle(cp, cr * 0.88, Color("562f2b"))
		draw_circle(cp + Vector2(-1.2, -1.2) * rock_scale, cr * 0.55, Color("3b1e1b"))


func _draw_badge(bg: Color, rim: Color) -> void:
	var pulse := 1.0 + sin(_time * 6.5) * 0.08
	draw_circle(Vector2(0, 4.0), 34.0 * pulse, Color(0.0, 0.0, 0.0, 0.28))
	draw_circle(Vector2.ZERO, 34.0 * pulse, Color(rim.r, rim.g, rim.b, 0.22))
	# 2.5D extruded coin/orb base
	draw_circle(Vector2(0, 5.0), 29.0, bg.darkened(0.45))
	draw_circle(Vector2.ZERO, 29.0, Color(bg.r, bg.g, bg.b, 0.96))
	draw_circle(Vector2(-5.0, -6.0), 19.0, Color(rim.r, rim.g, rim.b, 0.22))
	draw_arc(Vector2.ZERO, 29.0, 0.0, TAU, 28, rim, 3.2, true)
	draw_arc(Vector2.ZERO, 23.0, -PI * 0.85, -PI * 0.20, 14, Color(1.0, 1.0, 1.0, 0.55), 2.4, true)


func _draw_shield_icon() -> void:
	var pts := PackedVector2Array([
		Vector2(0, -15),
		Vector2(13, -9),
		Vector2(11, 6),
		Vector2(0, 16),
		Vector2(-11, 6),
		Vector2(-13, -9),
	])
	draw_colored_polygon(pts, Color("e0f2fe"))
	draw_colored_polygon(
		PackedVector2Array([Vector2(0, -11), Vector2(8, -6), Vector2(7, 4), Vector2(0, 11)]),
		Color("38bdf8")
	)


func _draw_heart_icon() -> void:
	var c := Color("fff1f2")
	draw_circle(Vector2(-6.5, -4.0), 7.5, c)
	draw_circle(Vector2(6.5, -4.0), 7.5, c)
	draw_colored_polygon(
		PackedVector2Array([
			Vector2(-13.5, -1.5),
			Vector2(13.5, -1.5),
			Vector2(0, 14.5),
		]),
		c
	)


func _draw_magnet_icon() -> void:
	draw_arc(Vector2(0, 2), 10.5, 0.0, PI, 16, Color("f3e8ff"), 6.5, true)
	draw_line(Vector2(-10.5, -10.5), Vector2(-10.5, 3.0), Color("f3e8ff"), 6.5, false)
	draw_line(Vector2(10.5, -10.5), Vector2(10.5, 3.0), Color("f3e8ff"), 6.5, false)
	draw_rect(Rect2(-13.8, -12.5, 6.6, 5.5), Color("ff6b6b"))
	draw_rect(Rect2(7.2, -12.5, 6.6, 5.5), Color("60a5fa"))


func _draw_clock_icon() -> void:
	draw_arc(Vector2.ZERO, 13.5, 0.0, TAU, 24, Color("ecfdf5"), 3.2, true)
	draw_line(Vector2.ZERO, Vector2(0, -8.5), Color("ecfdf5"), 3.2, true)
	draw_line(Vector2.ZERO, Vector2(6.5, 3.5), Color("ecfdf5"), 3.0, true)
	draw_circle(Vector2.ZERO, 2.2, Color("ecfdf5"))


func _draw_space_coin() -> void:
	var pulse := 1.0 + sin(_time * 7.5) * 0.1
	var spin_w := maxf(0.42, absf(cos(_time * 3.4)))
	draw_circle(Vector2.ZERO, 38.0 * pulse, Color(0.76, 0.34, 1.0, 0.25))
	draw_arc(Vector2.ZERO, 32.0 * pulse, _time * 1.8, _time * 1.8 + PI * 1.35, 24, Color(0.92, 0.64, 1.0, 0.65), 2.5, true)

	# Outer rim oval to simulate a spinning cosmic coin
	var outer := PackedVector2Array()
	var inner := PackedVector2Array()
	var segs := 18
	for i in segs:
		var a := float(i) * TAU / float(segs)
		outer.append(Vector2(cos(a) * 24.0 * spin_w, sin(a) * 24.0))
		inner.append(Vector2(cos(a) * 18.0 * spin_w, sin(a) * 18.0))
	draw_colored_polygon(outer, Color("9333ea"))
	draw_colored_polygon(inner, Color("c084fc"))
	var rim_closed := outer.duplicate()
	rim_closed.append(outer[0])
	draw_polyline(rim_closed, Color("f5d0fe"), 3.0, true)

	# Center glowing diamond emblem
	draw_colored_polygon(
		PackedVector2Array([
			Vector2(0, -11.0),
			Vector2(8.0 * spin_w, 0.0),
			Vector2(0, 11.0),
			Vector2(-8.0 * spin_w, 0.0),
		]),
		Color("fdf4ff")
	)
