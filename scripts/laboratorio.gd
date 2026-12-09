extends Node2D

const Alvo = preload("res://scripts/alvo.gd")
const SIZE = Vector2(3000, 1180)
const FLOOR = 1100.0
const PLAYER_R = 15.0
const RED = Color("ff514d")
const BLUE = Color("86dfff")
const GOLD = Color("ffc079")
@export var hover_speed: float = 360.0
@export var meteor_speed: float = 1800.0
@export var acceleration: float = 7200.0
@export var braking: float = 5200.0
@export var laser_dps: float = 255.0
@export var lightning_dps: float = 180.0
@export var auto_waves: bool = true

var pos: Vector2 = Vector2(250, 820)
var vel: Vector2 = Vector2.ZERO
var aim: Vector2 = Vector2.RIGHT
var facing: float = 1.0
var cam: Vector2 = Vector2.ZERO
var shake: float = 0.0
var shake_offset: Vector2 = Vector2.ZERO
var time: float = 0.0
var hitstop: float = 0.0
var boost: bool = false
var laser: bool = false
var lightning: bool = false
var charge: float = 0.0
var kills: int = 0
var wave: int = 0
var wave_wait: float = -1.0
var enemies: Array = []
var walls: Array[Dictionary] = []
var debris: Array[Dictionary] = []
var bullets: Array[Dictionary] = []
var rings: Array[Dictionary] = []
var trail: Array[Vector2] = []
var arcs: Array[Vector2] = []
var beam_end: Vector2 = Vector2.ZERO
var held = null
var held_wall: int = -1
var touch_origins: Dictionary = {}
var touch_positions: Dictionary = {}
var left_id: int = -1
var right_id: int = -1
var laser_id: int = -1
var lightning_id: int = -1
var touch_mode: bool = false
var previous_boost: bool = false
var prev_e: bool = false
var prev_r: bool = false
var prev_n: bool = false
var audio: Array[AudioStreamPlayer] = []
var impact_sound = preload("res://audio/impact.wav")
var dash_sound = preload("res://audio/dash.wav")
var zap_sound = preload("res://audio/zap.wav")
var last_zap: float = -10.0
var last_impact: float = -10.0

func _ready() -> void:
	for i in range(6):
		var p := AudioStreamPlayer.new()
		add_child(p)
		audio.append(p)
	touch_mode = OS.has_feature("mobile") or DisplayServer.is_touchscreen_available()
	reset()

func reset() -> void:
	pos = Vector2(250, 820)
	vel = Vector2.ZERO
	aim = Vector2.RIGHT
	facing = 1.0
	cam = Vector2.ZERO
	kills = 0
	wave = 0
	wave_wait = -1.0
	held = null
	held_wall = -1
	boost = false
	previous_boost = false
	laser = false
	lightning = false
	hitstop = 0.0
	shake = 0.0
	enemies.clear()
	walls.clear()
	debris.clear()
	bullets.clear()
	rings.clear()
	trail.clear()
	arcs.clear()
	# Modular walls: each section can break independently.
	for x in [620, 1160, 1740, 2320]:
		for j in range(5):
			add_wall(Rect2(x, FLOOR - 52.0 * (j + 1), 44, 50), j % 3)
	for x in [820, 1420, 1980, 2540]:
		for j in range(3):
			add_wall(Rect2(x + j * 65, 670, 63, 26), 1)
	for x in [490, 950, 1500, 2100, 2700]:
		add_wall(Rect2(x, FLOOR - 45, 55, 43), 0, true)
	spawn_wave()

func add_wall(r: Rect2, material: int, movable: bool = false) -> void:
	var health: Array[float] = [65.0, 130.0, 235.0]
	walls.append({"rect": r, "hp": health[material], "max": health[material], "material": material, "alive": true, "movable": movable, "vel": Vector2.ZERO, "flying": false})

func spawn_wave() -> void:
	wave += 1
	wave_wait = -1.0
	var count: int = mini(9 + wave * 2, 19)
	for i in range(count):
		var kind: int = i % 4
		var direction: float = 1.0 if i % 3 != 0 else -1.0
		var x: float = clampf(pos.x + direction * randf_range(240, 700), 70, SIZE.x - 70)
		var y: float = FLOOR - (36.0 if kind == 2 else 24.0)
		if kind == 0 or kind == 3:
			y = clampf(pos.y + randf_range(-290, 210), 100, FLOOR - 110)
		enemies.append(Alvo.new(Vector2(x, y), kind))

func sound(stream: AudioStreamWAV, volume: float = -12.0, pitch: float = 1.0) -> void:
	for p in audio:
		if not p.playing:
			p.stream = stream
			p.volume_db = volume
			p.pitch_scale = pitch
			p.play()
			return

func screen_size() -> Vector2:
	return get_viewport_rect().size

func left_center() -> Vector2:
	return Vector2(112, screen_size().y - 112)

func right_center() -> Vector2:
	return screen_size() - Vector2(112, 112)

func button_center(k: int) -> Vector2:
	var s: Vector2 = screen_size()
	match k:
		0: return s - Vector2(75, 255)
		1: return s - Vector2(177, 250)
		_: return s - Vector2(245, 146)

func joy(id: int) -> Vector2:
	if id < 0 or not touch_positions.has(id):
		return Vector2.ZERO
	var offset: Vector2 = touch_positions[id] - touch_origins[id]
	return (offset / 66.0).limit_length(1.0)

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		touch_mode = true
		var id: int = event.index
		var point: Vector2 = event.position
		if event.pressed:
			touch_positions[id] = point
			touch_origins[id] = point
			if Rect2(screen_size() - Vector2(232, screen_size().y - 12), Vector2(100, 44)).has_point(point):
				spawn_wave()
			elif Rect2(screen_size() - Vector2(122, screen_size().y - 12), Vector2(110, 44)).has_point(point):
				reset()
			elif point.distance_to(button_center(0)) < 45 and laser_id < 0:
				laser_id = id
			elif point.distance_to(button_center(1)) < 45 and lightning_id < 0:
				lightning_id = id
			elif point.distance_to(button_center(2)) < 45:
				toggle_grab()
			elif point.x < screen_size().x * 0.48 and left_id < 0:
				left_id = id
			elif right_id < 0:
				right_id = id
		else:
			if left_id == id: left_id = -1
			if right_id == id: right_id = -1
			if laser_id == id: laser_id = -1
			if lightning_id == id: lightning_id = -1
			touch_positions.erase(id)
			touch_origins.erase(id)
	elif event is InputEventScreenDrag:
		touch_positions[event.index] = event.position
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var point: Vector2 = event.position
		if Rect2(Vector2(screen_size().x - 232, 12), Vector2(100, 44)).has_point(point):
			spawn_wave()
		elif Rect2(Vector2(screen_size().x - 122, 12), Vector2(110, 44)).has_point(point):
			reset()

func read_controls() -> Vector2:
	var move := Vector2(float(Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT)) - float(Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT)), float(Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN)) - float(Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP))).limit_length(1.0)
	var j := joy(left_id)
	var right := joy(right_id)
	if j.length() > 0.10:
		move = j
	var mouse: Vector2 = get_global_mouse_position() + cam - shake_offset
	var mouse_aim: Vector2 = (mouse - pos).normalized()
	if not touch_mode or left_id < 0 and right_id < 0 and laser_id < 0 and lightning_id < 0:
		if not touch_mode and mouse_aim != Vector2.ZERO: aim = mouse_aim
	if touch_mode and move.length() > 0.1: aim = move.normalized()
	if right.length() > 0.12: aim = right.normalized()
	for id in [laser_id, lightning_id]:
		if id >= 0 and touch_positions.has(id):
			var d: Vector2 = touch_positions[id] - touch_origins[id]
			if d.length() > 18: aim = d.normalized()
	var mouse_on_ui: bool = get_global_mouse_position().y < 65 and get_global_mouse_position().x > screen_size().x - 240
	laser = laser_id >= 0 or (Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and not mouse_on_ui)
	lightning = lightning_id >= 0 or Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
	boost = right.length() > 0.12 or Input.is_physical_key_pressed(KEY_SHIFT) or Input.is_physical_key_pressed(KEY_SPACE)
	charge = 0.0
	if boost:
		charge = clampf(right.length(), 0.15, 1.0) if right.length() > 0.12 else 1.0
		if right.length() > 0.12: move = right.normalized()
		elif move.length() < 0.1: move = aim
	var e: bool = Input.is_physical_key_pressed(KEY_E)
	var r: bool = Input.is_physical_key_pressed(KEY_R)
	var n: bool = Input.is_physical_key_pressed(KEY_N)
	if e and not prev_e: toggle_grab()
	if r and not prev_r: reset()
	if n and not prev_n: spawn_wave()
	prev_e = e
	prev_r = r
	prev_n = n
	if absf(move.x) > 0.12: facing = signf(move.x)
	elif absf(aim.x) > 0.12: facing = signf(aim.x)
	return move

func _physics_process(delta: float) -> void:
	var movement: Vector2 = read_controls()
	time += delta
	if hitstop > 0:
		hitstop -= delta
		queue_redraw()
		return
	if boost and not previous_boost:
		ring(pos, 65, RED)
		sound(dash_sound, -11)
	previous_boost = boost
	var speed: float = lerpf(hover_speed, meteor_speed, charge) if boost else hover_speed
	var desired: Vector2 = movement * speed
	var accel: float = acceleration * (2.1 if boost else 1.0)
	if movement.length() < 0.10: accel = braking
	vel = vel.move_toward(desired, accel * delta)
	if vel.length() < 2: vel = Vector2.ZERO
	var old: Vector2 = pos
	var new_pos: Vector2 = pos + vel * delta
	# Continuous sweep avoids skipping enemies or thin walls at high speed.
	var travel: float = old.distance_to(new_pos)
	var steps: int = maxi(1, ceili(travel / 9.0))
	for step in range(steps):
		var candidate: Vector2 = pos + (new_pos - old) / float(steps)
		var bounded: Vector2 = candidate.clamp(Vector2(PLAYER_R, PLAYER_R), Vector2(SIZE.x - PLAYER_R, FLOOR - PLAYER_R))
		if bounded != candidate:
			if boost and vel.length() > 750:
				impact(bounded, 0.7, RED)
			if bounded.x != candidate.x: vel.x = 0
			if bounded.y != candidate.y: vel.y = 0
			pos = bounded
			break
		var blocked: bool = false
		for w in walls:
			if not w.alive or w.flying: continue
			var rect: Rect2 = w.rect
			if not rect.grow(PLAYER_R).has_point(candidate): continue
			if boost and vel.length() > 550:
				var kinetic: float = 80.0 + pow(vel.length() / meteor_speed, 2) * 400.0
				w.hp -= kinetic
				if w.hp <= 0:
					break_wall(w, vel.normalized(), vel.length())
					vel *= 0.87 if w.material == 2 else 0.96
					continue
			blocked = true
			vel = Vector2.ZERO
			break
		if blocked: break
		var prior: Vector2 = pos
		pos = candidate
		if boost and vel.length() > 450:
			for e in enemies:
				if not e.alive or e == held or e.impact_lock > 0: continue
				if segment_distance(prior, pos, e.pos) <= e.radius + PLAYER_R:
					var strength: float = pow(vel.length() / meteor_speed, 2)
					e.impact_lock = 0.22
					hurt(e, 65.0 + strength * 340.0, vel.normalized() * (420.0 + strength * 1300.0) / e.mass)
					impact(e.pos, clampf(strength, 0.25, 1.0), GOLD)
					vel *= 0.90 if e.kind == 2 else 0.98
	if boost and vel.length() > 480:
		trail.push_front(pos)
		if trail.size() > 15: trail.pop_back()
	elif not trail.is_empty(): trail.pop_back()
	update_enemies(delta)
	update_weapons(delta)
	update_held(delta)
	update_debris(delta)
	update_bullets(delta)
	for i in range(rings.size() - 1, -1, -1):
		rings[i].life -= delta
		if rings[i].life <= 0: rings.remove_at(i)
	for i in range(enemies.size() - 1, -1, -1):
		if not enemies[i].alive: enemies.remove_at(i)
	if auto_waves and enemies.is_empty():
		if wave_wait < 0: wave_wait = 1.6
		else:
			wave_wait -= delta
			if wave_wait <= 0: spawn_wave()
	var target: Vector2 = pos - screen_size() * 0.5 + vel * 0.08
	var limit: Vector2 = (SIZE - screen_size()).max(Vector2.ZERO)
	cam = cam.lerp(target.clamp(Vector2.ZERO, limit), 1.0 - exp(-delta * 8.0))
	shake = move_toward(shake, 0.0, delta * 50.0)
	shake_offset = Vector2(randf_range(-shake, shake), randf_range(-shake, shake))
	queue_redraw()

func segment_distance(a: Vector2, b: Vector2, p: Vector2) -> float:
	var v: Vector2 = b - a
	if v.length_squared() < 0.001: return a.distance_to(p)
	return p.distance_to(a + v * clampf((p - a).dot(v) / v.length_squared(), 0, 1))

func hurt(e, amount: float, impulse: Vector2 = Vector2.ZERO) -> void:
	if not e.alive: return
	e.hp -= amount
	e.vel += impulse
	e.flash = 0.12
	if impulse.length() > 80: e.stun = maxf(e.stun, 0.35)
	if e.hp <= 0:
		e.alive = false
		kills += 1
		if e == held: held = null
		burst(e.pos, e.vel * 0.45, GOLD, 15 if e.kind == 2 else 8)
		ring(e.pos, e.radius * 2.1, GOLD)

func impact(at: Vector2, power: float, color: Color) -> void:
	shake = maxf(shake, 4.0 + power * 10.0)
	hitstop = maxf(hitstop, 0.015 + power * 0.035)
	ring(at, 48.0 + power * 90.0, color)
	burst(at, vel * 0.12, color, 8)
	if time - last_impact > 0.06:
		sound(impact_sound, -9, randf_range(0.85, 1.15))
		last_impact = time

func ring(at: Vector2, radius: float, color: Color) -> void:
	rings.append({"pos": at, "radius": radius, "life": 0.3, "color": color})

func burst(at: Vector2, impulse: Vector2, color: Color, count: int) -> void:
	for i in range(count):
		if debris.size() >= 450: debris.pop_front()
		debris.append({"pos": at, "vel": impulse + Vector2.from_angle(randf() * TAU) * randf_range(100, 450), "life": randf_range(0.45, 1.7), "size": randf_range(2, 9), "color": color})

func break_wall(w: Dictionary, direction: Vector2, force: float) -> void:
	if not w.alive: return
	w.alive = false
	var r: Rect2 = w.rect
	var colors: Array[Color] = [Color("ae916f"), Color("86949d"), Color("65717e")]
	burst(r.get_center(), direction * force * 0.30, colors[w.material], 12)
	impact(r.get_center(), clampf(force / meteor_speed, 0.15, 1.0), GOLD)

func update_enemies(dt: float) -> void:
	for e in enemies:
		if not e.alive: continue
		e.impact_lock = maxf(0.0, e.impact_lock - dt)
		e.flash = maxf(0.0, e.flash - dt)
		e.stun = maxf(0.0, e.stun - dt)
		if e == held: continue
		var to_player: Vector2 = pos - e.pos
		var flying: bool = e.kind == 0 or e.kind == 3
		if e.stun <= 0:
			var goal: Vector2 = Vector2.ZERO
			if flying:
				var orbit: Vector2 = Vector2.from_angle(time * (0.7 if e.kind == 0 else 1.4) + e.phase) * (150.0 if e.kind == 0 else 95.0)
				goal = (pos + orbit - e.pos).limit_length(170.0 if e.kind == 0 else 350.0)
			else:
				goal.x = clampf(to_player.x, -95.0 if e.kind == 2 else -155.0, 95.0 if e.kind == 2 else 155.0)
				goal.y = e.vel.y + 920.0 * dt
			e.vel = e.vel.move_toward(goal, 720.0 * dt)
		else:
			if not flying: e.vel.y += 850.0 * dt
			e.vel *= exp(-dt * 1.3)
		var before: Vector2 = e.pos
		e.pos += e.vel * dt
		for w in walls:
			if not w.alive or w.flying: continue
			var r: Rect2 = w.rect
			if r.grow(e.radius * 0.75).has_point(e.pos):
				if e.stun > 0 and e.vel.length() > 400:
					w.hp -= e.vel.length() * e.mass * 0.10
					if w.hp <= 0:
						break_wall(w, e.vel.normalized(), e.vel.length())
						continue
				e.pos = before
				e.vel *= -0.3
				break
		e.pos = e.pos.clamp(Vector2(e.radius, e.radius), Vector2(SIZE.x - e.radius, FLOOR - e.radius))
		if e.pos.y >= FLOOR - e.radius: e.vel.y = minf(0.0, e.vel.y)
		e.attack -= dt
		if e.attack <= 0 and e.stun <= 0 and to_player.length() < 850 and bullets.size() < 150:
			var dir: Vector2 = to_player.normalized()
			bullets.append({"pos": e.pos + dir * e.radius, "vel": dir * (440.0 if e.kind == 2 else 620.0), "life": 2.0})
			e.attack = randf_range(0.8, 1.7) if e.kind != 2 else 2.4

func update_weapons(dt: float) -> void:
	arcs.clear()
	var origin: Vector2 = pos + Vector2(facing * 4, -9)
	beam_end = origin + aim * 1100
	if laser:
		var distance: float = 1100.0
		var hit_wall: Dictionary = {}
		for w in walls:
			if not w.alive: continue
			var r: Rect2 = w.rect
			var hit: float = ray_rect(origin, aim, r, distance)
			if hit >= 0 and hit < distance:
				distance = hit
				hit_wall = w
		beam_end = origin + aim * distance
		for e in enemies:
			if e.alive and e != held and segment_distance(origin, beam_end, e.pos) < e.radius + 5:
				hurt(e, laser_dps * dt, aim * 20.0 * dt)
		if not hit_wall.is_empty():
			hit_wall.hp -= laser_dps * dt
			if randf() < 0.5: burst(beam_end, -aim * 80, GOLD, 1)
			if hit_wall.hp <= 0: break_wall(hit_wall, aim, 300)
	if lightning:
		arcs.append(origin)
		var best = null
		var best_score: float = INF
		for e in enemies:
			if not e.alive or e == held: continue
			var to: Vector2 = e.pos - origin
			var d: float = to.length()
			if d > 700 or to.normalized().dot(aim) < 0.55: continue
			var score: float = d + (1.0 - to.normalized().dot(aim)) * 250.0
			if score < best_score:
				best = e
				best_score = score
		var visited: Array = []
		var current = best
		for i in range(4):
			if current == null: break
			arcs.append(current.pos)
			visited.append(current)
			current.stun = 0.12
			hurt(current, lightning_dps * dt * pow(0.72, i))
			var nearest = null
			var dist: float = 235.0
			for e in enemies:
				if not e.alive or e in visited or e == held: continue
				var d: float = e.pos.distance_to(current.pos)
				if d < dist:
					dist = d
					nearest = e
			current = nearest
		if arcs.size() == 1: arcs.append(origin + aim * 230)
		if time - last_zap > 0.14:
			sound(zap_sound, -18, randf_range(0.85, 1.2))
			last_zap = time

func ray_rect(origin: Vector2, direction: Vector2, r: Rect2, maximum: float) -> float:
	var low: float = 0.0
	var high: float = maximum
	for i in range(2):
		if absf(direction[i]) < 0.0001:
			if origin[i] < r.position[i] or origin[i] > r.end[i]: return -1.0
		else:
			var a: float = (r.position[i] - origin[i]) / direction[i]
			var b: float = (r.end[i] - origin[i]) / direction[i]
			low = maxf(low, minf(a, b))
			high = minf(high, maxf(a, b))
			if high < low: return -1.0
	return low

func toggle_grab() -> void:
	if held != null:
		held.vel = aim * 1550.0 + vel * 0.45
		held.stun = 0.9
		held = null
		sound(dash_sound, -15)
		return
	if held_wall >= 0:
		walls[held_wall].vel = aim * 1450.0 + vel * 0.45
		walls[held_wall].flying = true
		held_wall = -1
		sound(dash_sound, -15)
		return
	var dist: float = 125.0
	for e in enemies:
		if e.alive and pos.distance_to(e.pos) < dist:
			dist = pos.distance_to(e.pos)
			held = e
	for i in range(walls.size()):
		var w: Dictionary = walls[i]
		var r: Rect2 = w.rect
		if w.alive and w.movable and pos.distance_to(r.get_center()) < dist:
			dist = pos.distance_to(r.get_center())
			held = null
			held_wall = i
	if held_wall >= 0: walls[held_wall].flying = true

func update_held(dt: float) -> void:
	if held != null:
		if not held.alive: held = null
		else:
			held.pos = pos + aim * (held.radius + 29.0)
			held.vel = Vector2.ZERO
	for e in enemies:
		if not e.alive or e == held or e.stun <= 0 or e.vel.length() < 500: continue
		for other in enemies:
			if other == e or not other.alive or other == held or other.impact_lock > 0: continue
			if other.pos.distance_to(e.pos) < other.radius + e.radius:
				other.impact_lock = 0.25
				hurt(other, e.vel.length() * e.mass * 0.18, e.vel * 0.6 / other.mass)
				impact(other.pos, 0.6, GOLD)
				e.vel *= 0.55
				break
	for i in range(walls.size()):
		var w: Dictionary = walls[i]
		if not w.alive or not w.flying: continue
		var r: Rect2 = w.rect
		if i == held_wall:
			w.rect = Rect2(pos + aim * 55 - r.size * 0.5, r.size)
			continue
		var v: Vector2 = w.vel
		v.y += 800 * dt
		var old_center: Vector2 = r.get_center()
		r.position += v * dt
		for e in enemies:
			if not e.alive or e == held: continue
			if segment_distance(old_center, r.get_center(), e.pos) < e.radius + r.size.x * 0.5:
				hurt(e, v.length() * 0.27, v * 0.6 / e.mass)
				break_wall(w, v.normalized(), v.length())
				break
		if not w.alive: continue
		for other in walls:
			if other == w or not other.alive or other.flying: continue
			var other_rect: Rect2 = other.rect
			if r.intersects(other_rect):
				other.hp -= v.length() * 0.19
				if other.hp <= 0: break_wall(other, v.normalized(), v.length())
				break_wall(w, v.normalized(), v.length())
				break
		if not w.alive: continue
		if r.end.y >= FLOOR or r.position.x < 0 or r.end.x > SIZE.x or r.position.y < 0:
			break_wall(w, v.normalized(), v.length())
		w.rect = r
		w.vel = v

func update_debris(dt: float) -> void:
	for i in range(debris.size() - 1, -1, -1):
		var d: Dictionary = debris[i]
		d.life -= dt
		if d.life <= 0:
			debris.remove_at(i)
			continue
		var v: Vector2 = d.vel
		var p: Vector2 = d.pos
		v.y += 720 * dt
		p += v * dt
		if p.y > FLOOR:
			p.y = FLOOR
			v.y *= -0.32
			v.x *= 0.7
		d.vel = v
		d.pos = p

func update_bullets(dt: float) -> void:
	for i in range(bullets.size() - 1, -1, -1):
		var b: Dictionary = bullets[i]
		b.life -= dt
		var before: Vector2 = b.pos
		b.pos += b.vel * dt
		if segment_distance(before, b.pos, pos) < PLAYER_R + 4:
			burst(pos, -b.vel * 0.2, BLUE, 3)
			bullets.remove_at(i)
			continue
		if b.life <= 0: bullets.remove_at(i)

func _draw() -> void:
	var s: Vector2 = screen_size()
	draw_rect(Rect2(Vector2.ZERO, s), Color("111923"))
	draw_circle(Vector2(s.x * 0.83, 110), 48, Color("293745"))
	for i in range(15):
		var x: float = float(i) * 150.0 - fmod(cam.x * 0.22, 150.0)
		var h: float = 140 + (i * 93 % 190)
		draw_rect(Rect2(x, s.y - h - 40 + cam.y * 0.10, 120, h + 100), Color("19232d"))
	draw_set_transform(-cam + shake_offset)
	for x in range(0, int(SIZE.x) + 1, 100):
		draw_line(Vector2(x, 0), Vector2(x, FLOOR), Color(0.5, 0.6, 0.7, 0.045))
	for y in range(0, int(FLOOR), 100):
		draw_line(Vector2(0, y), Vector2(SIZE.x, y), Color(0.5, 0.6, 0.7, 0.045))
	draw_rect(Rect2(0, FLOOR, SIZE.x, SIZE.y - FLOOR), Color("242b30"))
	draw_line(Vector2(0, FLOOR), Vector2(SIZE.x, FLOOR), Color("65747c"), 3)
	draw_rect(Rect2(Vector2.ZERO, Vector2(SIZE.x, FLOOR)), Color("4b5d67"), false, 2)
	for w in walls:
		if not w.alive: continue
		var r: Rect2 = w.rect
		var colors: Array[Color] = [Color("846f58"), Color("596775"), Color("42515e")]
		draw_rect(r, colors[w.material])
		draw_rect(r, Color("9aabb7"), false, 1)
		var ratio: float = w.hp / w.max
		if ratio < 0.95: draw_rect(Rect2(r.position, Vector2(r.size.x * ratio, 3)), GOLD)
		if w.movable: draw_line(r.position + Vector2(5, 5), r.end - Vector2(5, 5), Color("b7a68a"), 2)
	for d in debris:
		var p: Vector2 = d.pos
		var size: float = d.size
		var c: Color = d.color
		c.a = minf(1.0, d.life * 2)
		draw_rect(Rect2(p, Vector2(size, size)), c)
	for b in bullets:
		draw_circle(b.pos, 3, GOLD)
		draw_line(b.pos, b.pos - b.vel * 0.015, GOLD, 2)
	for e in enemies:
		if e.alive: draw_enemy(e)
	for i in range(trail.size() - 1):
		var alpha: float = 1.0 - float(i) / trail.size()
		draw_line(trail[i], trail[i + 1], Color(1, 0.25, 0.22, alpha * 0.55), alpha * 19 + 1, true)
	for r in rings:
		var progress: float = 1.0 - r.life / 0.3
		var color: Color = r.color
		color.a = (1.0 - progress) * 0.8
		draw_arc(r.pos, 6 + r.radius * progress, 0, TAU, 40, color, 2, true)
	if laser:
		var origin: Vector2 = pos + Vector2(facing * 4, -9)
		draw_line(origin, beam_end, Color(1, 0.12, 0.10, 0.22), 17, true)
		draw_line(origin, beam_end, RED, 6, true)
		draw_line(origin, beam_end, Color("fff3df"), 2, true)
		if beam_end.distance_to(origin) < 1090: draw_circle(beam_end, 5, GOLD)
	if lightning:
		for i in range(arcs.size() - 1): draw_arc_lightning(arcs[i], arcs[i + 1], i)
	draw_player()
	if held != null: draw_line(pos, held.pos, Color(1, 0.8, 0.5, 0.35), 2)
	draw_set_transform(Vector2.ZERO)

func draw_enemy(e) -> void:
	var c: Color = Color("687c88")
	if e.kind == 2: c = Color("927d60")
	if e.kind == 3: c = Color("7399a4")
	if e.flash > 0: c = Color("ffe3be")
	var r: float = e.radius
	var p: Vector2 = e.pos
	if e.kind == 0 or e.kind == 3:
		draw_colored_polygon(PackedVector2Array([p + Vector2(-r, 0), p + Vector2(-r * 0.45, -r * 0.65), p + Vector2(r * 0.45, -r * 0.65), p + Vector2(r, 0), p + Vector2(r * 0.5, r * 0.6), p + Vector2(-r * 0.5, r * 0.6)]), c)
		draw_line(p + Vector2(-r, 0), p + Vector2(-r * 1.5, 4), c, 5)
		draw_line(p + Vector2(r, 0), p + Vector2(r * 1.5, 4), c, 5)
	else:
		draw_rect(Rect2(p - Vector2(r * 0.75, r * 0.7), Vector2(r * 1.5, r * 1.05)), c)
		draw_rect(Rect2(p - Vector2(r * 0.38, r), Vector2(r * 0.76, r * 0.5)), c.lightened(0.15))
		for dx in [-0.55, 0.55]:
			draw_line(p + Vector2(dx * r, 5), p + Vector2(dx * r, r), c, r * 0.35)
	draw_rect(Rect2(p - Vector2(8, 4), Vector2(16, 4)), RED if e.stun <= 0 else BLUE)
	draw_rect(Rect2(p - Vector2(r, r + 12), Vector2(r * 2, 3)), Color("252b30"))
	draw_rect(Rect2(p - Vector2(r, r + 12), Vector2(r * 2 * clampf(e.hp / e.max_hp, 0, 1), 3)), GOLD)

func draw_arc_lightning(a: Vector2, b: Vector2, index: int) -> void:
	var points := PackedVector2Array([a])
	var direction: Vector2 = (b - a).normalized()
	var normal: Vector2 = direction.orthogonal()
	for j in range(1, 10):
		var t: float = j / 10.0
		points.append(a.lerp(b, t) + normal * sin(time * 92 + j * 7 + index) * 13.0 * sin(t * PI))
	points.append(b)
	draw_polyline(points, Color(0.2, 0.55, 1, 0.28), 13, true)
	draw_polyline(points, BLUE, 4, true)
	draw_polyline(points, Color.WHITE, 1.4, true)

func draw_player() -> void:
	var angle: float = 0.0
	if vel.length() > 12:
		var target: float = wrapf(vel.angle() + PI / 2.0, -PI, PI)
		angle = target * clampf(vel.length() / 900.0, 0.0, 1.0)
	var hover: float = sin(time * 3.5) * 2.0 if vel.length() < 15 else 0.0
	draw_set_transform(pos - cam + shake_offset + Vector2(0, hover), angle)
	draw_circle(Vector2(0, -12), 9, Color("d0b6a3"))
	draw_rect(Rect2(-9, -20, 18, 6), Color("29292e"))
	draw_colored_polygon(PackedVector2Array([Vector2(-8, -4), Vector2(8, -4), Vector2(6, 14), Vector2(-6, 14)]), Color("5e6871"))
	draw_line(Vector2(-7, -2), Vector2(-10, 13), Color("5e6871"), 5)
	draw_line(Vector2(7, -2), Vector2(10, 13), Color("5e6871"), 5)
	draw_line(Vector2(-4, 12), Vector2(-5, 24), Color("343d48"), 6)
	draw_line(Vector2(4, 12), Vector2(5, 24), Color("343d48"), 6)
	draw_line(Vector2(-5, -12), Vector2(5, -12), RED, 2.5)
	draw_set_transform(-cam + shake_offset)
