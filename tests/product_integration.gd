extends "res://tests/phase_integration.gd"

func check_product(ok: bool, label: String) -> void:
	if ok: print("OK: ",label)
	else:
		failures+=1
		printerr("FAIL: ",label)

func travel(game,target: Vector2,limit: int=900) -> void:
	for tick in range(limit):
		if game.pos.distance_to(target)<30: break
		var delta: Vector2=target-game.pos
		drive(game,(delta/110.0).limit_length(1.0),delta,delta.length()>450,false)
		game._physics_process(DT)
		if tick%120==0: await process_frame
	drive(game,Vector2.ZERO,Vector2.RIGHT,false,false)

func run() -> void:
	var scene: PackedScene=load("res://scenes/fase_01_produto.tscn")
	var game=scene.instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.continuous_audio=false
	check_product(game.product_ready and game.gates.size()==4,"new adventure not 25 sequential gates")
	# Test movement to the actual puzzle, not writing completion directly.
	# Fixture positions isolate rule checks from the original room traversal.
	game.pos=Vector2(8400,1700)
	game.vel=Vector2.ZERO
	await travel(game,Vector2(8800,1700))
	await travel(game,Vector2(9190,1700))
	check_product(not game.logic_solved and game.logic_errors>0 and game.gate_closed("logic"),"wrong C+D rejected")
	await travel(game,Vector2(8800,1700))
	await travel(game,Vector2(9190,1700))
	await travel(game,Vector2(9190,1100))
	await travel(game,Vector2(8800,1100))
	check_product(game.logic_solved and not game.gate_closed("logic"),"deduced A+B unlocks physical gate")
	game.restore_checkpoint()
	check_product(game.logic_solved and not game.gate_closed("logic"),"logic state checkpoint")
	game.reset()
	check_product(not game.logic_solved and game.pad_mask==0 and game.gate_closed("logic"),"puzzle resets")
	game.pos=Vector2(3000,1450)
	game.advance_stage(0.016)
	var factory=game.world_actor("fabricator")
	check_product(factory!=null and game.factory_state=="active","factory active")
	game.advance_stage(2.0)
	check_product(game.produced==1,"factory spawns real reinforcement")
	if factory!=null: game.hurt(factory,1000,Vector2.ZERO,true,"laser")
	game.advance_stage(0.016)
	var before: int=game.produced
	game.advance_stage(5.0)
	check_product(game.factory_state=="destroyed" and game.produced==before,"destroyed factory ceases reinforcements")
	game.reset()
	game.pos=Vector2(5400,1400)
	game.advance_stage(0.016)
	check_product(game.siege_state=="active","siege has actual attackers")
	for e in game.enemies:
		if e.role=="saboteur": game.hurt(e,1000,Vector2.ZERO,true,"laser")
	game.advance_stage(0.016)
	check_product(game.siege_state=="saved" and not game.gate_closed("shortcut"),"defend relay preserves route")
	game.reset()
	game.pos=Vector2(5400,1400)
	game.advance_stage(0.016)
	game.relay_health=0
	game.advance_stage(0.016)
	check_product(game.siege_state=="lost" and game.gate_closed("shortcut"),"relay loss closes only upper route")
	game.restore_checkpoint()
	check_product(game.siege_state=="lost" and game.gate_closed("shortcut"),"relay outcome persists")
	for p in game.audio: p.stop()
	for p in game.power_loops: p.stop()
	await create_timer(0.15).timeout
	game.queue_free()
	await process_frame
	call_deferred("finish")
