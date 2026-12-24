class_name FallingObject
extends Area2D
## Objeto que cae: una estrella (suma puntos) o una roca (termina la partida).

enum Kind { STAR, ROCK }

var kind := Kind.STAR
var speed := 350.0


func _physics_process(delta: float) -> void:
	position.y += speed * delta
	rotation += delta
	if position.y > get_viewport_rect().size.y + 60.0:
		queue_free()


func _draw() -> void:
	var points := PackedVector2Array()
	if kind == Kind.STAR:
		for i in 10:
			var radius := 40.0 if i % 2 == 0 else 18.0
			points.append(Vector2.UP.rotated(i * TAU / 10.0) * radius)
		draw_colored_polygon(points, Color("ffd54a"))
	else:
		for i in 8:
			var radius := 40.0 if i % 2 == 0 else 32.0
			points.append(Vector2.UP.rotated(i * TAU / 8.0) * radius)
		draw_colored_polygon(points, Color("a1605a"))
		draw_circle(Vector2(-10, -8), 8, Color("7a4540"))
