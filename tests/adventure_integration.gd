extends "res://tests/phase_integration.gd"

func verify(ok: bool, label: String) -> void:
	if ok:
		print("OK: PLAN04 ",label)
	else:
		failures+=1
		printerr("FAIL: PLAN04 ",label)

func input_to(game, target: Vector2, limit: int=420, firing: bool=false) -> void:
	for i in range(limit):
		var delta: Vector2=target-game.pos
		if delta.length()<24 and not firing: break
		drive(game,(delta/100.0).limit_length(1.0),delta,false,firing)
		game._physics_process(DT)
		if i%120==0: await process_frame
	drive(game,Vector2.ZERO,Vector2.RIGHT,false,false)

func run() -> void:
	var scene: PackedScene=load("res://tests/fixtures/plan04_campaign.tscn")
	if scene==null:
		verify(false,"production scene loads")
		finish()
		return
	var game=scene.instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.continuous_audio=false
	verify(game.product_ready and game.chapter==0 and game.world_size.x==19800,"new production map starts")
	verify(game.gate_closed("security") and game.gate_closed("atrium") and game.gate_closed("archive") and game.gate_closed("boss_out"),"physical progression gates")
	# Actual input and collision through the first encounter, not fixture completion.
	await input_to(game,Vector2(820,1510),360)
	verify(game.pos.x>760 and game.pos.x<900,"moves within containment")
	await input_to(game,Vector2(1120,1510),420,true)
	verify(not game.walls[game.containment_id].alive and game.chapter==1,"power breaks actual containment and triggers pursuit")
	verify(game.find_actor("courier")!=null or game.alarm_sent,"courier or delivered alarm")
	# Isolated event fixtures: distinguish integration checks from player playtest.
	game.reset()
	game.break_wall(game.walls[game.containment_id],Vector2.RIGHT,1000,false)
	game.advance_stage(DT)
	game.pos=Vector2(3600,780)
	game.advance_stage(DT)
	verify(game.find_actor("captain")!=null and game.gate_closed("security"),"captain controls exit")
	var captain=game.find_actor("captain")
	if captain!=null: game.hurt(captain,2000,Vector2.ZERO,true,"laser")
	game.advance_stage(DT)
	verify(not game.gate_closed("security"),"captain defeat opens physical gate")
	game.pos=Vector2(4300,850)
	game.advance_stage(DT)
	verify(game.chapter==2 and game.count_role("atrium")>=16 and game.find_actor("atrium_giant")!=null,"large atrium battle with demolition walker")
	for e in game.enemies:
		if e.role.begins_with("atrium"): game.hurt(e,5000,Vector2.ZERO,true,"laser")
	game.advance_stage(DT)
	verify(not game.gate_closed("atrium"),"atrium clear")
	game.pos=Vector2(7200,2000)
	game.advance_stage(DT)
	verify(game.chapter==3,"foundry entered")
	var link: Vector2i=game.crane_links[0]
	game.break_wall(game.walls[link.x],Vector2.DOWN,1000,false)
	game.advance_stage(DT)
	verify(game.walls[link.y].flying and not game.walls[link.y].fixed,"support releases actual collider")
	game.break_wall(game.walls[game.pressure_core_id],Vector2.RIGHT,1000,false)
	game.advance_stage(DT)
	verify(game.bridge_open and not game.gate_closed("forge_shortcut"),"physical shortcut unlocked")
	game.pos=Vector2(10380,570)
	game.advance_stage(DT)
	verify(game.chapter==4 and game.clue_a,"first evidence reached")
	game.pos=Vector2(12100,2040)
	game.advance_stage(DT)
	verify(game.clue_b,"second evidence reached")
	for i in range(3):
		game.pos=game.LOCK_PADS[i]
		game.advance_stage(DT)
		verify(not game.lock_open and game.gate_closed("archive"),"incorrect suspect %d rejected"%i)
	game.pos=game.LOCK_PADS[3]
	game.advance_stage(DT)
	verify(game.lock_open and not game.gate_closed("archive"),"unique logical suspect opens access")
	game.restore_checkpoint()
	verify(game.lock_open and game.clue_a and game.clue_b,"investigation persists on checkpoint")
	game.pos=Vector2(13500,1300)
	game.advance_stage(DT)
	game.pos=Vector2(14300,1250)
	game.advance_stage(DT)
	var boss=game.boss_actor()
	verify(game.boss_started and boss!=null and boss.kind==3,"aerial Colossus begins")
	if boss!=null:
		for channel in ["laser","dash","electric","throw"]:
			verify(game.combat_accepts(boss,channel),"boss accepts "+channel)
		for i in range(20):
			if boss.alive: game.hurt(boss,1000,Vector2.ZERO,true,"laser")
			game.advance_stage(DT)
	verify(game.boss_won and not game.gate_closed("boss_out"),"boss victory opens escape")
	game.pos=Vector2(17300,850)
	game.advance_stage(DT)
	verify(game.seen.has("escape_hunters"),"escape pursuit triggered")
	game.pos=game.EXIT_AT
	game.advance_stage(DT)
	verify(game.finished and game.chapter==7,"chapter completes")
	for p in game.audio: p.stop()
	for p in game.power_loops: p.stop()
	game.queue_free()
	await process_frame
	finish()
