extends "res://tests/phase_integration.gd"
# End-to-end attempt: drives the same touch inputs as the player, never writes
# position, enemy HP, wall state, chapter flags or progression.
const LIMIT: int=60*420

func run() -> void:
	var scene: PackedScene=load("res://scenes/fase_01_inocencia.tscn")
	var game=scene.instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.continuous_audio=false
	var zones: Dictionary={}
	var last_x: float=game.pos.x
	var stuck: int=0
	var last_zone: int=-1
	for tick in range(LIMIT):
		if game.finished: break
		zones[game.act]=true
		if game.act!=last_zone:
			last_zone=game.act
			print("INOCENCIA sector=",last_zone," t=",float(tick)/60.0)
		if game.death_timer>=0.0:
			drive(game,Vector2.ZERO,Vector2.RIGHT,false,false)
		else:
			var target: Vector2=game.point(minf(game.pos.x+950.0,674200.0))
			if game.act==0 and game.pos.x<4200.0:
				target=Vector2(4400.0,game.terrain_y(4400.0)-800.0)
			var fight=false
			if game.act==7 and not game.boss_won and game.boss_state.has("colossus"):
				var b: Dictionary=game.boss_state["colossus"]
				var e=game.get_actor(str(b.role))
				target=Vector2(b.last)
				if e!=null:
					target=e.pos
					fight=game.pos.distance_to(target)<950.0
			elif game.boss_won:
				target=game.objective_target()
			var delta: Vector2=target-game.pos
			var direction: Vector2=delta.normalized()
			if fight:
				var radial: Vector2=direction
				var move: Vector2=radial*clampf((delta.length()-320.0)/250.0,-0.7,0.85)+radial.orthogonal()*0.65
				drive(game,move.limit_length(1.0),target-game.laser_eye(),false,true)
			else:
				if stuck>75 and game.act!=0:
					var up: Vector2=Vector2(0,-1 if (stuck/100)%2==0 else 1)
					direction=(direction*0.3+up).normalized()
				drive(game,direction,target-game.laser_eye(),delta.length()>220.0,true if stuck>75 else false)
		game._physics_process(DT)
		if absf(game.pos.x-last_x)<0.5: stuck+=1
		else: stuck=0
		last_x=game.pos.x
		if tick%120==0: await process_frame
	print("INOCENCIA result: sectors=",zones.size()," finished=",game.finished," x=",game.pos.x," deaths=",game.deaths," seconds=",game.level_seconds)
	if not game.finished or zones.size()!=8:
		failures+=1
		printerr("FAIL: end-to-end route did not complete all sectors")
	game.queue_free()
	await process_frame
	quit(failures)
