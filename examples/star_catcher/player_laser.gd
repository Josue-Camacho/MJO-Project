class_name StarCatcherLaser
extends Area2D
## Automatic laser bolt fired upward by the player ship during boss battles.

var speed := 1150.0
var damage := 1
var is_super := false
var color := Color("38bdf8")


func _ready() -> void:
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(22.0 if is_super else 12.0, 44.0 if is_super else 34.0)
	shape.shape = rect
	add_child(shape)


func _physics_process(delta: float) -> void:
	position.y -= speed * delta
	if position.y < -80.0:
		queue_free()


func _draw() -> void:
	var w := 10.0 if is_super else 5.0
	var h := 44.0 if is_super else 30.0
	# Trailing energy wake
	draw_colored_polygon(
		PackedVector2Array([
			Vector2(-w * 0.9, h * 0.3),
			Vector2(w * 0.9, h * 0.3),
			Vector2(0, h * 1.15),
		]),
		Color(color.r, color.g, color.b, 0.28)
	)
	draw_rect(Rect2(-w * 1.5, -h * 0.5, w * 3.0, h), Color(color.r, color.g, color.b, 0.32))
	draw_rect(Rect2(-w * 0.65, -h * 0.5, w * 1.3, h), color)
	draw_rect(Rect2(-w * 0.3, -h * 0.44, w * 0.6, h * 0.88), Color.WHITE)
	draw_circle(Vector2(0, -h * 0.44), w * 0.65, Color(1.0, 1.0, 1.0, 0.9))
