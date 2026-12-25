class_name StarCatcherSkins
extends RefCounted
## Central catalog and vector renderer for player spaceship skins.

const SKINS: Array[Dictionary] = [
	{
		"id": "classic",
		"name": "Caza Celeste",
		"price": 0,
		"style": "classic",
		"body": Color("4fc3f7"),
		"wing": Color("298ad1"),
		"trim": Color("d1f2ff"),
		"canopy_bg": Color("14336b"),
		"canopy": Color("9eeaff"),
		"flame_outer": Color("ff8c29"),
		"flame_inner": Color("fff5a6"),
		"side_flame": Color("52d9ff"),
		"accent": Color("4fc3f7"),
	},
	{
		"id": "emerald",
		"name": "Vanguardia",
		"price": 50,
		"style": "sleek",
		"body": Color("34d399"),
		"wing": Color("059669"),
		"trim": Color("bbf7d0"),
		"canopy_bg": Color("064e3b"),
		"canopy": Color("6ee7b7"),
		"flame_outer": Color("10b981"),
		"flame_inner": Color("ecfdf5"),
		"side_flame": Color("a7f3d0"),
		"accent": Color("34d399"),
	},
	{
		"id": "solar",
		"name": "Fénix Solar",
		"price": 100,
		"style": "phoenix",
		"body": Color("f59e0b"),
		"wing": Color("c2410c"),
		"trim": Color("fef08a"),
		"canopy_bg": Color("451a03"),
		"canopy": Color("fde047"),
		"flame_outer": Color("ef4444"),
		"flame_inner": Color("fef9c3"),
		"side_flame": Color("fb923c"),
		"accent": Color("fbbf24"),
	},
	{
		"id": "nebula",
		"name": "Nébula",
		"price": 100,
		"style": "twin_tail",
		"body": Color("a855f7"),
		"wing": Color("6d28d9"),
		"trim": Color("f0abfc"),
		"canopy_bg": Color("2e1065"),
		"canopy": Color("38bdf8"),
		"flame_outer": Color("c084fc"),
		"flame_inner": Color("fae8ff"),
		"side_flame": Color("e879f9"),
		"accent": Color("c084fc"),
	},
	{
		"id": "crimson",
		"name": "Carmesí",
		"price": 120,
		"style": "interceptor",
		"body": Color("ef4444"),
		"wing": Color("991b1b"),
		"trim": Color("fecaca"),
		"canopy_bg": Color("1f2937"),
		"canopy": Color("fca5a5"),
		"flame_outer": Color("f97316"),
		"flame_inner": Color("fff7ed"),
		"side_flame": Color("f87171"),
		"accent": Color("f87171"),
	},
	{
		"id": "frost",
		"name": "Glacial",
		"price": 150,
		"style": "crystal",
		"body": Color("e0f2fe"),
		"wing": Color("0284c7"),
		"trim": Color("ffffff"),
		"canopy_bg": Color("0c4a6e"),
		"canopy": Color("7dd3fc"),
		"flame_outer": Color("38bdf8"),
		"flame_inner": Color("ffffff"),
		"side_flame": Color("bae6fd"),
		"accent": Color("7dd3fc"),
	},
	{
		"id": "eclipse",
		"name": "Eclipse",
		"price": 200,
		"style": "phoenix",
		"body": Color("1e293b"),
		"wing": Color("0f172a"),
		"trim": Color("ffd54a"),
		"canopy_bg": Color("451a03"),
		"canopy": Color("fbbf24"),
		"flame_outer": Color("f59e0b"),
		"flame_inner": Color("fef08a"),
		"side_flame": Color("ffd54a"),
		"accent": Color("ffd54a"),
	},
]


static func get_skin(skin_id: String) -> Dictionary:
	for s in SKINS:
		if str(s["id"]) == skin_id:
			return s
	return SKINS[0]


static func draw_ship(canvas: CanvasItem, skin_id: String, time: float, vel_x: float, alpha := 1.0, draw_flames := true, scale_factor := 1.0) -> void:
	var s := get_skin(skin_id)
	var bank := clampf(vel_x / 950.0, -1.0, 1.0)
	var body_c := _with_alpha(s["body"], alpha)
	var body_hi := _with_alpha(Color(s["body"]).lightened(0.24), alpha)
	var body_lo := _with_alpha(Color(s["body"]).darkened(0.32), alpha)
	var wing_c := _with_alpha(s["wing"], alpha)
	var hull_dark := _with_alpha(Color(s["wing"]).darkened(0.50), alpha)
	var trim_c := _with_alpha(s["trim"], alpha)
	var canopy_bg := _with_alpha(s["canopy_bg"], 0.94 * alpha)
	var canopy_c := _with_alpha(s["canopy"], 0.96 * alpha)
	var flame_out := _with_alpha(s["flame_outer"], 0.85 * alpha)
	var flame_in := _with_alpha(s["flame_inner"], 0.95 * alpha)
	var side_flame := _with_alpha(s["side_flame"], 0.78 * alpha)
	var style := str(s["style"])

	# Soft 2.5D drop shadow beneath ship
	canvas.draw_colored_polygon(
		_pts25([Vector2(0, -48), Vector2(44, 38), Vector2(0, 28), Vector2(-44, 38)], -2.2, bank, scale_factor, Vector2(4.0, 10.0) * scale_factor),
		_with_alpha(Color(0.01, 0.02, 0.06), 0.34 * alpha)
	)

	# Exhaust flames
	if draw_flames:
		var speed_boost := clampf(absf(vel_x) / 900.0, 0.0, 1.0)
		var flame_len := (26.0 + speed_boost * 14.0) + sin(time * 42.0) * 7.0
		var inner_len := flame_len * 0.58
		var center_nozzle := _p25(Vector2(0.0, 26.0), 0.0, bank, scale_factor)
		canvas.draw_colored_polygon(
			PackedVector2Array([
				center_nozzle + Vector2(-11, 0) * scale_factor,
				center_nozzle + Vector2(11, 0) * scale_factor,
				center_nozzle + Vector2(bank * 4.0, flame_len + 10.0) * scale_factor,
			]),
			flame_out
		)
		canvas.draw_colored_polygon(
			PackedVector2Array([
				center_nozzle + Vector2(-6, 0) * scale_factor,
				center_nozzle + Vector2(6, 0) * scale_factor,
				center_nozzle + Vector2(bank * 2.0, inner_len + 6.0) * scale_factor,
			]),
			flame_in
		)
		for side_x in [-18.0, 18.0]:
			var nozzle := _p25(Vector2(side_x, 34.0), -0.2, bank, scale_factor)
			var side_len := flame_len * 0.52 + cos(time * 38.0) * 3.5
			canvas.draw_colored_polygon(
				PackedVector2Array([
					nozzle + Vector2(-6, 0) * scale_factor,
					nozzle + Vector2(6, 0) * scale_factor,
					nozzle + Vector2(bank * 2.0, side_len) * scale_factor,
				]),
				side_flame
			)

	# 2.5D wing & hull rendering per style (extruded underside + lit/shaded upper facets)
	match style:
		"phoenix":
			var lw := [Vector2(-8, -30), Vector2(-56, 20), Vector2(-42, 46), Vector2(-10, 26)]
			var rw := [Vector2(8, -30), Vector2(56, 20), Vector2(42, 46), Vector2(10, 26)]
			var body := [Vector2(0, -60), Vector2(18, -10), Vector2(44, 34), Vector2(16, 28), Vector2(0, 18), Vector2(-16, 28), Vector2(-44, 34), Vector2(-18, -10)]
			_draw_extruded_poly(canvas, lw, hull_dark, wing_c, bank, scale_factor, -0.4, 1.3)
			_draw_extruded_poly(canvas, rw, hull_dark, wing_c, bank, scale_factor, -0.4, 1.3)
			_draw_extruded_poly(canvas, body, hull_dark, body_c, bank, scale_factor, 0.4, 1.4)
			_draw_ridge_facets(canvas, Vector2(0, -60), Vector2(0, 18), Vector2(-18, -10), Vector2(18, -10), body_hi, body_lo, bank, scale_factor)
			canvas.draw_line(_p25(Vector2(-18, -2), 0.6, bank, scale_factor), _p25(Vector2(-50, 22), -0.2, bank, scale_factor), trim_c, 3.0 * scale_factor, true)
			canvas.draw_line(_p25(Vector2(18, -2), 0.6, bank, scale_factor), _p25(Vector2(50, 22), -0.2, bank, scale_factor), trim_c, 3.0 * scale_factor, true)
		"twin_tail":
			var lw := [Vector2(-14, -18), Vector2(-52, 26), Vector2(-36, 48), Vector2(-24, 48), Vector2(-20, 22)]
			var rw := [Vector2(14, -18), Vector2(52, 26), Vector2(36, 48), Vector2(24, 48), Vector2(20, 22)]
			var body := [Vector2(0, -56), Vector2(22, -6), Vector2(38, 34), Vector2(14, 24), Vector2(0, 32), Vector2(-14, 24), Vector2(-38, 34), Vector2(-22, -6)]
			_draw_extruded_poly(canvas, lw, hull_dark, wing_c, bank, scale_factor, -0.4, 1.3)
			_draw_extruded_poly(canvas, rw, hull_dark, wing_c, bank, scale_factor, -0.4, 1.3)
			_draw_extruded_poly(canvas, body, hull_dark, body_c, bank, scale_factor, 0.4, 1.4)
			_draw_ridge_facets(canvas, Vector2(0, -56), Vector2(0, 32), Vector2(-22, -6), Vector2(22, -6), body_hi, body_lo, bank, scale_factor)
			canvas.draw_line(_p25(Vector2(-30, 12), 0.4, bank, scale_factor), _p25(Vector2(-30, 44), 0.1, bank, scale_factor), trim_c, 3.0 * scale_factor, true)
			canvas.draw_line(_p25(Vector2(30, 12), 0.4, bank, scale_factor), _p25(Vector2(30, 44), 0.1, bank, scale_factor), trim_c, 3.0 * scale_factor, true)
		"interceptor":
			var lw := [Vector2(-12, -10), Vector2(-54, 40), Vector2(-30, 38), Vector2(-6, 24)]
			var rw := [Vector2(12, -10), Vector2(54, 40), Vector2(30, 38), Vector2(6, 24)]
			var body := [Vector2(0, -58), Vector2(10, -40), Vector2(22, 8), Vector2(10, 24), Vector2(-10, 24), Vector2(-22, 8), Vector2(-10, -40)]
			_draw_extruded_poly(canvas, lw, hull_dark, wing_c, bank, scale_factor, -0.4, 1.3)
			_draw_extruded_poly(canvas, rw, hull_dark, wing_c, bank, scale_factor, -0.4, 1.3)
			_draw_extruded_poly(canvas, body, hull_dark, body_c, bank, scale_factor, 0.4, 1.4)
			_draw_ridge_facets(canvas, Vector2(0, -58), Vector2(0, 24), Vector2(-22, 8), Vector2(22, 8), body_hi, body_lo, bank, scale_factor)
			canvas.draw_line(_p25(Vector2(-42, 18), 0.2, bank, scale_factor), _p25(Vector2(-42, 40), -0.1, bank, scale_factor), trim_c, 3.0 * scale_factor, true)
			canvas.draw_line(_p25(Vector2(42, 18), 0.2, bank, scale_factor), _p25(Vector2(42, 40), -0.1, bank, scale_factor), trim_c, 3.0 * scale_factor, true)
		"crystal":
			var outer := [Vector2(0, -58), Vector2(52, 18), Vector2(24, 42), Vector2(0, 24), Vector2(-24, 42), Vector2(-52, 18)]
			var inner := [Vector2(0, -54), Vector2(32, 12), Vector2(16, 32), Vector2(0, 20), Vector2(-16, 32), Vector2(-32, 12)]
			_draw_extruded_poly(canvas, outer, hull_dark, wing_c, bank, scale_factor, -0.3, 1.3)
			_draw_extruded_poly(canvas, inner, hull_dark, body_c, bank, scale_factor, 0.5, 1.4)
			_draw_ridge_facets(canvas, Vector2(0, -54), Vector2(0, 20), Vector2(-32, 12), Vector2(32, 12), body_hi, body_lo, bank, scale_factor)
			canvas.draw_line(_p25(Vector2(0, -54), 1.1, bank, scale_factor), _p25(Vector2(0, 20), 0.8, bank, scale_factor), trim_c, 2.5 * scale_factor, true)
			canvas.draw_line(_p25(Vector2(-32, 12), 0.4, bank, scale_factor), _p25(Vector2(32, 12), 0.4, bank, scale_factor), trim_c, 2.2 * scale_factor, true)
		"sleek":
			var lw := [Vector2(-8, -28), Vector2(-48, 34), Vector2(-18, 42), Vector2(-4, 24)]
			var rw := [Vector2(8, -28), Vector2(48, 34), Vector2(18, 42), Vector2(4, 24)]
			var body := [Vector2(0, -58), Vector2(19, -8), Vector2(42, 36), Vector2(14, 28), Vector2(0, 20), Vector2(-14, 28), Vector2(-42, 36), Vector2(-19, -8)]
			_draw_extruded_poly(canvas, lw, hull_dark, wing_c, bank, scale_factor, -0.4, 1.3)
			_draw_extruded_poly(canvas, rw, hull_dark, wing_c, bank, scale_factor, -0.4, 1.3)
			_draw_extruded_poly(canvas, body, hull_dark, body_c, bank, scale_factor, 0.4, 1.4)
			_draw_ridge_facets(canvas, Vector2(0, -58), Vector2(0, 20), Vector2(-19, -8), Vector2(19, -8), body_hi, body_lo, bank, scale_factor)
			canvas.draw_line(_p25(Vector2(-18, 6), 0.5, bank, scale_factor), _p25(Vector2(-34, 34), 0.0, bank, scale_factor), trim_c, 3.0 * scale_factor, true)
			canvas.draw_line(_p25(Vector2(18, 6), 0.5, bank, scale_factor), _p25(Vector2(34, 34), 0.0, bank, scale_factor), trim_c, 3.0 * scale_factor, true)
		_:
			var lw := [Vector2(-10, -24), Vector2(-48, 38), Vector2(-24, 42), Vector2(-4, 24)]
			var rw := [Vector2(10, -24), Vector2(48, 38), Vector2(24, 42), Vector2(4, 24)]
			var body := [Vector2(0, -56), Vector2(22, -4), Vector2(46, 40), Vector2(18, 32), Vector2(0, 22), Vector2(-18, 32), Vector2(-46, 40), Vector2(-22, -4)]
			_draw_extruded_poly(canvas, lw, hull_dark, wing_c, bank, scale_factor, -0.4, 1.3)
			_draw_extruded_poly(canvas, rw, hull_dark, wing_c, bank, scale_factor, -0.4, 1.3)
			_draw_extruded_poly(canvas, body, hull_dark, body_c, bank, scale_factor, 0.4, 1.4)
			_draw_ridge_facets(canvas, Vector2(0, -56), Vector2(0, 22), Vector2(-22, -4), Vector2(22, -4), body_hi, body_lo, bank, scale_factor)
			canvas.draw_line(_p25(Vector2(-20, 12), 0.5, bank, scale_factor), _p25(Vector2(-38, 36), 0.0, bank, scale_factor), trim_c, 3.0 * scale_factor, true)
			canvas.draw_line(_p25(Vector2(20, 12), 0.5, bank, scale_factor), _p25(Vector2(38, 36), 0.0, bank, scale_factor), trim_c, 3.0 * scale_factor, true)

	# Recessed metallic engine nozzles
	for nx in [-18.0, 0.0, 18.0]:
		var ny := 26.0 if nx == 0.0 else 33.0
		var nr := 7.0 if nx == 0.0 else 5.0
		var np := _p25(Vector2(nx, ny), 0.1, bank, scale_factor)
		canvas.draw_rect(Rect2(np + Vector2(-nr, -3.5) * scale_factor, Vector2(nr * 2.0, 6.5) * scale_factor), hull_dark)
		canvas.draw_rect(Rect2(np + Vector2(-nr * 0.75, -1.5) * scale_factor, Vector2(nr * 1.5, 3.0) * scale_factor), trim_c)

	# Elevated nose spine highlight
	canvas.draw_colored_polygon(
		_pts25([Vector2(0, -56), Vector2(7, -28), Vector2(-7, -28)], 1.0, bank, scale_factor),
		_with_alpha(s["trim"], 0.92 * alpha)
	)

	# Raised 3D glass canopy dome
	var c_base := _p25(Vector2(0, -8), 0.9, bank, scale_factor)
	var c_top := _p25(Vector2(0, -10), 1.5, bank, scale_factor)
	canvas.draw_circle(c_base + Vector2(0, 3.0) * scale_factor, 15.0 * scale_factor, hull_dark)
	canvas.draw_circle(c_base, 14.0 * scale_factor, canopy_bg)
	canvas.draw_circle(c_top, 10.2 * scale_factor, canopy_c)
	canvas.draw_arc(c_top, 8.2 * scale_factor, -PI * 0.85, -PI * 0.15, 12, _with_alpha(Color.WHITE, 0.75 * alpha), 2.2 * scale_factor, true)
	canvas.draw_circle(c_top + Vector2(-3.2, -3.6) * scale_factor, 3.6 * scale_factor, _with_alpha(Color.WHITE, 0.90 * alpha))


static func _p25(pt: Vector2, z: float, bank: float, scale_factor: float) -> Vector2:
	var foreshorten := 1.0 - absf(bank) * 0.18
	return Vector2(pt.x * foreshorten + z * bank * 6.5, pt.y - z * 2.2) * scale_factor


static func _pts25(points: Array, z: float, bank: float, scale_factor: float, offset := Vector2.ZERO) -> PackedVector2Array:
	var result := PackedVector2Array()
	result.resize(points.size())
	for i in points.size():
		result[i] = _p25(Vector2(points[i]), z, bank, scale_factor) + offset
	return result


static func _draw_extruded_poly(canvas: CanvasItem, points: Array, under_col: Color, top_col: Color, bank: float, scale_factor: float, z_top: float, depth: float) -> void:
	var z_bot := z_top - depth
	canvas.draw_colored_polygon(_pts25(points, z_bot, bank, scale_factor, Vector2(0, 3.5) * scale_factor), under_col)
	canvas.draw_colored_polygon(_pts25(points, z_top, bank, scale_factor), top_col)


static func _draw_ridge_facets(canvas: CanvasItem, nose: Vector2, tail: Vector2, left_pt: Vector2, right_pt: Vector2, hi_col: Color, lo_col: Color, bank: float, scale_factor: float) -> void:
	var lit_left := _pts25([nose, tail, left_pt], 0.8, bank, scale_factor)
	var lit_right := _pts25([nose, right_pt, tail], 0.8, bank, scale_factor)
	canvas.draw_colored_polygon(lit_left, hi_col)
	canvas.draw_colored_polygon(lit_right, lo_col)


static func _scaled(points: Array, factor: float) -> PackedVector2Array:
	var result := PackedVector2Array()
	result.resize(points.size())
	for i in points.size():
		result[i] = Vector2(points[i]) * factor
	return result


static func _with_alpha(color: Color, alpha: float) -> Color:
	return Color(color.r, color.g, color.b, alpha)
