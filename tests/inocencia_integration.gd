extends SceneTree
# Fixture integration: actual scene and physical data, not a human playthrough.
var failures: int=0
func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	if ok: print("OK: ",label)
	else:
		failures+=1
		printerr("FAIL: ",label)

func fixture(game,x: float) -> void:
	game.pos=game.point(x)
	game.vel=Vector2.ZERO
	game.cam=(game.pos-game.PRESENTATION_REF*0.5).clamp(Vector2.ZERO,(game.world_size-game.PRESENTATION_REF).max(Vector2.ZERO))
	game.stream(game.chunk_index(x))
	game.act=game.zone(x)

func run() -> void:
	var scene: PackedScene=load("res://scenes/fase_01_inocencia.tscn")
	var game=scene.instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.continuous_audio=false
	check(game.world_size.x==675000.0,"exact world width")
	check(game.BOUNDS==[0,33750,101250,202500,303750,405000,506250,607500,675000],"exact sector boundaries")
	check(game.pos.x<4000.0 and game.act==0,"starts inside Charlie's house")
	check(game.get_actor("watcher")!=null,"noncombat surveillance machine exists")
	check(game.completed_missions.is_empty(),"new game begins with no completed operation")
	game.pos=game.home_trace_point()
	game.update_missions(0.5)
	check(game.completed_missions.has(0),"house investigation requires observation")
	check(game.CUES.size()==40 and game.SECRET_X.size()==8,"authored event/secret definitions; not completion count")
	check(game.loaded.size()<=4 and game.instant_dash_speed==4500.0,"bounded active chunks and original dash speed")
	check(game.has_method("sd_execute") and game.has_method("update_electric") and game.has_method("queue_laser_burst"),"power interfaces retained")
	var w: Dictionary=game.marks["secret_cover_0"]
	game.break_wall(w,Vector2.RIGHT,1000.0,false)
	fixture(game,75000.0)
	check(game.loaded.size()<=4 and game.walls.size()<180,"streaming bounds")
	fixture(game,1000.0)
	check(not game.marks["secret_cover_0"].alive,"destruction survives unloading/reloading")
	game.save_checkpoint()
	game.marks["secret_cover_0"].alive=true
	game.restore_checkpoint()
	check(not game.marks["secret_cover_0"].alive,"checkpoint preserves destruction")
	check(game.completed_missions.has(0),"checkpoint retains completed house operation")
	fixture(game,76050.0)
	var signal_data: Dictionary=game.mechanisms["signal"]
	for j in range(2):
		game.pos=game.signal_point(signal_data,j)
		game.update_signal(signal_data)
	game.pos=signal_data.target
	game.update_signal(signal_data)
	check(signal_data.done,"triangulation records two observations and convergence")
	game.update_missions(1.0/60.0)
	check(game.completed_missions.has(1),"neighborhood operation requires signal deduction")
	for spec in [[172650.0,"water1"],[453650.0,"water2"]]:
		fixture(game,float(spec[0]))
		var id: String=str(spec[1])
		var water: Dictionary=game.mechanisms[id]
		for j in range(3):
			game.break_wall(game.marks[id+"_valve_%d"%j],Vector2.RIGHT,1000.0,false)
		for tick in range(1200): game.update_water(id,water,1.0/60.0)
		check(water.done and not game.marks[id+"_door"].alive,"hydraulic network drains and opens "+id)
		game.update_missions(1.0/60.0)
	check(game.completed_missions.has(5),"depths operation requires stable reservoir levels")
	fixture(game,374650.0)
	var power: Dictionary=game.mechanisms["power"]
	game.break_wall(game.marks["power_0"],Vector2.RIGHT,1000.0,false)
	game.update_power_grid(power)
	check(power.done and power.stable and not game.marks["power_door"].alive,"correct load shedding keeps lift and cooling")
	game.update_missions(1.0/60.0)
	check(not game.completed_missions.has(4),"factory not completed by cutting circuit alone")
	game.pos=Vector2(power.p)+Vector2(1400,0)
	game.update_missions(1.0/60.0)
	check(game.completed_missions.has(4),"factory operation ends at opened service exit")
	fixture(game,533650.0)
	var records: Dictionary=game.mechanisms["records"]
	for j in [0,1,2,2,0,1]:
		game.pos=Vector2(records.p)+Vector2(0,700.0)
		game.update_records(records)
		game.pos=game.record_point(records,j)
		game.update_records(records)
	check(records.done,"chronological evidence produces deduction")
	game.update_missions(1.0/60.0)
	check(not game.completed_missions.has(6),"complex requires defeat of Carcereiro as well as records")
	fixture(game,207650.0)
	game.start_train()
	var before: float=game.train_x
	var before_wall: float=game.train_parts[0].rect.position.x
	game.update_train(0.1)
	check(game.train_x>before and game.train_parts[0].rect.position.x>before_wall,"train has moving collision geometry")
	for spec in [[192650.0,"spider",14],[287650.0,"rail",19],[596650.0,"jailer",34]]:
		fixture(game,float(spec[0]))
		game.activate(int(spec[2]))
		var machine=game.get_actor("machine_"+str(spec[1]))
		check(machine!=null,"miniboss instantiated "+str(spec[1]))
		if machine!=null:
			var part: String=game.boss_state[str(spec[1])].parts[0]
			var actor=game.get_actor(part)
			check(actor!=null,"part exists")
			if actor!=null:
				game.hurt(actor,actor.hp+1.0,Vector2.ZERO,false,"dash")
				check(game.components[part].destroyed,"component state changes on destruction")
			game.hurt(machine,machine.hp+1.0,Vector2.ZERO,false,"dash")
			game.update_machines(1.0/60.0)
			check(game.boss_state[str(spec[1])].dead,"defeat registered "+str(spec[1]))
			game.update_missions(1.0/60.0)
	check(game.completed_missions.has(2) and game.completed_missions.has(3) and game.completed_missions.has(6),"three distinct miniboss operation results")
	fixture(game,630650.0)
	game.start_boss()
	var boss=game.get_actor("machine_colossus")
	check(boss!=null and game.boss_state["colossus"].parts.size()>=4,"Colossus separate chassis and components")
	if boss!=null:
		game.hurt(boss,boss.hp+1.0,Vector2.ZERO,false,"dash")
		game.update_machines(1.0/60.0)
		check(game.boss_won,"Colossus defeat unlocks story")
		fixture(game,669650.0)
		game.advance_stage(1.0/60.0)
		check(game.record_read,"final record interaction")
		game.pos=game.exit_marker()
		game.advance_stage(1.0/60.0)
		check(game.finished and game.completed_missions.size()==8,"chapter completion requires eight operation outcomes")
		game.finished=false
		game.completed_missions.erase(1)
		game.mechanisms["signal"].done=false
		game.advance_stage(1.0/60.0)
		check(not game.finished,"exit alone cannot bypass an unfinished operation")
	game.queue_free()
	await process_frame
	quit(failures)
