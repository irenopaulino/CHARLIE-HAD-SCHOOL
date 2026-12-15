extends "res://tests/phase_integration.gd"
# Direct input regression, no teleport, no fixture destruction or mission flags.
func run() -> void:
	var scene: PackedScene=load("res://tests/fixtures/inocencia_exploratoria.tscn")
	var game=scene.instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.continuous_audio=false
	for tick in range(900):
		if game.completed_missions.has(0) and game.pos.x>game.HOME_RIGHT+50.0: break
		var target: Vector2=game.objective_target()
		var movement: Vector2=Vector2.ZERO
		if game.completed_missions.has(0) or game.pos.distance_to(target)>90.0:
			movement=((target-game.pos)/35.0).limit_length(1.0)
		drive(game,movement,target-game.pos,false,false)
		game._physics_process(DT)
		if tick%120==0: await process_frame
	if not game.completed_missions.has(0) or game.pos.x<=game.HOME_RIGHT+50.0:
		failures+=1
		printerr("FAIL: window exit via real input: pos=",game.pos)
	else:
		print("OK: window exit via real input; investigation preserved")
	for key in ["home_roof","home_window_top","home_window_sill"]:
		if not game.mark_alive(key):
			failures+=1
			printerr("FAIL: opening required destruction of ",key)
	game.queue_free()
	await process_frame
	quit(failures)
