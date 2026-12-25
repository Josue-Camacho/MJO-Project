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

	# 1. Clean menu initial state
	_check(not game.playing and game.menu_overlay.visible, "the game opens on the clean start menu")
	_check(not game.guide_overlay.visible and not game.shop_overlay.visible, "guide and shop modals start hidden")
	_check(not game.game_hud.visible and not game.game_over_overlay.visible, "HUD and game over are hidden on menu")
	_check(game.start_button.visible, "the start button is visible")

	# 2. Guide modal toggle
	game.guide_button.pressed.emit()
	await _wait_frames(1)
	_check(game.guide_overlay.visible, "powers button opens the guide modal")
	game.guide_close_button.pressed.emit()
	await _wait_frames(1)
	_check(not game.guide_overlay.visible, "guide close button hides the guide modal")

	# 3. Shop modal toggle & insufficient funds protection
	game.shop_button.pressed.emit()
	await _wait_frames(1)
	_check(game.shop_overlay.visible, "skins button opens the shop modal")
	_check(not game.buy_skin("solar") and game.space_coins == 0 and game.equipped_skin == "classic", "cannot buy a skin without enough coins")
	game.shop_close_button.pressed.emit()
	await _wait_frames(1)
	_check(not game.shop_overlay.visible, "shop close button hides the shop modal")

	# 4. Start button opens mode submenu -> Infinite mode begins single-life run
	game.start_button.pressed.emit()
	await _wait_frames(1)
	_check(game.mode_overlay.visible and not game.playing, "start button opens the mode submenu")
	game.infinite_mode_button.pressed.emit()
	await _wait_frames(2)
	_check(game.playing and not game.menu_overlay.visible and not game.mode_overlay.visible and game.game_hud.visible, "infinite mode button begins the game")
	_check(game.score == 0 and game.lives == 1 and game.level == 1, "initial score, single life, and level are set")

	# 5. Timer spawning
	game.spawn_timer.stop()
	game._on_spawn_timer_timeout()
	_check(game.objects.get_child_count() == 1, "the timer spawns objects")
	game.start_game()
	game.spawn_timer.stop()
	await _wait_frames(3)

	# 6. Touch/mouse movement
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = Vector2(200, 900)
	game.player._unhandled_input(click)
	await _wait_frames(35)
	_check(is_equal_approx(game.player.position.x, 200.0), "the ship moves to the touch position")

	# 7. Stars, combo, gold star
	game.spawn(StarCatcherObject.Kind.STAR, game.player.position)
	await _wait_frames(5)
	_check(game.score == 1 and game.stars_caught == 1 and game.playing, "a star adds one point")

	game.spawn(StarCatcherObject.Kind.STAR, game.player.position)
	await _wait_frames(4)
	game.spawn(StarCatcherObject.Kind.STAR, game.player.position)
	await _wait_frames(4)
	_check(game.combo_multiplier == 2 and game.combo_count == 3, "three stars in a row activate x2 combo")

	var before_gold: int = game.score
	game.spawn(StarCatcherObject.Kind.GOLD_STAR, game.player.position)
	await _wait_frames(4)
	_check(game.score - before_gold == 10, "a gold star awards 5x combo points")

	# 8. Off-screen removal & combo reset
	game.spawn(StarCatcherObject.Kind.STAR, Vector2(600, 1335))
	await _wait_frames(5)
	_check(game.objects.get_child_count() == 0, "off-screen objects are removed")
	_check(game.combo_multiplier == 1 and game.combo_count == 0, "missing a star resets the combo")

	# 9. Rare purple space coin collection
	game.spawn(StarCatcherObject.Kind.SPACE_COIN, game.player.position)
	await _wait_frames(4)
	_check(game.space_coins == 1 and game.run_coins == 1, "purple space coin increments coin counters")
	_check(game.hud_coins_label.text == "1", "HUD displays updated coin count")

	# 10. Non-stackable shield: collecting two shields still blocks only ONE rock hit
	game.spawn(StarCatcherObject.Kind.SHIELD, game.player.position)
	await _wait_frames(4)
	_check(game.player.has_shield, "first shield activates shield")
	game.spawn(StarCatcherObject.Kind.SHIELD, game.player.position)
	await _wait_frames(4)
	_check(game.player.has_shield, "second shield does not break active shield")
	game.spawn(StarCatcherObject.Kind.ROCK, game.player.position)
	await _wait_frames(4)
	_check(not game.player.has_shield and game.playing and game.lives == 1, "first rock breaks the single shield")
	game.player.invulnerable_time = 0.0
	game.spawn(StarCatcherObject.Kind.ROCK, game.player.position)
	await _wait_frames(4)
	_check(game._dying and not game.player.visible and not game.playing, "second rock triggers ship explosion sequence")
	await _wait_frames(55)
	_check(not game.playing and game.game_over_overlay.visible and game.lives == 0, "second rock ends the game after explosion (shield does not stack)")
	_check(game.new_record_banner.visible, "new record banner is shown")

	# 11. Restart + magnet & slow-mo + pause & resume + sound toggle
	game.restart_button.pressed.emit()
	await _wait_frames(2)
	game.spawn_timer.stop()
	_check(game.playing and game.score == 0 and game.lives == 1 and game.run_coins == 0, "restart resets run stats cleanly while keeping total coins")
	_check(game.space_coins == 1, "space coins are cumulative across runs")

	game.spawn(StarCatcherObject.Kind.MAGNET, game.player.position)
	await _wait_frames(4)
	_check(game.magnet_time > 0.0 and game.player.magnet_active, "magnet power-up activates magnet")
	game.spawn(StarCatcherObject.Kind.SLOW_MO, game.player.position)
	await _wait_frames(4)
	_check(game.slow_time > 0.0, "slow-mo power-up activates slow motion")

	game.pause_button.pressed.emit()
	await _wait_frames(2)
	_check(not game.playing and game.pause_overlay.visible, "pause button pauses the game")
	game.resume_button.pressed.emit()
	await _wait_frames(2)
	_check(game.playing and not game.pause_overlay.visible, "resume button resumes the game")

	var was_muted: bool = game.muted
	game.sound_button.pressed.emit()
	_check(game.muted != was_muted, "sound toggle switches mute state")

	game.pause_button.pressed.emit()
	game.pause_restart_button.pressed.emit()
	await _wait_frames(2)
	_check(game.playing and not game.spawn_timer.paused and game.score == 0, "restart from pause resets cleanly")
	game.spawn_timer.stop()

	# 12. Return to menu, earn enough coins, buy & equip skin
	game.pause_button.pressed.emit()
	game.pause_menu_button.pressed.emit()
	await _wait_frames(2)
	_check(game.menu_overlay.visible and game.menu_coins_label.text == "1", "menu displays updated coins")

	game.space_coins = 120
	_check(game.buy_skin("solar"), "can buy a 100-coin skin with enough coins")
	_check(game.space_coins == 20 and game.owned_skins.has("solar") and game.equipped_skin == "solar", "buying deducts coins and equips the skin")
	_check(game.player.skin_id == "solar", "player ship updates to equipped skin")
	_check(game.equip_skin("classic") and game.player.skin_id == "classic", "can switch back to an owned skin")
	_check(game.equip_skin("solar") and game.player.skin_id == "solar", "can re-equip purchased skin")

	# 13. Persistence check across scene reload
	var config := ConfigFile.new()
	config.load(TEST_SAVE)
	_check(config.get_value("game", "best", 0) == 14, "the best score is saved")
	_check(config.get_value("economy", "space_coins", 0) == 20, "space coins are saved")
	_check(config.get_value("economy", "equipped_skin", "") == "solar", "equipped skin is saved")

	game.queue_free()
	await process_frame

	var reloaded = load("res://examples/star_catcher/main.tscn").instantiate()
	reloaded.save_path = TEST_SAVE
	root.add_child(reloaded)
	await _wait_frames(2)
	_check(reloaded.best == 14 and reloaded.space_coins == 20, "record and coins persist across reloads")
	_check(reloaded.owned_skins.has("solar") and reloaded.equipped_skin == "solar" and reloaded.player.skin_id == "solar", "owned and equipped skins persist across reloads")

	# 14. Confirm pick_next_kind never returns HEART
	var saw_heart := false
	for i in 400:
		if reloaded._pick_next_kind() == StarCatcherObject.Kind.HEART:
			saw_heart = true
			break
	_check(not saw_heart, "heart pickups no longer spawn with single-life mode")

	# 15. Story mode: submenu -> galaxy briefing with Comandante Nova -> boss fight -> victory & unlock
	reloaded.start_button.pressed.emit()
	await _wait_frames(1)
	_check(reloaded.mode_overlay.visible, "start button opens mode submenu on reloaded game")
	reloaded.story_mode_button.pressed.emit()
	await _wait_frames(1)
	_check(reloaded.galaxy_overlay.visible and reloaded.selected_galaxy == 0, "story mode opens galaxy briefing screen")
	_check(reloaded.pilot_name_label.text == "COMANDANTE NOVA", "protagonist Comandante Nova appears in briefing")

	var coins_before_boss: int = reloaded.space_coins
	reloaded.launch_button.pressed.emit()
	await _wait_frames(2)
	reloaded.spawn_timer.stop()
	_check(reloaded.playing and reloaded.game_mode == reloaded.Mode.STORY and reloaded.story_stage == 1 and not reloaded.boss_active, "launch starts story galaxy at level 1 of 10")

	# Complete independent Level 1 (goal = 35) -> unlocks Level 2 on galaxy path map + awards 3 coins
	for i in 7:
		reloaded.spawn(StarCatcherObject.Kind.GOLD_STAR, reloaded.player.position)
		await _wait_frames(4)
	_check(reloaded.victory_overlay.visible and reloaded.galaxy_stages_unlocked[0] == 2, "completing level 1 independently unlocks level 2 on galaxy map")
	_check(reloaded.space_coins == coins_before_boss + 3, "completing level 1 awards 3 space coins")

	# Jump to level 10 (boss sector, goal = 22) and reach its goal to trigger the boss presentation
	coins_before_boss = reloaded.space_coins
	reloaded.victory_overlay.hide()
	reloaded.start_story_level(0, 10)
	reloaded.spawn_timer.stop()
	await _wait_frames(2)
	_check(reloaded.story_stage == 10, "can launch level 10 boss sector independently")
	for i in 5:
		reloaded.spawn(StarCatcherObject.Kind.GOLD_STAR, reloaded.player.position)
		await _wait_frames(4)
	_check(reloaded.boss_active and reloaded.active_boss != null and reloaded.boss_panel.visible and reloaded._boss_intro_banner.visible, "reaching level 10 goal spawns boss with presentation banner and health bar")

	# Wait for boss to arrive and player auto-laser to damage it
	reloaded.active_boss.arriving = false
	reloaded.active_boss.position = Vector2(reloaded.player.position.x, 275.0)
	var hp_before: int = reloaded.active_boss.hp
	reloaded._fire_player_laser(false)
	await _wait_frames(60)
	_check(reloaded.active_boss != null and reloaded.active_boss.hp < hp_before, "player laser damages the boss")

	# Defeat boss -> explosion -> victory overlay -> galaxy II unlocked + coin reward saved
	reloaded.active_boss.take_damage(reloaded.active_boss.hp)
	_check(reloaded._boss_dying and not reloaded.boss_active and not reloaded.boss_panel.visible, "defeating boss triggers boss death sequence")
	await _wait_frames(62)
	_check(reloaded.victory_overlay.visible and reloaded.story_unlocked == 2 and reloaded.story_cleared == 1, "victory screen shows and unlocks galaxy II")
	_check(reloaded.space_coins == coins_before_boss + 12, "defeating galaxy I boss awards 12 space coins")

	var cfg_story := ConfigFile.new()
	cfg_story.load(TEST_SAVE)
	_check(cfg_story.get_value("story", "unlocked", 1) == 2 and cfg_story.get_value("story", "cleared", 0) == 1, "story progress persists in save file")

	DirAccess.remove_absolute(TEST_SAVE)
	reloaded.queue_free()
	await process_frame
	quit(1 if failures else 0)
