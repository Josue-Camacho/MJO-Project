class_name StarCatcherUIStyle
extends RefCounted
## Star Wars-inspired sci-fi typography and procedural brushed-metal plate styles.

const ORBITRON_PATH := "res://assets/fonts/orbitron.ttf"
const CHAKRA_BOLD_PATH := "res://assets/fonts/chakra_petch_bold.ttf"
const CHAKRA_SEMI_PATH := "res://assets/fonts/chakra_petch_semibold.ttf"

const STAR_WARS_YELLOW := Color("ffe81f")

static var _font_title: FontVariation
static var _font_heading: FontVariation
static var _font_body: FontFile
static var _font_body_bold: FontFile
static var _tex_cache: Dictionary = {}


static func get_title_font() -> Font:
	if _font_title == null:
		var base := load(ORBITRON_PATH) as FontFile
		var fallback := load(CHAKRA_BOLD_PATH) as FontFile
		_font_title = FontVariation.new()
		_font_title.base_font = base
		_font_title.variation_opentype = {2003265652: 900} # wght = Black
		_font_title.spacing_glyph = 4
		_font_title.fallbacks = [fallback]
	return _font_title


static func get_heading_font() -> Font:
	if _font_heading == null:
		var base := load(ORBITRON_PATH) as FontFile
		var fallback := load(CHAKRA_BOLD_PATH) as FontFile
		_font_heading = FontVariation.new()
		_font_heading.base_font = base
		_font_heading.variation_opentype = {2003265652: 800} # wght = ExtraBold
		_font_heading.spacing_glyph = 2
		_font_heading.fallbacks = [fallback]
	return _font_heading


static func get_body_font() -> Font:
	if _font_body == null:
		_font_body = load(CHAKRA_SEMI_PATH) as FontFile
	return _font_body


static func get_body_bold_font() -> Font:
	if _font_body_bold == null:
		_font_body_bold = load(CHAKRA_BOLD_PATH) as FontFile
	return _font_body_bold


static func style_title_label(lbl: Label, fill_color := STAR_WARS_YELLOW, outline_size := 8) -> void:
	lbl.add_theme_font_override("font", get_title_font())
	lbl.add_theme_color_override("font_color", fill_color)
	lbl.add_theme_color_override("font_outline_color", Color("090b12"))
	lbl.add_theme_constant_override("outline_size", outline_size)
	lbl.add_theme_color_override("font_shadow_color", Color(0.95, 0.72, 0.05, 0.45))
	lbl.add_theme_constant_override("shadow_offset_x", 0)
	lbl.add_theme_constant_override("shadow_offset_y", 5)


static func style_heading_label(lbl: Label, fill_color := Color("f8fafc"), outline_size := 3) -> void:
	lbl.add_theme_font_override("font", get_heading_font())
	lbl.add_theme_color_override("font_color", fill_color)
	lbl.add_theme_color_override("font_outline_color", Color("05070e"))
	lbl.add_theme_constant_override("outline_size", outline_size)
	lbl.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.65))
	lbl.add_theme_constant_override("shadow_offset_y", 2)


static func style_body_label(lbl: Label, fill_color := Color("cbd5e1"), bold := false) -> void:
	lbl.add_theme_font_override("font", get_body_bold_font() if bold else get_body_font())
	lbl.add_theme_color_override("font_color", fill_color)


static func make_panel(bg: Color, border: Color, radius := 16, border_width := 2, pad := 20) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_width)
	sb.set_corner_radius_all(radius)
	sb.set_content_margin_all(pad)
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.48)
	sb.shadow_size = 14
	sb.shadow_offset = Vector2(0, 6)
	return sb


static func make_metal_panel(base_tint: Color, accent: Color, pad := 20, alpha := 0.94) -> StyleBoxTexture:
	var key := "panel_%s_%s_%.2f" % [base_tint.to_html(false), accent.to_html(false), alpha]
	var tex: ImageTexture = _tex_cache.get(key)
	if tex == null:
		tex = _generate_metal_plate_texture(base_tint, accent, 160, 120, false, false, true, alpha)
		_tex_cache[key] = tex
	var sb := StyleBoxTexture.new()
	sb.texture = tex
	sb.texture_margin_left = 20.0
	sb.texture_margin_right = 20.0
	sb.texture_margin_top = 20.0
	sb.texture_margin_bottom = 20.0
	sb.content_margin_left = float(pad)
	sb.content_margin_right = float(pad)
	sb.content_margin_top = float(pad)
	sb.content_margin_bottom = float(pad)
	return sb


static func make_button_styles(btn: Button, bg: Color, border: Color, _radius := 12, _border_width := 2) -> void:
	# Brushed riveted metal plate styles with beveled 3D lighting
	var base_metal := bg.lerp(Color("475569"), 0.42)
	btn.add_theme_stylebox_override("normal", _make_metal_button_sb(base_metal, border, false, false))
	btn.add_theme_stylebox_override("hover", _make_metal_button_sb(base_metal.lightened(0.14), border.lightened(0.18), true, false))
	btn.add_theme_stylebox_override("pressed", _make_metal_button_sb(base_metal.darkened(0.16), border.darkened(0.05), false, true))
	btn.add_theme_stylebox_override("focus", _make_metal_button_sb(base_metal.lightened(0.10), border.lightened(0.15), true, false))
	btn.add_theme_stylebox_override("disabled", _make_metal_button_sb(base_metal.darkened(0.28), Color("64748b"), false, true))

	btn.add_theme_font_override("font", get_heading_font())
	btn.add_theme_color_override("font_color", Color("f8fafc"))
	btn.add_theme_color_override("font_hover_color", Color("ffffff"))
	btn.add_theme_color_override("font_pressed_color", Color("e2e8f0"))
	btn.add_theme_color_override("font_disabled_color", Color("cbd5e1"))
	btn.add_theme_color_override("font_outline_color", Color("05070e"))
	btn.add_theme_constant_override("outline_size", 4)
	btn.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.72))
	btn.add_theme_constant_override("shadow_offset_y", 2)
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND


static func make_round_metal_button_styles(btn: Button, bg: Color, accent: Color, size_px := 76) -> void:
	var base_metal := bg.lerp(Color("475569"), 0.42)
	btn.add_theme_stylebox_override("normal", _make_round_metal_sb(base_metal, accent, size_px, false, false))
	btn.add_theme_stylebox_override("hover", _make_round_metal_sb(base_metal.lightened(0.14), accent.lightened(0.20), size_px, true, false))
	btn.add_theme_stylebox_override("pressed", _make_round_metal_sb(base_metal.darkened(0.18), accent, size_px, false, true))
	btn.add_theme_stylebox_override("focus", _make_round_metal_sb(base_metal.lightened(0.10), accent.lightened(0.16), size_px, true, false))

	btn.add_theme_font_override("font", get_title_font())
	btn.add_theme_color_override("font_color", Color("f8fafc"))
	btn.add_theme_color_override("font_hover_color", STAR_WARS_YELLOW)
	btn.add_theme_color_override("font_pressed_color", Color("e2e8f0"))
	btn.add_theme_color_override("font_outline_color", Color("05070e"))
	btn.add_theme_constant_override("outline_size", 4)
	btn.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.75))
	btn.add_theme_constant_override("shadow_offset_y", 2)
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND


static func style_progress_bar(bar: ProgressBar, fill_color: Color, bg_color := Color(0.06, 0.09, 0.18, 0.90)) -> void:
	var bg := StyleBoxFlat.new()
	bg.bg_color = bg_color
	bg.border_color = Color(0.55, 0.65, 0.80, 0.45)
	bg.set_border_width_all(1)
	bg.set_corner_radius_all(4)
	var fill := StyleBoxFlat.new()
	fill.bg_color = fill_color
	fill.set_corner_radius_all(3)
	bar.add_theme_stylebox_override("background", bg)
	bar.add_theme_stylebox_override("fill", fill)
	bar.show_percentage = false


static func _make_metal_button_sb(base: Color, accent: Color, is_hover: bool, is_pressed: bool) -> StyleBoxTexture:
	var key := "btn_%s_%s_%d_%d" % [base.to_html(false), accent.to_html(false), int(is_hover), int(is_pressed)]
	var tex: ImageTexture = _tex_cache.get(key)
	if tex == null:
		tex = _generate_metal_plate_texture(base, accent, 160, 72, is_hover, is_pressed, false, 1.0)
		_tex_cache[key] = tex
	var sb := StyleBoxTexture.new()
	sb.texture = tex
	sb.texture_margin_left = 18.0
	sb.texture_margin_right = 18.0
	sb.texture_margin_top = 18.0
	sb.texture_margin_bottom = 18.0
	sb.content_margin_left = 16.0
	sb.content_margin_right = 16.0
	sb.content_margin_top = 8.0 + (2.0 if is_pressed else 0.0)
	sb.content_margin_bottom = 8.0 - (2.0 if is_pressed else 0.0)
	return sb


static func _make_round_metal_sb(base: Color, accent: Color, size_px: int, is_hover: bool, is_pressed: bool) -> StyleBoxTexture:
	var key := "round_%s_%s_%d_%d_%d" % [base.to_html(false), accent.to_html(false), size_px, int(is_hover), int(is_pressed)]
	var tex: ImageTexture = _tex_cache.get(key)
	if tex == null:
		tex = _generate_round_metal_texture(base, accent, size_px, is_hover, is_pressed)
		_tex_cache[key] = tex
	var sb := StyleBoxTexture.new()
	sb.texture = tex
	sb.set_content_margin_all(0)
	return sb


static func _generate_metal_plate_texture(
	base: Color,
	accent: Color,
	w: int,
	h: int,
	is_hover: bool,
	is_pressed: bool,
	is_panel: bool,
	alpha: float
) -> ImageTexture:
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242 + int(base.r * 100.0) + int(base.g * 31.0)

	# Precompute horizontal brushed-metal grain lines
	var row_grain := PackedFloat32Array()
	row_grain.resize(h)
	for y in h:
		row_grain[y] = rng.randf_range(-0.055, 0.055) if not is_panel else rng.randf_range(-0.025, 0.025)

	var corner := 10.0
	var wf := float(w)
	var hf := float(h)

	for y in h:
		var ty := float(y) / maxf(hf - 1.0, 1.0)
		# Metallic vertical curve (brighter upper plate, subtle mid band, darker bottom bevel)
		var vert_shade := 1.0
		if is_pressed:
			vert_shade = lerpf(0.76, 1.02, ty)
		else:
			vert_shade = 1.18 - ty * 0.36
			if ty > 0.12 and ty < 0.34:
				vert_shade += sin((ty - 0.12) / 0.22 * PI) * 0.16
		var g := row_grain[y]

		for x in w:
			var tx := float(x) / maxf(wf - 1.0, 1.0)
			# Rounded/chamfered corner alpha mask
			var dx := minf(float(x), wf - 1.0 - float(x))
			var dy := minf(float(y), hf - 1.0 - float(y))
			var bevel_corner := dx + dy
			if bevel_corner < corner - 1.0:
				img.set_pixel(x, y, Color(0, 0, 0, 0))
				continue

			# Fine anisotropic horizontal streak shimmer
			var micro := sin(float(x) * 0.13 + float(y) * 1.7) * (0.012 if is_panel else 0.022)
			# Subtle diagonal specular sheen across the plate
			var diag := (tx * 0.7 + ty * 0.3)
			var sheen := 0.0
			if not is_panel and absf(diag - 0.36) < 0.11:
				sheen = (1.0 - absf(diag - 0.36) / 0.11) * (0.14 if is_hover else 0.08)

			var shade := vert_shade + g + micro + sheen
			var col := Color(
				clampf(base.r * shade, 0.0, 1.0),
				clampf(base.g * shade, 0.0, 1.0),
				clampf(base.b * shade, 0.0, 1.0),
				alpha
			)

			# Outer dark steel frame + crisp 3D beveled inner lip
			var edge_dist := minf(minf(dx, dy), bevel_corner - (corner - 1.0))
			if edge_dist < 2.2:
				col = Color(0.04, 0.05, 0.09, alpha)
			elif edge_dist < 4.8:
				var is_top_left := (float(y) < 5.0 or float(x) < 5.0)
				if is_pressed:
					is_top_left = not is_top_left
				col = accent.lightened(0.28) if is_top_left else accent.darkened(0.45)
				col.a = alpha
			elif edge_dist < 6.4:
				# Thin recessed groove line for industrial bulkhead look
				col = col.darkened(0.35)
				col.a = alpha
			elif not is_panel and y >= 7 and y <= 9 and x >= 16 and x <= w - 17:
				# Accent glow strip near top edge of metal plate
				col = col.lerp(accent.lightened(0.25), 0.58)
				col.a = alpha
			elif not is_panel and y >= h - 10 and y <= h - 8 and x >= 16 and x <= w - 17:
				# Darker lower recess strip
				col = col.darkened(0.28)
				col.a = alpha

			# Subtle metallic edge anti-alias on chamfer
			if bevel_corner < corner + 0.5:
				col.a = alpha * clampf(bevel_corner - (corner - 1.0), 0.0, 1.0)

			img.set_pixel(x, y, col)

	# Draw 4 beveled corner rivets/screws
	var rivet_inset := 11.0
	var rivet_r := 3.6 if not is_panel else 3.2
	var rivet_centers := [
		Vector2(rivet_inset, rivet_inset),
		Vector2(wf - 1.0 - rivet_inset, rivet_inset),
		Vector2(rivet_inset, hf - 1.0 - rivet_inset),
		Vector2(wf - 1.0 - rivet_inset, hf - 1.0 - rivet_inset),
	]
	for rc in rivet_centers:
		_stamp_rivet(img, rc, rivet_r, accent, alpha)

	return ImageTexture.create_from_image(img)


static func _generate_round_metal_texture(
	base: Color,
	accent: Color,
	size_px: int,
	is_hover: bool,
	is_pressed: bool
) -> ImageTexture:
	var img := Image.create(size_px, size_px, false, Image.FORMAT_RGBA8)
	var center := Vector2(float(size_px - 1) * 0.5, float(size_px - 1) * 0.5)
	var outer_r := float(size_px) * 0.5 - 1.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 9091

	var row_grain := PackedFloat32Array()
	row_grain.resize(size_px)
	for y in size_px:
		row_grain[y] = rng.randf_range(-0.048, 0.048)

	for y in size_px:
		var ty := float(y) / maxf(float(size_px - 1), 1.0)
		var vert_shade := lerpf(0.78, 1.04, ty) if is_pressed else (1.22 - ty * 0.42)
		for x in size_px:
			var p := Vector2(float(x), float(y))
			var dist := p.distance_to(center)
			if dist > outer_r + 0.6:
				img.set_pixel(x, y, Color(0, 0, 0, 0))
				continue

			var edge := outer_r - dist
			var sheen := 0.0
			var diag := (float(x) + float(y)) / float(size_px * 2)
			if absf(diag - 0.36) < 0.12:
				sheen = (1.0 - absf(diag - 0.36) / 0.12) * (0.16 if is_hover else 0.09)

			var shade := vert_shade + row_grain[y] + sheen
			var col := Color(
				clampf(base.r * shade, 0.0, 1.0),
				clampf(base.g * shade, 0.0, 1.0),
				clampf(base.b * shade, 0.0, 1.0),
				1.0
			)

			if edge < 2.2:
				col = Color("080b12")
			elif edge < 5.6:
				var top_lit := (p.y < center.y + (center.x - p.x) * 0.55)
				if is_pressed:
					top_lit = not top_lit
				col = accent.lightened(0.28) if top_lit else accent.darkened(0.45)
			elif edge < 7.2:
				col = col.darkened(0.38)

			if dist > outer_r - 0.6:
				col.a = clampf(outer_r + 0.6 - dist, 0.0, 1.0)

			img.set_pixel(x, y, col)

	# 4 micro-rivets on cardinal rim points
	var rr := outer_r - 9.0
	for a in [0.0, PI * 0.5, PI, PI * 1.5]:
		_stamp_rivet(img, center + Vector2.from_angle(a) * rr, 2.3, accent, 1.0)

	return ImageTexture.create_from_image(img)


static func _stamp_rivet(img: Image, center: Vector2, r: float, accent: Color, alpha: float) -> void:
	var w := img.get_width()
	var h := img.get_height()
	var x0 := maxi(0, int(floor(center.x - r - 1.5)))
	var x1 := mini(w - 1, int(ceil(center.x + r + 1.5)))
	var y0 := maxi(0, int(floor(center.y - r - 1.5)))
	var y1 := mini(h - 1, int(ceil(center.y + r + 1.5)))
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			var p := Vector2(float(x), float(y))
			var d := p.distance_to(center)
			if d > r + 1.0:
				continue
			if d > r:
				img.set_pixel(x, y, Color(0.03, 0.04, 0.08, alpha))
			else:
				var rel := (p - center) / maxf(r, 0.1)
				# Diagonal slot screw head
				if absf(rel.x + rel.y) < 0.24 and rel.length() < 0.72:
					img.set_pixel(x, y, Color(0.08, 0.10, 0.15, alpha))
				else:
					var light := clampf(0.75 - rel.x * 0.35 - rel.y * 0.45, 0.28, 1.25)
					var c := Color(0.68, 0.74, 0.84).lerp(accent, 0.2)
					img.set_pixel(x, y, Color(clampf(c.r * light, 0.0, 1.0), clampf(c.g * light, 0.0, 1.0), clampf(c.b * light, 0.0, 1.0), alpha))
