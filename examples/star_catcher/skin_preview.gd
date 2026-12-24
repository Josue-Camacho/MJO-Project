class_name StarCatcherSkinPreview
extends Control
## Renders a live miniature preview of a spaceship skin inside the shop.

var skin_id := "classic"
var _time := 0.0


func _init(id := "classic") -> void:
	skin_id = id
	custom_minimum_size = Vector2(88, 92)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	_time += delta
	if is_visible_in_tree():
		queue_redraw()


func _draw() -> void:
	var s := StarCatcherSkins.get_skin(skin_id)
	var accent: Color = s["accent"]
	var center := size * 0.5 + Vector2(0, sin(_time * 2.5) * 3.0)
	draw_circle(center, 34.0, Color(accent.r, accent.g, accent.b, 0.14))
	draw_set_transform(center + Vector2(0, 3.0), 0.0, Vector2.ONE)
	StarCatcherSkins.draw_ship(self, skin_id, _time, 0.0, 1.0, true, 0.62)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
