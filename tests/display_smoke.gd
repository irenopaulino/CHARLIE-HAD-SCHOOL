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
	var preset := ConfigFile.new()
	check(preset.load("res://export_presets.cfg") == OK and preset.get_value("preset.0.options", "html/canvas_resize_policy", -1) == 2, "web adaptive canvas preset")
	game.queue_free()
	await process_frame
	scene = null
	call_deferred("finish")

func finish() -> void:
	quit(failures)
