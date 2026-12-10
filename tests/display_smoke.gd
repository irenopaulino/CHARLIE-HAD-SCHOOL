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
	for k in range(3):
		var pick: Rect2 = game.presentation_choice_rect(0, k)
		touch(game, 7, pick.get_center(), true)
		touch(game, 7, pick.get_center(), false)
		check(game.presentation_camera == k and is_equal_approx(game.presentation_zoom, game.PRESENTATION_ZOOMS[k]), "camera preset %d" % k)
		check(game.pos == start_pos and game.health == start_health, "camera preserves state")
		var wp := Vector2(300, 480)
		check(game.sd_screen_to_world(game.sd_world_to_screen(wp)).distance_to(wp) < 0.01, "preset transforms round trip")
	for k in range(3):
		var pick: Rect2 = game.presentation_choice_rect(1, k)
		touch(game, 8, pick.get_center(), true)
		touch(game, 8, pick.get_center(), false)
		check(game.presentation_layout == k, "button layout preset %d" % k)
		for size in [Vector2(1152, 648), Vector2(1440, 648), Vector2(1152, 864)]:
			var points: Array[Vector2] = [game.presentation_button_center(k, 0, size), game.presentation_button_center(k, 1, size), game.presentation_button_center(k, 2, size)]
			for i in range(3):
				check(Rect2(Vector2.ZERO, size).encloses(Rect2(points[i] - Vector2.ONE * 45, Vector2.ONE * 90)), "preset power inside viewport")
				for j in range(i + 1, 3):
					check(points[i].distance_to(points[j]) > 90.0, "power buttons do not overlap")
				check(points[i].distance_to(Vector2(112, size.y - 112)) > 115.0 and points[i].distance_to(size - Vector2(112, 112)) > 115.0, "power separate from joysticks")
				check(points[i].distance_to(Vector2(112, size.y - 280)) > 93.0, "power separate from super dash")
				check(not Rect2(size - Vector2(252, size.y - 138), Vector2(240, 142)).intersects(Rect2(points[i] - Vector2.ONE * 45, Vector2.ONE * 90)), "power separate from dash settings")
	# Four independent axes, four bounded levels, and actual touch hit centers.
	for axis in range(4):
		for level in range(4):
			var pick: Rect2 = game.presentation_shift_rect(axis, level)
			touch(game, 9, pick.get_center(), true)
			touch(game, 9, pick.get_center(), false)
			check(game.presentation_shifts[axis] == level, "hand axis %d level %d" % [axis, level])
	var s: Vector2 = game.screen_size()
	check(game.left_center().is_equal_approx(Vector2(208, s.y - 208)), "left stick shifts inward and up")
	check(game.right_center().is_equal_approx(s - Vector2(208, 208)), "right stick shifts inward and up")
	check(game.sd_button().is_equal_approx(game.left_center() + Vector2(0, -168)), "super dash follows left hand")
	for layout in range(3):
		for power in range(3):
			var base: Vector2 = game.presentation_button_center(layout, power, s)
			var moved: Vector2 = game.presentation_adjusted_power(layout, power, s)
			check(moved.is_equal_approx(base + Vector2(96 if power == 2 else -96, -96)), "power follows its own hand")
	var done: Rect2 = game.presentation_done_rect()
	touch(game, 8, done.get_center(), true)
	touch(game, 8, done.get_center(), false)
	check(not game.presentation_open and game.stage == 0, "close calibrator without resetting campaign")
	var preset := ConfigFile.new()
	check(preset.load("res://export_presets.cfg") == OK and preset.get_value("preset.0.options", "html/canvas_resize_policy", -1) == 2, "web adaptive canvas preset")
	game.queue_free()
	await process_frame
	scene = null
	call_deferred("finish")

func finish() -> void:
	quit(failures)
