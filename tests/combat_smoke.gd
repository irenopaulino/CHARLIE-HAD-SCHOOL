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
	var previous_time: float = game.time
	game.fire_energy(Vector2(1000, 200), Vector2.RIGHT, 100.0, 4.0)
	var shot_start: Vector2 = game.bullets[-1].pos
	game._physics_process(DT)
	check(game.pos == stop and second.alive, "held direction does not restart dash")
	check(game.time > previous_time and game.bullets[-1].pos.x > shot_start.x, "world and projectiles advance immediately after impact")
	game.enemies.clear()
	game.bullets.clear()
	# A new target can be struck on the very next physics tick, no timer.
	var third = Alvo.new(stop + Vector2(0, 48), 0)
	third.region = first.region
	third.attack = 100.0
	game.enemies.append(third)
	drag(game, 2, right + Vector2(0, 66))
	game._physics_process(DT)
	check(game.pos.y > stop.y and not third.alive and game.segment_wait and game.vel == Vector2.ZERO, "new direction hits and stops at next robot")
	stop = game.pos
	var fourth = Alvo.new(stop + Vector2(0, 48), 0)
	fourth.region = first.region
	fourth.attack = 100.0
	game.enemies.append(fourth)
	# Neutral and re-engage between ticks: same direction is allowed.
	drag(game, 2, right)
	drag(game, 2, right + Vector2(0, 66))
	game._physics_process(DT)
	check(game.pos.y > stop.y and not fourth.alive and game.segment_wait, "same direction relaunch on first free tick")
	# Test physical release/repress, then steering mid-flight with no impact.
	touch(game, 2, right, false)
	game.enemies.clear()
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
	# Ten consecutive deliberate direction changes: no neutral or timed pause.
	game.reset()
	game.enemies.clear()
	game.walls.clear()
	game.pos = Vector2(500, 400)
	var chain_start: float = game.time
	var chain_kills: int = game.kills
	var chain_ok: bool = true
	touch(game, 2, right, true)
	for i in range(10):
		var dir: Vector2 = Vector2(1, 1 if i % 2 == 0 else -1).normalized()
		var actor = Alvo.new(game.pos + dir * 48.0, 0)
		actor.region = Rect2(50, 50, 2000, 800)
		actor.attack = 100.0
		game.enemies.append(actor)
		drag(game, 2, right + dir * 66.0)
		game._physics_process(DT)
		chain_ok = chain_ok and not actor.alive and game.vel == Vector2.ZERO and game.segment_wait
	check(chain_ok and game.kills == chain_kills + 10 and is_equal_approx(game.time - chain_start, 10.0 * DT), "ten zigzag impacts in ten physics ticks without freezing world")
	# Independent hover while the same right-stick direction is latched.
	var hover_anchor: Vector2 = game.pos
	var hover_center: Vector2 = game.left_center()
	touch(game, 1, hover_center, true)
	drag(game, 1, hover_center + Vector2(-66, 0))
	game._physics_process(DT)
	check(game.pos.x < hover_anchor.x and game.segment_wait and not game.boost, "left stick still moves while right stick waits for new direction")
	touch(game, 1, hover_center, false)
	touch(game, 2, right, false)
	# Breakable modules keep momentum; fixed barriers stop motion but do not latch.
	game.reset()
	game.enemies.clear()
	game.walls.clear()
	game.pos = Vector2(500, 400)
	game.add_wall(Rect2(530, 370, 12, 60), 0)
	touch(game, 2, right, true)
	drag(game, 2, right + Vector2(66, 0))
	game._physics_process(DT)
	check(not game.walls[0].alive and game.vel.x > 1000.0 and not game.segment_wait, "breakable wall preserves dash momentum")
	game.add_wall(Rect2(game.pos.x + 20, 370, 12, 60), 2)
	game.walls[-1].fixed = true
	game._physics_process(DT)
	check(game.walls[-1].alive and game.vel == Vector2.ZERO and not game.segment_wait, "fixed wall stops movement without enemy latch")
	drag(game, 2, right + Vector2(0, -66))
	var wall_anchor: Vector2 = game.pos
	game._physics_process(DT)
	check(game.pos.y < wall_anchor.y and not game.segment_wait, "can steer away from fixed wall")
	touch(game, 2, right, false)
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
	# Experimental Super Dash: isolated state, selection, collision and damage.
	game.reset()
	game.enemies.clear()
	game.walls.clear()
	game.stage = 1
	game.pos = Vector2(1500, 700)
	game.super_dash_enabled = false
	check(not game.sd_begin(), "super dash defaults disabled")
	game.super_dash_enabled = true
	var sd_a = Alvo.new(Vector2(1550, 800), 1)
	sd_a.region = Rect2(1300, 65, 1800, 865)
	sd_a.encounter = 1
	sd_a.attack = 100.0
	var sd_b = Alvo.new(Vector2(1750, 760), 2)
	sd_b.region = sd_a.region
	sd_b.encounter = 1
	sd_b.attack = 100.0
	game.enemies.append(sd_a)
	game.enemies.append(sd_b)
	game.structure(Rect2(1300, 930, 1800, 100))
	check(game.sd_start_charge(), "super dash charges while levitating")
	for tick in range(25): game.sd_tick(DT)
	check(game.sd_state == 4 and game.sd_charge_time > 0.3, "charge remains held and accumulates")
	check(game.sd_begin(), "release initiates meteor dive")
	for i in range(20):
		if game.sd_state in [1, 5]: game.sd_tick(DT)
	check(game.sd_state == 2, "slam enters planning without charge limit")
	game.sd_mix = 1.0
	var screen_a: Vector2 = game.sd_world_to_screen(sd_a.pos)
	var screen_b: Vector2 = game.sd_world_to_screen(sd_b.pos)
	check(game.sd_screen_to_world(screen_a).distance_to(sd_a.pos) < 0.01, "zoom touch transform is invertible")
	# The endpoint moves in Cartesian coordinates while the origin stays anchored.
	var anchor: Vector2 = game.sd_world_to_screen(game.pos)
	check(game.sd_aim_screen().is_equal_approx(anchor), "aim starts on Charlie")
	var dir_a: Vector2 = (screen_a - anchor).normalized()
	var dir_b: Vector2 = (screen_b - screen_a).normalized()
	# Explicitly place the tip beyond A to test crossing the visual tether only.
	var beyond_a: Vector2 = screen_a + dir_a * 85.0
	game.sd_tip_world = game.sd_screen_to_world(beyond_a)
	game.sd_steer(dir_a.orthogonal(), DT)
	check(game.sd_targets.is_empty() and game.segment_distance(anchor, game.sd_aim_screen(), screen_a) < 32.0, "robot intersecting tether is not selected when tip misses")
	game.sd_tip_world = game.pos
	game.sd_stroke.clear()
	game.sd_steer(Vector2.LEFT, DT)
	var first_tip: Vector2 = game.sd_aim_screen()
	game.sd_steer(Vector2.LEFT, DT)
	check(game.sd_targets.is_empty() and game.sd_aim_screen().distance_to(first_tip + Vector2.LEFT * game.SD_TIP_SPEED * DT) < 0.05, "held analog translates tip rather than rotating or projecting a ray")
	var stationary: Vector2 = game.sd_aim_screen()
	game.sd_steer(Vector2.ZERO, 0.2)
	check(game.sd_aim_screen().is_equal_approx(stationary), "neutral stops tip without retracting or drifting")
	game.sd_steer(Vector2.RIGHT, DT)
	check(game.sd_aim_screen().distance_to(first_tip) < 0.05, "opposite input reverses tip immediately")
	game.sd_tip_world = game.pos
	game.sd_stroke.clear()
	check(game.sd_aim_anchor().is_equal_approx(game.pos), "free tip movement does not move origin")
	game.sd_steer(dir_a, anchor.distance_to(screen_a) / game.SD_TIP_SPEED)
	check(game.sd_targets.size() == 1 and game.sd_targets[0] == sd_a and game.sd_aim_screen().distance_to(screen_a) < 0.01, "tip sweep captures first robot and snaps both endpoints")
	check(game.sd_stroke.is_empty() and game.sd_confirmed_screen_points().size() == 2, "first capture replaces freehand stroke with one straight connection")
	for tick in range(20): game.sd_steer(dir_a, DT)
	game.sd_steer(dir_a.rotated(deg_to_rad(3.0)), DT)
	check(game.sd_targets.size() == 1 and game.sd_aim_screen().distance_to(screen_a) < 0.01, "held direction and small jitter stay on first robot")
	var original_a: Vector2 = sd_a.pos
	sd_a.pos += Vector2(5, -8)
	check(game.sd_aim_screen().distance_to(game.sd_world_to_screen(sd_a.pos)) < 0.01, "attached tip follows selected robot")
	sd_a.pos = original_a
	# Real consecutive touch commands after A: turn the tip twice, not the root.
	var detour: Vector2 = dir_b.orthogonal()
	game.sd_steer(detour, DT)
	var detour_tip: Vector2 = game.sd_aim_screen()
	check(game.sd_aim_anchor().is_equal_approx(sd_a.pos) and detour_tip.distance_to(screen_a + detour * game.SD_TIP_SPEED * DT) < 0.05, "new direction moves tip from A without timer or teleporting")
	game.sd_steer(dir_b, DT)
	var turned_tip: Vector2 = game.sd_aim_screen()
	check(turned_tip.distance_to(detour_tip + dir_b * game.SD_TIP_SPEED * DT) < 0.05, "after first capture a turn translates the existing tip, not the root")
	var curved: PackedVector2Array = game.sd_stroke_screen_points()
	check(curved.size() == 3 and curved[0].distance_to(screen_a) < 0.01 and curved[1].distance_to(detour_tip) < 0.01 and curved[2].distance_to(turned_tip) < 0.01, "unconfirmed stroke records each turn instead of a straight arm")
	check(absf((curved[1] - curved[0]).cross(curved[2] - curved[1])) > 1.0, "freehand path is visibly noncollinear before capture")
	game.sd_steer(Vector2.ZERO, DT)
	check(game.sd_aim_screen().distance_to(turned_tip) < 0.01, "neutral after first capture holds the free tip")
	check(game.sd_stroke_screen_points() == curved, "neutral does not alter the drawn path")
	game.sd_steer((screen_b - turned_tip).normalized(), turned_tip.distance_to(screen_b) / game.SD_TIP_SPEED)
	check(game.sd_targets.size() == 2 and game.sd_targets[1] == sd_b and game.sd_aim_screen().distance_to(screen_b) < 0.01, "tip reaches B and makes it the new origin")
	var confirmed: PackedVector2Array = game.sd_confirmed_screen_points()
	check(confirmed.size() == 3 and confirmed[0].distance_to(anchor) < 0.01 and confirmed[1].distance_to(screen_a) < 0.01 and confirmed[2].distance_to(screen_b) < 0.01 and game.sd_stroke.is_empty(), "curved stroke is replaced with exact Charlie-A-B straight route")
	game.sd_steer((screen_b - turned_tip).normalized(), 0.5)
	check(game.sd_targets.size() == 2 and game.sd_aim_screen().distance_to(screen_b) < 0.01, "held direction cannot pass through B")
	var sd_right: Vector2 = game.right_center()
	touch(game, 7, sd_right, true)
	check(game.sd_pointer == 7, "right stick captures planning touch")
	drag(game, 7, sd_right + Vector2(0, -22))
	game.sd_tick(DT)
	var up_tip: Vector2 = game.sd_aim_screen()
	check(up_tip.y < screen_b.y and is_equal_approx(up_tip.x, screen_b.x), "analog moves tip upward from second robot")
	drag(game, 7, sd_right + Vector2(-22, 0))
	game.sd_tick(DT)
	var left_tip: Vector2 = game.sd_aim_screen()
	check(left_tip.x < up_tip.x and is_equal_approx(left_tip.y, up_tip.y), "changing analog moves current tip laterally, not around origin")
	# Confirm a third robot using the tip's current location, without changing the
	# two original combat targets that the execution assertions below depend on.
	var third_screen: Vector2 = left_tip + Vector2(-90, -30)
	var sd_c = Alvo.new(game.sd_screen_to_world(third_screen), 1)
	sd_c.encounter = 1
	game.sd_pool.append(sd_c)
	var third_dir: Vector2 = (third_screen - left_tip).normalized()
	game.sd_steer(third_dir, left_tip.distance_to(third_screen) / game.SD_TIP_SPEED)
	check(game.sd_targets.size() == 3 and game.sd_targets[2] == sd_c and game.sd_aim_screen().distance_to(third_screen) < 0.01, "third capture uses the same endpoint movement")
	check(game.sd_stroke.is_empty() and game.sd_confirmed_screen_points().size() == 4, "third capture also collapses stroke into one straight route segment")
	game.sd_steer(third_dir, DT)
	check(game.sd_aim_screen().distance_to(third_screen) < 0.01, "third target also stops the unchanged command")
	game.sd_steer(Vector2.ZERO, DT)
	game.sd_steer(Vector2.DOWN, DT)
	var third_step: Vector2 = game.sd_aim_screen()
	game.sd_steer(Vector2.RIGHT, DT)
	check(third_step.distance_to(third_screen + Vector2.DOWN * game.SD_TIP_SPEED * DT) < 0.05 and game.sd_aim_screen().distance_to(third_step + Vector2.RIGHT * game.SD_TIP_SPEED * DT) < 0.05, "after third capture same Cartesian displacement on both axes")
	# Restore the two-target scenario for the separate execution checks.
	game.sd_targets.pop_back()
	game.sd_pool.erase(sd_c)
	game.sd_tip_world = game.sd_screen_to_world(left_tip)
	game.sd_stroke.clear()
	touch(game, 7, sd_right, false)
	game.sd_tick(DT)
	check(game.sd_state == 2 and game.sd_pointer == -1 and game.sd_aim_screen().distance_to(left_tip) < 0.01, "release leaves tip exactly in place without executing")
	touch(game, 8, sd_right, true)
	check(game.sd_pointer == 8 and game.sd_targets.size() == 2, "regrip preserves planned targets")
	touch(game, 8, sd_right, false)
	check(game.sd_stick_throttle(0.10) == 0.0 and is_equal_approx(game.sd_stick_throttle(0.56), 0.5) and is_equal_approx(game.sd_stick_throttle(1.0), 1.0), "planning stick is linear outside deadzone")
	var direct_start: Vector2 = game.sd_aim_screen()
	game.sd_shake = 20.0
	game.sd_kick = Vector2(12, -8)
	game.sd_mix = 0.5
	check(game.sd_aim_screen().distance_to(direct_start) < 0.05, "impact shake and zoom blend cannot drift endpoint")
	game.sd_shake = 0.0
	game.sd_kick = Vector2.ZERO
	game.sd_mix = 1.0
	game.sd_plan_left = 0.001
	game.sd_tick(DT)
	check(game.sd_state == 3, "planning deadline executes selected passage")
	for i in range(30):
		if game.sd_state == 3: game.sd_tick(DT)
	check(not sd_a.alive and not sd_b.alive and game.sd_state == 0, "physical super dash hits both targets and exits")
	check(game.sd_hits == 2, "execution does not repeat damage")
	# Repeat more than the previous three-charge limit without resetting the phase.
	for attempt in range(5):
		game.pos = Vector2(1500, 700)
		game.enemies.clear()
		var repeat_target = Alvo.new(Vector2(1550, 800), 1)
		repeat_target.region = Rect2(1300, 65, 1800, 865)
		repeat_target.encounter = 1
		game.enemies.append(repeat_target)
		check(game.sd_begin(), "unlimited special activation %d" % (attempt + 2))
		for tick in range(20):
			if game.sd_state in [1, 5]: game.sd_tick(DT)
		check(game.sd_state == 2, "unlimited special planning %d" % (attempt + 2))
		game.sd_mix = 1.0
		var target_direction: Vector2 = (repeat_target.pos - game.pos).normalized()
		game.sd_steer(target_direction, game.sd_world_to_screen(game.pos).distance_to(game.sd_world_to_screen(repeat_target.pos)) / game.SD_TIP_SPEED)
		game.sd_execute()
		for tick in range(30):
			if game.sd_state == 3: game.sd_tick(DT)
		check(not repeat_target.alive and game.sd_state == 0, "unlimited special execution %d" % (attempt + 2))
	game.super_dash_enabled = false
	game.reset()
	magnet = null
	first = null
	second = null
	offscreen = null
	# Restore authored geometry before yielding to the renderer. Synthetic test walls
	# deliberately invalidate campaign gate indices, unlike normal play.
	game.reset()
	game.queue_free()
	await process_frame
	scene = null
	call_deferred("finish")

func finish() -> void:
	quit(failures)
