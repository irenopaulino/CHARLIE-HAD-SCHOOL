extends "res://tests/phase_integration.gd"
# Gate logic and new active scene acceptance fixtures, not a human playthrough.
func run() -> void:
	var scene: PackedScene=load("res://scenes/fase_01_inocencia.tscn")
	var game=scene.instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.continuous_audio=false
	check(game.world_size.x==15400.0,"expanded side-scrolling route")
	check(game.BOUNDS.size()==9,"eight contiguous acts")
	for i in range(8):
		var height: float=game.FLOOR_Y-game.ceiling_at(i)
		check(height>=320.0 and height<=590.0,"varied flight band %d"%i)
		var idx: int=game.named_index("ceiling_%d"%i)
		check(idx>=0 and game.walls[idx].fixed and game.walls[idx].rect.end.y==game.ceiling_at(i),"physical roof %d"%i)
		if i in [2,4,6]:
			check(game.puzzle_point(i,1).y-38.0>game.ceiling_at(i),"puzzle accessible below roof")
	for i in range(7):
		check(game.gate_closed("front_%d"%i),"closed forward gate %d"%i)
	# Actual movement exits window, no following surveillance or fetch objective.
	for tick in range(180):
		if game.encounter_started: break
		drive(game,Vector2.RIGHT,Vector2.RIGHT,false,false)
		game._physics_process(DT)
	check(game.encounter_started and game.active_enemies()>0,"opening encounter triggers by actual input")
	check(game.gate_closed("front_0"),"cannot leave before fight")
	# Fixtures verify gates, puzzles, waves and checkpoints independently.
	for e in game.enemies:
		game.hurt(e,e.hp+10000.0,Vector2.ZERO,false,"generic")
	game.advance_stage(DT)
	check(not game.gate_closed("front_0"),"victory opens passage")
	game.pos=Vector2(game.BOUNDS[1]+65,765)
	game.advance_stage(DT)
	check(game.act==1 and not game.gate_closed("rear_1") and not game.encounter_started,"room has an approach before arena")
	game.pos=Vector2(game.room_left(1)+360,765)
	game.player_before_tick=game.pos
	game.advance_stage(DT)
	check(game.encounter_started and game.gate_closed("rear_1") and game.active_enemies()>0,"arena locks when combat begins")
	game.enter_room(2)
	game.pos=game.puzzle_point(2,1)
	game.player_before_tick=game.pos
	check(game.gate_closed("front_2"),"counterweight locks route")
	for j in [0,1]:
		game.break_wall(game.walls[game.named_index("weight_%d"%j)],Vector2.RIGHT,1000,false)
	game.advance_stage(DT)
	check(not game.gate_closed("front_2"),"physical counterweight solution opens route")
	game.enter_room(4)
	game.break_wall(game.walls[game.named_index("circuit_0")],Vector2.RIGHT,1000,false)
	game.advance_stage(DT)
	check(not game.gate_closed("front_4"),"correct circuit choice opens route")
	game.enter_room(6)
	check(game.relay_on==[true,false,true],"linked circuit begins unsolved")
	game.pos=game.puzzle_point(6,1)
	game.player_before_tick=game.pos
	game.advance_stage(DT)
	check(game.relay_on==[false,true,false] and not game.encounter_started,"middle relay flips all three; no automatic solution")
	game.advance_stage(DT)
	check(game.relay_on==[false,true,false],"holding contact does not repeatedly toggle")
	for j in [0,2]:
		game.pos=game.puzzle_point(6,j)
		game.player_before_tick=game.pos
		game.advance_stage(DT)
	check(game.relay_on.count(true)==3 and game.encounter_started and game.gate_closed("front_6"),"linked circuit unlocks final defense")
	game.enter_room(3)
	var hazard: Rect2=game.traversal_hazards()[0]
	game.pos=Vector2(hazard.get_center().x,hazard.position.y-100)
	game.player_before_tick=game.pos
	var before: float=game.health
	game.update_traversal(DT)
	check(game.health==before,"flight above rail avoids contact")
	game.pos=hazard.get_center()
	game.player_before_tick=game.pos
	game.update_traversal(DT)
	check(game.health<before,"energized rail has actual damage")
	game.queue_free()
	await process_frame
	quit(failures)
