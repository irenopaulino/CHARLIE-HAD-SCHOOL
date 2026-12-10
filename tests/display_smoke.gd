extends SceneTree

var failures: int = 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	if ok: print("OK: ", label)
	else:
		failures += 1
		printerr("FAIL: ", label)

func touch(game, id: int, at: Vector2, down: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = id
	e.position = at
	e.pressed = down
	game._input(e)

func run() -> void:
	var scene: PackedScene = load("res://scenes/fase_01.tscn")
	var game = scene.instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	check(ProjectSettings.get_setting("display/window/stretch/aspect") == "expand", "responsive viewport without fixed aspect bars")
	var area: Rect2 = game.fullscreen_rect()
	check(Rect2(Vector2.ZERO, game.screen_size()).encloses(area), "fullscreen button is on screen")
	check(not area.intersects(Rect2(game.screen_size().x - 122, 12, 110, 44)), "fullscreen does not overlap restart")
	check(not area.intersects(Rect2(game.screen_size().x - 232, 12, 100, 44)), "fullscreen does not overlap spawn button")
	var special: Vector2 = game.sd_button()
	check(special.x < game.screen_size().x * 0.25 and special.distance_to(game.left_center()) > 118.0, "super dash lives above left stick without hitbox overlap")
	check(special.distance_to(game.right_center()) > 153.0, "super dash leaves right-stick route input clear")
	check(Rect2(Vector2.ZERO, game.screen_size()).encloses(Rect2(special - Vector2(48, 48), Vector2(96, 96))), "super dash button is on screen")
	var grip: Vector2 = game.button_center(2)
	check(grip.x < game.screen_size().x * 0.48 and grip.distance_to(special) > 93.0 and grip.distance_to(game.left_center()) > 115.0, "left grab button is separate from super dash and levitation")
	check(Rect2(Vector2.ZERO, game.screen_size()).encloses(Rect2(grip - Vector2(45, 45), Vector2(90, 90))), "grab button is on screen")
	var instant: Rect2 = game.instant_option_rect()
	check(Rect2(Vector2.ZERO, game.screen_size()).encloses(instant) and not instant.intersects(game.dash_option_rect()) and not instant.intersects(game.sd_option_rect()), "instant mode control has isolated hitbox")
	var start_pos: Vector2 = game.pos
	var start_health: float = game.health
	touch(game, 5, area.get_center(), true)
	check(game.fullscreen_touch_id == 5 and not game.touch_positions.has(5) and game.left_id == -1 and game.right_id == -1 and game.laser_id == -1 and game.lightning_id == -1, "fullscreen touch never activates gameplay")
	var drag_event := InputEventScreenDrag.new()
	drag_event.index = 5
	drag_event.position = game.right_center()
	game._input(drag_event)
	check(not game.touch_positions.has(5), "fullscreen drag remains isolated")
	touch(game, 5, area.get_center(), false)
	check(game.fullscreen_touch_id == -1 and not game.touch_positions.has(5), "fullscreen touch release cleans state")
	check(game.pos == start_pos and game.health == start_health and game.stage == 0, "display toggle does not reset gameplay")
	var cal: Rect2 = game.presentation_button()
	check(not cal.intersects(area), "calibrator is separate from fullscreen")
	touch(game, 6, cal.get_center(), true)
	touch(game, 6, cal.get_center(), false)
	check(game.presentation_open and game.left_id == -1 and game.right_id == -1, "calibrator consumes touch and opens")
	var old_zoom: float = game.presentation_zoom
	var slider: Rect2 = game.presentation_slider(1)
	touch(game, 7, slider.position + Vector2(slider.size.x - 1, 20), true)
	touch(game, 7, slider.position + Vector2(slider.size.x - 1, 20), false)
	check(game.presentation_zoom > old_zoom and game.pos == start_pos and game.health == start_health, "zoom does not modify world state")
	var wp := Vector2(300, 480)
	check(game.sd_screen_to_world(game.sd_world_to_screen(wp)).distance_to(wp) < 0.01, "calibrated transforms round trip")
	touch(game, 8, game.presentation_row(0).get_center(), true)
	touch(game, 8, game.presentation_row(0).get_center(), false)
	check(game.presentation_mode == 1 and game.touch_mode, "manual mobile profile")
	touch(game, 8, game.presentation_row(0).get_center(), true)
	touch(game, 8, game.presentation_row(0).get_center(), false)
	check(game.presentation_mode == 2 and not game.touch_mode, "manual desktop profile")
	touch(game, 8, game.presentation_footer(0).get_center(), true)
	touch(game, 8, game.presentation_footer(0).get_center(), false)
	check(game.presentation_mode == 0 and is_equal_approx(game.presentation_zoom, 1.0), "restore presentation defaults")
	touch(game, 8, game.presentation_footer(1).get_center(), true)
	touch(game, 8, game.presentation_footer(1).get_center(), false)
	check(not game.presentation_open and game.stage == 0, "close calibrator without resetting campaign")
	var preset := ConfigFile.new()
	check(preset.load("res://export_presets.cfg") == OK and preset.get_value("preset.0.options", "html/canvas_resize_policy", -1) == 2, "web adaptive canvas preset")
	game.queue_free()
	await process_frame
	scene = null
	call_deferred("finish")

func finish() -> void:
	quit(failures)
