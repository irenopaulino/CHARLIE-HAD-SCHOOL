extends "res://tests/phase_integration.gd"
# Isolated real-input railway clearance regression. Fixture positioning is
# only the setup, not a substitute for the full campaign's traversal.
func run() -> void:
	var scene: PackedScene=load("res://tests/fixtures/inocencia_exploratoria.tscn")
	var game=scene.instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.continuous_audio=false
	var site: int=-1
	for i in range(game.FIELD_SITES.size()):
		if game.zone(float(game.FIELD_SITES[i][0]))==3 and game.FIELD_SITES[i][1]=="circuit":
			site=i
			break
	if site<0:
		failures+=1
		printerr("FAIL: railway circuit absent")
	else:
		var x: float=float(game.FIELD_SITES[site][0])
		game.pos=game.point(x-650.0)
		game.act=3
		game.stream(game.chunk_index(game.pos.x),true)
		game.flight_camera.reset()
		game.update_camera(0.0)
		var key: String=game.field_key(site)
		var clear: bool=true
		for suffix in ["_link0","_link1","_link2","_gate","_emergency"]:
			var r: Rect2=game.marks[key+suffix].rect
			if r.end.y>=game.flight_y(r.get_center().x)-120.0: clear=false
		if clear:
			print("OK: auxiliary switchgear leaves main rail flight lane clear")
		else:
			failures+=1
			printerr("FAIL: switchgear obstructs main lane")
		for tick in range(900):
			if game.pos.x>x+600.0: break
			var target: Vector2=game.point(minf(x+750.0,game.pos.x+380.0))
			var delta: Vector2=target-game.pos
			drive(game,(delta/90.0).limit_length(1.0),delta,false,false)
			game._physics_process(DT)
			if tick%120==0: await process_frame
		if game.pos.x<=x+600.0:
			failures+=1
			printerr("FAIL: real flight across railway switchgear pos=",game.pos)
		else:
			print("OK: real flight crosses railway switchgear without opening puzzle")
		if not game.mark_alive(key+"_gate"):
			failures+=1
			printerr("FAIL: optional railway gate was bypassed by changing its state")
	game.queue_free()
	await process_frame
	quit(failures)
