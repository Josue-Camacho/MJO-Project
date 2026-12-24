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
	var body_c := _with_alpha(s["body"], alpha)
	var wing_c := _with_alpha(s["wing"], alpha)
	var trim_c := _with_alpha(s["trim"], alpha)
	var canopy_bg := _with_alpha(s["canopy_bg"], 0.92 * alpha)
	var canopy_c := _with_alpha(s["canopy"], 0.95 * alpha)
	var flame_out := _with_alpha(s["flame_outer"], 0.85 * alpha)
	var flame_in := _with_alpha(s["flame_inner"], 0.95 * alpha)
	var side_flame := _with_alpha(s["side_flame"], 0.78 * alpha)
	var style := str(s["style"])

	# Exhaust flames
	if draw_flames:
		var speed_boost := clampf(absf(vel_x) / 900.0, 0.0, 1.0)
		var flame_len := (26.0 + speed_boost * 14.0) + sin(time * 42.0) * 7.0
		var inner_len := flame_len * 0.58
		var center_nozzle := Vector2(0.0, 26.0) * scale_factor
		canvas.draw_colored_polygon(
			PackedVector2Array([
				center_nozzle + Vector2(-11, 0) * scale_factor,
				center_nozzle + Vector2(11, 0) * scale_factor,
				center_nozzle + Vector2(0, flame_len + 10.0) * scale_factor,
			]),
			flame_out
		)
		canvas.draw_colored_polygon(
			PackedVector2Array([
				center_nozzle + Vector2(-6, 0) * scale_factor,
				center_nozzle + Vector2(6, 0) * scale_factor,
				center_nozzle + Vector2(0, inner_len + 6.0) * scale_factor,
			]),
			flame_in
		)
		for side_x in [-18.0, 18.0]:
			var nozzle := Vector2(side_x, 34.0) * scale_factor
			var side_len := flame_len * 0.52 + cos(time * 38.0) * 3.5
			canvas.draw_colored_polygon(
				PackedVector2Array([
					nozzle + Vector2(-6, 0) * scale_factor,
					nozzle + Vector2(6, 0) * scale_factor,
					nozzle + Vector2(0, side_len) * scale_factor,
				]),
				side_flame
			)

	# Outer wings per style
	match style:
		"phoenix":
			canvas.draw_colored_polygon(_scaled([Vector2(-8, -30), Vector2(-56, 20), Vector2(-42, 46), Vector2(-10, 26)], scale_factor), wing_c)
			canvas.draw_colored_polygon(_scaled([Vector2(8, -30), Vector2(56, 20), Vector2(42, 46), Vector2(10, 26)], scale_factor), wing_c)
			canvas.draw_colored_polygon(_scaled([Vector2(0, -60), Vector2(18, -10), Vector2(44, 34), Vector2(16, 28), Vector2(0, 18), Vector2(-16, 28), Vector2(-44, 34), Vector2(-18, -10)], scale_factor), body_c)
			canvas.draw_line(Vector2(-18, -2) * scale_factor, Vector2(-50, 22) * scale_factor, trim_c, 3.0 * scale_factor, true)
			canvas.draw_line(Vector2(18, -2) * scale_factor, Vector2(50, 22) * scale_factor, trim_c, 3.0 * scale_factor, true)
			canvas.draw_line(Vector2(-16, 20) * scale_factor, Vector2(-38, 42) * scale_factor, trim_c, 2.5 * scale_factor, true)
			canvas.draw_line(Vector2(16, 20) * scale_factor, Vector2(38, 42) * scale_factor, trim_c, 2.5 * scale_factor, true)
		"twin_tail":
			canvas.draw_colored_polygon(_scaled([Vector2(-14, -18), Vector2(-52, 26), Vector2(-36, 48), Vector2(-24, 48), Vector2(-20, 22)], scale_factor), wing_c)
			canvas.draw_colored_polygon(_scaled([Vector2(14, -18), Vector2(52, 26), Vector2(36, 48), Vector2(24, 48), Vector2(20, 22)], scale_factor), wing_c)
			canvas.draw_colored_polygon(_scaled([Vector2(0, -56), Vector2(22, -6), Vector2(38, 34), Vector2(14, 24), Vector2(0, 32), Vector2(-14, 24), Vector2(-38, 34), Vector2(-22, -6)], scale_factor), body_c)
			canvas.draw_line(Vector2(-30, 12) * scale_factor, Vector2(-30, 44) * scale_factor, trim_c, 3.0 * scale_factor, true)
			canvas.draw_line(Vector2(30, 12) * scale_factor, Vector2(30, 44) * scale_factor, trim_c, 3.0 * scale_factor, true)
		"interceptor":
			canvas.draw_colored_polygon(_scaled([Vector2(-12, -10), Vector2(-54, 40), Vector2(-30, 38), Vector2(-6, 24)], scale_factor), wing_c)
			canvas.draw_colored_polygon(_scaled([Vector2(12, -10), Vector2(54, 40), Vector2(30, 38), Vector2(6, 24)], scale_factor), wing_c)
			canvas.draw_colored_polygon(_scaled([Vector2(-10, -40), Vector2(-22, 8), Vector2(-10, 24), Vector2(0, 24), Vector2(0, -58)], scale_factor), body_c)
			canvas.draw_colored_polygon(_scaled([Vector2(10, -40), Vector2(22, 8), Vector2(10, 24), Vector2(0, 24), Vector2(0, -58)], scale_factor), body_c)
			canvas.draw_line(Vector2(-42, 18) * scale_factor, Vector2(-42, 40) * scale_factor, trim_c, 3.0 * scale_factor, true)
			canvas.draw_line(Vector2(42, 18) * scale_factor, Vector2(42, 40) * scale_factor, trim_c, 3.0 * scale_factor, true)
		"crystal":
			canvas.draw_colored_polygon(_scaled([Vector2(0, -58), Vector2(52, 18), Vector2(24, 42), Vector2(0, 24), Vector2(-24, 42), Vector2(-52, 18)], scale_factor), wing_c)
			canvas.draw_colored_polygon(_scaled([Vector2(0, -54), Vector2(32, 12), Vector2(16, 32), Vector2(0, 20), Vector2(-16, 32), Vector2(-32, 12)], scale_factor), body_c)
			canvas.draw_line(Vector2(0, -54) * scale_factor, Vector2(0, 20) * scale_factor, trim_c, 2.5 * scale_factor, true)
			canvas.draw_line(Vector2(-32, 12) * scale_factor, Vector2(32, 12) * scale_factor, trim_c, 2.2 * scale_factor, true)
		"sleek":
			canvas.draw_colored_polygon(_scaled([Vector2(-8, -28), Vector2(-48, 34), Vector2(-18, 42), Vector2(-4, 24)], scale_factor), wing_c)
			canvas.draw_colored_polygon(_scaled([Vector2(8, -28), Vector2(48, 34), Vector2(18, 42), Vector2(4, 24)], scale_factor), wing_c)
			canvas.draw_colored_polygon(_scaled([Vector2(0, -58), Vector2(19, -8), Vector2(42, 36), Vector2(14, 28), Vector2(0, 20), Vector2(-14, 28), Vector2(-42, 36), Vector2(-19, -8)], scale_factor), body_c)
			canvas.draw_line(Vector2(-18, 6) * scale_factor, Vector2(-34, 34) * scale_factor, trim_c, 3.0 * scale_factor, true)
			canvas.draw_line(Vector2(18, 6) * scale_factor, Vector2(34, 34) * scale_factor, trim_c, 3.0 * scale_factor, true)
		_:
			canvas.draw_colored_polygon(_scaled([Vector2(-10, -24), Vector2(-48, 38), Vector2(-24, 42), Vector2(-4, 24)], scale_factor), wing_c)
			canvas.draw_colored_polygon(_scaled([Vector2(10, -24), Vector2(48, 38), Vector2(24, 42), Vector2(4, 24)], scale_factor), wing_c)
			canvas.draw_colored_polygon(_scaled([Vector2(0, -56), Vector2(22, -4), Vector2(46, 40), Vector2(18, 32), Vector2(0, 22), Vector2(-18, 32), Vector2(-46, 40), Vector2(-22, -4)], scale_factor), body_c)
			canvas.draw_line(Vector2(-20, 12) * scale_factor, Vector2(-38, 36) * scale_factor, trim_c, 3.0 * scale_factor, true)
			canvas.draw_line(Vector2(20, 12) * scale_factor, Vector2(38, 36) * scale_factor, trim_c, 3.0 * scale_factor, true)

	# Nose stripe
	canvas.draw_colored_polygon(
		_scaled([Vector2(0, -56), Vector2(8, -28), Vector2(-8, -28)], scale_factor),
		_with_alpha(s["trim"], 0.92 * alpha)
	)

	# Canopy
	canvas.draw_circle(Vector2(0, -8) * scale_factor, 14.0 * scale_factor, canopy_bg)
	canvas.draw_circle(Vector2(0, -8) * scale_factor, 10.5 * scale_factor, canopy_c)
	canvas.draw_circle(Vector2(-3, -12) * scale_factor, 4.2 * scale_factor, _with_alpha(Color.WHITE, 0.88 * alpha))


static func _scaled(points: Array, factor: float) -> PackedVector2Array:
	var result := PackedVector2Array()
	result.resize(points.size())
	for i in points.size():
		result[i] = Vector2(points[i]) * factor
	return result


static func _with_alpha(color: Color, alpha: float) -> Color:
	return Color(color.r, color.g, color.b, alpha)
