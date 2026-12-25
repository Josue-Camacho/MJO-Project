class_name StarCatcherEffects
extends Node2D
## Visual juice layer: particle bursts, expanding rings, floating score labels, and screen flash.

var _particles: Array[Dictionary] = []
var _rings: Array[Dictionary] = []
var _texts: Array[Dictionary] = []
var _explosions: Array[Dictionary] = []
var _flash_color := Color(1.0, 0.2, 0.2, 0.0)
var _flash_alpha := 0.0


func _ready() -> void:
	z_index = 20


func clear_all() -> void:
	_particles.clear()
	_rings.clear()
	_texts.clear()
	_explosions.clear()
	_flash_alpha = 0.0
	queue_redraw()


func spawn_burst(pos: Vector2, color: Color, count := 12, speed_min := 90.0, speed_max := 290.0, size_max := 7.5) -> void:
	for i in count:
		var angle := randf_range(0.0, TAU)
		var spd := randf_range(speed_min, speed_max)
		_particles.append({
			"pos": pos,
			"vel": Vector2.from_angle(angle) * spd,
			"radius": randf_range(2.8, size_max),
			"color": color.lightened(randf_range(0.0, 0.28)),
			"life": 0.0,
			"max_life": randf_range(0.32, 0.68),
			"gravity": 180.0,
		})


func spawn_confetti(center: Vector2, count := 38) -> void:
	var palette := [
		Color("ffd54a"),
		Color("4fc3f7"),
		Color("ff6b6b"),
		Color("4ade80"),
		Color("c084fc"),
		Color("ffffff"),
	]
	for i in count:
		var angle := randf_range(-PI * 0.92, -PI * 0.08)
		var spd := randf_range(220.0, 560.0)
		_particles.append({
			"pos": center + Vector2(randf_range(-80.0, 80.0), randf_range(-30.0, 30.0)),
			"vel": Vector2.from_angle(angle) * spd,
			"radius": randf_range(4.0, 8.5),
			"color": palette[i % palette.size()],
			"life": 0.0,
			"max_life": randf_range(0.85, 1.55),
			"gravity": 420.0,
		})


func spawn_ring(pos: Vector2, color: Color, end_radius := 86.0, duration := 0.36) -> void:
	_rings.append({
		"pos": pos,
		"color": color,
		"radius": 18.0,
		"end_radius": end_radius,
		"life": 0.0,
		"max_life": duration,
	})


func spawn_ship_explosion(pos: Vector2, ship_color := Color("4fc3f7")) -> void:
	# Multi-stage retro pixel fireball + expanding shockwaves + debris chunks
	_explosions.append({
		"pos": pos,
		"life": 0.0,
		"max_life": 0.72,
	})
	spawn_ring(pos, Color("fff59d"), 148.0, 0.42)
	spawn_ring(pos, Color("ff7043"), 195.0, 0.62)

	var fire_palette := [
		Color("ffffff"),
		Color("fff59d"),
		Color("ffab00"),
		Color("ff5722"),
		Color("ef4444"),
	]
	# Pixel fire bursts (square blocks)
	for i in 34:
		var angle := randf_range(0.0, TAU)
		var spd := randf_range(110.0, 480.0)
		_particles.append({
			"pos": pos + Vector2(randf_range(-10.0, 10.0), randf_range(-10.0, 10.0)),
			"vel": Vector2.from_angle(angle) * spd,
			"radius": randf_range(7.0, 16.0),
			"color": fire_palette[i % fire_palette.size()],
			"life": 0.0,
			"max_life": randf_range(0.32, 0.74),
			"gravity": 90.0,
			"square": true,
		})
	# Ship hull debris chunks matching equipped skin color
	for i in 12:
		var angle := randf_range(0.0, TAU)
		var spd := randf_range(140.0, 420.0)
		_particles.append({
			"pos": pos + Vector2(randf_range(-14.0, 14.0), randf_range(-14.0, 14.0)),
			"vel": Vector2.from_angle(angle) * spd,
			"radius": randf_range(6.0, 13.0),
			"color": ship_color.lightened(randf_range(-0.15, 0.25)),
			"life": 0.0,
			"max_life": randf_range(0.45, 0.85),
			"gravity": 260.0,
			"square": true,
		})
	# Rising dark smoke puffs
	for i in 12:
		var angle := randf_range(0.0, TAU)
		var spd := randf_range(40.0, 150.0)
		_particles.append({
			"pos": pos + Vector2(randf_range(-18.0, 18.0), randf_range(-18.0, 18.0)),
			"vel": Vector2.from_angle(angle) * spd + Vector2(0, -60.0),
			"radius": randf_range(12.0, 22.0),
			"color": Color(0.28, 0.30, 0.38, 0.85),
			"life": 0.0,
			"max_life": randf_range(0.55, 0.92),
			"gravity": -45.0,
			"square": true,
		})


func spawn_text(pos: Vector2, text: String, color := Color("ffd54a"), font_size := 30, rise_speed := 95.0) -> void:
	_texts.append({
		"pos": pos,
		"text": text,
		"color": color,
		"font_size": font_size,
		"rise": rise_speed,
		"life": 0.0,
		"max_life": 0.95,
	})


func flash_screen(color: Color, alpha := 0.35) -> void:
	_flash_color = color
	_flash_alpha = alpha


func _process(delta: float) -> void:
	var dirty := false
	if _flash_alpha > 0.0:
		_flash_alpha = maxf(0.0, _flash_alpha - delta * 1.4)
		dirty = true

	var i := _particles.size() - 1
	while i >= 0:
		var p := _particles[i]
		p["life"] = float(p["life"]) + delta
		if float(p["life"]) >= float(p["max_life"]):
			_particles.remove_at(i)
		else:
			var vel: Vector2 = p["vel"]
			vel.y += float(p["gravity"]) * delta
			p["vel"] = vel
			p["pos"] = Vector2(p["pos"]) + vel * delta
			_particles[i] = p
		dirty = true
		i -= 1

	var r := _rings.size() - 1
	while r >= 0:
		var ring := _rings[r]
		ring["life"] = float(ring["life"]) + delta
		if float(ring["life"]) >= float(ring["max_life"]):
			_rings.remove_at(r)
		else:
			_rings[r] = ring
		dirty = true
		r -= 1

	var t := _texts.size() - 1
	while t >= 0:
		var txt := _texts[t]
		txt["life"] = float(txt["life"]) + delta
		if float(txt["life"]) >= float(txt["max_life"]):
			_texts.remove_at(t)
		else:
			var pos: Vector2 = txt["pos"]
			pos.y -= float(txt["rise"]) * delta * (1.0 - float(txt["life"]) / float(txt["max_life"]) * 0.45)
			txt["pos"] = pos
			_texts[t] = txt
		dirty = true
		t -= 1

	var e := _explosions.size() - 1
	while e >= 0:
		var ex := _explosions[e]
		ex["life"] = float(ex["life"]) + delta
		if float(ex["life"]) >= float(ex["max_life"]):
			_explosions.remove_at(e)
		else:
			_explosions[e] = ex
		dirty = true
		e -= 1

	if dirty:
		queue_redraw()


func _draw() -> void:
	if _flash_alpha > 0.0:
		var c := _flash_color
		c.a = _flash_alpha
		draw_rect(Rect2(Vector2.ZERO, get_viewport_rect().size), c)

	for ring in _rings:
		var ratio := float(ring["life"]) / float(ring["max_life"])
		var eased := 1.0 - pow(1.0 - ratio, 3.0)
		var rad := lerpf(18.0, float(ring["end_radius"]), eased)
		var c: Color = ring["color"]
		c.a = (1.0 - ratio) * 0.85
		draw_arc(ring["pos"], rad, 0.0, TAU, 36, c, maxf(1.5, 5.0 * (1.0 - ratio)), true)

	for ex in _explosions:
		var t := float(ex["life"]) / float(ex["max_life"])
		var center: Vector2 = ex["pos"]
		# Stepped 8-bit frame timing for snappy retro look
		var frame := int(floor(t * 9.0))
		var ft := float(frame) / 8.0
		if ft <= 1.0:
			var outer_r := lerpf(28.0, 96.0, sqrt(clampf(ft, 0.0, 1.0))) * (1.0 - maxf(0.0, ft - 0.65) * 1.1)
			var alpha := clampf(1.0 - maxf(0.0, ft - 0.45) / 0.55, 0.0, 1.0)
			if outer_r > 2.0 and alpha > 0.0:
				var outer_col := Color("ef4444") if ft > 0.35 else Color("ff9800")
				outer_col.a = alpha
				draw_circle(center, outer_r, outer_col)
				# Clustered retro fireball lobes
				for k in 6:
					var a := float(k) * TAU / 6.0 + float(frame) * 0.45
					var lobe_off := Vector2.from_angle(a) * (outer_r * 0.55)
					var lobe_r := outer_r * (0.48 if k % 2 == 0 else 0.36)
					var lobe_col := Color("ff5722") if k % 2 == 0 else Color("ffab00")
					lobe_col.a = alpha
					draw_circle(center + lobe_off, lobe_r, lobe_col)
				# Hot yellow & white inner flash core during early frames
				if ft < 0.6:
					var core_r := outer_r * (0.68 - ft * 0.6)
					draw_circle(center, maxf(4.0, core_r), Color(1.0, 0.94, 0.45, alpha))
				if ft < 0.28:
					draw_circle(center, maxf(6.0, outer_r * 0.46), Color(1.0, 1.0, 1.0, 1.0))

	for p in _particles:
		var ratio := float(p["life"]) / float(p["max_life"])
		var c: Color = p["color"]
		c.a = (1.0 - ratio * ratio) * c.a
		var rad := float(p["radius"]) * (1.0 - ratio * 0.55)
		if p.get("square", false):
			var s := rad * 1.4
			var pos: Vector2 = p["pos"]
			draw_rect(Rect2(pos - Vector2(s * 0.5, s * 0.5), Vector2(s, s)), c)
		else:
			draw_circle(p["pos"], rad, c)

	var font := StarCatcherUIStyle.get_heading_font()
	for txt in _texts:
		var ratio := float(txt["life"]) / float(txt["max_life"])
		var alpha := 1.0 if ratio < 0.55 else 1.0 - (ratio - 0.55) / 0.45
		var c: Color = txt["color"]
		c.a = alpha
		var outline := Color(0.03, 0.04, 0.08, alpha * 0.90)
		var size := int(txt["font_size"])
		var text_str := str(txt["text"])
		var pos: Vector2 = txt["pos"]
		var str_w := font.get_string_size(text_str, HORIZONTAL_ALIGNMENT_CENTER, -1, size).x
		var draw_pos := pos - Vector2(str_w * 0.5, 0.0)
		draw_string_outline(font, draw_pos, text_str, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 5, outline)
		draw_string(font, draw_pos, text_str, HORIZONTAL_ALIGNMENT_LEFT, -1, size, c)
