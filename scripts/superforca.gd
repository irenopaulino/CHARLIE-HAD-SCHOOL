extends RefCounted
# Superstrength: manual grab, carry and physically swept throws.
var game
var held_wreck: Dictionary = {}
var message: String = ""
var message_left: float = 0.0
const REACH: float = 125.0
const MIN_HIT: float = 420.0
const MAX_SPEED: float = 22000.0
const BALLISTIC_SPEED: float = 18000.0
const BLAST_MIN: float = 3500.0
var blast_shake: float = 0.0
var blast_left: float = 0.0
var blast_duration: float = 0.0
var blast_clock: float = 0.0
var blast_waves: Array[Dictionary] = []
var streaks: Array[Dictionary] = []
const SWIPE_MIN: float = 14.0
var touch_id: int = -1
var touch_start: Vector2 = Vector2.ZERO
var swipe_aim: Vector2 = Vector2.ZERO
var key_grip: bool = false
var command_gesture: bool = false
var smash_contacts: Dictionary = {}
var smash_wall_contacts: Dictionary = {}
var grip_aim: Vector2 = Vector2.RIGHT
const SMASH_MIN_SPEED: float = 600.0
const GOLD = Color("ffc079")

func reset() -> void:
	clear_gesture()
	held_wreck = {}
	message = ""
	message_left = 0.0
	blast_shake = 0.0
	blast_left = 0.0
	blast_duration = 0.0
	blast_clock = 0.0
	blast_waves.clear()
	streaks.clear()
	smash_contacts.clear()
	smash_wall_contacts.clear()

func holding() -> bool:
	return (game.held != null and game.held.alive) or (game.held_wall >= 0 and game.held_wall < game.walls.size() and game.walls[game.held_wall].alive) or not held_wreck.is_empty()

func armed() -> bool:
	return not command_gesture and (touch_id >= 0 or key_grip)

func wants_dash_capture() -> bool:
	return armed() and not holding()

func note(value: String) -> void:
	message = value
	message_left = 0.8

func direction(use_swipe: bool = true) -> Vector2:
	if use_swipe and swipe_aim != Vector2.ZERO: return swipe_aim
	if use_swipe and command_gesture: return grip_aim
	var right: Vector2 = game.joy(game.right_id)
	if right.length() > 0.12: return right.normalized()
	var left: Vector2 = game.joy(game.left_id)
	if left.length() > 0.1: return left.normalized()
	var aim: Vector2 = game.aim
	return aim.normalized() if aim.length_squared() > 0.001 else Vector2.RIGHT

func clear_gesture() -> void:
	touch_id = -1
	touch_start = Vector2.ZERO
	swipe_aim = Vector2.ZERO
	key_grip = false
	command_gesture = false

func begin_grip() -> void:
	# Ownership of a gesture is fixed at its beginning. Acquisition release
	# latches the payload; only a later gesture can drop or throw it.
	grip_aim = direction(false)
	command_gesture = holding()
	if not command_gesture: toggle()

func end_grip(canceled: bool) -> void:
	if not canceled and holding():
		if command_gesture:
			if swipe_aim != Vector2.ZERO: toggle()
			else: drop()
		else: note("AGARRADO - CLIQUE OU SWIPE")
	clear_gesture()

func press(id: int, point: Vector2) -> void:
	if touch_id >= 0 or key_grip: return
	touch_id = id
	touch_start = point
	swipe_aim = Vector2.ZERO
	begin_grip()

func drag(id: int, point: Vector2) -> void:
	if touch_id != id or not command_gesture: return
	var offset: Vector2 = (point - touch_start) / maxf(game.presentation_controls,0.01)
	# Preserve the last intentional direction even if the finger returns to neutral.
	if offset.length() >= SWIPE_MIN: swipe_aim = offset.normalized()

func release(id: int, point: Vector2, canceled: bool = false) -> void:
	if touch_id != id: return
	drag(id, point)
	end_grip(canceled)

func keyboard(pressed: bool) -> void:
	if touch_id >= 0: return
	if pressed and not key_grip:
		key_grip = true
		touch_start = game.get_global_mouse_position()
		swipe_aim = Vector2.ZERO
		begin_grip()
	elif not pressed and key_grip:
		keyboard_motion(game.get_global_mouse_position())
		end_grip(false)

func keyboard_motion(point: Vector2) -> void:
	if not key_grip or not command_gesture: return
	var offset: Vector2 = point-touch_start
	if offset.length() >= SWIPE_MIN: swipe_aim = offset.normalized()

func drop() -> void:
	smash_contacts.clear()
	smash_wall_contacts.clear()
	if game.held != null:
		game.held.stun = maxf(game.held.stun, 0.3)
		game.held.vel = Vector2.ZERO
		game.held.throw_active = false
		game.held.throw_hits.clear()
		game.held = null
	if game.held_wall >= 0:
		var w: Dictionary = game.walls[game.held_wall]
		w.vel = Vector2.ZERO
		game.held_wall = -1
	held_wreck = {}
	note("OBJETO SOLTO")

func mass_of(w: Dictionary) -> float:
	return clampf(w.rect.size.x * w.rect.size.y / 2200.0 * (1.0 + float(w.material) * 0.45), 0.6, 5.0)

func visible(from: Vector2, to: Vector2, ignore: int = -1) -> bool:
	var delta: Vector2 = to - from
	var length: float = delta.length()
	if length <= 0.001: return true
	for i in range(game.walls.size()):
		if i == ignore: continue
		var w: Dictionary = game.walls[i]
		if not w.alive or w.flying: continue
		var hit: float = game.ray_rect(from, delta / length, w.rect, length)
		if hit >= 0.0 and hit < length - 0.01: return false
	return true

func score(at: Vector2, aim: Vector2, radius: float = 0.0) -> float:
	var offset: Vector2 = at - game.pos
	var distance: float = offset.length()
	# Keep original centre reach; rank the actual graspable surface and intention.
	if distance > REACH: return INF
	var alignment: float = offset.normalized().dot(aim) if distance > 0.001 else 1.0
	return maxf(0.0,distance-minf(radius,35.0)*0.5)+(1.0-alignment)*55.0

func candidate() -> Dictionary:
	var aim: Vector2 = direction()
	var best: Dictionary = {}
	var cost: float = INF
	for e in game.enemies:
		if not e.alive or e.role == "magnetic" or not game.can_grab_target(e): continue
		var value: float = score(e.pos, aim, e.radius)
		if value < cost and visible(game.pos, e.pos):
			cost = value
			best = {"kind": "robot", "actor": e, "pos": e.pos, "radius": e.radius}
	for i in range(game.walls.size()):
		var w: Dictionary = game.walls[i]
		if not w.alive or not w.movable or w.fixed or w.get("laser_only", false): continue
		var at: Vector2 = w.rect.get_center()
		var value: float = score(at, aim, minf(w.rect.size.x,w.rect.size.y)*0.5)
		if value < cost and visible(game.pos, at, i):
			cost = value
			best = {"kind": "object", "index": i, "pos": at, "radius": w.rect.size.length() * 0.5}
	for w in game.wrecks:
		if not w.get("grabbable", false): continue
		var value: float = score(w.pos, aim, float(w.radius)*0.65)
		if value < cost and visible(game.pos, w.pos):
			cost = value
			best = {"kind": "wreck", "wreck": w, "pos": w.pos, "radius": w.radius * 0.65}
	return best

func launch_velocity(mass: float, base: float) -> Vector2:
	var speed: float = base / pow(maxf(1.0, mass), 0.18)
	var axis: Vector2 = direction()
	# Inherit forward momentum only: a perpendicular dash never bends a deliberate throw.
	var forward: float = maxf(0.0,game.vel.dot(axis))*0.45
	return axis*minf(MAX_SPEED,speed+forward)

func release_fx(at: Vector2, velocity: Vector2, mass: float) -> void:
	var dir: Vector2 = velocity.normalized()
	game.ring(at, 85.0 + minf(mass, 5.0) * 18.0, GOLD)
	game.burst(at, -dir * 420.0, GOLD, 12)
	game.sound(game.dash_sound, -5.0, clampf(1.35 - mass * 0.10, 0.75, 1.3))
	game.sound(game.impact_sound, -23.0, clampf(1.10 - mass * 0.06, 0.72, 1.1))
	game.camera_kick = (game.camera_kick - dir * 3.0).limit_length(10.0)
	game.haptic(0.55)
	note("ARREMESSO")

func toggle() -> void:
	if holding():
		smash_contacts.clear()
		smash_wall_contacts.clear()
	if game.held != null:
		var actor = game.held
		game.held = null
		if not actor.alive: return
		actor.vel = launch_velocity(actor.mass, BALLISTIC_SPEED)
		actor.stun = maxf(actor.stun, 0.9)
		actor.hit_pause = 0.0
		actor.throw_active = true
		actor.throw_hits.clear()
		release_fx(actor.pos, actor.vel, actor.mass)
		return
	if game.held_wall >= 0:
		var index: int = game.held_wall
		game.held_wall = -1
		if index >= game.walls.size() or not game.walls[index].alive: return
		var w: Dictionary = game.walls[index]
		var mass: float = mass_of(w)
		w.vel = launch_velocity(mass, BALLISTIC_SPEED)
		w.flying = true
		w.throw_hits = {}
		release_fx(w.rect.get_center(), w.vel, mass)
		return
	if not held_wreck.is_empty():
		var w: Dictionary = held_wreck
		held_wreck = {}
		w.vel = launch_velocity(w.mass, BALLISTIC_SPEED)
		w.throw_active = true
		w.throw_hits = {}
		w.life = game.WRECK_LIFETIME
		w.spin = clampf(w.vel.x / 90.0, -12.0, 12.0)
		release_fx(w.pos, w.vel, w.mass)
		return
	var picked: Dictionary = candidate()
	if picked.is_empty():
		note("DASH PARA CAPTURAR" if armed() else "SEM ALVO AO ALCANCE")
		return
	acquire(picked)

# Shared acquisition preserves the approved tap/hold/release behavior.
func acquire(picked: Dictionary) -> void:
	smash_contacts.clear()
	smash_wall_contacts.clear()
	match picked.kind:
		"robot":
			game.held = picked.actor
			game.held.vel = Vector2.ZERO
			game.held.throw_active = false
			game.held.throw_hits.clear()
			game.held.hit_pause = 0.0
			game.held.attack_windup = 0.0
		"object":
			game.held_wall = picked.index
			game.walls[game.held_wall].flying = true
			game.walls[game.held_wall].vel = Vector2.ZERO
			game.walls[game.held_wall].throw_hits = {}
		"wreck":
			held_wreck = picked.wreck
			held_wreck.throw_active = false
			held_wreck.vel = Vector2.ZERO
			held_wreck.throw_hits = {}
	game.ring(picked.pos, picked.radius + 22.0, GOLD)
	game.sound(game.impact_sound, -15.0, 1.24)
	game.haptic(0.48)
	note("ROBO AGARRADO" if picked.kind == "robot" else ("CARCACA AGARRADA" if picked.kind == "wreck" else "OBJETO AGARRADO"))
	carry()

# Evaluate real swept contact before the ordinary dash applies damage.
# No attraction, teleport of Charlie, or steering changes.
func dash_capture(start: Vector2, motion: Vector2, surface_fraction: float, surface_wall: int) -> Dictionary:
	if not wants_dash_capture() or motion.length_squared() <= 0.000001: return {}
	var distance: float = motion.length()
	var axis: Vector2 = motion / distance
	var limit: float = minf(1.0, surface_fraction) * distance
	var best: Dictionary = {}
	var closest: float = limit + 0.0001
	var blocker: float = INF
	for e in game.enemies:
		if not e.alive or e == game.held: continue
		var at: float = game.ray_circle(start, axis, e.pos, e.radius + game.PLAYER_R, limit)
		if at < 0.0: continue
		if e.role == "magnetic" or not game.can_grab_target(e):
			if e.role == "magnetic" or e.impact_lock <= 0.0:
				blocker = minf(blocker, at)
			continue
		if at < closest and visible(start + axis * at, e.pos):
			closest = at
			best = {"kind": "robot", "actor": e, "pos": e.pos, "radius": e.radius}
	if surface_wall >= 0 and surface_fraction <= 1.0:
		var w: Dictionary = game.walls[surface_wall]
		var at: float = surface_fraction * distance
		if at <= closest and w.alive and w.movable and not w.fixed and not w.get("laser_only", false):
			closest = at
			best = {"kind": "object", "index": surface_wall, "pos": w.rect.get_center(), "radius": w.rect.size.length() * 0.5}
	for w in game.wrecks:
		if not w.get("grabbable", false): continue
		var radius: float = float(w.radius) * 0.65
		var at: float = game.ray_circle(start, axis, w.pos, radius + game.PLAYER_R, limit)
		if at >= 0.0 and at < closest and visible(start + axis * at, w.pos):
			closest = at
			best = {"kind": "wreck", "wreck": w, "pos": w.pos, "radius": radius}
	if best.is_empty() or blocker <= closest: return {}
	if surface_fraction <= 1.0 and best.kind != "object" and closest >= limit - 0.0001: return {}
	best.fraction = clampf(closest / distance, 0.0, 1.0)
	return best

func expanded(w: Dictionary, half: Vector2) -> Rect2:
	return Rect2(w.rect.position - half, w.rect.size + half * 2.0)

func carry_clear(from: Vector2, to: Vector2, half: Vector2, ignore: int) -> bool:
	if to.x < half.x or to.y < half.y or to.x > game.world_size.x - half.x or to.y > game.world_floor - half.y: return false
	if not visible(game.pos, to, ignore): return false
	for i in range(game.walls.size()):
		if i == ignore: continue
		var w: Dictionary = game.walls[i]
		if not w.alive or w.flying: continue
		var bounds: Rect2 = expanded(w, half)
		if bounds.grow(-0.05).has_point(to): return false
		var hit: Vector3 = game.player_wall_hit(from, to - from, bounds)
		if hit.x <= 1.0 and from.distance_to(to) > 0.01: return false
	return true

func carry_position(from: Vector2, half: Vector2, ignore: int = -1) -> Vector2:
	# Aim gestures never swing the load or steer the meteor.
	var aim: Vector2 = game.vel.normalized() if game.boost and game.vel.length() > 450.0 else direction(false)
	var distance: float = maxf(half.x, half.y) + game.PLAYER_R + 12.0
	for angle in [0.0, -0.65, 0.65, -1.35, 1.35, PI]:
		var to: Vector2 = game.pos + aim.rotated(angle) * distance
		if carry_clear(from, to, half, ignore): return to
	return from

func carry() -> void:
	if game.held != null:
		var e = game.held
		if not e.alive: game.held = null
		else:
			e.pos = carry_position(e.pos, Vector2.ONE * e.radius)
			e.vel = Vector2.ZERO
			e.attack_windup = 0.0
			if game.pos.distance_to(e.pos) > REACH + e.radius or not visible(game.pos, e.pos):
				e.stun = maxf(e.stun, 0.3)
				game.held = null
				note("OBJETO SOLTO")
	if game.held_wall >= 0:
		var i: int = game.held_wall
		if i >= game.walls.size() or not game.walls[i].alive: game.held_wall = -1
		else:
			var w: Dictionary = game.walls[i]
			var half: Vector2 = w.rect.size * 0.5
			var at: Vector2 = carry_position(w.rect.get_center(), half, i)
			w.rect = Rect2(at - half, w.rect.size)
			if game.pos.distance_to(at) > REACH + maxf(half.x, half.y) or not visible(game.pos, at, i):
				w.vel = Vector2.ZERO
				w.throw_hits = {}
				game.held_wall = -1
				note("OBJETO SOLTO")
	if not held_wreck.is_empty():
		held_wreck.pos = carry_position(held_wreck.pos, Vector2.ONE * float(held_wreck.radius) * 0.65)
		held_wreck.vel = Vector2.ZERO
		held_wreck.life = game.WRECK_LIFETIME
		if game.pos.distance_to(held_wreck.pos) > REACH + float(held_wreck.radius) or not visible(game.pos, held_wreck.pos):
			held_wreck = {}
			note("OBJETO SOLTO")

# SMASH uses the actual carried shape and its swept path, not an aura.
func payload() -> Dictionary:
	if game.held != null and game.held.alive:
		var e = game.held
		return {"pos": e.pos, "half": Vector2.ONE * e.radius, "mass": e.mass, "wall": -1, "material": 2}
	if game.held_wall >= 0 and game.held_wall < game.walls.size():
		var w: Dictionary = game.walls[game.held_wall]
		if w.alive: return {"pos": w.rect.get_center(), "half": w.rect.size * 0.5, "mass": mass_of(w), "wall": game.held_wall, "material": w.material}
	if not held_wreck.is_empty():
		return {"pos": held_wreck.pos, "half": Vector2.ONE * float(held_wreck.radius) * 0.65, "mass": held_wreck.mass, "wall": -1, "material": 2}
	return {}

func smash_damage(speed: float, mass: float, extent: float) -> float:
	var ratio: float = clampf(speed / game.meteor_speed, 0.0, 1.0)
	return minf(1100.0, 150.0 + (260.0 + 125.0 * mass + 3.0 * extent) * ratio * ratio)

func smash_step(before: Dictionary, player_motion: Vector2) -> void:
	var after: Dictionary = payload()
	if after.is_empty():
		smash_contacts.clear()
		return
	var half: Vector2 = after.half
	var extent: float = maxf(half.x, half.y)
	# A target stays latched only while the load or Charlie remains in contact.
	for id in smash_contacts.keys():
		var e = smash_contacts[id]
		if not e.alive or (e.pos.distance_to(after.pos) > half.length() + e.radius + 8.0 and e.pos.distance_to(game.pos) > game.PLAYER_R + e.radius + 8.0):
			smash_contacts.erase(id)
	if before.is_empty() or not game.boost or game.vel.length() < SMASH_MIN_SPEED or player_motion.length_squared() <= 0.000001: return
	var motion: Vector2 = after.pos - before.pos
	var length: float = motion.length()
	if length <= 0.001: return
	var axis: Vector2 = motion / length
	var travel_dir: Vector2 = player_motion.normalized()
	if motion.dot(travel_dir) <= 0.0: return
	var speed: float = game.vel.length()
	var hits: Array[Dictionary] = []
	for e in game.enemies:
		if not e.alive or e == game.held or not game.combat_accepts(e,"smash") or e.impact_lock > 0.0 or smash_contacts.has(e.get_instance_id()): continue
		var at: float
		if after.wall >= 0:
			var center: Vector2=game.actor_hit_center(e,"smash")
			var radius: float=game.actor_hit_radius(e,"smash")
			var bounds:=Rect2(center-half-Vector2.ONE*radius,(half+Vector2.ONE*radius)*2.0)
			at = 0.0 if bounds.has_point(before.pos) else game.ray_rect(before.pos, axis, bounds, length)
		else:
			at = game.ray_circle(before.pos,axis,game.actor_hit_center(e,"smash"),extent+game.actor_hit_radius(e,"smash"),length)
		if at < 0.0: continue
		var contact_pos: Vector2 = before.pos + axis * at
		if not visible(contact_pos, e.pos, after.wall) or not visible(game.pos, e.pos, after.wall): continue
		hits.append({"at": at, "actor": e, "contact": contact_pos})
	hits.sort_custom(func(a, b): return a.at < b.at)
	for hit in hits:
		var e = hit.actor
		if not e.alive: continue
		smash_contacts[e.get_instance_id()] = e
		e.impact_lock = 0.22
		var impulse: Vector2 = travel_dir * minf(2600.0, speed * (0.65 + float(after.mass) * 0.28) / maxf(e.mass, 0.5))
		game.hurt(e, smash_damage(speed, after.mass, extent), impulse,false,"smash")
		contact(e.pos, speed, after.mass, travel_dir, e, after.material)
		# Independent cinematic calibration for real meteor velocity.
		blast(hit.contact, BALLISTIC_SPEED * clampf(speed / game.meteor_speed, 0.25, 1.0), after.mass, extent, travel_dir, after.material)
		if e.alive and game.can_grab_target(e) and e.vel.length() > 600.0:
			e.throw_active = true
			e.throw_hits.clear()
			if game.held != null: e.throw_hits[game.held.get_instance_id()] = true
			e.stun = maxf(e.stun, 0.8)
			e.attack_windup = 0.0
		note("SMASH")

# Forward load is an actual ram. Sweep its projected translation before carry()
# chooses a safe pose. Never grant damage to a cosmetic swing or beyond a solid face.
func ram_walls(before: Dictionary, player_motion: Vector2, damaged_walls: Dictionary) -> void:
	if before.is_empty() or not holding():
		smash_wall_contacts.clear()
		return
	var half: Vector2 = before.half
	var start: Vector2 = before.pos
	for index in smash_wall_contacts.keys():
		if index >= game.walls.size() or not game.walls[index].alive or not expanded(game.walls[index],half).grow(12.0).has_point(start):
			smash_wall_contacts.erase(index)
	if not game.boost or game.vel.length()<SMASH_MIN_SPEED or player_motion.length_squared()<0.000001: return
	var axis: Vector2 = player_motion.normalized()
	var forward: Vector2 = start-(game.pos-player_motion)
	if forward.length_squared()<1.0 or forward.normalized().dot(axis)<0.75: return
	var remaining: Vector2 = player_motion
	for iteration in range(6):
		if remaining.length_squared()<0.000001: break
		var fraction: float = 2.0
		var hit_index: int = -1
		var normal: Vector2 = Vector2.ZERO
		for k in range(2):
			if absf(remaining[k])<0.000001: continue
			var limit: float = (game.world_size.x if k==0 else game.world_floor)-half[k] if remaining[k]>0.0 else half[k]
			var edge: float = (limit-start[k])/remaining[k]
			if edge>=-0.0001 and edge<=1.0 and edge<fraction:
				fraction=maxf(0.0,edge)
				hit_index=-1
		for index in range(game.walls.size()):
			if index==int(before.wall): continue
			var wall: Dictionary = game.walls[index]
			if not wall.alive or wall.flying: continue
			var hit: Vector3 = game.player_wall_hit(start,remaining,expanded(wall,half))
			if hit.x<=1.0 and hit.x<fraction:
				fraction=hit.x
				hit_index=index
				normal=Vector2(hit.y,hit.z)
		if hit_index<0: break
		var wall: Dictionary = game.walls[hit_index]
		# Fixed or laser-only geometry always stops the ram; no damage behind it.
		if wall.fixed or wall.get("laser_only",false): break
		if damaged_walls.has(hit_index) or smash_wall_contacts.has(hit_index): break
		var normal_speed: float = maxf(0.0,-game.vel.dot(normal))
		if normal_speed<SMASH_MIN_SPEED: break
		smash_wall_contacts[hit_index]=true
		damaged_walls[hit_index]=true
		var contact_at: Vector2 = start+remaining*fraction
		var extent: float = maxf(half.x,half.y)
		wall.hp -= smash_damage(normal_speed,float(before.mass),extent)
		if wall.hp<=0.0:
			game.break_wall(wall,axis,normal_speed)
			blast(contact_at,BALLISTIC_SPEED*clampf(normal_speed/game.meteor_speed,0.25,1.0),before.mass,extent,axis,wall.material)
			note("SMASH")
			start=contact_at
			remaining*=1.0-fraction
		else:
			contact(contact_at,normal_speed,before.mass,axis,null,wall.material)
			note("SMASH")
			break

# Earliest swept contact. Solid geometry wins ties against robots.
func trace(start: Vector2, motion: Vector2, half: Vector2, source, source_wall: int, hits: Dictionary) -> Dictionary:
	var result: Dictionary = {"fraction": 2.0, "kind": "", "normal": Vector2.ZERO}
	for axis in range(2):
		var amount: float = motion[axis]
		if absf(amount) < 0.000001: continue
		var limit: float = (game.world_size.x if axis == 0 else game.world_floor) - half[axis] if amount > 0.0 else half[axis]
		var fraction: float = (limit - start[axis]) / amount
		if fraction >= -0.0001 and fraction <= 1.0 and fraction < result.fraction:
			var normal: Vector2 = Vector2.ZERO
			normal[axis] = -signf(amount)
			result = {"fraction": maxf(0.0, fraction), "kind": "edge", "normal": normal}
	for i in range(game.walls.size()):
		if i == source_wall: continue
		var w: Dictionary = game.walls[i]
		if not w.alive or w.flying: continue
		var hit: Vector3 = game.player_wall_hit(start, motion, expanded(w, half))
		if hit.x <= 1.0 and hit.x < result.fraction:
			result = {"fraction": hit.x, "kind": "wall", "normal": Vector2(hit.y, hit.z), "index": i}
	var length: float = motion.length()
	if length <= 0.001: return result
	for e in game.enemies:
		if not e.alive or e == source or e == game.held or hits.has(e.get_instance_id()): continue
		if e.role != "magnetic" and e.impact_lock > 0.0: continue
		var hit: float
		if source_wall >= 0:
			# Rectangular modules use separate horizontal/vertical extents.
			var center: Vector2=game.actor_hit_center(e,"throw")
			var radius: float=game.actor_hit_radius(e,"throw")
			var bounds:=Rect2(center-half-Vector2.ONE*radius,(half+Vector2.ONE*radius)*2.0)
			hit = game.ray_rect(start,motion/length,bounds,length)
		else:
			hit = game.ray_circle(start,motion/length,game.actor_hit_center(e,"throw"),game.actor_hit_radius(e,"throw")+maxf(half.x,half.y),length)
		if hit >= 0.0 and hit / length < result.fraction:
			var normal: Vector2 = (start+motion*(hit/length)-game.actor_hit_center(e,"throw")).normalized()
			if normal == Vector2.ZERO: normal = -motion.normalized()
			result = {"fraction": hit / length, "kind": "robot", "normal": normal, "actor": e}
	return result

func damage(speed: float, mass: float) -> float:
	return clampf(45.0 + 200.0 * mass * pow(speed / 1550.0, 2.0), 45.0, 650.0)

# Dedicated ballistic presentation. No changes to other powers, world time or controls.
func tick_fx(dt: float) -> void:
	blast_clock += dt
	blast_left = maxf(0.0, blast_left - dt)
	for i in range(blast_waves.size() - 1, -1, -1):
		blast_waves[i].age += dt
		if blast_waves[i].age >= blast_waves[i].duration: blast_waves.remove_at(i)
	for i in range(streaks.size() - 1, -1, -1):
		streaks[i].life -= dt
		if streaks[i].life <= 0.0: streaks.remove_at(i)

func camera_offset() -> Vector2:
	if blast_left <= 0.0 or blast_duration <= 0.0: return Vector2.ZERO
	var envelope: float = pow(blast_left / blast_duration, 1.7)
	return Vector2(sin(blast_clock * 87.0) + cos(blast_clock * 43.0) * 0.3, cos(blast_clock * 103.0) + sin(blast_clock * 57.0) * 0.3) * blast_shake * envelope * game.camera_fx_scale

func ballistic_streak(from: Vector2, to: Vector2, speed: float, mass: float) -> void:
	if speed < BLAST_MIN or from.distance_squared_to(to) < 4.0: return
	if streaks.size() >= 24: streaks.pop_front()
	streaks.append({"from": from, "to": to, "life": 0.085, "width": clampf(sqrt(mass) * 5.0, 3.0, 13.0)})

func blast(at: Vector2, speed: float, mass: float, extent: float, dir: Vector2, material: int = 2) -> void:
	if speed < BLAST_MIN: return
	# Mass and physical extent both drive the visual scale; monotonic and bounded.
	var size: float = clampf(extent / 24.0, 0.65, 2.5)
	var weight: float = clampf(sqrt(maxf(mass, 0.1)) * 0.75 + size * 0.25, 0.65, 2.6)
	var energy: float = clampf(speed / BALLISTIC_SPEED, 0.35, 1.2)
	var strength: float = weight * energy
	var amplitude: float = clampf(18.0 + strength * 31.0, 22.0, 92.0)
	var duration: float = clampf(0.24 + strength * 0.30, 0.30, 0.95)
	if amplitude >= blast_shake * pow(blast_left / maxf(blast_duration, 0.001), 1.7):
		blast_shake = amplitude
		blast_duration = duration
		blast_left = duration
	if blast_waves.size() >= 8: blast_waves.pop_front()
	blast_waves.append({"pos": at, "age": 0.0, "duration": duration, "radius": 180.0 + strength * 260.0, "power": strength})
	game.burst(at, dir * 650.0, GOLD, clampi(int(14.0 + strength * 22.0), 20, 72))
	game.burst(at, Vector2.ZERO, Color("fff0c2"), clampi(int(8.0 + strength * 12.0), 12, 40))
	game.burst(at, -dir * 180.0, Color("82766b"), clampi(int(10.0 + strength * 16.0), 14, 48))
	game.sound(game.impact_sound, -4.0, clampf(0.92 - strength * 0.19, 0.48, 0.85))
	game.sound(game.impact_sound, -9.0, 1.18 + float(material) * 0.08)
	game.haptic(1.0)

func draw_ballistic_fx() -> void:
	for streak in streaks:
		var alpha: float = clampf(streak.life / 0.085, 0.0, 1.0)
		game.draw_line(streak.from, streak.to, Color(1.0, 0.58, 0.25, alpha * 0.18), streak.width * 2.5, true)
		game.draw_line(streak.from, streak.to, Color(1.0, 0.91, 0.73, alpha * 0.85), streak.width, true)
	for wave in blast_waves:
		var progress: float = clampf(wave.age / wave.duration, 0.0, 1.0)
		var fade: float = 1.0 - progress
		var radius: float = 12.0 + float(wave.radius) * (1.0 - pow(fade, 2.4))
		game.draw_arc(wave.pos, radius, 0.0, TAU, 64, Color(1.0, 0.68, 0.32, fade * 0.72), 3.0 + float(wave.power) * 2.0 * fade, true)
		game.draw_arc(wave.pos, radius * 0.72, 0.0, TAU, 48, Color(1.0, 0.92, 0.75, fade * 0.42), 2.0, true)
		var core: float = maxf(0.0, 1.0 - progress * 5.0)
		if core > 0.0:
			game.draw_circle(wave.pos, (22.0 + float(wave.power) * 28.0) * (1.0 + progress * 3.0), Color(1.0, 0.65, 0.27, core * 0.48))
			game.draw_circle(wave.pos, (10.0 + float(wave.power) * 12.0) * core, Color(1.0, 0.95, 0.81, core * 0.9))

func contact(at: Vector2, speed: float, mass: float, dir: Vector2, target = null, material: int = 2) -> void:
	var power: float = clampf(speed / 1800.0 * sqrt(mass), 0.25, 1.0)
	var color: Color = [Color("ae916f"), Color("9aabb7"), GOLD][clampi(material, 0, 2)]
	var pause: float = game.enemy_impact_pause(target.kind, power) if target != null else 0.0
	game.impact(at, power, color, pause, target, dir)
	game.burst(at, dir * speed * 0.18, color, 5 + int(power * 9.0))
	if power > 0.65:
		game.sound(game.impact_sound, -14.0, 0.65 + float(material) * 0.12)
		game.haptic(power)

func flight(start: Vector2, velocity: Vector2, half: Vector2, mass: float, dt: float, source, source_wall: int, hits: Dictionary) -> Dictionary:
	var at: Vector2 = start
	var v: Vector2 = velocity.limit_length(MAX_SPEED)
	var left: float = dt
	var self_damage: float = 0.0
	var hard_stop: bool = false
	for iteration in range(6):
		if left <= 0.00001 or v.length_squared() <= 1.0: break
		var travel: Vector2 = v * left
		var hit: Dictionary = trace(at, travel, half, source, source_wall, hits)
		if hit.fraction > 1.0:
			ballistic_streak(at, at + travel, v.length(), mass)
			at += travel
			break
		ballistic_streak(at, at + travel * float(hit.fraction), v.length(), mass)
		at += travel * float(hit.fraction)
		left *= 1.0 - float(hit.fraction)
		var speed: float = v.length()
		var dir: Vector2 = v.normalized()
		var normal: Vector2 = hit.normal
		if hit.kind == "robot":
			var e = hit.actor
			if not game.combat_accepts(e,"throw"):
				contact(at, speed, mass, dir)
				blast(at, speed, mass, maxf(half.x, half.y), dir)
				v = v.bounce(normal) * 0.26 if v.dot(normal) < 0.0 else -v * 0.26
				at += normal * 0.05
				hard_stop = true
				break
			hits[e.get_instance_id()] = true
			if speed < MIN_HIT: continue
			var transferred: Vector2 = (v * clampf(0.70 * mass / maxf(e.mass, 0.5), 0.22, 0.95)).limit_length(2600.0)
			e.impact_lock = 0.25
			game.hurt(e, damage(speed, mass), transferred,false,"throw")
			contact(at, speed, mass, dir, e)
			blast(at, speed, mass, maxf(half.x, half.y), dir)
			if e.alive and game.can_grab_target(e) and e.vel.length() > 600.0:
				e.throw_active = true
				e.throw_hits.clear()
				if source != null: e.throw_hits[source.get_instance_id()] = true
				e.stun = maxf(e.stun, 0.8)
				e.attack_windup = 0.0
			self_damage += damage(speed, minf(e.mass, mass)) * 0.16
			v *= clampf(0.80 - e.mass / (mass + e.mass) * 0.35, 0.42, 0.78)
			continue
		var normal_speed: float = maxf(0.0, -v.dot(normal))
		if hit.kind == "wall":
			var w: Dictionary = game.walls[hit.index]
			if normal_speed >= MIN_HIT and not w.fixed and not w.get("laser_only", false):
				w.hp -= damage(normal_speed, mass)
				if w.hp <= 0.0:
					game.break_wall(w, dir, speed)
					blast(at, normal_speed, mass, maxf(half.x, half.y), dir, w.material)
					v *= 0.76
					self_damage += 12.0
					continue
		if normal_speed >= MIN_HIT:
			var material: int = int(game.walls[hit.index].material) if hit.kind == "wall" else 2
			contact(at, normal_speed, mass, dir, null, material)
			blast(at, normal_speed, mass, maxf(half.x, half.y), dir, material)
			self_damage += damage(normal_speed, mass) * 0.65
			hard_stop = true
		v = v.slide(normal) * 0.67 + normal * normal_speed * 0.24
		at += normal * 0.05
		if source_wall >= 0 and hard_stop: break
	return {"pos": at, "vel": v, "damage": self_damage, "hard_stop": hard_stop}

func flights(dt: float) -> void:
	# Snapshot at tick start: newly launched victims become projectiles next tick,
	# regardless of their position in the enemies array.
	var active_actors: Array = []
	for e in game.enemies:
		if e.alive and e != game.held and e.throw_active: active_actors.append(e)
	for e in active_actors:
		if not e.alive or e == game.held or not e.throw_active: continue
		if e.hit_pause > 0.0001:
			e.hit_pause = maxf(0.0, e.hit_pause - dt)
			continue
		var gravity: float = 450.0 if e.kind in [0, 3] else 850.0
		e.vel = (e.vel + Vector2(0.0, gravity * dt)) * exp(-dt * 0.45)
		var result: Dictionary = flight(e.pos, e.vel, Vector2.ONE * e.radius, e.mass, dt, e, -1, e.throw_hits)
		e.pos = result.pos
		e.vel = result.vel
		if result.damage > 0.0: game.hurt(e, result.damage,Vector2.ZERO,false,"throw")
		if e.vel.length() < MIN_HIT or not e.alive:
			e.throw_active = false
			e.throw_hits.clear()
			e.stun = maxf(e.stun, 0.35)
	for i in range(game.walls.size()):
		var w: Dictionary = game.walls[i]
		if not w.alive or not w.flying or i == game.held_wall: continue
		var v: Vector2 = (w.vel + Vector2(0.0, 800.0 * dt)) * exp(-dt * 0.38)
		var hits: Dictionary = w.get("throw_hits", {})
		var half: Vector2 = w.rect.size * 0.5
		var result: Dictionary = flight(w.rect.get_center(), v, half, mass_of(w), dt, null, i, hits)
		w.throw_hits = hits
		w.rect = Rect2(result.pos - half, w.rect.size)
		w.vel = result.vel
		# Collateral wear is gradual; hard impacts still shatter modules as before.
		w.hp -= float(result.damage)*0.12
		if result.hard_stop or w.hp<=0.0:
			game.break_wall(w,v.normalized(),v.length())
		elif w.vel.length() < 100.0 and w.rect.end.y >= game.world_floor - 1.0:
			w.flying = false
			w.vel = Vector2.ZERO
	for w in game.wrecks.duplicate():
		if not w.get("throw_active", false) or (not held_wreck.is_empty() and is_same(w,held_wreck)): continue
		var v: Vector2 = (w.vel + Vector2(0.0, 720.0 * dt)) * exp(-dt * 0.45)
		var hits: Dictionary = w.get("throw_hits", {})
		var result: Dictionary = flight(w.pos, v, Vector2.ONE * float(w.radius) * 0.65, w.mass, dt, null, -1, hits)
		w.pos = result.pos
		w.vel = result.vel
		w.throw_hits = hits
		w.angle += w.spin * dt
		if w.vel.length() < MIN_HIT:
			w.throw_active = false
			w.throw_hits = {}

func draw_feedback() -> void:
	var at: Vector2 = Vector2.ZERO
	var radius: float = 0.0
	if game.held != null and game.held.alive:
		at = game.held.pos
		radius = game.held.radius
	elif game.held_wall >= 0 and game.held_wall < game.walls.size() and game.walls[game.held_wall].alive:
		at = game.walls[game.held_wall].rect.get_center()
		radius = game.walls[game.held_wall].rect.size.length() * 0.5
	elif not held_wreck.is_empty():
		at = held_wreck.pos
		radius = float(held_wreck.radius) * 0.65
	else:
		var picked: Dictionary = candidate()
		if not picked.is_empty():
			for i in range(4):
				var angle: float = float(i) * PI * 0.5 + 0.24
				game.draw_arc(picked.pos, picked.radius + 5.0, angle, angle + 0.58, 8, Color(1.0, 0.75, 0.46, 0.55), 1.5)
	if radius > 0.0 and holding():
		var dir: Vector2 = (at - game.pos).normalized()
		var hand: Vector2 = at - dir * minf(radius, maxf(0.0, at.distance_to(game.pos) - 8.0))
		game.draw_line(game.pos + dir * 7.0, hand, Color("5e6871"), 5.0, true)
		game.draw_circle(hand, 4.0, Color("d0b6a3"))
		game.draw_arc(at, radius + 4.0, dir.angle() + PI - 0.5, dir.angle() + PI + 0.5, 12, GOLD, 2.0)
		var aim: Vector2 = direction()
		var tip: Vector2 = at + aim * (radius + 27.0)
		game.draw_line(tip - aim * 13.0, tip, GOLD, 2.0, true)
		game.draw_polyline(PackedVector2Array([tip - aim * 7.0 + aim.orthogonal() * 5.0, tip, tip - aim * 7.0 - aim.orthogonal() * 5.0]), GOLD, 2.0, true)
	for e in game.enemies:
		if e.alive and e.throw_active and e.vel.length() > MIN_HIT:
			game.draw_line(e.pos - e.vel.normalized() * e.radius, e.pos - e.vel.limit_length(2300.0) * 0.042, Color(1.0, 0.75, 0.46, 0.32), 4.0, true)
	for i in range(game.walls.size()):
		var w: Dictionary = game.walls[i]
		if w.alive and w.flying and i != game.held_wall and w.vel.length() > MIN_HIT:
			game.draw_line(w.rect.get_center(), w.rect.get_center() - w.vel.limit_length(2300.0) * 0.045, Color(1.0, 0.75, 0.46, 0.28), 4.0, true)
	for w in game.wrecks:
		if w.get("throw_active", false):
			game.draw_line(w.pos, w.pos - w.vel.limit_length(2300.0) * 0.045, Color(1.0, 0.75, 0.46, 0.28), 4.0, true)
