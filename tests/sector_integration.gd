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
			elif mode=="turbine": turbine_route(game)
			elif mode=="scan":
				var delta: Vector2=game.scan_center()-game.pos
				drive(game,(delta/75.0).limit_length(1.0),delta,false,false)
			elif mode=="cargo": cargo_route(game)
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

# The large mixed room contains loose modules and wrecks. If the grab
# selects one instead of the guard, use the actual throw gesture against it.
func combat(game) -> void:
	var target=null
	for e in game.enemies:
		if not e.alive: continue
		if e.role!="ram_guard":
			super.combat(game)
			return
		if target==null or e==game.held or (target!=game.held and game.pos.distance_to(e.pos)<game.pos.distance_to(target.pos)):
			target=e
	if target==null or target.seal_hp>0.0:
		super.combat(game)
		return
	var offset: Vector2=target.pos-game.pos
	var grip: Vector2=game.button_center(2)
	if game.sf.holding():
		var payload: Dictionary=game.sf.payload()
		if payload.is_empty(): return
		var direction: Vector2=Vector2.DOWN if game.held==target else (target.pos-Vector2(payload.pos)).normalized()
		if direction==Vector2.ZERO: direction=Vector2.DOWN
		drive(game,Vector2.ZERO,offset,false,false)
		press(game,9,grip)
		drag(game,9,grip+direction*65.0)
		release(game,9,grip+direction*65.0)
	elif target.throw_active:
		drive(game,Vector2.ZERO,offset,false,false)
	elif offset.length()<100.0 and not game.line_blocked(game.pos,target.pos):
		# The left joystick is sampled directly by the grip, before physics.
		drive(game,offset.normalized()*0.25,offset,false,false)
		press(game,9,grip)
		release(game,9,grip)
	elif game.line_blocked(game.pos,target.pos):
		var spot: Vector2=target.pos-Vector2(0,105)
		var move: Vector2=(spot-game.pos)
		if game.pos.y>spot.y+30.0: move=Vector2.UP*100.0
		drive(game,(move/80.0).limit_length(1.0),offset,false,false)
	else:
		drive(game,(offset/80.0).limit_length(1.0),offset,false,false)

func cargo_route(game) -> void:
	var id: int=int(game.cargo_cells[game.room])
	var w: Dictionary=game.walls[id]
	var grip: Vector2=game.button_center(2)
	if game.held_wall!=id:
		if not w.alive: return
		var delta: Vector2=w.rect.get_center()-game.pos
		drive(game,(delta/85.0).limit_length(1.0),delta,false,false)
		if delta.length()<95 and game.sf.visible(game.pos,w.rect.get_center(),id):
			press(game,9,grip)
			release(game,9,grip)
		return
	var left: float=game.room_start(game.room)
	var points: Array[Vector2]=[Vector2(left+760,1700),Vector2(left+1150,1700),game.cargo_socket()]
	if route_step>=points.size(): route_step=points.size()-1
	var target: Vector2=points[route_step]
	if route_step<2 and game.pos.distance_to(target)<35: route_step+=1
	target=points[route_step]
	var delta: Vector2=target-game.pos
	drive(game,(delta/80.0).limit_length(1.0),delta,false,false)

# Follow geometry, cut the latch using laser input, then dash through
# the translating opening and physically hit the axle.
func turbine_route(game) -> void:
	var x: float=game.room_start(game.room)
	var gap: float=game.turbine_gap()
	var align: Vector2=Vector2(x+620,gap)
	if game.turbine_state==0:
		var delta: Vector2=align-game.pos
		if delta.length()>25.0:
			drive(game,(delta/80).limit_length(1.0),delta,false,false)
		else:
			drive(game,Vector2.ZERO,game.walls[game.turbine_latch].rect.get_center()-game.laser_eye(),false,true)
			if game.lightning_id>=0: release(game,4,game.button_center(1))
	elif game.turbine_state==2 and game.pos.x<x+1530:
		var delta: Vector2=align-game.pos
		drive(game,(delta/80).limit_length(1.0),delta,false,false)
	elif game.pos.x<x+1570:
		var target: Vector2=Vector2(x+1605,gap)
		var delta: Vector2=target-game.pos
		drive(game,delta.normalized(),delta,true,false)
	else:
		var delta: Vector2=game.turbine_axis()-game.pos
		drive(game,delta.normalized(),delta,true,false)
