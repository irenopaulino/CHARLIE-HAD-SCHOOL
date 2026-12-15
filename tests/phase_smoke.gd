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
		if e.alive and e.encounter == group: game.hurt(e, e.hp + 1.0, Vector2.ZERO, e.role == "magnetic")

func complete_arena(game, group: int) -> void:
	for i in range(game.arena_wave_count()):
		check(game.remaining(group) > 0, "finite authored wave %d/%d" % [group, i])
		eliminate(game, group)
		game.advance_stage(1.3)

func run() -> void:
	var scene: PackedScene = load("res://scenes/fase_01.tscn")
	var game = scene.instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	check(game.stage == 0 and game.remaining(0) == 4 and game.health == 100.0, "intro")
	check(game.world_size == Vector2(16000, 2400), "campaign bounds")
	check(game.gate_closed("a_out") and not game.gate_closed("a_in"), "initial gates")
	# Exact standing framing at the default calibration.
	game.presentation_camera = 1
	game.presentation_zoom = 1.0
	game.cam = game.campaign_camera_target()
	check(absf(game.rig_height * game.campaign_zoom() / game.screen_size().y - 0.17) < 0.001, "campaign standing height is 17 percent")
	check(absf((game.SURFACE - game.presentation_origin().y) / game.presentation_visible_size().y - 0.95) < 0.001, "surface floor is at 95 percent")
	var original_pos: Vector2 = game.pos
	game.pos = Vector2(2000, 600)
	game.camera_side = 1.0
	var right_origin: Vector2 = game.campaign_camera_target()
	game.camera_side = -1.0
	var left_origin: Vector2 = game.campaign_camera_target()
	check(right_origin.x > left_origin.x and absf((right_origin.x-left_origin.x)/game.presentation_visible_size().x-0.32)<0.001, "camera opens toward facing direction")
	game.pos = original_pos
	game.camera_side = 1.0
	game.cam = game.campaign_camera_target()
	check(game.campaign_floor_at(Vector2(3400, 1210)) == 1320.0, "optional basement has its own floor")
	check(game.spawn_clear(Vector2(3710, 1000), game.PLAYER_R), "basement access has clear flight lane")
	var before_secret: Vector2 = game.pos
	game.pos = game.SECRET_LOCATIONS[0]
	game.discover_secrets()
	game.discover_secrets()
	check(game.secrets_found.size() == 1, "secret discovery counted once")
	game.pos = before_secret
	game.reset()
	check(game.secrets_found.is_empty(), "restart clears secrets")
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
		game.hurt(armor, game.electric_damage(armor, 3.0))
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
	check(game.stage == 8 and game.gate_closed("factory_in"), "factory arena closes")
	complete_arena(game, 8)
	check(game.stage == 9 and not game.gate_closed("factory_out"), "factory opens maintenance")
	check(game.gate_closed("maintenance_shutter") and game.gate_closed("maintenance_out"), "maintenance gates initially closed")
	game.break_wall(game.walls[game.maintenance_relays[0]], Vector2.RIGHT, 1800.0)
	game.advance_stage(0.016)
	check(not game.gate_closed("maintenance_shutter") and game.gate_closed("maintenance_out"), "first relay opens lower access")
	game.break_wall(game.walls[game.maintenance_relays[1]], Vector2.RIGHT, 1800.0)
	game.advance_stage(0.016)
	check(not game.gate_closed("maintenance_out"), "second relay opens maintenance exit")
	game.restore_checkpoint()
	check(not game.gate_closed("maintenance_out"), "maintenance checkpoint persists")
	game.pos = Vector2(11180, 1800)
	game.advance_stage(0.016)
	check(game.stage == 10 and game.gate_closed("security_in"), "security arena closes")
	complete_arena(game, 10)
	check(game.stage == 11 and not game.gate_closed("security_out"), "security opens boss approach")
	game.pos = Vector2(13180, 1810)
	game.advance_stage(0.016)
	check(game.stage == 5 and game.remaining(5) == 5 and game.gate_closed("boss_in"), "boss and escorts")
	var boss = null
	for e in game.enemies:
		if e.alive and e.role == "colossus": boss = e
	check(boss != null, "colossus exists")
	if boss != null:
		check(not game.can_grab_target(boss) and boss.radius == 88.0, "colossus cannot be trivially grabbed")
		boss.stun = 0.12
		check(game.electric_damage(boss, 3.0) == 3.0 and boss.stun == 0.0, "boss takes electric damage without indefinite stun")
	eliminate(game, 5)
	game.advance_stage(0.016)
	check(game.stage == 6 and not game.gate_closed("boss_out"), "boss opens exit")
	game.pos = Vector2(15700, 1850)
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
