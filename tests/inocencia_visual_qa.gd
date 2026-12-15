extends SceneTree
# Rendered fixture captures are not a human playthrough or art approval.
var failures: int=0
func _initialize() -> void:
	call_deferred("run")

func shot(game,filename: String) -> void:
	game.flight_camera.reset()
	game.update_camera(0.0)
	game.prepare_player_art()
	game.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var img: Image=root.get_texture().get_image()
	if img==null or img.is_empty():
		failures+=1
		printerr("FAIL: empty viewport ",filename)
		return
	var colors: Dictionary={}
	for j in range(12):
		for i in range(20):
			var x: int=clampi(roundi((float(i)+0.5)*img.get_width()/20.0),0,img.get_width()-1)
			var y: int=clampi(roundi((float(j)+0.5)*img.get_height()/12.0),0,img.get_height()-1)
			var c: Color=img.get_pixel(x,y)
			colors[Vector3i(int(c.r*15),int(c.g*15),int(c.b*15))]=true
	if colors.size()<8:
		failures+=1
		printerr("FAIL: nearly uniform viewport ",filename)
	if img.save_png("res://qa-captures/"+filename+".png")!=OK:
		failures+=1
		printerr("FAIL: capture write ",filename)
	else:
		print("OK: viewport ",filename," ",img.get_size()," sampled colors=",colors.size())

func run() -> void:
	root.size=Vector2i(1152,648)
	var scene: PackedScene=load("res://scenes/fase_01_inocencia.tscn")
	var game=scene.instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.continuous_audio=false
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://qa-captures"))
	await shot(game,"00_quarto")
	for sector in range(8):
		var x: float=lerpf(float(game.BOUNDS[sector]),float(game.BOUNDS[sector+1]),0.47)
		game.stream(game.chunk_index(x))
		game.act=sector
		game.pos=game.point(x)
		game.vel=Vector2.ZERO
		game.laser=false
		game.lightning=false
		await shot(game,"%02d_%s_voo"%[sector+1,game.NAMES[sector]])
		# Ground sample uses the actual floor slab and seeks a clear position.
		for j in range(10):
			var q: float=x+float(j)*95.0
			var p:=Vector2(q,game.solid_ground_at(q)-game.PLAYER_R-8.0)
			if game.spawn_clear(p,game.PLAYER_R):
				game.pos=p
				break
		await shot(game,"%02d_%s_solo"%[sector+1,game.NAMES[sector]])
		if sector==2 or sector==6:
			game.pos=game.point(x)
			game.laser=true
			game.lightning=true
			game.beam_end=game.pos+Vector2(350,-45)
			game.arcs.clear()
			game.arcs.append(game.pos+Vector2(160,90))
			await shot(game,"%02d_%s_luz"%[sector+1,game.NAMES[sector]])
			game.laser=false
			game.lightning=false
			game.arcs.clear()
	game.queue_free()
	await process_frame
	quit(failures)
