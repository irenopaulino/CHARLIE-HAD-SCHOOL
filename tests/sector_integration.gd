extends "res://tests/phase_integration.gd"

# Full greybox traversal using the real controls and original combat helper.
func run() -> void:
	await verify_machine_rules()
	await verify_discoveries()
	await verify_discovery_inputs()
	await verify_extra_discoveries()
	await verify_physical_hazards()
	await verify_boss_cues()
	await verify_juice()
	await verify_final_polish()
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
				if mode=="machine" and game.room_id() in [3,6] and game.pos.x<game.room_end(game.room)-650:
					machine_move(game,Vector2(game.room_end(game.room)-200,game.TRAVEL_Y))
				elif mode=="machine" and game.pos.y<game.HALL_TOP+100:
					machine_move(game,Vector2(game.pos.x,game.TRAVEL_Y))
				else: fly_to(game,Vector2(game.room_end(game.room)+115,game.TRAVEL_Y))
			elif mode=="precision":
				precision_route(game,game.precision_waypoints())
			elif mode=="machine": machine_route(game)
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
			elif game.room_id() in [19,21] and not game.security_defenders_alive():
				machine_fire(game,game.security_core_point(),true)
			elif mode=="thermal" and game.remaining(game.stage)==0:
				fire_at(game,Vector2(game.room_end(game.room)-game.GATE_W*0.5,game.TRAVEL_Y))
			else:
				combat(game)
		game._physics_process(DT)
		if tick%120==0: await process_frame
	if not game.finished or reached.size()!=game.ROOMS.size():
		failures+=1
		printerr("FAIL: expanded integration room=",game.room," pos=",game.pos," remaining=",game.remaining(game.stage)," deaths=",game.deaths," objective=",game.objective_text())
		if game.ROOMS[game.room].mode=="machine":
			print("MACHINE next=",game.machinery.next_index()," nodes=",game.machinery.nodes," held=",game.held_wall," laser=",game.laser," lightning=",game.lightning," electric_aim=",game.electric_aim," arcs=",game.arcs)
			for n in game.machinery.nodes:
				if n.load>=0: print("LOAD ",n.load," ",game.walls[n.load])
		for e in game.enemies:
			if e.alive: print("ALIVE role=",e.role," pos=",e.pos," hp=",e.hp," seal=",e.seal_hp)
	else:
		print("OK: all expanded rooms completed with input; instant=",instant," seconds=",game.level_seconds," kills=",game.kills," deaths=",game.deaths," room_times=",game.elapsed_rooms)
		print("DAMAGE AUDIT instant=",instant," events=",game.damage_events," sources=",game.damage_totals)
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

func machine_move(game,target: Vector2,allow_dash: bool=true) -> void:
	if game.ROOMS[game.room].mode=="machine":
		target=game.machinery.passage_route(target)
	var delta: Vector2=target-game.pos
	drive(game,(delta/100.0).limit_length(1.0),delta,allow_dash and delta.length()>420.0,false)

func machine_grip(game,n: Dictionary) -> bool:
	var w: Dictionary=game.walls[n.load]
	if not w.alive: return false
	var grip: Vector2=game.button_center(2)
	if game.held_wall==n.load: return true
	if game.sf.holding():
		press(game,9,grip)
		release(game,9,grip)
		return false
	var delta: Vector2=w.rect.get_center()-game.pos
	if game.room_id()==18 and delta.length()>95.0:
		machine_move(game,w.rect.get_center(),false)
	else: drive(game,(delta/85.0).limit_length(1.0),delta,false,false)
	if delta.length()<95.0 and game.sf.visible(game.pos,w.rect.get_center(),n.load):
		press(game,9,grip)
		release(game,9,grip)
	return false

func machine_route(game) -> void:
	var i: int=game.machinery.next_index()
	if i<0:
		if game.room_id()==18 and game.machinery.compressor_crossing_ready():
			machine_move(game,Vector2(game.room_start(game.room)+2800,1450))
		elif game.room_id() in [14,17] and game.machinery.balance_crossing_ready():
			machine_move(game,Vector2(game.room_start(game.room)+2150,1450),false)
		else: drive(game,Vector2.ZERO,Vector2.RIGHT,false,false)
		return
	var n: Dictionary=game.machinery.nodes[i]
	var p: Vector2=game.machinery.contact_point(n)
	# Remove the optional adversary only if it is actively obstructing the task.
	for e in game.enemies:
		if e.alive and e.encounter<1000 and e.role=="interceptor" and e.pos.distance_to(game.pos)<420 and not game.sf.holding():
			drive(game,Vector2.ZERO,e.pos-game.laser_eye(),false,true)
			return
	match n.kind:
		"dash":
			var axis: Vector2=Vector2(float(n.axis[0]),float(n.axis[1]))
			var offset: Vector2=p-game.pos
			var spot: Vector2=p-axis*260.0
			if n.get("flywheel",false) and n.omega>1.6:
				drive(game,Vector2.ZERO,axis,false,false)
			elif offset.dot(axis)>0 and absf(offset.cross(axis))<24.0 and offset.length()<320.0:
				drive(game,axis,axis,true,false)
			else: machine_move(game,spot)
		"throw","fall":
			if not machine_grip(game,n): return
			var w: Dictionary=game.walls[n.load]
			var delta: Vector2=p-w.rect.get_center()
			if delta.length()>650.0:
				machine_move(game,p-Vector2(360,0),false)
				return
			var grip: Vector2=game.button_center(2)
			drive(game,Vector2.ZERO,delta,false,false)
			press(game,9,grip)
			drag(game,9,grip+delta.normalized()*65.0)
			release(game,9,grip+delta.normalized()*65.0)
		"weight","chain":
			if n.get("physical_weight",false):
				physical_weight_route(game,n)
				return
			if not n.seated:
				if not machine_grip(game,n): return
				var target: Vector2=game.machinery.socket(n)
				var payload: Vector2=game.walls[n.load].rect.get_center()
				if payload.distance_to(target)<(18.0 if n.get("dynamic_chain",false) else 28.0):
					var grip: Vector2=game.button_center(2)
					drive(game,Vector2.ZERO,target-game.pos,false,false)
					press(game,9,grip)
					release(game,9,grip)
				else:
					var delta: Vector2=target-payload
					drive(game,(delta/85.0).limit_length(1.0),delta,false,false)
				return
			if n.kind=="chain": machine_fire(game,p-Vector2(420,0),false)
		"cut","beam": machine_fire(game,p,true)
		"charge": machine_fire(game,p,false)

func machine_fire(game,point: Vector2,laser_only: bool) -> void:
	var spot: Vector2=point-Vector2(220,0)
	if game.room_id()==6:
		var partition: float=game.room_start(game.room_index(6))+1900.0
		if point.x>partition+54 and spot.x<partition+160:
			spot=point+Vector2(200,0)
	if game.pos.distance_to(spot)>75.0:
		machine_move(game,spot)
		return
	# Use the requested input independently. Repeatedly pressing and
	# releasing laser while charging a circuit creates unintended laser bolts.
	var left: Vector2=game.left_center()
	if game.left_id<0: press(game,1,left)
	drag(game,1,left)
	if game.right_id>=0: release(game,2,game.right_center())
	var direction: Vector2=(point-game.laser_eye()).normalized()
	if laser_only:
		if game.lightning_id>=0: release(game,4,game.button_center(1))
		if game.laser_id<0: press(game,3,game.button_center(0))
		drag(game,3,game.button_center(0)+direction*58.0)
	else:
		if game.laser_id>=0: release(game,3,game.button_center(0))
		if game.lightning_id<0: press(game,4,game.button_center(1))
		drag(game,4,game.button_center(1)+direction*58.0)

# Targeted state-machine fixtures complement, not replace, real-input traversal.
func machine_check(ok: bool,description: String) -> void:
	if ok: print("OK: ",description)
	else:
		failures+=1
		printerr("FAIL: ",description)

func verify_machine_rules() -> void:
	var scene: PackedScene=load("res://scenes/fase_01_expandida.tscn")
	var game=scene.instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.continuous_audio=false
	var m=game.machinery
	machine_check(m.rooms.size()==10,"ten environmental systems authored")
	var count: int=0
	for key in m.rooms:
		var graph: Array=m.rooms[key]
		count+=graph.size()
		var reachable: Dictionary={}
		for i in range(graph.size()):
			var valid: bool=true
			for dep in graph[i].deps:
				if int(dep)>=i or not reachable.has(int(dep)): valid=false
			if valid: reachable[i]=true
		machine_check(graph.size()>=5 and reachable.size()==graph.size(),"acyclic authored dependency graph room %d" % key)
	machine_check(count==69,"69 authored components")
	game.enter_room(game.room_index(3))
	var first=m.actor(0)
	machine_check(first!=null and m.actor(1)==null,"dependent axles cannot activate before transmission")
	var hp: float=first.hp
	game.hurt(first,9999,Vector2.LEFT*500,false,"dash")
	machine_check(first.hp==hp and not m.nodes[0].done,"wrong-direction dash does not transmit torque")
	game.hurt(first,9999,Vector2.RIGHT*500,true)
	machine_check(first.hp==hp and not m.nodes[0].done,"laser cannot replace kinetic impact")
	game.hurt(first,65.0,Vector2.RIGHT*500,false,"dash")
	machine_check(first.alive and first.hp<hp,"partial valid impact damages axle without completing it")
	first.impact_lock=0.22
	first.hit_pause=0.05
	game.update_enemies(0.23)
	machine_check(first.impact_lock==0.0 and first.hit_pause==0.0,"static axle contact cooldown expires in environmental stage")
	game.vel=Vector2.LEFT*4500.0
	machine_check(game.dash_reflects(first),"wrong direction physically rejects dash")
	game.vel=Vector2.RIGHT*4500.0
	machine_check(not game.dash_reflects(first),"correct direction admits dash")
	game.hurt(first,9999,Vector2.RIGHT*500,false,"dash")
	m.tick(DT)
	machine_check(m.nodes[0].done and m.actor(1)!=null and m.actor(2)!=null and m.actor(3)==null,"correct torque enables parallel branches, not their merge")
	var wheel=m.actor(1)
	game.hurt(wheel,405,Vector2.UP*200,false,"dash")
	machine_check(wheel.alive and not m.nodes[1].done and m.nodes[1].omega>0.0,"torque starts real rotation instead of instant destruction")
	m.tick(0.25)
	machine_check(m.nodes[1].angle>0.0 and not m.nodes[1].done,"angular travel accumulates over time")
	machine_check(game.walls[m.torque_shutter].alive,"output gate stays physically shut until transmission finishes")
	game.enter_room(game.room_index(6))
	var cut: Dictionary=m.nodes[0]
	var bridge: Dictionary=m.nodes[1]
	machine_check(not m.ready(bridge) and not bridge.seated,"isolated circuit cannot energize before thermal cover opens")
	machine_check(game.walls[cut.wall].laser_only and not game.walls[cut.wall].fixed,"thermal component uses real laser-only geometry")
	m.resolve(cut)
	m.tick(DT)
	var conductor: Dictionary=game.walls[bridge.load]
	var center: Vector2=m.socket(bridge)+Vector2(0,55)
	conductor.rect=Rect2(center-Vector2(27,24),Vector2(54,48))
	machine_check(m.bridge_connected(bridge),"off-center physical conductor can close the circuit without snapping")
	m.tick(DT)
	machine_check(bridge.seated,"free conductor remains physically supported in connection zone")
	conductor.rect.position+=Vector2(0,250)
	m.tick(DT)
	machine_check(not m.bridge_connected(bridge) and not bridge.seated,"moving conductor physically breaks electrical continuity")
	machine_check(game.combat_stage_active(),"induction room has live combat AI alongside machine components")
	game.enter_room(game.room_index(11))
	m.resolve(m.nodes[0])
	m.tick(DT)
	m.resolve(m.nodes[1])
	m.tick(11.0)
	machine_check(not m.live(m.nodes[1]) and not m.nodes[3].done,"capacitor expires before both branches charge")
	m.resolve(m.nodes[1])
	m.resolve(m.nodes[2])
	m.tick(DT)
	machine_check(m.nodes[3].done,"simultaneous stored charge latches the merged circuit")
	var stable: int=m.progress()
	m.tick(11.0)
	machine_check(m.progress()==stable and m.nodes[1].retired and m.nodes[2].retired,"consumed capacitor does not regress permanent progress")
	game.enter_room(game.room_index(9))
	var suspended: Dictionary=game.walls[m.nodes[1].load]
	machine_check(suspended.alive and suspended.fixed and not suspended.flying,"suspended load exists before cutting support")
	m.resolve(m.nodes[0])
	m.tick(DT)
	var falling=m.actor(1)
	machine_check(falling!=null and not game.combat_accepts(falling,"smash") and game.combat_accepts(falling,"throw"),"fall receiver rejects wrong damage channel before physical feedback")
	machine_check(suspended.movable and suspended.flying and not suspended.fixed,"cut support releases real recoverable payload")
	machine_check(absf(suspended.rect.get_center().x-falling.pos.x)>200.0,"unattended vertical drop misses receiver")
	game.enter_room(game.room_index(14))
	var weight: Dictionary=m.nodes[0]
	var w: Dictionary=game.walls[weight.load]
	w.rect=Rect2(m.socket(weight)-Vector2(27,24),Vector2(54,48))
	game.held_wall=weight.load
	m.tick(DT)
	machine_check(not weight.done,"a held mass does not press the seated counterweight")
	game.held_wall=-1
	w.vel=Vector2.ZERO
	m.tick(DT)
	machine_check(not weight.done and weight.seated and w.alive and not m.nodes[2].done,"released mass presses a real plate without being consumed")
	var first_plate: int=weight.plate
	var previous_y: float=game.walls[first_plate].rect.position.y
	m.tick(0.6)
	machine_check(game.walls[first_plate].rect.position.y>previous_y and w.alive,"mass drives actual plate travel and remains in world")
	game.held_wall=weight.load
	m.tick(0.6)
	machine_check(not weight.seated and game.walls[m.balance_shutters[14]].alive,"removing mass releases pressure and keeps passage shut")
	game.held_wall=-1
	game.restore_checkpoint()
	machine_check(game.room_id()==14 and not game.machinery.nodes[0].done,"checkpoint restores machine state, not stale solved flags")
	for id in [14,17]:
		game.enter_room(game.room_index(id))
		if id==17:
			m.resolve(m.nodes[0])
			m.resolve(m.nodes[1])
			m.tick(DT)
		var first_index: int=0 if id==14 else 2
		for k in range(first_index,first_index+2):
			var n: Dictionary=m.nodes[k]
			var payload: Dictionary=game.walls[n.load]
			payload.rect=Rect2(m.socket(n)-Vector2(27,24),Vector2(54,48))
			payload.vel=Vector2.ZERO
		game.pos=Vector2(game.room_start(game.room)+1700,1450)
		for tick in range(100): m.tick(DT)
		var gate: Dictionary=game.walls[m.balance_shutters[id]]
		machine_check(not gate.alive and not m.balance_merge().done,"real mass opens access but does not grant progression id=%d"%id)
		var crossing: Vector2=Vector2(gate.rect.get_center().x,1450)
		m.observe_balance_crossing(crossing-Vector2(3,0),crossing+Vector2(3,0))
		machine_check(m.balance_merge().done,"actual crossing latches mechanical transmission id=%d"%id)
	game.enter_room(game.room_index(18))
	m.resolve(m.nodes[0])
	m.tick(DT)
	m.resolve(m.nodes[1])
	m.tick(DT)
	m.resolve(m.nodes[2])
	m.resolve(m.nodes[3])
	game.pos=Vector2(game.room_start(game.room)+2400,1450)
	m.tick(0.45)
	machine_check(not game.walls[m.compressor_shutter].alive and not m.nodes[4].done,"overlapping live energy opens actual shutter but does not solve crossing")
	m.tick(10.0)
	machine_check(game.walls[m.compressor_shutter].alive and not m.nodes[4].done,"expired energy recloses passage without completing puzzle")
	m.resolve(m.nodes[2])
	m.resolve(m.nodes[3])
	m.tick(0.45)
	var crossing_center: float=game.room_start(game.room)+2607
	game.pos=Vector2(crossing_center-3,1450)
	m.observe_compressor_crossing(game.pos,game.pos+Vector2(6,0))
	m.nodes[2].left=0.0001
	m.tick(DT)
	machine_check(m.nodes[4].done and not game.walls[m.compressor_shutter].alive,"physical crossing latches before capacitor expiry on same tick")
	for p in game.audio: p.stop()
	for p in game.power_loops: p.stop()
	await create_timer(0.15).timeout
	game.queue_free()
	await process_frame
	scene=null

func verify_discoveries() -> void:
	var scene: PackedScene=load("res://scenes/fase_01_expandida.tscn")
	var game=scene.instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.continuous_audio=false
	machine_check(game.room_index(7)<game.room_index(4) and game.room_index(10)<game.room_index(6) and game.room_index(13)<game.room_index(9),"single-power introductions precede combinations")
	machine_check(game.secrets.size()==6 and game.discovered.is_empty(),"six optional discoveries start uncollected")
	var floor_secret: Dictionary=game.secrets[0]
	var thermal: Dictionary=game.secrets[1]
	var w: Dictionary=game.walls[floor_secret.wall]
	var door: Dictionary=game.walls[thermal.wall]
	machine_check(w.alive and door.alive and door.laser_only,"secret entrances are real breakable geometry")
	game.break_wall(door,Vector2.RIGHT,4500,true)
	machine_check(door.alive,"thermal secret rejects kinetic destruction")
	game.break_wall(w,Vector2.DOWN,4500,true)
	machine_check(not w.alive,"floor secret can be broken by kinetic contact")
	game.pos=floor_secret.point
	game.update_discoveries(DT)
	machine_check(game.discovered.has(floor_secret.id),"physical contact collects opened secret")
	game.restore_checkpoint()
	machine_check(game.discovered.has(floor_secret.id) and not game.walls[floor_secret.wall].alive,"discovery persists across checkpoint without respawn")
	game.break_wall(game.walls[thermal.wall],Vector2.RIGHT,0,false)
	game.pos=thermal.point
	game.update_discoveries(DT)
	machine_check(game.discovered.size()==2,"laser-opened niche permits second discovery")
	game.enter_room(game.room_index(19))
	machine_check(not game.security_released(),"security gate linked to actual defenders")
	var optional: int=0
	for e in game.enemies:
		if game.security_actor(e): e.alive=false
		else: optional+=1
	var control: Dictionary=game.walls[game.security_cores[19]]
	game.break_wall(control,Vector2.RIGHT,4500,true)
	machine_check(control.alive,"protected control rejects impact before operators are defeated and field drops")
	game.sync_security_core(false)
	machine_check(not control.fixed and not game.security_released(),"defender defeat exposes physical control without opening exit")
	game.break_wall(control,Vector2.RIGHT,4500,true)
	machine_check(game.security_released() and optional>0,"physical control destruction opens access without exterminating unrelated enemies")
	game.enter_room(game.room_index(21))
	for e in game.enemies:
		if game.security_actor(e): e.alive=false
	game.sync_security_core(false)
	var reactor: Dictionary=game.walls[game.security_cores[21]]
	game.pos=game.security_muzzle()-Vector2(260,0)
	game.cam=(game.pos-game.PRESENTATION_REF*0.5).clamp(Vector2.ZERO,(game.world_size-game.PRESENTATION_REF).max(Vector2.ZERO))
	game.security_recovery=0.0
	game.update_security_launcher(DT)
	machine_check(game.security_windup>0 and game.bullets.is_empty(),"powered central launcher gives warning before firing")
	game.update_security_launcher(0.9)
	machine_check(game.bullets.size()==1 and game.bullets[0].get("missile",false),"warning completes into actual interceptable missile")
	game.break_wall(reactor,Vector2.RIGHT,4500,true)
	machine_check(reactor.alive and reactor.laser_only,"central bus has thermal-only material")
	game.break_wall(reactor,Vector2.RIGHT,0,false)
	machine_check(game.security_released(),"thermal destruction releases central access")
	game.update_security_launcher(3.0)
	machine_check(not game.security_launcher_powered() and game.security_windup==0.0 and game.bullets.size()==1,"central power cut stops future launches without deleting existing missile")
	game.restore_checkpoint()
	machine_check(game.security_defenders_alive() and game.walls[game.security_cores[21]].alive and game.walls[game.security_cores[21]].fixed,"checkpoint restores protected central bus")
	game.enter_room(game.room_index(5))
	var gap: Vector2=game.precision_gaps()[0]
	var wall_x: float=game.room_start(game.room)+gap.x
	game.hit_grace=0.0
	game.check_precision_hazards(Vector2(wall_x-160,1550),Vector2(wall_x+160,1550))
	machine_check(game.health==76.0 and game.death_timer<0.0 and game.pos.x<wall_x,"introductory hazard stops at contact and allows recovery")
	game.enter_room(game.room_index(22))
	machine_check(game.missile_emitter_powered(),"live relays power real launcher")
	for id in game.relays: game.walls[id].alive=false
	machine_check(not game.missile_emitter_powered(),"destroyed relays cut future missile launches")
	for p in game.audio: p.stop()
	for p in game.power_loops: p.stop()
	await create_timer(0.15).timeout
	game.queue_free()
	await process_frame
	scene=null

# Isolated starting poses are fixtures; opening, entering and collecting
# use actual touch events and the physics process, not direct mutation.
func verify_discovery_inputs() -> void:
	for speed in [0.0,4500.0,18000.0]:
		var scene: PackedScene=load("res://scenes/fase_01_expandida.tscn")
		var game=scene.instantiate()
		game.instant_dash=speed>0.0
		if speed>0.0: game.instant_dash_speed=speed
		root.add_child(game)
		game.set_physics_process(false)
		game.continuous_audio=false
		game.enemies.clear()
		var secret: Dictionary=game.secrets[0]
		game.pos=Vector2(secret.point.x,1780)
		game.vel=Vector2.ZERO
		for tick in range(180):
			if game.discovered.has(secret.id): break
			var delta: Vector2=secret.point-game.pos
			var boost_now: bool=game.walls[secret.wall].alive
			drive(game,Vector2.DOWN if boost_now else (delta/80.0).limit_length(1.0),delta,boost_now,false)
			game._physics_process(DT)
		machine_check(game.discovered.has(secret.id),"real dash and flight collect buried secret speed=%d"%speed)
		var top: Dictionary=game.secrets[1]
		var door: Vector2=game.walls[top.wall].rect.get_center()
		game.pos=door-Vector2(220,0)
		game.vel=Vector2.ZERO
		for tick in range(240):
			if game.discovered.has(top.id): break
			if game.walls[top.wall].alive:
				machine_fire(game,door,true)
			else:
				var delta: Vector2=top.point-game.pos
				drive(game,(delta/80.0).limit_length(1.0),delta,false,false)
			game._physics_process(DT)
		machine_check(game.discovered.has(top.id),"real laser and flight collect sealed secret speed=%d"%speed)
		machine_check(game.feedback_sounds.size()==5 and game.feedback_sounds[0].data.size()>0,"bounded material and discovery sound layers generated")
		for p in game.audio: p.stop()
		for p in game.power_loops: p.stop()
		await create_timer(0.10).timeout
		game.queue_free()
		await process_frame
		scene=null

# P0 regression fixtures: authored starting poses, actual motion solver.
func verify_physical_hazards() -> void:
	var scene: PackedScene=load("res://scenes/fase_01_expandida.tscn")
	var game=scene.instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.continuous_audio=false
	game.enemies.clear()
	var secret: Dictionary=game.secrets[0]
	game.break_wall(game.walls[secret.wall],Vector2.DOWN,4500,true)
	var p: Vector2=secret.point
	game.collect_along(p-Vector2(0,70),p+Vector2(0,70))
	machine_check(game.discovered.has(secret.id),"swept reward detected when both sampled endpoints miss")
	game.enter_room(game.room_index(5))
	var x: float=game.room_start(game.room)+440
	game.pos=Vector2(x-65,1550)
	game.vel=Vector2.RIGHT*18000
	game.boost=true
	game.hit_grace=0
	game.hazard_stopped=false
	game.move_player_surface_step(Vector2(300,0),{}, {})
	machine_check(game.pos.x<x and game.health==76.0,"solid corrosion blocks high-speed sweep before later interactions")
	game.hit_grace=0.2
	game.hazard_stopped=false
	game.vel=Vector2.RIGHT*18000
	game.move_player_surface_step(Vector2(300,0),{}, {})
	machine_check(game.pos.x<x and game.health==76.0,"damage grace cannot bypass solid corrosion")
	game.enter_room(game.room_index(4))
	var tooth: Rect2=game.walls[game.turbine_tooth_ids[0]].rect
	game.pos=Vector2(tooth.position.x-55,tooth.get_center().y)
	game.vel=Vector2.RIGHT*18000
	game.boost=true
	game.hit_grace=0
	game.hazard_stopped=false
	game.move_player_surface_step(Vector2(300,0),{}, {})
	machine_check(game.pos.x<tooth.position.x and game.health==70.0,"turbine tooth is solid even at maximum dash speed")
	game.pos=Vector2(tooth.position.x-55,game.turbine_previous_gap)
	game.vel=Vector2.RIGHT*4500
	game.hazard_stopped=false
	game.move_player_surface_step(Vector2(140,0),{}, {})
	machine_check(game.pos.x>tooth.end.x,"aligned dash passes through real turbine gap")
	game.enter_room(game.room_index(19))
	var optional_actor=null
	var defender=null
	for e in game.enemies:
		if game.security_actor(e): defender=e
		else: optional_actor=e
	if optional_actor!=null and defender!=null:
		game.pos=optional_actor.pos
		machine_check(game.objective_target()==defender.pos,"security objective identifies defender rather than optional enemy")
	for p_audio in game.audio: p_audio.stop()
	for p_audio in game.power_loops: p_audio.stop()
	await create_timer(0.1).timeout
	game.queue_free()
	await process_frame
	scene=null

func verify_boss_cues() -> void:
	var scene: PackedScene=load("res://scenes/fase_01_expandida.tscn")
	var game=scene.instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.continuous_audio=false
	game.enter_room(game.room_index(24))
	var boss=game.boss_actor()
	machine_check(game.boss_cue().layer==0 and game.boss_cue().open and game.boss_cue().control==0,"shield cue identifies laser and current opportunity")
	game.hurt(boss,450,Vector2.ZERO,true)
	machine_check(game.boss_cue().layer==1 and game.boss_cue().point==boss.pos+Vector2(0,-56),"electric cue uses actual arc destination")
	game.hurt(boss,300,Vector2.ZERO,false,"electric")
	game.update_boss_supply(2.0)
	machine_check(game.boss_cue().layer==2 and game.boss_cue().control==2 and game.boss_cue().open,"armor cue points to actual available payload")
	game.hurt(boss,550,Vector2.ZERO,false,"throw")
	var before: float=boss.hp
	game.hurt(boss,405,Vector2.ZERO,false,"dash")
	machine_check(not game.boss_cue().open and boss.hp==before and game.dash_reflects(boss),"closed core rejects dash and guide says wait")
	boss.boss_attack_mode="spread"
	game.boss_fire(boss)
	machine_check(game.boss_cue().open and game.boss_cue().window>0.99 and game.actor_hit_radius(boss,"dash")==48.0,"real fired attack opens same visible 48-unit core")
	game.hurt(boss,405,Vector2.ZERO,false,"dash")
	machine_check(boss.hp<before and boss.boss_core_impacts==1 and not game.boss_cue().open,"successful core impact closes shutters immediately")
	var after: float=boss.hp
	game.hurt(boss,405,Vector2.ZERO,false,"dash")
	machine_check(boss.hp==after,"repeating dash cannot damage a closed core")
	game.restore_checkpoint()
	machine_check(game.boss_cue().layer==0 and game.boss_actor().hp==2350.0,"checkpoint restores shield and matching guidance")
	for p in game.audio: p.stop()
	for p in game.power_loops: p.stop()
	await create_timer(0.1).timeout
	game.queue_free()
	await process_frame
	scene=null

func physical_weight_route(game,n: Dictionary) -> void:
	var target: Vector2=game.machinery.socket(n)
	var w: Dictionary=game.walls[n.load]
	var payload: Vector2=w.rect.get_center()
	if game.held_wall!=n.load and w.alive and w.flying and absf(payload.x-target.x)<80 and payload.y<target.y+12:
		drive(game,Vector2.ZERO,Vector2.RIGHT,false,false)
		return
	if not machine_grip(game,n): return
	# A real platform has an underside. Approach around its edge, then drop
	# the free load onto the top; do not try to pull it through steel.
	if game.pos.y>target.y-85:
		if absf(game.pos.x-target.x)<182:
			var side: float=-1.0 if game.pos.x<=target.x else 1.0
			drive(game,Vector2(side,0),Vector2(side,0),false,false)
		else:
			drive(game,Vector2.UP,Vector2.UP,false,false)
		return
	if absf(payload.x-target.x)<60 and payload.y>=target.y-160 and payload.y<=target.y+4:
		var grip: Vector2=game.button_center(2)
		drive(game,Vector2.ZERO,Vector2.DOWN,false,false)
		press(game,9,grip)
		release(game,9,grip)
		return
	var goal: Vector2=target+Vector2(0,-100)
	var delta: Vector2=goal-game.pos
	drive(game,(delta/80.0).limit_length(1.0),delta,false,false)

func verify_extra_discoveries() -> void:
	var scene: PackedScene=load("res://scenes/fase_01_expandida.tscn")
	var game=scene.instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.continuous_audio=false
	game.enter_room(game.room_index(10))
	game.enemies.clear()
	var circuit: Dictionary=game.secrets[2]
	var terminal: Vector2=circuit.terminal
	game.pos=terminal+Vector2(220,0)
	game.break_wall(game.walls[circuit.wall],Vector2.LEFT,4500,true)
	machine_check(game.walls[circuit.wall].alive,"auxiliary door cannot be opened by kinetic impact")
	for tick in range(120):
		if not game.walls[circuit.wall].alive: break
		var left: Vector2=game.left_center()
		if game.left_id<0: press(game,1,left)
		drag(game,1,left)
		if game.lightning_id<0: press(game,4,game.button_center(1))
		drag(game,4,game.button_center(1)+(terminal-game.laser_eye()).normalized()*58)
		game._physics_process(DT)
	machine_check(not game.walls[circuit.wall].alive,"real electric input opens auxiliary door")
	if game.lightning_id>=0: release(game,4,game.button_center(1))
	for tick in range(150):
		if game.discovered.has(circuit.id): break
		var delta: Vector2=circuit.point-game.pos
		drive(game,(delta/80.0).limit_length(1.0),delta,false,false)
		game._physics_process(DT)
	machine_check(game.discovered.has(circuit.id),"electric secret collected by flight through actual opening")
	game.enter_room(game.room_index(13))
	game.enemies.clear()
	var cache: Dictionary=game.secrets[3]
	var cover: Dictionary=game.walls[cache.wall]
	machine_check(not game.discovery_open(cache),"movable cover conceals cache")
	game.pos=cache.point-Vector2(145,0)
	for tick in range(150):
		if game.held_wall==cache.wall: break
		var delta: Vector2=cover.rect.get_center()-game.pos
		drive(game,(delta/85.0).limit_length(1.0),delta,false,false)
		if delta.length()<95:
			var grip: Vector2=game.button_center(2)
			press(game,9,grip)
			release(game,9,grip)
		game._physics_process(DT)
	for tick in range(50):
		drive(game,Vector2.UP,Vector2.UP,false,false)
		game._physics_process(DT)
	machine_check(game.discovery_open(cache) and cover.alive,"moving real held cargo reveals cache without destroying it")
	if game.sf.holding():
		var grip: Vector2=game.button_center(2)
		press(game,9,grip)
		release(game,9,grip)
	for tick in range(150):
		if game.discovered.has(cache.id): break
		var delta: Vector2=cache.point-game.pos
		drive(game,(delta/80.0).limit_length(1.0),delta,false,false)
		game._physics_process(DT)
	machine_check(game.discovered.has(cache.id),"revealed cache can be collected")
	game.enter_room(game.room_index(15))
	var overlook: Dictionary=game.secrets[4]
	game.pos=overlook.point+Vector2(0,340)
	for tick in range(120):
		if game.discovered.has(overlook.id): break
		var delta: Vector2=overlook.point-game.pos
		drive(game,(delta/80.0).limit_length(1.0),delta,false,false)
		game._physics_process(DT)
	machine_check(game.discovered.has(overlook.id),"upper alcove accessible by normal levitation")
	var chain: Dictionary=game.secrets[5]
	var support: Dictionary=game.walls[game.demolition_chain.support]
	var load_body: Dictionary=game.walls[game.demolition_chain.load]
	machine_check(support.alive and load_body.fixed and not game.discovery_open(chain),"chain starts supported with intact panels")
	var support_point: Vector2=support.rect.get_center()
	game.pos=support_point-Vector2(220,0)
	game.vel=Vector2.ZERO
	for tick in range(180):
		if not support.alive: break
		machine_fire(game,support_point,true)
		game._physics_process(DT)
	machine_check(not support.alive and load_body.flying and not load_body.fixed,"real laser cut releases gravity-driven load")
	for tick in range(240):
		if game.discovery_open(chain): break
		drive(game,Vector2.ZERO,Vector2.RIGHT,false,false)
		game._physics_process(DT)
	machine_check(game.discovery_open(chain),"falling load physically destroys both weak panels")
	for waypoint in [Vector2(chain.point.x,1850),Vector2(chain.point.x,chain.point.y)]:
		for tick in range(240):
			if game.pos.distance_to(waypoint)<20.0 or game.discovered.has(chain.id): break
			var delta: Vector2=waypoint-game.pos
			drive(game,(delta/80.0).limit_length(1.0),delta,false,false)
			game._physics_process(DT)
	machine_check(game.discovered.has(chain.id),"opened demolition compartment yields reward through actual flight")
	game.restore_checkpoint()
	machine_check(game.discovered.has(chain.id) and game.discovered.has(overlook.id),"optional discoveries persist across checkpoint")
	for p in game.audio: p.stop()
	for p in game.power_loops: p.stop()
	await create_timer(0.1).timeout
	game.queue_free()
	await process_frame
	scene=null

func verify_juice() -> void:
	var scene: PackedScene=load("res://scenes/fase_01_expandida.tscn")
	var game=scene.instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.continuous_audio=false
	var voices: Array[int]=[0,1,1,1,-1,-1]
	machine_check(game.juice_voice_slot(voices,0)==-1 and game.juice_voice_slot(voices,3)==4,"routine audio cannot occupy reserved warning voices")
	voices.assign([1,1,1,1,2,3])
	machine_check(game.juice_voice_slot(voices,3)==0,"priority warning can replace routine effect at saturation")
	machine_check(game.juice_sounds.size()==4 and game.juice_sounds[3].data.size()>0,"four distinct procedural sound layers generated")
	var p: Vector2=game.pos
	var hp: float=game.health
	var walls_before: int=game.walls.size()
	seed(712)
	var expected: int=randi()
	seed(712)
	for i in range(3): game.juice_event(p+Vector2(i*20,0),Vector2.RIGHT,"dash",0.4,20,0,true)
	machine_check(randi()==expected,"presentation events do not consume gameplay RNG")
	machine_check(game.juice_chain==3 and game.juice_events[-1].tier==2,"third nearby destruction receives chain-level visual")
	machine_check(game.pos==p and game.health==hp and game.walls.size()==walls_before,"juice never alters player or geometry state")
	for i in range(40): game.juice_event(p,Vector2.UP,"laser",0.8,30,2,false)
	machine_check(game.juice_events.size()<=game.JUICE_LIMIT and game.juice_recoil.length()<=18.001,"bounded effect and camera budgets")
	game.tick_juice(1.0)
	machine_check(game.juice_events.is_empty() and game.juice_chain==0 and game.juice_duck==0,"visual events and audio duck expire")
	game.juice_event(p,Vector2.UP,"monument",1.0,180,2,false)
	game.restore_checkpoint()
	machine_check(game.juice_events.is_empty() and game.juice_recoil==Vector2.ZERO,"checkpoint clears presentation effects")
	for p_audio in game.audio: p_audio.stop()
	for p_audio in game.power_loops: p_audio.stop()
	await create_timer(0.1).timeout
	game.queue_free()
	await process_frame
	scene=null

func verify_final_polish() -> void:
	var scene: PackedScene=load("res://scenes/fase_01_expandida.tscn")
	var game=scene.instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.continuous_audio=false
	# Broad phase must never discard a solver hit, including tangent and
	# pre-existing overlap cases. Isolated deterministic grid, no RNG.
	var rejected: int=0
	var false_negative: int=0
	var r:=Rect2(100,100,48,70)
	for x in range(30,211,7):
		for y in range(30,231,9):
			for motion in [Vector2(9,0),Vector2(-9,0),Vector2(0,9),Vector2(0,-9),Vector2(300,20),Vector2(-300,-20)]:
				var start:=Vector2(x,y)
				if not game.swept_wall_candidate(start,motion,r):
					rejected+=1
					if game.player_wall_hit(start,motion,r).x<=1.0: false_negative+=1
	machine_check(false_negative==0 and rejected>1000,"conservative broad phase discards distant geometry without losing swept hits")
	var far_point:=Vector2(game.world_size.x-200,1900)
	machine_check(game.juice_wedge(far_point,far_point-Vector2(12,0),Vector2.RIGHT,0.001).is_empty(),"invisible subpixel wedges never reach triangulation")
	machine_check(game.juice_wedge(far_point,far_point-Vector2(20,0),Vector2.RIGHT,0.5).size()==3,"visible distant wedges retain valid geometry")
	var view: Rect2=game.render_world_bounds()
	machine_check(view.size.x<game.world_size.x*0.1 and view.has_point(game.pos),"render bounds are local and include player")
	game.enter_room(game.room_index(1))
	machine_check(game.scan_duration()==0.55,"first precision reader minimizes waiting")
	game.scan_index=1
	machine_check(game.scan_duration()==0.75,"moving reader still requires controlled flight")
	game.enter_room(game.room_index(23))
	game.pos=game.battery_muzzle(0)-Vector2(200,0)
	game.cam=(game.pos-game.PRESENTATION_REF*0.5).clamp(Vector2.ZERO,(game.world_size-game.PRESENTATION_REF).max(Vector2.ZERO))
	game.battery_recover=0.0
	game.update_missile_corridor(DT)
	machine_check(game.battery_windup>0.0 and game.bullets.is_empty(),"late battery warns before first shot")
	var locked: Vector2=game.battery_aim
	game.pos+=Vector2(0,60)
	game.update_missile_corridor(0.8)
	machine_check(game.bullets.size()==1 and game.battery_side==1 and game.bullets[0].vel.normalized().dot(locked)>0.999,"late battery fires locked aim and alternates emitter")
	game.walls[game.relays[0]].alive=false
	game.walls[game.relays[2]].alive=false
	machine_check(not game.battery_powered(0) and game.battery_powered(1),"relay destruction independently disables real emitter")
	game.walls[game.relays[1]].alive=false
	game.update_missile_corridor(3.0)
	machine_check(game.battery_windup==0.0 and game.bullets.size()==1,"power cut stops late battery without removing projectile")
	var before: Vector2=game.pos
	for i in range(12): game.landmark_event(before,"victory")
	machine_check(game.landmark_events.size()==6 and game.pos==before,"bounded cinematic events preserve control and position")
	game.restore_checkpoint()
	machine_check(game.landmark_events.is_empty() and game.battery_side==0 and game.battery_powered(0),"checkpoint restores battery and clears presentation")
	for voice in game.audio: voice.stop()
	for voice in game.power_loops: voice.stop()
	await create_timer(0.1).timeout
	game.queue_free()
	await process_frame
	scene=null
