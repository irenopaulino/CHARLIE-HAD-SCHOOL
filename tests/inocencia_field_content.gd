extends SceneTree

var failures: int=0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool,label: String) -> void:
	if ok: print("OK: ",label)
	else:
		failures+=1
		printerr("FAIL: ",label)

func fixture(game,p: Vector2) -> void:
	game.pos=p
	game.vel=Vector2.ZERO
	game.cam=(p-game.PRESENTATION_REF*0.5).clamp(Vector2.ZERO,(game.world_size-game.PRESENTATION_REF).max(Vector2.ZERO))
	game.stream(game.chunk_index(p.x))
	game.act=game.zone(p.x)
	game.flight_camera.reset()
	game.update_camera(0.0)
	game.player_before_tick=p

func find_site(game,kind: String) -> int:
	for i in range(game.FIELD_SITES.size()):
		if game.FIELD_SITES[i][1]==kind: return i
	return -1

func prepare(game,kind: String) -> Dictionary:
	var i: int=find_site(game,kind)
	fixture(game,game.field_origin(i))
	game.begin_field(i)
	return game.operations[game.field_key(i)]

func cut(game,key: String) -> void:
	game.break_wall(game.marks[key],Vector2.RIGHT,1000.0,false)

func run() -> void:
	var scene: PackedScene=load("res://tests/fixtures/inocencia_exploratoria.tscn")
	var game=scene.instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.continuous_audio=false
	var sectors: Array=[0,0,0,0,0,0,0,0]
	var types: Dictionary={}
	for spec in game.FIELD_SITES:
		types[spec[1]]=int(types.get(spec[1],0))+1
		if spec[1]=="horde":
			var z: int=game.zone(float(spec[0]))
			sectors[z]+=1
	check(sectors==[0,3,3,3,3,3,3,3],"three authored hordes per hostile sector")
	check(game.FIELD_SITES.size()==84,"84 authored field sites, distinct from verified outcomes")
	var i: int=find_site(game,"horde")
	fixture(game,Vector2(float(game.FIELD_SITES[i][0]),2000.0))
	game.begin_field(i)
	var key: String=game.field_key(i)
	var op: Dictionary=game.operations[key]
	check(op.roles.size()>=5 and op.result=="active","first horde spawns live actors")
	var seen: int=0
	var maximum: int=0
	for tick in range(150):
		var alive: int=0
		for e in game.enemies:
			if e.alive and game.field_actor_index(e.role)==i:
				alive+=1
				game.hurt(e,e.hp+5.0,Vector2.ZERO,false,"dash")
		maximum=maxi(maximum,alive)
		game.update_horde(op,0.7)
		seen=maxi(seen,int(op.wave)+1)
		if op.result=="resolved": break
	check(op.result=="resolved" and op.dead.size()==20 and seen==2,"horde completes only after two full finite waves")
	check(maximum<=game.HORDE_MAX_ALIVE,"horde respects simultaneous actor cap")
	game.save_checkpoint()
	fixture(game,Vector2(48125.0,2000.0))
	fixture(game,Vector2(float(game.FIELD_SITES[i][0]),2000.0))
	game.begin_field(i)
	check(game.operations[key].result=="resolved" and game.operations[key].roles.size()==20,"resolved horde never respawns on return")
	game.restore_checkpoint()
	check(game.operations[key].result=="resolved","horde result survives checkpoint")
	var balance: Dictionary=prepare(game,"balance")
	key=game.field_key(int(balance.index))
	check(game.mark_alive(key+"_gate"),"counterweight starts closed")
	cut(game,key+"_weight0")
	game.update_field_puzzle(key,balance,2.0)
	check(game.mark_alive(key+"_gate"),"equal counterweights are not a solution")
	cut(game,key+"_weight1")
	game.update_field_puzzle(key,balance,2.0)
	check(not game.mark_alive(key+"_gate"),"greater counterweight opens gate")
	game.pos=Vector2(balance.origin)+Vector2(620,0)
	game.update_field_puzzle(key,balance,0.1)
	check(balance.result=="resolved","counterweight route completion")
	var flow: Dictionary=prepare(game,"flow")
	key=game.field_key(int(flow.index))
	cut(game,key+"_valve1")
	cut(game,key+"_valve2")
	for tick in range(600): game.update_field_puzzle(key,flow,1.0/60.0)
	check(game.mark_alive(key+"_gate"),"open feed prevents hydraulic solution")
	cut(game,key+"_valve0")
	for tick in range(1200): game.update_field_puzzle(key,flow,1.0/60.0)
	check(not game.mark_alive(key+"_gate"),"isolated feed plus drain opens hydraulic gate")
	game.pos=Vector2(flow.origin)+Vector2(625,0)
	game.update_field_puzzle(key,flow,0.1)
	check(flow.result=="resolved","hydraulic route completion")
	var circuit: Dictionary=prepare(game,"circuit")
	key=game.field_key(int(circuit.index))
	check(game.mark_alive(key+"_gate"),"overloaded circuit begins closed")
	cut(game,key+"_link0")
	game.update_field_puzzle(key,circuit,0.1)
	check(not game.mark_alive(key+"_gate") and circuit.on[1] and circuit.on[2],"load shedding retains two required systems")
	game.pos=Vector2(circuit.origin)+Vector2(610,0)
	game.update_field_puzzle(key,circuit,0.1)
	check(circuit.result=="resolved","circuit route completion")
	var trace: Dictionary=prepare(game,"trace")
	key=game.field_key(int(trace.index))
	game.pos=game.field_trace_point(trace,0)
	game.update_fields(0.1)
	check(trace.result=="active","one evidence point is insufficient")
	game.pos=game.field_trace_point(trace,1)
	game.update_fields(0.1)
	check(trace.result=="resolved","two distinct pieces of evidence complete exploration")
	check(game.loaded.size()<=4,"streamed collision window retained")
	game.queue_free()
	await process_frame
	quit(failures)
