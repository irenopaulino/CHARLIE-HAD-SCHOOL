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
	check_product(game.product_ready and game.gates.size()==8,"new adventure not 25 sequential gates")
	# Verify real actors, falling structure and checkpoint restoration.
	game.pos=Vector2(1900,1600)
	game.advance_stage(0.016)
	check_product(game.ambush_started and game.world_actor("ambush")!=null,"opening ambush has real actors")
	var giant=game.world_actor("maintenance_giant")
	check_product(giant!=null and game.giant_state=="crossing","maintenance giant enters opening")
	if giant!=null:
		giant.pos=Vector2(2090,920)
		game.advance_stage(0.016)
		check_product(not game.walls[game.bridge_support].alive and game.walls[game.bridge_deck].flying,"giant releases physical passarela")
	game.save_checkpoint()
	game.restore_checkpoint()
	check_product(game.ambush_started and game.giant_state=="crossing" and game.walls[game.bridge_deck].flying,"opening consequences survive checkpoint")
	game.reset()
	game.pos=Vector2(4560,1820)
	var before_press: float=game.walls[game.press_id].rect.position.y
	game.press_clock=1.3
	game.update_industrial_press(0.05)
	check_product(game.walls[game.press_id].rect.position.y>before_press,"press moves real collider")
	game.break_wall(game.walls[game.demolition_support],Vector2.DOWN,600.0,false)
	game.advance_stage(0.016)
	check_product(game.walls[game.demolition_load].flying,"industrial demolition releases real load")
	game.reset()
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
	# Isolated reversible torque fixture; full route below uses only touch input.
	game.pos=Vector2(10480,1900)
	game.update_balance(0.016)
	for i in range(90): game.update_balance(0.016)
	check_product(not game.balance_solved and game.gate_closed("balance"),"unbalanced moment does not open gate")
	game.pos=Vector2(10480,1700)
	for i in range(120): game.update_balance(0.016)
	check_product(game.balance_solved and not game.gate_closed("balance"),"equal moments open physical gate")
	game.restore_checkpoint()
	check_product(game.balance_solved and not game.gate_closed("balance"),"balance persists across checkpoint")
	game.reset()
	check_product(not game.balance_solved and game.gate_closed("balance"),"balance resets")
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
	game.carrier_state="delivered"
	game.update_boss_context(3.0)
	check_product(game.world_actor("field_projector")!=null,"delivered transport powers physical boss support")
	check_product(game.boss_reinforcements==1,"active factory reaches boss encounter")
	check_product(game.cover_lost,"lost relay changes final cover")
	var projector=game.world_actor("field_projector")
	if projector!=null: game.hurt(projector,1000,Vector2.ZERO,true,"laser")
	check_product(game.world_actor("field_projector")==null,"auxiliary support destructible independently")
	for p in game.audio: p.stop()
	for p in game.power_loops: p.stop()
	await create_timer(0.15).timeout
	game.queue_free()
	await process_frame
	await full_route(false)
	await full_route(true)
	call_deferred("finish")

# Real touch input: close on the threat, aim and move instead of writing actor HP.
func fight_role(game,role: String,limit: int) -> void:
	for tick in range(limit):
		var e=game.world_actor(role)
		if e==null: break
		var delta: Vector2=e.pos-game.pos
		var aim: Vector2=e.pos-game.laser_eye()
		var move: Vector2=delta.normalized()*clampf((delta.length()-250.0)/160.0,-0.4,0.95)+delta.normalized().orthogonal()*0.45
		if game.line_blocked(game.pos,e.pos): move=delta.normalized().orthogonal()*0.9+delta.normalized()*0.25
		drive(game,move.limit_length(1.0),aim,false,true)
		game._physics_process(DT)
		if tick%120==0: await process_frame
	drive(game,Vector2.ZERO,Vector2.RIGHT,false,false)

# End-to-end traversal from initial spawn, with actual touch input only.
func full_route(instant: bool) -> void:
	seed(42)
	var scene: PackedScene=load("res://scenes/fase_01_produto.tscn")
	var game=scene.instantiate()
	game.instant_dash=instant
	root.add_child(game)
	game.set_physics_process(false)
	game.continuous_audio=false
	await travel(game,Vector2(2600,1800),900)
	await fight_role(game,"security_commander",2400)
	check_product(game.lockdown_cleared and not game.gate_closed("lockdown"),"mandatory security battle crossed by real input")
	for p in [Vector2(4100,1800),Vector2(6500,1820),Vector2(8100,1820)]:
		await travel(game,p,900)
	await fight_role(game,"artillery",2400)
	check_product(game.battery_cleared and not game.gate_closed("battery_lower"),"battery lower route earned by real combat")
	for p in [Vector2(8500,1100),Vector2(8800,1100),Vector2(9190,1100)]:
		await travel(game,p,900)
		if game.pos.distance_to(p)>80: print("PRODUCT route blocked at ",game.pos," target ",p)
	check_product(game.logic_solved,"full route solved logic with input mode=%s"%instant)
	await travel(game,Vector2(10390,1820),900)
	await travel(game,Vector2(10480,1700),900)
	for tick in range(100):
		drive(game,Vector2.ZERO,Vector2.RIGHT,false,false)
		game._physics_process(DT)
		if tick%30==0: await process_frame
	check_product(game.balance_solved and not game.gate_closed("balance"),"full route balances real gate mode=%s"%instant)
	await travel(game,Vector2(10800,1820),900)
	await travel(game,Vector2(11500,1820),900)
	check_product(game.boss_started,"full route reached boss mode=%s"%instant)
	var initial_boss=game.boss_actor()
	if initial_boss!=null:
		check_product(game.combat_accepts(initial_boss,"laser") and game.combat_accepts(initial_boss,"electric") and game.combat_accepts(initial_boss,"dash") and game.combat_accepts(initial_boss,"throw"),"product boss no exclusive power gates")
		check_product(initial_boss.kind==3,"Colossus uses aerial movement")
	for tick in range(60*160):
		if game.boss_won: break
		var boss=game.boss_actor()
		var projector=game.world_actor("field_projector")
		if projector!=null:
			var delta: Vector2=projector.pos-game.pos
			drive(game,(delta/300.0).limit_length(1.0),delta,false,true)
		elif boss!=null:
			# Product boss accepts any existing attack; fight with real laser input.
			var delta: Vector2=boss.pos-game.pos
			var aim: Vector2=boss.pos-game.laser_eye()
			var move: Vector2=delta.normalized()*clampf((delta.length()-380.0)/150.0,-0.8,0.8)+delta.normalized().orthogonal()*0.55
			if boss.boss_attack_mode=="lane" and boss.attack_windup>0.0 and absf(game.pos.y-boss.boss_lane_y)<120.0:
				move=Vector2.UP if game.pos.y>1400.0 else Vector2.DOWN
			var next: Vector2=(game.pos+move*100.0).clamp(game.boss_zone().position+Vector2(55,55),game.boss_zone().end-Vector2(55,55))
			drive(game,((next-game.pos)/90.0).limit_length(1.0),aim,false,true)
		else:
			fly_to(game,Vector2(12000,1820))
		game._physics_process(DT)
		if tick%120==0: await process_frame
	check_product(game.boss_won,"full route defeated Colossus mode=%s"%instant)
	if game.boss_won:
		await travel(game,Vector2(14700,1830),1200)
		await travel(game,Vector2(16070,1660),1200)
		await travel(game,Vector2(17790,1540),1200)
	check_product(game.finished,"full route finished mode=%s pos=%s deaths=%s"%[instant,game.pos,game.deaths])
	check_product(game.evacuation_step==3,"evacuation changes three real structures")
	print("PRODUCT full mode=",instant," simulated seconds=",game.level_seconds," deaths=",game.deaths," boss_layer=",game.last_layer)
	for p in game.audio: p.stop()
	for p in game.power_loops: p.stop()
	await create_timer(0.15).timeout
	game.queue_free()
	await process_frame
