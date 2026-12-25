class_name StarCatcherGalaxyMap
extends Control
## Interactive 2.5D winding constellation path map for a galaxy's 10 independent levels.

signal level_selected(stage: int)

var unlocked_stage := 1
var selected_stage := 1
var galaxy_cleared := false
var accent_color := Color("38bdf8")

var _time := 0.0
var _node_positions: Array[Vector2] = []


func _init() -> void:
	custom_minimum_size = Vector2(540, 236)
	mouse_filter = Control.MOUSE_FILTER_STOP


func set_map_state(p_unlocked: int, p_selected: int, p_cleared: bool, p_accent: Color) -> void:
	unlocked_stage = clampi(p_unlocked, 1, 10)
	selected_stage = clampi(p_selected, 1, 10)
	galaxy_cleared = p_cleared
	accent_color = p_accent
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	if is_visible_in_tree():
		queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_compute_positions()
		for i in _node_positions.size():
			var stage := i + 1
			if event.position.distance_to(_node_positions[i]) <= 30.0:
				if stage <= unlocked_stage or galaxy_cleared:
					selected_stage = stage
					level_selected.emit(stage)
					queue_redraw()
				break


func _compute_positions() -> void:
	var w := maxf(size.x, 520.0)
	var h := maxf(size.y, 220.0)
	var x_cols := [w * 0.14, w * 0.38, w * 0.62, w * 0.86]
	var y_rows := [h * 0.22, h * 0.54, h * 0.84]
	_node_positions = [
		Vector2(x_cols[0], y_rows[0]), # 1
		Vector2(x_cols[1], y_rows[0]), # 2
		Vector2(x_cols[2], y_rows[0]), # 3
		Vector2(x_cols[3], y_rows[0]), # 4
		Vector2(x_cols[3], y_rows[1]), # 5
		Vector2(x_cols[2], y_rows[1]), # 6
		Vector2(x_cols[1], y_rows[1]), # 7
		Vector2(x_cols[0], y_rows[1]), # 8
		Vector2(x_cols[1], y_rows[2]), # 9
		Vector2(x_cols[2] + (x_cols[3] - x_cols[2]) * 0.45, y_rows[2]), # 10 (Boss)
	]


func _draw() -> void:
	_compute_positions()

	# Subtle dark star-chart background plate
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.04, 0.06, 0.14, 0.72))
	draw_rect(Rect2(Vector2.ZERO, size), Color(accent_color.r, accent_color.g, accent_color.b, 0.28), false, 2.0)

	var max_open := 10 if galaxy_cleared else unlocked_stage

	# Connecting winding path lines
	for i in range(_node_positions.size() - 1):
		var a := _node_positions[i]
		var b := _node_positions[i + 1]
		var next_stage := i + 2
		var path_open := next_stage <= max_open
		var line_col := accent_color if path_open else Color(0.28, 0.34, 0.46, 0.55)
		if path_open:
			draw_line(a, b, Color(line_col.r, line_col.g, line_col.b, 0.28), 10.0, true)
			draw_line(a, b, line_col, 4.0, true)
		else:
			draw_dashed_line(a, b, line_col, 3.0, 7.0, true)

	var font := ThemeDB.fallback_font
	# Draw each of the 10 level nodes
	for i in _node_positions.size():
		var stage := i + 1
		var pos := _node_positions[i]
		var is_boss := (stage == 10)
		var is_unlocked := stage <= max_open
		var is_completed := galaxy_cleared or stage < unlocked_stage
		var is_selected := (stage == selected_stage)
		var r := 24.0 if is_boss else 20.0

		# Selected pulsing halo
		if is_selected:
			var pulse := 1.0 + sin(_time * 6.0) * 0.10
			draw_circle(pos, (r + 9.0) * pulse, Color(1.0, 0.91, 0.12, 0.24))
			draw_arc(pos, (r + 6.0) * pulse, 0.0, TAU, 28, Color("ffe81f"), 3.0, true)

		var fill_col := Color("1e293b")
		var rim_col := Color("475569")
		if is_boss and is_unlocked:
			fill_col = Color("b91c1c")
			rim_col = Color("ffe81f")
		elif is_completed:
			fill_col = Color("15803d")
			rim_col = Color("86efac")
		elif is_unlocked:
			fill_col = accent_color.darkened(0.25)
			rim_col = Color("e0f2fe")

		# 2.5D extruded node disc
		draw_circle(pos + Vector2(0, 4.0), r, fill_col.darkened(0.5))
		draw_circle(pos, r, fill_col)
		draw_arc(pos, r, 0.0, TAU, 24, rim_col, 2.6, true)

		# Label or icon
		var txt := "JEFE" if is_boss else str(stage)
		var fsize := 13 if is_boss else 16
		var txt_col := Color("ffe81f") if (is_boss and is_unlocked) else (Color.WHITE if is_unlocked else Color("64748b"))
		var text_size := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_CENTER, -1, fsize)
		draw_string(font, pos + Vector2(-text_size.x * 0.5, text_size.y * 0.32), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, txt_col)
