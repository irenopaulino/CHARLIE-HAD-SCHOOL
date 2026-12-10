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
	check(game.instant_dash and not game.segmented_dash and game.active_dash_speed() == 4500.0, "campaign starts with instant dash enabled")
	game.enemies.clear()
	game.walls.clear()
	game.pos = Vector2(500, 400)
	var startup_right: Vector2 = game.right_center()
	touch(game, 2, startup_right, true)
	drag(game, 2, startup_right + Vector2(10, 0))
	game._physics_process(DT)
	check(is_equal_approx(game.vel.x, 4500.0) and is_equal_approx(game.pos.x, 575.0), "first dash without any setting uses 4500 u/s")
	touch(game, 2, startup_right, false)
	var startup_option: Vector2 = game.instant_option_rect().get_center()
	touch(game, 8, startup_option, true)
	touch(game, 8, startup_option, false)
	check(not game.instant_dash and not game.segmented_dash, "old continuous dash remains selectable")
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
	# Sweep from the existing button: even release before a physics tick is valid.
	var swipe_button: Vector2 = game.button_center(0)
	var bolt_target = Alvo.new(Vector2(780, 391), 0)
	bolt_target.hp = 500.0
	bolt_target.max_hp = 500.0
	game.enemies.append(bolt_target)
	touch(game, 3, swipe_button, true)
	drag(game, 3, swipe_button + Vector2(60, 0))
	check(game.laser_aim.is_equal_approx(Vector2.RIGHT) and game.laser_swipe_direction.is_equal_approx(Vector2.RIGHT), "root direction and flick captured at input event")
	drag(game, 3, swipe_button)
	touch(game, 3, swipe_button, false)
	check(game.laser_pending.size() == 3 and game.laser_id == -1 and game.right_id == -1, "quick laser sweep queues three directional shots without capturing dash")
	game.read_controls(DT)
	check(not game.boost, "released dash is neutral at next control sample")
	game.update_weapons(DT)
	check(not game.laser_pressure_fx.is_empty(), "laser muzzle emits pressure wave")
	for i in range(19): game.update_weapons(DT)
	check(game.laser_pressure_fx.is_empty(), "laser pressure waves expire")
	check(is_equal_approx(bolt_target.hp, 500.0 - 3.0 * game.LASER_BOLT_DAMAGE), "three swept bolts damage target once each")
	game.clear_laser_gestures()
	game.enemies.clear()
	# Cancelled and long gestures must never fire bursts; move while firing is allowed.
	touch(game, 3, swipe_button, true)
	var cancelled := InputEventScreenTouch.new()
	cancelled.index = 3
	cancelled.position = swipe_button + Vector2(80, 0)
	cancelled.pressed = false
	cancelled.canceled = true
	game._input(cancelled)
	check(game.laser_pending.is_empty() and game.laser_id == -1, "cancelled laser touch never fires")
	var desktop_start: Vector2 = Vector2(500, 300)
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.position = desktop_start
	click.pressed = true
	game._input(click)
	click.position = desktop_start + Vector2(60, 0)
	click.pressed = false
	game._input(click)
	check(game.laser_pending.size() == 3 and not game.laser_mouse_gesture, "desktop quick mouse sweep queues three shots")
	game.clear_laser_gestures()
	click.position = desktop_start
	click.pressed = true
	game._input(click)
	var mouse_motion := InputEventMouseMotion.new()
	mouse_motion.position = desktop_start + Vector2(60,0)
	game._input(mouse_motion)
	mouse_motion.position = desktop_start
	game._input(mouse_motion)
	click.pressed = false
	game._input(click)
	check(game.laser_pending.size()==3,"desktop flick survives return to origin")
	game.clear_laser_gestures()
	var stable_point := Vector2(600, 300)
	var stable_aim: Vector2 = game.laser_aim_world(stable_point)
	game.laser_fx_strength = 1.0
	game.laser_fx_direction = Vector2.RIGHT
	check(game.laser_aim_world(stable_point).is_equal_approx(stable_aim), "laser shake does not move mouse aim")
	game.clear_laser_gestures()
	var lock_target = Alvo.new(Vector2(760, 420), 0)
	lock_target.hp = 500.0
	game.enemies.append(lock_target)
	game.aim = Vector2.RIGHT
	touch(game, 3, swipe_button, true)
	game.laser = true
	game.update_weapons(DT)
	check(game.laser_lock == lock_target and lock_target.hp < 500.0, "continuous laser locks to nearby visible aimed target")
	game.laser_assist=false
	check(game.locked_laser_direction(game.laser_eye(),Vector2.RIGHT)==Vector2.RIGHT and game.laser_lock==null,"assist off gives exact manual direction")
	game.laser_assist=true
	game.locked_laser_direction(game.laser_eye(),Vector2.RIGHT)
	game.laser_root_sample(Vector2.RIGHT.rotated(deg_to_rad(2.0))*60)
	game.laser_root_sample(Vector2.RIGHT.rotated(deg_to_rad(4.0))*60)
	check(game.laser_lock==null and game.laser_manual_left>0.0,"small consecutive turns release lock cumulatively")
	drag(game, 3, swipe_button + Vector2(0, -60))
	check(game.laser_aim.is_equal_approx(Vector2.UP), "root rotates instantly without physics tick")
	game.update_weapons(DT)
	check(game.laser_lock == null and (game.beam_end - game.laser_eye()).normalized().is_equal_approx(Vector2.UP), "manual turn releases lock and beam follows")
	drag(game, 3, swipe_button + Vector2(0, 60))
	game.update_weapons(DT)
	check(game.laser_aim.is_equal_approx(Vector2.DOWN) and (game.beam_end - game.laser_eye()).normalized().is_equal_approx(Vector2.DOWN), "laser reverses 180 degrees instantly")
	drag(game, 3, swipe_button + Vector2(60, 0))
	game.structure(Rect2(600, 300, 12, 200))
	game.update_weapons(DT)
	check(game.laser_lock == null, "laser cannot acquire through fixed wall")
	game.laser_gesture_age = 0.5
	touch(game, 3, swipe_button + Vector2(60, 0), false)
	check(game.laser_pending.is_empty(), "long hold does not emit a burst on release")
	game.laser = false
	game.enemies.clear()
	game.queue_laser_burst(Vector2.RIGHT)
	for i in range(20): game.update_weapons(DT)
	check(game.laser_bolts.is_empty() and game.walls[0].alive, "fixed wall stops all laser bolts")
	game.walls.clear()
	game.clear_laser_gestures()
	touch(game,3,swipe_button,true)
	drag(game,3,swipe_button+Vector2(0,-16)*game.presentation_controls)
	touch(game,3,swipe_button,false)
	check(game.laser_pending.size()==3 and game.laser_pending[0].dir.is_equal_approx(Vector2.UP),"short calibrated flick releases three bolts")
	game.clear_laser_gestures()
	touch(game,3,swipe_button,true)
	touch(game,4,swipe_button,true)
	check(game.laser_id==3 and game.right_id==-1,"duplicate laser press cannot take dash")
	touch(game,4,swipe_button,false)
	touch(game,3,swipe_button,false)
	game.clear_laser_gestures()
	bolt_target = null
	lock_target = null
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
	check(not game.segmented_dash and not game.instant_dash, "original dash selected for regression")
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
	# Experimental third mode: full-speed destruction, ordinary hover preserved.
	game.reset()
	game.enemies.clear()
	game.walls.clear()
	game.pos = Vector2(500, 400)
	var instant_option: Vector2 = game.instant_option_rect().get_center()
	touch(game, 8, instant_option, true)
	touch(game, 8, instant_option, false)
	check(game.instant_dash and not game.segmented_dash and game.right_id == -1, "instant dash option isolated from controls")
	check(game.instant_dash_speed == 4500.0, "instant dash starts at experimental 4500 u/s")
	var speed_row: Rect2 = game.instant_speed_rect()
	var plus: Vector2 = speed_row.end - Vector2(24, 21)
	var minus: Vector2 = speed_row.position + Vector2(24, 21)
	for i in range(4):
		touch(game, 8, plus, true)
		touch(game, 8, plus, false)
	check(game.instant_dash_speed == 18000.0 and game.right_id == -1 and game.laser_id == -1, "speed control caps at 18000 without activating powers")
	for i in range(4):
		touch(game, 8, minus, true)
		touch(game, 8, minus, false)
	check(game.instant_dash_speed == 4500.0, "speed control caps at lower bound")
	touch(game, 8, plus, true)
	touch(game, 8, plus, false)
	touch(game, 2, right, true)
	var instant_ok: bool = true
	for i in range(8):
		var dir: Vector2 = Vector2.from_angle(float(i) * TAU / 8.0)
		var start: Vector2 = game.pos
		drag(game, 2, right + dir * 66.0)
		game._physics_process(DT)
		instant_ok = instant_ok and game.vel.distance_to(dir * game.instant_dash_speed) < 0.1 and game.pos.distance_to(start + dir * game.instant_dash_speed * DT) < 0.1
	check(instant_ok, "eight directions change at full speed on first physics tick")
	drag(game, 2, right + Vector2(10, 0))
	game._physics_process(DT)
	check(game.vel.is_equal_approx(Vector2.RIGHT * game.instant_dash_speed), "small deflection above deadzone still applies full speed")
	drag(game, 2, right + Vector2(-66, 0))
	game._physics_process(DT)
	drag(game, 2, right + Vector2(66, 0))
	game._physics_process(DT)
	check(is_equal_approx(game.vel.x, game.instant_dash_speed) and absf(game.vel.y) < 0.01, "instant reversal has no momentum or curve")
	drag(game, 2, right)
	var neutral_pos: Vector2 = game.pos
	game._physics_process(DT)
	check(game.vel == Vector2.ZERO and game.pos == neutral_pos, "neutral stops immediately without drift")
	touch(game, 2, right, false)
	var inst_left: Vector2 = game.left_center()
	touch(game, 1, inst_left, true)
	drag(game, 1, inst_left + Vector2(0, -66))
	game._physics_process(DT)
	check(game.vel.is_equal_approx(Vector2.UP * game.acceleration * DT), "ordinary hover acceleration preserved")
	touch(game, 1, inst_left, false)
	game._physics_process(DT)
	check(is_equal_approx(game.vel.length(), maxf(0.0, (game.acceleration - game.braking) * DT)), "ordinary hover braking preserved")
	game.pos = Vector2(500, 400)
	game.instant_dash_speed = 18000.0
	game.structure(Rect2(550, 300, 8, 200))
	touch(game, 2, right, true)
	drag(game, 2, right + Vector2(66, 0))
	game._physics_process(DT)
	check(game.pos.x <= 550.0 - game.PLAYER_R + 0.05 and absf(game.vel.x) < 0.01 and game.walls[0].alive, "instant dash cannot tunnel through thin fixed wall")
	drag(game, 2, right + Vector2(-66, 0))
	game._physics_process(DT)
	check(is_equal_approx(game.vel.x, -game.instant_dash_speed) and game.pos.x < 500.0 and not game.segment_wait, "instant dash escapes wall on next tick")
	touch(game, 2, right, false)
	game.walls.clear()
	game.pos = Vector2(500, 400)
	var instant_targets: Array = []
	for x in [545, 625, 705]:
		var inst_enemy = Alvo.new(Vector2(x, 400), 0)
		inst_enemy.region = Rect2(50, 50, 2000, 800)
		inst_enemy.attack = 100.0
		instant_targets.append(inst_enemy)
		game.enemies.append(inst_enemy)
	touch(game, 2, right, true)
	drag(game, 2, right + Vector2(66, 0))
	game._physics_process(DT)
	check(not instant_targets[0].alive and not instant_targets[1].alive and not instant_targets[2].alive and is_equal_approx(game.vel.x, game.instant_dash_speed) and not game.segment_wait, "instant dash sweeps three targets in one tick at full speed")
	check(game.trail.size() >= 2, "instant dash first tick shows a trail")
	check(not game.dash_ghosts.is_empty() and not game.dash_fx.is_empty(), "dash emits actual path silhouettes and pressure events")
	var visual_pos: Vector2 = game.pos
	var visual_vel: Vector2 = game.vel
	for i in range(40): game.dash_emit(game.pos, Vector2.RIGHT, 1.0, 2)
	check(game.dash_fx.size() == game.DASH_FX_LIMIT and game.pos == visual_pos and game.vel == visual_vel, "dash visuals bounded and do not alter physics")
	game.dash_fx_tick(0.4)
	check(game.dash_fx.is_empty() and game.dash_ghosts.is_empty(), "dash visual events expire independently")
	instant_targets.clear()
	touch(game, 1, inst_left, true)
	drag(game, 1, inst_left + Vector2(0, -66))
	touch(game, 2, right, false)
	game._physics_process(DT)
	check(game.vel.is_equal_approx(Vector2.UP * game.hover_speed), "dash release transfers immediately to independent hover without residual dash velocity")
	touch(game, 1, inst_left, false)
	touch(game, 8, instant_option, true)
	touch(game, 8, instant_option, false)
	check(not game.instant_dash and not game.segmented_dash, "instant mode switches off independently")
	# Surface contacts are identical in both normal dash modes. No repeated
	# impact, no tangential truncation, no loss of control after leaving.
	for sequential in [false, true]:
		game.reset()
		game.enemies.clear()
		game.walls.clear()
		game.segmented_dash = sequential
		game.pos = Vector2(500, 400)
		game.structure(Rect2(550, 200, 30, 700))
		game.vel = Vector2(1000, 1000)
		touch(game, 2, right, true)
		drag(game, 2, right + Vector2(1, 1).normalized() * 66.0)
		for tick in range(4): game._physics_process(DT)
		var wall_x: float = 550.0 - game.PLAYER_R
		check(absf(game.pos.x - wall_x) < 0.05 and absf(game.vel.x) < 0.01 and game.vel.y > 900.0 and not game.segment_wait, "diagonal dash slides along fixed wall")
		var surface_y: float = game.pos.y
		var impact_at: float = game.last_impact
		for tick in range(8): game._physics_process(DT)
		check(game.pos.y > surface_y + 100.0 and absf(game.pos.x - wall_x) < 0.05 and game.last_impact == impact_at, "held wall slide keeps momentum without impact spam")
		drag(game, 2, right + Vector2(-66, 0))
		game._physics_process(DT)
		check(game.pos.x < wall_x and not game.segment_wait, "wall exit is available on next tick")
		touch(game, 2, right, false)
		game.walls.clear()
		game.surface_contacts.clear()
		game.pos = Vector2(500, game.world_floor - game.PLAYER_R - 10.0)
		game.vel = Vector2(1000, 1000)
		touch(game, 2, right, true)
		drag(game, 2, right + Vector2(1, 1).normalized() * 66.0)
		game._physics_process(DT)
		var floor_x: float = game.pos.x
		var floor_impact: float = game.last_impact
		for tick in range(8): game._physics_process(DT)
		check(absf(game.pos.y - (game.world_floor - game.PLAYER_R)) < 0.05 and game.pos.x > floor_x + 100.0 and absf(game.vel.y) < 0.01 and game.last_impact == floor_impact, "floor dash slides smoothly without repeated impacts")
		drag(game, 2, right + Vector2(0, -66))
		game._physics_process(DT)
		check(game.pos.y < game.world_floor - game.PLAYER_R and not game.segment_wait, "floor exit has no latch")
		touch(game, 2, right, false)
	game.segmented_dash = false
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
	drag(game, 3, laser + Vector2(0, 60))
	check(game.laser_aim.is_equal_approx(Vector2.DOWN), "laser root changes instantly on input")
	game._physics_process(DT)
	check(game.laser_aim.is_equal_approx(Vector2.DOWN) and (game.beam_end-game.laser_eye()).normalized().is_equal_approx(Vector2.DOWN), "laser direction remains instant during physics")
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
	# Individual enemy decisions and shared attack budget.
	game.enemies.clear()
	game.bullets.clear()
	game.pos=Vector2(500,400)
	game.vel=Vector2(0,450)
	var ai_ground=Alvo.new(Vector2(800,400),1)
	ai_ground.region=Rect2(50,50,2000,800)
	var ai_heavy=Alvo.new(Vector2(800,400),2)
	ai_heavy.region=ai_ground.region
	var ai_interceptor=Alvo.new(Vector2(800,400),3)
	ai_interceptor.region=ai_ground.region
	var ai_drone=Alvo.new(Vector2(800,400),0)
	ai_drone.region=ai_ground.region
	check(game.enemy_profile_id(ai_ground)=="ground" and game.enemy_profile_id(ai_heavy)=="heavy" and game.enemy_profile_id(ai_interceptor)=="interceptor" and game.enemy_profile_id(ai_drone)=="drone","ordinary robot families have distinct profiles")
	check(game.enemy_attack_direction(ai_interceptor,game.enemy_profile(ai_interceptor)).y>0.1 and absf(game.enemy_attack_direction(ai_drone,game.enemy_profile(ai_drone)).y)<0.001,"interceptor leads motion while drone aims directly")
	ai_ground.pos=Vector2(560,400)
	ai_heavy.pos=Vector2(800,400)
	check(game.enemy_motion_goal(ai_ground).x>0.0 and game.enemy_motion_goal(ai_heavy).x<0.0,"ground unit backs off at close range while heavy advances")
	var ai_unbraced: float=absf(game.enemy_motion_goal(ai_heavy).x)
	ai_heavy.attack_windup=0.3
	check(absf(game.enemy_motion_goal(ai_heavy).x)<ai_unbraced*0.25,"heavy braces during windup")
	ai_heavy.attack_aim=Vector2.LEFT
	game.enemy_fire_profile(ai_heavy,game.enemy_profile(ai_heavy))
	check(game.bullets.size()==2 and game.bullets[0].vel.y>0.0 and game.bullets[1].vel.y<0.0,"heavy fires a telegraphed two-shot spread")
	game.bullets.clear()
	ai_heavy.role="ram_guard"
	ai_heavy.seal_hp=90.0
	check(game.enemy_profile_id(ai_heavy)=="guard_closed","sealed guard uses protected behavior")
	ai_heavy.seal_hp=0.0
	check(game.enemy_profile_id(ai_heavy)=="guard_open" and game.enemy_profile(ai_heavy).speed<85.0,"opened guard slows for physical capture")
	game.enemies.clear()
	game.vel=Vector2.ZERO
	game.shot_gap=0.0
	for i in range(3):
		var unit=Alvo.new(Vector2(670+35*i,400),0)
		unit.region=Rect2(50,50,2000,800)
		unit.attack=0.0
		unit.attack_wait=float(i)
		game.enemies.append(unit)
	game.update_enemies(DT)
	check(game.enemies[0].attack_windup==0.0 and game.enemies[1].attack_windup>0.0 and game.enemies[2].attack_windup>0.0,"attack scheduler prioritizes longest eligible wait")
	var interrupted=game.enemies[2]
	interrupted.stun=0.3
	game.update_enemies(DT)
	check(interrupted.attack_windup==0.0 and game.bullets.is_empty(),"stun cancels queued attack without firing")
	var hidden=game.enemies[1]
	hidden.pos=Vector2(1300,400)
	game.update_enemies(DT)
	check(hidden.attack_windup==0.0 and game.bullets.is_empty(),"offscreen move cancels existing windup")
	# Authored squad membership, physical positioning and break conditions.
	game.reset()
	game.enemies.clear()
	game.walls.clear()
	game.pos=Vector2(500,400)
	var leader=Alvo.new(Vector2(700,400),3)
	leader.role="magnetic"
	leader.region=Rect2(50,50,2000,800)
	leader.encounter=1
	leader.squad_id=100
	leader.squad_slot=0
	var escort=Alvo.new(Vector2(840,480),0)
	escort.region=leader.region
	escort.encounter=1
	escort.squad_id=100
	escort.squad_slot=1
	game.enemies.assign([leader,escort])
	check(game.squad_anchor(escort)==leader,"ordinary escort finds live same-squad anchor")
	var formation: Vector2=game.squad_formation_point(escort,leader)
	check(formation.x>leader.pos.x and absf(formation.y-leader.pos.y)>50.0,"magnetic anchor shields flanking rear escort by position")
	var individual=Vector2(-170,0)
	var coordinated: Vector2=game.squad_motion(escort,individual,170.0,true)
	check(not coordinated.is_equal_approx(individual) and coordinated.length()<=170.01,"formation steers within existing speed")
	leader.stun=0.5
	check(game.squad_motion(escort,individual,170.0,true)==individual,"stunned anchor releases escort to individual AI")
	leader.stun=0.0
	leader.alive=false
	check(game.squad_anchor(escort)==null,"dead anchor releases formation")
	leader.alive=true
	game.structure(Rect2(765,300,8,300))
	check(game.squad_anchor(escort)==null,"walls break formation link")
	game.walls.clear()
	leader.role="ram_guard"
	leader.seal_hp=0.0
	check(game.squad_anchor(escort)==null,"opened guard releases escorts for capture")
	leader.role="magnetic"
	escort.attack_wait=1.0
	var cross=Alvo.new(Vector2(300,400),0)
	cross.squad_id=101
	cross.attack_wait=0.95
	check(game.squad_attack_priority(cross,[leader])>game.squad_attack_priority(escort,[leader]),"near tie favors different squad and attack angle")
	escort.attack_wait=1.3
	check(game.squad_attack_priority(escort,[leader])>game.squad_attack_priority(cross,[leader]),"crossfire bonus cannot override prolonged waiting")
	# Check every authored wave has complete unique membership and restore exact roster.
	for group in [1,3]:
		for wave_index in range(3):
			var roster: Array=[]
			var kinds: Array=game.A_WAVES[wave_index] if group==1 else game.B_WAVES[wave_index]
			for kind in kinds: roster.append(Alvo.new(Vector2.ZERO,kind))
			game.assign_squads(roster,group,wave_index)
			var assigned: bool=true
			var slots: Dictionary={}
			for unit in roster:
				var key: String="%d:%d"%[unit.squad_id,unit.squad_slot]
				assigned=assigned and unit.squad_id>=0 and unit.squad_slot>=0 and not slots.has(key)
				slots[key]=true
			check(assigned,"wave squad plan covers every authored slot %d/%d"%[group,wave_index])
	game.reset()
	game.pos=Vector2(1500,500)
	game.advance_stage(DT)
	var saved_squad: int=game.checkpoint.actors[-1].squad_id
	var saved_slot: int=game.checkpoint.actors[-1].squad_slot
	game.restore_checkpoint()
	check(game.enemies[-1].squad_id==saved_squad and game.enemies[-1].squad_slot==saved_slot and saved_squad>=0,"checkpoint restores authored squad metadata")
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
	# V5: acquisition release latches; only a new gesture can drop or throw.
	game.reset()
	game.enemies.clear()
	game.walls.clear()
	game.pos = Vector2(500, 400)
	game.aim = Vector2.RIGHT
	var quick = Alvo.new(Vector2(570, 400), 0)
	game.enemies.append(quick)
	var grab_at: Vector2 = game.button_center(2)
	touch(game, 9, grab_at, true)
	check(game.held == quick and game.sf.touch_id == 9, "one press captures immediately")
	touch(game, 9, grab_at, false)
	check(game.held == quick and not quick.throw_active and game.sf.touch_id == -1, "acquisition release locks payload and frees finger")
	touch(game, 9, grab_at, true)
	touch(game, 9, grab_at, false)
	check(not game.sf.holding() and not quick.throw_active and quick.vel == Vector2.ZERO, "next tap drops without throwing")
	game.enemies.clear()
	var aimed = Alvo.new(Vector2(570, 400), 0)
	game.enemies.append(aimed)
	touch(game, 9, grab_at, true)
	touch(game, 9, grab_at, false)
	touch(game, 9, grab_at, true)
	drag(game, 9, grab_at + Vector2(0, -30))
	check(game.held == aimed and game.sf.direction().is_equal_approx(Vector2.UP), "grab swipe chooses independent throw direction")
	touch(game, 9, grab_at + Vector2(0, -30), false)
	check(aimed.throw_active and aimed.vel.y < -1800.0 and absf(aimed.vel.x) < 0.01 and game.right_id == -1, "swipe release throws up without dash activation")
	game.enemies.clear()
	var slammed = Alvo.new(Vector2(570, 400), 0)
	game.enemies.append(slammed)
	game.structure(Rect2(680, 300, 20, 200))
	touch(game, 9, grab_at, true)
	touch(game, 9, grab_at, false)
	touch(game, 9, grab_at, true)
	drag(game, 9, grab_at + Vector2(30, 0))
	touch(game, 9, grab_at + Vector2(30, 0), false)
	check(slammed.vel.x >= 17000.0, "swipe retains approved ballistic speed")
	for i in range(15): game.sf.flights(DT)
	check(not slammed.alive, "direct hard surface throw defeats light robot without secondary target")
	check(game.sf.blast_left > 0.0 and not game.sf.blast_waves.is_empty() and not game.sf.streaks.is_empty(), "ballistic wall impact produces shockwave and swept streak")
	game.sf.reset()
	game.sf.blast(Vector2(600, 400), 18000.0, 0.7, 17.0, Vector2.RIGHT)
	var small_amplitude: float = game.sf.blast_shake
	var small_duration: float = game.sf.blast_duration
	var small_radius: float = game.sf.blast_waves[-1].radius
	game.sf.reset()
	game.sf.blast(Vector2(600, 400), 18000.0, 4.5, 36.0, Vector2.RIGHT)
	check(game.sf.blast_shake > small_amplitude and game.sf.blast_duration > small_duration and game.sf.blast_waves[-1].radius > small_radius, "large heavy payload scales shake duration and shockwave")
	check(game.sf.camera_offset().length() > 14.0, "ballistic shake exceeds ordinary camera cap")
	game.sf.tick_fx(1.0)
	check(game.sf.camera_offset() == Vector2.ZERO and game.sf.blast_waves.is_empty(), "ballistic presentation decays without permanent camera offset")
	game.reset()
	# Superstrength: actual selection and swept impacts.
	game.reset()
	game.enemies.clear()
	game.walls.clear()
	game.pos = Vector2(500, 400)
	game.aim = Vector2.RIGHT
	var thrower = Alvo.new(Vector2(585, 400), 2)
	thrower.hp = 1000.0
	thrower.max_hp = 1000.0
	game.enemies.append(thrower)
	game.structure(Rect2(540, 350, 10, 100))
	game.toggle_grab()
	check(not game.sf.holding(), "superstrength cannot grab through solid wall")
	game.walls.clear()
	game.toggle_grab()
	check(game.held == thrower and thrower.vel == Vector2.ZERO, "visible robot grabbed immediately")
	check(game.sf.launch_velocity(0.7, 1700.0).length() > game.sf.launch_velocity(4.5, 1700.0).length(), "mass distinguishes light and heavy launch")
	game.toggle_grab()
	check(thrower.throw_active and not game.sf.holding() and thrower.vel.x > 1000.0, "second command launches manually")
	var victim = Alvo.new(Vector2(700, 400), 0)
	var victim2 = Alvo.new(Vector2(800, 400), 0)
	game.enemies.append(victim)
	game.enemies.append(victim2)
	for i in range(20): game.sf.flights(DT)
	check(not victim.alive and not victim2.alive, "heavy throw hits multiple targets continuously")
	game.enemies.clear()
	game.walls.clear()
	game.pos = Vector2(500, 400)
	game.add_wall(Rect2(540, 380, 35, 40), 0, true)
	game.toggle_grab()
	check(game.held_wall == 0 and game.sf.holding(), "movable module can be grabbed")
	game.toggle_grab()
	game.structure(Rect2(650, 300, 8, 200))
	var protected = Alvo.new(Vector2(710, 400), 0)
	game.enemies.append(protected)
	for i in range(20): game.sf.flights(DT)
	check(protected.hp == protected.max_hp and game.walls[1].alive and not game.walls[0].alive, "thin wall intercepts crate before robot behind it")
	game.enemies.clear()
	game.walls.clear()
	game.wrecks.clear()
	var scrap = Alvo.new(Vector2(565, 400), 2)
	game.spawn_wreck(scrap)
	game.toggle_grab()
	check(not game.sf.held_wreck.is_empty() and game.sf.holding(), "heavy carcass can be reused")
	game.update_wrecks(10.0)
	check(game.wrecks.size() == 1, "carried carcass does not expire")
	game.toggle_grab()
	check(game.wrecks[0].throw_active and not game.sf.holding(), "carcass launches as a physical weapon")
	var plate: int = game.structure(Rect2(650, 300, 10, 200))
	game.walls[plate].laser_only = true
	var plate_hp: float = game.walls[plate].hp
	for i in range(20): game.sf.flights(DT)
	check(game.walls[plate].alive and game.walls[plate].hp == plate_hp, "throw preserves laser-only barrier")
	game.reset()
	check(not game.sf.holding() and game.wrecks.is_empty(), "reset clears superstrength payloads")
	# Armed grab and meteor use independent input and actual swept contact.
	for sequential in [false, true]:
		game.reset()
		game.enemies.clear()
		game.walls.clear()
		game.segmented_dash = sequential
		game.pos = Vector2(500, 400)
		game.aim = Vector2.RIGHT
		var dash_robot = Alvo.new(Vector2(710, 400), 0)
		dash_robot.attack = 100.0
		dash_robot.region = Rect2(50, 50, 2000, 800)
		game.enemies.append(dash_robot)
		touch(game, 9, grab_at, true)
		check(game.sf.wants_dash_capture() and not game.sf.holding(), "empty grab press arms capture")
		touch(game, 2, right, true)
		drag(game, 2, right + Vector2(66, 0))
		game.vel = Vector2.RIGHT * game.meteor_speed
		for i in range(9): game._physics_process(DT)
		check(game.held == dash_robot and dash_robot.alive and dash_robot.hp == dash_robot.max_hp, "armed dash captures robot before damage")
		check(game.boost and game.vel.x > 1000.0 and not game.segment_wait and game.dash_travel_protected, "capture retains dash momentum and normal travel protection")
		touch(game, 9, grab_at, false)
		check(game.held == dash_robot and not dash_robot.throw_active, "release while dashing locks payload")
		check(game.right_id == 2 and game.sf.touch_id == -1, "release leaves dash touch independent")
		drag(game, 2, right + Vector2(0, -66))
		check(game.held == dash_robot and not dash_robot.throw_active, "sharp right-stick turn cannot launch")
		drag(game, 2, right + Vector2(66, 0))
		touch(game, 9, grab_at, true)
		drag(game, 9, grab_at + Vector2(30, 0))
		touch(game, 9, grab_at + Vector2(30, 0), false)
		check(dash_robot.throw_active and dash_robot.vel.x >= 17000.0 and not game.sf.holding(), "separate left swipe launches during dash")
		touch(game, 2, right, false)
		game.reset()
		game.enemies.clear()
		game.walls.clear()
		game.segmented_dash = sequential
		game.pos = Vector2(500, 400)
		game.aim = Vector2.RIGHT
		game.add_wall(Rect2(700, 380, 30, 40), 0, true)
		touch(game, 9, grab_at, true)
		touch(game, 9, grab_at, false)
		check(not game.sf.armed() and game.sf.touch_id == -1, "empty release disarms capture")
		touch(game, 9, grab_at, true)
		touch(game, 2, right, true)
		drag(game, 2, right + Vector2(66, 0))
		game.vel = Vector2.RIGHT * game.meteor_speed
		for i in range(8): game._physics_process(DT)
		check(game.held_wall == 0 and game.walls[0].alive and game.walls[0].hp == game.walls[0].max, "prepared dash grabs movable module before destruction")
		touch(game, 9, grab_at, false)
		touch(game, 2, right, false)
		check(game.held_wall == 0 and game.sf.touch_id == -1, "module stays held with both thumbs free")
		touch(game, 9, grab_at, true)
		drag(game, 9, grab_at + Vector2(30, 0))
		touch(game, 9, grab_at + Vector2(30, 0), false)
		check(game.walls[0].flying and game.walls[0].vel.x > 12000.0 and not game.sf.holding() and not game.sf.armed(), "new swipe throws module without rearming")
		game.reset()
		game.enemies.clear()
		game.walls.clear()
		game.segmented_dash = sequential
		game.pos = Vector2(500, 400)
		game.aim = Vector2.RIGHT
		var behind_wall = Alvo.new(Vector2(730, 400), 0)
		behind_wall.attack = 100.0
		behind_wall.region = Rect2(50, 50, 2000, 800)
		game.enemies.append(behind_wall)
		game.structure(Rect2(650, 300, 20, 220))
		touch(game, 9, grab_at, true)
		touch(game, 2, right, true)
		drag(game, 2, right + Vector2(66, 0))
		game.vel = Vector2.RIGHT * game.meteor_speed
		for i in range(10): game._physics_process(DT)
		check(not game.sf.holding() and behind_wall.alive and game.walls[0].alive and game.pos.x <= 650.0 - game.PLAYER_R + 0.05, "armed dash cannot grab through fixed barrier")
		touch(game, 9, grab_at, false)
		touch(game, 2, right, false)
		touch(game, 9, grab_at, true)
		touch(game, 9, grab_at, false)
		check(not game.sf.armed(), "empty release cancels capture")
		game.reset()
		game.enemies.clear()
		game.walls.clear()
		game.segmented_dash = sequential
		game.pos = Vector2(500, 400)
		game.aim = Vector2.RIGHT
		game.add_wall(Rect2(700, 380, 30, 40), 0, true)
		touch(game, 2, right, true)
		drag(game, 2, right + Vector2(66, 0))
		game.vel = Vector2.RIGHT * game.meteor_speed
		for i in range(8): game._physics_process(DT)
		check(not game.walls[0].alive and not game.sf.holding(), "ordinary dash still destroys same module without grab")
		touch(game, 2, right, false)
	game.segmented_dash = false
	game.reset()
	# SMASH contacts the carried shape ahead of Charlie, never latches the dash.
	for sequential in [false, true]:
		game.reset()
		game.enemies.clear()
		game.walls.clear()
		game.segmented_dash = sequential
		game.pos = Vector2(500, 400)
		game.aim = Vector2.RIGHT
		var ram = Alvo.new(Vector2(575, 400), 2)
		ram.hp = 1000.0
		ram.max_hp = 1000.0
		game.enemies.append(ram)
		touch(game, 9, grab_at, true)
		touch(game, 9, grab_at, false)
		var target = Alvo.new(Vector2(665, 400), 0)
		target.hp = 2000.0
		target.max_hp = 2000.0
		target.region = Rect2(50, 50, 2000, 800)
		target.attack = 100.0
		game.enemies.append(target)
		touch(game, 2, right, true)
		drag(game, 2, right + Vector2(66, 0))
		game.vel = Vector2.RIGHT * game.meteor_speed
		for i in range(5): game._physics_process(DT)
		check(target.hp < 1600.0 and game.held == ram and ram.hp == 1000.0, "loaded dash smash damages target and preserves payload")
		check(game.boost and game.vel.x > 1000.0 and not game.segment_wait and game.dash_travel_protected, "smash keeps both dash modes moving")
		check(game.sf.blast_left > 0.0 and game.sf.message == "SMASH", "smash has dedicated cinematic blast")
		check(game.sf.smash_damage(1800.0, 4.5, 36.0) > game.sf.smash_damage(1800.0, 0.7, 17.0), "smash damage scales with payload")
		touch(game, 2, right, false)
	game.segmented_dash = false
	game.reset()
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
	# Anti-jitter is spatial and independent from the cursor/target list.
	game.sd_reset_drag_filter()
	check(game.sd_filter_drag(Vector2(0.25, -0.3)) == Vector2.ZERO and game.sd_filter_drag(Vector2(-0.25, 0.3)) == Vector2.ZERO, "tiny resting oscillations do not move pointer")
	check(game.sd_filter_drag(Vector2(5, 0)).is_equal_approx(Vector2(5, 0)), "large initial stroke has unmodified response")
	var stable_sum: Vector2 = Vector2.ZERO
	for i in range(8):
		stable_sum += game.sd_filter_drag(Vector2(1.5, 2.4 if i % 2 == 0 else -2.4))
	check(stable_sum.distance_to(Vector2(12, 0)) < 0.01, "strong lateral vibration suppressed without slowing forward motion")
	var fast_sum: Vector2 = Vector2.ZERO
	for i in range(8):
		fast_sum += game.sd_filter_drag(Vector2(8.0, 4.5 if i % 2 == 0 else -4.5))
	check(fast_sum.distance_to(Vector2(64, 0)) < 0.01, "strong stabilization remains active on fast sweeps")
	check(game.sd_filter_drag(Vector2(0, 5)).is_equal_approx(Vector2(0, 5)), "deliberate right-angle turn is immediate")
	check(game.sd_filter_drag(Vector2(0, -5)).is_equal_approx(Vector2(0, -5)), "large reversal is immediate")
	game.sd_reset_drag_filter()
	game.sd_filter_drag(Vector2.UP * 5.0)
	var deliberate_diagonal: Vector2 = Vector2(13, -17)
	check(game.sd_filter_drag(deliberate_diagonal).is_equal_approx(deliberate_diagonal), "large intentional diagonal sweep preserves full delta")
	game.sd_reset_drag_filter()
	var diagonal: Vector2 = Vector2(1, -1).normalized()
	game.sd_filter_drag(diagonal * 5.0)
	var diag_sum: Vector2 = Vector2.ZERO
	for i in range(8):
		diag_sum += game.sd_filter_drag(diagonal * 1.5 + diagonal.orthogonal() * (2.4 if i % 2 == 0 else -2.4))
	check(diag_sum.distance_to(diagonal * 12.0) < 0.01, "diagonal tremor filtered on the arbitrary movement axis")
	game.sd_reset_drag_filter()
	game.sd_filter_drag(Vector2(5, 0))
	var curve_step: Vector2 = Vector2.ZERO
	for i in range(20):
		curve_step += game.sd_filter_drag(Vector2(1, 0.4))
	check(curve_step.y > 3.2, "consistent gentle curve progressively restores lateral movement")
	# A sampled circular arc must produce intermediate angles, not a staircase
	# of straight runs followed by accumulated sideways jumps.
	game.sd_reset_drag_filter()
	game.sd_filter_drag(Vector2(5, 0))
	var prior_curve_angle: float = 0.0
	var max_curve_turn: float = 0.0
	var curve_angles: Array[float] = []
	for i in range(30):
		var sample: Vector2 = Vector2.RIGHT.rotated(deg_to_rad(float(i) * 5.0)) * 3.0
		var filtered: Vector2 = game.sd_filter_drag(sample)
		if filtered.length_squared() <= 0.000001: continue
		var angle: float = filtered.angle()
		max_curve_turn = maxf(max_curve_turn, absf(wrapf(angle - prior_curve_angle, -PI, PI)))
		curve_angles.append(angle)
		prior_curve_angle = angle
	check(curve_angles.size() == 30 and max_curve_turn < deg_to_rad(15.0), "continuous curve has no abrupt square corners")
	check(absf(prior_curve_angle - deg_to_rad(145.0)) < deg_to_rad(5.0), "adaptive axis follows sustained arbitrary curvature")
	game.sd_reset_drag_filter()
	var precision_sum: Vector2 = Vector2.ZERO
	for i in range(4):
		precision_sum += game.sd_filter_drag(Vector2(0.4, 0))
	check(precision_sum == Vector2.ZERO, "larger resting deadband suppresses tiny finger drift")
	for i in range(2):
		precision_sum += game.sd_filter_drag(Vector2(0.4, 0))
	check(precision_sum.distance_to(Vector2(2.4, 0)) < 0.01, "small intentional precision movement eventually passes")
	game.sd_reset_drag_filter()
	# Single continuous touch gesture, with relative mouse-style input.
	var anchor: Vector2 = game.sd_world_to_screen(game.pos)
	check(game.sd_aim_screen().is_equal_approx(anchor), "cursor starts at Charlie")
	var sd_right: Vector2 = game.right_center()
	var finger: Vector2 = sd_right
	touch(game, 7, finger, true)
	check(game.sd_pointer == 7, "right analog captures one continuous gesture")
	# A motion to the left is applied once at input time, not every physics tick.
	finger += Vector2(-30, 0) / game.SD_DRAG_GAIN
	drag(game, 7, finger)
	var stationary: Vector2 = game.sd_aim_screen()
	check(not game.sd_ghost_frames.is_empty() and absf(game.sd_ghost_angle + PI / 2.0) < 0.01, "projection samples real movement and faces left")
	check(stationary.distance_to(anchor + Vector2(-30, 0)) < 0.05 and game.sd_targets.is_empty(), "actual finger delta moves the cursor directly")
	# Actual touch-event oscillation perpendicular to the accepted left stroke.
	drag(game, 7, finger + Vector2(0, 2.4))
	check(game.sd_aim_screen().distance_to(stationary) < 0.01, "tiny perpendicular drag does not displace the projection")
	drag(game, 7, finger)
	for tick in range(4): game.sd_tick(DT)
	check(game.sd_aim_screen().distance_to(stationary) < 0.01, "stationary finger has zero autonomous movement")
	# Turn without rotating around Charlie.
	finger += Vector2(0, -30) / game.SD_DRAG_GAIN
	drag(game, 7, finger)
	var turned: Vector2 = game.sd_aim_screen()
	check(absf(game.sd_ghost_angle) < 0.01 and game.sd_ghost_frames.size() <= game.SD_GHOST_MAX, "projection follows new direction with bounded afterimages")
	check(turned.distance_to(stationary + Vector2(0, -30)) < 0.05, "second drag delta translates current cursor, not root")
	var curved: PackedVector2Array = game.sd_stroke_screen_points()
	check(curved.size() >= 3 and absf((curved[1] - curved[0]).cross(curved[2] - curved[1])) > 1.0, "unconfirmed freehand path retains turns")
	# Pass over A, continuing slightly beyond its center in the same gesture.
	var a_end: Vector2 = screen_a + (screen_a - turned).normalized() * 8.0
	finger += (a_end - turned) / game.SD_DRAG_GAIN
	drag(game, 7, finger)
	check(game.sd_targets.size() == 1 and game.sd_targets[0] == sd_a and game.sd_aim_screen().distance_to(a_end) < 0.05, "A is captured but cursor preserves the whole mouse delta")
	check(game.sd_confirmed_screen_points().size() == 2 and game.sd_stroke.size() <= 1, "A replaces the curved search with one straight connection")
	# Same direction again, no unlock, no release, no reset to robot center.
	var continuation: Vector2 = (a_end - turned).normalized() * 10.0
	finger += continuation / game.SD_DRAG_GAIN
	drag(game, 7, finger)
	var after_a: Vector2 = game.sd_aim_screen()
	check(after_a.distance_to(a_end + continuation) < 0.05 and game.sd_targets.size() == 1, "same drag direction continues immediately after A")
	# A moving selected robot cannot drag the cursor.
	var original_a: Vector2 = sd_a.pos
	sd_a.pos += Vector2(5, -8)
	check(game.sd_aim_screen().distance_to(after_a) < 0.01, "selected robot cannot move mouse cursor")
	sd_a.pos = original_a
	finger += (screen_b - after_a) / game.SD_DRAG_GAIN
	drag(game, 7, finger)
	check(game.sd_targets.size() == 2 and game.sd_targets[1] == sd_b and game.sd_aim_screen().distance_to(screen_b) < 0.05, "B captured in same held gesture")
	# Third robot forms a triangle with A and B. Same finger id; no neutral frame.
	var third_screen: Vector2 = (screen_a + screen_b) * 0.5 + Vector2(0, -120)
	var sd_c = Alvo.new(game.sd_screen_to_world(third_screen), 1)
	sd_c.encounter = 1
	game.sd_pool.append(sd_c)
	finger += (third_screen - screen_b) / game.SD_DRAG_GAIN
	drag(game, 7, finger)
	check(game.sd_targets.size() == 3 and game.sd_targets[2] == sd_c and game.sd_pointer == 7, "one uninterrupted analog drag connects all three triangle robots")
	var confirmed: PackedVector2Array = game.sd_confirmed_screen_points()
	check(confirmed.size() == 4 and confirmed[0].distance_to(anchor) < 0.01 and confirmed[1].distance_to(screen_a) < 0.01 and confirmed[2].distance_to(screen_b) < 0.01 and confirmed[3].distance_to(third_screen) < 0.01, "only confirmed centers define the straight attack route")
	# Returning over already selected targets never duplicates them.
	finger += (screen_a - third_screen) / game.SD_DRAG_GAIN
	drag(game, 7, finger)
	check(game.sd_targets.size() == 3 and game.sd_aim_screen().distance_to(screen_a) < 0.05, "return stroke does not duplicate A")
	touch(game, 7, finger, false)
	check(game.sd_state == 2 and game.sd_pointer == -1, "release does not prematurely execute")
	game.sd_tick(DT)
	check(game.sd_aim_screen().distance_to(screen_a) < 0.05, "release holds exact cursor location")
	var ghost_route_count: int = game.sd_targets.size()
	game.sd_age_ghost(game.SD_GHOST_LIFE + 0.01)
	check(game.sd_ghost_frames.is_empty() and game.sd_targets.size() == ghost_route_count and game.sd_aim_screen().distance_to(screen_a) < 0.05, "afterimages fade without moving cursor or modifying confirmed route")
	touch(game, 8, sd_right, true)
	check(game.sd_pointer == 8 and game.sd_targets.size() == 3, "regrip has no cursor jump or selection reset")
	touch(game, 8, sd_right, false)
	# A single large movement also captures multiple collinear contacts in order.
	game.sd_targets.clear()
	game.sd_stroke.clear()
	var original_b: Vector2 = sd_b.pos
	sd_a.pos = game.sd_screen_to_world(anchor + Vector2(0, -70))
	sd_b.pos = game.sd_screen_to_world(anchor + Vector2(0, -180))
	game.sd_pool.erase(sd_c)
	game.sd_tip_world = game.pos
	game.sd_move_tip(Vector2(0, -180))
	check(game.sd_targets.size() == 2 and game.sd_targets[0] == sd_a and game.sd_targets[1] == sd_b, "one fast sample sweeps two contacts in order without dropping remainder")
	# Restore physical execution targets and geometry.
	sd_a.pos = original_a
	sd_b.pos = original_b
	check(game.sd_stick_throttle(0.10) == 0.0 and is_equal_approx(game.sd_stick_throttle(0.56), 0.5) and is_equal_approx(game.sd_stick_throttle(1.0), 1.0), "keyboard fallback remains linear outside deadzone")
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
	check(game.sd_ghost_frames.is_empty(), "projection disappears when physical execution begins")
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
	game.enemies.clear()
	game.walls.clear()
	game.pos=Vector2(500,400)
	game.aim=Vector2.RIGHT
	# Counterfactual checks: test every channel at excessive damage to disprove HP brute force.
	var specialist = Alvo.new(Vector2(600,400),2)
	specialist.hp=260.0
	specialist.max_hp=260.0
	for role in ["magnetic","armored","kinetic"]:
		specialist.role=role
		specialist.alive=true
		specialist.hp=260.0
		var accepted: String = {"magnetic":"laser","armored":"electric","kinetic":"dash"}[role]
		for channel in ["dash","laser","electric","throw","smash","generic"]:
			if channel==accepted: continue
			game.hurt(specialist,99999.0,Vector2.ZERO,false,channel)
		check(specialist.alive and specialist.hp==260.0 and not game.can_grab_target(specialist),"specialist rejects all wrong channels: "+role)
		game.hurt(specialist,260.0,Vector2.ZERO,false,accepted)
		check(not specialist.alive,"specialist accepts required channel: "+role)
	specialist.role="ram_guard"
	specialist.alive=true
	specialist.hp=260.0
	specialist.seal_hp=90.0
	for channel in ["dash","electric","throw","smash","generic"]:
		game.hurt(specialist,99999.0,Vector2.ZERO,false,channel)
	check(specialist.hp==260.0 and specialist.seal_hp==90.0 and not game.can_grab_target(specialist),"sealed guard rejects all non-laser channels")
	game.hurt(specialist,99999.0,Vector2.ZERO,true)
	game.hurt(specialist,99999.0,Vector2.ZERO,true)
	check(specialist.alive and specialist.hp==260.0 and specialist.seal_hp==0.0 and game.can_grab_target(specialist),"laser opens latch but never kills guard")
	game.hurt(specialist,99999.0,Vector2.ZERO,false,"dash")
	game.hurt(specialist,99999.0,Vector2.ZERO,false,"electric")
	check(specialist.hp==260.0,"opened guard still rejects dash and electricity")
	game.hurt(specialist,260.0,Vector2.ZERO,false,"throw")
	check(not specialist.alive,"laser then superstrength required to defeat guard")
	game.reset()
	game.enemies.clear()
	game.walls.clear()
	game.pos=Vector2(500,400)
	game.aim=Vector2.RIGHT
	var grip_robot=Alvo.new(Vector2(570,400),0)
	grip_robot.hp=1000.0
	game.enemies.append(grip_robot)
	var grip_point: Vector2=game.button_center(2)
	touch(game,9,grip_point,true)
	touch(game,9,grip_point,false)
	touch(game,9,grip_point,true)
	drag(game,9,grip_point+Vector2(0,-25)*game.presentation_controls)
	drag(game,9,grip_point)
	game.vel=Vector2.RIGHT*4500.0
	touch(game,9,grip_point,false)
	check(grip_robot.throw_active and absf(grip_robot.vel.x)<0.001 and grip_robot.vel.y<-17000.0,"grab flick survives return and perpendicular dash cannot bend throw")
	game.reset()
	game.enemies.clear()
	game.walls.clear()
	game.pos=Vector2(500,400)
	game.aim=Vector2.RIGHT
	var ram_robot=Alvo.new(Vector2(565,400),2)
	ram_robot.hp=1000.0
	game.enemies.append(ram_robot)
	game.toggle_grab()
	var ram_before: Dictionary=game.sf.payload()
	var wall_x: float=Vector2(ram_before.pos).x+Vector2(ram_before.half).x+5.0
	game.add_wall(Rect2(wall_x,320,15,160),2)
	game.boost=true
	game.vel=Vector2.RIGHT*4500.0
	game.pos+=Vector2(9,0)
	game.sf.ram_walls(ram_before,Vector2(9,0),{})
	check(not game.walls[0].alive and game.held==ram_robot and ram_robot.hp==1000.0,"actual carried load breaks wall before Charlie without consuming payload")
	game.walls.clear()
	game.sf.smash_wall_contacts.clear()
	game.structure(Rect2(wall_x,320,5,160))
	game.add_wall(Rect2(wall_x+6,320,8,160),0)
	game.sf.ram_walls(ram_before,Vector2(9,0),{})
	check(game.walls[0].alive and game.walls[1].hp==game.walls[1].max,"ram stops at fixed wall and cannot damage behind")
	game.walls.clear()
	game.sf.smash_wall_contacts.clear()
	game.add_wall(Rect2(wall_x,320,15,160),2)
	game.walls[0].laser_only=true
	game.sf.ram_walls(ram_before,Vector2(9,0),{})
	check(game.walls[0].hp==game.walls[0].max,"carried ram cannot damage thermal barrier")
	game.reset()
	game.enemies.clear()
	game.walls.clear()
	game.pos=Vector2(500,400)
	var source_actor=Alvo.new(Vector2(600,400),2)
	source_actor.hp=2000.0
	source_actor.throw_active=true
	source_actor.vel=Vector2.RIGHT*18000.0
	var next_actor=Alvo.new(Vector2(730,400),2)
	next_actor.hp=2000.0
	game.enemies.assign([source_actor,next_actor])
	var target_start: Vector2=next_actor.pos
	game.sf.flights(DT)
	check(next_actor.throw_active and next_actor.pos==target_start,"chain launch starts next tick regardless of array order")
	game.reset()
	game.enemies.clear()
	game.walls.clear()
	game.bullets.clear()
	game.pos=Vector2(600,400)
	game.aim=Vector2.RIGHT
	var electric_origin: Vector2=game.laser_eye()
	var chain_actors: Array=[]
	for k in range(5):
		var robot=Alvo.new(electric_origin+Vector2(150+170*k,0),0)
		robot.hp=1000.0
		robot.max_hp=1000.0
		chain_actors.append(robot)
		game.enemies.append(robot)
	game.lightning=true
	game.update_weapons(DT)
	check(game.electric_chain.size()==4 and game.electric_chain[0]==chain_actors[0],"electric chain starts nearest aligned and caps four")
	var exact_damage: bool=true
	for k in range(4):
		exact_damage=exact_damage and is_equal_approx(chain_actors[k].hp,1000.0-game.lightning_dps*DT*pow(0.72,k))
	check(exact_damage and chain_actors[4].hp==1000.0,"electric damage falls off once per unique target")
	chain_actors[0].stun=0.35
	game.update_weapons(DT)
	check(chain_actors[0].stun>=0.35,"electric does not shorten physical stun")
	game.structure(Rect2(electric_origin+Vector2(220,-80),Vector2(12,160)))
	game.update_weapons(DT)
	check(game.electric_chain.size()==1,"electric chain cannot cross solid wall")
	game.walls.clear()
	chain_actors[0].role="magnetic"
	game.held=chain_actors[1]
	game.update_weapons(DT)
	check(not chain_actors[0] in game.electric_chain and not chain_actors[1] in game.electric_chain,"magnetic and held robots excluded")
	game.held=null
	game.enemies.clear()
	game.electric_clear_target()
	var armored_e=Alvo.new(electric_origin+Vector2(120,0),2)
	armored_e.role="armored"
	armored_e.hp=780.0
	game.enemies.append(armored_e)
	game.update_weapons(DT)
	check(not armored_e.alive,"armored short circuit preserved")
	game.enemies.clear()
	var boss_e=Alvo.new(electric_origin+Vector2(180,0),2)
	boss_e.role="colossus"
	boss_e.hp=2350.0
	game.enemies.append(boss_e)
	for k in range(30):
		boss_e.stun=maxf(0.0,boss_e.stun-DT)
		game.electric_tick_recovery(boss_e,DT)
		game.update_weapons(DT)
	check(boss_e.electric_recovery>0.0 and boss_e.stun<=0.001 and is_equal_approx(boss_e.hp,2350.0-30.0*game.lightning_dps*DT),"boss resumes action under continuous shock but receives full damage")
	for k in range(70):
		boss_e.stun=maxf(0.0,boss_e.stun-DT)
		game.electric_tick_recovery(boss_e,DT)
		game.update_weapons(DT)
	check(boss_e.electric_recovery<=0.001 and boss_e.stun>0.0,"boss can be interrupted again after recovery")
	game.enemies.clear()
	game.clear_electric_gestures()
	var dash_e_at: Vector2=game.right_center()
	var laser_e_at: Vector2=game.button_center(0)
	var shock_at: Vector2=game.button_center(1)
	touch(game,2,dash_e_at,true)
	drag(game,2,dash_e_at+Vector2(66,0))
	touch(game,3,laser_e_at,true)
	drag(game,3,laser_e_at+Vector2(0,-60))
	touch(game,4,shock_at,true)
	drag(game,4,shock_at+Vector2(-60,0))
	var move_e: Vector2=game.read_controls(DT)
	check(move_e.is_equal_approx(Vector2.RIGHT) and game.aim.is_equal_approx(Vector2.RIGHT) and game.laser_aim.is_equal_approx(Vector2.UP) and game.electric_aim.is_equal_approx(Vector2.LEFT),"dash laser and electric have independent directions")
	check(game.boost and game.laser and game.lightning,"three power channels active together")
	touch(game,4,shock_at,false)
	check(game.right_id==2 and game.laser_id==3 and not game.lightning,"electric release leaves dash and laser active")
	touch(game,2,dash_e_at,false)
	touch(game,3,laser_e_at,false)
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
