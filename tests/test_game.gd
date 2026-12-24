extends SceneTree
## Prueba automática: godot --headless --path . --script res://tests/test_game.gd

const TEST_SAVE := "user://test_record.cfg"

var failures := 0


func _initialize() -> void:
	_run()


func _check(condition: bool, description: String) -> void:
	print("OK    " if condition else "FALLO ", description)
	if not condition:
		failures += 1


func _wait_frames(count: int) -> void:
	for i in count:
		await physics_frame


func _run() -> void:
	DirAccess.remove_absolute(TEST_SAVE)
	var game = load("res://scenes/main.tscn").instantiate()
	game.save_path = TEST_SAVE
	root.add_child(game)
	await _wait_frames(2)
	_check(game.playing, "la partida empieza sola")

	game._on_spawn_timer_timeout()
	_check(game.objects.get_child_count() == 1, "el temporizador crea objetos")
	game.start_game()
	game.spawn_timer.stop()
	await _wait_frames(3)

	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = Vector2(200, 900)
	game.player._unhandled_input(click)
	await _wait_frames(30)
	_check(is_equal_approx(game.player.position.x, 200.0), "la nave va hacia el toque")

	game.spawn(0, game.player.position)
	await _wait_frames(5)
	_check(game.score == 1 and game.playing, "una estrella suma un punto")

	game.spawn(0, Vector2(600, 1335))
	await _wait_frames(5)
	_check(game.objects.get_child_count() == 0, "lo que sale de la pantalla se elimina")

	game.spawn(1, game.player.position)
	await _wait_frames(5)
	_check(not game.playing and game.game_over_panel.visible, "una roca termina la partida")

	var config := ConfigFile.new()
	config.load(TEST_SAVE)
	_check(config.get_value("game", "best", 0) == 1, "se guarda el récord")

	game.get_node("HUD/GameOver/RestartButton").pressed.emit()
	_check(game.playing and game.score == 0, "el botón reinicia la partida")

	DirAccess.remove_absolute(TEST_SAVE)
	game.queue_free()
	await process_frame
	quit(1 if failures else 0)
