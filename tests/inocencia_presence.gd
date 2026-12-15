extends SceneTree
# Regression for the empty-world failure: exercise the campaign director and
# assert visible, live, persistent participants rather than counting cue rows.
var failures: int=0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool,label: String) -> void:
	if ok: print("OK: ",label)
	else:
		failures+=1
		printerr("FAIL: ",label)

func fixture(game,x: float,y: float) -> void:
	game.pos=Vector2(x,y)
	game.vel=Vector2.RIGHT*4500.0
	game.cam=(game.pos-game.PRESENTATION_REF*0.5).clamp(Vector2.ZERO,(game.world_size-game.PRESENTATION_REF).max(Vector2.ZERO))
	game.stream(game.chunk_index(x))
	game.act=game.zone(x)
	game.flight_camera.reset()
	game.update_camera(0.0)
	game.player_before_tick=game.pos-Vector2(90.0,0.0)

func visible_actor(game,e) -> bool:
	return e!=null and e.alive and Rect2(game.presentation_origin(),game.presentation_visible_size()).has_point(e.pos) and e.pos.distance_to(game.pos)<900.0

func run() -> void:
	var scene: PackedScene=load("res://tests/fixtures/inocencia_exploratoria.tscn")
	var game=scene.instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.continuous_audio=false
	check(visible_actor(game,game.get_actor("watcher")),"opening surveillance machine is within camera reach")
	# Approach the scout, then cross a high-altitude route that used to
	# leave every actor at ground level and consume empty events.
	fixture(game,12225.0,2200.0)
	game.advance_stage(1.0/60.0)
	var op: Dictionary=game.operations.get("route_0",{})
	check(not op.is_empty() and visible_actor(game,game.get_actor(str(op.get("primary","")))),"airborne route operation has a real visible actor")
	var e=game.get_actor(str(op.get("primary","")))
	if e!=null:
		game.hurt(e,e.hp+1.0,Vector2.ZERO,false,"laser")
		check(op.result=="interrupted","intervention records operation outcome")
	fixture(game,45625.0,2300.0)
	fixture(game,12225.0,2200.0)
	game.advance_stage(1.0/60.0)
	check(game.get_actor(str(op.get("primary","")))==null,"destroyed operation cannot respawn")
	# A pass high over a puzzle does not mark it as encountered.
	fixture(game,91625.0,600.0)
	game.advance_stage(1.0/60.0)
	check(not game.seen_events.has(13),"offscreen hydraulic encounter not consumed")
	var p: Vector2=game.event_at(13)
	fixture(game,p.x,p.y)
	game.advance_stage(1.0/60.0)
	check(game.seen_events.has(13),"hydraulic encounter triggers on actual approach")
	# Sample live operations across every sector and preserve all core powers.
	for index in [4,10,15,21,28,33,37]:
		var spec: Array=game.ROUTE_OPERATIONS[index]
		var x: float=float(spec[0])
		var lane: Vector2=game.point(x,-230.0)
		fixture(game,x,lane.y)
		game.advance_stage(1.0/60.0)
		var data: Dictionary=game.operations.get("route_%d"%index,{})
		check(not data.is_empty() and visible_actor(game,game.get_actor(str(data.get("primary","")))),"visible physical participant at "+str(game.NAMES[game.act])+" / "+str(spec[1]))
	check(game.loaded.size()<=4,"activity stays within streamed window")
	# Train encounters are separated by travel, not all consumed at spawn.
	var train_point: Vector2=game.event_at(15)
	fixture(game,train_point.x,train_point.y)
	game.advance_stage(1.0/60.0)
	check(game.train_started and not game.seen_events.has(16) and not game.seen_events.has(18),"train starts before later battles")
	game.queue_free()
	await process_frame
	quit(failures)
