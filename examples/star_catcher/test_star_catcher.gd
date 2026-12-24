extends SceneTree
## Automated test: godot --headless --path . --script res://examples/star_catcher/test_star_catcher.gd

const TEST_SAVE := "user://test_record.cfg"

var failures := 0


func _initialize() -> void:
	_run()


func _check(condition: bool, description: String) -> void:
	print("OK    " if condition else "FAIL  ", description)
	if not condition:
		failures += 1


func _wait_frames(count: int) -> void:
	for i in count:
		await physics_frame


func _run() -> void:
	DirAccess.remove_absolute(TEST_SAVE)
	var game = load("res://examples/star_catcher/main.tscn").instantiate()
	game.save_path = TEST_SAVE
	root.add_child(game)
	await _wait_frames(2)
	_check(game.playing, "the game starts by itself")

	game._on_spawn_timer_timeout()
	_check(game.objects.get_child_count() == 1, "the timer spawns objects")
	game.start_game()
	game.spawn_timer.stop()
	await _wait_frames(3)

	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = Vector2(200, 900)
	game.player._unhandled_input(click)
	await _wait_frames(30)
	_check(is_equal_approx(game.player.position.x, 200.0), "the ship moves to the touch")

	game.spawn(0, game.player.position)
	await _wait_frames(5)
	_check(game.score == 1 and game.playing, "a star adds one point")

	game.spawn(0, Vector2(600, 1335))
	await _wait_frames(5)
	_check(game.objects.get_child_count() == 0, "off-screen objects are removed")

	game.spawn(1, game.player.position)
	await _wait_frames(5)
	_check(not game.playing and game.game_over_panel.visible, "a rock ends the game")

	var config := ConfigFile.new()
	config.load(TEST_SAVE)
	_check(config.get_value("game", "best", 0) == 1, "the best score is saved")

	game.get_node("HUD/GameOver/RestartButton").pressed.emit()
	_check(game.playing and game.score == 0, "the button restarts the game")

	DirAccess.remove_absolute(TEST_SAVE)
	game.queue_free()
	await process_frame
	quit(1 if failures else 0)
