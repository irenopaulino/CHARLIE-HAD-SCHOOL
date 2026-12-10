extends SceneTree

var failures: int = 0

func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		printerr("FAIL: ", message)
	else:
		print("OK: ", message)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var scene: PackedScene = load("res://scenes/laboratorio.tscn")
	var game = scene.instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	check(game.instant_dash and game.active_dash_speed() == 4500.0, "laboratory starts with approved instant dash")
	check(game.enemies.size() == 11, "initial wave")
	check(game.walls.size() == 37, "modular obstacles")
	check(is_equal_approx(game.segment_distance(Vector2.ZERO, Vector2(100, 0), Vector2(50, 10)), 10), "segment collision")
	check(is_equal_approx(game.ray_rect(Vector2.ZERO, Vector2.RIGHT, Rect2(50, -10, 20, 20), 100), 50), "laser ray intersection")
	var target = game.enemies[0]
	var original: float = target.hp
	game.hurt(target, 10, Vector2(100, 0))
	check(target.hp < original and target.vel.x > 0, "damage and impulse")
	game.hurt(target, 10000)
	check(not target.alive and game.kills == 1, "enemy defeat")
	var wall: Dictionary = game.walls[0]
	game.break_wall(wall, Vector2.RIGHT, 900)
	check(not wall.alive and not game.debris.is_empty(), "persistent wall destruction")
	game.reset()
	check(game.kills == 0 and game.walls[0].alive, "reset")
	# Stage 1: target-local hit-stop and uninterrupted player.
	check(is_zero_approx(game.enemy_impact_pause(0, 0.3)), "light contact: no pause")
	check(is_equal_approx(game.enemy_impact_pause(1, 1.0), 2.0 / 60.0), "medium contact: two frames")
	check(is_equal_approx(game.enemy_impact_pause(2, 1.0), 3.0 / 60.0), "heavy contact: three frames")
	check(is_equal_approx(game.wall_impact_pause(2, 1.0), 4.0 / 60.0), "reinforced wall: four presentation frames")
	var heavy = game.enemies[2]
	heavy.pos = Vector2(900, 300)
	heavy.vel = Vector2(600, 0)
	heavy.stun = 1.0
	game.impact(heavy.pos, 1.0, Color.WHITE, 3.0 / 60.0, heavy)
	game.impact(heavy.pos, 1.0, Color.WHITE, 1.0 / 60.0, heavy)
	check(is_equal_approx(heavy.hit_pause, 3.0 / 60.0), "pause is not additive")
	var before: Vector2 = heavy.pos
	var impulse: Vector2 = heavy.vel
	var dt: float = 1.0 / 60.0
	for i in range(3):
		game.update_enemies(dt)
	check(heavy.pos == before and heavy.vel == impulse, "local pause preserves impulse")
	game.update_enemies(dt)
	check(heavy.pos != before, "target resumes")
	game.reset()
	game.pos = Vector2(500, 300)
	game.vel = Vector2(360, 0)
	heavy = game.enemies[2]
	game.impact(heavy.pos, 1.0, Color.WHITE, 3.0 / 60.0, heavy)
	before = game.pos
	game._physics_process(dt)
	check(game.pos != before, "player continues during target pause")
	# Stage 2: a dead target leaves a bounded cosmetic wreck.
	game.hurt(heavy, 10000.0)
	check(not game.wrecks.is_empty(), "wreck survives enemy defeat")
	for i in range(40):
		game.spawn_wreck(heavy)
	check(game.wrecks.size() == 24, "wreck cap")
	game.update_wrecks(7.0)
	check(game.wrecks.is_empty(), "wreck cleanup")
	# Stages 3-9: camera bounds, effect limits, weapon states, audio setup.
	game.pos = Vector2(15, 15)
	game.update_camera(dt)
	check(game.cam.x >= 0.0 and game.cam.y >= 0.0, "camera bounds")
	for i in range(90):
		game.ring(Vector2.ZERO, 50.0, Color.WHITE)
	check(game.rings.size() == 64, "ring cap")
	check(game.power_loops.size() == 3, "three power audio layers")
	check(not game.mobile_haptics, "haptics opt-in")
	game.reset()
	check(game.wrecks.is_empty() and game.rings.is_empty() and game.laser_contacts.is_empty(), "reset clears feedback")
	check(is_equal_approx(game.hover_speed, 450.0) and is_equal_approx(game.meteor_speed, 1800.0), "approved movement speeds")
	check(is_equal_approx(game.laser_dps, 450.0) and is_equal_approx(game.lightning_dps, 180.0), "approved weapon damage")
	target = null
	heavy = null
	for p in game.audio: p.stop()
	for p in game.power_loops: p.stop()
	await create_timer(0.15).timeout
	game.queue_free()
	await process_frame
	scene = null
	call_deferred("finish")

func finish() -> void:
	quit(failures)
