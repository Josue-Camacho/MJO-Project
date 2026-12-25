class_name StarCatcherPlayer
extends Area2D
## Player ship: follows finger/mouse and arrow/WASD keys, with skins, shield, magnet, and tilt.

const SPEED := 1550.0
const KEY_SPEED := 760.0
const MARGIN := 54.0

var active := false
var idle_mode := false
var target_x := 0.0
var base_y := 1085.0
var has_shield := false
var magnet_active := false
var invulnerable_time := 0.0
var skin_id := "classic"
var play_min_x := MARGIN
var play_max_x := 666.0

var _time := 0.0
var _vel_x := 0.0
var _target_tilt := 0.0


func _ready() -> void:
	target_x = position.x
	base_y = position.y


func set_skin(id: String) -> void:
	skin_id = id
	queue_redraw()


func reset_state(center_x: float, start_y: float) -> void:
	position = Vector2(center_x, start_y)
	target_x = center_x
	base_y = start_y
	rotation = 0.0
	_vel_x = 0.0
	_target_tilt = 0.0
	has_shield = false
	magnet_active = false
	invulnerable_time = 0.0
	play_min_x = MARGIN
	play_max_x = maxf(MARGIN + 100.0, get_viewport_rect().size.x - MARGIN)
	visible = true
	queue_redraw()


func trigger_invulnerability(duration := 0.65) -> void:
	invulnerable_time = duration


func _unhandled_input(event: InputEvent) -> void:
	if not active:
		return
	if event is InputEventMouseButton and event.pressed:
		target_x = clampf(event.position.x, play_min_x, play_max_x)
	elif event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		target_x = clampf(event.position.x, play_min_x, play_max_x)


func _physics_process(delta: float) -> void:
	_time += delta

	if invulnerable_time > 0.0:
		invulnerable_time = maxf(0.0, invulnerable_time - delta)

	if idle_mode:
		position.x = get_viewport_rect().size.x * 0.5 + sin(_time * 1.15) * 42.0
		position.y = base_y + sin(_time * 2.4) * 10.0
		rotation = sin(_time * 1.15 + 1.2) * 0.07
		_vel_x = 0.0
		queue_redraw()
		return

	if not active:
		rotation = move_toward(rotation, 0.0, delta * 4.0)
		queue_redraw()
		return

	var axis := Input.get_axis("ui_left", "ui_right")
	if Input.is_physical_key_pressed(KEY_A):
		axis -= 1.0
	if Input.is_physical_key_pressed(KEY_D):
		axis += 1.0
	axis = clampf(axis, -1.0, 1.0)

	target_x += axis * KEY_SPEED * delta
	target_x = clampf(target_x, play_min_x, play_max_x)

	var prev_x := position.x
	position.x = move_toward(position.x, target_x, SPEED * delta)
	position.y = move_toward(position.y, base_y, 300.0 * delta)
	_vel_x = (position.x - prev_x) / maxf(delta, 0.001)
	_target_tilt = clampf(_vel_x / 1100.0, -0.24, 0.24)
	rotation = lerpf(rotation, _target_tilt, clampf(delta * 14.0, 0.0, 1.0))
	queue_redraw()


func _draw() -> void:
	var ship_alpha := 1.0
	if invulnerable_time > 0.0 and int(_time * 18.0) % 2 == 0:
		ship_alpha = 0.4

	# Magnet aura rings behind ship
	if magnet_active:
		var pulse := fmod(_time * 1.8, 1.0)
		var ring_r := lerpf(58.0, 155.0, pulse)
		var ring_a := (1.0 - pulse) * 0.38
		draw_arc(Vector2.ZERO, ring_r, 0.0, TAU, 40, Color(0.75, 0.45, 1.0, ring_a), 3.0, true)
		draw_arc(Vector2.ZERO, 66.0, 0.0, TAU, 36, Color(0.82, 0.58, 1.0, 0.45), 2.0, true)

	StarCatcherSkins.draw_ship(self, skin_id, _time, _vel_x, ship_alpha, true, 1.0)

	# Single non-stackable shield bubble
	if has_shield:
		var pulse := 1.0 + sin(_time * 6.5) * 0.045
		var shield_r := 62.0 * pulse
		draw_circle(Vector2.ZERO, shield_r, Color(0.24, 0.86, 1.0, 0.16))
		draw_arc(Vector2.ZERO, shield_r, 0.0, TAU, 42, Color(0.45, 0.94, 1.0, 0.92), 4.0, true)
		draw_arc(Vector2.ZERO, shield_r - 6.0, -PI * 0.78, -PI * 0.28, 18, Color(0.92, 1.0, 1.0, 0.70), 3.2, true)
