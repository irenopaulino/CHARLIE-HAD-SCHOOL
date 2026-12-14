extends SceneTree

# Integration test drives the actual touch input, movement, collisions, weapons and AI.
# It never edits health, enemy HP, player position, gates or stage.
const DT: float = 1.0 / 60.0
const MAX_TICKS: int = 60 * 240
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
		# Clear surrounding free targets before the deliberate two-power challenge.
		if e.role == "ram_guard" or e.role=="colossus": candidate += 2500.0
		if candidate < score:
			score = candidate
			target = e
	if target == null:
		drive(game, Vector2.ZERO, Vector2.RIGHT, false, false)
		return
	var to_target: Vector2 = target.pos - game.pos
	var distance: float = to_target.length()
	var aim: Vector2 = target.pos - (game.pos + Vector2(game.facing * 4.0, -9.0))
	if target.role=="colossus" and target.boss_layer>=0:
		boss_combat(game,target)
		return
	if target.role == "kinetic":
		drive(game,to_target.normalized(),aim,true,false)
		return
	if target.role == "ram_guard" and target.seal_hp<=0.0:
		var grip: Vector2 = game.button_center(2)
		if game.held==target:
			drive(game,Vector2.ZERO,aim,false,false)
			press(game,9,grip)
			drag(game,9,grip+Vector2(0,65))
			release(game,9,grip+Vector2(0,65))
		elif target.throw_active:
			drive(game,Vector2.ZERO,aim,false,false)
		elif distance<100.0 and not game.line_blocked(game.pos,target.pos):
			drive(game,Vector2.ZERO,aim,false,false)
			press(game,9,grip)
			release(game,9,grip)
		else:
			drive(game,(to_target/80.0).limit_length(1.0),aim,false,false)
		return
	if game.line_blocked(game.pos, target.pos) or distance > 630.0:
		drive(game, to_target.normalized(), aim, distance > 230.0, true)
	else:
		# Move along the target's tangent to dodge; aim independently of flight.
		var radial: Vector2 = to_target.normalized()
		var move: Vector2 = radial.orthogonal() * 0.75 + radial * clampf((distance - 240.0) / 180.0, -0.8, 0.8)
		var region: Rect2 = target.region
		var next: Vector2 = (game.pos + move * 100.0).clamp(region.position + Vector2(55, 55), region.end - Vector2(55, 55))
		drive(game, ((next - game.pos) / 90.0).limit_length(1.0), aim, false, true)

func boss_combat(game,boss) -> void:
	var channel: String=["laser","electric","throw","dash"][clampi(boss.boss_layer,0,3)]
	var target: Vector2=game.actor_hit_center(boss,channel)
	var delta: Vector2=target-game.pos
	var aim: Vector2=target-game.laser_eye()
	# Explicitly dodge the locked lane. No health/position/HP writes.
	if boss.boss_attack_mode=="lane" and boss.attack_windup>0.0 and absf(game.pos.y-boss.boss_lane_y)<95.0:
		var direction: Vector2 = Vector2.UP if game.pos.y>1650.0 else Vector2.DOWN
		drive(game,direction,aim,false,boss.boss_layer<2)
		return
	if boss.boss_layer==3:
		if game.dash_reflects(boss):
			var wait_at: Vector2=(boss.pos+Vector2(-320,-150)).clamp(game.boss_zone().position+Vector2(55,55),game.boss_zone().end-Vector2(55,55))
			drive(game,((wait_at-game.pos)/80.0).limit_length(1.0),aim,false,false)
		else: drive(game,delta.normalized(),aim,true,false)
		return
	if boss.boss_layer==2:
		var grip: Vector2=game.button_center(2)
		if game.sf.holding():
			drive(game,Vector2.ZERO,aim,false,false)
			press(game,9,grip)
			var throw_dir: Vector2 = (target-Vector2(game.sf.payload().pos)).normalized()
			drag(game,9,grip+throw_dir*65.0)
			release(game,9,grip+throw_dir*65.0)
			return
		var i: int=game.boss_supply_index()
		if i>=0 and game.walls[i].alive and not game.walls[i].flying:
			var point: Vector2=game.walls[i].rect.get_center()
			var offset: Vector2=point-game.pos
			if offset.length()<90.0 and game.sf.visible(game.pos,point,i):
				drive(game,offset.normalized()*0.15,offset,false,false)
				press(game,9,grip)
				release(game,9,grip)
			else:
				drive(game,(offset/70.0).limit_length(1.0),offset,false,false)
		else:
			var wait_at: Vector2=game.boss_supply_rect().get_center()-Vector2(90,0)
			drive(game,((wait_at-game.pos)/75.0).limit_length(1.0),aim,false,false)
		return
	var radial: Vector2=delta.normalized()
	var move: Vector2=radial*clampf((delta.length()-370.0)/150.0,-0.7,0.9)+radial.orthogonal()*0.6
	var next: Vector2=(game.pos+move*100.0).clamp(game.boss_zone().position+Vector2(55,55),game.boss_zone().end-Vector2(55,55))
	drive(game,((next-game.pos)/90.0).limit_length(1.0),aim,false,true)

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

func run() -> void:
	await run_mode(false)
	await run_mode(true)
	call_deferred("finish")

func run_mode(instant: bool) -> void:
	seed(42)
	route_step = 0
	print("INTEGRATION mode=", "instant" if instant else "conventional")
	var scene: PackedScene = load("res://scenes/fase_01.tscn")
	var game = scene.instantiate()
	# Exercise both the legacy regression and the approved instant-dash controls.
	game.instant_dash = instant
	root.add_child(game)
	game.set_physics_process(false)
	game.continuous_audio = false
	var last_stage: int = -1
	var last_deaths: int = 0
	var reached: Dictionary = {}
	var last_boss_layer: int = -1
	var boss_started: int = 0
	var boss_fired: Dictionary = {}
	var boss_cancelled: int = 0
	var boss_damage: float = 0.0
	var boss_lowest_hp: float = 100.0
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
		var live_boss = game.boss_actor() if game.stage==5 else null
		if live_boss!=null and live_boss.boss_layer!=last_boss_layer:
			last_boss_layer=live_boss.boss_layer
			print("INTEGRATION boss layer=",last_boss_layer," t=",snappedf(tick*DT,0.1))
		if game.finished: break
		if game.death_timer < 0.0:
			match game.stage:
				0: fly_to(game, Vector2(1475, 530))
				1, 3, 5: combat(game)
				2:
					precision_route(game, [Vector2(4300, 600), Vector2(4440, 1050), Vector2(4440, 1230), Vector2(4160, 1330), Vector2(4160, 1510), Vector2(4450, 1770), Vector2(4880, 1810)])
				4: puzzle(game)
				6: precision_route(game, [Vector2(10420, 1800), Vector2(10600, 1800), Vector2(10750, 1800)])
		var pending_attack: String = live_boss.boss_attack_mode if live_boss != null else ""
		var previous_pattern: int = live_boss.boss_pattern if live_boss != null else 0
		var hp_before: float = game.health
		game._physics_process(DT)
		if live_boss != null:
			boss_started += maxi(0, live_boss.boss_pattern - previous_pattern)
			if pending_attack != "" and live_boss.boss_attack_mode == "" and live_boss.alive:
				if live_boss.attack >= 1.09:
					boss_fired[pending_attack] = int(boss_fired.get(pending_attack, 0)) + 1
				else:
					boss_cancelled += 1
			boss_damage += maxf(0.0, hp_before - game.health)
			boss_lowest_hp = minf(boss_lowest_hp, game.health)
		if tick % 120 == 0: await process_frame
	print("BOSS TELEMETRY mode=", "instant" if instant else "conventional", " windups=", boss_started, " fired=", boss_fired, " cancelled=", boss_cancelled, " damage_taken=", boss_damage, " min_player_hp=", boss_lowest_hp)
	if not game.finished or reached.size() < 7:
		failures += 1
		printerr("FAIL: integration did not reach victory; stage=", game.stage, " pos=", game.pos, " hp=", game.health, " remaining=", game.remaining(game.stage), " deaths=", game.deaths)
		var stuck_boss=game.boss_actor()
		if stuck_boss!=null: print("INTEGRATION stuck boss layer=",stuck_boss.boss_layer," hp=",stuck_boss.hp," layer_hp=",stuck_boss.boss_layer_hp," pos=",stuck_boss.pos," held_wall=",game.held_wall)
	else:
		print("OK: input-driven full campaign victory; simulated_seconds=", game.level_seconds, " kills=", game.kills, " deaths=", game.deaths)
	for p in game.audio: p.stop()
	for p in game.power_loops: p.stop()
	await create_timer(0.15).timeout
	game.queue_free()
	await process_frame
	scene = null

func finish() -> void:
	quit(failures)
