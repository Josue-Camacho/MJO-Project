extends Node2D
## Runs Star Catcher: menu, guide & skins shop modals, single-life gameplay, rare space coins, combos, power-ups, pause, and records.

enum State { MENU, PLAYING, PAUSED, GAME_OVER }

const FALLING_OBJECT := preload("res://examples/star_catcher/falling_object.tscn")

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

var save_path := "user://record.cfg"
var state := State.MENU
var playing := false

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
	_populate_guide()
	_rebuild_shop()
	player.set_skin(equipped_skin)

	player.area_entered.connect(_on_player_hit)
	spawn_timer.timeout.connect(_on_spawn_timer_timeout)

	start_button.pressed.connect(func() -> void:
		audio.play_sfx("click")
		start_game()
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
	# Panels
	top_bar.add_theme_stylebox_override("panel", StarCatcherUIStyle.make_panel(Color(0.05, 0.08, 0.20, 0.80), Color(0.31, 0.76, 0.97, 0.42), 20, 2, 14))
	record_card.add_theme_stylebox_override("panel", StarCatcherUIStyle.make_panel(Color(0.07, 0.11, 0.26, 0.86), Color(1.0, 0.84, 0.29, 0.55), 24, 2, 22))
	menu_coins_pill.add_theme_stylebox_override("panel", StarCatcherUIStyle.make_panel(Color(0.18, 0.08, 0.30, 0.88), Color("c084fc"), 18, 2, 10))
	shop_coins_pill.add_theme_stylebox_override("panel", StarCatcherUIStyle.make_panel(Color(0.18, 0.08, 0.30, 0.92), Color("c084fc"), 16, 2, 8))
	guide_card.add_theme_stylebox_override("panel", StarCatcherUIStyle.make_panel(Color(0.06, 0.09, 0.23, 0.96), Color(0.31, 0.76, 0.97, 0.65), 26, 2, 24))
	shop_card.add_theme_stylebox_override("panel", StarCatcherUIStyle.make_panel(Color(0.06, 0.09, 0.23, 0.96), Color(0.75, 0.52, 0.99, 0.65), 26, 2, 24))
	pause_card.add_theme_stylebox_override("panel", StarCatcherUIStyle.make_panel(Color(0.06, 0.09, 0.23, 0.95), Color(0.31, 0.76, 0.97, 0.65), 26, 2, 28))
	game_over_card.add_theme_stylebox_override("panel", StarCatcherUIStyle.make_panel(Color(0.06, 0.09, 0.23, 0.95), Color(1.0, 0.84, 0.29, 0.52), 26, 2, 28))
	new_record_banner.add_theme_stylebox_override("panel", StarCatcherUIStyle.make_panel(Color(0.95, 0.65, 0.08, 0.28), Color("ffd54a"), 14, 2, 8))

	# Power-up badges
	shield_badge.add_theme_stylebox_override("panel", StarCatcherUIStyle.make_panel(Color(0.05, 0.25, 0.38, 0.88), Color("38bdf8"), 12, 2, 8))
	magnet_badge.add_theme_stylebox_override("panel", StarCatcherUIStyle.make_panel(Color(0.22, 0.11, 0.38, 0.88), Color("c084fc"), 12, 2, 8))
	slow_badge.add_theme_stylebox_override("panel", StarCatcherUIStyle.make_panel(Color(0.05, 0.28, 0.20, 0.88), Color("34d399"), 12, 2, 8))

	# Progress bars
	StarCatcherUIStyle.style_progress_bar(level_progress, Color("38bdf8"))
	StarCatcherUIStyle.style_progress_bar(magnet_bar, Color("c084fc"))
	StarCatcherUIStyle.style_progress_bar(slow_bar, Color("34d399"))

	# Buttons
	StarCatcherUIStyle.make_button_styles(start_button, Color("16a34a"), Color("86efac"), 24, 3)
	StarCatcherUIStyle.make_button_styles(shop_button, Color("7e22ce"), Color("d8b4fe"), 20, 2)
	StarCatcherUIStyle.make_button_styles(guide_button, Color("0284c7"), Color("7dd3fc"), 38, 3)
	for style_name in ["normal", "hover", "pressed", "focus"]:
		var sb := guide_button.get_theme_stylebox(style_name) as StyleBoxFlat
		if sb != null:
			sb.set_content_margin_all(0)
	StarCatcherUIStyle.make_button_styles(guide_close_button, Color("0284c7"), Color("7dd3fc"), 18, 2)
	StarCatcherUIStyle.make_button_styles(shop_close_button, Color(0.22, 0.26, 0.42), Color(0.55, 0.62, 0.82), 18, 2)
	StarCatcherUIStyle.make_button_styles(restart_button, Color("16a34a"), Color("86efac"), 22, 3)
	StarCatcherUIStyle.make_button_styles(resume_button, Color("16a34a"), Color("86efac"), 20, 2)
	StarCatcherUIStyle.make_button_styles(pause_restart_button, Color("0284c7"), Color("7dd3fc"), 18, 2)
	StarCatcherUIStyle.make_button_styles(pause_menu_button, Color(0.20, 0.26, 0.42), Color(0.46, 0.56, 0.78), 18, 2)
	StarCatcherUIStyle.make_button_styles(go_menu_button, Color(0.20, 0.26, 0.42), Color(0.46, 0.56, 0.78), 18, 2)
	StarCatcherUIStyle.make_button_styles(pause_button, Color(0.14, 0.20, 0.36, 0.9), Color(0.45, 0.74, 0.98, 0.65), 12, 2)
	StarCatcherUIStyle.make_button_styles(sound_button, Color(0.14, 0.20, 0.36, 0.9), Color(0.45, 0.74, 0.98, 0.65), 12, 2)
	StarCatcherUIStyle.make_button_styles(menu_sound_button, Color(0.11, 0.16, 0.32, 0.88), Color(0.45, 0.74, 0.98, 0.55), 16, 2)

	# Colors
	menu_title.add_theme_color_override("font_color", Color("ffd54a"))
	menu_title.add_theme_color_override("font_shadow_color", Color(0.95, 0.55, 0.05, 0.55))
	menu_title.add_theme_constant_override("shadow_offset_y", 5)
	menu_subtitle.add_theme_color_override("font_color", Color("bae6fd"))
	menu_best_value.add_theme_color_override("font_color", Color("ffd54a"))
	menu_stats_label.add_theme_color_override("font_color", Color("cbd5e1"))
	controls_hint.add_theme_color_override("font_color", Color("94a3b8"))
	menu_coins_label.add_theme_color_override("font_color", Color("f5d0fe"))
	hud_coins_label.add_theme_color_override("font_color", Color("f5d0fe"))
	shop_coins_label.add_theme_color_override("font_color", Color("f5d0fe"))

	guide_title.add_theme_color_override("font_color", Color("7dd3fc"))
	shop_title.add_theme_color_override("font_color", Color("e9d5ff"))
	shop_hint.add_theme_color_override("font_color", Color("cbd5e1"))

	score_label.add_theme_color_override("font_color", Color("ffffff"))
	level_label.add_theme_color_override("font_color", Color("7dd3fc"))
	combo_label.add_theme_color_override("font_color", Color("ffd54a"))
	best_label.add_theme_color_override("font_color", Color("ffd54a"))

	game_over_title.add_theme_color_override("font_color", Color("fca5a5"))
	go_best_value.add_theme_color_override("font_color", Color("ffd54a"))
	go_score_value.add_theme_color_override("font_color", Color("ffffff"))
	go_coins_value.add_theme_color_override("font_color", Color("e879f9"))
	go_level_value.add_theme_color_override("font_color", Color("7dd3fc"))
	go_stars_value.add_theme_color_override("font_color", Color("fde047"))
	go_combo_value.add_theme_color_override("font_color", Color("c084fc"))
	$HUD/GameOverOverlay/GameOverCard/VBox/NewRecordBanner/Label.add_theme_color_override("font_color", Color("ffd54a"))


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
		title_lbl.add_theme_font_size_override("font_size", 22)
		title_lbl.add_theme_color_override("font_color", Color("f8fafc"))
		text_box.add_child(title_lbl)

		var desc_lbl := Label.new()
		desc_lbl.text = str(entry["desc"])
		desc_lbl.add_theme_font_size_override("font_size", 17)
		desc_lbl.add_theme_color_override("font_color", Color("cbd5e1"))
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
		name_lbl.add_theme_font_size_override("font_size", 26)
		name_lbl.add_theme_color_override("font_color", Color("f8fafc"))
		info.add_child(name_lbl)

		var status_lbl := Label.new()
		if is_equipped:
			status_lbl.text = "Equipada"
			status_lbl.add_theme_color_override("font_color", Color("86efac"))
		elif is_owned:
			status_lbl.text = "Desbloqueada"
			status_lbl.add_theme_color_override("font_color", Color("7dd3fc"))
		else:
			status_lbl.text = "%d monedas" % price
			status_lbl.add_theme_color_override("font_color", Color("e879f9"))
		status_lbl.add_theme_font_size_override("font_size", 19)
		info.add_child(status_lbl)

		row.add_child(info)

		var btn := Button.new()
		btn.custom_minimum_size = Vector2(168, 60)
		btn.focus_mode = Control.FOCUS_NONE
		btn.add_theme_font_size_override("font_size", 21)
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


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			if guide_overlay.visible:
				audio.play_sfx("click")
				close_guide()
			elif shop_overlay.visible:
				audio.play_sfx("click")
				close_shop()
			elif state == State.PLAYING or state == State.PAUSED:
				audio.play_sfx("click")
				toggle_pause()
		elif event.keycode == KEY_P:
			if state == State.PLAYING or state == State.PAUSED:
				audio.play_sfx("click")
				toggle_pause()
		elif event.keycode == KEY_ENTER or event.keycode == KEY_SPACE:
			if (state == State.MENU and not guide_overlay.visible and not shop_overlay.visible) or state == State.GAME_OVER:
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

	if state == State.PLAYING:
		var base_bg_speed := 1.0 + float(level - 1) * 0.25
		background.speed_multiplier = base_bg_speed * (0.42 if slow_time > 0.0 else 1.0)
		background.paused_motion = false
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


func show_menu() -> void:
	state = State.MENU
	playing = false
	spawn_timer.stop()
	spawn_timer.paused = false
	_clear_objects()
	effects.clear_all()
	_pending_arc_positions.clear()

	magnet_time = 0.0
	slow_time = 0.0
	_dying = false
	_death_timer = 0.0
	_shake_strength = 0.0
	position = Vector2.ZERO

	_viewport_size = get_viewport_rect().size
	player.set_skin(equipped_skin)
	player.reset_state(_viewport_size.x * 0.5, 1085.0)
	player.active = false
	player.idle_mode = true

	game_hud.hide()
	pause_overlay.hide()
	game_over_overlay.hide()
	guide_overlay.hide()
	shop_overlay.hide()
	menu_overlay.show()
	_update_menu_record()
	_update_coins_ui()


func start_game() -> void:
	_clear_objects()
	effects.clear_all()
	_pending_arc_positions.clear()

	score = 0
	lives = MAX_LIVES
	level = 1
	stars_caught = 0
	run_coins = 0
	combo_count = 0
	combo_multiplier = 1
	max_run_combo = 1
	new_record_broken = false
	previous_best = best
	magnet_time = 0.0
	slow_time = 0.0
	_last_rock_x = -999.0
	_spawn_arc_cooldown = 7
	_dying = false
	_death_timer = 0.0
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
	guide_overlay.hide()
	shop_overlay.hide()
	pause_overlay.hide()
	game_over_overlay.hide()
	game_hud.show()

	shield_badge.visible = false
	magnet_badge.visible = false
	slow_badge.visible = false

	_update_hud()
	_update_coins_ui()
	spawn_timer.paused = false
	spawn_timer.start(START_INTERVAL)


func toggle_pause() -> void:
	if state == State.PLAYING:
		state = State.PAUSED
		playing = false
		player.active = false
		spawn_timer.paused = true
		_set_objects_paused(true)
		pause_stats.text = "Puntos: %d  •  Récord: %d  •  Nivel: %d" % [score, maxi(best, score), level]
		pause_overlay.show()
	elif state == State.PAUSED:
		state = State.PLAYING
		playing = true
		player.active = true
		spawn_timer.paused = false
		_set_objects_paused(false)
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
	var fall_speed := minf(BASE_FALL_SPEED + float(score) * 7.5 + float(level - 1) * 28.0, MAX_FALL_SPEED)
	if kind == StarCatcherObject.Kind.ROCK:
		object.rock_scale = randf_range(0.88, 1.18)
		object.speed = fall_speed * randf_range(0.95, 1.12)
		if level >= 3 and randf() < 0.35:
			object.horizontal_speed = randf_range(-95.0, 95.0)
	elif kind == StarCatcherObject.Kind.GOLD_STAR:
		object.speed = fall_speed * 1.12
	elif kind == StarCatcherObject.Kind.SPACE_COIN:
		object.speed = minf(fall_speed * 0.85, 560.0)
	elif object.is_powerup():
		object.speed = minf(fall_speed * 0.78, 520.0)
	else:
		object.speed = fall_speed
	object.missed.connect(_on_object_missed)
	objects.add_child(object)
	return object


func _on_spawn_timer_timeout() -> void:
	if state != State.PLAYING:
		return

	var vw := get_viewport_rect().size.x

	if not _pending_arc_positions.is_empty():
		var pos: Vector2 = _pending_arc_positions.pop_front()
		spawn(StarCatcherObject.Kind.STAR, pos)
		spawn_timer.wait_time = 0.24
		return

	_spawn_arc_cooldown -= 1
	if _spawn_arc_cooldown <= 0 and randf() < 0.48:
		_spawn_arc_cooldown = randi_range(9, 14)
		var start_x := randf_range(120.0, vw - 120.0)
		var dir := 1.0 if start_x < vw * 0.5 else -1.0
		_pending_arc_positions = [
			Vector2(clampf(start_x + dir * 78.0, 64.0, vw - 64.0), -60.0),
			Vector2(clampf(start_x + dir * 156.0, 64.0, vw - 64.0), -60.0),
		]
		spawn(StarCatcherObject.Kind.STAR, Vector2(start_x, -60.0))
		spawn_timer.wait_time = 0.24
		return

	var kind := _pick_next_kind()
	var spawn_x := randf_range(62.0, vw - 62.0)

	if kind == StarCatcherObject.Kind.ROCK and _last_rock_x > 0.0:
		for attempt in 3:
			if absf(spawn_x - _last_rock_x) < 110.0:
				spawn_x = randf_range(62.0, vw - 62.0)
			else:
				break
		_last_rock_x = spawn_x

	spawn(kind, Vector2(spawn_x, -60.0))

	var interval := maxf(START_INTERVAL - float(score) * 0.008 - float(level - 1) * 0.032, MIN_INTERVAL)
	if slow_time > 0.0:
		interval *= 1.45
	spawn_timer.wait_time = interval


func _pick_next_kind() -> StarCatcherObject.Kind:
	var roll := randf()
	var rock_chance := minf(0.32 + float(level - 1) * 0.035, 0.50)

	if roll < rock_chance:
		return StarCatcherObject.Kind.ROCK

	var pickup_roll := randf()
	# Rare purple space coin (~2.0% to ~2.7% of all spawned objects)
	if pickup_roll < 0.04:
		return StarCatcherObject.Kind.SPACE_COIN
	# Non-stackable shield: only spawns when player doesn't already have one
	elif pickup_roll < 0.105 and not player.has_shield:
		return StarCatcherObject.Kind.SHIELD
	elif pickup_roll < 0.165 and magnet_time <= 0.5:
		return StarCatcherObject.Kind.MAGNET
	elif pickup_roll < 0.22 and slow_time <= 0.5:
		return StarCatcherObject.Kind.SLOW_MO
	elif pickup_roll < 0.34:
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
	_add_points(gained, hit_pos, col)


func _add_points(amount: int, pos: Vector2, col: Color) -> void:
	score += amount
	var label_text := "+%d" % amount
	if combo_multiplier > 1 and amount >= combo_multiplier:
		label_text = "+%d (x%d)" % [amount, combo_multiplier]
	effects.spawn_text(pos - Vector2(0, 18), label_text, col, 28)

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

	games_played += 1
	total_stars += stars_caught

	var beat_record := score > best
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
	var live_best := maxi(best, score)
	best_label.text = "¡RÉCORD!: %d" % live_best if new_record_broken else "RÉCORD: %d" % live_best
	best_label.add_theme_color_override("font_color", Color("fde047") if new_record_broken else Color("ffd54a"))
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
	config.set_value("settings", "muted", muted)
	config.save(save_path)
