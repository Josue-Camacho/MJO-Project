class_name Player
extends Area2D
## Nave del jugador: sigue el dedo (o el ratón) y también las flechas del teclado.

const SPEED := 1400.0
const KEY_SPEED := 700.0
const MARGIN := 50.0

var active := false
var target_x := 0.0


func _ready() -> void:
	target_x = position.x


# Godot convierte los toques en eventos de ratón, así que esto sirve para ambos.
func _unhandled_input(event: InputEvent) -> void:
	if not active:
		return
	if event is InputEventMouseButton and event.pressed:
		target_x = event.position.x
	elif event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		target_x = event.position.x


func _physics_process(delta: float) -> void:
	if not active:
		return
	target_x += Input.get_axis("ui_left", "ui_right") * KEY_SPEED * delta
	target_x = clampf(target_x, MARGIN, get_viewport_rect().size.x - MARGIN)
	position.x = move_toward(position.x, target_x, SPEED * delta)


func _draw() -> void:
	draw_colored_polygon(
		PackedVector2Array([Vector2(0, -54), Vector2(46, 42), Vector2(0, 22), Vector2(-46, 42)]),
		Color("4fc3f7")
	)
	draw_circle(Vector2(0, -6), 11, Color("e1f5fe"))
