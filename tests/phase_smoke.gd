extends SceneTree

var failures: int = 0

func check(ok: bool, description: String) -> void:
	if ok: print("OK: ", description)
	else:
		failures += 1
		printerr("FAIL: ", description)

func _initialize() -> void:
	call_deferred("run")

func eliminate(game, group: int) -> void:
	for e in game.enemies:
		if not e.alive or e.encounter != group: continue
		# Stage-machine fixture uses the valid channel for each authored specialist.
		if e.role=="colossus" and e.boss_layer>=0:
			for channel in ["laser","electric","throw","dash"]:
				game.hurt(e,99999.0,Vector2.ZERO,false,channel)
			continue
		if e.role == "ram_guard": game.hurt(e,e.seal_hp+1.0,Vector2.ZERO,true)
		var source: String = {"armored":"electric","kinetic":"dash","ram_guard":"throw"}.get(e.role,"generic")
		game.hurt(e,e.hp+1.0,Vector2.ZERO,e.role=="magnetic",source)

func complete_arena(game, group: int) -> void:
	for i in range(3):
		check(game.remaining(group) > 0, "finite authored wave %d/%d" % [group, i])
		eliminate(game, group)
		game.advance_stage(1.3)

func run() -> void:
	var scene: PackedScene = load("res://scenes/fase_01.tscn")
	var game = scene.instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	check(game.stage == 0 and game.remaining(0) == 4 and game.health == 100.0, "intro")
	check(game.world_size == Vector2(11000, 2400), "campaign bounds")
	check(game.gate_closed("a_out") and not game.gate_closed("a_in"), "initial gates")
	var gate: Dictionary = game.walls[game.gates["a_out"]]
	game.break_wall(gate, Vector2.RIGHT, 1800.0)
	check(gate.alive and gate.fixed, "structural gate cannot break")
	game.pos = Vector2(1420, 500)
	game.advance_stage(0.016)
	check(game.stage == 1 and game.gate_closed("a_in"), "arena activation")
	game.hurt(game.enemies[-1], 9999.0)
	game.damage_player(100.0)
	check(game.health == 0.0 and game.death_timer >= 0.0 and game.deaths == 1, "lethal damage")
	game.restore_checkpoint()
	check(game.stage == 1 and game.remaining(1) == 8 and game.health == 100.0 and game.deaths == 1, "checkpoint restores wave and retains death count")
	complete_arena(game, 1)
	check(game.stage == 2 and not game.gate_closed("a_out") and game.remaining(2) == 0, "arena one opens descent")
	game.check_precision_hazards(Vector2(4440, 1090), Vector2(4440, 1190))
	check(game.health == 100.0, "safe precision gap")
	game.check_precision_hazards(Vector2(4100, 1090), Vector2(4100, 1190))
	check(game.health == 0.0, "hazard catches high-speed swept crossing")
	game.restore_checkpoint()
	game.pos = Vector2(4820, 1800)
	game.advance_stage(0.016)
	check(game.stage == 3 and game.gate_closed("b_in"), "bunker arena")
	eliminate(game, 3)
	game.advance_stage(1.3)
	var armor = null
	for e in game.enemies:
		if e.alive and e.role == "armored": armor = e
	check(armor != null, "one specialized blindado")
	if armor != null:
		check(armor.hp == 780.0, "armored resistance")
		game.hurt(armor, 405.0)
		check(armor.alive, "first maximum impact survives")
		check(game.electric_damage(armor, 3.0) >= armor.hp, "electric short is instant")
		game.hurt(armor, game.electric_damage(armor, 3.0),Vector2.ZERO,false,"electric")
		check(not armor.alive, "electric defeat")
	eliminate(game, 3)
	game.advance_stage(1.3)
	eliminate(game, 3)
	game.advance_stage(1.3)
	check(game.stage == 4 and not game.gate_closed("b_out"), "second arena opens puzzle")
	check(game.relays_remaining() == 2 and game.gate_closed("puzzle"), "two relays")
	game.pos = Vector2(6950, 1599)
	game.aim = Vector2.RIGHT
	game.facing = 1.0
	game.lightning = true
	var relay: Dictionary = game.walls[game.relays[0]]
	var relay_before: float = relay.hp
	game.update_weapons(0.1)
	check(relay.hp < relay_before, "relay accepts aimed electric current")
	game.update_weapons(2.0)
	game.lightning = false
	check(not relay.alive, "electric relay destruction")
	game.advance_stage(0.016)
	check(game.gate_closed("puzzle"), "one relay insufficient")
	game.break_wall(game.walls[game.relays[1]], Vector2.RIGHT, 1800.0)
	game.advance_stage(0.016)
	check(game.gate_closed("puzzle") and not game.walls[game.gates["puzzle"]].fixed, "two relays unlock thermal door")
	var thermal: Dictionary = game.walls[game.gates["puzzle"]]
	game.break_wall(thermal, Vector2.RIGHT, 1800.0)
	check(thermal.alive, "kinetic impact cannot break thermal door")
	game.pos = Vector2(7500, 1810)
	game.aim = Vector2.RIGHT
	game.facing = 1.0
	game.laser = true
	game.update_weapons(2.0)
	game.laser = false
	game.advance_stage(0.016)
	check(not game.gate_closed("puzzle"), "laser melts thermal door")
	game.restore_checkpoint()
	check(game.stage == 4 and game.relays_remaining() == 0 and not game.gate_closed("puzzle"), "puzzle progress persists across checkpoint")
	game.pos = Vector2(8180, 1810)
	game.advance_stage(0.016)
	check(game.stage == 5 and game.remaining(5) == 5 and game.gate_closed("boss_in"), "boss and escorts")
	var boss = null
	for e in game.enemies:
		if e.alive and e.role == "colossus": boss = e
	check(boss != null, "colossus exists")
	if boss != null:
		check(not game.can_grab_target(boss) and boss.radius == 180.0, "colossus cannot be trivially grabbed")
		check(boss.boss_layer==0 and boss.hp==2350.0 and game.dash_reflects(boss),"boss starts protected by magnetic layer")
		boss.boss_attack_mode = "lane"
		boss.boss_lane_y = 1650.0
		boss.attack_windup = 0.4
		boss.attack = 0.2
		for layer in range(4):
			var channels: Array=["laser","electric","throw","dash"]
			var required: String=channels[layer]
			var before_hp: float=boss.hp
			for wrong in ["laser","electric","throw","smash","dash","generic"]:
				if wrong==required or (layer==2 and wrong=="smash"): continue
				game.hurt(boss,99999.0,Vector2.ZERO,false,wrong)
			check(boss.hp==before_hp and boss.boss_layer==layer,"boss wrong channels cannot skip layer %d"%layer)
			game.hurt(boss,99999.0,Vector2.ZERO,false,required)
			if layer<3: check(boss.alive and boss.boss_layer==layer+1 and boss.hp<before_hp,"boss correct channel advances one layer %d"%layer)
			if layer<3: check(boss.boss_attack_mode=="lane" and is_equal_approx(boss.attack_windup,0.4) and is_equal_approx(boss.attack,0.2) and is_equal_approx(boss.boss_lane_y,1650.0),"boss layer break preserves pending attack and recovery %d"%layer)
		check(not boss.alive,"all four layers required for boss victory")
		game.restore_checkpoint()
		boss=game.boss_actor()
		check(boss!=null and boss.boss_layer==0 and boss.hp==2350.0,"boss checkpoint restores defense and life")
		boss.boss_attack_mode="lane"
		boss.attack_windup=0.4
		boss.hit_pause=0.05
		game.update_enemies(1.0/60.0)
		check(boss.boss_attack_mode=="lane" and is_equal_approx(boss.attack_windup,0.4),"boss impact pause preserves locked telegraph")
		boss.stun=0.2
		game.update_enemies(1.0/60.0)
		check(boss.boss_attack_mode=="" and boss.attack_windup==0.0,"boss genuine stun still interrupts attack")
		game.restore_checkpoint()
		boss=game.boss_actor()
		game.hurt(boss,99999.0,Vector2.ZERO,true)
		game.hurt(boss,99999.0,Vector2.ZERO,false,"electric")
		game.update_boss_supply(2.0)
		var supply: int=game.boss_supply_index()
		check(supply>=0 and game.walls[supply].alive,"physical stage supplies throwable module")
		game.walls[supply].alive=false
		game.update_boss_supply(2.0)
		check(game.walls[supply].alive,"destroyed payload replenishes without softlock")
		game.bullets.clear()
		game.pos=Vector2(8700,1650)
		game.hit_grace=0.0
		boss.boss_attack_mode="lane"
		boss.boss_lane_y=game.pos.y
		game.boost=true
		game.boss_fire(boss)
		check(game.health==78.0,"boss lane damages even while boosting")
		game.hit_grace=0.0
		boss.boss_attack_mode="lane"
		boss.boss_lane_y=game.pos.y+170.0
		game.boss_fire(boss)
		check(game.health==78.0,"moving outside telegraph avoids boss lane")
		boss.boss_attack_mode="missile"
		boss.attack_aim=Vector2.LEFT
		game.boss_fire(boss)
		check(game.bullets.size()==1 and game.bullets[0].get("missile",false),"boss uses laser-interceptable missile")
		game.restore_checkpoint()
		boss=game.boss_actor()
	eliminate(game, 5)
	game.advance_stage(0.016)
	check(game.stage == 6 and not game.gate_closed("boss_out"), "boss opens exit")
	game.pos = Vector2(10700, 1850)
	game.advance_stage(0.016)
	check(game.finished and game.stage == 7, "victory")
	game.reset()
	check(not game.finished and game.stage == 0 and game.deaths == 0, "clean restart")
	game.enemies.clear()
	game.pos = Vector2(500, 250)
	game.player_before_tick = game.pos
	game.fire_energy(game.pos - Vector2(20, 0), Vector2.RIGHT, 620.0, 4.0)
	game.update_bullets(1.0 / 60.0)
	check(game.health == 96.0, "experimental energy damages player")
	check(game.damage_cue.kind=="energy" and game.damage_cue_left>0.0,"real energy contact records visual cause")
	var cue: Dictionary=game.damage_cue.duplicate()
	game.damage_player(4.0,"missile",game.pos-Vector2(100,0),game.pos)
	check(game.damage_cue==cue,"damage grace does not fabricate new hit feedback")
	game.damage_player(4.0)
	check(game.health == 96.0, "brief damage grace")
	game.hit_grace = 0.0
	game.damage_player(4.0)
	check(game.health == 92.0, "grace expires")
	game.hit_grace = 0.0
	game.pos = Vector2(3210, 300)
	game.player_before_tick = game.pos
	game.fire_energy(Vector2(3130, 300), Vector2.RIGHT, 1000.0, 12.0)
	game.update_bullets(0.10)
	check(game.health == 92.0 and game.bullets.is_empty(), "closed gate blocks enemy projectile")
	check(not game.electric_reachable(Vector2(3130, 300), Vector2(3210, 300)), "closed gate blocks electricity")
	game.pos = Vector2(500, 250)
	game.player_before_tick = Vector2(300, 250)
	game.fire_energy(Vector2(400, 250), Vector2.UP, 0.0, 4.0)
	game.bullets[-1].fresh = false
	game.update_bullets(1.0 / 60.0)
	check(game.health == 88.0, "relative sweep catches high-speed player contact")
	check(game.hover_speed == 450.0 and game.meteor_speed == 1800.0 and game.laser_dps == 450.0 and game.lightning_dps == 180.0, "approved parameters remain")
	armor = null
	boss = null
	for p in game.audio: p.stop()
	for p in game.power_loops: p.stop()
	await create_timer(0.15).timeout
	game.queue_free()
	await process_frame
	scene = null
	call_deferred("finish")

func finish() -> void:
	quit(failures)
