extends Node2D
## Runs the game: object spawning, score, best score and restart.

const FALLING_OBJECT := preload("res://examples/star_catcher/falling_object.tscn")
const ROCK_CHANCE := 0.45
const START_INTERVAL := 0.8
const MIN_INTERVAL := 0.3

var save_path := "user://record.cfg"
var playing := false
var score := 0
var best := 0

@onready var objects: Node2D = $Objects
@onready var player: StarCatcherPlayer = $Player
@onready var spawn_timer: Timer = $SpawnTimer
@onready var score_label: Label = $HUD/ScoreLabel
@onready var game_over_panel: Control = $HUD/GameOver
@onready var result_label: Label = $HUD/GameOver/ResultLabel


func _ready() -> void:
	var config := ConfigFile.new()
	if config.load(save_path) == OK:
		best = config.get_value("game", "best", 0)
	player.area_entered.connect(_on_player_hit)
	spawn_timer.timeout.connect(_on_spawn_timer_timeout)
	$HUD/GameOver/RestartButton.pressed.connect(start_game)
	start_game()


func start_game() -> void:
	for object in objects.get_children():
		object.queue_free()
	score = 0
	playing = true
	player.active = true
	game_over_panel.hide()
	_update_score()
	spawn_timer.start(START_INTERVAL)


func spawn(kind: StarCatcherObject.Kind, at: Vector2) -> StarCatcherObject:
	var object: StarCatcherObject = FALLING_OBJECT.instantiate()
	object.kind = kind
	object.position = at
	object.speed = minf(350.0 + score * 12.0, 900.0)
	objects.add_child(object)
	return object


func _on_spawn_timer_timeout() -> void:
	var kind := StarCatcherObject.Kind.ROCK if randf() < ROCK_CHANCE else StarCatcherObject.Kind.STAR
	spawn(kind, Vector2(randf_range(60.0, get_viewport_rect().size.x - 60.0), -60.0))
	# The game speeds up as the score rises.
	spawn_timer.wait_time = maxf(START_INTERVAL - score * 0.015, MIN_INTERVAL)


func _on_player_hit(area: Area2D) -> void:
	var object := area as StarCatcherObject
	if not playing or object == null or object.is_queued_for_deletion():
		return
	object.queue_free()
	if object.kind == StarCatcherObject.Kind.STAR:
		score += 1
		_update_score()
	else:
		_end_game()


func _end_game() -> void:
	playing = false
	player.active = false
	spawn_timer.stop()
	if score > best:
		best = score
		var config := ConfigFile.new()
		config.set_value("game", "best", best)
		config.save(save_path)
	result_label.text = "Game over\nScore: %d\nBest: %d" % [score, best]
	game_over_panel.show()


func _update_score() -> void:
	score_label.text = "Score: %d" % score
