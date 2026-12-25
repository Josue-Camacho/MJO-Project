class_name StarCatcherBoss
extends Area2D
## Elaborate 2.5D galaxy boss with dramatic arrival, multi-phase movement, attack signals, and hit flash.

signal hp_changed(current: int, maximum: int)
signal defeated(boss: StarCatcherBoss)
signal fire_requested(kind: StarCatcherObject.Kind, origin: Vector2, vx: float, vy: float)
signal intro_finished()

var boss_id := "asteroid_titan"
var boss_name := "TITÁN ASTEROIDE"
var boss_subtitle := "COLOSO DE MAGMA Y ROCA"
var max_hp := 32
var hp := 32
var accent := Color("38bdf8")
var active := false
var arriving := true
var motion_paused := false

var _target_y := 275.0
var _time := 0.0
var _hit_flash := 0.0
var _attack_timer := 1.45
var _phase_pattern := 0
var _viewport_w := 720.0
var _enraged := false
var _intro_hold := 1.35


func setup(galaxy_data: Dictionary, viewport_w: float) -> void:
	boss_id = str(galaxy_data["boss_id"])
	boss_name = str(galaxy_data["boss_name"])
	boss_subtitle = str(galaxy_data.get("boss_subtitle", "JEFE GALÁCTICO"))
	max_hp = int(galaxy_data["boss_hp"])
	hp = max_hp
	accent = galaxy_data["accent"]
	_viewport_w = viewport_w
	position = Vector2(viewport_w * 0.5, -210.0)
	arriving = true
	active = true
	_enraged = false
	_attack_timer = 1.25
	_intro_hold = 1.35
	queue_redraw()


func take_damage(amount: int) -> void:
	if not active or hp <= 0 or arriving:
		return
	hp = maxi(0, hp - amount)
	_hit_flash = 0.14
	if not _enraged and hp <= int(max_hp * 0.48) and hp > 0:
		_enraged = true
	hp_changed.emit(hp, max_hp)
	queue_redraw()
	if hp <= 0:
		active = false
		defeated.emit(self)


func _physics_process(delta: float) -> void:
	if motion_paused or not active:
		return
	_time += delta
	if _hit_flash > 0.0:
		_hit_flash = maxf(0.0, _hit_flash - delta)

	if arriving:
		position.y = move_toward(position.y, _target_y, 240.0 * delta)
		if is_equal_approx(position.y, _target_y):
			_intro_hold -= delta
			if _intro_hold <= 0.0:
				arriving = false
				intro_finished.emit()
		queue_redraw()
		return

	var patrol_speed := 1.35 if _enraged else 0.92
	var amp := _viewport_w * 0.28
	position.x = _viewport_w * 0.5 + sin(_time * patrol_speed) * amp
	position.y = _target_y + sin(_time * 2.1) * 14.0

	_attack_timer -= delta
	if _attack_timer <= 0.0:
		_perform_attack()
		var base_cd := 1.15
		match boss_id:
			"solar_dragon":
				base_cd = 1.0
			"quantum_sentinel":
				base_cd = 0.95
			"void_emperor":
				base_cd = 0.85
		_attack_timer = base_cd * (0.72 if _enraged else 1.0)

	queue_redraw()


func _perform_attack() -> void:
	_phase_pattern += 1
	var muzzle := position + Vector2(0, 78.0)
	var base_vy := 360.0 + (75.0 if _enraged else 0.0)

	if _phase_pattern % 3 == 0:
		var reward_kind := StarCatcherObject.Kind.GOLD_STAR if (_phase_pattern % 6 == 0) else StarCatcherObject.Kind.STAR
		fire_requested.emit(reward_kind, muzzle + Vector2(randf_range(-100, 100), 10), 0.0, 290.0)
		return

	match boss_id:
		"asteroid_titan":
			fire_requested.emit(StarCatcherObject.Kind.ROCK, muzzle, 0.0, base_vy)
			if _enraged:
				fire_requested.emit(StarCatcherObject.Kind.ROCK, muzzle + Vector2(-78, -10), -75.0, base_vy * 0.92)
				fire_requested.emit(StarCatcherObject.Kind.ROCK, muzzle + Vector2(78, -10), 75.0, base_vy * 0.92)
		"solar_dragon":
			if _phase_pattern % 2 == 0:
				fire_requested.emit(StarCatcherObject.Kind.ROCK, muzzle + Vector2(-92, 0), -45.0, base_vy * 1.05)
				fire_requested.emit(StarCatcherObject.Kind.ROCK, muzzle + Vector2(92, 0), 45.0, base_vy * 1.05)
			else:
				fire_requested.emit(StarCatcherObject.Kind.ROCK, muzzle, 0.0, base_vy * 1.15)
		"quantum_sentinel":
			var spread := 130.0 if _enraged else 95.0
			fire_requested.emit(StarCatcherObject.Kind.ROCK, muzzle + Vector2(-50, 0), -spread, base_vy * 0.95)
			fire_requested.emit(StarCatcherObject.Kind.ROCK, muzzle + Vector2(50, 0), spread, base_vy * 0.95)
			if _enraged:
				fire_requested.emit(StarCatcherObject.Kind.ROCK, muzzle, 0.0, base_vy * 1.1)
		_:
			fire_requested.emit(StarCatcherObject.Kind.ROCK, muzzle, 0.0, base_vy * 1.15)
			fire_requested.emit(StarCatcherObject.Kind.ROCK, muzzle + Vector2(-98, -14), -90.0, base_vy)
			fire_requested.emit(StarCatcherObject.Kind.ROCK, muzzle + Vector2(98, -14), 90.0, base_vy)


func _draw() -> void:
	var flash := _hit_flash > 0.0
	var core_glow := Color("ff3d57") if _enraged else accent
	var pulse := 1.0 + sin(_time * 6.0) * 0.08

	# Boss aura
	draw_circle(Vector2.ZERO, 136.0 * pulse, Color(core_glow.r, core_glow.g, core_glow.b, 0.14))
	draw_circle(Vector2.ZERO, 96.0 * pulse, Color(core_glow.r, core_glow.g, core_glow.b, 0.12))

	match boss_id:
		"asteroid_titan":
			_draw_asteroid_titan(flash, core_glow)
		"solar_dragon":
			_draw_solar_dragon(flash, core_glow)
		"quantum_sentinel":
			_draw_quantum_sentinel(flash, core_glow)
		_:
			_draw_void_emperor(flash, core_glow)


func _draw_extruded(pts: PackedVector2Array, top_col: Color, dark_col: Color, depth := Vector2(0, 12)) -> void:
	var under := PackedVector2Array()
	for p in pts:
		under.append(p + depth)
	draw_colored_polygon(under, dark_col)
	draw_colored_polygon(pts, top_col)


func _draw_asteroid_titan(flash: bool, glow: Color) -> void:
	var base := Color.WHITE if flash else Color("6d4c41")
	var lit := Color.WHITE if flash else Color("a17868")
	var dark := Color("cbd5e1") if flash else Color("3e2520")
	var magma := Color("ffab00") if _enraged else Color("ff7043")
	var bob := sin(_time * 3.2) * 5.0

	# Massive rocky shoulder pauldrons
	for side in [-1.0, 1.0]:
		var pauldron := PackedVector2Array([
			Vector2(side * 68, -62 + bob),
			Vector2(side * 144, -44 + bob),
			Vector2(side * 158, 18 + bob),
			Vector2(side * 112, 56 + bob),
			Vector2(side * 64, 24 + bob),
		])
		_draw_extruded(pauldron, lit if side < 0 else base, dark, Vector2(0, 12))
		draw_line(Vector2(side * 82, -32 + bob), Vector2(side * 136, -6 + bob), magma, 4.0, true)

	# Main jagged colossus torso & horned brow
	var pts := PackedVector2Array([
		Vector2(0, -104), Vector2(46, -88), Vector2(88, -62), Vector2(120, -12),
		Vector2(102, 56), Vector2(46, 90), Vector2(0, 78), Vector2(-46, 90),
		Vector2(-102, 56), Vector2(-120, -12), Vector2(-88, -62), Vector2(-46, -88),
	])
	_draw_extruded(pts, base, dark, Vector2(0, 14))
	draw_colored_polygon(PackedVector2Array([pts[11], pts[0], pts[1], pts[2], Vector2(0, -24), pts[10]]), lit)
	draw_colored_polygon(PackedVector2Array([pts[5], pts[6], pts[7], Vector2(0, 22)]), dark)

	# Jagged rock horns / crown
	for side in [-1.0, 1.0]:
		var horn := PackedVector2Array([
			Vector2(side * 34, -84),
			Vector2(side * 66, -122),
			Vector2(side * 76, -70),
		])
		_draw_extruded(horn, lit, dark, Vector2(0, 8))

	# Pulsing magma fissures
	var fissure_a := 0.72 + 0.28 * sin(_time * 7.0)
	var fissure_c := Color(magma.r, magma.g, magma.b, fissure_a)
	draw_line(Vector2(-78, -38), Vector2(-18, -6), fissure_c, 5.5, true)
	draw_line(Vector2(78, -38), Vector2(18, -6), fissure_c, 5.5, true)
	draw_line(Vector2(-56, 36), Vector2(-18, 48), fissure_c, 4.5, true)
	draw_line(Vector2(56, 36), Vector2(18, 48), fissure_c, 4.5, true)

	# Glowing visor eyes
	for ex in [-38.0, 38.0]:
		var eye_c := Color("ff3d57") if _enraged else Color("38bdf8")
		draw_circle(Vector2(ex, -8), 18.0, dark)
		draw_circle(Vector2(ex, -10), 14.0, eye_c)
		draw_circle(Vector2(ex - 4, -14), 4.5, Color.WHITE)

	# 3D molten chest reactor
	draw_circle(Vector2(0, 40), 28.0, dark)
	draw_circle(Vector2(0, 38), 22.0, magma)
	draw_circle(Vector2(0, 38), 13.0, glow)
	draw_circle(Vector2(-4, 34), 6.0, Color.WHITE)

	# 3 orbiting 2.5D cratered moons
	for i in 3:
		var a := _time * 2.1 + float(i) * TAU / 3.0
		var op := Vector2(cos(a) * 165.0, sin(a) * 48.0)
		draw_circle(op + Vector2(2, 5), 20.0, Color("2e1915"))
		draw_circle(op, 20.0, Color("8d6e63"))
		draw_circle(op + Vector2(-5, -5), 10.0, Color("b8978a"))
		draw_circle(op + Vector2(4, 4), 4.5, Color("4a2f28"))
		draw_arc(op, 20.0, 0.0, TAU, 16, Color("3e2520"), 2.5, true)


func _draw_solar_dragon(flash: bool, glow: Color) -> void:
	var body := Color.WHITE if flash else Color("b91c1c")
	var body_hi := Color.WHITE if flash else Color("ef4444")
	var wing := Color("f8fafc") if flash else Color("7f1d1d")
	var wing_mem := Color("e2e8f0") if flash else Color("f97316")
	var dark := Color("cbd5e1") if flash else Color("450a0a")
	var gold := Color("ffe81f")
	var flap := sin(_time * 4.4) * 22.0

	# Articulated flapping 2.5D solar wings
	for side in [-1.0, 1.0]:
		var w_pts := PackedVector2Array([
			Vector2(side * 24, -36),
			Vector2(side * 124, -76 + flap),
			Vector2(side * 184, -18 + flap * 1.15),
			Vector2(side * 148, 52 + flap * 0.7),
			Vector2(side * 96, 28 + flap * 0.4),
			Vector2(side * 42, 42),
		])
		_draw_extruded(w_pts, wing, dark, Vector2(0, 11))
		# Inner solar-plasma wing membrane
		var mem := PackedVector2Array([
			Vector2(side * 38, -22),
			Vector2(side * 118, -54 + flap * 0.9),
			Vector2(side * 156, -12 + flap),
			Vector2(side * 122, 34 + flap * 0.6),
			Vector2(side * 46, 24),
		])
		draw_colored_polygon(mem, Color(wing_mem.r, wing_mem.g, wing_mem.b, 0.72))
		# Wing bone spars
		draw_line(Vector2(side * 28, -28), Vector2(side * 176, -16 + flap * 1.1), gold, 4.0, true)
		draw_line(Vector2(side * 44, 0), Vector2(side * 140, 44 + flap * 0.65), gold, 3.0, true)

	# Segmented armored dragon torso & tail crest
	var hull := PackedVector2Array([
		Vector2(0, -104), Vector2(42, -56), Vector2(68, -4), Vector2(56, 58),
		Vector2(0, 94), Vector2(-56, 58), Vector2(-68, -4), Vector2(-42, -56),
	])
	_draw_extruded(hull, body, dark, Vector2(0, 12))
	draw_colored_polygon(PackedVector2Array([Vector2(0, -104), Vector2(0, 94), Vector2(-56, 58), Vector2(-68, -4), Vector2(-42, -56)]), body_hi)

	# Dragon horns & solar crest
	for side in [-1.0, 1.0]:
		var horn := PackedVector2Array([
			Vector2(side * 22, -74),
			Vector2(side * 58, -116),
			Vector2(side * 46, -54),
		])
		_draw_extruded(horn, gold, dark, Vector2(0, 6))
		# Fangs
		draw_colored_polygon(PackedVector2Array([
			Vector2(side * 16, 48), Vector2(side * 28, 72), Vector2(side * 6, 56),
		]), Color.WHITE)

	# Glowing dragon eyes
	for side in [-1.0, 1.0]:
		draw_circle(Vector2(side * 26, -24), 14.0, dark)
		draw_circle(Vector2(side * 26, -26), 11.0, gold)
		draw_circle(Vector2(side * 26, -26), 5.0, Color("ff3d57") if _enraged else Color.WHITE)

	# Beating stellar furnace core
	var beat := 1.0 + sin(_time * 8.0) * 0.12
	draw_circle(Vector2(0, 26), 30.0 * beat, dark)
	draw_circle(Vector2(0, 24), 24.0 * beat, Color("f97316"))
	draw_circle(Vector2(0, 24), 15.0 * beat, gold)
	draw_circle(Vector2(-4, 19), 7.0, Color.WHITE)


func _draw_quantum_sentinel(flash: bool, glow: Color) -> void:
	var armor := Color.WHITE if flash else Color("0f766e")
	var lit := Color.WHITE if flash else Color("2dd4bf")
	var inner := Color("e2e8f0") if flash else Color("115e59")
	var dark := Color("94a3b8") if flash else Color("042f2e")
	var cyan := Color("a7f3d0")

	# 3 counter-rotating 2.5D energy rings + orbiting quantum nodes
	draw_arc(Vector2(0, 7), 132.0, _time * 1.3, _time * 1.3 + PI * 1.55, 36, Color(glow.r, glow.g, glow.b, 0.30), 7.0, true)
	draw_arc(Vector2.ZERO, 132.0, _time * 1.3, _time * 1.3 + PI * 1.55, 36, glow, 6.5, true)
	draw_arc(Vector2.ZERO, 108.0, -_time * 1.9, -_time * 1.9 + PI * 1.4, 32, cyan, 4.5, true)
	draw_arc(Vector2.ZERO, 88.0, _time * 2.4, _time * 2.4 + PI * 1.2, 28, Color("5eead4"), 3.5, true)

	for i in 4:
		var na := _time * 1.3 + float(i) * TAU / 4.0
		var np := Vector2.from_angle(na) * 132.0
		draw_circle(np + Vector2(0, 4), 11.0, dark)
		draw_circle(np, 10.0, cyan)
		draw_circle(np - Vector2(2, 2), 4.5, Color.WHITE)

	# 4 breathing floating diamond armor shields
	var breath := 82.0 + sin(_time * 2.6) * 12.0
	for i in 4:
		var sa := _time * 0.45 + float(i) * TAU / 4.0
		var dir := Vector2.from_angle(sa)
		var perp := dir.orthogonal()
		var center := dir * breath
		var shield_pts := PackedVector2Array([
			center + dir * 26.0,
			center + perp * 22.0,
			center - dir * 16.0,
			center - perp * 22.0,
		])
		_draw_extruded(shield_pts, lit if i % 2 == 0 else armor, dark, Vector2(0, 8))

	# Central extruded octagonal prism
	var oct := PackedVector2Array()
	var oct_under := PackedVector2Array()
	for i in 8:
		var pt := Vector2.UP.rotated(i * TAU / 8.0 - _time * 0.5) * 68.0
		oct.append(pt)
		oct_under.append(pt + Vector2(0, 11))
	draw_colored_polygon(oct_under, dark)
	draw_colored_polygon(oct, armor)
	draw_colored_polygon(PackedVector2Array([oct[0], oct[1], oct[2], Vector2.ZERO, oct[7]]), lit)

	# Circuit lines & 3D quantum eye
	for i in 4:
		var ca := float(i) * TAU / 4.0 - _time * 0.5
		draw_line(Vector2.from_angle(ca) * 34.0, Vector2.from_angle(ca) * 64.0, cyan, 2.8, true)

	draw_circle(Vector2(0, 5), 42.0, dark)
	draw_circle(Vector2.ZERO, 40.0, inner)
	draw_circle(Vector2.ZERO, 26.0, glow)
	draw_circle(Vector2(-6, -6), 11.0, Color.WHITE)


func _draw_void_emperor(flash: bool, glow: Color) -> void:
	var hull := Color.WHITE if flash else Color("1e1b4b")
	var hull_hi := Color.WHITE if flash else Color("3730a3")
	var armor := Color("e2e8f0") if flash else Color("4c1d95")
	var dark := Color("94a3b8") if flash else Color("090418")
	var gold := Color("ffe81f")

	# Colossal swept-back obsidian & gold dreadnought wings
	for side in [-1.0, 1.0]:
		var wing := PackedVector2Array([
			Vector2(side * 36, -72),
			Vector2(side * 178, -32),
			Vector2(side * 192, 24),
			Vector2(side * 154, 72),
			Vector2(side * 66, 84),
			Vector2(side * 24, 34),
		])
		_draw_extruded(wing, armor, dark, Vector2(0, 13))
		# Recessed wing cannon turret
		var turret := Vector2(side * 108, 22)
		draw_circle(turret + Vector2(0, 4), 18.0, dark)
		draw_circle(turret, 16.0, hull_hi)
		draw_rect(Rect2(turret + Vector2(-5, 6), Vector2(10, 26)), gold)
		# Gold imperial wing trim
		draw_line(Vector2(side * 172, -18), Vector2(side * 54, 12), gold, 4.5, true)
		draw_line(Vector2(side * 148, 54), Vector2(side * 66, 68), gold, 3.0, true)

	# Tiered central command citadel
	var cmd := PackedVector2Array([
		Vector2(0, -110), Vector2(68, -32), Vector2(86, 54),
		Vector2(0, 96), Vector2(-86, 54), Vector2(-68, -32),
	])
	_draw_extruded(cmd, hull, dark, Vector2(0, 14))
	draw_colored_polygon(PackedVector2Array([Vector2(0, -110), Vector2(0, 96), Vector2(-86, 54), Vector2(-68, -32)]), hull_hi)

	# Golden Imperial Crown Crest
	var crown := PackedVector2Array([
		Vector2(-46, -54), Vector2(-34, -104), Vector2(-14, -74),
		Vector2(0, -124), Vector2(14, -74), Vector2(34, -104), Vector2(46, -54),
	])
	_draw_extruded(crown, gold, dark, Vector2(0, 6))

	# Menacing visor eyes
	for side in [-1.0, 1.0]:
		var eye_c := Color("ff3d57") if _enraged else Color("e879f9")
		draw_colored_polygon(PackedVector2Array([
			Vector2(side * 16, -24), Vector2(side * 50, -34),
			Vector2(side * 44, -12), Vector2(side * 18, -10),
		]), eye_c)

	# Dark-matter singularity core with accretion rings
	draw_arc(Vector2(0, 32), 42.0, _time * 2.2, _time * 2.2 + PI * 1.4, 28, gold, 4.0, true)
	draw_arc(Vector2(0, 32), 34.0, -_time * 2.8, -_time * 2.8 + PI * 1.3, 24, glow, 4.5, true)
	draw_circle(Vector2(0, 32), 24.0, dark)
	draw_circle(Vector2(0, 32), 18.0, glow)
	draw_circle(Vector2(0, 32), 10.0, Color("020617"))
	draw_arc(Vector2(0, 32), 12.0, 0.0, TAU, 20, Color.WHITE, 2.2, true)
