extends "res://tests/phase_integration.gd"

# Full greybox traversal using the real controls and original combat helper.
func run() -> void:
	await run_expanded(false)
	await run_expanded(true)
	call_deferred("finish")

func run_expanded(instant: bool) -> void:
	seed(42)
	route_step=0
	var scene: PackedScene=load("res://scenes/fase_01_expandida.tscn")
	var game=scene.instantiate()
	game.instant_dash=instant
	root.add_child(game)
	game.set_physics_process(false)
	game.continuous_audio=false
	var last_room: int=-1
	var last_deaths: int=0
	var reached: Dictionary={}
	for tick in range(60*360):
		if game.room!=last_room or game.deaths!=last_deaths:
			last_room=game.room
			last_deaths=game.deaths
			route_step=0
			reached[game.room]=true
			print("SECTOR room=",game.room," mode=",instant," seconds=",snappedf(game.level_seconds,0.1)," deaths=",game.deaths)
		if game.finished: break
		if game.death_timer<0.0:
			var mode: String=game.ROOMS[game.room].mode
			if game.room_done:
				fly_to(game,Vector2(game.room_end(game.room)+115,game.TRAVEL_Y))
			elif mode=="precision":
				precision_route(game,game.precision_waypoints())
			elif mode=="free":
				fly_to(game,Vector2(game.room_end(game.room)-100,game.TRAVEL_Y))
			elif mode=="exit":
				fly_to(game,game.exit_marker()+Vector2(30,0))
			elif mode=="puzzle":
				var target: Vector2=Vector2(game.room_end(game.room)-game.GATE_W*0.5,game.TRAVEL_Y)
				for id in game.relays:
					if game.walls[id].alive:
						target=game.walls[id].rect.get_center()
						break
				fire_at(game,target)
			elif mode=="thermal" and game.remaining(game.stage)==0:
				fire_at(game,Vector2(game.room_end(game.room)-game.GATE_W*0.5,game.TRAVEL_Y))
			else:
				combat(game)
		game._physics_process(DT)
		if tick%120==0: await process_frame
	if not game.finished or reached.size()!=game.ROOMS.size():
		failures+=1
		printerr("FAIL: expanded integration room=",game.room," pos=",game.pos," remaining=",game.remaining(game.stage)," deaths=",game.deaths," objective=",game.objective_text())
		for e in game.enemies:
			if e.alive: print("ALIVE role=",e.role," pos=",e.pos," hp=",e.hp," seal=",e.seal_hp)
	else:
		print("OK: all expanded rooms completed with input; instant=",instant," seconds=",game.level_seconds," kills=",game.kills," deaths=",game.deaths," room_times=",game.elapsed_rooms)
	for p in game.audio: p.stop()
	for p in game.power_loops: p.stop()
	await create_timer(0.15).timeout
	game.queue_free()
	await process_frame
	scene=null

func fire_at(game,target: Vector2) -> void:
	var spot: Vector2=target-Vector2(240,0)
	if game.pos.distance_to(spot)>85.0:
		fly_to(game,spot)
	else:
		drive(game,Vector2.ZERO,target-game.laser_eye(),false,true)
