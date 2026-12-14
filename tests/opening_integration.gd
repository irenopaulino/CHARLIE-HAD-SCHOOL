extends "res://tests/phase_integration.gd"

func run() -> void:
	await opening_route(false,false)
	await opening_route(true,true)
	call_deferred("finish")

func verify(ok: bool, message: String) -> void:
	if ok: print("OK: ",message)
	else:
		failures+=1
		printerr("FAIL: ",message)

func opening_route(instant: bool, intercept: bool) -> void:
	seed(42)
	var scene: PackedScene=load("res://scenes/fase_01_experiencia.tscn")
	var game=scene.instantiate()
	game.instant_dash=instant
	root.add_child(game)
	game.set_physics_process(false)
	game.continuous_audio=false
	verify(game.opening_active,"opening active")
	for i in range(5):
		verify(not game.gate_closed(game.room_gate(i)),"former compartment open %d"%i)
	# Real touch input: approach the courier, then either engage or let it dock.
	for tick in range(60*40):
		if not game.opening_active: break
		var target:=Vector2(8240,1820)
		if game.opening_beat==0: target=Vector2(1330,1740)
		elif game.courier_result=="pending":
			var courier=game.courier_actor()
			if intercept and courier!=null and courier.alive:
				var delta: Vector2=courier.pos-game.pos
				drive(game,(delta/150.0).limit_length(1.0),delta,delta.length()>220.0,true)
				game._physics_process(DT)
				if tick%120==0: await process_frame
				continue
			target=Vector2(2500,1820)
		elif game.pos.x<6000: target=Vector2(6050,1820)
		fly_to(game,target)
		game._physics_process(DT)
		if tick%120==0: await process_frame
	verify(game.courier_result==("intercepted" if intercept else "escaped"),"courier outcome %s"%game.courier_result)
	verify(game.alarm_reinforcements==not intercept,"alarm changes enemy roster")
	verify(game.collapse_done and not game.walls[game.bridge_id].alive and game.walls[game.rubble_id].alive,"persistent collapse geometry")
	verify(game.giant_progress>=1.0,"giant opens freight barrier")
	verify(not game.opening_active and game.room==game.HANDOFF,"handoff to original campaign")
	verify(not game.discovered.has("opening_archive"),"secret not required")
	game.restore_checkpoint()
	verify(not game.opening_active and game.room==game.HANDOFF,"handoff checkpoint restores")
	game.reset()
	verify(game.opening_active and game.courier_result=="pending" and game.walls[game.bridge_id].alive and not game.walls[game.rubble_id].alive,"restart restores original opening")
	for p in game.audio: p.stop()
	for p in game.power_loops: p.stop()
	await create_timer(0.15).timeout
	game.queue_free()
	await process_frame
