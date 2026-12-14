extends SceneTree

# Integration test drives the actual touch input, movement, collisions, weapons and AI.
# It never edits health, enemy HP, player position, gates or stage.
const DT: float = 1.0 / 60.0
const MAX_TICKS: int = 60 * 420
var failures: int = 0
var route_step: int = 0

func _initialize() -> void:
	call_deferred("run")

func press(game, index: int, point: Vector2) -> void:
	var event := InputEventScreenTouch.new()
	event.index = index
	event.position = point
	event.pressed = true
	game._input(event)

func release(game, index: int, point: Vector2) -> void:
	var event := InputEventScreenTouch.new()
	event.index = index
	event.position = point
	event.pressed = false
	game._input(event)

func drag(game, index: int, point: Vector2) -> void:
	var event := InputEventScreenDrag.new()
	event.index = index
	event.position = point
	game._input(event)

func drive(game, movement: Vector2, facing: Vector2, boost: bool, firing: bool) -> void:
	game.touch_mode = true
	var left: Vector2 = game.left_center()
	var right: Vector2 = game.right_center()
	var laser: Vector2 = game.button_center(0)
	var shock: Vector2 = game.button_center(1)
	if game.left_id < 0: press(game, 1, left)
	drag(game, 1, left + movement.limit_length(1.0) * 66.0)
	if boost:
		if game.right_id < 0: press(game, 2, right)
		drag(game, 2, right + movement.limit_length(1.0) * 66.0)
	elif game.right_id >= 0: release(game, 2, right)
	if firing:
		if game.laser_id < 0: press(game, 3, laser)
		if game.lightning_id < 0: press(game, 4, shock)
		drag(game, 3, laser + facing.normalized() * 58.0)
		drag(game, 4, shock + facing.normalized() * 58.0)
	else:
		if game.laser_id >= 0: release(game, 3, laser)
		if game.lightning_id >= 0: release(game, 4, shock)

func fly_to(game, destination: Vector2) -> void:
	var delta: Vector2 = destination - game.pos
	var movement: Vector2 = (delta / 100.0).limit_length(1.0)
	drive(game, movement, delta, delta.length() > 250.0, false)

func precision_route(game, route: Array[Vector2]) -> void:
	if route_step >= route.size(): return
	var delta: Vector2 = route[route_step] - game.pos
	if delta.length() < 22.0:
		route_step += 1
		drive(game, Vector2.ZERO, Vector2.RIGHT, false, false)
		return
	drive(game, (delta / 95.0).limit_length(1.0), delta, false, false)

func combat(game) -> void:
	var target = null
	var score: float = INF
	for e in game.enemies:
		if not e.alive or e.encounter != game.stage: continue
		var distance: float = game.pos.distance_to(e.pos)
		var blocked: bool = game.line_blocked(game.pos, e.pos)
		var candidate: float = distance + (1500.0 if blocked else 0.0)
		if candidate < score:
			score = candidate
			target = e
	if target == null:
		drive(game, Vector2.ZERO, Vector2.RIGHT, false, false)
		return
	var to_target: Vector2 = target.pos - game.pos
	var distance: float = to_target.length()
	var aim: Vector2 = target.pos - (game.pos + Vector2(game.facing * 4.0, -9.0))
	if game.line_blocked(game.pos, target.pos) or distance > 630.0:
		drive(game, to_target.normalized(), aim, distance > 230.0, true)
	else:
		# Move along the target's tangent to dodge; aim independently of flight.
		var radial: Vector2 = to_target.normalized()
		var move: Vector2 = radial.orthogonal() * 0.75 + radial * clampf((distance - 240.0) / 180.0, -0.8, 0.8)
		var region: Rect2 = target.region
		var next: Vector2 = (game.pos + move * 100.0).clamp(region.position + Vector2(55, 55), region.end - Vector2(55, 55))
		drive(game, ((next - game.pos) / 90.0).limit_length(1.0), aim, false, true)

func puzzle(game) -> void:
	if game.gate_closed("puzzle"):
		for id in game.relays:
			var relay: Dictionary = game.walls[id]
			if not relay.alive: continue
			var center: Vector2 = relay.rect.get_center()
			var target: Vector2 = center - Vector2(170.0, 0.0)
			if game.pos.distance_to(target) > 90.0:
				fly_to(game, target)
			else:
				var aim: Vector2 = center - (game.pos + Vector2(game.facing * 4.0, -9.0))
				drive(game, Vector2.ZERO, aim, false, true)
			return
		var door_center := Vector2(7724.0, 1810.0)
		var firing_spot := Vector2(7440.0, 1810.0)
		if game.pos.distance_to(firing_spot) > 90.0:
			fly_to(game, firing_spot)
		else:
			drive(game, Vector2.ZERO, door_center - (game.pos + Vector2(game.facing * 4.0, -9.0)), false, true)
	else:
		precision_route(game, [Vector2(7690, 1810), Vector2(7920, 1810), Vector2(8350, 1810)])

func maintenance(game) -> void:
	if game.gate_closed("maintenance_shutter"):
		var center: Vector2 = game.walls[game.maintenance_relays[0]].rect.get_center()
		var firing := Vector2(9800, 1550)
		if game.pos.distance_to(firing) > 35.0:
			precision_route(game, [Vector2(9700, 1800), firing])
		else:
			drive(game, Vector2.ZERO, center - (game.pos + Vector2(game.facing * 4.0, -9.0)), false, true)
	elif game.gate_closed("maintenance_out"):
		var center: Vector2 = game.walls[game.maintenance_relays[1]].rect.get_center()
		var firing := Vector2(10320, 2070)
		if game.pos.distance_to(firing) > 40.0:
			# Route through the shutter gap, then descend on its right.
			# Approach the opening from the upper gallery through its left edge.
			var target := Vector2(10080, 1790)
			if game.pos.x < 10075.0 and game.pos.y < 1690.0: target = Vector2(10082, 1590)
			elif game.pos.y < 1710.0: target = Vector2(10082, 1790)
			elif game.pos.x < 10170.0: target = Vector2(10200, 1790)
			else: target = firing
			drive(game, ((target - game.pos) / 80.0).limit_length(1.0), target - game.pos, false, false)
		else:
			drive(game, Vector2.ZERO, center - (game.pos + Vector2(game.facing * 4.0, -9.0)), false, true)
	else:
		fly_to(game, Vector2(11200, 2000))

func run() -> void:
	seed(42)
	var scene: PackedScene = load("res://scenes/fase_01.tscn")
	var game = scene.instantiate()
	# Retain original route as regression for analog dash.
	game.instant_dash = false
	root.add_child(game)
	game.set_physics_process(false)
	game.continuous_audio = false
	var last_stage: int = -1
	var last_deaths: int = 0
	var reached: Dictionary = {}
	for tick in range(MAX_TICKS):
		if game.stage != last_stage:
			last_stage = game.stage
			route_step = 0
			reached[last_stage] = true
			print("INTEGRATION stage=", game.stage, " t=", snappedf(tick * DT, 0.1), " pos=", game.pos)
		if game.deaths != last_deaths:
			last_deaths = game.deaths
			route_step = 0
			print("INTEGRATION death=", last_deaths, " stage=", game.stage)
		if game.finished: break
		if game.death_timer < 0.0:
			match game.stage:
				0: fly_to(game, Vector2(1475, 530))
				1, 3, 5, 8, 10: combat(game)
				2:
					precision_route(game, [Vector2(4300, 600), Vector2(4440, 1050), Vector2(4440, 1230), Vector2(4160, 1330), Vector2(4160, 1510), Vector2(4450, 1770), Vector2(4880, 1810)])
				4: puzzle(game)
				9: maintenance(game)
				11: fly_to(game, Vector2(13200, 1810))
				6: precision_route(game, [Vector2(15420, 1800), Vector2(15600, 1800), Vector2(15750, 1800)])
		game._physics_process(DT)
		if tick % 120 == 0: await process_frame
	if not game.finished or reached.size() < 11:
		failures += 1
		printerr("FAIL: integration did not reach victory; stage=", game.stage, " pos=", game.pos, " hp=", game.health, " remaining=", game.remaining(game.stage), " deaths=", game.deaths)
	else:
		print("OK: input-driven full campaign victory; simulated_seconds=", game.level_seconds, " kills=", game.kills, " deaths=", game.deaths)
	for p in game.audio: p.stop()
	for p in game.power_loops: p.stop()
	await create_timer(0.15).timeout
	game.queue_free()
	await process_frame
	scene = null
	call_deferred("finish")

func finish() -> void:
	quit(failures)
