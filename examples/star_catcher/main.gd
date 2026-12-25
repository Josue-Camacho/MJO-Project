extends Node2D
## Runs Star Catcher: menu, guide & skins shop modals, single-life gameplay, rare space coins, combos, power-ups, pause, and records.

enum State { MENU, PLAYING, PAUSED, GAME_OVER, VICTORY }
enum Mode { INFINITE, STORY }

const FALLING_OBJECT := preload("res://examples/star_catcher/falling_object.tscn")
const BOSS_SCENE := preload("res://examples/star_catcher/boss.tscn")

const MAX_LIVES := 1
const POINTS_PER_LEVEL := 25
const START_INTERVAL := 0.86
const MIN_INTERVAL := 0.30
const BASE_FALL_SPEED := 340.0
const MAX_FALL_SPEED := 880.0
const MAGNET_DURATION := 6.0
const MAGNET_RANGE := 290.0
const MAGNET_PULL_SPEED := 720.0
const SLOW_MO_DURATION := 5.0
const SLOW_MO_FACTOR := 0.50
const DEATH_DELAY := 0.72
const BOSS_DEATH_DELAY := 0.85
const LASER_FIRE_INTERVAL := 0.26

var save_path := "user://record.cfg"
var state := State.MENU
var game_mode := Mode.INFINITE
var playing := false

# Story mode state
var story_unlocked := 1
var story_cleared := 0
var galaxy_stages_unlocked: Array[int] = [1, 1, 1, 1]
var selected_galaxy := 0
var selected_stage := 1
var story_stage := 1
var story_progress := 0
var story_goal := 35
var story_mechanic := "normal"
var boss_active := false
var active_boss: StarCatcherBoss
var _boss_dying := false
var _boss_death_timer := 0.0
var _laser_cooldown := 0.0
var _boss_reward_coins := 0
var _victory_unlocked_next := false
var _victory_is_stage := false
var _briefing_portrait: StarCatcherPilotPortrait
var _victory_portrait: StarCatcherPilotPortrait
var _galaxy_buttons: Array[Button] = []
var _galaxy_map: StarCatcherGalaxyMap
var _hazard_layer: StarCatcherHazardLayer
var _stage_banner: PanelContainer
var _stage_banner_title: Label
var _stage_banner_sub: Label
var _stage_banner_timer := 0.0
var _boss_intro_banner: PanelContainer
var _boss_intro_title: Label
var _boss_intro_sub: Label
var _boss_intro_timer := 0.0

# Current run stats
var score := 0
var lives := MAX_LIVES
var level := 1
var stars_caught := 0
var run_coins := 0
var combo_count := 0
var combo_multiplier := 1
var max_run_combo := 1
var new_record_broken := false
var previous_best := 0

# Persistent record, currency, skins & lifetime stats
var best := 0
var best_combo := 1
var best_level := 1
var games_played := 0
var total_stars := 0
var space_coins := 0
var owned_skins: Array[String] = ["classic"]
var equipped_skin := "classic"
var muted := false

# Active power-up timers
var magnet_time := 0.0
var slow_time := 0.0

# Feel & fairness state
var _shake_strength := 0.0
var _last_rock_x := -999.0
var _combo_pop := 0.0
var _spawn_arc_cooldown := 8
var _pending_arc_positions: Array[Vector2] = []
var _viewport_size := Vector2(720.0, 1280.0)
var _shop_action_buttons: Dictionary = {}
var _dying := false
var _death_timer := 0.0

@onready var background: StarCatcherBackground = $Background
@onready var objects: Node2D = $Objects
@onready var lasers: Node2D = $Lasers
@onready var player: StarCatcherPlayer = $Player
@onready var effects: StarCatcherEffects = $Effects
@onready var audio: StarCatcherAudio = $Audio
@onready var spawn_timer: Timer = $SpawnTimer

# Gameplay HUD
@onready var game_hud: Control = $HUD/GameHUD
@onready var top_bar: PanelContainer = $HUD/GameHUD/TopBar
@onready var score_label: Label = $HUD/GameHUD/TopBar/BarVBox/TopRow/LeftBox/ScoreLabel
@onready var hud_coins_row: HBoxContainer = $HUD/GameHUD/TopBar/BarVBox/TopRow/LeftBox/HudCoinsRow
@onready var hud_coins_label: Label = $HUD/GameHUD/TopBar/BarVBox/TopRow/LeftBox/HudCoinsRow/HudCoinsLabel
@onready var level_label: Label = $HUD/GameHUD/TopBar/BarVBox/TopRow/CenterBox/LevelLabel
@onready var combo_label: Label = $HUD/GameHUD/TopBar/BarVBox/TopRow/CenterBox/ComboLabel
@onready var best_label: Label = $HUD/GameHUD/TopBar/BarVBox/TopRow/RightBox/BestLabel
@onready var sound_button: Button = $HUD/GameHUD/TopBar/BarVBox/TopRow/RightBox/ButtonsRow/SoundButton
@onready var pause_button: Button = $HUD/GameHUD/TopBar/BarVBox/TopRow/RightBox/ButtonsRow/PauseButton
@onready var level_progress: ProgressBar = $HUD/GameHUD/TopBar/BarVBox/LevelProgress
@onready var shield_badge: PanelContainer = $HUD/GameHUD/PowerUpBar/ShieldBadge
@onready var magnet_badge: PanelContainer = $HUD/GameHUD/PowerUpBar/MagnetBadge
@onready var magnet_bar: ProgressBar = $HUD/GameHUD/PowerUpBar/MagnetBadge/VBox/Bar
@onready var slow_badge: PanelContainer = $HUD/GameHUD/PowerUpBar/SlowBadge
@onready var slow_bar: ProgressBar = $HUD/GameHUD/PowerUpBar/SlowBadge/VBox/Bar
@onready var boss_panel: PanelContainer = $HUD/GameHUD/BossPanel
@onready var boss_name_label: Label = $HUD/GameHUD/BossPanel/VBox/HeaderRow/BossNameLabel
@onready var boss_hp_label: Label = $HUD/GameHUD/BossPanel/VBox/HeaderRow/BossHpLabel
@onready var boss_hp_bar: ProgressBar = $HUD/GameHUD/BossPanel/VBox/BossHpBar

# Mode Submenu Overlay
@onready var mode_overlay: ColorRect = $HUD/ModeOverlay
@onready var mode_card: PanelContainer = $HUD/ModeOverlay/ModeCard
@onready var mode_title: Label = $HUD/ModeOverlay/ModeCard/VBox/ModeTitle
@onready var story_mode_button: Button = $HUD/ModeOverlay/ModeCard/VBox/StoryModeButton
@onready var story_mode_sub: Label = $HUD/ModeOverlay/ModeCard/VBox/StoryModeSub
@onready var infinite_mode_button: Button = $HUD/ModeOverlay/ModeCard/VBox/InfiniteModeButton
@onready var infinite_mode_sub: Label = $HUD/ModeOverlay/ModeCard/VBox/InfiniteModeSub
@onready var mode_back_button: Button = $HUD/ModeOverlay/ModeCard/VBox/ModeBackButton

# Galaxy Selector & Briefing Overlay
@onready var galaxy_overlay: ColorRect = $HUD/GalaxyOverlay
@onready var galaxy_card: PanelContainer = $HUD/GalaxyOverlay/GalaxyCard
@onready var galaxy_roman: Label = $HUD/GalaxyOverlay/GalaxyCard/VBox/GalaxyRoman
@onready var galaxy_name: Label = $HUD/GalaxyOverlay/GalaxyCard/VBox/GalaxyName
@onready var galaxy_selector_row: HBoxContainer = $HUD/GalaxyOverlay/GalaxyCard/VBox/SelectorRow
@onready var briefing_box: PanelContainer = $HUD/GalaxyOverlay/GalaxyCard/VBox/BriefingBox
@onready var briefing_portrait_holder: CenterContainer = $HUD/GalaxyOverlay/GalaxyCard/VBox/BriefingBox/Row/PortraitHolder
@onready var pilot_name_label: Label = $HUD/GalaxyOverlay/GalaxyCard/VBox/BriefingBox/Row/DialogVBox/PilotName
@onready var briefing_text: Label = $HUD/GalaxyOverlay/GalaxyCard/VBox/BriefingBox/Row/DialogVBox/BriefingText
@onready var galaxy_meta: Label = $HUD/GalaxyOverlay/GalaxyCard/VBox/GalaxyMeta
@onready var launch_button: Button = $HUD/GalaxyOverlay/GalaxyCard/VBox/LaunchButton
@onready var galaxy_back_button: Button = $HUD/GalaxyOverlay/GalaxyCard/VBox/GalaxyBackButton

# Victory Overlay
@onready var victory_overlay: ColorRect = $HUD/VictoryOverlay
@onready var victory_card: PanelContainer = $HUD/VictoryOverlay/VictoryCard
@onready var victory_title: Label = $HUD/VictoryOverlay/VictoryCard/VBox/VictoryTitle
@onready var victory_portrait_holder: CenterContainer = $HUD/VictoryOverlay/VictoryCard/VBox/PortraitHolder
@onready var victory_message: Label = $HUD/VictoryOverlay/VictoryCard/VBox/VictoryMessage
@onready var victory_stats: Label = $HUD/VictoryOverlay/VictoryCard/VBox/VictoryStats
@onready var next_galaxy_button: Button = $HUD/VictoryOverlay/VictoryCard/VBox/NextGalaxyButton
@onready var victory_menu_button: Button = $HUD/VictoryOverlay/VictoryCard/VBox/VictoryMenuButton

# Menu Overlay
@onready var menu_overlay: Control = $HUD/MenuOverlay
@onready var menu_coins_pill: PanelContainer = $HUD/MenuOverlay/MenuCoinsPill
@onready var menu_coins_row: HBoxContainer = $HUD/MenuOverlay/MenuCoinsPill/Row
@onready var menu_coins_label: Label = $HUD/MenuOverlay/MenuCoinsPill/Row/MenuCoinsLabel
@onready var menu_sound_button: Button = $HUD/MenuOverlay/MenuSoundButton
@onready var menu_title: Label = $HUD/MenuOverlay/CenterVBox/TitleBox/TitleLabel
@onready var menu_subtitle: Label = $HUD/MenuOverlay/CenterVBox/TitleBox/SubtitleLabel
@onready var record_card: PanelContainer = $HUD/MenuOverlay/CenterVBox/RecordCard
@onready var menu_best_value: Label = $HUD/MenuOverlay/CenterVBox/RecordCard/VBox/MenuBestValue
@onready var menu_stats_label: Label = $HUD/MenuOverlay/CenterVBox/RecordCard/VBox/MenuStatsLabel
@onready var start_button: Button = $HUD/MenuOverlay/CenterVBox/StartButton
@onready var shop_button: Button = $HUD/MenuOverlay/CenterVBox/ShopRow/ShopButton
@onready var guide_button: Button = $HUD/MenuOverlay/GuideButton
@onready var controls_hint: Label = $HUD/MenuOverlay/CenterVBox/ControlsHint

# Guide Modal
@onready var guide_overlay: ColorRect = $HUD/GuideOverlay
@onready var guide_card: PanelContainer = $HUD/GuideOverlay/GuideCard
@onready var guide_title: Label = $HUD/GuideOverlay/GuideCard/VBox/GuideTitle
@onready var guide_list: VBoxContainer = $HUD/GuideOverlay/GuideCard/VBox/GuideList
@onready var guide_close_button: Button = $HUD/GuideOverlay/GuideCard/VBox/GuideCloseButton

# Skins Shop Modal
@onready var shop_overlay: ColorRect = $HUD/ShopOverlay
@onready var shop_card: PanelContainer = $HUD/ShopOverlay/ShopCard
@onready var shop_title: Label = $HUD/ShopOverlay/ShopCard/VBox/HeaderRow/ShopTitle
@onready var shop_coins_pill: PanelContainer = $HUD/ShopOverlay/ShopCard/VBox/HeaderRow/ShopCoinsPill
@onready var shop_coins_row: HBoxContainer = $HUD/ShopOverlay/ShopCard/VBox/HeaderRow/ShopCoinsPill/Row
@onready var shop_coins_label: Label = $HUD/ShopOverlay/ShopCard/VBox/HeaderRow/ShopCoinsPill/Row/ShopCoinsLabel
@onready var shop_hint: Label = $HUD/ShopOverlay/ShopCard/VBox/ShopHint
@onready var skin_list: VBoxContainer = $HUD/ShopOverlay/ShopCard/VBox/Scroll/SkinList
@onready var shop_close_button: Button = $HUD/ShopOverlay/ShopCard/VBox/ShopCloseButton

# Pause Overlay
@onready var pause_overlay: ColorRect = $HUD/PauseOverlay
@onready var pause_card: PanelContainer = $HUD/PauseOverlay/PauseCard
@onready var pause_stats: Label = $HUD/PauseOverlay/PauseCard/VBox/PauseStats
@onready var resume_button: Button = $HUD/PauseOverlay/PauseCard/VBox/ResumeButton
@onready var pause_restart_button: Button = $HUD/PauseOverlay/PauseCard/VBox/PauseRestartButton
@onready var pause_menu_button: Button = $HUD/PauseOverlay/PauseCard/VBox/PauseMenuButton

# Game Over Overlay
@onready var game_over_overlay: ColorRect = $HUD/GameOverOverlay
@onready var game_over_card: PanelContainer = $HUD/GameOverOverlay/GameOverCard
@onready var game_over_title: Label = $HUD/GameOverOverlay/GameOverCard/VBox/GameOverTitle
@onready var new_record_banner: PanelContainer = $HUD/GameOverOverlay/GameOverCard/VBox/NewRecordBanner
@onready var go_score_value: Label = $HUD/GameOverOverlay/GameOverCard/VBox/StatsGrid/ScoreValue
@onready var go_best_value: Label = $HUD/GameOverOverlay/GameOverCard/VBox/StatsGrid/BestValue
@onready var go_coins_value: Label = $HUD/GameOverOverlay/GameOverCard/VBox/StatsGrid/CoinsValue
@onready var go_level_value: Label = $HUD/GameOverOverlay/GameOverCard/VBox/StatsGrid/LevelValue
@onready var go_stars_value: Label = $HUD/GameOverOverlay/GameOverCard/VBox/StatsGrid/StarsValue
@onready var go_combo_value: Label = $HUD/GameOverOverlay/GameOverCard/VBox/StatsGrid/ComboValue
@onready var restart_button: Button = $HUD/GameOverOverlay/GameOverCard/VBox/RestartButton
@onready var go_menu_button: Button = $HUD/GameOverOverlay/GameOverCard/VBox/GameOverMenuButton


func _ready() -> void:
	_viewport_size = get_viewport_rect().size
	_load_data()
	_apply_styles()
	_add_coin_icons()
	_setup_story_ui()
	_setup_story_overlays()
	_populate_guide()
	_rebuild_shop()
	player.set_skin(equipped_skin)

	player.area_entered.connect(_on_player_hit)
	spawn_timer.timeout.connect(_on_spawn_timer_timeout)

	start_button.pressed.connect(func() -> void:
		audio.play_sfx("click")
		open_mode_menu()
	)
	story_mode_button.pressed.connect(func() -> void:
		audio.play_sfx("click")
		open_galaxy_select()
	)
	infinite_mode_button.pressed.connect(func() -> void:
		audio.play_sfx("click")
		start_infinite()
	)
	mode_back_button.pressed.connect(func() -> void:
		audio.play_sfx("click")
		close_mode_menu()
	)
	launch_button.pressed.connect(func() -> void:
		audio.play_sfx("click")
		start_story_level(selected_galaxy, selected_stage)
	)
	galaxy_back_button.pressed.connect(func() -> void:
		audio.play_sfx("click")
		galaxy_overlay.hide()
		open_mode_menu()
	)
	next_galaxy_button.pressed.connect(func() -> void:
		audio.play_sfx("click")
		_on_next_galaxy_pressed()
	)
	victory_menu_button.pressed.connect(func() -> void:
		audio.play_sfx("click")
		if _victory_is_stage and game_mode == Mode.STORY:
			victory_overlay.hide()
			open_galaxy_select()
		else:
			show_menu()
	)
	shop_button.pressed.connect(func() -> void:
		audio.play_sfx("click")
		open_shop()
	)
	shop_close_button.pressed.connect(func() -> void:
		audio.play_sfx("click")
		close_shop()
	)
	guide_button.pressed.connect(func() -> void:
		audio.play_sfx("click")
		open_guide()
	)
	guide_close_button.pressed.connect(func() -> void:
		audio.play_sfx("click")
		close_guide()
	)
	restart_button.pressed.connect(func() -> void:
		audio.play_sfx("click")
		start_game()
	)
	pause_restart_button.pressed.connect(func() -> void:
		audio.play_sfx("click")
		start_game()
	)
	pause_button.pressed.connect(func() -> void:
		audio.play_sfx("click")
		toggle_pause()
	)
	resume_button.pressed.connect(func() -> void:
		audio.play_sfx("click")
		toggle_pause()
	)
	pause_menu_button.pressed.connect(func() -> void:
		audio.play_sfx("click")
		show_menu()
	)
	go_menu_button.pressed.connect(func() -> void:
		audio.play_sfx("click")
		show_menu()
	)
	sound_button.pressed.connect(toggle_mute)
	menu_sound_button.pressed.connect(toggle_mute)

	_update_sound_buttons()
	_update_coins_ui()
	show_menu()


func _apply_styles() -> void:
	# Brushed-metal bulkhead panels
	top_bar.add_theme_stylebox_override("panel", StarCatcherUIStyle.make_metal_panel(Color("162038"), Color("7dd3fc"), 14, 0.90))
	record_card.add_theme_stylebox_override("panel", StarCatcherUIStyle.make_metal_panel(Color("1a223b"), Color("ffe81f"), 22, 0.92))
	menu_coins_pill.add_theme_stylebox_override("panel", StarCatcherUIStyle.make_metal_panel(Color("26173d"), Color("c084fc"), 10, 0.94))
	shop_coins_pill.add_theme_stylebox_override("panel", StarCatcherUIStyle.make_metal_panel(Color("26173d"), Color("c084fc"), 8, 0.96))
	guide_card.add_theme_stylebox_override("panel", StarCatcherUIStyle.make_metal_panel(Color("141d33"), Color("7dd3fc"), 24, 0.96))
	shop_card.add_theme_stylebox_override("panel", StarCatcherUIStyle.make_metal_panel(Color("161830"), Color("c084fc"), 24, 0.96))
	pause_card.add_theme_stylebox_override("panel", StarCatcherUIStyle.make_metal_panel(Color("141d33"), Color("7dd3fc"), 26, 0.96))
	game_over_card.add_theme_stylebox_override("panel", StarCatcherUIStyle.make_metal_panel(Color("191c31"), Color("ffe81f"), 26, 0.96))
	mode_card.add_theme_stylebox_override("panel", StarCatcherUIStyle.make_metal_panel(Color("151d34"), Color("ffe81f"), 26, 0.96))
	galaxy_card.add_theme_stylebox_override("panel", StarCatcherUIStyle.make_metal_panel(Color("151d34"), Color("38bdf8"), 24, 0.96))
	briefing_box.add_theme_stylebox_override("panel", StarCatcherUIStyle.make_panel(Color(0.06, 0.10, 0.22, 0.90), Color(0.31, 0.76, 0.97, 0.45), 14, 2, 12))
	victory_card.add_theme_stylebox_override("panel", StarCatcherUIStyle.make_metal_panel(Color("181d34"), Color("ffe81f"), 26, 0.97))
	boss_panel.add_theme_stylebox_override("panel", StarCatcherUIStyle.make_metal_panel(Color("281018"), Color("ff5252"), 10, 0.92))
	new_record_banner.add_theme_stylebox_override("panel", StarCatcherUIStyle.make_panel(Color(0.95, 0.72, 0.06, 0.25), Color("ffe81f"), 10, 2, 8))

	# Power-up badges
	shield_badge.add_theme_stylebox_override("panel", StarCatcherUIStyle.make_panel(Color(0.05, 0.25, 0.38, 0.90), Color("38bdf8"), 8, 2, 8))
	magnet_badge.add_theme_stylebox_override("panel", StarCatcherUIStyle.make_panel(Color(0.22, 0.11, 0.38, 0.90), Color("c084fc"), 8, 2, 8))
	slow_badge.add_theme_stylebox_override("panel", StarCatcherUIStyle.make_panel(Color(0.05, 0.28, 0.20, 0.90), Color("34d399"), 8, 2, 8))
	StarCatcherUIStyle.style_heading_label($HUD/GameHUD/PowerUpBar/ShieldBadge/Label, Color("bae6fd"), 2)
	StarCatcherUIStyle.style_heading_label($HUD/GameHUD/PowerUpBar/MagnetBadge/VBox/Label, Color("f0abfc"), 2)
	StarCatcherUIStyle.style_heading_label($HUD/GameHUD/PowerUpBar/SlowBadge/VBox/Label, Color("a7f3d0"), 2)

	# Progress bars
	StarCatcherUIStyle.style_progress_bar(level_progress, Color("38bdf8"))
	StarCatcherUIStyle.style_progress_bar(magnet_bar, Color("c084fc"))
	StarCatcherUIStyle.style_progress_bar(slow_bar, Color("34d399"))
	StarCatcherUIStyle.style_progress_bar(boss_hp_bar, Color("ef4444"), Color(0.12, 0.04, 0.08, 0.95))

	# Riveted metal plate buttons
	StarCatcherUIStyle.make_button_styles(start_button, Color("16a34a"), Color("86efac"))
	StarCatcherUIStyle.make_button_styles(story_mode_button, Color("0284c7"), Color("7dd3fc"))
	StarCatcherUIStyle.make_button_styles(infinite_mode_button, Color("d97706"), Color("ffe81f"))
	StarCatcherUIStyle.make_button_styles(mode_back_button, Color("475569"), Color("94a3b8"))
	StarCatcherUIStyle.make_button_styles(launch_button, Color("16a34a"), Color("86efac"))
	StarCatcherUIStyle.make_button_styles(galaxy_back_button, Color("475569"), Color("94a3b8"))
	StarCatcherUIStyle.make_button_styles(next_galaxy_button, Color("16a34a"), Color("86efac"))
	StarCatcherUIStyle.make_button_styles(victory_menu_button, Color("475569"), Color("94a3b8"))
	StarCatcherUIStyle.make_button_styles(shop_button, Color("7e22ce"), Color("d8b4fe"))
	StarCatcherUIStyle.make_round_metal_button_styles(guide_button, Color("0284c7"), Color("7dd3fc"), 76)
	StarCatcherUIStyle.make_button_styles(guide_close_button, Color("0284c7"), Color("7dd3fc"))
	StarCatcherUIStyle.make_button_styles(shop_close_button, Color("475569"), Color("94a3b8"))
	StarCatcherUIStyle.make_button_styles(restart_button, Color("16a34a"), Color("86efac"))
	StarCatcherUIStyle.make_button_styles(resume_button, Color("16a34a"), Color("86efac"))
	StarCatcherUIStyle.make_button_styles(pause_restart_button, Color("0284c7"), Color("7dd3fc"))
	StarCatcherUIStyle.make_button_styles(pause_menu_button, Color("475569"), Color("94a3b8"))
	StarCatcherUIStyle.make_button_styles(go_menu_button, Color("475569"), Color("94a3b8"))
	StarCatcherUIStyle.make_button_styles(pause_button, Color("334155"), Color("7dd3fc"))
	StarCatcherUIStyle.make_button_styles(sound_button, Color("334155"), Color("7dd3fc"))
	StarCatcherUIStyle.make_button_styles(menu_sound_button, Color("334155"), Color("7dd3fc"))

	# Star Wars-inspired typography & colors
	StarCatcherUIStyle.style_title_label(menu_title, StarCatcherUIStyle.STAR_WARS_YELLOW, 9)
	StarCatcherUIStyle.style_body_label(menu_subtitle, Color("bae6fd"), true)
	StarCatcherUIStyle.style_heading_label($HUD/MenuOverlay/CenterVBox/RecordCard/VBox/RecordTitle, Color("e2e8f0"), 2)
	StarCatcherUIStyle.style_title_label(menu_best_value, StarCatcherUIStyle.STAR_WARS_YELLOW, 6)
	StarCatcherUIStyle.style_body_label(menu_stats_label, Color("cbd5e1"), false)
	StarCatcherUIStyle.style_body_label(controls_hint, Color("94a3b8"), false)

	StarCatcherUIStyle.style_heading_label(menu_coins_label, Color("f5d0fe"), 2)
	StarCatcherUIStyle.style_heading_label(hud_coins_label, Color("f5d0fe"), 2)
	StarCatcherUIStyle.style_heading_label(shop_coins_label, Color("f5d0fe"), 2)

	StarCatcherUIStyle.style_heading_label(guide_title, Color("7dd3fc"), 4)
	StarCatcherUIStyle.style_heading_label(shop_title, Color("e9d5ff"), 4)
	StarCatcherUIStyle.style_body_label(shop_hint, Color("cbd5e1"), false)

	StarCatcherUIStyle.style_heading_label(score_label, Color("ffffff"), 3)
	StarCatcherUIStyle.style_heading_label(level_label, Color("7dd3fc"), 2)
	StarCatcherUIStyle.style_heading_label(combo_label, StarCatcherUIStyle.STAR_WARS_YELLOW, 3)
	StarCatcherUIStyle.style_heading_label(best_label, StarCatcherUIStyle.STAR_WARS_YELLOW, 2)

	StarCatcherUIStyle.style_title_label($HUD/PauseOverlay/PauseCard/VBox/PauseTitle, Color("e2e8f0"), 6)
	StarCatcherUIStyle.style_body_label(pause_stats, Color("cbd5e1"), true)

	StarCatcherUIStyle.style_title_label(game_over_title, Color("fca5a5"), 6)
	StarCatcherUIStyle.style_heading_label($HUD/GameOverOverlay/GameOverCard/VBox/NewRecordBanner/Label, StarCatcherUIStyle.STAR_WARS_YELLOW, 3)

	for key_path in [
		"HUD/GameOverOverlay/GameOverCard/VBox/StatsGrid/ScoreKey",
		"HUD/GameOverOverlay/GameOverCard/VBox/StatsGrid/BestKey",
		"HUD/GameOverOverlay/GameOverCard/VBox/StatsGrid/CoinsKey",
		"HUD/GameOverOverlay/GameOverCard/VBox/StatsGrid/LevelKey",
		"HUD/GameOverOverlay/GameOverCard/VBox/StatsGrid/StarsKey",
		"HUD/GameOverOverlay/GameOverCard/VBox/StatsGrid/ComboKey",
	]:
		StarCatcherUIStyle.style_body_label(get_node(key_path), Color("cbd5e1"), true)

	StarCatcherUIStyle.style_heading_label(go_score_value, Color("ffffff"), 3)
	StarCatcherUIStyle.style_heading_label(go_best_value, StarCatcherUIStyle.STAR_WARS_YELLOW, 3)
	StarCatcherUIStyle.style_heading_label(go_coins_value, Color("e879f9"), 3)
	StarCatcherUIStyle.style_heading_label(go_level_value, Color("7dd3fc"), 3)
	StarCatcherUIStyle.style_heading_label(go_stars_value, Color("fde047"), 3)
	StarCatcherUIStyle.style_heading_label(go_combo_value, Color("c084fc"), 3)

	StarCatcherUIStyle.style_title_label(mode_title, StarCatcherUIStyle.STAR_WARS_YELLOW, 5)
	StarCatcherUIStyle.style_body_label(story_mode_sub, Color("bae6fd"), true)
	StarCatcherUIStyle.style_body_label(infinite_mode_sub, Color("fde047"), true)
	StarCatcherUIStyle.style_heading_label(galaxy_roman, StarCatcherUIStyle.STAR_WARS_YELLOW, 2)
	StarCatcherUIStyle.style_title_label(galaxy_name, Color("f8fafc"), 5)
	StarCatcherUIStyle.style_heading_label(pilot_name_label, Color("7dd3fc"), 2)
	StarCatcherUIStyle.style_body_label(briefing_text, Color("f1f5f9"), false)
	StarCatcherUIStyle.style_body_label(galaxy_meta, Color("e879f9"), true)
	StarCatcherUIStyle.style_title_label(victory_title, StarCatcherUIStyle.STAR_WARS_YELLOW, 6)
	StarCatcherUIStyle.style_body_label(victory_message, Color("f1f5f9"), true)
	StarCatcherUIStyle.style_body_label(victory_stats, Color("e879f9"), true)
	StarCatcherUIStyle.style_heading_label(boss_name_label, Color("fca5a5"), 2)
	StarCatcherUIStyle.style_heading_label(boss_hp_label, Color("fde047"), 2)


func _add_coin_icons() -> void:
	var menu_icon := StarCatcherIconBadge.new(StarCatcherIconBadge.IconKind.SPACE_COIN)
	menu_coins_row.add_child(menu_icon)
	menu_coins_row.move_child(menu_icon, 0)

	var hud_icon := StarCatcherIconBadge.new(StarCatcherIconBadge.IconKind.SPACE_COIN)
	hud_icon.custom_minimum_size = Vector2(28, 28)
	hud_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_coins_row.add_child(hud_icon)
	hud_coins_row.move_child(hud_icon, 0)

	var shop_icon := StarCatcherIconBadge.new(StarCatcherIconBadge.IconKind.SPACE_COIN)
	shop_coins_row.add_child(shop_icon)
	shop_coins_row.move_child(shop_icon, 0)


func _populate_guide() -> void:
	var entries := [
		{"icon": StarCatcherIconBadge.IconKind.STAR, "title": "Estrella (+1 pt)", "desc": "Suma puntos y aumenta el combo seguido."},
		{"icon": StarCatcherIconBadge.IconKind.GOLD_STAR, "title": "Estrella Dorada (+5 pts)", "desc": "Da 5 puntos multiplicados por tu combo."},
		{"icon": StarCatcherIconBadge.IconKind.SPACE_COIN, "title": "Moneda Espacial (Rara)", "desc": "Se acumula para comprar skins de nave."},
		{"icon": StarCatcherIconBadge.IconKind.ROCK, "title": "Roca (Peligro)", "desc": "Termina la partida al instante si no llevas escudo."},
		{"icon": StarCatcherIconBadge.IconKind.SHIELD, "title": "Escudo", "desc": "Bloquea 1 impacto de roca. No es acumulable."},
		{"icon": StarCatcherIconBadge.IconKind.MAGNET, "title": "Imán (6 s)", "desc": "Atrae estrellas y monedas espaciales."},
		{"icon": StarCatcherIconBadge.IconKind.SLOW_MO, "title": "Lento (5 s)", "desc": "Ralentiza la caída y aparición de objetos."},
	]
	for entry in entries:
		var row_panel := PanelContainer.new()
		row_panel.add_theme_stylebox_override("panel", StarCatcherUIStyle.make_panel(Color(0.10, 0.14, 0.30, 0.85), Color(0.35, 0.48, 0.80, 0.32), 14, 1, 10))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 14)

		var icon := StarCatcherIconBadge.new(entry["icon"])
		icon.custom_minimum_size = Vector2(44, 44)
		row.add_child(icon)

		var text_box := VBoxContainer.new()
		text_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		text_box.add_theme_constant_override("separation", 2)

		var title_lbl := Label.new()
		title_lbl.text = str(entry["title"])
		title_lbl.add_theme_font_size_override("font_size", 19)
		StarCatcherUIStyle.style_heading_label(title_lbl, Color("f8fafc"), 2)
		text_box.add_child(title_lbl)

		var desc_lbl := Label.new()
		desc_lbl.text = str(entry["desc"])
		desc_lbl.add_theme_font_size_override("font_size", 17)
		StarCatcherUIStyle.style_body_label(desc_lbl, Color("cbd5e1"), false)
		desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		text_box.add_child(desc_lbl)

		row.add_child(text_box)
		row_panel.add_child(row)
		guide_list.add_child(row_panel)


func _rebuild_shop() -> void:
	_shop_action_buttons.clear()
	for child in skin_list.get_children():
		child.queue_free()

	for skin in StarCatcherSkins.SKINS:
		var skin_id := str(skin["id"])
		var skin_name := str(skin["name"])
		var price := int(skin["price"])
		var accent: Color = skin["accent"]
		var is_owned := owned_skins.has(skin_id)
		var is_equipped := equipped_skin == skin_id

		var card := PanelContainer.new()
		var border_col := Color("4ade80") if is_equipped else Color(accent.r, accent.g, accent.b, 0.55)
		card.add_theme_stylebox_override("panel", StarCatcherUIStyle.make_panel(Color(0.09, 0.12, 0.28, 0.90), border_col, 16, 2, 12))

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 14)

		var preview := StarCatcherSkinPreview.new(skin_id)
		row.add_child(preview)

		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.alignment = BoxContainer.ALIGNMENT_CENTER
		info.add_theme_constant_override("separation", 4)

		var name_lbl := Label.new()
		name_lbl.text = skin_name
		name_lbl.add_theme_font_size_override("font_size", 21)
		StarCatcherUIStyle.style_heading_label(name_lbl, Color("f8fafc"), 2)
		info.add_child(name_lbl)

		var status_lbl := Label.new()
		if is_equipped:
			status_lbl.text = "Equipada"
			StarCatcherUIStyle.style_body_label(status_lbl, Color("86efac"), true)
		elif is_owned:
			status_lbl.text = "Desbloqueada"
			StarCatcherUIStyle.style_body_label(status_lbl, Color("7dd3fc"), true)
		else:
			status_lbl.text = "%d monedas" % price
			StarCatcherUIStyle.style_body_label(status_lbl, Color("e879f9"), true)
		status_lbl.add_theme_font_size_override("font_size", 19)
		info.add_child(status_lbl)

		row.add_child(info)

		var btn := Button.new()
		btn.custom_minimum_size = Vector2(180, 62)
		btn.focus_mode = Control.FOCUS_NONE
		btn.add_theme_font_size_override("font_size", 18)
		if is_equipped:
			btn.text = "EQUIPADA"
			btn.disabled = true
			StarCatcherUIStyle.make_button_styles(btn, Color(0.08, 0.45, 0.25), Color("86efac"), 14, 2)
		elif is_owned:
			btn.text = "EQUIPAR"
			StarCatcherUIStyle.make_button_styles(btn, Color("0284c7"), Color("7dd3fc"), 14, 2)
		else:
			btn.text = "COMPRAR"
			var can_afford := space_coins >= price
			if can_afford:
				StarCatcherUIStyle.make_button_styles(btn, Color("7e22ce"), Color("e9d5ff"), 14, 2)
			else:
				StarCatcherUIStyle.make_button_styles(btn, Color(0.20, 0.22, 0.34), Color(0.38, 0.42, 0.56), 14, 2)
				btn.add_theme_color_override("font_color", Color("94a3b8"))
		btn.pressed.connect(func() -> void:
			_on_skin_button_pressed(skin_id)
		)
		row.add_child(btn)
		_shop_action_buttons[skin_id] = btn

		card.add_child(row)
		skin_list.add_child(card)


func _on_skin_button_pressed(skin_id: String) -> void:
	if owned_skins.has(skin_id):
		equip_skin(skin_id)
	else:
		buy_skin(skin_id)


func buy_skin(skin_id: String) -> bool:
	if owned_skins.has(skin_id):
		return equip_skin(skin_id)
	var skin := StarCatcherSkins.get_skin(skin_id)
	if str(skin["id"]) != skin_id:
		return false
	var price := int(skin["price"])
	if space_coins < price:
		audio.play_sfx("error")
		return false
	space_coins -= price
	owned_skins.append(skin_id)
	equipped_skin = skin_id
	player.set_skin(equipped_skin)
	audio.play_sfx("buy")
	_save_data()
	_update_coins_ui()
	_rebuild_shop()
	return true


func equip_skin(skin_id: String) -> bool:
	if not owned_skins.has(skin_id):
		return false
	equipped_skin = skin_id
	player.set_skin(equipped_skin)
	audio.play_sfx("click")
	_save_data()
	_rebuild_shop()
	return true


func open_guide() -> void:
	shop_overlay.hide()
	guide_overlay.show()


func close_guide() -> void:
	guide_overlay.hide()


func open_shop() -> void:
	guide_overlay.hide()
	_update_coins_ui()
	_rebuild_shop()
	shop_overlay.show()


func close_shop() -> void:
	shop_overlay.hide()


func _setup_story_overlays() -> void:
	_hazard_layer = StarCatcherHazardLayer.new()
	add_child(_hazard_layer)
	move_child(_hazard_layer, objects.get_index() + 1)

	# Stage identity banner (top-center)
	_stage_banner = PanelContainer.new()
	_stage_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage_banner.visible = false
	_stage_banner.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_stage_banner.offset_left = 56.0
	_stage_banner.offset_right = -56.0
	_stage_banner.offset_top = 224.0
	_stage_banner.offset_bottom = 312.0
	_stage_banner.add_theme_stylebox_override("panel", StarCatcherUIStyle.make_metal_panel(Color("101933"), Color("38bdf8"), 16, 0.92))
	var s_vbox := VBoxContainer.new()
	s_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	s_vbox.add_theme_constant_override("separation", 4)
	_stage_banner_title = Label.new()
	_stage_banner_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_stage_banner_title.add_theme_font_size_override("font_size", 24)
	StarCatcherUIStyle.style_title_label(_stage_banner_title, StarCatcherUIStyle.STAR_WARS_YELLOW, 4)
	_stage_banner_sub = Label.new()
	_stage_banner_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_stage_banner_sub.add_theme_font_size_override("font_size", 17)
	StarCatcherUIStyle.style_body_label(_stage_banner_sub, Color("bae6fd"), true)
	s_vbox.add_child(_stage_banner_title)
	s_vbox.add_child(_stage_banner_sub)
	_stage_banner.add_child(s_vbox)
	game_hud.add_child(_stage_banner)

	# Dramatic Boss Presentation Banner (center)
	_boss_intro_banner = PanelContainer.new()
	_boss_intro_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boss_intro_banner.visible = false
	_boss_intro_banner.set_anchors_preset(Control.PRESET_CENTER)
	_boss_intro_banner.offset_left = -290.0
	_boss_intro_banner.offset_right = 290.0
	_boss_intro_banner.offset_top = -100.0
	_boss_intro_banner.offset_bottom = 80.0
	_boss_intro_banner.add_theme_stylebox_override("panel", StarCatcherUIStyle.make_metal_panel(Color("260b16"), Color("ff5252"), 22, 0.95))
	var b_vbox := VBoxContainer.new()
	b_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	b_vbox.add_theme_constant_override("separation", 6)
	var b_warn := Label.new()
	b_warn.text = "⚠  ALERTA DE NIVEL 10  ⚠"
	b_warn.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b_warn.add_theme_font_size_override("font_size", 20)
	StarCatcherUIStyle.style_heading_label(b_warn, Color("fca5a5"), 3)
	_boss_intro_title = Label.new()
	_boss_intro_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_boss_intro_title.add_theme_font_size_override("font_size", 36)
	StarCatcherUIStyle.style_title_label(_boss_intro_title, StarCatcherUIStyle.STAR_WARS_YELLOW, 6)
	_boss_intro_sub = Label.new()
	_boss_intro_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_boss_intro_sub.add_theme_font_size_override("font_size", 19)
	StarCatcherUIStyle.style_body_label(_boss_intro_sub, Color("fecdd3"), true)
	b_vbox.add_child(b_warn)
	b_vbox.add_child(_boss_intro_title)
	b_vbox.add_child(_boss_intro_sub)
	_boss_intro_banner.add_child(b_vbox)
	game_hud.add_child(_boss_intro_banner)


func _setup_story_ui() -> void:
	_briefing_portrait = StarCatcherPilotPortrait.new(StarCatcherPilotPortrait.Mood.DETERMINED)
	_briefing_portrait.custom_minimum_size = Vector2(96, 96)
	briefing_portrait_holder.add_child(_briefing_portrait)

	_victory_portrait = StarCatcherPilotPortrait.new(StarCatcherPilotPortrait.Mood.VICTORY)
	_victory_portrait.custom_minimum_size = Vector2(130, 130)
	victory_portrait_holder.add_child(_victory_portrait)

	_galaxy_map = StarCatcherGalaxyMap.new()
	var g_vbox := galaxy_card.get_node("VBox") as VBoxContainer
	g_vbox.add_child(_galaxy_map)
	g_vbox.move_child(_galaxy_map, briefing_box.get_index())
	_galaxy_map.level_selected.connect(func(stage: int) -> void:
		audio.play_sfx("click")
		select_story_stage(stage)
	)

	_galaxy_buttons.clear()
	for i in StarCatcherStory.count():
		var g := StarCatcherStory.get_galaxy(i)
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(96, 56)
		btn.focus_mode = Control.FOCUS_NONE
		btn.text = str(g["roman"])
		btn.add_theme_font_size_override("font_size", 22)
		var idx := i
		btn.pressed.connect(func() -> void:
			if idx < story_unlocked:
				audio.play_sfx("click")
				select_galaxy(idx)
			else:
				audio.play_sfx("error")
		)
		galaxy_selector_row.add_child(btn)
		_galaxy_buttons.append(btn)


func open_mode_menu() -> void:
	guide_overlay.hide()
	shop_overlay.hide()
	galaxy_overlay.hide()
	victory_overlay.hide()
	story_mode_sub.text = "Galaxias desbloqueadas: %d / %d  •  Jefes finales" % [story_unlocked, StarCatcherStory.count()]
	infinite_mode_sub.text = "Récord: %d  •  Sin límites" % best
	mode_overlay.show()


func close_mode_menu() -> void:
	mode_overlay.hide()


func open_galaxy_select() -> void:
	mode_overlay.hide()
	var default_idx := clampi(story_cleared, 0, StarCatcherStory.count() - 1)
	if default_idx >= story_unlocked:
		default_idx = story_unlocked - 1
	select_galaxy(default_idx)
	galaxy_overlay.show()


func select_galaxy(index: int) -> void:
	selected_galaxy = clampi(index, 0, StarCatcherStory.count() - 1)
	var g := StarCatcherStory.get_galaxy(selected_galaxy)
	galaxy_roman.text = "GALAXIA %s" % str(g["roman"])
	galaxy_name.text = str(g["name"]).to_upper()
	_briefing_portrait.set_mood(StarCatcherPilotPortrait.Mood.DETERMINED)

	var max_stage := 10 if selected_galaxy < story_cleared else clampi(galaxy_stages_unlocked[selected_galaxy], 1, 10)
	select_story_stage(max_stage)

	for i in _galaxy_buttons.size():
		var btn := _galaxy_buttons[i]
		var unlocked := i < story_unlocked
		if i == selected_galaxy:
			StarCatcherUIStyle.make_button_styles(btn, Color("0284c7"), StarCatcherUIStyle.STAR_WARS_YELLOW)
		elif i < story_cleared:
			StarCatcherUIStyle.make_button_styles(btn, Color("16a34a"), Color("86efac"))
		elif unlocked:
			StarCatcherUIStyle.make_button_styles(btn, Color("334155"), Color("7dd3fc"))
		else:
			StarCatcherUIStyle.make_button_styles(btn, Color("1e293b"), Color("475569"))
			btn.add_theme_color_override("font_color", Color("64748b"))

	background.set_galaxy_theme(g["bg_top"], g["bg_mid"], g["bg_bot"], g["nebula_1"], g["nebula_2"], g["nebula_3"])


func select_story_stage(stage: int) -> void:
	var g := StarCatcherStory.get_galaxy(selected_galaxy)
	var unlocked_s := clampi(galaxy_stages_unlocked[selected_galaxy], 1, 10)
	var is_cleared := selected_galaxy < story_cleared
	selected_stage = clampi(stage, 1, 10 if is_cleared else unlocked_s)
	var lvl := StarCatcherStory.get_level(selected_galaxy, selected_stage - 1)
	var mech := str(lvl["mechanic"])
	briefing_text.text = "NIVEL %d/10: %s\n%s" % [selected_stage, str(lvl["name"]).to_upper(), str(lvl["desc"])]
	galaxy_meta.text = "%s  •  Meta: %d pts  •  Jefe: %s (Nv 10)" % [
		StarCatcherStory.get_mechanic_label(mech),
		int(lvl["goal"]),
		str(g["boss_name"]),
	]
	launch_button.text = "COMBATIR JEFE (NV 10)" if selected_stage == 10 else "JUGAR NIVEL %d" % selected_stage
	_galaxy_map.set_map_state(unlocked_s, selected_stage, is_cleared, g["accent"])


func start_infinite() -> void:
	game_mode = Mode.INFINITE
	background.reset_default_theme()
	start_game()


func start_story_level(index: int, start_stage := -1) -> void:
	game_mode = Mode.STORY
	selected_galaxy = clampi(index, 0, StarCatcherStory.count() - 1)
	if start_stage > 0:
		selected_stage = clampi(start_stage, 1, StarCatcherStory.get_level_count(selected_galaxy))
	story_stage = selected_stage
	story_progress = 0
	var g := StarCatcherStory.get_galaxy(selected_galaxy)
	background.set_galaxy_theme(g["bg_top"], g["bg_mid"], g["bg_bot"], g["nebula_1"], g["nebula_2"], g["nebula_3"])
	start_game()
	_apply_story_stage(true)


func _on_next_galaxy_pressed() -> void:
	if _victory_is_stage:
		victory_overlay.hide()
		start_story_level(selected_galaxy, mini(story_stage + 1, 10))
	elif _victory_unlocked_next and selected_galaxy + 1 < StarCatcherStory.count():
		selected_galaxy += 1
		victory_overlay.hide()
		open_galaxy_select()
		select_galaxy(selected_galaxy)
	else:
		show_menu()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			if guide_overlay.visible:
				audio.play_sfx("click")
				close_guide()
			elif shop_overlay.visible:
				audio.play_sfx("click")
				close_shop()
			elif galaxy_overlay.visible:
				audio.play_sfx("click")
				galaxy_overlay.hide()
				open_mode_menu()
			elif mode_overlay.visible:
				audio.play_sfx("click")
				close_mode_menu()
			elif state == State.PLAYING or state == State.PAUSED:
				audio.play_sfx("click")
				toggle_pause()
		elif event.keycode == KEY_P:
			if state == State.PLAYING or state == State.PAUSED:
				audio.play_sfx("click")
				toggle_pause()
		elif event.keycode == KEY_ENTER or event.keycode == KEY_SPACE:
			if (state == State.MENU and not guide_overlay.visible and not shop_overlay.visible and not mode_overlay.visible and not galaxy_overlay.visible):
				audio.play_sfx("click")
				open_mode_menu()
			elif state == State.GAME_OVER:
				audio.play_sfx("click")
				start_game()
		elif event.keycode == KEY_M:
			toggle_mute()


func _process(delta: float) -> void:
	if _shake_strength > 0.0:
		_shake_strength = maxf(0.0, _shake_strength - delta * 34.0)
		position = Vector2(
			randf_range(-_shake_strength, _shake_strength),
			randf_range(-_shake_strength, _shake_strength)
		)
	else:
		position = Vector2.ZERO

	if _dying:
		_death_timer -= delta
		background.speed_multiplier = 0.28
		background.paused_motion = false
		if _death_timer <= 0.0:
			_dying = false
			_end_game()
		return

	if _boss_dying:
		_boss_death_timer -= delta
		background.speed_multiplier = 0.35
		background.paused_motion = false
		if _boss_death_timer <= 0.0:
			_boss_dying = false
			_show_story_victory()
		return

	if state == State.PLAYING:
		var effective_level := story_stage if game_mode == Mode.STORY else level
		var base_bg_speed := 1.0 + float(effective_level - 1) * 0.16
		background.speed_multiplier = base_bg_speed * (0.42 if slow_time > 0.0 else 1.0)
		background.paused_motion = false

		if _stage_banner_timer > 0.0:
			_stage_banner_timer -= delta
			if _stage_banner_timer <= 0.0:
				_stage_banner.hide()
		if _boss_intro_timer > 0.0:
			_boss_intro_timer -= delta
			if _boss_intro_timer <= 0.0:
				_boss_intro_banner.hide()
	elif state == State.PAUSED:
		background.paused_motion = true
	else:
		background.speed_multiplier = 0.72
		background.paused_motion = false

	if _combo_pop > 0.0:
		_combo_pop = maxf(0.0, _combo_pop - delta * 4.5)
		var s := 1.0 + _combo_pop * 0.28
		combo_label.scale = Vector2(s, s)
	else:
		combo_label.scale = Vector2.ONE


func _physics_process(delta: float) -> void:
	if state != State.PLAYING:
		return

	var obj_factor := 1.0
	if slow_time > 0.0:
		slow_time = maxf(0.0, slow_time - delta)
		obj_factor = SLOW_MO_FACTOR
		slow_badge.visible = true
		slow_bar.value = slow_time
	else:
		slow_badge.visible = false

	if magnet_time > 0.0:
		magnet_time = maxf(0.0, magnet_time - delta)
		player.magnet_active = true
		magnet_badge.visible = true
		magnet_bar.value = magnet_time
	else:
		player.magnet_active = false
		magnet_badge.visible = false

	shield_badge.visible = player.has_shield

	# Auto-fire laser upward while fighting a boss in Story mode
	if boss_active and active_boss != null and active_boss.active and not active_boss.arriving:
		_laser_cooldown -= delta
		if _laser_cooldown <= 0.0:
			_laser_cooldown = LASER_FIRE_INTERVAL
			_fire_player_laser(false)

	for child in objects.get_children():
		var obj := child as StarCatcherObject
		if obj == null or obj.is_queued_for_deletion():
			continue
		obj.speed_factor = obj_factor
		if magnet_time > 0.0 and (obj.kind == StarCatcherObject.Kind.STAR or obj.kind == StarCatcherObject.Kind.GOLD_STAR or obj.kind == StarCatcherObject.Kind.SPACE_COIN):
			var to_player := player.position - obj.position
			var dist := to_player.length()
			if dist < MAGNET_RANGE and dist > 1.0:
				obj.position += to_player.normalized() * MAGNET_PULL_SPEED * delta

	# Move power-up bar slightly lower when BossPanel is visible
	var bar_top := 234.0 if boss_panel.visible else 160.0
	$HUD/GameHUD/PowerUpBar.offset_top = bar_top
	$HUD/GameHUD/PowerUpBar.offset_bottom = bar_top + 46.0


func show_menu() -> void:
	state = State.MENU
	playing = false
	spawn_timer.stop()
	spawn_timer.paused = false
	_clear_objects()
	_clear_lasers()
	_clear_boss()
	effects.clear_all()
	_hazard_layer.reset_hazards()
	_pending_arc_positions.clear()
	_stage_banner.hide()
	_boss_intro_banner.hide()
	_stage_banner_timer = 0.0
	_boss_intro_timer = 0.0

	magnet_time = 0.0
	slow_time = 0.0
	_dying = false
	_death_timer = 0.0
	_boss_dying = false
	_boss_death_timer = 0.0
	_shake_strength = 0.0
	position = Vector2.ZERO
	background.reset_default_theme()

	_viewport_size = get_viewport_rect().size
	player.set_skin(equipped_skin)
	player.reset_state(_viewport_size.x * 0.5, 1085.0)
	player.active = false
	player.idle_mode = true

	game_hud.hide()
	boss_panel.hide()
	pause_overlay.hide()
	game_over_overlay.hide()
	victory_overlay.hide()
	mode_overlay.hide()
	galaxy_overlay.hide()
	guide_overlay.hide()
	shop_overlay.hide()
	menu_overlay.show()
	_update_menu_record()
	_update_coins_ui()


func start_game() -> void:
	_clear_objects()
	_clear_lasers()
	_clear_boss()
	effects.clear_all()
	_hazard_layer.reset_hazards()
	_pending_arc_positions.clear()
	_stage_banner.hide()
	_boss_intro_banner.hide()
	_stage_banner_timer = 0.0
	_boss_intro_timer = 0.0

	score = 0
	lives = MAX_LIVES
	level = 1
	stars_caught = 0
	run_coins = 0
	if game_mode == Mode.STORY:
		story_stage = clampi(selected_stage, 1, 10)
		story_progress = 0
	else:
		story_stage = 1
		story_progress = 0
		story_mechanic = "normal"
	combo_count = 0
	combo_multiplier = 1
	max_run_combo = 1
	new_record_broken = false
	previous_best = best
	magnet_time = 0.0
	slow_time = 0.0
	_laser_cooldown = 0.15
	_last_rock_x = -999.0
	_spawn_arc_cooldown = 7
	_dying = false
	_death_timer = 0.0
	_boss_dying = false
	_boss_death_timer = 0.0
	_shake_strength = 0.0
	position = Vector2.ZERO

	state = State.PLAYING
	playing = true

	_viewport_size = get_viewport_rect().size
	player.idle_mode = false
	player.set_skin(equipped_skin)
	player.reset_state(_viewport_size.x * 0.5, 1085.0)
	player.active = true

	menu_overlay.hide()
	mode_overlay.hide()
	galaxy_overlay.hide()
	victory_overlay.hide()
	guide_overlay.hide()
	shop_overlay.hide()
	pause_overlay.hide()
	game_over_overlay.hide()
	boss_panel.hide()
	game_hud.show()

	shield_badge.visible = false
	magnet_badge.visible = false
	slow_badge.visible = false

	_update_hud()
	_update_coins_ui()
	if game_mode == Mode.STORY:
		_apply_story_stage(true)
	spawn_timer.paused = false
	spawn_timer.start(START_INTERVAL)


func _apply_story_stage(show_banner := true) -> void:
	var g := StarCatcherStory.get_galaxy(selected_galaxy)
	var lvl_data := StarCatcherStory.get_level(selected_galaxy, story_stage - 1)
	story_goal = int(lvl_data["goal"])
	story_mechanic = str(lvl_data["mechanic"])
	var vw := get_viewport_rect().size.x

	_hazard_layer.accent_color = g["accent"]
	_hazard_layer.narrow_target = 1.0 if story_mechanic == "narrow" else 0.0
	_hazard_layer.fog_target = 1.0 if story_mechanic == "fog" else 0.0
	_hazard_layer.no_shield_active = (story_mechanic == "no_shield")

	if story_mechanic == "narrow":
		var wall := StarCatcherHazardLayer.NARROW_WALL_WIDTH + 34.0
		player.play_min_x = wall
		player.play_max_x = vw - wall
		player.target_x = clampf(player.target_x, player.play_min_x, player.play_max_x)
	else:
		player.play_min_x = StarCatcherPlayer.MARGIN
		player.play_max_x = vw - StarCatcherPlayer.MARGIN

	if show_banner:
		var total_lvls := StarCatcherStory.get_level_count(selected_galaxy)
		_stage_banner_title.text = "NIVEL %d/%d — %s" % [story_stage, total_lvls, str(lvl_data["name"]).to_upper()]
		_stage_banner_sub.text = "%s • %s" % [StarCatcherStory.get_mechanic_label(story_mechanic), str(lvl_data["desc"])]
		_stage_banner.show()
		_stage_banner_timer = 2.8

	_update_hud()


func toggle_pause() -> void:
	if state == State.PLAYING:
		state = State.PAUSED
		playing = false
		player.active = false
		spawn_timer.paused = true
		_set_objects_paused(true)
		if active_boss != null:
			active_boss.motion_paused = true
		pause_stats.text = "Puntos: %d  •  Récord: %d  •  Nivel: %d" % [score, maxi(best, score), level]
		pause_overlay.show()
	elif state == State.PAUSED:
		state = State.PLAYING
		playing = true
		player.active = true
		spawn_timer.paused = false
		_set_objects_paused(false)
		if active_boss != null:
			active_boss.motion_paused = false
		pause_overlay.hide()


func toggle_mute() -> void:
	muted = not muted
	audio.set_muted(muted)
	if not muted:
		audio.play_sfx("click")
	_update_sound_buttons()
	_save_data()


func spawn(kind: StarCatcherObject.Kind, at: Vector2) -> StarCatcherObject:
	var object: StarCatcherObject = FALLING_OBJECT.instantiate()
	object.kind = kind
	object.position = at
	var eff_level := story_stage if game_mode == Mode.STORY else level
	var fall_speed := minf(BASE_FALL_SPEED + float(score) * 4.5 + float(eff_level - 1) * 24.0, MAX_FALL_SPEED)
	if game_mode == Mode.STORY:
		if story_mechanic == "meteor_rain":
			fall_speed *= 1.16
		elif story_mechanic == "fast_wind":
			fall_speed *= 1.08
		elif story_mechanic == "hyper_speed":
			fall_speed *= 1.30
		elif story_mechanic == "gold_rush":
			fall_speed *= 1.10
	if kind == StarCatcherObject.Kind.ROCK:
		object.rock_scale = randf_range(0.88, 1.18)
		object.speed = fall_speed * randf_range(0.95, 1.12)
		if game_mode == Mode.STORY and story_mechanic == "fast_wind":
			object.horizontal_speed = randf_range(-135.0, 135.0)
		elif eff_level >= 3 and randf() < 0.35:
			object.horizontal_speed = randf_range(-95.0, 95.0)
	elif kind == StarCatcherObject.Kind.GOLD_STAR:
		object.speed = fall_speed * 1.12
		if game_mode == Mode.STORY and story_mechanic == "fast_wind":
			object.horizontal_speed = randf_range(-95.0, 95.0)
	elif kind == StarCatcherObject.Kind.SPACE_COIN:
		object.speed = minf(fall_speed * 0.85, 560.0)
	elif object.is_powerup():
		object.speed = minf(fall_speed * 0.78, 520.0)
	else:
		object.speed = fall_speed
		if game_mode == Mode.STORY and story_mechanic == "fast_wind":
			object.horizontal_speed = randf_range(-85.0, 85.0)
	object.missed.connect(_on_object_missed)
	objects.add_child(object)
	return object


func _on_spawn_timer_timeout() -> void:
	if state != State.PLAYING:
		return

	var vw := get_viewport_rect().size.x
	var min_x := player.play_min_x if (game_mode == Mode.STORY and story_mechanic == "narrow") else 62.0
	var max_x := player.play_max_x if (game_mode == Mode.STORY and story_mechanic == "narrow") else (vw - 62.0)

	# During boss fights only drop occasional shields or rare coins
	if boss_active:
		var r := randf()
		if r < 0.08:
			spawn(StarCatcherObject.Kind.SPACE_COIN, Vector2(randf_range(72.0, vw - 72.0), -60.0))
		elif r < 0.34 and not player.has_shield:
			spawn(StarCatcherObject.Kind.SHIELD, Vector2(randf_range(72.0, vw - 72.0), -60.0))
		spawn_timer.wait_time = 2.6
		return

	if not _pending_arc_positions.is_empty():
		var pos: Vector2 = _pending_arc_positions.pop_front()
		spawn(StarCatcherObject.Kind.STAR, pos)
		spawn_timer.wait_time = 0.22 if (game_mode == Mode.STORY and story_mechanic == "bonus_stars") else 0.24
		return

	_spawn_arc_cooldown -= 1
	var arc_chance := 0.78 if (game_mode == Mode.STORY and story_mechanic == "bonus_stars") else 0.48
	if _spawn_arc_cooldown <= 0 and randf() < arc_chance:
		_spawn_arc_cooldown = randi_range(4, 7) if (game_mode == Mode.STORY and story_mechanic == "bonus_stars") else randi_range(9, 14)
		var start_x := randf_range(min_x + 24.0, max_x - 24.0)
		var dir := 1.0 if start_x < vw * 0.5 else -1.0
		_pending_arc_positions = [
			Vector2(clampf(start_x + dir * 72.0, min_x, max_x), -60.0),
			Vector2(clampf(start_x + dir * 144.0, min_x, max_x), -60.0),
		]
		spawn(StarCatcherObject.Kind.STAR, Vector2(start_x, -60.0))
		spawn_timer.wait_time = 0.22
		return

	var kind := _pick_next_kind()
	var spawn_x := randf_range(min_x, max_x)

	if kind == StarCatcherObject.Kind.ROCK and _last_rock_x > 0.0:
		for attempt in 3:
			if absf(spawn_x - _last_rock_x) < 95.0:
				spawn_x = randf_range(min_x, max_x)
			else:
				break
		_last_rock_x = spawn_x

	spawn(kind, Vector2(spawn_x, -60.0))

	var eff_level := story_stage if game_mode == Mode.STORY else level
	var interval := maxf(START_INTERVAL - float(score) * 0.005 - float(eff_level - 1) * 0.028, MIN_INTERVAL)
	if game_mode == Mode.STORY:
		if story_mechanic == "bonus_stars":
			interval *= 0.68
		elif story_mechanic == "meteor_rain":
			interval *= 0.78
		elif story_mechanic == "hyper_speed":
			interval *= 0.80
	if slow_time > 0.0:
		interval *= 1.45
	spawn_timer.wait_time = interval


func _pick_next_kind() -> StarCatcherObject.Kind:
	if game_mode == Mode.STORY and story_mechanic == "bonus_stars":
		var b_roll := randf()
		if b_roll < 0.08:
			return StarCatcherObject.Kind.SPACE_COIN
		elif b_roll < 0.32:
			return StarCatcherObject.Kind.GOLD_STAR
		return StarCatcherObject.Kind.STAR

	var roll := randf()
	var eff_level := story_stage if game_mode == Mode.STORY else level
	var rock_chance := minf(0.32 + float(eff_level - 1) * 0.026, 0.50)
	if game_mode == Mode.STORY and story_mechanic == "meteor_rain":
		rock_chance = 0.58

	if roll < rock_chance:
		return StarCatcherObject.Kind.ROCK

	var pickup_roll := randf()
	if pickup_roll < 0.04:
		return StarCatcherObject.Kind.SPACE_COIN
	elif pickup_roll < 0.105 and not player.has_shield and not (game_mode == Mode.STORY and story_mechanic == "no_shield"):
		return StarCatcherObject.Kind.SHIELD
	elif pickup_roll < 0.165 and magnet_time <= 0.5:
		return StarCatcherObject.Kind.MAGNET
	elif pickup_roll < 0.22 and slow_time <= 0.5:
		return StarCatcherObject.Kind.SLOW_MO
	elif pickup_roll < (0.52 if (game_mode == Mode.STORY and story_mechanic == "gold_rush") else 0.34):
		return StarCatcherObject.Kind.GOLD_STAR

	return StarCatcherObject.Kind.STAR


func _on_object_missed(object: StarCatcherObject) -> void:
	if state != State.PLAYING:
		return
	if object.kind == StarCatcherObject.Kind.STAR or object.kind == StarCatcherObject.Kind.GOLD_STAR:
		if combo_count > 0:
			combo_count = 0
			combo_multiplier = 1
			_update_hud()


func _on_player_hit(area: Area2D) -> void:
	var object := area as StarCatcherObject
	if not playing or object == null or object.is_queued_for_deletion():
		return
	var hit_pos := object.position
	var kind := object.kind
	object.queue_free()

	match kind:
		StarCatcherObject.Kind.STAR:
			_collect_star(hit_pos, 1, false)
		StarCatcherObject.Kind.GOLD_STAR:
			_collect_star(hit_pos, 5, true)
		StarCatcherObject.Kind.SPACE_COIN:
			space_coins += 1
			run_coins += 1
			_save_data()
			_update_coins_ui()
			audio.play_sfx("coin")
			effects.spawn_burst(hit_pos, Color("c084fc"), 20, 100.0, 320.0)
			effects.spawn_ring(hit_pos, Color("f0abfc"), 92.0)
			effects.spawn_text(hit_pos - Vector2(0, 26), "+1 MONEDA", Color("f0abfc"), 28)
		StarCatcherObject.Kind.SHIELD:
			if not player.has_shield:
				player.has_shield = true
				shield_badge.visible = true
				audio.play_sfx("powerup")
				effects.spawn_burst(hit_pos, Color("38bdf8"), 16)
				effects.spawn_ring(player.position, Color("38bdf8"), 96.0)
				effects.spawn_text(hit_pos - Vector2(0, 24), "¡ESCUDO!", Color("7dd3fc"), 30)
			else:
				# Non-stackable: keep single shield intact without adding extra charges
				audio.play_sfx("click")
				effects.spawn_text(hit_pos - Vector2(0, 24), "ESCUDO ACTIVO", Color("7dd3fc"), 24)
		StarCatcherObject.Kind.MAGNET:
			magnet_time = MAGNET_DURATION
			player.magnet_active = true
			audio.play_sfx("powerup", 1.1)
			effects.spawn_burst(hit_pos, Color("c084fc"), 16)
			effects.spawn_ring(player.position, Color("c084fc"), 110.0)
			effects.spawn_text(hit_pos - Vector2(0, 24), "¡IMÁN!", Color("e9d5ff"), 30)
		StarCatcherObject.Kind.SLOW_MO:
			slow_time = SLOW_MO_DURATION
			audio.play_sfx("powerup", 0.85)
			effects.spawn_burst(hit_pos, Color("34d399"), 16)
			effects.spawn_ring(player.position, Color("34d399"), 100.0)
			effects.spawn_text(hit_pos - Vector2(0, 24), "¡LENTO!", Color("6ee7b7"), 30)
		StarCatcherObject.Kind.ROCK:
			_handle_rock_hit(hit_pos)


func _collect_star(hit_pos: Vector2, base_points: int, is_gold: bool) -> void:
	stars_caught += 1
	combo_count += 1
	var new_mult := mini(1 + int(combo_count / 3), 5)
	if new_mult > combo_multiplier:
		combo_multiplier = new_mult
		_combo_pop = 1.0
		effects.spawn_text(player.position + Vector2(0, -82), "¡COMBO x%d!" % combo_multiplier, Color("ffd54a"), 30)
	max_run_combo = maxi(max_run_combo, combo_multiplier)

	var gained := base_points * combo_multiplier
	var col := Color("ffab00") if is_gold else Color("ffd54a")
	audio.play_sfx("gold_star" if is_gold else "star", 1.0 + float(combo_multiplier - 1) * 0.08)
	effects.spawn_burst(hit_pos, col, 18 if is_gold else 10, 90.0, 320.0 if is_gold else 220.0)
	if is_gold:
		effects.spawn_ring(hit_pos, col, 86.0)
		if boss_active and active_boss != null and active_boss.active:
			_fire_player_laser(true)
			effects.spawn_text(player.position + Vector2(0, -108), "¡SÚPER LÁSER!", Color("ffe81f"), 24)
	if game_mode == Mode.STORY and not boss_active:
		story_progress = mini(story_progress + base_points, story_goal)
	_add_points(gained, hit_pos, col)
	if game_mode == Mode.STORY and not boss_active and story_progress >= story_goal:
		var total_lvls := StarCatcherStory.get_level_count(selected_galaxy)
		if story_stage < total_lvls:
			_complete_story_stage()
		else:
			_start_boss_fight()


func _complete_story_stage() -> void:
	playing = false
	player.active = false
	spawn_timer.stop()
	_clear_objects()
	_clear_lasers()
	_hazard_layer.reset_hazards()
	_stage_banner.hide()
	_stage_banner_timer = 0.0

	var first_stage_clear := story_stage >= galaxy_stages_unlocked[selected_galaxy] and selected_galaxy >= story_cleared
	var reward := 3 if first_stage_clear else 1
	space_coins += reward
	run_coins += reward
	if story_stage >= galaxy_stages_unlocked[selected_galaxy] and story_stage < 10:
		galaxy_stages_unlocked[selected_galaxy] = story_stage + 1
	selected_stage = mini(story_stage + 1, 10)
	_save_data()
	_update_coins_ui()

	var cur_lvl := StarCatcherStory.get_level(selected_galaxy, story_stage - 1)
	var next_lvl := StarCatcherStory.get_level(selected_galaxy, story_stage)
	_victory_is_stage = true
	state = State.VICTORY
	victory_title.text = "¡NIVEL %d COMPLETADO!" % story_stage
	victory_message.text = "%s superado.\nSiguiente: Nivel %d — %s" % [str(cur_lvl["name"]), story_stage + 1, str(next_lvl["name"])]
	victory_stats.text = "+%d monedas (%d total)  •  Puntos: %d" % [reward, space_coins, score]
	next_galaxy_button.text = "SIGUIENTE NIVEL (%d)" % (story_stage + 1)
	victory_menu_button.text = "MAPA DE GALAXIA"
	_victory_portrait.set_mood(StarCatcherPilotPortrait.Mood.VICTORY)
	audio.play_sfx("victory")
	effects.spawn_confetti(Vector2(_viewport_size.x * 0.5, 420.0), 36)
	game_hud.hide()
	victory_overlay.show()


func _start_boss_fight() -> void:
	if boss_active:
		return
	boss_active = true
	_pending_arc_positions.clear()
	_clear_objects()
	_hazard_layer.reset_hazards()
	player.play_min_x = StarCatcherPlayer.MARGIN
	player.play_max_x = get_viewport_rect().size.x - StarCatcherPlayer.MARGIN
	_stage_banner.hide()
	_stage_banner_timer = 0.0

	_laser_cooldown = 0.25
	var g := StarCatcherStory.get_galaxy(selected_galaxy)
	active_boss = BOSS_SCENE.instantiate() as StarCatcherBoss
	active_boss.setup(g, get_viewport_rect().size.x)
	active_boss.hp_changed.connect(_on_boss_hp_changed)
	active_boss.defeated.connect(_on_boss_defeated)
	active_boss.fire_requested.connect(_on_boss_fire)
	add_child(active_boss)

	boss_name_label.text = str(g["boss_name"])
	boss_hp_bar.max_value = float(active_boss.max_hp)
	boss_hp_bar.value = float(active_boss.hp)
	boss_hp_label.text = "%d / %d" % [active_boss.hp, active_boss.max_hp]
	boss_panel.show()

	# Dramatic boss presentation card
	_boss_intro_title.text = str(g["boss_name"])
	_boss_intro_sub.text = str(g.get("boss_subtitle", "JEFE GALÁCTICO"))
	_boss_intro_banner.show()
	_boss_intro_timer = 3.2

	audio.play_sfx("boss_warning")
	effects.flash_screen(Color("ff5252"), 0.34)
	_shake_strength = 10.0
	spawn_timer.wait_time = 2.6


func _on_boss_hp_changed(current: int, maximum: int) -> void:
	boss_hp_bar.max_value = float(maximum)
	boss_hp_bar.value = float(current)
	boss_hp_label.text = "%d / %d" % [current, maximum]


func _on_boss_fire(kind: StarCatcherObject.Kind, origin: Vector2, vx: float, vy: float) -> void:
	if state != State.PLAYING or not boss_active:
		return
	var obj := spawn(kind, origin)
	obj.speed = vy
	obj.horizontal_speed = vx


func _fire_player_laser(is_super: bool) -> void:
	var laser := StarCatcherLaser.new()
	laser.is_super = is_super
	laser.damage = 3 if is_super else 1
	laser.color = Color("ffe81f") if is_super else Color("38bdf8")
	laser.position = player.position + Vector2(0, -56.0)
	laser.area_entered.connect(func(area: Area2D) -> void:
		if area == active_boss and active_boss != null and active_boss.active:
			var hit_p := laser.position
			var dmg := laser.damage
			laser.queue_free()
			effects.spawn_burst(hit_p, laser.color, 10 if is_super else 5, 60.0, 220.0, 6.0)
			active_boss.take_damage(dmg)
	)
	lasers.add_child(laser)
	audio.play_sfx("super_laser" if is_super else "laser")


func _on_boss_defeated(boss: StarCatcherBoss) -> void:
	boss_active = false
	playing = false
	player.active = false
	spawn_timer.stop()
	_clear_objects()
	_clear_lasers()
	boss_panel.hide()

	var pos := boss.position
	boss.queue_free()
	active_boss = null

	_shake_strength = 26.0
	audio.play_sfx("explosion_8bit", 0.85)
	effects.flash_screen(Color("ffe81f"), 0.55)
	effects.spawn_ship_explosion(pos, Color("fb7185"))
	effects.spawn_ship_explosion(pos + Vector2(-65, -20), Color("ffe81f"))
	effects.spawn_ship_explosion(pos + Vector2(65, 20), Color("38bdf8"))
	effects.spawn_confetti(pos, 48)

	var g := StarCatcherStory.get_galaxy(selected_galaxy)
	var first_clear := selected_galaxy >= story_cleared
	_boss_reward_coins = int(g["reward_first"]) if first_clear else int(g["reward_repeat"])
	space_coins += _boss_reward_coins
	run_coins += _boss_reward_coins
	_victory_unlocked_next = false
	if first_clear:
		story_cleared = selected_galaxy + 1
		if story_unlocked < StarCatcherStory.count() and story_unlocked <= story_cleared:
			story_unlocked = story_cleared + 1
			_victory_unlocked_next = true
	if score > best and game_mode == Mode.INFINITE:
		best = score
	_save_data()
	_update_coins_ui()

	_boss_dying = true
	_boss_death_timer = BOSS_DEATH_DELAY


func _show_story_victory() -> void:
	_victory_is_stage = false
	state = State.VICTORY
	var g := StarCatcherStory.get_galaxy(selected_galaxy)
	var is_final := (selected_galaxy == StarCatcherStory.count() - 1)
	victory_title.text = "¡CAMPAÑA COMPLETA!" if is_final else "¡GALAXIA LIBERADA!"
	victory_message.text = str(g["victory"])
	victory_stats.text = "%s derrotado  •  +%d monedas (%d total)" % [str(g["boss_name"]), _boss_reward_coins, space_coins]
	next_galaxy_button.text = "MENÚ PRINCIPAL" if is_final else "SIGUIENTE GALAXIA"
	victory_menu_button.text = "MENÚ PRINCIPAL"
	_victory_portrait.set_mood(StarCatcherPilotPortrait.Mood.VICTORY)
	audio.play_sfx("victory")
	game_hud.hide()
	victory_overlay.show()


func _add_points(amount: int, pos: Vector2, col: Color) -> void:
	score += amount
	var label_text := "+%d" % amount
	if combo_multiplier > 1 and amount >= combo_multiplier:
		label_text = "+%d (x%d)" % [amount, combo_multiplier]
	effects.spawn_text(pos - Vector2(0, 18), label_text, col, 28)

	if game_mode == Mode.INFINITE:
		if not new_record_broken and previous_best > 0 and score > previous_best:
			new_record_broken = true
			audio.play_sfx("new_record")
			effects.spawn_text(Vector2(_viewport_size.x * 0.5, 250.0), "¡NUEVO RÉCORD!", Color("ffd54a"), 40)
			effects.spawn_confetti(Vector2(_viewport_size.x * 0.5, 290.0), 26)

		var new_level := 1 + int(score / POINTS_PER_LEVEL)
		if new_level > level:
			level = new_level
			audio.play_sfx("level_up")
			effects.flash_screen(Color("38bdf8"), 0.22)
			effects.spawn_text(Vector2(_viewport_size.x * 0.5, 340.0), "¡NIVEL %d!" % level, Color("7dd3fc"), 44)

	_update_hud()


func _handle_rock_hit(hit_pos: Vector2) -> void:
	if player.invulnerable_time > 0.0:
		return

	if player.has_shield:
		player.has_shield = false
		shield_badge.visible = false
		_shake_strength = 9.0
		audio.play_sfx("shield_break")
		effects.flash_screen(Color("38bdf8"), 0.30)
		effects.spawn_burst(hit_pos, Color("7dd3fc"), 22, 120.0, 340.0)
		effects.spawn_ring(player.position, Color("7dd3fc"), 115.0)
		effects.spawn_text(hit_pos - Vector2(0, 22), "¡BLOQUEADO!", Color("7dd3fc"), 30)
		player.trigger_invulnerability(0.65)
		return

	lives = 0
	playing = false
	player.active = false
	player.visible = false
	spawn_timer.stop()
	_set_objects_paused(true)
	if active_boss != null:
		active_boss.motion_paused = true
	combo_count = 0
	combo_multiplier = 1
	_shake_strength = 22.0
	audio.play_sfx("explosion_8bit")
	effects.flash_screen(Color("ff9800"), 0.52)
	var skin_data := StarCatcherSkins.get_skin(equipped_skin)
	effects.spawn_ship_explosion(player.position, skin_data["body"])
	_dying = true
	_death_timer = DEATH_DELAY


func _end_game() -> void:
	state = State.GAME_OVER
	playing = false
	player.active = false
	spawn_timer.stop()
	spawn_timer.paused = false
	boss_panel.hide()
	_clear_lasers()
	_clear_boss()

	games_played += 1
	total_stars += stars_caught

	var beat_record := (game_mode == Mode.INFINITE and score > best)
	if beat_record:
		best = score
		new_record_broken = true
	if max_run_combo > best_combo:
		best_combo = max_run_combo
	if level > best_level:
		best_level = level
	_save_data()

	if new_record_broken and score > 0:
		audio.play_sfx("new_record")
		effects.spawn_confetti(Vector2(_viewport_size.x * 0.5, 480.0), 42)
		new_record_banner.show()
	else:
		new_record_banner.hide()

	go_score_value.text = "%d" % score
	go_best_value.text = "%d" % best
	go_coins_value.text = "+%d (%d)" % [run_coins, space_coins]
	go_level_value.text = "%d" % level
	go_stars_value.text = "%d" % stars_caught
	go_combo_value.text = "x%d" % max_run_combo

	game_hud.hide()
	pause_overlay.hide()
	game_over_overlay.show()


func _update_hud() -> void:
	score_label.text = "PUNTOS: %d" % score
	if game_mode == Mode.STORY:
		var g := StarCatcherStory.get_galaxy(selected_galaxy)
		var total_lvls := StarCatcherStory.get_level_count(selected_galaxy)
		level_label.text = "GALAXIA %s  •  NV %d/%d" % [str(g["roman"]), story_stage, total_lvls]
		best_label.text = "JEFE" if boss_active else "%d / %d" % [story_progress, story_goal]
		best_label.add_theme_color_override("font_color", Color("fca5a5") if boss_active else Color("7dd3fc"))
		level_progress.max_value = story_goal
		level_progress.value = story_goal if boss_active else story_progress
	else:
		var live_best := maxi(best, score)
		best_label.text = "¡RÉCORD!: %d" % live_best if new_record_broken else "RÉCORD: %d" % live_best
		best_label.add_theme_color_override("font_color", Color("fde047") if new_record_broken else StarCatcherUIStyle.STAR_WARS_YELLOW)
		level_label.text = "NIVEL %d" % level
		level_progress.max_value = POINTS_PER_LEVEL
		level_progress.value = score % POINTS_PER_LEVEL

	if combo_multiplier > 1:
		combo_label.visible = true
		combo_label.text = "COMBO x%d" % combo_multiplier
	else:
		combo_label.visible = false


func _update_coins_ui() -> void:
	menu_coins_label.text = "%d" % space_coins
	hud_coins_label.text = "%d" % space_coins
	shop_coins_label.text = "%d" % space_coins


func _update_menu_record() -> void:
	menu_best_value.text = "%d" % best
	if games_played > 0:
		menu_stats_label.text = "Mejor combo: x%d  •  Nivel máx: %d  •  Partidas: %d" % [best_combo, best_level, games_played]
	else:
		menu_stats_label.text = "¡Consigue tu primer récord!"


func _update_sound_buttons() -> void:
	menu_sound_button.text = "SONIDO: NO" if muted else "SONIDO: SÍ"
	sound_button.text = "OFF" if muted else "SFX"


func _clear_objects() -> void:
	for obj in objects.get_children():
		obj.queue_free()


func _clear_lasers() -> void:
	for laser in lasers.get_children():
		laser.queue_free()


func _clear_boss() -> void:
	boss_active = false
	if active_boss != null and is_instance_valid(active_boss):
		active_boss.queue_free()
	active_boss = null
	boss_panel.hide()


func _set_objects_paused(value: bool) -> void:
	for child in objects.get_children():
		var obj := child as StarCatcherObject
		if obj != null:
			obj.motion_paused = value


func _load_data() -> void:
	var config := ConfigFile.new()
	if config.load(save_path) == OK:
		best = int(config.get_value("game", "best", 0))
		best_combo = int(config.get_value("stats", "best_combo", 1))
		best_level = int(config.get_value("stats", "best_level", 1))
		games_played = int(config.get_value("stats", "games_played", 0))
		total_stars = int(config.get_value("stats", "total_stars", 0))
		space_coins = int(config.get_value("economy", "space_coins", 0))
		var saved_skins = config.get_value("economy", "owned_skins", ["classic"])
		owned_skins.clear()
		if saved_skins is Array:
			for s in saved_skins:
				var sid := str(s)
				if not owned_skins.has(sid):
					owned_skins.append(sid)
		if not owned_skins.has("classic"):
			owned_skins.insert(0, "classic")
		var saved_eq := str(config.get_value("economy", "equipped_skin", "classic"))
		equipped_skin = saved_eq if owned_skins.has(saved_eq) else "classic"
		story_unlocked = clampi(int(config.get_value("story", "unlocked", 1)), 1, StarCatcherStory.count())
		story_cleared = clampi(int(config.get_value("story", "cleared", 0)), 0, StarCatcherStory.count())
		var saved_stages = config.get_value("story", "galaxy_stages", [1, 1, 1, 1])
		galaxy_stages_unlocked = [1, 1, 1, 1]
		if saved_stages is Array:
			for i in mini(saved_stages.size(), 4):
				galaxy_stages_unlocked[i] = clampi(int(saved_stages[i]), 1, 10)
		for i in story_cleared:
			galaxy_stages_unlocked[i] = 10
		muted = bool(config.get_value("settings", "muted", false))
	audio.set_muted(muted)


func _save_data() -> void:
	var config := ConfigFile.new()
	config.set_value("game", "best", best)
	config.set_value("stats", "best_combo", best_combo)
	config.set_value("stats", "best_level", best_level)
	config.set_value("stats", "games_played", games_played)
	config.set_value("stats", "total_stars", total_stars)
	config.set_value("economy", "space_coins", space_coins)
	config.set_value("economy", "owned_skins", owned_skins)
	config.set_value("economy", "equipped_skin", equipped_skin)
	config.set_value("story", "unlocked", story_unlocked)
	config.set_value("story", "cleared", story_cleared)
	config.set_value("story", "galaxy_stages", galaxy_stages_unlocked)
	config.set_value("settings", "muted", muted)
	config.save(save_path)
