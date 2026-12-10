extends SceneTree

const Alvo = preload("res://scripts/alvo.gd")
const DT: float = 1.0 / 60.0
var failures: int = 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	if ok: print("OK: ", label)
	else:
		failures += 1
		printerr("FAIL: ", label)

func touch(game, id: int, at: Vector2, down: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.index = id
	event.position = at
	event.pressed = down
	game._input(event)

func drag(game, id: int, at: Vector2) -> void:
	var event := InputEventScreenDrag.new()
	event.index = id
	event.position = at
	game._input(event)

func run() -> void:
	seed(52)
	var scene: PackedScene = load("res://scenes/fase_01.tscn")
	var game = scene.instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.enemies.clear()
	game.walls.clear()
	game.pos = Vector2(500, 400)
	game.aim = Vector2.RIGHT
	game.laser = true
	var origin: Vector2 = game.pos + Vector2(4, -9)
	game.fire_energy(origin + Vector2(100, 0), Vector2.LEFT, 0.0, 4.0)
	game.fire_energy(origin + Vector2(180, 0), Vector2.LEFT, 0.0, 4.0)
	game.update_weapons(DT)
	check(game.bullets.size() == 1 and game.beam_end.distance_to(origin) < 110.0, "laser intercepts only nearest projectile")
	game.update_weapons(DT)
	check(game.bullets.size() == 1, "laser cannot wipe multiple shots in same interruption")
	game.laser_block_time = 0.0
	game.update_weapons(DT)
	check(game.bullets.is_empty(), "laser resumes to next projectile")
	game.laser = false
	game.laser_block_time = 0.0
	game.health = 100.0
	game.player_before_tick = game.pos - Vector2(30, 0)
	game.dash_travel_protected = true
	game.fire_energy(game.pos - Vector2(15, 0), Vector2.UP, 0.0, 4.0)
	game.bullets[-1].fresh = false
	game.update_bullets(DT)
	check(game.health == 100.0 and game.bullets.is_empty(), "moving dash absorbs projectile")
	game.dash_travel_protected = false
	game.boost = true
	game.vel = Vector2.ZERO
	game.player_before_tick = game.pos
	game.fire_energy(game.pos, Vector2.UP, 0.0, 4.0)
	game.update_bullets(DT)
	check(game.health == 96.0, "stationary boost does not protect")
	game.boost = false
	game.hit_grace = 0.0
	var option: Vector2 = game.dash_option_rect().get_center()
	check(not game.segmented_dash, "original dash default")
	touch(game, 8, option, true)
	drag(game, 8, option + Vector2(3, 0))
	touch(game, 8, option, false)
	check(game.segmented_dash and game.right_id == -1 and game.laser_id == -1 and not game.touch_positions.has(8), "mode switch isolated from gameplay")
	var right: Vector2 = game.right_center()
	game.pos = Vector2(500, 400)
	game.vel = Vector2.ZERO
	var first = Alvo.new(Vector2(548, 400), 0)
	var second = Alvo.new(Vector2(595, 400), 0)
	first.region = Rect2(50, 50, 2000, 800)
	second.region = first.region
	first.attack = 100.0
	second.attack = 100.0
	game.enemies.assign([second, first])
	touch(game, 2, right, true)
	drag(game, 2, right + Vector2(66, 0))
	game._physics_process(DT)
	check(not first.alive and second.alive and game.vel == Vector2.ZERO and game.segment_wait, "impact dash stops at closest target regardless of array order")
	var stop: Vector2 = game.pos
	for i in range(12): game._physics_process(DT)
	check(game.pos == stop and second.alive, "held direction does not restart dash after hitstop")
	# A new target can be struck on the very next physics tick, no timer.
	var third = Alvo.new(stop + Vector2(0, 48), 0)
	third.region = first.region
	third.attack = 100.0
	game.enemies.append(third)
	drag(game, 2, right + Vector2(0, 66))
	game._physics_process(DT)
	check(game.pos.y > stop.y and not third.alive and game.segment_wait and game.vel == Vector2.ZERO, "new direction hits and stops at next robot")
	check(game.segment_pause_left > 0.1, "impact beat exists even when robot is destroyed")
	stop = game.pos
	var fourth = Alvo.new(stop + Vector2(0, 48), 0)
	fourth.region = first.region
	fourth.attack = 100.0
	game.enemies.append(fourth)
	# Neutral and re-engage between ticks: same direction is allowed.
	drag(game, 2, right)
	drag(game, 2, right + Vector2(0, 66))
	while game.segment_pause_left > 0.0001:
		game._physics_process(DT)
		check(game.pos == stop and fourth.alive, "input buffered without movement during impact beat")
	game._physics_process(DT)
	check(game.pos.y > stop.y and not fourth.alive and game.segment_wait, "same direction relaunch on first free tick")
	# Test physical release/repress, then steering mid-flight with no impact.
	touch(game, 2, right, false)
	game.enemies.clear()
	while game.segment_pause_left > 0.0001: game._physics_process(DT)
	touch(game, 2, right, true)
	drag(game, 2, right + Vector2(66, 0))
	game._physics_process(DT)
	check(game.vel.x > 0.0 and not game.segment_wait, "release and repress immediately relaunches")
	var before_turn: Vector2 = game.pos
	drag(game, 2, right + Vector2(0, -66))
	game._physics_process(DT)
	check(game.vel.y < -1.0 and game.pos.y < before_turn.y and not game.segment_wait, "dash is steerable mid-flight without collision")
	touch(game, 2, right, false)
	third = null
	fourth = null
	# Controlled A/B/C comparison: deliver a fresh direction after eight ticks
	# (133 ms). This is a scripted timing probe, not a human reaction benchmark.
	for frames in [6, 9, 12]:
		game.reset()
		game.enemies.clear()
		game.walls.clear()
		game.pos = Vector2(500, 400)
		game.segment_hitstop = float(frames) * DT
		var a = Alvo.new(Vector2(548, 400), 0)
		a.region = Rect2(50, 50, 2000, 800)
		a.attack = 100.0
		game.enemies.append(a)
		touch(game, 2, right, true)
		drag(game, 2, right + Vector2(66, 0))
		game._physics_process(DT)
		var anchor: Vector2 = game.pos
		var b = Alvo.new(anchor + Vector2(0, 48), 0)
		b.region = a.region
		b.attack = 100.0
		game.enemies.append(b)
		var launch_tick: int = -1
		var pause_ticks: int = 0
		for tick in range(1, 20):
			if tick == 9: drag(game, 2, right + Vector2(0, 66))
			if game.segment_pause_left > 0.0001: pause_ticks += 1
			game._physics_process(DT)
			if game.pos != anchor:
				launch_tick = tick
				break
		check(not a.alive and not b.alive and pause_ticks == frames and launch_tick == maxi(9, frames + 1), "timing probe %d ms: pause=%d ticks, launch=%d" % [roundi(frames * DT * 1000.0), pause_ticks, launch_tick])
		touch(game, 2, right, false)
		game.enemies.clear()
	game.segment_hitstop = 0.15
	touch(game, 8, option, true)
	touch(game, 8, option, false)
	check(not game.segmented_dash, "mode switches back to continuous dash")
	game.reset()
	game.enemies.clear()
	game.walls.clear()
	game.pos = Vector2(500, 400)
	game.cam = Vector2.ZERO
	var left: Vector2 = game.left_center()
	var laser: Vector2 = game.button_center(0)
	touch(game, 1, left, true)
	drag(game, 1, left + Vector2(0, 66))
	touch(game, 3, laser, true)
	drag(game, 3, laser + Vector2(58, 0))
	game._physics_process(DT)
	check(game.pos.y > 400.0 and game.vel.length() <= 337.51 and game.beam_end.x > game.pos.x + 100.0, "two thumbs move and aim laser independently")
	var previous_aim: Vector2 = game.laser_aim
	drag(game, 3, laser + Vector2(0, 60))
	game._physics_process(DT)
	check(absf(previous_aim.angle_to(game.laser_aim)) <= game.laser_turn_rate * DT + 0.001, "laser aim angular speed bounded")
	check(laser == game.screen_size() - Vector2(245, 146), "laser and grab locations swapped")
	touch(game, 1, left, false)
	touch(game, 3, laser, false)
	game.enemies.clear()
	game.bullets.clear()
	for i in range(5):
		var actor = Alvo.new(Vector2(640 + 35 * i, 400), 0)
		actor.region = Rect2(50, 50, 2000, 800)
		actor.attack = 0.0
		game.enemies.append(actor)
	game.update_enemies(DT)
	var count: int = 0
	for actor in game.enemies:
		if actor.attack_windup > 0.0: count += 1
	check(count == 2 and game.bullets.is_empty(), "two windups maximum and no unannounced shot")
	var offscreen = Alvo.new(Vector2(1300, 400), 0)
	offscreen.region = Rect2(50, 50, 2000, 800)
	offscreen.attack = 0.0
	game.enemies.assign([offscreen])
	game.update_enemies(DT)
	check(offscreen.attack_windup == 0.0 and game.bullets.is_empty(), "offscreen enemy cannot start attack")
	game.reset()
	game.pos = Vector2(1500, 500)
	game.advance_stage(DT)
	for actor in game.enemies:
		if actor.encounter == 1: actor.alive = false
	game.advance_stage(2.0)
	check(game.encounter_wave == 1 and game.checkpoint.encounter_wave == 1, "checkpoint captured at second wave")
	game.restore_checkpoint()
	check(game.encounter_wave == 1 and game.remaining(1) == 10 and game.health == 100.0, "death restores current wave")
	# Laser-only enemies and missiles: check direct hits, immunity and reflection.
	game.reset()
	game.enemies.clear()
	game.walls.clear()
	game.bullets.clear()
	game.pos = Vector2(500, 400)
	game.aim = Vector2.RIGHT
	game.facing = 1.0
	var magnet = Alvo.new(Vector2(548, 400), 0)
	magnet.role = "magnetic"
	magnet.region = Rect2(50, 50, 2000, 800)
	magnet.attack = 100.0
	game.enemies.append(magnet)
	var shield_hp: float = magnet.hp
	game.hurt(magnet, 1000.0)
	check(magnet.hp == shield_hp and not game.can_grab_target(magnet), "magnetic shield rejects physical damage and grab")
	touch(game, 2, right, true)
	drag(game, 2, right + Vector2(66, 0))
	for tick in range(5): game._physics_process(DT)
	check(magnet.hp == shield_hp and game.pos.x < magnet.pos.x, "magnetic shield rejects a moving dash")
	touch(game, 2, right, false)
	game.pos = Vector2(500, 409)
	game.aim = Vector2.RIGHT
	game.laser = true
	game.update_weapons(1.0)
	check(not magnet.alive, "laser destroys magnetic shield robot")
	game.enemies.clear()
	game.fire_missile(Vector2(600, 400), Vector2.LEFT)
	game.update_weapons(DT)
	check(game.bullets.is_empty(), "laser intercepts missile")
	game.laser = false
	game.health = 100.0
	game.hit_grace = 0.0
	game.player_before_tick = game.pos - Vector2(30, 0)
	game.dash_travel_protected = true
	game.fire_missile(game.pos, Vector2.RIGHT)
	game.bullets[-1].fresh = false
	game.update_bullets(DT)
	check(game.health == 82.0 and game.bullets.is_empty(), "missile impact bypasses dash projectile immunity")
	magnet = null
	first = null
	second = null
	offscreen = null
	game.queue_free()
	await process_frame
	scene = null
	call_deferred("finish")

func finish() -> void:
	quit(failures)
