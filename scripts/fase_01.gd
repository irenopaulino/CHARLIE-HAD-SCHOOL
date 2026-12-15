extends "res://scripts/laboratorio.gd"

# Campaign is isolated from the approved sandbox. All flight and power math is inherited.
const LEVEL_SIZE := Vector2(16000, 2400)
const LEVEL_FLOOR: float = 2200.0
const SURFACE: float = 930.0
const BUNKER_ROOF: float = 1450.0
const INTRO_ZONE := Rect2(80, 80, 1110, 850)
const ARENA_A := Rect2(1300, 65, 1800, 865)
const SHAFT_ZONE := Rect2(4000, 970, 580, 1230)
const ARENA_B := Rect2(4700, 1500, 1850, 700)
const FACTORY_ZONE := Rect2(8050, 1500, 1500, 700)
const SECURITY_ZONE := Rect2(11050, 1500, 1800, 700)
const BOSS_ZONE := Rect2(13050, 1500, 2250, 700)
const FACTORY_WAVES := [[1, 1, 0, 0, 3, 2], [2, 1, 0, 3, 3, 0, 1]]
const SECURITY_WAVES := [[3, 3, 0, 0, 1, 2], [2, 2, 0, 3, 1, 0, 3]]
const MAINTENANCE_LABELS := ["ABRA O ACESSO SUPERIOR", "DESTRUA O CONTROLADOR INFERIOR", "ATRAVESSE A MANUTENCAO"]
var maintenance_relays: Array[int] = []
const ENERGY := Color("b798ff")
const HEALTH_MAX: float = 100.0
# Actual alpha bounds of the approved articulated standing rig.
var rig_height: float = 44.0
var rig_foot: float = 24.0
var camera_side: float = 1.0
const FRAME_PLAYER: float = 0.17
const FRAME_FLOOR: float = 0.95
const SECRET_LOCATIONS := [Vector2(3400, 1210), Vector2(3560, 205), Vector2(10080, 1530)]
var secrets_found: Array[int] = []
const ARMOR_HP: float = 780.0
const BOSS_HP: float = 2350.0
const STAGE_TITLES := ["AVANCE ATE A PRIMEIRA ARENA", "DESTRUA OS ROBOS DA ARENA", "DESCA PELO BUNKER", "ELIMINE A RESISTENCIA DO BUNKER", "DESTRUA OS DOIS RELES", "DERROTE O COLOSSO", "ALCANCE A SAIDA", "FASE CONCLUIDA"]
const A_WAVES := [[0, 0, 1, 1, 3, 0, 1, 2], [3, 3, 0, 1, 2, 2, 0, 1, 3, 0], [2, 2, 3, 3, 1, 0, 0, 3, 1, 2, 1, 0]]
const B_WAVES := [[1, 0, 1, 2, 0, 3, 3, 1, 0, 0, 3, 0, 3], [2, 0, 3, 1, 2, 3, 0, 1, 3, 0, 2], [0, 3, 2, 2, 1, 1, 3, 0, 3, 2, 1, 0, 3]]
var stage: int = 0
var encounter_wave: int = 0
var next_group: float = -1.0
var gates: Dictionary = {}
var relays: Array[int] = []
var health: float = HEALTH_MAX
var hit_grace: float = 0.0
var damage_flash: float = 0.0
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
var boss_band: int = -1
const MISSILE_LAUNCHER := Vector2(7550, 1790)
const MISSILE_LIMIT: int = 3
const MAX_WINDUPS: int = 2
const SHOT_GAP_SECONDS: float = 0.22

func reset() -> void:
	world_size = LEVEL_SIZE
	world_floor = LEVEL_FLOOR
	auto_waves = false
	super.reset()
	walls.clear()
	enemies.clear()
	gates.clear()
	relays.clear()
	maintenance_relays.clear()
	secrets_found.clear()
	checkpoint.clear()
	stage = 0
	encounter_wave = 0
	next_group = -1.0
	health = HEALTH_MAX
	hit_grace = 0.0
	shot_gap = 0.0
	missile_clock = 1.0
	damage_flash = 0.0
	death_timer = -1.0
	deaths = 0
	level_seconds = 0.0
	finished = false
	var bounds: Rect2 = charlie_visual.standing_bounds()
	rig_height = maxf(1.0,bounds.size.y)
	rig_foot = bounds.end.y
	camera_side = 1.0
	pos = Vector2(250, SURFACE - PLAYER_R)
	build_level()
	cam = campaign_camera_target()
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
	# School foundations, with an isolated optional maintenance basement.
	structure(Rect2(0, SURFACE, 3300, LEVEL_FLOOR - SURFACE))
	structure(Rect2(3300, 1320, 550, LEVEL_FLOOR - 1320))
	structure(Rect2(3850, SURFACE, 100, LEVEL_FLOOR - SURFACE))
	structure(Rect2(3300, SURFACE, 350, 22))
	structure(Rect2(3770, SURFACE, 80, 22))
	add_wall(Rect2(3650, SURFACE, 120, 22), 1)
	# Low school room, with an open side and an overhead flight route.
	# Classroom: clear height about 3.4 standing Charlies, door ~2 heights.
	structure(Rect2(80, 768, 300, 16))
	structure(Rect2(80, 784, 16, SURFACE - 784))
	structure(Rect2(380, 784, 22, 58))
	add_wall(Rect2(380, 842, 22, 88), 0)
	# Optional attic: access from either side through breakable panels.
	structure(Rect2(3290, 115, 530, 18))
	structure(Rect2(3290, 310, 530, 18))
	add_wall(Rect2(3290, 133, 20, 177), 0)
	add_wall(Rect2(3800, 133, 20, 177), 1)
	# Basement shelves create an S-shaped path, without blocking the main shaft.
	structure(Rect2(3480, 1020, 210, 16))
	structure(Rect2(3300, 1130, 190, 16))
	add_wall(Rect2(3490, 1130, 95, 16), 1)
	add_wall(Rect2(3740, 1270, 48, 48), 0, true)
	# Destructible cover changes the arena's air lanes; all edges remain open.
	for x in [1720, 2490]:
		add_wall(Rect2(x, 245, 132, 22), 1)
	# Breakable intermediate mezzanines divide the oversized airspace into readable
	# local fight pockets; never span the arena or block the main progression.
	for x in [1450, 2010, 2710]:
		add_wall(Rect2(x, 580, 112, 18), 1)
	for x in [4860, 5480, 6080]:
		add_wall(Rect2(x, 1920, 104, 18), 1)
	for x in [1880, 2590]:
		add_wall(Rect2(x, 705, 124, 22), 0)
	for x in [5270, 5890]:
		add_wall(Rect2(x, 1605, 120, 22), 1)
	structure(Rect2(4650, 0, LEVEL_SIZE.x - 4650, BUNKER_ROOF))
	gate("a_in", Rect2(1250, 0, 48, SURFACE), false)
	gate("a_out", Rect2(3150, 0, 48, SURFACE), true)
	gate("b_in", Rect2(4650, BUNKER_ROOF, 48, LEVEL_FLOOR - BUNKER_ROOF), false)
	gate("b_out", Rect2(6600, BUNKER_ROOF, 48, LEVEL_FLOOR - BUNKER_ROOF), true)
	gate("puzzle", Rect2(7700, BUNKER_ROOF, 48, LEVEL_FLOOR - BUNKER_ROOF), true)
	walls[gates["puzzle"]].laser_only = true
	gate("factory_in", Rect2(8000, BUNKER_ROOF, 48, LEVEL_FLOOR - BUNKER_ROOF), false)
	gate("factory_out", Rect2(9600, BUNKER_ROOF, 48, LEVEL_FLOOR - BUNKER_ROOF), true)
	gate("maintenance_out", Rect2(10880, BUNKER_ROOF, 48, LEVEL_FLOOR - BUNKER_ROOF), true)
	gate("security_in", Rect2(11000, BUNKER_ROOF, 48, LEVEL_FLOOR - BUNKER_ROOF), false)
	gate("security_out", Rect2(12900, BUNKER_ROOF, 48, LEVEL_FLOOR - BUNKER_ROOF), true)
	gate("boss_in", Rect2(13000, BUNKER_ROOF, 48, LEVEL_FLOOR - BUNKER_ROOF), false)
	gate("boss_out", Rect2(15350, BUNKER_ROOF, 48, LEVEL_FLOOR - BUNKER_ROOF), true)
	# Authored destructible modules leave at least one wide flight lane in every space.
	for x in [650, 1050, 1780, 2400, 2850, 3550]:
		for j in range(3):
			add_wall(Rect2(x, SURFACE - 48.0 * (j + 1), 44, 46), j % 3)
	for x in [1580, 2150, 2680, 3350]:
		add_wall(Rect2(x, 410, 135, 26), 1)
	for x in [500, 1650, 2200, 2950, 3580]:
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
	# Factory: split combat lanes, smashable machinery and throwables.
	for x in [8350, 8890, 9340]:
		add_wall(Rect2(x, 1860, 110, 24), 1)
		add_wall(Rect2(x - 90, 2150, 50, 48), 0, true)
	for x in [8540, 9140]:
		structure(Rect2(x, 2070, 72, 130))
		add_wall(Rect2(x, 2000, 72, 68), 2)
	# Maintenance: a raised bypass and a lower gallery. The first relay
	# physically opens the lower access; the second opens the exit.
	structure(Rect2(9750, 1650, 280, 25))
	structure(Rect2(10200, 1650, 360, 25))
	structure(Rect2(10110, 1900, 30, 300))
	structure(Rect2(10110, BUNKER_ROOF, 30, 225))
	gate("maintenance_shutter", Rect2(10110, 1675, 30, 225), true)
	add_wall(Rect2(9910, 1510, 55, 60), 1)
	maintenance_relays.append(walls.size() - 1)
	add_wall(Rect2(10520, 2050, 65, 65), 2)
	maintenance_relays.append(walls.size() - 1)
	add_wall(Rect2(9800, 2150, 52, 48), 0, true)
	add_wall(Rect2(10430, 2150, 52, 48), 0, true)
	# Security hall: alternate narrow lower paths and upper cover.
	for x in [11400, 12030, 12550]:
		add_wall(Rect2(x, 1720, 145, 24), 1)
		add_wall(Rect2(x - 80, 2150, 55, 48), 0, true)
	for x in [11650, 12350]:
		structure(Rect2(x, 2090, 78, 110))
		add_wall(Rect2(x, 2020, 78, 68), 2)
	for x in [13400, 15100]:
		add_wall(Rect2(x, LEVEL_FLOOR - 48, 65, 46), 0, true)

# Fixed gameplay scale, derived from viewport height rather than resolution.
# The original user calibration remains available as an explicit override.
func presentation_apply() -> void:
	super.presentation_apply()
	if not presentation_camera_chosen:
		presentation_camera = 1
		presentation_zoom = 1.0

func campaign_zoom() -> float:
	return screen_size().y * FRAME_PLAYER / rig_height * presentation_zoom

func presentation_visible_size() -> Vector2:
	return screen_size() / campaign_zoom()

func campaign_floor_at(p: Vector2) -> float:
	var floor_y: float = world_floor
	for w in walls:
		if not w.alive or not w.fixed or w.flying: continue
		var r: Rect2 = w.rect
		if r.size.x <= r.size.y and r.size.x < 100.0: continue
		if p.x >= r.position.x and p.x <= r.end.x and r.position.y >= p.y + PLAYER_R - 1.0:
			floor_y = minf(floor_y, r.position.y)
	return floor_y

func campaign_camera_target() -> Vector2:
	var s: Vector2 = presentation_visible_size()
	var ground: float = campaign_floor_at(pos)
	var y: float = minf(pos.y - s.y * 0.5 + camera_lead.y, ground - s.y * FRAME_FLOOR)
	return Vector2(pos.x - s.x * (0.5 - 0.16*camera_side) + camera_lead.x, y).clamp(Vector2.ZERO, (world_size - s).max(Vector2.ZERO))

func presentation_origin() -> Vector2:
	var s: Vector2 = presentation_visible_size()
	var limit: Vector2 = (world_size - s).max(Vector2.ZERO)
	var low: Vector2 = (pos - s * Vector2(0.85, 0.91)).clamp(Vector2.ZERO, limit)
	var high: Vector2 = (pos - s * Vector2(0.15, 0.12)).clamp(Vector2.ZERO, limit)
	return cam.clamp(low, high)

func presentation_attack_visible(at: Vector2) -> bool:
	return Rect2(presentation_origin(), presentation_visible_size()).grow(-12.0).has_point(at)

func sd_draw_scale() -> float:
	if sd_state == 2: return sd_zoom
	return lerpf(campaign_zoom(), sd_zoom, sd_mix)

func update_camera(dt: float) -> void:
	var s: Vector2 = presentation_visible_size()
	var look: float = facing
	if boost and absf(vel.x) > 25.0: look = signf(vel.x)
	elif absf(hover_input.x) > 0.12: look = signf(hover_input.x)
	elif not laser and not lightning and absf(vel.x) > 25.0: look = signf(vel.x)
	camera_side = lerpf(camera_side,look,1.0-exp(-dt*7.0))
	var lead_limit: float = 0.035 if instant_dash and boost else 0.10
	var lead: Vector2 = (vel * 0.08).clamp(-s * lead_limit, s * lead_limit) * camera_fx_scale
	camera_lead = camera_lead.lerp(lead, 1.0 - exp(-dt * 10.0))
	cam = cam.lerp(campaign_camera_target(), 1.0 - exp(-dt * (11.0 if boost else 8.0)))
	cam = presentation_origin()
	shake = move_toward(shake, 0.0, dt * 72.0)
	camera_kick *= exp(-dt * 20.0)
	shake_offset = (camera_kick + Vector2(sin(time * 89.0), cos(time * 113.0)) * shake * 0.35).limit_length(14.0) * camera_fx_scale

func draw_player() -> void:
	# Retain the campaign floor alignment with the shared articulated rig.
	var dashing: bool = boost or dash_travel_protected or sd_state in [1, 3]
	var foot_offset := Vector2.ZERO if dashing else Vector2(0,PLAYER_R-rig_foot)
	draw_charlie_visual(foot_offset, campaign_floor_at(pos) - pos.y > PLAYER_R + 3.0)

func discover_secrets() -> void:
	for i in range(SECRET_LOCATIONS.size()):
		if i in secrets_found: continue
		if pos.distance_to(SECRET_LOCATIONS[i]) < 33.0:
			secrets_found.append(i)
			announce("SEGREDO %d/%d DESCOBERTO" % [secrets_found.size(), SECRET_LOCATIONS.size()])

func announce(value: String) -> void:
	notice = value
	notice_time = 2.5

func remaining(group: int) -> int:
	var count: int = 0
	for e in enemies:
		if e.alive and e.encounter == group: count += 1
	return count

func objective_text() -> String:
	if stage == 2: return "ENCONTRE A DESCIDA / EXPLORE OS SEGREDOS"
	if stage == 8: return "FABRICA: ELIMINE A RESISTENCIA"
	if stage == 9:
		var step: int = 0 if walls[maintenance_relays[0]].alive else (1 if walls[maintenance_relays[1]].alive else 2)
		return MAINTENANCE_LABELS[step]
	if stage == 10: return "SEGURANCA: LIBERE O COMANDO"
	if stage == 11: return "ALCANCE A SALA DO COLOSSO"
	if stage == 4 and relays_remaining() == 0 and gate_closed("puzzle"): return "DERRETA A PORTA TERMICA"
	if stage == 5:
		for e in enemies:
			if e.alive and e.role == "colossus":
				if e.hp / e.max_hp < 0.34: return "COLOSSO: INTERCEPTE OS MISSEIS"
				if e.hp / e.max_hp < 0.67: return "COLOSSO: ESQUIVE DO LEQUE"
				return "COLOSSO: ATAQUE O NUCLEO"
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
	for i in range(kinds.size()):
		var kind: int = int(kinds[i])
		var e = Alvo.new(Vector2.ZERO, kind)
		if i == armored_index:
			e.role = "armored"
			e.hp = ARMOR_HP
			e.max_hp = ARMOR_HP
			e.mass = 7.0
			e.radius = 43.0
		if group in [1, 10] and encounter_wave == 1 and i == 0:
			e.role = "magnetic"
			e.hp = 180.0
			e.max_hp = e.hp
			e.radius = 28.0
		e.region = region
		e.encounter = group
		e.pos = spawn_position(region, kind, e.radius, i + encounter_wave * 3)
		e.attack = 0.65 + float(i % 7) * 0.14
		enemies.append(e)

func spawn_arena_group() -> void:
	if stage == 1:
		spawn_group(A_WAVES[encounter_wave], ARENA_A, 1)
	elif stage == 3:
		spawn_group(B_WAVES[encounter_wave], ARENA_B, 3, 0 if encounter_wave == 1 else -1)
	elif stage == 8:
		spawn_group(FACTORY_WAVES[encounter_wave], FACTORY_ZONE, 8, 0 if encounter_wave == 1 else -1)
	elif stage == 10:
		spawn_group(SECURITY_WAVES[encounter_wave], SECURITY_ZONE, 10, 1 if encounter_wave == 1 else -1)
	wave = encounter_wave + 1
	announce("ONDA %d / %d" % [wave, arena_wave_count()])

func arena_wave_count() -> int:
	return 2 if stage in [8, 10] else 3

func arena_gate(which: int, entrance: bool) -> String:
	var name: String = "a" if which == 1 else ("b" if which == 3 else ("factory" if which == 8 else "security"))
	return name + ("_in" if entrance else "_out")

func enter_arena(which: int) -> void:
	stage = which
	encounter_wave = 0
	next_group = -1.0
	set_gate(arena_gate(which, true), true)
	health = HEALTH_MAX
	spawn_arena_group()
	save_checkpoint()

func start_boss() -> void:
	boss_band = -1
	stage = 5
	encounter_wave = 0
	next_group = -1.0
	wave = 1
	set_gate("boss_in", true)
	health = HEALTH_MAX
	var e = Alvo.new(Vector2(14630, 2097), 2)
	e.role = "colossus"
	e.region = BOSS_ZONE
	e.encounter = 5
	e.radius = 88.0
	e.mass = 32.0
	e.hp = BOSS_HP
	e.max_hp = BOSS_HP
	e.attack = 1.4
	enemies.append(e)
	spawn_group([0, 3, 0, 3], BOSS_ZONE, 5)
	save_checkpoint()
	announce("COLOSSO - CONFRONTO FINAL")

func advance_stage(dt: float) -> void:
	match stage:
		0:
			if pos.x > 1380.0: enter_arena(1)
		1, 3, 8, 10:
			if remaining(stage) > 0:
				next_group = -1.0
				return
			if encounter_wave < arena_wave_count() - 1:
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
				elif stage == 3:
					set_gate("b_in", false)
					set_gate("b_out", false)
					stage = 4
					bullets.clear()
					health = HEALTH_MAX
					save_checkpoint()
					missile_clock = 1.0
					announce("DESTRUA OS RELES - ATENCAO AOS MISSEIS")
				else:
					set_gate(arena_gate(stage, true), false)
					set_gate(arena_gate(stage, false), false)
					stage = 9 if stage == 8 else 11
					bullets.clear()
					health = HEALTH_MAX
					save_checkpoint()
					announce("MANUTENCAO - SIGA OS CIRCUITOS" if stage == 9 else "SALA DE COMANDO LIBERADA")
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
			if not gate_closed("puzzle") and pos.x > 8130.0: enter_arena(8)
		9:
			if not walls[maintenance_relays[0]].alive and gate_closed("maintenance_shutter"):
				set_gate("maintenance_shutter", false)
				save_checkpoint()
				announce("ACESSO INFERIOR LIBERADO")
			if not gate_closed("maintenance_shutter") and not walls[maintenance_relays[1]].alive and gate_closed("maintenance_out"):
				set_gate("maintenance_out", false)
				save_checkpoint()
				announce("SISTEMA DE SEGURANCA DESATIVADO")
			if not gate_closed("maintenance_out") and pos.x > 11130.0: enter_arena(10)
		11:
			if pos.x > 13130.0: start_boss()
		5:
			for e in enemies:
				if not e.alive or e.role != "colossus": continue
				var fraction: float = e.hp / e.max_hp
				var band: int = 0 if fraction >= 0.67 else (1 if fraction >= 0.34 else 2)
				if band != boss_band:
					boss_band = band
					if band == 1: announce("COLOSSO: LEQUE AMPLIADO - DESVIE")
					elif band == 2: announce("COLOSSO: MISSEIS - INTERCEPTE")
			if remaining(5) == 0:
				set_gate("boss_in", false)
				set_gate("boss_out", false)
				stage = 6
				bullets.clear()
				health = HEALTH_MAX
				save_checkpoint()
				announce("COLOSSO DESTRUIDO")
		6:
			if pos.x > 15650.0:
				stage = 7
				finished = true
				vel = Vector2.ZERO
				announce("FASE CONCLUIDA")

func save_checkpoint() -> void:
	var actors: Array[Dictionary] = []
	for e in enemies:
		if not e.alive: continue
		actors.append({"pos": e.pos, "kind": e.kind, "role": e.role, "encounter": e.encounter, "region": e.region, "radius": e.radius, "mass": e.mass, "hp": e.hp, "max_hp": e.max_hp, "attack": e.attack, "phase": e.phase})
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
	cam = campaign_camera_target()
	for p in power_loops: p.stop()
	for p in audio: p.stop()
	touch_positions.clear()
	touch_origins.clear()
	left_id = -1
	right_id = -1
	laser_id = -1
	lightning_id = -1
	announce("CHECKPOINT - TENTE NOVAMENTE")

func electric_damage(target, amount: float) -> float:
	if target.role == "armored": return maxf(target.hp, amount)
	# The boss takes full electrical damage but cannot be permanently stunned by a held beam.
	if target.role == "colossus": target.stun = 0.0
	return amount

func can_grab_target(target) -> bool:
	return target.role not in ["colossus", "magnetic"]

func electric_reachable(origin: Vector2, destination: Vector2) -> bool:
	return not line_blocked(origin, destination)

func update_weapons(dt: float) -> void:
	super.update_weapons(dt)
	# Campaign relay receptors accept direct lightning as well as impacts and laser.
	if not lightning or stage not in [4, 9]: return
	var origin: Vector2 = pos + Vector2(facing * 4.0, -9.0)
	var best: int = -1
	var best_distance: float = 700.0
	for id in (relays if stage == 4 else maintenance_relays):
		var w: Dictionary = walls[id]
		if not w.alive: continue
		var center: Vector2 = w.rect.get_center()
		var offset: Vector2 = center - origin
		var distance: float = offset.length()
		if distance < 0.01 or distance >= best_distance or offset.normalized().dot(aim) < 0.55: continue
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
	# Keep the base chain when it hits robots; otherwise replace the empty arc.
	if arcs.size() == 2 and arcs[1].is_equal_approx(origin + aim * 230.0):
		arcs[1] = contact
	elif arcs.size() < 2:
		arcs.assign([origin, contact])
	relay.hp -= lightning_dps * dt
	relay.heat = minf(1.0, relay.heat + dt * 2.0)
	relay.heat_pos = contact
	if time >= next_electric_fx:
		burst(contact, Vector2.ZERO, BLUE, 2)
		next_electric_fx = time + 0.085
	if relay.hp <= 0.0:
		break_wall(relay, aim, 300.0, false)

func _physics_process(dt: float) -> void:
	if presentation_open:
		queue_redraw()
		return
	var raw_dt: float = dt
	dt = sd_world_dt(dt)
	notice_time = maxf(0.0, notice_time - dt)
	damage_flash = maxf(0.0, damage_flash - dt * 3.5)
	hit_grace = maxf(0.0, hit_grace - dt)
	if death_timer >= 0.0:
		sd_flash = maxf(0.0, sd_flash - raw_dt * 3.5)
		death_timer -= dt
		if death_timer <= 0.0: restore_checkpoint()
		queue_redraw()
		return
	if finished:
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
		check_precision_hazards(player_before_tick, pos)
		if death_timer < 0.0:
			update_missile_corridor(dt)
			if sd_state == 0:
				discover_secrets()
				advance_stage(dt)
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
			result.assign([Rect2(15510, BUNKER_ROOF, 45, 280), Rect2(15510, 1870, 45, LEVEL_FLOOR - 1870)])
	return result

func check_precision_hazards(from: Vector2, to: Vector2) -> void:
	var travel: Vector2 = to - from
	for hazard in precision_hazards():
		var bounds: Rect2 = hazard.grow(PLAYER_R)
		if bounds.has_point(from) or bounds.has_point(to) or (travel.length() > 0.001 and ray_rect(from, travel.normalized(), bounds, travel.length()) >= 0.0):
			hit_grace = 0.0
			damage_player(HEALTH_MAX)
			announce("RISCO AMBIENTAL - VOO PRECISO")
			return

func damage_player(amount: float) -> void:
	if amount <= 0.0 or death_timer >= 0.0 or finished or hit_grace > 0.0: return
	health = maxf(0.0, health - amount)
	hit_grace = 0.10
	damage_flash = 0.75
	shake = maxf(shake, 5.0)
	sound(impact_sound, -17.0, 0.72)
	if health <= 0.0:
		sd_cancel()
		sd_mix = 0.0
		deaths += 1
		death_timer = 1.1
		boost = false
		laser = false
		lightning = false
		vel = Vector2.ZERO
		for p in power_loops: p.stop()
		announce("CHARLIE DERROTADO")

# Same pursuit and stun rules as v0.2, but each authored encounter has physical bounds.
# Axis separation avoids ground enemies becoming stuck when gravity pushes into a floor.
func update_enemies(dt: float) -> void:
	if stage in [2, 4, 6, 9, 11]:
		for actor in enemies: actor.attack_windup = 0.0
		return
	shot_gap = maxf(0.0, shot_gap - dt)
	var preparing: int = 0
	for actor in enemies:
		if actor.alive and actor.attack_windup > 0.0: preparing += 1
	for e in enemies:
		if not e.alive: continue
		e.impact_lock = maxf(0.0, e.impact_lock - dt)
		e.flash = maxf(0.0, e.flash - dt)
		e.stun = maxf(0.0, e.stun - dt)
		e.heat = maxf(0.0, e.heat - dt * 0.7)
		e.electric = maxf(0.0, e.electric - dt * 3.0)
		if e.attack_windup > 0.0 and (e == held or e.stun > 0.0 or e.hit_pause > 0.0001):
			e.attack_windup = 0.0
			e.attack = 0.25
			preparing = maxi(0, preparing - 1)
		if e == held:
			e.hit_pause = 0.0
			continue
		if e.hit_pause > 0.0001:
			e.hit_pause = maxf(0.0, e.hit_pause - dt)
			continue
		var to_player: Vector2 = pos - e.pos
		var region: Rect2 = e.region
		var radius_vector := Vector2(e.radius, e.radius)
		var pursuit: Vector2 = pos.clamp(region.position + radius_vector, region.end - radius_vector)
		var flying: bool = e.kind == 0 or e.kind == 3
		var boss: bool = e.role == "colossus"
		if e.stun <= 0:
			var goal := Vector2.ZERO
			if flying:
				var orbit: Vector2 = Vector2.from_angle(time * (0.7 if e.kind == 0 else 1.4) + e.phase) * (150.0 if e.kind == 0 else 95.0)
				goal = ((pursuit + orbit).clamp(region.position + radius_vector, region.end - radius_vector) - e.pos).limit_length(170.0 if e.kind == 0 else 350.0)
			else:
				var move_speed: float = 72.0 if boss else (95.0 if e.kind == 2 else 155.0)
				goal.x = clampf(pursuit.x - e.pos.x, -move_speed, move_speed)
				goal.y = e.vel.y + 920.0 * dt
			e.vel = e.vel.move_toward(goal, 720.0 * dt)
		else:
			if not flying: e.vel.y += 850.0 * dt
			e.vel *= exp(-dt * 1.3)
		move_actor(e, dt)
		e.attack = maxf(0.0, e.attack - dt)
		var direction: Vector2 = (pos - e.pos).normalized()
		if direction == Vector2.ZERO: direction = Vector2.UP
		var muzzle: Vector2 = e.pos + direction * (e.radius + 5.0)
		var visible: bool = presentation_attack_visible(e.pos)
		var eligible: bool = visible and e.stun <= 0.0 and e.pos.distance_to(pos) < (1100.0 if boss else 850.0) and not line_blocked(muzzle, pos)
		if e.attack_windup > 0.0:
			if not eligible:
				e.attack_windup = 0.0
				e.attack = 0.25
				preparing = maxi(0, preparing - 1)
			else:
				e.attack_windup = maxf(0.0001, e.attack_windup - dt)
				if e.attack_windup <= 0.0001 and shot_gap <= 0.0 and bullets.size() < 145:
					var locked: Vector2 = e.attack_aim
					muzzle = e.pos + locked * (e.radius + 5.0)
					if boss:
						var fraction: float = e.hp / e.max_hp
						if fraction < 0.34:
							var missile_count: int = 0
							for shot in bullets:
								if shot.get("missile", false): missile_count += 1
							if missile_count < MISSILE_LIMIT: fire_missile(muzzle, locked)
							e.attack = 2.1
							ring(muzzle, 62.0, GOLD)
						else:
							var spread_angles: Array[float] = [-0.19, 0.0, 0.19] if fraction >= 0.67 else [-0.32, -0.16, 0.0, 0.16, 0.32]
							for spread in spread_angles:
								fire_energy(muzzle, locked.rotated(spread), 520.0, 12.0)
							e.attack = 1.35
							ring(muzzle, 62.0, ENERGY)
					else:
						fire_energy(muzzle, locked, 440.0 if e.kind == 2 else 620.0, 7.0 if e.kind == 2 else 4.0)
						e.attack = randf_range(0.8, 1.7) if e.kind != 2 else 2.4
					e.attack_windup = 0.0
					preparing = maxi(0, preparing - 1)
					shot_gap = SHOT_GAP_SECONDS
		elif eligible and e.attack <= 0.0 and preparing < MAX_WINDUPS:
			e.attack_aim = direction
			e.attack_windup = 0.55 if boss else 0.35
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
		if w.alive and ray_rect(from, delta / distance, w.rect, distance) >= 0.0: return true
	return false

func fire_energy(origin: Vector2, direction: Vector2, speed: float, damage: float) -> void:
	if bullets.size() >= 150: return
	bullets.append({"pos": origin, "vel": direction * speed, "life": 2.4, "damage": damage, "color": ENERGY, "fresh": true})

func update_missile_corridor(dt: float) -> void:
	if stage != 4 or not gate_closed("puzzle"): return
	var visible: bool = presentation_attack_visible(MISSILE_LAUNCHER)
	var offset: Vector2 = pos - MISSILE_LAUNCHER
	if not visible or pos.x < 6700.0 or offset.length() < 140.0 or offset.length() > 850.0 or line_blocked(MISSILE_LAUNCHER, pos):
		missile_clock = maxf(missile_clock, 0.65)
		return
	var active: int = 0
	for shot in bullets:
		if shot.get("missile", false): active += 1
	if active >= MISSILE_LIMIT: return
	missile_clock -= dt
	if missile_clock <= 0.0:
		fire_missile(MISSILE_LAUNCHER, offset.normalized())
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
			if missile or not protected: damage_player(float(b.get("damage", 0.0)))
			burst(before + step * contact_t, -b.vel * 0.2, GOLD if missile else ENERGY, 14 if missile else 3)
			if missile: ring(before + step * contact_t, 55.0, GOLD)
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
		draw_line(muzzle, muzzle + e.attack_aim * 112.0, Color(0.77, 0.60, 1.0, 0.75), 2.0)
		draw_circle(muzzle, 6.0 + 3.0 * sin(time * 32.0), GOLD if e.role == "colossus" and e.hp / e.max_hp < 0.34 else ENERGY)
	if e.role == "colossus":
		draw_set_transform(sd_world_to_screen(e.pos), 0.0, Vector2.ONE * sd_draw_scale() * (e.radius / 180.0))
		var p: Vector2 = Vector2.ZERO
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
			draw_arc(p, 135, time * 9.0, time * 9.0 + 2.4, 24, BLUE, 3)
		draw_set_transform(sd_draw_offset(), 0.0, Vector2.ONE * sd_draw_scale())
		return
	super.draw_enemy(e)
	if e.role == "magnetic":
		draw_arc(e.pos, e.radius + 7.0, 0.0, TAU, 40, Color("4ee4ed"), 4.0)
		draw_arc(e.pos, e.radius + 13.0, time * 2.0, time * 2.0 + PI, 20, BLUE, 2.0)
	if e.role == "armored":
		draw_arc(e.pos, e.radius + 5, PI * 0.07, PI * 0.93, 18, Color("b0b9c1"), 5)
		draw_circle(e.pos + Vector2(0, -12), 5, BLUE)
		if e.hp < e.max_hp * 0.66:
			draw_polyline(PackedVector2Array([e.pos + Vector2(-23, -15), e.pos + Vector2(-6, 5), e.pos + Vector2(9, -5), e.pos + Vector2(24, 15)]), Color("20252a"), 3)

# Art pass: monoline cartoon outlines, flat warm/cool fills, authored architecture.
# All details are background or attached to physical collision rectangles.
const STAGE_INK := Color("302522")
const STAGE_CREAM := Color("d8b592")
const STAGE_SHADOW := Color("79594d")

func visible_world_rect() -> Rect2:
	var scale: float = sd_draw_scale()
	return Rect2(-sd_draw_offset()/scale, screen_size()/scale).grow(35.0)

func draw_stage_background() -> void:
	var screen: Vector2 = screen_size()
	draw_rect(Rect2(Vector2.ZERO,screen),Color("786b78"))
	var visible: Rect2 = visible_world_rect()
	draw_set_transform(sd_draw_offset(),0.0,Vector2.ONE*sd_draw_scale())
	# Surface exterior: muted dusk, layered silhouettes and warm school windows.
	if visible.position.y < SURFACE:
		draw_rect(Rect2(0,0,4650,SURFACE),Color("a58a91"))
		draw_rect(Rect2(0,450,4650,480),Color("bd9a8a"))
		for i in range(maxi(0,floori(visible.position.x/190.0)-2),mini(25,ceili(visible.end.x/190.0)+2)):
			var x: float = i*190.0
			var h: float = 145.0+float((i*73)%160)
			draw_rect(Rect2(x,SURFACE-h-145,155,h+145),Color("756778"))
		# School facade follows the playable strip; room scale follows the character.
		draw_rect(Rect2(0,620,1250,310),Color("bc916f"))
		draw_rect(Rect2(0,620,1250,17),STAGE_INK)
		draw_rect(Rect2(0,810,1250,120),Color("99705a"))
		for i in range(maxi(0,floori(visible.position.x/130.0)-1),mini(10,ceili(visible.end.x/130.0)+1)):
			var x: float = i*130.0+20.0
			var r := Rect2(x,665,88,108)
			draw_rect(r,STAGE_INK)
			draw_rect(r.grow(-4),Color("786d78"))
			draw_rect(Rect2(x+8,671,72,45),Color("c6a67f"))
			draw_line(Vector2(x+44,669),Vector2(x+44,768),STAGE_INK,3)
			draw_line(Vector2(x+4,718),Vector2(x+84,718),STAGE_INK,3)
			draw_rect(Rect2(x,780,88,5),Color("eed1a4"))
		# Courtyard / gym: lower brick courses and distant roof structures.
		for i in range(maxi(0,floori((visible.position.x-1280.0)/230.0)-1),mini(13,ceili((visible.end.x-1280.0)/230.0)+1)):
			var x: float = 1280.0+i*230.0
			draw_rect(Rect2(x,535,205,395),Color("8d7068"))
			draw_rect(Rect2(x,535,205,10),STAGE_INK)
			draw_rect(Rect2(x+20,573,165,175),Color("655d70"))
			for j in range(1,4):
				draw_line(Vector2(x+20+j*41,573),Vector2(x+20+j*41,748),Color("a38b89"),3)
	# Basement and shaft, then industrial sectors, painted behind actors.
	if visible.end.y > SURFACE:
		draw_rect(Rect2(3300,SURFACE,1350,LEVEL_FLOOR-SURFACE),Color("73605d"))
		draw_rect(Rect2(4650,BUNKER_ROOF,LEVEL_SIZE.x-4650,LEVEL_FLOOR-BUNKER_ROOF),Color("655e68"))
		var start: int = maxi(0,floori((visible.position.x-4650.0)/145.0)-1)
		var stop: int = mini(79,ceili((visible.end.x-4650.0)/145.0)+1)
		for i in range(start,stop):
			var x: float = 4650.0+i*145.0
			var factory: bool = x >= 8000.0 and x < 9600.0
			var secure: bool = x >= 11000.0
			var panel: Color = Color("8c7764") if factory else (Color("6f747c") if secure else Color("82706d"))
			draw_rect(Rect2(x+4,1490,137,680),panel)
			draw_rect(Rect2(x+9,1495,127,670),panel.darkened(0.09),false,2)
			for yy in [1660.0,1860.0,2060.0]:
				draw_rect(Rect2(x+12,yy,121,7),STAGE_INK)
			draw_rect(Rect2(x+9,1515,115,12),Color("c4aa80"))
			draw_rect(Rect2(x+20,1518,95,5),Color("f0d4a0"))
			if factory:
				draw_circle(Vector2(x+72,1930),38,STAGE_INK)
				draw_circle(Vector2(x+72,1930),30,Color("aa916d"))
				draw_line(Vector2(x+72,1898),Vector2(x+72,1962),STAGE_INK,3)
			elif secure:
				draw_rect(Rect2(x+25,1760,95,82),STAGE_INK)
				draw_rect(Rect2(x+29,1764,87,74),Color("526b72"))
				draw_rect(Rect2(x+35,1770,75,10),Color("94a69e"))
			else:
				draw_line(Vector2(x+120,1540),Vector2(x+120,2150),Color("51474b"),9)
				draw_line(Vector2(x+118,1540),Vector2(x+118,2150),Color("ac917b"),3)
	draw_set_transform(Vector2.ZERO)

func draw_stage_floor() -> void:
	draw_rect(Rect2(0,world_floor,world_size.x,world_size.y-world_floor),Color("644a40"))
	draw_rect(Rect2(0,world_floor,world_size.x,9),Color("c09a70"))
	draw_line(Vector2(0,world_floor),Vector2(world_size.x,world_floor),STAGE_INK,2.0)
	var visible: Rect2 = visible_world_rect()
	for i in range(maxi(0,floori(visible.position.x/50.0)),mini(320,ceili(visible.end.x/50.0)+1)):
		var x: float = i*50.0
		draw_line(Vector2(x,world_floor+9),Vector2(x,world_floor+29),Color("40312e"),1.5)

func draw_stage_walls() -> void:
	var visible: Rect2 = visible_world_rect()
	for w in walls:
		if not w.alive: continue
		var r: Rect2 = w.rect
		if not visible.intersects(r.grow(4)): continue
		var colors: Array[Color] = [Color("b28558"),Color("8d8580"),Color("726b75")]
		var fill: Color = Color("75584c") if w.fixed else colors[w.material]
		if w.fixed and r.position.y >= BUNKER_ROOF: fill = Color("6c646b")
		draw_rect(r,fill)
		var bevel: float = minf(5.0,minf(r.size.x,r.size.y)*0.25)
		draw_rect(Rect2(r.position+Vector2(1,1),Vector2(maxf(0.0,r.size.x-2),bevel)),fill.lightened(0.22))
		draw_rect(r,STAGE_INK,false,1.6)
		if w.fixed and r.size.x > 100.0 and r.size.y > 30.0:
			# Draw only the visible masonry, not the entire huge foundation.
			var clipped: Rect2 = r.intersection(visible)
			for yy in range(floori(clipped.position.y/22.0)*22,ceili(clipped.end.y),22):
				if yy > r.position.y+8:
					draw_line(Vector2(clipped.position.x,yy),Vector2(clipped.end.x,yy),fill.darkened(0.18),1.0)
		elif w.movable and r.size.x > 16.0 and r.size.y > 16.0:
			draw_rect(r.grow(-5),fill.darkened(0.18),false,2)
			draw_line(r.position+Vector2(6,6),r.end-Vector2(6,6),STAGE_INK,2)
			draw_line(Vector2(r.end.x-6,r.position.y+6),Vector2(r.position.x+6,r.end.y-6),STAGE_INK,2)
		elif not w.fixed and r.size.x > 20.0:
			draw_circle(r.position+Vector2(6,6),2,STAGE_INK)
			draw_circle(Vector2(r.end.x-6,r.position.y+6),2,STAGE_INK)
		if w.hp < w.max:
			draw_line(r.position+Vector2(1,1),r.position+Vector2(r.size.x*clampf(w.hp/w.max,0,1),1),GOLD,2)
		if w.heat > 0.01:
			draw_circle(w.heat_pos,4.0+7.0*w.heat,Color(1.0,0.26,0.06,w.heat*0.7))
			draw_circle(w.heat_pos,2.0,Color("ffd09a"))

func _draw() -> void:
	super._draw()
	draw_set_transform(sd_draw_offset(), 0.0, Vector2.ONE * sd_draw_scale())
	for hazard in precision_hazards():
		draw_rect(hazard, Color("557c36"))
		draw_rect(hazard, Color("c6e66b"), false, 3.0)
		for x in range(int(hazard.position.x) + 8, int(hazard.end.x), 24):
			draw_line(Vector2(x, hazard.position.y + 3), Vector2(minf(x + 12, hazard.end.x), minf(hazard.position.y + 16, hazard.end.y)), Color("d3e88b"), 3.0)
	for id in gates:
		var w: Dictionary = walls[gates[id]]
		if not w.alive: continue
		var r: Rect2 = w.rect
		var thermal: bool = w.get("laser_only", false)
		draw_rect(r, Color("925b3f").lerp(Color("ffac46"), w.heat) if thermal else Color("665b62"))
		draw_rect(r,STAGE_INK,false,2.0)
		for y in range(int(r.position.y) + 18, int(r.end.y), 66):
			draw_line(Vector2(r.position.x + 4, y), Vector2(r.end.x - 4, y + 16), GOLD if thermal else ENERGY, 3)
		if thermal and not w.fixed:
			draw_rect(Rect2(r.position + Vector2(4, 8), Vector2(r.size.x - 8, 6)), RED)
			draw_rect(Rect2(r.position + Vector2(4, 8), Vector2((r.size.x - 8) * clampf(w.hp / w.max, 0.0, 1.0), 6)), GOLD)
	if stage == 4 and gate_closed("puzzle"):
		draw_rect(Rect2(MISSILE_LAUNCHER - Vector2(15, 20), Vector2(30, 40)), Color("596776"))
		draw_circle(MISSILE_LAUNCHER, 9.0, RED if missile_clock <= 0.65 else GOLD)
		if missile_clock <= 0.65: draw_arc(MISSILE_LAUNCHER, 30.0, 0.0, TAU, 30, RED, 2.0)
	for id in relays + maintenance_relays:
		var w: Dictionary = walls[id]
		if w.alive:
			var r: Rect2 = w.rect
			draw_rect(r.grow(5), GOLD, false, 2)
			draw_circle(r.get_center(), 14, ENERGY)
	# Mark optional discoveries in the world, not on the mandatory route.
	for i in range(SECRET_LOCATIONS.size()):
		if i in secrets_found: continue
		var p: Vector2 = SECRET_LOCATIONS[i]
		draw_circle(p, 12.0, Color("e6c37c"))
		draw_arc(p, 20.0 + sin(time * 3.0) * 3.0, 0.0, TAU, 24, GOLD, 2.0)
	var marker: Vector2 = Vector2(15680, 1790)
	draw_rect(Rect2(marker - Vector2(65, 110), Vector2(130, 220)), Color(0.25, 0.85, 0.60, 0.13))
	draw_line(marker - Vector2(0, 60), marker + Vector2(0, 60), Color("75d9a6"), 4)
	draw_set_transform(Vector2.ZERO)

func sd_allowed() -> bool:
	return not finished and death_timer < 0.0 and stage in [0, 1, 3, 5, 8, 10]

func sd_candidate(e) -> bool:
	return super.sd_candidate(e) and e.encounter == stage
