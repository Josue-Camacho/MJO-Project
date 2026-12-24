class_name StarCatcherUIStyle
extends RefCounted
## Programmatic StyleBox builders for crisp rounded arcade panels, buttons, and bars.


static func make_panel(bg: Color, border: Color, radius := 22, border_width := 2, pad := 20) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_width)
	sb.set_corner_radius_all(radius)
	sb.set_content_margin_all(pad)
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.35)
	sb.shadow_size = 12
	sb.shadow_offset = Vector2(0, 6)
	return sb


static func make_button_styles(btn: Button, bg: Color, border: Color, radius := 18, border_width := 2) -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = bg
	normal.border_color = border
	normal.set_border_width_all(border_width)
	normal.set_corner_radius_all(radius)
	normal.shadow_color = Color(bg.r, bg.g, bg.b, 0.32)
	normal.shadow_size = 10
	normal.shadow_offset = Vector2(0, 5)
	normal.set_content_margin_all(12)

	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = bg.lightened(0.14)
	hover.border_color = border.lightened(0.2)

	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = bg.darkened(0.16)
	pressed.border_color = border
	pressed.shadow_size = 3
	pressed.shadow_offset = Vector2(0, 2)

	var focus := hover.duplicate() as StyleBoxFlat

	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_stylebox_override("focus", focus)
	btn.add_theme_color_override("font_color", Color("ffffff"))
	btn.add_theme_color_override("font_hover_color", Color("ffffff"))
	btn.add_theme_color_override("font_pressed_color", Color("e2e8f0"))
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND


static func style_progress_bar(bar: ProgressBar, fill_color: Color, bg_color := Color(0.08, 0.11, 0.24, 0.78)) -> void:
	var bg := StyleBoxFlat.new()
	bg.bg_color = bg_color
	bg.set_corner_radius_all(8)
	var fill := StyleBoxFlat.new()
	fill.bg_color = fill_color
	fill.set_corner_radius_all(8)
	bar.add_theme_stylebox_override("background", bg)
	bar.add_theme_stylebox_override("fill", fill)
	bar.show_percentage = false
