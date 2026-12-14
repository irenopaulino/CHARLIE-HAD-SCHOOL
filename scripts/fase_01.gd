extends "res://scripts/laboratorio.gd"

# Campaign is isolated from the approved sandbox. All flight and power math is inherited.
const LEVEL_SIZE := Vector2(11000, 2400)
const LEVEL_FLOOR: float = 2200.0
const SURFACE: float = 930.0
const BUNKER_ROOF: float = 1450.0
const INTRO_ZONE := Rect2(80, 80, 1110, 850)
const ARENA_A := Rect2(1300, 65, 1800, 865)
const SHAFT_ZONE := Rect2(4000, 970, 580, 1230)
const ARENA_B := Rect2(4700, 1500, 1850, 700)
const BOSS_ZONE := Rect2(8050, 1500, 2250, 700)
const ENERGY := Color("b798ff")
const HEALTH_MAX: float = 100.0
const ARMOR_HP: float = 780.0
const BOSS_HP: float = 2350.0
const BOSS_LAYERS := [450.0,300.0,550.0,1050.0]
const BOSS_HINTS := ["LASER - ESCUDO MAGNETICO","RAIO - CIRCUITO EXPOSTO","SUPERFORCA - ARREMESSE CARGAS","DASH - DESTRUA O NUCLEO"]
const BOSS_SUPPLY_RECT := Rect2(8650,1850,54,48)
const BOSS_LANE_HALF: float = 62.0
var boss_supply_wait: float = 0.0
var boss_lane_flash: float = 0.0
var boss_lane_at: float = 0.0
const STAGE_TITLES := ["AVANCE ATE A PRIMEIRA ARENA", "DESTRUA OS ROBOS DA ARENA", "DESCA PELO BUNKER", "ELIMINE A RESISTENCIA DO BUNKER", "DESTRUA OS DOIS RELES", "DERROTE O COLOSSO", "ALCANCE A SAIDA", "FASE CONCLUIDA"]
const A_WAVES := [[0, 0, 1, 1, 3, 0, 1, 2], [3, 3, 0, 1, 2, 2, 0, 1, 3, 0], [2, 2, 3, 3, 1, 0, 0, 3, 1, 2, 1, 0]]
const B_WAVES := [[1, 0, 1, 2, 0, 3, 3, 1, 0, 0, 3, 0, 3], [2, 0, 3, 1, 2, 3, 0, 1, 3, 0, 2], [0, 3, 2, 2, 1, 1, 3, 0, 3, 2, 1, 0, 3]]
# Each array is one squad: first index is its anchor, remaining indices are escorts.
# Indexes refer to the existing authored wave, not global enemy list indices.
const A_SQUADS := [
	[[0,1,4],[7,2,3,5,6]],
	[[0,1,2,3],[4,5,6,7,8,9]],
	[[0,2,4,5],[1,3,6,7],[9,8,10,11]]
]
const B_SQUADS := [
	[[3,0,1,2,4],[7,5,6,8],[9,10,11,12]],
	[[0,1,2,3],[4,5,6,7],[10,8,9]],
	[[2,0,1,4],[3,5,6,7],[9,8,10,11,12]]
]
const SQUAD_LINK_RANGE: float = 520.0
const SQUAD_ATTACK_BONUS: float = 0.18
var stage: int = 0
var encounter_wave: int = 0
var next_group: float = -1.0
var gates: Dictionary = {}
var relays: Array[int] = []
var health: float = HEALTH_MAX
var hit_grace: float = 0.0
var damage_flash: float = 0.0
var damage_cue: Dictionary = {}
var damage_cue_left: float = 0.0
var damage_totals: Dictionary={}
var damage_events: int=0
var death_timer: float = -1.0
var deaths: int = 0
var level_seconds: float = 0.0
var checkpoint: Dictionary = {}
var player_before_tick: Vector2 = Vector2.ZERO
var finished: bool = false
var notice: String = ""
var notice_time: float = 0.0
var shot_gap: float = 0.0
var missile_clock: float = 1.0
const MISSILE_LAUNCHER := Vector2(7550, 1790)
const MISSILE_LIMIT: int = 3
const MAX_WINDUPS: int = 2
const SHOT_GAP_SECONDS: float = 0.22
# Enemy-only profiles. All player damage, movement and defensive rules stay inherited.
# Speeds are world units/sec; windup/recovery are enemy attack timing, not player cooldown.
const AI_PROFILES := {
	"drone": {"speed":170.0,"range":850.0,"windup":0.35,"recovery":1.15,"shot_speed":620.0,"damage":4.0,"spread":[0.0],"lead":0.0},
	"ground": {"speed":155.0,"range":780.0,"windup":0.48,"recovery":1.65,"shot_speed":620.0,"damage":4.0,"spread":[-0.11,0.11],"lead":0.0},
	"interceptor": {"speed":350.0,"range":850.0,"windup":0.30,"recovery":1.30,"shot_speed":720.0,"damage":4.0,"spread":[0.0],"lead":0.18},
	"heavy": {"speed":95.0,"range":850.0,"windup":0.58,"recovery":2.40,"shot_speed":440.0,"damage":5.0,"spread":[-0.16,0.16],"lead":0.0},
	"kinetic": {"speed":205.0,"range":620.0,"windup":0.42,"recovery":1.45,"shot_speed":620.0,"damage":4.0,"spread":[0.0],"lead":0.0},
	"magnetic": {"speed":270.0,"range":680.0,"windup":0.45,"recovery":1.65,"shot_speed":620.0,"damage":4.0,"spread":[0.0],"lead":0.0},
	"armored": {"speed":95.0,"range":850.0,"windup":0.65,"recovery":2.40,"shot_speed":440.0,"damage":5.0,"spread":[-0.20,0.20],"lead":0.0},
	"guard_closed": {"speed":85.0,"range":760.0,"windup":0.55,"recovery":2.10,"shot_speed":440.0,"damage":7.0,"spread":[0.0],"lead":0.0},
	"guard_open": {"speed":65.0,"range":650.0,"windup":0.65,"recovery":2.40,"shot_speed":440.0,"damage":7.0,"spread":[0.0],"lead":0.0},
	"colossus": {"speed":72.0,"range":1100.0,"windup":0.55,"recovery":1.35,"shot_speed":520.0,"damage":12.0,"spread":[-0.19,0.0,0.19],"lead":0.0}
}

# Spatial hooks: original regression coordinates remain the default.
func boss_zone() -> Rect2:
	return BOSS_ZONE

func boss_supply_rect() -> Rect2:
	return BOSS_SUPPLY_RECT

func boss_spawn_position() -> Vector2:
	return Vector2(9630, 1995)

func missile_launcher() -> Vector2:
	return MISSILE_LAUNCHER

func missile_start_x() -> float:
	return 6700.0

func exit_marker() -> Vector2:
	return Vector2(10680, 1790)

func objective_target() -> Vector2:
	return Vector2(-1,-1)

func objective_hint() -> String:
	return ""

func objective_detail() -> String:
	var sub: String = "DERROTADOS %d    MORTES %d" % [kills, deaths]
	if stage == 1 or stage == 3: sub = "ONDA %d/3   RESTAM %d" % [encounter_wave + 1, remaining(stage)]
	elif stage == 4: sub = "RELES RESTANTES %d/2" % relays_remaining()
	elif stage == 5: sub = "ALVOS RESTANTES %d" % remaining(5)
	return sub

func reset() -> void:
	world_size = LEVEL_SIZE
	world_floor = LEVEL_FLOOR
	auto_waves = false
	super.reset()
	walls.clear()
	enemies.clear()
	gates.clear()
	relays.clear()
	checkpoint.clear()
	stage = 0
	encounter_wave = 0
	next_group = -1.0
	health = HEALTH_MAX
	hit_grace = 0.0
	shot_gap = 0.0
	missile_clock = 1.0
	boss_supply_wait = 0.0
	boss_lane_flash = 0.0
	damage_flash = 0.0
	damage_cue.clear()
	damage_cue_left=0.0
	death_timer = -1.0
	deaths = 0
	damage_totals.clear()
	damage_events=0
	level_seconds = 0.0
	finished = false
	pos = Vector2(250, 600)
	cam = (pos - PRESENTATION_REF * 0.5).clamp(Vector2.ZERO, (world_size - PRESENTATION_REF).max(Vector2.ZERO))
	build_level()
	spawn_group([0, 1, 0, 3], INTRO_ZONE, 0)
	save_checkpoint()
	announce("CHARLIE HAD SCHOOL - FASE 01")

# Debug N / + enemies belongs only to the laboratory.
func spawn_wave() -> void:
	pass

func structure(rect: Rect2) -> int:
	add_wall(rect, 2)
	var id: int = walls.size() - 1
	walls[id].fixed = true
	return id

func gate(id: String, rect: Rect2, closed: bool) -> void:
	gates[id] = structure(rect)
	set_gate(id, closed)

func set_gate(id: String, closed: bool) -> void:
	var w: Dictionary = walls[gates[id]]
	w.alive = closed
	w.hp = w.max
	w.heat = 0.0

func gate_closed(id: String) -> bool:
	return walls[gates[id]].alive

func build_level() -> void:
	# Solid rock and bunker roof make the descent physical, not an invisible trigger.
	structure(Rect2(0, SURFACE, 3950, LEVEL_FLOOR - SURFACE))
	structure(Rect2(4650, 0, LEVEL_SIZE.x - 4650, BUNKER_ROOF))
	gate("a_in", Rect2(1250, 0, 48, SURFACE), false)
	gate("a_out", Rect2(3150, 0, 48, SURFACE), true)
	gate("b_in", Rect2(4650, BUNKER_ROOF, 48, LEVEL_FLOOR - BUNKER_ROOF), false)
	gate("b_out", Rect2(6600, BUNKER_ROOF, 48, LEVEL_FLOOR - BUNKER_ROOF), true)
	gate("puzzle", Rect2(7700, BUNKER_ROOF, 48, LEVEL_FLOOR - BUNKER_ROOF), true)
	walls[gates["puzzle"]].laser_only = true
	gate("boss_in", Rect2(8000, BUNKER_ROOF, 48, LEVEL_FLOOR - BUNKER_ROOF), false)
	gate("boss_out", Rect2(10350, BUNKER_ROOF, 48, LEVEL_FLOOR - BUNKER_ROOF), true)
	# Authored destructible modules leave at least one wide flight lane in every space.
	for x in [650, 1050, 1780, 2400, 2850, 3550]:
		for j in range(3):
			add_wall(Rect2(x, SURFACE - 48.0 * (j + 1), 44, 46), j % 3)
	for x in [1580, 2150, 2680, 3350]:
		add_wall(Rect2(x, 410, 135, 26), 1)
	for x in [500, 1650, 2200, 2950, 3650]:
		add_wall(Rect2(x, SURFACE - 46, 54, 44), 0, true)
	# Enemy-free precision traversal with alternating hazard gaps.
	for x in [5050, 5600, 6150]:
		for j in range(3):
			add_wall(Rect2(x, LEVEL_FLOOR - 50.0 * (j + 1), 45, 48), j % 3)
		add_wall(Rect2(x + 120, 1770, 120, 26), 1)
		add_wall(Rect2(x + 75, LEVEL_FLOOR - 48, 54, 46), 0, true)
	# Two independent physical relays open the next door. Any power may destroy them.
	add_wall(Rect2(7080, 1540, 100, 100), 2)
	relays.append(walls.size() - 1)
	add_wall(Rect2(7400, 2070, 100, 100), 2)
	relays.append(walls.size() - 1)
	add_wall(Rect2(6870, LEVEL_FLOOR - 48, 65, 46), 0, true)
	add_wall(Rect2(7520, LEVEL_FLOOR - 48, 65, 46), 0, true)
	for x in [8400, 10100]:
		add_wall(Rect2(x, LEVEL_FLOOR - 48, 65, 46), 0, true)

func announce(value: String) -> void:
	notice = value
	notice_time = 2.5

func remaining(group: int) -> int:
	var count: int = 0
	for e in enemies:
		if e.alive and e.encounter == group: count += 1
	return count

func objective_text() -> String:
	return STAGE_TITLES[clampi(stage, 0, STAGE_TITLES.size() - 1)]

func relays_remaining() -> int:
	var count: int = 0
	for id in relays:
		if walls[id].alive: count += 1
	return count

func spawn_clear(p: Vector2, radius: float) -> bool:
	for w in walls:
		if not w.alive or w.flying: continue
		var rect: Rect2 = w.rect
		if rect.grow(radius).has_point(p): return false
	return true

func spawn_position(region: Rect2, kind: int, radius: float, index: int) -> Vector2:
	var low: Vector2 = region.position + Vector2(radius + 12.0, radius + 12.0)
	var high: Vector2 = region.end - Vector2(radius + 12.0, radius + 2.0)
	var airborne: bool = kind == 0 or kind == 3
	var fallback: Vector2 = (low + high) * 0.5
	for attempt in range(40):
		var slot: int = (index * 7 + attempt * 3) % 19
		var x: float = lerpf(low.x, high.x, float(slot) / 18.0)
		var y: float = lerpf(low.y, high.y, float((index * 3 + attempt) % 9) / 10.0) if airborne else high.y
		var p := Vector2(x, y)
		if not spawn_clear(p, radius): continue
		fallback = p
		if p.distance_to(pos) < 185.0: continue
		var overlaps: bool = false
		for e in enemies:
			if e.alive and e.pos.distance_to(p) < e.radius + radius + 8.0:
				overlaps = true
				break
		if not overlaps: return p
	return fallback

func spawn_group(kinds: Array, region: Rect2, group: int, armored_index: int = -1) -> void:
	var roster: Array = []
	for i in range(kinds.size()):
		var kind: int = int(kinds[i])
		var e = Alvo.new(Vector2.ZERO, kind)
		if i == armored_index:
			e.role = "armored"
			e.hp = ARMOR_HP
			e.max_hp = ARMOR_HP
			e.mass = 7.0
			e.radius = 43.0
		if group == 1 and encounter_wave == 1 and i == 0:
			e.role = "magnetic"
			e.hp = 180.0
			e.max_hp = e.hp
			e.radius = 28.0
		# Authored specialists replace existing slots; total enemy count is unchanged.
		if group == 1 and encounter_wave == 0 and i == 0:
			e.role = "kinetic"
		if group == 3 and encounter_wave == 2 and i == 2:
			e.role = "ram_guard"
			e.seal_hp = 90.0
		e.region = region
		e.encounter = group
		e.pos = spawn_position(region, kind, e.radius, i + encounter_wave * 3)
		e.attack = 0.65 + float(i % 7) * 0.14
		enemies.append(e)
		roster.append(e)
	# Intro and boss keep their previous behavior. Only arena waves receive formations.
	if group in [1,3]:
		assign_squads(roster,group,encounter_wave)

func assign_squads(roster: Array, group: int, wave_index: int) -> void:
	var plans: Array = A_SQUADS[wave_index] if group==1 else B_SQUADS[wave_index]
	for i in range(plans.size()):
		var members: Array = plans[i]
		for slot in range(members.size()):
			var index: int = int(members[slot])
			if index<0 or index>=roster.size(): continue
			var e = roster[index]
			e.squad_id = group*100+wave_index*10+i
			e.squad_slot = slot

func spawn_arena_group() -> void:
	if stage == 1:
		spawn_group(A_WAVES[encounter_wave], ARENA_A, 1)
	elif stage == 3:
		spawn_group(B_WAVES[encounter_wave], ARENA_B, 3, 0 if encounter_wave == 1 else -1)
	wave = encounter_wave + 1
	var hint: String = ""
	if stage == 1 and encounter_wave == 0: hint = " - VERMELHO: DASH"
	if stage == 1 and encounter_wave == 1: hint = " - CIANO: LASER"
	if stage == 3 and encounter_wave == 1: hint = " - BLINDADO: RAIO"
	if stage == 3 and encounter_wave == 2: hint = " - TRAVA: LASER + ARREMESSO"
	announce("ONDA %d / 3%s" % [wave,hint])

func enter_arena(which: int) -> void:
	stage = which
	encounter_wave = 0
	next_group = -1.0
	set_gate("a_in" if which == 1 else "b_in", true)
	health = HEALTH_MAX
	spawn_arena_group()
	save_checkpoint()

func start_boss() -> void:
	stage = 5
	encounter_wave = 0
	next_group = -1.0
	wave = 1
	set_gate("boss_in", true)
	health = HEALTH_MAX
	var e = Alvo.new(boss_spawn_position(), 2)
	e.role = "colossus"
	e.region = boss_zone()
	e.encounter = 5
	e.radius = 180.0
	e.mass = 32.0
	e.hp = BOSS_HP
	e.max_hp = BOSS_HP
	e.boss_layer = 0
	e.boss_layer_hp = BOSS_LAYERS[0]
	e.attack = 1.4
	enemies.append(e)
	spawn_group([0, 3, 0, 3], boss_zone(), 5)
	add_wall(boss_supply_rect(),2,true)
	walls[-1].boss_supply = true
	walls[-1].alive = false
	boss_supply_wait = 0.0
	boss_lane_flash = 0.0
	save_checkpoint()
	announce("COLOSSO")

func advance_stage(dt: float) -> void:
	match stage:
		0:
			if pos.x > 1380.0: enter_arena(1)
		1, 3:
			if remaining(stage) > 0:
				next_group = -1.0
				return
			if encounter_wave < 2:
				if next_group < 0.0: next_group = 1.15
				next_group -= dt
				if next_group <= 0.0:
					encounter_wave += 1
					next_group = -1.0
					spawn_arena_group()
					save_checkpoint()
			else:
				if stage == 1:
					set_gate("a_in", false)
					set_gate("a_out", false)
					stage = 2
					encounter_wave = 0
					bullets.clear()
					health = HEALTH_MAX
					save_checkpoint()
					announce("CUIDADO: CORROSAO - USE O VOO PRECISO")
				else:
					set_gate("b_in", false)
					set_gate("b_out", false)
					stage = 4
					bullets.clear()
					health = HEALTH_MAX
					save_checkpoint()
					missile_clock = 1.0
					announce("DESTRUA OS RELES - ATENCAO AOS MISSEIS")
		2:
			if pos.x > 4780.0 and pos.y > BUNKER_ROOF + 50.0: enter_arena(3)
		4:
			var thermal: Dictionary = walls[gates["puzzle"]]
			if relays_remaining() == 0 and thermal.alive and thermal.fixed:
				thermal.fixed = false
				thermal.hp = 540.0
				thermal.max = 540.0
				health = HEALTH_MAX
				save_checkpoint()
				announce("DERRETA A PORTA COM O LASER")
			if not thermal.alive and checkpoint.walls[gates["puzzle"]].alive:
				bullets.clear()
				save_checkpoint()
				announce("PASSAGEM ABERTA")
			if not gate_closed("puzzle") and pos.x > 8130.0: start_boss()
		5:
			if remaining(5) == 0:
				set_gate("boss_in", false)
				set_gate("boss_out", false)
				stage = 6
				bullets.clear()
				health = HEALTH_MAX
				save_checkpoint()
				announce("COLOSSO DESTRUIDO")
		6:
			if pos.x > 10650.0:
				stage = 7
				finished = true
				vel = Vector2.ZERO
				announce("FASE CONCLUIDA")

func save_checkpoint() -> void:
	var actors: Array[Dictionary] = []
	for e in enemies:
		if not e.alive: continue
		actors.append({"pos": e.pos, "kind": e.kind, "role": e.role, "seal_hp": e.seal_hp, "boss_layer": e.boss_layer, "boss_layer_hp": e.boss_layer_hp, "squad_id": e.squad_id, "squad_slot": e.squad_slot, "encounter": e.encounter, "region": e.region, "radius": e.radius, "mass": e.mass, "hp": e.hp, "max_hp": e.max_hp, "attack": e.attack, "phase": e.phase})
	checkpoint = {"stage": stage, "wave": wave, "encounter_wave": encounter_wave, "pos": pos, "kills": kills, "walls": walls.duplicate(true), "actors": actors}

func restore_checkpoint() -> void:
	sd_cancel()
	sd_mix = 0.0
	sd_flash = 0.0
	sd_message_left = 0.0
	if checkpoint.is_empty():
		reset()
		return
	stage = checkpoint.stage
	wave = checkpoint.wave
	encounter_wave = checkpoint.encounter_wave
	next_group = -1.0
	pos = checkpoint.pos
	kills = checkpoint.kills
	walls.assign(checkpoint.walls.duplicate(true))
	# Restore the exact alive roster, including old optional enemies; completed fights stay completed.
	enemies.clear()
	for a in checkpoint.actors:
		var e = Alvo.new(a.pos, a.kind)
		e.role = a.role
		e.seal_hp = float(a.get("seal_hp",0.0))
		e.boss_layer = int(a.get("boss_layer",-1))
		e.boss_layer_hp = float(a.get("boss_layer_hp",0.0))
		e.squad_id = int(a.get("squad_id",-1))
		e.squad_slot = int(a.get("squad_slot",-1))
		e.encounter = a.encounter
		e.region = a.region
		e.radius = a.radius
		e.mass = a.mass
		e.hp = a.hp
		e.max_hp = a.max_hp
		e.attack = maxf(a.attack, 0.65)
		e.phase = a.phase
		enemies.append(e)
	health = HEALTH_MAX
	hit_grace = 0.75
	damage_flash = 0.0
	damage_cue.clear()
	damage_cue_left=0.0
	death_timer = -1.0
	finished = false
	vel = Vector2.ZERO
	held = null
	held_wall = -1
	boost = false
	previous_boost = false
	reset_combat_transients()
	shot_gap = 0.0
	missile_clock = 1.0
	boss_supply_wait = 0.0
	boss_lane_flash = 0.0
	fast_flight = false
	laser = false
	lightning = false
	bullets.clear()
	debris.clear()
	wrecks.clear()
	rings.clear()
	trail.clear()
	arcs.clear()
	laser_contacts.clear()
	shake = 0.0
	shake_offset = Vector2.ZERO
	camera_kick = Vector2.ZERO
	camera_lead = Vector2.ZERO
	visual_angle = 0.0
	cam = (pos - PRESENTATION_REF * 0.5).clamp(Vector2.ZERO, (world_size - PRESENTATION_REF).max(Vector2.ZERO))
	for p in power_loops: p.stop()
	for p in audio: p.stop()
	touch_positions.clear()
	touch_origins.clear()
	left_id = -1
	right_id = -1
	laser_id = -1
	lightning_id = -1
	announce("CHECKPOINT - TENTE NOVAMENTE")

func boss_actor():
	for e in enemies:
		if e.alive and e.role=="colossus" and e.boss_layer>=0: return e
	return null

func dash_reflects(e) -> bool:
	return super.dash_reflects(e) or (e.role=="colossus" and e.boss_layer>=0 and e.boss_layer<3)

func combat_accepts(e, source: String) -> bool:
	if e.role!="colossus" or e.boss_layer<0: return super.combat_accepts(e,source)
	match e.boss_layer:
		0: return source=="laser"
		1: return source=="electric"
		2: return source in ["throw","smash"]
		3: return source=="dash"
	return false

func hurt(e, amount: float, impulse: Vector2 = Vector2.ZERO, from_laser: bool = false, source: String = "generic") -> void:
	if e.role!="colossus" or e.boss_layer<0:
		super.hurt(e,amount,impulse,from_laser,source)
		return
	if from_laser: source="laser"
	if not e.alive or amount<=0.0 or not combat_accepts(e,source): return
	# Layer damage is capped: no huge impact or laser burst can skip a required power.
	var damage: float = minf(amount,e.boss_layer_hp)
	if e.boss_layer==3 and damage>=e.boss_layer_hp-0.001: damage=e.hp
	e.boss_layer_hp = maxf(0.0,e.boss_layer_hp-damage)
	# Heavy chassis resists displacement and repeated physical stun; electrical budget remains inherited.
	super.hurt(e,damage,impulse.limit_length(45.0),false,source)
	if not e.alive: return
	if e.boss_layer_hp<=0.001 and e.boss_layer<3:
		e.boss_layer += 1
		e.boss_layer_hp = BOSS_LAYERS[e.boss_layer]
		e.stun = 0.0
		e.hit_pause = 0.0
		# A broken layer must not grant a new free recovery or erase a visible telegraph.
		# Normal stun, visibility and attack eligibility still govern interruption.
		e.impact_lock = 0.0
		ring(e.pos,e.radius+65.0,GOLD)
		burst(e.pos,Vector2.UP*240.0,GOLD,24)
		sound(impact_sound,-5.0,0.58)
		announce("DEFESA ROMPIDA")
		if e.boss_layer==2: boss_supply_wait=0.0

func boss_supply_index() -> int:
	for i in range(walls.size()):
		if walls[i].get("boss_supply",false): return i
	return -1

func update_boss_supply(dt: float) -> void:
	boss_lane_flash = maxf(0.0,boss_lane_flash-dt)
	var boss = boss_actor()
	if stage!=5 or boss==null or boss.boss_layer!=2: return
	var i: int = boss_supply_index()
	if i<0: return
	var w: Dictionary = walls[i]
	if held_wall==i: 
		boss_supply_wait=0.0
		return
	if w.alive and boss_zone().has_point(w.rect.get_center()) and not w.flying:
		boss_supply_wait=0.0
		return
	boss_supply_wait += dt
	if boss_supply_wait<1.5: return
	# Fabricator is a visible fixed supply point. Avoid spawning inside the player.
	if boss_supply_rect().grow(PLAYER_R+8.0).has_point(pos): return
	w.rect = boss_supply_rect()
	w.alive = true
	w.hp = w.max
	w.flying = false
	w.vel = Vector2.ZERO
	w.throw_hits = {}
	w.heat = 0.0
	w.heat_pos = w.rect.get_center()
	boss_supply_wait=0.0
	ring(w.rect.get_center(),48.0,GOLD)

func electric_damage(target, amount: float) -> float:
	if target.role == "armored": return maxf(target.hp, amount)
	return amount

func can_grab_target(target) -> bool:
	if target.role == "ram_guard": return target.seal_hp <= 0.0
	return target.role not in ["colossus","magnetic","kinetic","armored"]

func electric_reachable(origin: Vector2, destination: Vector2) -> bool:
	return not line_blocked(origin, destination)

func update_weapons(dt: float) -> void:
	super.update_weapons(dt)
	# Campaign relay receptors accept direct lightning as well as impacts and laser.
	if not lightning or stage != 4 or not electric_chain.is_empty(): return
	var origin: Vector2 = pos + Vector2(facing * 4.0, -9.0)
	var best: int = -1
	var best_distance: float = ELECTRIC_RANGE
	var direction: Vector2 = electric_direction(origin)
	for id in relays:
		var w: Dictionary = walls[id]
		if not w.alive: continue
		var center: Vector2 = w.rect.get_center()
		var offset: Vector2 = center - origin
		var distance: float = offset.length()
		if distance < 0.01 or distance >= best_distance or offset.normalized().dot(direction) < ELECTRIC_CONE_DOT: continue
		var blocked: bool = false
		for other in walls:
			if not other.alive or other == w: continue
			if ray_rect(origin, offset / distance, other.rect, distance) >= 0.0:
				blocked = true
				break
		if not blocked:
			best = id
			best_distance = distance
	if best < 0: return
	var relay: Dictionary = walls[best]
	var contact: Vector2 = relay.rect.get_center()
	# Relay is a direct conductor, not an invisible extra target alongside the robot chain.
	arcs.assign([origin,contact])
	relay.hp -= lightning_dps * dt
	relay.heat = minf(1.0, relay.heat + dt * 2.0)
	relay.heat_pos = contact
	if time >= next_electric_fx:
		burst(contact, Vector2.ZERO, BLUE, 2)
		next_electric_fx = time + 0.085
	if relay.hp <= 0.0:
		break_wall(relay, direction, 300.0, false)

func uses_solid_hazards() -> bool:
	return false

func _physics_process(dt: float) -> void:
	if presentation_open:
		queue_redraw()
		return
	var raw_dt: float = dt
	dt = sd_world_dt(dt)
	notice_time = maxf(0.0, notice_time - dt)
	damage_flash = maxf(0.0, damage_flash - dt * 3.5)
	damage_cue_left=maxf(0.0,damage_cue_left-raw_dt)
	hit_grace = maxf(0.0, hit_grace - dt)
	if death_timer >= 0.0:
		sd_flash = maxf(0.0, sd_flash - raw_dt * 3.5)
		death_timer -= dt
		if death_timer <= 0.0: restore_checkpoint()
		queue_redraw()
		return
	if finished:
		clear_laser_gestures()
		# R or the HUD restart button can begin a fresh run.
		read_controls()
		boost = false
		laser = false
		lightning = false
		update_power_audio(dt)
		queue_redraw()
		return
	level_seconds += dt
	player_before_tick = pos
	super._physics_process(raw_dt)
	if death_timer < 0.0:
		if not uses_solid_hazards(): check_precision_hazards(player_before_tick, pos)
		if death_timer < 0.0:
			update_missile_corridor(dt)
			update_boss_supply(dt)
			if sd_state == 0: advance_stage(dt)
	queue_redraw()

# World geometry, not a dash lockout. Contact bypasses projectile protection.
func precision_hazards() -> Array[Rect2]:
	var result: Array[Rect2] = []
	match stage:
		2:
			result.assign([Rect2(3950, 1120, 415, 45), Rect2(4515, 1120, 135, 45), Rect2(3950, 1410, 135, 45), Rect2(4235, 1410, 415, 45)])
		4:
			if not gate_closed("puzzle"):
				result.assign([Rect2(7830, BUNKER_ROOF, 45, 285), Rect2(7830, 1885, 45, LEVEL_FLOOR - 1885)])
		6:
			result.assign([Rect2(10510, BUNKER_ROOF, 45, 280), Rect2(10510, 1870, 45, LEVEL_FLOOR - 1870)])
	return result

func check_precision_hazards(from: Vector2, to: Vector2) -> void:
	var travel: Vector2 = to - from
	for hazard in precision_hazards():
		var bounds: Rect2 = hazard.grow(PLAYER_R)
		var distance: float=ray_rect(from,travel.normalized(),bounds,travel.length()) if travel.length()>0.001 else -1.0
		if bounds.has_point(from) or bounds.has_point(to) or distance>=0.0:
			var contact: Vector2=from if bounds.has_point(from) else (from+travel.normalized()*distance if distance>=0.0 else to)
			# Keep defeat at the actual swept collision, not several meters past it.
			pos=contact
			hit_grace = 0.0
			damage_player(HEALTH_MAX,"hazard",hazard.get_center(),contact)
			return

func damage_player(amount: float, kind: String="unknown", source: Vector2=Vector2.INF, contact: Vector2=Vector2.INF) -> void:
	if amount <= 0.0 or death_timer >= 0.0 or finished or hit_grace > 0.0: return
	var at: Vector2=pos if contact==Vector2.INF else contact
	var origin: Vector2=at if source==Vector2.INF else source
	var direction: Vector2=(at-origin).normalized()
	var lost: float=minf(health,amount)
	health = maxf(0.0, health - amount)
	damage_totals[kind]=float(damage_totals.get(kind,0.0))+lost
	damage_events+=1
	hit_grace = 0.10
	damage_flash = 0.75
	damage_cue={"kind":kind,"origin":origin,"contact":at,"direction":direction}
	damage_cue_left=1.1 if health<=0.0 else 0.45
	shake = maxf(shake, 7.0 if kind=="missile" else 5.0)
	camera_kick=(camera_kick+direction*7.0).limit_length(10.0)
	var hue: Color=damage_color(kind)
	ring(at,64.0 if kind=="missile" else 40.0,hue)
	burst(at,-direction*160.0,hue,9)
	sound(impact_sound,-12.0 if kind=="missile" else -16.0,0.55 if kind in ["missile","hazard"] else (1.25 if kind=="energy" else 0.8))
	if health <= 0.0:
		sd_cancel()
		sd_mix = 0.0
		deaths += 1
		death_timer = 1.1
		clear_laser_gestures()
		clear_electric_gestures()
		boost = false
		laser = false
		lightning = false
		vel = Vector2.ZERO
		for p in power_loops: p.stop()
		announce("CHARLIE DERROTADO")

# Same pursuit and stun rules as v0.2, but each authored encounter has physical bounds.
# Axis separation avoids ground enemies becoming stuck when gravity pushes into a floor.
func enemy_profile_id(e) -> String:
	if e.role == "ram_guard": return "guard_closed" if e.seal_hp>0.0 else "guard_open"
	if e.role in ["magnetic","kinetic","armored","colossus"]: return e.role
	return ["drone","ground","heavy","interceptor"][e.kind]

func enemy_profile(e) -> Dictionary:
	return AI_PROFILES[enemy_profile_id(e)]

func enemy_air_separation(e) -> Vector2:
	# Soft spacing only: no physical collision or change to weapon hitboxes.
	var push := Vector2.ZERO
	for other in enemies:
		if other==e or not other.alive or other==held or other.throw_active or other.encounter!=e.encounter: continue
		var offset: Vector2 = e.pos-other.pos
		var distance: float = offset.length()
		var comfort: float = (e.radius+other.radius)*1.35
		if distance>0.01 and distance<comfort:
			push += offset/distance*(comfort-distance)*2.0
	return push.limit_length(45.0)

func squad_anchor(e):
	if e.squad_id<0 or e.squad_slot<=0: return null
	for other in enemies:
		if other==e or other.squad_id!=e.squad_id or other.squad_slot!=0 or other.encounter!=e.encounter: continue
		if not other.alive or other==held or other.throw_active or other.stun>0.0 or other.hit_pause>0.0001: return null
		# Once the thermal seal opens, do not delay the mandatory grasp challenge.
		if other.role=="ram_guard" and other.seal_hp<=0.0: return null
		if e.pos.distance_to(other.pos)>SQUAD_LINK_RANGE or line_blocked(e.pos,other.pos): return null
		return other
	return null

func squad_formation_point(e, anchor) -> Vector2:
	var radial: Vector2 = (pos-anchor.pos).normalized()
	if radial==Vector2.ZERO: radial=Vector2.RIGHT
	var tangent: Vector2 = radial.orthogonal()
	var rank: int = maxi(0,e.squad_slot-1)
	var side: float = -1.0 if rank%2==0 else 1.0
	var row: float = floorf(float(rank)/2.0)
	# Magnetic anchor remains in front; escorts sit behind or flank its real shield.
	# Other anchors collect escorts on the near side for electrical chain opportunities.
	var forward: float = -75.0-row*45.0 if anchor.role=="magnetic" else 65.0+row*35.0
	var side_distance: float = 95.0+row*40.0
	var point: Vector2 = anchor.pos+radial*forward+tangent*side*side_distance
	var radius_vector: Vector2 = Vector2.ONE*float(e.radius)
	return point.clamp(e.region.position+radius_vector,e.region.end-radius_vector)

func squad_motion(e, individual: Vector2, speed: float, flying: bool) -> Vector2:
	# Specialists retain their own readable behavior. Only ordinary escorts coordinate.
	if e.role!="" or e.attack_windup>0.0 or e.stun>0.0: return individual
	var anchor = squad_anchor(e)
	if anchor==null or pos.distance_to(anchor.pos)>850.0: return individual
	var point: Vector2 = squad_formation_point(e,anchor)
	if line_blocked(e.pos,point): return individual
	var correction: Vector2 = (point-e.pos).limit_length(speed)
	if flying:
		return individual.lerp(correction,0.55).limit_length(speed)
	# Ground support stays grounded; formation never adds lift.
	return Vector2(lerpf(individual.x,correction.x,0.35),individual.y)

func enemy_motion_goal(e) -> Vector2:
	var id: String = enemy_profile_id(e)
	var profile: Dictionary = AI_PROFILES[id]
	var radius_vector: Vector2 = Vector2.ONE*float(e.radius)
	var low: Vector2 = e.region.position+radius_vector
	var high: Vector2 = e.region.end-radius_vector
	var pursuit: Vector2 = pos.clamp(low,high)
	var to_player: Vector2 = pos-e.pos
	var radial: Vector2 = to_player.normalized() if to_player.length_squared()>0.01 else Vector2.RIGHT
	var flying: bool = e.kind in [0,3]
	var speed: float = profile.speed
	if flying:
		var offset := Vector2.ZERO
		match id:
			"drone":
				offset = Vector2.from_angle(time*0.7+e.phase)*150.0
			"interceptor":
				# Anticipate current movement, never teleport or read future input.
				offset = vel.limit_length(450.0)*0.30+radial.orthogonal()*sin(e.phase+time*1.4)*110.0
			"magnetic":
				# Move into the player's path to make the reflected dash meaningful.
				offset = -radial*75.0+vel.limit_length(450.0)*0.16
			"kinetic":
				# Accessible close target for manual dashes, not an evasive chase puzzle.
				offset = -radial*35.0
		var desired: Vector2 = ((pursuit+offset).clamp(low,high)-e.pos).limit_length(speed)
		if id in ["drone","interceptor"]: desired = (desired+enemy_air_separation(e)).limit_length(speed)
		return squad_motion(e,desired,speed,true)
	var dx: float = pursuit.x-e.pos.x
	var stand_off: float = 0.0
	match id:
		"ground": stand_off = 145.0
		"heavy": stand_off = 210.0
		"armored": stand_off = 130.0
		"guard_closed": stand_off = 100.0
		"guard_open": stand_off = 0.0
	var destination_x: float = clampf(pursuit.x-signf(dx)*stand_off,low.x,high.x)
	var horizontal: float = clampf(destination_x-e.pos.x,-speed,speed)
	# Heavy units brace during their telegraphed shot; an opened guard remains catchable.
	if e.attack_windup>0.0 and id in ["heavy","armored","guard_closed","guard_open"]: horizontal *= 0.18
	return squad_motion(e,Vector2(horizontal,e.vel.y),speed,false)

func enemy_attack_direction(e, profile: Dictionary) -> Vector2:
	var offset: Vector2 = pos-e.pos
	if float(profile.lead)>0.0:
		offset += (vel*float(profile.lead)).limit_length(95.0)
	return offset.normalized() if offset.length_squared()>0.01 else Vector2.UP

func enemy_cancel_attack(e) -> void:
	e.boss_attack_mode = ""
	e.attack_windup = 0.0
	e.attack_wait = 0.0
	e.attack = maxf(e.attack,0.25)

func boss_choose_attack(e) -> void:
	# Deterministic alternating threats; no reading buttons or reacting to future input.
	var sequence: Array = ["missile","lane","spread","lane"]
	e.boss_attack_mode = sequence[e.boss_pattern%sequence.size()]
	e.boss_pattern += 1
	e.boss_lane_y = clampf(pos.y,boss_zone().position.y+BOSS_LANE_HALF,boss_zone().end.y-BOSS_LANE_HALF)
	e.attack_windup = 0.85 if e.boss_attack_mode=="lane" else (0.70 if e.boss_attack_mode=="missile" else 0.55)

func boss_fire(e) -> void:
	var locked: Vector2 = e.attack_aim
	var muzzle: Vector2 = e.pos+locked*(e.radius+5.0)
	match e.boss_attack_mode:
		"missile":
			var active: int = 0
			for b in bullets:
				if b.get("missile",false): active+=1
			if active<MISSILE_LIMIT: fire_missile(muzzle,locked)
		"lane":
			boss_lane_at = e.boss_lane_y
			boss_lane_flash = 0.22
			if boss_zone().has_point(pos) and absf(pos.y-boss_lane_at)<=BOSS_LANE_HALF+PLAYER_R: damage_player(22.0,"lane",Vector2(e.pos.x,boss_lane_at),pos)
			ring(e.pos,240.0,ENERGY)
			sound(impact_sound,-7.0,0.62)
		_:
			for spread in [-0.30,-0.15,0.0,0.15,0.30]:
				fire_energy(muzzle,locked.rotated(spread),520.0,12.0)
			ring(muzzle,80.0,ENERGY)
	e.attack = 1.10 if e.boss_layer==3 else 1.40
	e.attack_wait = 0.0
	e.attack_windup = 0.0
	e.boss_attack_mode = ""

func enemy_fire_profile(e, profile: Dictionary) -> void:
	if e.role=="colossus" and e.boss_layer>=0:
		boss_fire(e)
		return
	var locked: Vector2 = e.attack_aim
	var muzzle: Vector2 = e.pos+locked*(e.radius+5.0)
	for spread in profile.spread:
		fire_energy(muzzle,locked.rotated(float(spread)),float(profile.shot_speed),float(profile.damage))
	if e.role=="colossus": ring(muzzle,62.0,ENERGY)
	e.attack = float(profile.recovery)
	e.attack_wait = 0.0
	e.attack_windup = 0.0

func squad_attack_priority(e, active: Array) -> float:
	# A bounded tie-break only. Waiting time remains the primary arbitration.
	var priority: float = e.attack_wait
	if e.squad_id<0 or active.is_empty(): return priority
	var direction: Vector2 = (e.pos-pos).normalized()
	for other in active:
		if other.squad_id<0 or other.squad_id==e.squad_id: return priority
		var other_direction: Vector2 = (other.pos-pos).normalized()
		if direction.dot(other_direction)>0.65: return priority
	return priority+SQUAD_ATTACK_BONUS

func combat_stage_active() -> bool:
	return stage not in [2,4,6]

func static_environment_actor(_e) -> bool:
	return false

func update_enemies(dt: float) -> void:
	if not combat_stage_active():
		for actor in enemies:
			actor.attack_windup = 0.0
			actor.attack_wait = 0.0
		return
	shot_gap = maxf(0.0,shot_gap-dt)
	var preparing: int = 0
	for actor in enemies:
		if actor.alive and actor.attack_windup>0.0: preparing += 1
	var ready: Array = []
	for e in enemies:
		if not e.alive or static_environment_actor(e): continue
		e.impact_lock = maxf(0.0,e.impact_lock-dt)
		e.flash = maxf(0.0,e.flash-dt)
		e.stun = maxf(0.0,e.stun-dt)
		e.heat = maxf(0.0,e.heat-dt*0.7)
		e.electric = maxf(0.0,e.electric-dt*3.0)
		electric_tick_recovery(e,dt)
		var active_boss: bool = e.role=="colossus" and e.boss_layer>=0
		# Brief physical impact pauses freeze the boss telegraph, not erase it.
		var incapacitated: bool = e==held or e.throw_active or e.stun>0.0 or (e.hit_pause>0.0001 and not active_boss)
		if incapacitated:
			e.attack_wait = 0.0
			if e.attack_windup>0.0:
				enemy_cancel_attack(e)
				preparing = maxi(0,preparing-1)
		if e==held:
			e.hit_pause = 0.0
			continue
		if e.throw_active: continue
		if e.hit_pause>0.0001:
			e.hit_pause = maxf(0.0,e.hit_pause-dt)
			continue
		var flying: bool = e.kind in [0,3]
		var profile: Dictionary = enemy_profile(e)
		if e.stun<=0.0:
			var goal: Vector2 = enemy_motion_goal(e)
			if not flying: goal.y += 920.0*dt
			e.vel = e.vel.move_toward(goal,720.0*dt)
		else:
			if not flying: e.vel.y += 850.0*dt
			e.vel *= exp(-dt*1.3)
		move_actor(e,dt)
		e.attack = maxf(0.0,e.attack-dt)
		var direction: Vector2 = (pos-e.pos).normalized()
		if direction==Vector2.ZERO: direction=Vector2.UP
		var muzzle: Vector2 = e.pos+direction*(e.radius+5.0)
		var visible: bool = presentation_attack_visible(e.pos)
		var eligible: bool = visible and e.stun<=0.0 and e.pos.distance_to(pos)<float(profile.range) and not line_blocked(muzzle,pos)
		if e.attack_windup>0.0:
			# The boss already committed to a visible, locked attack. Dodging the aim
			# or crossing its acquisition range does not cancel the warned attack.
			# Stun and leaving the camera still interrupt it.
			var can_finish: bool = (visible and e.stun<=0.0) if active_boss else eligible
			if not can_finish:
				enemy_cancel_attack(e)
				preparing = maxi(0,preparing-1)
			else:
				e.attack_windup = maxf(0.0001,e.attack_windup-dt)
				if e.attack_windup<=0.0001 and shot_gap<=0.0 and bullets.size()<145:
					enemy_fire_profile(e,profile)
					preparing = maxi(0,preparing-1)
					shot_gap = SHOT_GAP_SECONDS
		elif eligible and e.attack<=0.0:
			e.attack_wait += dt
			ready.append(e)
		else:
			e.attack_wait = 0.0
	# Fair wait dominates; near ties prefer a different squad and attack angle.
	var active: Array = []
	for e in enemies:
		if e.alive and e.attack_windup>0.0: active.append(e)
	while preparing<MAX_WINDUPS and not ready.is_empty():
		var best_index: int = 0
		var best_score: float = -INF
		for i in range(ready.size()):
			var score: float = squad_attack_priority(ready[i],active)
			if score>best_score:
				best_score=score
				best_index=i
		var e = ready.pop_at(best_index)
		var profile: Dictionary = enemy_profile(e)
		e.attack_aim = enemy_attack_direction(e,profile)
		e.attack_windup = float(profile.windup)
		if e.role=="colossus" and e.boss_layer>=0: boss_choose_attack(e)
		e.attack_wait = 0.0
		active.append(e)
		preparing += 1

func move_actor(e, dt: float) -> void:
	var region: Rect2 = e.region
	var low: Vector2 = region.position + Vector2(e.radius, e.radius)
	var high: Vector2 = region.end - Vector2(e.radius, e.radius)
	var travel: Vector2 = e.vel * dt
	var steps: int = maxi(1, ceili(travel.length() / 12.0))
	for step in range(steps):
		for axis in range(2):
			var move: float = travel[axis] / float(steps)
			if absf(move) < 0.0001 or absf(e.vel[axis]) < 0.0001: continue
			var next: Vector2 = e.pos
			# A released held target may be outside its logical zone. Never teleport it.
			var axis_low: float = minf(low[axis], next[axis])
			var axis_high: float = maxf(high[axis], next[axis])
			next[axis] = clampf(next[axis] + move, axis_low, axis_high)
			var blocked: bool = false
			for w in walls:
				if not w.alive or w.flying: continue
				var rect: Rect2 = w.rect
				if not rect.grow(e.radius * 0.75).has_point(next): continue
				# Allow an actor thrown into geometry to escape rather than remain wedged.
				if rect.grow(e.radius * 0.75).has_point(e.pos) and next.distance_to(rect.get_center()) > e.pos.distance_to(rect.get_center()): continue
				if e.stun > 0.0 and e.vel.length() > 400.0 and not w.fixed and not w.get("laser_only", false):
					w.hp -= e.vel.length() * e.mass * 0.10
					if w.hp <= 0.0:
						break_wall(w, e.vel.normalized(), e.vel.length())
						continue
				blocked = true
				break
			if blocked:
				e.vel[axis] = 0.0
			else:
				e.pos = next
				if is_equal_approx(next[axis], low[axis]) or is_equal_approx(next[axis], high[axis]): e.vel[axis] = 0.0

func line_blocked(from: Vector2, to: Vector2) -> bool:
	var delta: Vector2 = to - from
	var distance: float = delta.length()
	if distance < 0.01: return false
	for w in walls:
		if w.alive and swept_wall_candidate(from,delta,w.rect) and ray_rect(from, delta / distance, w.rect, distance) >= 0.0: return true
	return false

func fire_energy(origin: Vector2, direction: Vector2, speed: float, damage: float) -> void:
	if bullets.size() >= 150: return
	bullets.append({"pos": origin, "vel": direction * speed, "life": 2.4, "damage": damage, "color": ENERGY, "fresh": true})

func missile_emitter_powered() -> bool:
	return stage==4 and gate_closed("puzzle")

func update_missile_corridor(dt: float) -> void:
	if not missile_emitter_powered(): return
	var visible: bool = presentation_attack_visible(missile_launcher())
	var offset: Vector2 = pos - missile_launcher()
	if not visible or pos.x < missile_start_x() or offset.length() < 140.0 or offset.length() > 850.0 or line_blocked(missile_launcher(), pos):
		missile_clock = maxf(missile_clock, 0.65)
		return
	var active: int = 0
	for shot in bullets:
		if shot.get("missile", false): active += 1
	if active >= MISSILE_LIMIT: return
	missile_clock -= dt
	if missile_clock <= 0.0:
		fire_missile(missile_launcher(), offset.normalized())
		missile_clock = 1.35

func fire_missile(origin: Vector2, direction: Vector2) -> void:
	if bullets.size() >= 150: return
	bullets.append({"pos": origin, "vel": direction * 410.0, "life": 6.0, "damage": 18.0, "color": GOLD, "fresh": true, "missile": true})

func update_bullets(dt: float) -> void:
	for i in range(bullets.size() - 1, -1, -1):
		var b: Dictionary = bullets[i]
		b.life -= dt
		var before: Vector2 = b.pos
		var missile: bool = b.get("missile", false)
		if missile:
			var target: Vector2 = (pos - before).normalized()
			var turn: float = b.vel.normalized().angle_to(target)
			b.vel = b.vel.rotated(clampf(turn, -3.0 * dt, 3.0 * dt))
		var step: Vector2 = b.vel * dt
		var distance: float = step.length()
		var end: Vector2 = before + step
		var wall_distance: float = INF
		if distance > 0.001:
			for w in walls:
				if not w.alive: continue
				var hit: float = ray_rect(before, step / distance, w.rect, distance)
				if hit >= 0.0: wall_distance = minf(wall_distance, hit)
		# Sweep relative motion so fast player flight does not teleport through projectiles.
		var player_start: Vector2 = pos if b.get("fresh", false) else player_before_tick
		b.fresh = false
		var relative_start: Vector2 = before - player_start
		var relative_step: Vector2 = step - (pos - player_start)
		var contact_t: float = -1.0
		var radius: float = PLAYER_R + (9.0 if missile else 4.5)
		if relative_start.length_squared() <= radius * radius:
			contact_t = 0.0
		elif relative_step.length_squared() > 0.000001:
			var a: float = relative_step.length_squared()
			var bcoef: float = 2.0 * relative_start.dot(relative_step)
			var c: float = relative_start.length_squared() - radius * radius
			var disc: float = bcoef * bcoef - 4.0 * a * c
			if disc >= 0.0:
				var t: float = (-bcoef - sqrt(disc)) / (2.0 * a)
				if t >= 0.0 and t <= 1.0: contact_t = t
		if contact_t >= 0.0 and contact_t * distance <= wall_distance:
			# A dash must actually travel; holding boost against a wall is not protection.
			var protected: bool = dash_travel_protected and player_start.distance_to(pos) > 0.001
			if player_start == pos: protected = boost and vel.length() > 450.0 and dash_travel_protected
			var contact: Vector2=before+step*contact_t
			if missile or not protected:
				damage_player(float(b.get("damage",0.0)),"missile" if missile else "energy",contact-b.vel.normalized()*80.0,contact)
			else:
				# Deflected harmless shot: a cool ring, no red damage flash or health cue.
				ring(contact,27.0,Color("91cfdf"))
			burst(contact,-b.vel*0.2,GOLD if missile else (Color("91cfdf") if protected else ENERGY),14 if missile else 3)
			if missile: ring(contact,55.0,GOLD)
			bullets.remove_at(i)
		elif wall_distance < INF:
			burst(before + step.normalized() * wall_distance, -b.vel * 0.1, ENERGY, 2)
			bullets.remove_at(i)
		elif b.life <= 0.0:
			bullets.remove_at(i)
		else:
			b.pos = end

func draw_enemy(e) -> void:
	if e.attack_windup > 0.0:
		var muzzle: Vector2 = e.pos + e.attack_aim * (e.radius + 5.0)
		var profile: Dictionary = enemy_profile(e)
		# The displayed spread is the locked attack, not a prediction updated while firing.
		var spread_values: Array = profile.spread
		if e.role=="colossus" and e.boss_layer>=0:
			spread_values = [-0.30,-0.15,0.0,0.15,0.30] if e.boss_attack_mode=="spread" else [0.0]
		for spread in spread_values:
			draw_line(muzzle,muzzle+e.attack_aim.rotated(float(spread))*112.0,Color(0.77,0.60,1.0,0.75),2.0)
		draw_circle(muzzle,6.0+3.0*sin(time*32.0),ENERGY)
	if e.role == "colossus":
		var p: Vector2 = e.pos
		var c: Color = Color("6c7680").lerp(Color("b86138"), e.heat * 0.6)
		if e.flash > 0.0: c = Color("c7bbc0")
		draw_rect(Rect2(p + Vector2(-113, -135), Vector2(226, 192)), c)
		draw_rect(Rect2(p + Vector2(-70, -177), Vector2(140, 65)), c.lightened(0.12))
		for side in [-1, 1]:
			draw_line(p + Vector2(side * 100, -100), p + Vector2(side * 154, 25), c.darkened(0.12), 48)
			draw_line(p + Vector2(side * 58, 40), p + Vector2(side * 88, 171), c.darkened(0.16), 68)
		draw_rect(Rect2(p + Vector2(-52, -151), Vector2(104, 10)), ENERGY)
		draw_circle(p + Vector2(0, -35), 36, Color("232834"))
		draw_circle(p + Vector2(0, -35), 20, ENERGY)
		draw_rect(Rect2(p + Vector2(-130, -202), Vector2(260, 7)), Color("20242c"))
		draw_rect(Rect2(p + Vector2(-130, -202), Vector2(260 * clampf(e.hp / e.max_hp, 0.0, 1.0), 7)), GOLD)
		if e.electric > 0.01:
			draw_arc(p,135,time*9.0,time*9.0+2.4,24,BLUE,3)
		if e.boss_layer>=0:
			var color: Color = [Color("4ee4ed"),BLUE,GOLD,RED][e.boss_layer]
			draw_arc(p,e.radius+9.0,0.0,TAU,64,color,4.0)
			draw_rect(Rect2(p+Vector2(-100,-218),Vector2(200,6)),Color("20242c"))
			draw_rect(Rect2(p+Vector2(-100,-218),Vector2(200*clampf(e.boss_layer_hp/float(BOSS_LAYERS[e.boss_layer]),0.0,1.0),6)),color)
			draw_string(ThemeDB.fallback_font,p+Vector2(-140,-230),BOSS_HINTS[e.boss_layer],HORIZONTAL_ALIGNMENT_LEFT,-1,16,color)
			if e.attack_windup>0.0:
				draw_string(ThemeDB.fallback_font,p+Vector2(-85,-252),{"lane":"SAIA DA FAIXA","missile":"MISSIL","spread":"RAJADA"}.get(e.boss_attack_mode,""),HORIZONTAL_ALIGNMENT_LEFT,-1,17,GOLD)
		return
	super.draw_enemy(e)
	if e.role == "magnetic":
		draw_arc(e.pos, e.radius + 7.0, 0.0, TAU, 40, Color("4ee4ed"), 4.0)
		draw_arc(e.pos, e.radius + 13.0, time * 2.0, time * 2.0 + PI, 20, BLUE, 2.0)
	if e.role == "kinetic":
		draw_arc(e.pos,e.radius+7.0,0.0,TAU,28,Color("ff6655"),3.0)
		draw_string(ThemeDB.fallback_font,e.pos+Vector2(-18,-e.radius-23),"DASH",HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("ff8a70"))
	if e.role == "ram_guard":
		var seal_color: Color = Color("ff9d42") if e.seal_hp>0.0 else GOLD
		draw_arc(e.pos,e.radius+8.0,0.0,TAU,32,seal_color,3.0)
		draw_string(ThemeDB.fallback_font,e.pos+Vector2(-42,-e.radius-25),"LASER: TRAVA" if e.seal_hp>0.0 else "ARREMESSE",HORIZONTAL_ALIGNMENT_LEFT,-1,14,seal_color)
	if e.role == "magnetic":
		draw_string(ThemeDB.fallback_font,e.pos+Vector2(-20,-e.radius-24),"LASER",HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("4ee4ed"))
	if e.role == "armored":
		draw_string(ThemeDB.fallback_font,e.pos+Vector2(-15,-e.radius-24),"RAIO",HORIZONTAL_ALIGNMENT_LEFT,-1,14,BLUE)
		draw_arc(e.pos, e.radius + 5, PI * 0.07, PI * 0.93, 18, Color("b0b9c1"), 5)
		draw_circle(e.pos + Vector2(0, -12), 5, BLUE)
		if e.hp < e.max_hp * 0.66:
			draw_polyline(PackedVector2Array([e.pos + Vector2(-23, -15), e.pos + Vector2(-6, 5), e.pos + Vector2(9, -5), e.pos + Vector2(24, 15)]), Color("20252a"), 3)

func _draw() -> void:
	super._draw()
	draw_set_transform(sd_draw_offset(), 0.0, Vector2.ONE * sd_draw_scale())
	var boss = boss_actor()
	if stage==5 and boss!=null:
		if boss.attack_windup>0.0 and boss.boss_attack_mode=="lane":
			var lane := Rect2(boss_zone().position.x,boss.boss_lane_y-BOSS_LANE_HALF,boss_zone().size.x,BOSS_LANE_HALF*2.0)
			draw_rect(lane,Color(0.85,0.25,0.18,0.16))
			draw_rect(lane,Color(1.0,0.48,0.28,0.75),false,2.0)
		if boss_lane_flash>0.0:
			draw_rect(Rect2(boss_zone().position.x,boss_lane_at-BOSS_LANE_HALF,boss_zone().size.x,BOSS_LANE_HALF*2.0),Color(1.0,0.57,0.28,boss_lane_flash*2.0))
		if boss.boss_layer==2:
			draw_rect(boss_supply_rect().grow(8.0),GOLD,false,2.0)
			draw_string(ThemeDB.fallback_font,boss_supply_rect().position+Vector2(-12,-12),"CARGA",HORIZONTAL_ALIGNMENT_LEFT,-1,15,GOLD)
	for hazard in precision_hazards():
		draw_rect(hazard,Color("502a29"))
		draw_rect(hazard,Color("ff9860"),false,3.0)
		# Warning chevrons along the actual dangerous face, never the safe gap.
		for y in range(int(hazard.position.y)+8,int(hazard.end.y)-8,24):
			draw_line(Vector2(hazard.position.x+4,y),Vector2(hazard.end.x-4,minf(y+12,hazard.end.y)),Color("e7a24e"),4)
		for x in range(int(hazard.position.x)+8,int(hazard.end.x)-8,24):
			draw_line(Vector2(x,hazard.position.y+4),Vector2(minf(x+12,hazard.end.x),hazard.end.y-4),Color(0.9,0.4,0.22,0.35),2)
	var visible: Rect2=render_world_bounds()
	var drawn_gates: Dictionary={}
	for id in gates:
		var wall_id: int=gates[id]
		if drawn_gates.has(wall_id): continue
		drawn_gates[wall_id]=true
		var w: Dictionary = walls[wall_id]
		if not w.alive: continue
		var r: Rect2 = w.rect
		if not visible.intersects(r): continue
		var thermal: bool = w.get("laser_only", false)
		draw_rect(r, Color("875039").lerp(Color("ffac46"), w.heat) if thermal else Color("414d5c"))
		for y in range(int(r.position.y) + 18, int(r.end.y), 66):
			draw_line(Vector2(r.position.x + 4, y), Vector2(r.end.x - 4, y + 16), GOLD if thermal else ENERGY, 3)
		if thermal and not w.fixed:
			draw_rect(Rect2(r.position + Vector2(4, 8), Vector2(r.size.x - 8, 6)), RED)
			draw_rect(Rect2(r.position + Vector2(4, 8), Vector2((r.size.x - 8) * clampf(w.hp / w.max, 0.0, 1.0), 6)), GOLD)
	if missile_emitter_powered():
		draw_rect(Rect2(missile_launcher() - Vector2(15, 20), Vector2(30, 40)), Color("596776"))
		draw_circle(missile_launcher(), 9.0, RED if missile_clock <= 0.65 else GOLD)
		if missile_clock <= 0.65: draw_arc(missile_launcher(), 30.0, 0.0, TAU, 30, RED, 2.0)
	for id in relays:
		var w: Dictionary = walls[id]
		if w.alive:
			var r: Rect2 = w.rect
			draw_rect(r.grow(5), GOLD, false, 2)
			draw_circle(r.get_center(), 14, ENERGY)
	var marker: Vector2 = exit_marker()
	draw_rect(Rect2(marker - Vector2(65, 110), Vector2(130, 220)), Color(0.25, 0.85, 0.60, 0.13))
	draw_line(marker - Vector2(0, 60), marker + Vector2(0, 60), Color("75d9a6"), 4)

	# Boost-readable projectile silhouettes: body length and a bright trailing
	# wake stay distinct from ordinary harmless dash-deflected energy.
	for shot in bullets:
		var at: Vector2=shot.pos
		var axis: Vector2=shot.vel.normalized()
		if shot.get("missile",false):
			var n: Vector2=axis.orthogonal()
			draw_line(at-axis*12,at-axis*39,Color("ff7843"),6)
			draw_colored_polygon(PackedVector2Array([at+axis*16,at-axis*9+n*8,at-axis*9-n*8]),Color("ffe6b0"))
			draw_arc(at,12,0,TAU,18,Color(1,0.54,0.23,0.8),2)
		else:
			draw_line(at-axis*18,at+axis*4,Color("b798ff"),4)
			draw_circle(at,5,Color("f1e4ff"))
	draw_damage_cue()
	draw_set_transform(Vector2.ZERO)

func damage_color(kind: String) -> Color:
	match kind:
		"missile": return Color("ffab52")
		"lane": return Color("ff6653")
		"hazard","turbine": return Color("ffbc63")
		_: return Color("d8a7ff")

func draw_damage_cue() -> void:
	if damage_cue_left<=0.0 or damage_cue.is_empty(): return
	var p: Vector2=damage_cue.contact
	var direction: Vector2=damage_cue.direction
	var c: Color=damage_color(str(damage_cue.kind))
	c.a=clampf(damage_cue_left/0.25,0.0,1.0)
	draw_arc(p,PLAYER_R+12.0,0,TAU,32,c,4.0)
	if direction!=Vector2.ZERO:
		var n: Vector2=direction.orthogonal()
		var tail: Vector2=p-direction*52.0
		draw_colored_polygon(PackedVector2Array([p,tail+n*11.0,tail-direction*10.0,tail-n*11.0]),c)
	draw_circle(p,5.0,Color(1,0.94,0.82,c.a))

func sd_allowed() -> bool:
	return not finished and death_timer < 0.0 and stage in [0, 1, 3, 5]

func sd_candidate(e) -> bool:
	return super.sd_candidate(e) and e.encounter == stage
