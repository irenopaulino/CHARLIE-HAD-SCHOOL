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
	for hand in range(2):
		for k in range(3):
			var pick: Rect2 = game.presentation_choice_rect(hand + 1, k)
			touch(game, 8, pick.get_center(), true)
			touch(game, 8, pick.get_center(), false)
			check(game.presentation_hands[hand] == k, "fixed hand preset")
			for size in [Vector2(1152, 648), Vector2(1440, 648), Vector2(1152, 864)]:
				var left: Vector2 = game.presentation_stick_center(true, size)
				var right: Vector2 = game.presentation_stick_center(false, size)
				for power in range(3):
					var at: Vector2 = game.presentation_adjusted_power(power, size)
					check(Rect2(Vector2.ZERO, size).encloses(Rect2(at - Vector2.ONE * 45, Vector2.ONE * 90)), "preset power inside viewport")
					check(at.distance_to(left) > 115.0 and at.distance_to(right) > 115.0, "power separate from sticks")
					check(at.distance_to(left + Vector2(0, -168)) > 93.0, "power separate from super dash")
	var done: Rect2 = game.presentation_done_rect()
	touch(game, 8, done.get_center(), true)
	touch(game, 8, done.get_center(), false)
	check(not game.presentation_open and game.stage == 0, "save without resetting campaign")
	touch(game, 6, cal.get_center(), true)
	touch(game, 6, cal.get_center(), false)
	var changed: Rect2 = game.presentation_choice_rect(2, 0)
	touch(game, 8, changed.get_center(), true)
	touch(game, 8, changed.get_center(), false)
	check(game.presentation_hands[1] == 0, "preview alternate hand preset")
	var cancel: Rect2 = game.presentation_cancel_rect()
	touch(game, 8, cancel.get_center(), true)
	touch(game, 8, cancel.get_center(), false)
	check(not game.presentation_open and game.presentation_hands[1] == 2, "cancel restores saved hand preset")
	# Calibrator has a separate laser page; changes use the same save/cancel transaction.
	touch(game,6,cal.get_center(),true)
	touch(game,6,cal.get_center(),false)
	var tab: Vector2 = game.laser_cal_tab_rect().get_center()
	touch(game,7,tab,true)
	touch(game,7,tab,false)
	check(game.presentation_laser_tab,"laser calibration tab opens")
	var old_values: Array = game.laser_cal_values()
	var slider: Rect2 = game.laser_cal_slider(0)
	touch(game,8,slider.get_center(),true)
	touch(game,8,slider.end-Vector2(1,10),false)
	check(game.laser_deadzone>=19.0,"laser slider previews setting")
	var assist: Vector2 = game.laser_cal_assist_rect().get_center()
	touch(game,8,assist,true)
	touch(game,8,assist,false)
	check(not game.laser_assist,"laser assist can be disabled")
	touch(game,8,cancel.get_center(),true)
	touch(game,8,cancel.get_center(),false)
	check(game.laser_cal_values()==old_values and not game.presentation_open,"cancel restores laser calibration")
	touch(game,6,cal.get_center(),true)
	touch(game,6,cal.get_center(),false)
	touch(game,7,tab,true)
	touch(game,7,tab,false)
	var restore: Vector2 = game.laser_cal_reset_rect().get_center()
	touch(game,8,restore,true)
	touch(game,8,restore,false)
	check(game.laser_deadzone==6.0 and game.laser_sweep_distance==14.0 and game.laser_sweep_ms==350.0 and game.laser_assist,"laser defaults restore")
	touch(game,8,done.get_center(),true)
	touch(game,8,done.get_center(),false)
	check(not game.presentation_open and game.pos==start_pos and game.health==start_health,"save laser settings without changing gameplay state")
	var preset := ConfigFile.new()
	check(preset.load("res://export_presets.cfg") == OK and preset.get_value("preset.0.options", "html/canvas_resize_policy", -1) == 2, "web adaptive canvas preset")
	game.queue_free()
	await process_frame
	scene = null
	call_deferred("finish")

func finish() -> void:
	quit(failures)
