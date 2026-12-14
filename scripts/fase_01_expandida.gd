extends "res://scripts/fase_01.gd"

# Greybox: sequential rooms, not timed waves. Geometry is separate from visual art.
# Each room belongs to one of the 11 authored sectors. Reuse the original combat solver.
const ROOMS := [
	{"sector":0,"width":1800,"mode":"fight","name":"ACESSO","hint":"ENCONTRE A PASSAGEM","roles":["drone","ground","drone"],"layout":"","variant":0,"id":0},
	{"sector":0,"width":1250,"mode":"scan","name":"LEITOR DE SEGURANCA","hint":"ACOMPANHE O LEITOR EM VOO","roles":[],"layout":"cargo","variant":0,"id":1},
	{"sector":1,"width":1250,"mode":"fight","name":"GALERIA CINETICA","hint":"DASH: DESTRUA O CINETICO","roles":["kinetic"],"layout":"","variant":0,"id":2},
	{"sector":2,"width":1250,"mode":"fight","name":"ESCUDO MAGNETICO","hint":"LASER: DESTRUA O ESCUDO","roles":["magnetic"],"layout":"","variant":0,"id":7},
	{"sector":3,"width":1250,"mode":"fight","name":"CURTO CIRCUITO","hint":"RAIO: DESTRUA O BLINDADO","roles":["armored"],"layout":"","variant":0,"id":10},
	{"sector":4,"width":1300,"mode":"fight","name":"PATIO FISICO","hint":"AGARRE E ARREMESSE O GUARDA","roles":["physical"],"layout":"cargo","variant":0,"id":13},
	{"sector":5,"width":3350,"mode":"machine","name":"TRANSMISSAO DE TORQUE","hint":"TRANSMISSAO DE TORQUE","roles":[],"layout":"","variant":0,"id":3},
	{"sector":5,"width":3350,"mode":"machine","name":"DISTRIBUIDOR OPTICO","hint":"DISTRIBUIDOR OPTICO","roles":[],"layout":"","variant":0,"id":8},
	{"sector":5,"width":1650,"mode":"precision","name":"CORROSAO","hint":"VOE PELOS VAOS VERDES","roles":[],"layout":"","variant":0,"id":5},
	{"sector":6,"width":1950,"mode":"turbine","name":"CAMARA DA TURBINA","hint":"CAMARA DA TURBINA","roles":[],"layout":"","variant":0,"id":4},
	{"sector":6,"width":3350,"mode":"machine","name":"COLAPSO EM CASCATA","hint":"COLAPSO EM CASCATA","roles":[],"layout":"","variant":0,"id":9},
	{"sector":6,"width":1950,"mode":"free","name":"GALERIA DE DEMOLICAO","hint":"ATRAVESSE A GALERIA","roles":[],"layout":"","variant":0,"id":15},
	{"sector":7,"width":3350,"mode":"machine","name":"POCO DE INDUCAO","hint":"POCO DE INDUCAO","roles":[],"layout":"","variant":1,"id":6},
	{"sector":7,"width":3350,"mode":"machine","name":"REDE DE CAPACITORES","hint":"REDE DE CAPACITORES","roles":[],"layout":"","variant":0,"id":11},
	{"sector":7,"width":1450,"mode":"fight","name":"TRAVA TERMICA","hint":"LASER NA TRAVA, DEPOIS ARREMESSE","roles":["ram_guard"],"layout":"cargo","variant":0,"id":16},
	{"sector":8,"width":3350,"mode":"machine","name":"PRENSA DE FORJA","hint":"PRENSA DE FORJA","roles":[],"layout":"","variant":0,"id":14},
	{"sector":8,"width":3350,"mode":"machine","name":"SUBESTACAO EM CURTO","hint":"SUBESTACAO EM CURTO","roles":[],"layout":"","variant":0,"id":12},
	{"sector":8,"width":3350,"mode":"machine","name":"ELEVADOR DE CONTRAPESOS","hint":"ELEVADOR DE CONTRAPESOS","roles":[],"layout":"","variant":0,"id":17},
	{"sector":8,"width":1700,"mode":"fight","name":"POSTO DE SEGURANCA","hint":"COMBINE RAIO E DASH","roles":["kinetic","armored","interceptor","drone","ground","interceptor","kinetic","drone"],"layout":"stagger","variant":0,"id":19},
	{"sector":9,"width":3350,"mode":"machine","name":"COMPRESSOR ALTERNADO","hint":"COMPRESSOR ALTERNADO","roles":[],"layout":"","variant":0,"id":18},
	{"sector":9,"width":2000,"mode":"puzzle","name":"MISSEIS E RELES","hint":"DESTRUA OS RELES","roles":[],"layout":"","variant":0,"id":22},
	{"sector":9,"width":3350,"mode":"machine","name":"CENTRAL DE CONTENCAO","hint":"CENTRAL DE CONTENCAO","roles":[],"layout":"","variant":0,"id":20},
	{"sector":9,"width":2150,"mode":"fight","name":"DEFESA DA CENTRAL","hint":"TODAS AS HABILIDADES","roles":["magnetic","armored","kinetic","ground","interceptor","physical","drone","ram_guard","kinetic","ground"],"layout":"cargo","variant":0,"id":21},
	{"sector":9,"width":2450,"mode":"puzzle","name":"BATERIA DE MISSEIS","hint":"DESTRUA OS TRES RELES","roles":[],"layout":"","variant":1,"id":23},
	{"sector":10,"width":2350,"mode":"boss","name":"COLOSSO","hint":"DESTRUA AS QUATRO DEFESAS","roles":[],"layout":"","variant":0,"id":24},
	{"sector":10,"width":1200,"mode":"exit","name":"SAIDA","hint":"ALCANCE A SAIDA","roles":[],"layout":"","variant":0,"id":25}
]
const HALL_TOP: float = 1450.0
const TRAVEL_Y: float = 1820.0
const GATE_W: float = 48.0
var room: int = 0
var room_done: bool = false
var room_starts: Array[float] = []
var elapsed_rooms: Dictionary = {}
var room_started_at: float = 0.0
var puzzle_room: int = 14
var boss_room: int = 24
var relay_rooms: Dictionary = {}
var idle_progress: float = 0.0
var progress_key: String = ""
var scan_index: int = 0
var scan_charge: float = 0.0
var cargo_cells: Dictionary = {}
var cargo_respawn: float = 0.0
var rejection: Dictionary = {}
var machinery=preload("res://scripts/environment_machinery.gd").new()
const TURBINE_ID: int=4
var secrets: Array[Dictionary]=[]
var discovered: Dictionary={}
var discovery_circuits: Dictionary={}
var demolition_chain: Dictionary={}
var secret_flash: float=0.0
var feedback_sounds: Array[AudioStreamWAV]=[]
var last_material_fx: float=-100.0
const JUICE_LIMIT: int=24
var juice_events: Array[Dictionary]=[]
var juice_chain: int=0
var juice_last: float=-100.0
var juice_last_point: Vector2=Vector2.INF
var juice_recoil: Vector2=Vector2.ZERO
var juice_duck: float=0.0
var juice_sounds: Array[AudioStreamWAV]=[]
var juice_priority_override: int=-1
var juice_clock: float=0.0
var landmark_events: Array[Dictionary]=[]
var battery_side: int=0
var battery_windup: float=0.0
var battery_aim: Vector2=Vector2.LEFT
var battery_recover: float=0.0
var juice_last_audio: float=-100.0
const TURBINE_TOP: float=420.0
const TURBINE_Y: float=900.0
const TURBINE_WINDOW: float=1.25
var turbine_latch: int=-1
var turbine_shutter: int=-1
var turbine_window: float=0.0
var turbine_state: int=0 # 0 locked, 1 released, 2 return/rearm, 3 broken
var turbine_previous_gap: float=900.0
var turbine_tooth_ids: Array[int]=[]
var precision_wall_ids: Array[int]=[]
var hazard_stopped: bool=false
var security_cores: Dictionary={}
var security_windup: float=0.0
var security_recovery: float=0.0
var security_aim: Vector2=Vector2.LEFT
const SECURITY_WARNING: float=0.85

func room_index(id: int) -> int:
	for i in range(ROOMS.size()):
		if int(ROOMS[i].id)==id: return i
	return -1

func room_id(index: int=-1) -> int:
	return int(ROOMS[room if index<0 else index].id)

func room_start(index: int) -> float:
	return room_starts[index]

func room_end(index: int) -> float:
	return room_start(index)+float(ROOMS[index].width)

func room_gate(index: int) -> String:
	return "room_%d" % index

func room_region(index: int) -> Rect2:
	return Rect2(room_start(index)+85.0,HALL_TOP+45.0,float(ROOMS[index].width)-170.0,LEVEL_FLOOR-HALL_TOP-45.0)

func boss_zone() -> Rect2:
	return room_region(boss_room) if room_starts.size()==ROOMS.size() else super.boss_zone()

func boss_supply_rect() -> Rect2:
	return Rect2(room_start(boss_room)+650.0,1850,54,48) if room_starts.size()==ROOMS.size() else super.boss_supply_rect()

func boss_spawn_position() -> Vector2:
	return Vector2(room_start(boss_room)+1600.0,1995) if room_starts.size()==ROOMS.size() else super.boss_spawn_position()

func missile_launcher() -> Vector2:
	if room_starts.size()==ROOMS.size() and room_id()==23: return battery_muzzle(battery_side)
	return Vector2(room_end(puzzle_room)-230.0,1790) if room_starts.size()==ROOMS.size() else super.missile_launcher()

func missile_start_x() -> float:
	return room_start(puzzle_room)+100.0 if room_starts.size()==ROOMS.size() else super.missile_start_x()

func exit_marker() -> Vector2:
	return Vector2(room_end(ROOMS.size()-1)-170.0,TRAVEL_Y) if room_starts.size()==ROOMS.size() else super.exit_marker()

func _ready() -> void:
	super._ready()
	for kind in range(5): feedback_sounds.append(make_feedback_sound(kind))
	for kind in range(4): juice_sounds.append(make_juice_sound(kind))

func reset() -> void:
	landmark_events.clear()
	reset_battery()
	reset_juice()
	last_material_fx=-100.0
	security_cores.clear()
	reset_security_attack()
	turbine_tooth_ids.clear()
	precision_wall_ids.clear()
	hazard_stopped=false
	secrets.clear()
	discovered.clear()
	discovery_circuits.clear()
	demolition_chain.clear()
	secret_flash=0.0
	machinery.game=self
	machinery.rooms.clear()
	machinery.nodes.clear()
	room=0
	room_done=false
	room_starts.clear()
	relay_rooms.clear()
	cargo_cells.clear()
	rejection.clear()
	elapsed_rooms.clear()
	room_started_at=0.0
	idle_progress=0.0
	progress_key=""
	super.reset()
	walls.clear()
	enemies.clear()
	gates.clear()
	relays.clear()
	checkpoint.clear()
	var x: float = 0.0
	for index in range(ROOMS.size()):
		var definition: Dictionary=ROOMS[index]
		room_starts.append(x)
		x+=float(definition.width)
		if definition.mode=="boss": boss_room=index
		if definition.mode=="puzzle" and not relay_rooms.has(index): puzzle_room=index
	world_size=Vector2(x,LEVEL_SIZE.y)
	world_floor=LEVEL_FLOOR
	# Segment the roof: machines occupy full-height chambers with sealed sides.
	for index in range(ROOMS.size()):
		var roof_x: float=room_start(index)
		var high: bool=ROOMS[index].mode in ["turbine","machine"]
		var top: float=TURBINE_TOP if high else HALL_TOP
		structure(Rect2(roof_x,0,float(ROOMS[index].width),top))
		if high:
			structure(Rect2(roof_x,top,48,HALL_TOP-top))
			structure(Rect2(room_end(index)-48,top,48,HALL_TOP-top))
	build_turbine()
	build_precision_walls()
	machinery.build()
	build_discoveries()
	build_demolition_gallery()
	build_extra_discoveries()
	build_security_networks()
	for index in range(ROOMS.size()-1):
		gate(room_gate(index),Rect2(room_end(index)-GATE_W,HALL_TOP,GATE_W,LEVEL_FLOOR-HALL_TOP),true)
	# Reuse boss and missile methods with spatial hooks.
	gates["boss_in"]=gates[room_gate(boss_room-1)]
	gates["boss_out"]=gates[room_gate(boss_room)]
	gates["puzzle"]=gates[room_gate(puzzle_room)]
	for index in range(ROOMS.size()):
		var definition: Dictionary=ROOMS[index]
		var left: float=room_start(index)
		var layout: String=definition.layout
		if definition.mode in ["thermal","puzzle"]: walls[gates[room_gate(index)]].laser_only=true
		if layout in ["cargo","low","stagger"]:
			add_wall(Rect2(left+420,LEVEL_FLOOR-48,54,46),1,true)
			add_wall(Rect2(left+660,LEVEL_FLOOR-48,54,46),2,true)
			if layout=="cargo":
				add_wall(Rect2(left+870,LEVEL_FLOOR-50,54,48),2,true)
				for j in range(2): add_wall(Rect2(left+980,LEVEL_FLOOR-46.0*(j+1),44,44),j)
			elif layout=="stagger":
				add_wall(Rect2(left+550,1710,100,28),1)
				add_wall(Rect2(left+800,1960,100,28),2)
			else: add_wall(Rect2(left+820,LEVEL_FLOOR-110,90,108),1)
		if definition.mode=="cargo":
			add_wall(Rect2(left+420,1840,56,48),2,true)
			cargo_cells[index]=walls.size()-1
			walls[-1].alive=false
			structure(Rect2(left+980,HALL_TOP,54,130))
			structure(Rect2(left+980,1820,54,LEVEL_FLOOR-1820))
		if definition.mode=="puzzle":
			var ids: Array[int]=[]
			var offsets: Array[Vector2]=[Vector2(650,1580),Vector2(1250,2050)]
			if int(definition.variant)==1: offsets.append(Vector2(1750,1660))
			for offset in offsets:
				add_wall(Rect2(Vector2(left,0)+offset,Vector2(90,90)),2)
				ids.append(walls.size()-1)
				walls[-1].alive=false
			relay_rooms[index]=ids
	pos=Vector2(250,TRAVEL_Y)
	cam=(pos-PRESENTATION_REF*0.5).clamp(Vector2.ZERO,(world_size-PRESENTATION_REF).max(Vector2.ZERO))
	enter_room(0)

func spawn_room_roster(index: int) -> void:
	var definition: Dictionary=ROOMS[index]
	var roles: Array=definition.roles
	var region: Rect2=room_region(index)
	var roster: Array=[]
	for slot in range(roles.size()):
		var role: String=roles[slot]
		var kind: int=int({"drone":0,"ground":1,"interceptor":3,"kinetic":0,"magnetic":0,"armored":2,"physical":2,"ram_guard":2}.get(role,0))
		var e=Alvo.new(Vector2.ZERO,kind)
		e.role="ram_guard" if role=="physical" else role
		if role=="kinetic":
			e.hp=140.0
			e.max_hp=e.hp
		if role=="magnetic":
			e.hp=180.0
			e.max_hp=e.hp
			e.radius=28.0
		if role=="armored":
			e.hp=ARMOR_HP
			e.max_hp=e.hp
			e.mass=7.0
			e.radius=43.0
		if role=="physical" or role=="ram_guard":
			e.seal_hp=0.0 if role=="physical" else 90.0
		e.region=region
		e.encounter=stage
		e.pos=spawn_position(region,kind,e.radius,slot+2)
		if roles.size()==1:
			e.pos=Vector2(room_start(index)+650,1960 if kind==2 else TRAVEL_Y)
		if int(definition.id) in [19,21] and role in ["armored","magnetic","ram_guard"]:
			e.pos=Vector2(room_end(index)-270.0-slot*24.0,1960 if kind==2 else 1730+slot*36.0)
		e.attack=0.65+float(slot%7)*0.14
		enemies.append(e)
		roster.append(e)
	if int(definition.id) in [19,21] and roster.size()>=6:
		for slot in range(roster.size()):
			roster[slot].squad_id=index*10+floori(float(slot)/3.0)
			roster[slot].squad_slot=slot%3

func enter_room(index: int) -> void:
	reset_battery()
	room=index
	room_done=false
	room_started_at=level_seconds
	idle_progress=0.0
	progress_key=""
	scan_index=0
	scan_charge=0.0
	cargo_respawn=0.0
	rejection.clear()
	if index>0: set_gate(room_gate(index-1),true)
	# Completed encounters contain no living mandatory actor.
	enemies.clear()
	bullets.clear()
	if index==0 or ROOMS[index-1].sector!=ROOMS[index].sector: health=HEALTH_MAX
	relays.clear()
	stage=1
	var mode: String=ROOMS[room].mode
	match mode:
		"precision","scan":
			stage=2
			if mode=="precision":
				for id in precision_wall_ids: walls[id].alive=true
		"machine":
			stage=2
			machinery.enter(room)
			if room_id()==6: spawn_induction_guard()
		"turbine":
			stage=2
			reset_turbine()
		"cargo":
			stage=2
			reset_cargo_cell()
		"puzzle":
			stage=4
			puzzle_room=room
			gates["puzzle"]=gates[room_gate(room)]
			relays.assign(relay_rooms[room])
			for id in relays: walls[id].alive=true
			missile_clock=1.0
		"boss":
			start_boss()
			return
		"exit": stage=6
		_:
			stage=0 if room==0 else 1
			spawn_room_roster(room)
	if room_id() in [19,21]:
		reset_security_attack()
		sync_security_core(false)
	save_checkpoint()
	announce(str(ROOMS[room].name))

func save_checkpoint() -> void:
	super.save_checkpoint()
	checkpoint["room"]=room
	checkpoint["room_done"]=room_done
	checkpoint["room_started_at"]=room_started_at
	checkpoint["scan_index"]=scan_index
	checkpoint["turbine_state"]=turbine_state
	if ROOMS[room].mode=="machine": checkpoint["machine"]=machinery.nodes.duplicate(true)

func restore_checkpoint() -> void:
	landmark_events.clear()
	reset_battery()
	reset_juice()
	if checkpoint.is_empty():
		reset()
		return
	room=int(checkpoint.get("room",0))
	room_done=bool(checkpoint.get("room_done",false))
	room_started_at=float(checkpoint.get("room_started_at",level_seconds))
	scan_index=int(checkpoint.get("scan_index",0))
	turbine_state=int(checkpoint.get("turbine_state",0))
	turbine_window=0.0
	scan_charge=0.0
	cargo_respawn=0.0
	rejection.clear()
	idle_progress=0.0
	progress_key=""
	super.restore_checkpoint()
	if room_id() in [19,21]:
		reset_security_attack()
		sync_security_core(false)
	for secret in secrets:
		if discovered.has(secret.id) and secret.wall>=0 and secret.kind not in ["move","chain"]:
			walls[secret.wall].alive=false
	secret_flash=0.0
	discovery_circuits["charge"]=0.0
	if ROOMS[room].mode=="machine": machinery.restore(room,checkpoint.get("machine",[]))
	if ROOMS[room].mode=="turbine" and not room_done:
		turbine_previous_gap=turbine_gap()
		for i in range(turbine_tooth_ids.size()):
			walls[turbine_tooth_ids[i]].rect=turbine_teeth(turbine_previous_gap)[i]

func unlock_thermal() -> void:
	var w: Dictionary=walls[gates[room_gate(room)]]
	if w.alive and w.fixed:
		w.fixed=false
		w.hp=540.0
		w.max=540.0
		save_checkpoint()
		announce("LASER: DERRETA A PORTA")

func finish_room() -> void:
	room_done=true
	if room_id()==5:
		for id in precision_wall_ids: walls[id].alive=false
	elapsed_rooms[room]=level_seconds-room_started_at
	if room<ROOMS.size()-1: set_gate(room_gate(room),false)
	bullets.clear()
	var exit_point: Vector2=Vector2(room_end(room)-GATE_W*0.5,TRAVEL_Y)
	ring(exit_point,130.0,Color("8ce4bb"))
	burst(exit_point,Vector2.UP*110.0,Color("a6d8ba"),10)
	sound(zap_sound,-12.0,0.84)
	play_feedback(4,-17.0)
	juice_event(exit_point,Vector2.UP,"release",0.45,58,1,false)
	if room_id() in [9,15,20,21,24]: landmark_event(exit_point,"victory" if room_id()==24 else "release")
	save_checkpoint()
	announce("PASSAGEM LIBERADA")

func advance_stage(dt: float) -> void:
	if finished: return
	update_discoveries(dt)
	if room_done:
		if room<ROOMS.size()-1 and pos.x>room_end(room)+PLAYER_R+10.0:
			enter_room(room+1)
		return
	var mode: String=ROOMS[room].mode
	match mode:
		"machine":
			machinery.tick(dt)
			if machinery.complete(): finish_room()
		"turbine": update_turbine(dt)
		"scan": update_scan(dt)
		"cargo": update_cargo(dt)
		"precision","free":
			if pos.x>room_end(room)-150.0: finish_room()
		"puzzle":
			if relays_remaining()==0: unlock_thermal()
			if not gate_closed(room_gate(room)): finish_room()
		"thermal":
			if remaining(stage)==0: unlock_thermal()
			if not gate_closed(room_gate(room)): finish_room()
		"exit":
			if pos.x>=exit_marker().x:
				elapsed_rooms[room]=level_seconds-room_started_at
				finished=true
				stage=7
				vel=Vector2.ZERO
				announce("FASE CONCLUIDA")
		_:
			if room_id() in [19,21]:
				sync_security_core()
				update_security_launcher(dt)
				if security_released(): finish_room()
			elif remaining(stage)==0: finish_room()
	var key: String="%d:%d:%d:%s" % [room,remaining(stage),relays_remaining(),objective_text()]
	if key!=progress_key:
		progress_key=key
		idle_progress=0.0
	else: idle_progress+=dt

func boss_choose_attack(e) -> void:
	e.boss_core_ready=false
	# Pick from visible spatial conditions, not hidden player input.
	# Alternate if the same threat would otherwise repeat indefinitely.
	var distance: Vector2=pos-e.pos
	var choice: String="spread"
	if distance.length()>640.0: choice="missile"
	elif absf(distance.y)<150.0: choice="lane"
	if e.boss_pattern%3==2: choice="spread" if choice!="spread" else "lane"
	e.boss_attack_mode=choice
	e.boss_pattern+=1
	e.boss_lane_y=clampf(pos.y,boss_zone().position.y+BOSS_LANE_HALF,boss_zone().end.y-BOSS_LANE_HALF)
	e.attack_windup=0.85 if choice=="lane" else (0.70 if choice=="missile" else 0.55)

func objective_text() -> String:
	if finished: return "FASE CONCLUIDA"
	if room_done: return "AVANCE PELA PASSAGEM >"
	var mode: String=ROOMS[room].mode
	if mode=="machine": return str(ROOMS[room].name)
	if mode=="turbine": return "CAMARA DA TURBINA"
	if mode=="scan": return "ACOMPANHE O ANEL DO LEITOR"
	if mode=="cargo": return "ENCAIXE A CELULA" if held_wall==cargo_cells.get(room,-2) else "AGARRE A CELULA DE ENERGIA"
	if mode=="boss":
		var boss=boss_actor()
		if boss!=null: return str(boss_cue().title)
		return "ELIMINE AS ESCOLTAS"
	if room_id() in [19,21]: return "DESATIVE A DEFESA DO ACESSO" if security_defenders_alive() else ("ROMPA O CONTROLE DO PORTAO" if room_id()==19 else "DESTRUA A CENTRAL DE ENERGIA")
	if mode=="puzzle" and relays_remaining()==0: return "PASSAGEM SELADA"
	if mode=="thermal" and remaining(stage)==0: return "LASER: DERRETA A PORTA"
	if room_id() in [13,16]:
		var guard_open: bool=false
		for e in enemies:
			if not e.alive or e.role!="ram_guard": continue
			if e.seal_hp>0.0: return "LASER: ABRA A TRAVA DO GUARDA"
			guard_open=true
		if guard_open: return "ARREMESSE O GUARDA"
		return "ELIMINE AS ESCOLTAS"
	return str(ROOMS[room].hint)

func objective_detail() -> String:
	var sector: int=int(ROOMS[room].sector)+1
	if finished: return "11/11 SETORES CONCLUIDOS"
	if room_done: return "SETOR %02d/11 | SAIDA ABERTA" % sector
	if ROOMS[room].mode=="boss" and boss_actor()!=null: return str(boss_cue().instruction)
	if ROOMS[room].mode=="machine": return "SETOR %02d/11 | SISTEMA %d/%d" % [sector,machinery.progress(),machinery.nodes.size()]
	if ROOMS[room].mode=="turbine": return "SETOR %02d/11 | TURBINA" % sector
	if ROOMS[room].mode=="scan": return "SETOR %02d/11 | LEITOR %d/2" % [sector,scan_index+1]
	if ROOMS[room].mode=="cargo": return "SETOR %02d/11 | REATOR" % sector
	if ROOMS[room].mode=="puzzle": return "SETOR %02d/11 | RELES %d/%d" % [sector,relays_remaining(),relays.size()]
	if room_id() in [19,21]: return "CAMPO DE PROTECAO ATIVO" if security_defenders_alive() else "CONTROLE EXPOSTO"
	if ROOMS[room].mode in ["precision","exit","free"]: return "SETOR %02d/11 | ACESSO" % sector
	return "SETOR %02d/11 | RESTAM %d" % [sector,remaining(stage)]

func precision_gaps() -> Array[Vector2]:
	var gaps: Array[Vector2]=[Vector2(440,1940),Vector2(1000,1640)]
	if int(ROOMS[room].variant)==1: gaps.append(Vector2(1580,1930))
	return gaps

func precision_hazards() -> Array[Rect2]:
	var result: Array[Rect2]=[]
	if ROOMS[room].mode=="precision" and not room_done:
		var x: float=room_start(room)
		for gap in precision_gaps():
			var top: float=gap.y-85.0
			var bottom: float=gap.y+85.0
			result.append(Rect2(x+gap.x,HALL_TOP,48,top-HALL_TOP))
			result.append(Rect2(x+gap.x,bottom,48,LEVEL_FLOOR-bottom))
	return result

func precision_waypoints() -> Array[Vector2]:
	var x: float=room_start(room)
	var points: Array[Vector2]=[]
	for gap in precision_gaps():
		points.append(Vector2(x+gap.x-140.0,gap.y))
		points.append(Vector2(x+gap.x+160.0,gap.y))
	points.append(Vector2(room_end(room)-110,TRAVEL_Y))
	return points

func objective_target() -> Vector2:
	var mode: String=ROOMS[room].mode
	if room_done or mode in ["exit","free"]: return Vector2(room_end(room)-100.0,TRAVEL_Y)
	if mode=="machine": return machinery.objective()
	if mode=="turbine":
		if turbine_state==0: return walls[turbine_latch].rect.get_center()
		if turbine_state==2: return Vector2(room_start(room)+620,TURBINE_Y)
		return turbine_axis()
	if mode=="scan": return scan_center()
	if mode=="cargo":
		var id: int=int(cargo_cells[room])
		return cargo_socket() if held_wall==id else walls[id].rect.get_center()
	if mode=="precision": return Vector2(room_end(room)-100,TRAVEL_Y)
	if room_id() in [19,21] and not security_defenders_alive(): return security_core_point()
	if mode=="puzzle":
		for id in relays:
			if walls[id].alive: return walls[id].rect.get_center()
		return Vector2(room_end(room)-GATE_W*0.5,TRAVEL_Y)
	if mode=="boss":
		var boss=boss_actor()
		if boss!=null:
			return boss_cue().point
	var target: Vector2=Vector2(room_end(room)-100.0,TRAVEL_Y)
	var nearest: float=INF
	for e in enemies:
		if not e.alive: continue
		if room_id() in [19,21] and not security_actor(e): continue
		var distance: float=pos.distance_squared_to(e.pos)
		if distance<nearest:
			nearest=distance
			target=e.pos
	return target

func objective_hint() -> String:
	if room_done: return "SIGA A SETA VERDE"
	if ROOMS[room].mode=="boss" and boss_actor()!=null: return str(boss_cue().timing)
	if idle_progress<7.0: return ""
	var mode: String=ROOMS[room].mode
	if mode in ["machine","turbine","boss","free","precision"] or room_id() in [19,21]: return ""
	if mode=="scan": return "ACOMPANHE O ANEL COM O VOO LENTO"
	if mode=="cargo": return "LEVE A CELULA PELO VAO ATE O REATOR"
	if mode=="precision": return ""
	if mode=="puzzle": return "SIGA O MARCADOR NO MAPA"
	if mode=="thermal" and remaining(stage)==0: return "MANTENHA O LASER NA PORTA"
	for e in enemies:
		if not e.alive: continue
		match e.role:
			"kinetic": return "IMPACTO DIRETO COM DASH"
			"magnetic": return "USE LASER, NAO DASH"
			"armored": return "O RAIO CAUSA CURTO CIRCUITO"
			"ram_guard": return "ABRA COM LASER" if e.seal_hp>0.0 else "AGARRE E DESLIZE PARA LANCAR"
	return "ELIMINE OS ALVOS MARCADOS"

func _draw() -> void:
	super._draw()
	if room_starts.size()!=ROOMS.size(): return
	draw_set_transform(sd_draw_offset(),0.0,Vector2.ONE*sd_draw_scale())
	var x: float=room_end(room)-100.0
	var marker: Vector2=Vector2(x,TRAVEL_Y)
	var c: Color=Color("75d9a6") if room_done or ROOMS[room].mode=="exit" else Color("ffc079")
	if room_done or ROOMS[room].mode=="exit":
		draw_colored_polygon(PackedVector2Array([marker+Vector2(-30,-22),marker+Vector2(8,-22),marker+Vector2(8,-36),marker+Vector2(42,0),marker+Vector2(8,36),marker+Vector2(8,22),marker+Vector2(-30,22)]),c)
	draw_discoveries()
	if room_id()==15: draw_demolition_chain()
	if stage==4:
		draw_missile_network()
		if room_id()==23: draw_battery()
	if room_id() in [19,21]: draw_security()
	if ROOMS[room].mode=="boss" and not room_done: draw_boss_cue()
	if ROOMS[room].mode=="machine": machinery.draw()
	if ROOMS[room].mode=="turbine": draw_turbine()
	if not room_done and ROOMS[room].mode=="scan": draw_scan()
	if ROOMS[room].mode=="cargo": draw_cargo()
	if ROOMS[room].mode=="precision" and not room_done:
		# Mark openings, not the entire solved route.
		for gap in precision_gaps():
			var center: Vector2=Vector2(room_start(room)+gap.x+24,gap.y)
			for side in [-1,1]:
				draw_line(center+Vector2(-24,side*85),center+Vector2(24,side*85),Color("a8e5b9"),5)
	draw_set_transform(Vector2.ZERO)

# Environmental puzzles: no button checks; the spatial state determines success.
func scan_center() -> Vector2:
	var x: float=room_start(room)
	if scan_index==0: return Vector2(x+430,1730)
	return Vector2(x+830+sin(time*1.5)*70.0,1850+sin(time*1.3)*140.0)

func update_scan(dt: float) -> void:
	# The reader needs continuous occupancy; a high-speed pass cannot charge it.
	if pos.distance_to(scan_center())<=48.0:
		scan_charge+=dt
	else: scan_charge=maxf(0.0,scan_charge-dt*2.0)
	if scan_charge>=scan_duration():
		scan_index+=1
		scan_charge=0.0
		ring(pos,80.0,Color("75d9a6"))
		sound(zap_sound,-9.0,1.25)
		if scan_index>=2: finish_room()
		else: save_checkpoint()

func draw_scan() -> void:
	var p: Vector2=scan_center()
	var c: Color=Color("75d9a6")
	var panel: Vector2=Vector2(room_start(room)+280,HALL_TOP+28)
	draw_rect(Rect2(panel-Vector2(45,0),Vector2(90,32)),Color("5b727a"))
	draw_line(panel+Vector2(0,32),p,Color(0.35,0.95,0.72,0.30),3)
	draw_circle(p,48.0,Color(0.3,0.8,0.6,0.14))
	draw_arc(p,48.0,0.0,TAU,40,c,4)
	draw_arc(p,57.0,-PI*0.5,-PI*0.5+TAU*clampf(scan_charge/scan_duration(),0,1),40,Color.WHITE,5)
	for direction in [Vector2.UP,Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT]:
		draw_line(p+direction*60,p+direction*48,c,3)
	for i in range(2):
		draw_circle(panel+Vector2(-20+i*40,16),7,c if i<scan_index else Color("253c3b"))

func cargo_socket() -> Vector2:
	return Vector2(room_end(room)-290.0,1850)

func reset_cargo_cell() -> void:
	var id: int=int(cargo_cells[room])
	var w: Dictionary=walls[id]
	w.rect=Rect2(room_start(room)+420,1840,56,48)
	w.alive=true
	w.hp=w.max
	w.flying=false
	w.vel=Vector2.ZERO
	w.throw_hits={}
	cargo_respawn=0.0

func update_cargo(dt: float) -> void:
	var id: int=int(cargo_cells[room])
	var w: Dictionary=walls[id]
	if not w.alive or not room_region(room).grow(40.0).has_point(w.rect.get_center()):
		cargo_respawn+=dt
		if cargo_respawn>=1.0 and held_wall!=id: reset_cargo_cell()
		return
	cargo_respawn=0.0
	# A magnetic receptacle seats the carried matching module at docking speed.
	if held_wall==id and w.rect.get_center().distance_to(cargo_socket())<38.0 and vel.length()<500.0:
		sf.drop()
		w.rect=Rect2(cargo_socket()-Vector2(28,24),Vector2(56,48))
		w.vel=Vector2.ZERO
		w.flying=false
		# The socket is mounted on the rear wall: a seated cell is visual, not a new obstruction.
		w.fixed=true
		w.movable=false
		w.alive=false
		ring(cargo_socket(),100.0,Color("75d9a6"))
		sound(zap_sound,-7.0,1.2)
		finish_room()

func draw_cargo() -> void:
	var p: Vector2=cargo_socket()
	var c: Color=Color("75d9a6") if room_done else Color("ffc079")
	draw_rect(Rect2(p-Vector2(47,36),Vector2(94,72)),Color("38494f"))
	draw_rect(Rect2(p-Vector2(35,29),Vector2(70,58)),c,false,4)
	for side in [-1,1]:
		draw_line(p+Vector2(side*45,-34),p+Vector2(side*45,34),c,8)
	draw_line(p+Vector2(47,0),Vector2(room_end(room)-24,p.y),c,4)
	var w: Dictionary=walls[int(cargo_cells[room])]
	if w.alive or room_done:
		var q: Vector2=w.rect.get_center()
		draw_rect(w.rect,Color("5b7b88"))
		draw_rect(w.rect.grow(-4),Color("a8ebcd"),false,3)
		draw_line(q+Vector2(-12,0),q+Vector2(12,0),Color("d4ffea"),6)
		draw_line(q+Vector2(0,-12),q+Vector2(0,12),Color("d4ffea"),6)
		if not room_done: draw_arc(q,40.0,0.0,TAU,24,c,2)

# A successful impact and a rejection must not look or sound alike.
func mark_rejection(e, source: String) -> void:
	var id: int=e.get_instance_id()
	var previous: float=float(rejection.get(id,-100.0))
	if time-previous<0.18: return
	rejection[id]=time
	ring(e.pos,e.radius+12.0,Color("9aa9b5"))
	sound(impact_sound,-18.0,0.55)

func dash_reflects(e) -> bool:
	if e.role=="colossus" and e.boss_layer==3: return not boss_core_exposed(e)
	# Static directional axles must actually reject an invalid approach,
	# not play a successful golden impact with zero damage.
	if e.encounter>=1000 and ROOMS[room].mode=="machine":
		return not machinery.accept_impact(e,"dash",vel)
	return super.dash_reflects(e) or e.role in ["armored","ram_guard"]

func combat_accepts(e,source: String) -> bool:
	if e.role=="colossus" and e.boss_layer==3: return source=="dash" and boss_core_exposed(e)
	if e.encounter>=1000 and ROOMS[room].mode=="machine":
		var i: int=e.encounter-1000
		if i<0 or i>=machinery.nodes.size(): return false
		var n: Dictionary=machinery.nodes[i]
		if not machinery.ready(n): return false
		match n.kind:
			"dash": return source=="dash"
			"fall": return source=="throw"
			"throw": return source in ["throw","smash"]
		return false
	return super.combat_accepts(e,source)

# Security actors defend the actual access instead of mindlessly chasing.
func security_actor(e) -> bool:
	return room_id() in [19,21] and e.encounter<1000 and e.role in ["armored","magnetic","ram_guard"]

func security_defenders_alive() -> bool:
	for e in enemies:
		if e.alive and security_actor(e): return true
	return false

func security_released() -> bool:
	var id: int=int(security_cores.get(room_id(),-1))
	return id>=0 and not walls[id].alive and not security_defenders_alive()

func build_security_networks() -> void:
	for id in [19,21]:
		var x: float=room_end(room_index(id))-230.0
		add_wall(Rect2(x,1580,100,96),2)
		var index: int=walls.size()-1
		security_cores[id]=index
		walls[index].fixed=true
		walls[index].laser_only=id==21

func security_core_point() -> Vector2:
	return walls[security_cores[room_id()]].rect.get_center()

func sync_security_core(feedback: bool=true) -> void:
	var w: Dictionary=walls[security_cores[room_id()]]
	if not w.alive: return
	var protected_now: bool=security_defenders_alive()
	var released: bool=w.fixed and not protected_now
	w.fixed=protected_now
	if released and feedback:
		var p: Vector2=w.rect.get_center()
		ring(p,106,Color("8ee2b4"))
		burst(p,Vector2.UP*130,Color("8ee2b4"),14)
		sound(zap_sound,-11,0.77)

func enemy_motion_goal(e) -> Vector2:
	var desired: Vector2=super.enemy_motion_goal(e)
	if room_id() not in [19,21] or room_done: return desired
	if not security_actor(e):
		if e.role not in ["drone","interceptor"] or e.attack_windup>0.0: return desired
		var defended=null
		var nearest: float=INF
		for ally in enemies:
			if not ally.alive or not security_actor(ally): continue
			var distance: float=e.pos.distance_squared_to(ally.pos)
			if distance<nearest:
				nearest=distance
				defended=ally
		if defended==null or pos.distance_to(defended.pos)>850.0: return desired
		var radial: Vector2=(pos-defended.pos).normalized()
		var side: float=-1.0 if e.squad_slot%2==0 else 1.0
		var screen: Vector2=defended.pos+radial*150+radial.orthogonal()*side*100
		if line_blocked(e.pos,screen): return desired
		return desired.lerp((screen-e.pos).limit_length(float(enemy_profile(e).speed)),0.45)
	var anchor: Vector2=Vector2(room_end(room)-280.0,1740.0 if e.kind in [0,3] else e.pos.y)
	var correction: Vector2=(anchor-e.pos).limit_length(float(enemy_profile(e).speed))
	if absf(e.pos.x-anchor.x)>310.0: return correction
	return desired.lerp(correction,0.32)

func draw_security() -> void:
	var port: Vector2=Vector2(room_end(room)-GATE_W-16,TRAVEL_Y)
	var w: Dictionary=walls[security_cores[room_id()]]
	var p: Vector2=w.rect.get_center()
	var hue: Color=Color("e8aa70") if w.alive else Color("84dbb4")
	draw_polyline(PackedVector2Array([p,Vector2(port.x-30,p.y),port]),Color(hue,0.65),5)
	if w.alive:
		draw_rect(w.rect.grow(7),hue,false,4)
		for y in range(int(w.rect.position.y)+12,int(w.rect.end.y)-6,21):
			draw_line(Vector2(w.rect.position.x+12,y),Vector2(w.rect.end.x-12,y),hue,4)
		if w.fixed:
			draw_rect(w.rect.grow(20),Color(0.34,0.78,0.88,0.19))
			draw_rect(w.rect.grow(20),Color("86dfff"),false,5)
		else:
			for side in [-1,1]:
				draw_polyline(PackedVector2Array([p+Vector2(side*80,-16),p+Vector2(side*64,0),p+Vector2(side*80,16)]),hue,5)
	draw_rect(Rect2(port-Vector2(16,75),Vector2(16,150)),Color("303b45"))
	for y in range(-60,61,30): draw_rect(Rect2(port+Vector2(-12,y),Vector2(8,15)),hue)
	for e in enemies:
		if not e.alive or not security_actor(e): continue
		var q: Vector2=e.pos
		draw_polyline(PackedVector2Array([q,Vector2(p.x,q.y),p]),Color(0.40,0.76,0.9,0.48),4)
		draw_arc(q,e.radius+12,0,TAU,24,hue,2)
	if room_id()==21: draw_security_launcher(p,hue)

func combat_stage_active() -> bool:
	return super.combat_stage_active() or (stage==2 and room_id()==6 and not room_done)

func static_environment_actor(e) -> bool:
	return stage==2 and e.encounter>=1000

func spawn_induction_guard() -> void:
	var x: float=room_start(room)
	var e=Alvo.new(Vector2(x+1550,1120),3)
	e.role="interceptor"
	e.encounter=stage
	e.region=Rect2(x+85,TURBINE_TOP+45,1730,LEVEL_FLOOR-TURBINE_TOP-90)
	e.attack=1.2
	enemies.append(e)

func update_enemies(dt: float) -> void:
	super.update_enemies(dt)
	# Stage 2 intentionally suppresses enemy AI. It must not freeze the
	# local contact cooldown on static mechanisms after a partial hit.
	if stage==2 and ROOMS[room].mode in ["machine","turbine"]:
		for e in enemies:
			if not e.alive or (combat_stage_active() and not static_environment_actor(e)): continue
			e.impact_lock=maxf(0.0,e.impact_lock-dt)
			e.hit_pause=maxf(0.0,e.hit_pause-dt)
			e.flash=maxf(0.0,e.flash-dt)
			e.heat=maxf(0.0,e.heat-dt*0.7)

func reflect_magnetic(e,direction: Vector2,safe_pos: Vector2) -> void:
	super.reflect_magnetic(e,direction,safe_pos)
	mark_rejection(e,"dash")

func hurt(e,amount: float,impulse: Vector2=Vector2.ZERO,from_laser: bool=false,source: String="generic") -> void:
	var channel: String="laser" if from_laser else source
	if e.encounter>=1000 and ROOMS[room].mode=="machine" and not machinery.accept_impact(e,channel,impulse):
		mark_rejection(e,channel)
		return
	if e.alive and amount>0.0 and not combat_accepts(e,channel) and not (e.role=="ram_guard" and e.seal_hp>0.0 and channel=="laser"):
		mark_rejection(e,channel)
		return
	if e.encounter>=1000 and ROOMS[room].mode=="machine" and machinery.is_flywheel(e):
		if amount>0.0 and e.alive: machinery.apply_torque(e,impulse)
		return
	var previous_layer: int=e.boss_layer
	var previous_hp: float=e.hp
	var previously_alive: bool=e.alive
	var previous_seal: float=e.seal_hp
	super.hurt(e,amount,impulse,from_laser,source)
	if previously_alive and (not e.alive or (previous_seal>0.0 and e.seal_hp<=0.0)):
		var kind: String=channel if channel in ["dash","laser","electric"] else "mass"
		var direction: Vector2=impulse.normalized() if impulse.length_squared()>0.01 else (e.pos-pos).normalized()
		juice_event(e.pos,direction,kind,clampf(e.mass/4.0,0.35,1.0),e.radius,2,true)
	if e.role=="colossus" and previous_layer==3 and previous_hp>e.hp:
		e.boss_core_impacts+=1
		e.boss_core_ready=false
	if e.role=="colossus" and previous_hp>e.hp:
		if not e.alive or e.boss_layer!=previous_layer:
			var hue: Color=[Color("83ecf4"),Color("9de9ff"),Color("e2af76"),Color("ff805f")][clampi(previous_layer,0,3)]
			ring(e.pos,e.radius+110,hue)
			burst(e.pos,Vector2.UP*230,hue,20)
			sound(zap_sound,-9.0,0.72+0.15*previous_layer)
			shake=maxf(shake,9.0)
			if e.alive: juice_event(e.pos,Vector2.UP,"monument",1.0,e.radius,2,false)
			else:
				juice_event(e.pos,Vector2.UP,"monument",1.0,e.radius,2,false)
				landmark_event(e.pos,"victory")
	if e.encounter>=1000 and not e.alive and ROOMS[room].mode=="machine": machinery.resolve(machinery.nodes[e.encounter-1000])

func electric_apply(e,amount: float,dt: float) -> void:
	if not combat_accepts(e,"electric"): mark_rejection(e,"electric")
	super.electric_apply(e,amount,dt)

# Keep readable windups. Later interceptors carry a real missile instead of
# harmless energy shots during dash; the projectile remains dodgeable/laser-interceptable.
func enemy_profile(e) -> Dictionary:
	var profile: Dictionary=super.enemy_profile(e)
	if room_starts.size()==ROOMS.size() and (room_id()>=19 or room_id()==6) and e.kind==3 and e.role=="interceptor":
		profile=profile.duplicate()
		profile.windup=0.80
		profile.recovery=1.6
	return profile

func enemy_fire_profile(e,profile: Dictionary) -> void:
	if (room_id()>=19 or room_id()==6) and e.kind==3 and e.role=="interceptor":
		var count: int=0
		for b in bullets:
			if b.get("missile",false): count+=1
		if count<MISSILE_LIMIT:
			fire_missile(e.pos+e.attack_aim*(e.radius+5),e.attack_aim)
			e.attack=1.6
			e.attack_wait=0.0
			e.attack_windup=0.0
			return
	super.enemy_fire_profile(e,profile)

func draw_enemy(e) -> void:
	var p: Vector2=e.pos
	var r: float=e.radius
	var body: Color=Color("8999a4")
	var edge: Color=Color("d1dce3")
	var core: Color=Color("ff6350")
	if e.flash>0.0: body=body.lightened(0.38)
	if e.encounter>=1000 and ROOMS[room].mode=="machine":
		machinery.draw_actor(e)
		return
	if room_id()==TURBINE_ID and e.role=="kinetic":
		draw_turbine_axis(e)
		return
	if e.role=="colossus":
		draw_colossus(e)
		return
	match e.role:
		"kinetic":
			# Angular fracture seams invite physical impact.
			draw_colored_polygon(PackedVector2Array([p+Vector2(0,-r),p+Vector2(r,-r*0.12),p+Vector2(r*0.70,r*0.75),p+Vector2(0,r),p+Vector2(-r*0.70,r*0.75),p+Vector2(-r,-r*0.12)]),body)
			draw_polyline(PackedVector2Array([p+Vector2(-r*0.5,-r*0.6),p+Vector2(-r*0.18,-r*0.08),p+Vector2(r*0.12,-r*0.16),p+Vector2(-r*0.05,r*0.48),p+Vector2(r*0.45,r*0.75)]),Color("3b2426"),4)
			draw_circle(p,r*0.23,core)
		"magnetic":
			draw_circle(p,r*0.48,Color("43525d"))
			draw_circle(p,r*0.18,Color("e3fcff"))
			for side in [-1,1]:
				draw_arc(p+Vector2(side*r*0.18,0),r*0.83,(-1.2 if side>0 else PI-1.2),(1.2 if side>0 else PI+1.2),24,Color("5cdee9"),7)
			draw_arc(p,r+6,0,TAU,40,Color("80e6ef"),3)
		"armored":
			# Thick insulating feet and exposed paired electrical terminals.
			draw_rect(Rect2(p-Vector2(r*0.86,r*0.63),Vector2(r*1.72,r*1.30)),body)
			for side in [-1,1]:
				draw_rect(Rect2(p+Vector2(side*r*0.55-r*0.23,r*0.47),Vector2(r*0.46,r*0.48)),Color("262e36"))
				draw_line(p+Vector2(side*r*0.42,-r*0.58),p+Vector2(side*r*0.42,-r*0.95),edge,7)
				draw_circle(p+Vector2(side*r*0.42,-r*0.86),r*0.16,Color("a9eeff"))
			draw_polyline(PackedVector2Array([p+Vector2(-r*0.42,-r*0.86),p+Vector2(-r*0.12,-r*0.65),p+Vector2(r*0.08,-r*0.92),p+Vector2(r*0.42,-r*0.86)]),Color("8be5ff"),3)
			draw_rect(Rect2(p-Vector2(r*0.35,r*0.15),Vector2(r*0.70,r*0.38)),Color("263846"))
		"ram_guard":
			# Closed jaws protect the latch; opening exposes handles.
			draw_rect(Rect2(p-Vector2(r*0.65,r*0.65),Vector2(r*1.3,r*1.3)),body)
			for side in [-1,1]:
				var offset: float=r*0.53 if e.seal_hp>0.0 else r*0.92
				draw_line(p+Vector2(side*offset,-r*0.55),p+Vector2(side*offset,r*0.55),edge,r*0.35)
				draw_line(p+Vector2(side*offset,-r*0.55),p+Vector2(side*(offset-r*0.25),-r*0.55),edge,5)
				draw_rect(Rect2(p+Vector2(side*r*0.55-r*0.18,r*0.65),Vector2(r*0.36,r*0.33)),Color("333b42"))
			if e.seal_hp>0.0:
				draw_rect(Rect2(p-Vector2(r*0.3,r*0.23),Vector2(r*0.6,r*0.46)),Color("ffad53"))
				draw_line(p+Vector2(-r*0.25,-r*0.13),p+Vector2(r*0.25,-r*0.13),Color("fff0a8"),3)
			else:
				draw_circle(p,r*0.27,Color("263a41"))
				draw_arc(p,r*0.42,0,TAU,24,Color("f5d18c"),4)
		"interceptor":
			# Forward nose and rear exhaust indicate direction of motion.
			var v: Vector2=e.vel.normalized() if e.vel.length()>15 else (pos-p).normalized()
			var n: Vector2=v.orthogonal()
			draw_colored_polygon(PackedVector2Array([p+v*r,p-v*r*0.72+n*r*0.77,p-v*r*0.34,p-v*r*0.72-n*r*0.77]),body)
			draw_line(p-v*r*0.65,p-v*r*1.25,Color("ffab67"),5)
			draw_circle(p+v*r*0.28,r*0.18,core)
			if room_id()>=19:
				draw_line(p+n*r*0.45-v*r*0.55,p+n*r*0.45+v*r*0.52,edge,7)
		_:
			if e.kind in [0,3]:
				draw_circle(p,r*0.64,body)
				draw_line(p+Vector2(-r,0),p+Vector2(r,0),edge,5)
				draw_circle(p,r*0.22,core)
			else:
				draw_rect(Rect2(p-Vector2(r*0.75,r*0.65),Vector2(r*1.5,r*1.05)),body)
				draw_line(p+Vector2(-r*0.50,r*0.35),p+Vector2(-r*0.65,r),edge,6)
				draw_line(p+Vector2(r*0.50,r*0.35),p+Vector2(r*0.65,r),edge,6)
				draw_circle(p+Vector2(0,-r*0.27),r*0.20,core)
	if e.attack_windup>0.0:
		var muzzle: Vector2=p+e.attack_aim*(r+5)
		draw_line(p,muzzle,Color("fa9370"),4)
		draw_circle(muzzle,5+3*absf(sin(time*24)),Color("fff0bb"))
		draw_line(muzzle,muzzle+e.attack_aim*100,Color(1.0,0.36,0.23,0.60),2)
	if time-float(rejection.get(e.get_instance_id(),-100.0))<0.24:
		draw_arc(p,r+8,0,TAU,28,Color("e5e9f1"),4)
		draw_line(p+Vector2(-r,-r),p+Vector2(r,r),Color("d8e1e8"),3)
	if e.electric>0.01:
		draw_arc(p,r*0.9,time*11,time*11+3.2,22,Color("9be8ff"),4)
	draw_rect(Rect2(p+Vector2(-r,-r-11),Vector2(r*2,4)),Color("242b35"))
	draw_rect(Rect2(p+Vector2(-r,-r-11),Vector2(r*2*clampf(e.hp/e.max_hp,0,1),4)),Color("efb95b"))

func draw_colossus(e) -> void:
	var p: Vector2=e.pos
	var r: float=e.radius
	var ratio: float=clampf(e.boss_layer_hp/float(BOSS_LAYERS[clampi(e.boss_layer,0,3)]),0,1)
	var steel: Color=Color("788892")
	var dark: Color=Color("27343c")
	draw_rect(Rect2(p+Vector2(-90,-125),Vector2(180,185)),steel)
	draw_rect(Rect2(p+Vector2(-62,-165),Vector2(124,43)),dark)
	draw_line(p+Vector2(-42,-145),p+Vector2(42,-145),Color("ff6855"),8)
	for side in [-1,1]:
		draw_line(p+Vector2(side*65,48),p+Vector2(side*92,151),steel,60)
		draw_line(p+Vector2(side*90,-82),p+Vector2(side*139,25),steel,58)
		draw_rect(Rect2(p+Vector2(side*105-25,-115),Vector2(50,48)),dark)
	match e.boss_layer:
		0:
			draw_circle(p,r*0.48,dark)
			draw_arc(p,r+4,0,TAU,64,Color(0.36,0.60,0.66,0.6),3)
			for segment in range(8):
				var start: float=segment*TAU/8.0
				var integrity: float=clampf(ratio*8.0-segment,0,1)
				if integrity>0:
					draw_arc(p,r+4,start+0.05,start+TAU/8.0-0.05,12,Color("83ecf4").lerp(Color("ffac69"),1-integrity),7)
			for side in [-1,1]:
				draw_rect(Rect2(p+Vector2(side*83-13,-82),Vector2(26,54)),Color("a97144"))
				draw_line(p+Vector2(side*83,-78),p+Vector2(side*83,-32),Color("ffd29a"),4)
			for side in [-1,1]: draw_arc(p+Vector2(side*34,0),r*0.78,(-1.2 if side>0 else PI-1.2),(1.2 if side>0 else PI+1.2),24,Color("55cedd"),14)
		1:
			draw_rect(Rect2(p-Vector2(68,68),Vector2(136,115)),dark)
			for side in [-1,1]:
				draw_line(p+Vector2(side*42,22),p+Vector2(side*42,-56),Color("bdefff"),13)
				draw_circle(p+Vector2(side*42,-56),17,Color("8be5ff"))
			draw_polyline(PackedVector2Array([p+Vector2(-42,-56),p+Vector2(-12,-30),p+Vector2(12,-65),p+Vector2(42,-56)]),Color("c3f5ff"),7)
		2:
			for side in [-1,1]:
				draw_rect(Rect2(p+Vector2(side*50-38,-82),Vector2(76,135)),steel.lightened(0.30))
				draw_line(p+Vector2(side*50-23,-50),p+Vector2(side*50+23,20),dark,5)
				if ratio<0.75: draw_polyline(PackedVector2Array([p+Vector2(side*50-25,-72),p+Vector2(side*50+12,-35),p+Vector2(side*50-15,5),p+Vector2(side*50+26,48)]),Color("422b2b"),6)
			var plate: Vector2=p+Vector2(0,-16)
			draw_circle(plate,76,steel.lightened(0.22))
			draw_arc(plate,76,0,TAU,40,Color("e8b46c"),5)
			draw_polyline(PackedVector2Array([plate+Vector2(-42,-28),plate+Vector2(0,5),plate+Vector2(40,42)]),dark,6)
		3:
			var core: Vector2=p+Vector2(0,-62)
			draw_circle(core,73,dark)
			if boss_core_exposed(e):
				draw_circle(core,48,Color("ff5444"))
				draw_circle(core,24+3*sin(time*6),Color("fff0a5"))
				draw_arc(core,48,0,TAU,40,Color("ffe19a"),4)
				for side in [-1,1]:
					draw_rect(Rect2(core+Vector2(side*83-22,-47),Vector2(44,94)),steel)
			else:
				draw_circle(core,61,steel)
				draw_rect(Rect2(core-Vector2(4,55),Vector2(8,110)),dark)
				for side in [-1,1]:
					draw_line(core+Vector2(side*12,-42),core+Vector2(side*45,32),dark,5)
				draw_arc(p,r,0,TAU,64,Color("9aabba"),5)
	if e.attack_windup>0.0:
		var muzzle: Vector2=p+e.attack_aim*(r+5)
		var duration: float=0.85 if e.boss_attack_mode=="lane" else (0.70 if e.boss_attack_mode=="missile" else 0.55)
		var ready_ratio: float=1.0-clampf(e.attack_windup/duration,0,1)
		draw_arc(p,r+19,-PI/2,-PI/2+TAU*ready_ratio,44,Color("ffb477"),5)
		if e.boss_attack_mode=="missile":
			draw_line(p,muzzle,Color("ffb25c"),12)
			draw_colored_polygon(PackedVector2Array([muzzle+e.attack_aim*18,muzzle-e.attack_aim*12+e.attack_aim.orthogonal()*10,muzzle-e.attack_aim*12-e.attack_aim.orthogonal()*10]),Color("fff1c6"))
		elif e.boss_attack_mode=="spread":
			for angle in [-0.30,-0.15,0.0,0.15,0.30]:
				draw_line(muzzle,muzzle+e.attack_aim.rotated(angle)*220,Color(1.0,0.35,0.2,0.65),3)
		else:
			draw_line(p+Vector2(-65,-145),p+Vector2(65,-145),Color("ffebbd"),12)
		draw_circle(muzzle,12+6*absf(sin(time*22)),Color("fff0bc"))
	elif e.attack>0.0:
		for side in [-1,1]:
			var vent: Vector2=p+Vector2(side*107,-93)
			draw_line(vent,vent+Vector2(side*24,-18),Color(0.72,0.82,0.85,clampf(e.attack,0.0,0.75)),5)
	if time-float(rejection.get(e.get_instance_id(),-100.0))<0.24:
		draw_arc(p,r+12,0,TAU,48,Color("ebf0fa"),5)
	var c: Color=[Color("83ecf4"),Color("8be5ff"),Color("e8b46c"),Color("ff6855")][clampi(e.boss_layer,0,3)]
	draw_rect(Rect2(p+Vector2(-130,-212),Vector2(260,9)),dark)
	draw_rect(Rect2(p+Vector2(-130,-212),Vector2(260*clampf(e.boss_layer_hp/float(BOSS_LAYERS[clampi(e.boss_layer,0,3)]),0,1),9)),c)
	for i in range(4):
		draw_rect(Rect2(p+Vector2(-67+i*36,-230),Vector2(28,8)),Color("525d65") if i<e.boss_layer else (c if i==e.boss_layer else Color("a7b1b8")))


# Vertical machine: physical partition, laser-cut latch, timed return spring,
# oscillating aperture and kinetic axle. No input/button sequence is inspected.
func build_turbine() -> void:
	var x: float=room_start(room_index(TURBINE_ID))
	structure(Rect2(x+790,TURBINE_TOP,740,330))
	structure(Rect2(x+790,1050,740,LEVEL_FLOOR-1050))
	add_wall(Rect2(x+790,750,44,300),2)
	turbine_latch=walls.size()-1
	walls[turbine_latch].laser_only=true
	walls[turbine_latch].hp=180.0
	walls[turbine_latch].max=180.0
	turbine_shutter=structure(Rect2(x+1486,750,44,300))
	for tooth in turbine_teeth(TURBINE_Y):
		var id: int=structure(tooth)
		walls[id]["hazard_kind"]="turbine"
		walls[id].alive=false
		turbine_tooth_ids.append(id)

func turbine_axis() -> Vector2:
	return Vector2(room_start(room_index(TURBINE_ID))+1710,TURBINE_Y)

func reset_turbine() -> void:
	turbine_state=0
	turbine_window=0.0
	turbine_previous_gap=turbine_gap()
	for i in range(turbine_tooth_ids.size()):
		var w: Dictionary=walls[turbine_tooth_ids[i]]
		w.rect=turbine_teeth(turbine_previous_gap)[i]
		w.alive=true
	var latch: Dictionary=walls[turbine_latch]
	latch.alive=true
	latch.hp=latch.max
	latch.heat=0.0
	walls[turbine_shutter].alive=true
	var e=Alvo.new(turbine_axis(),0)
	e.role="kinetic"
	e.encounter=stage
	e.region=Rect2(turbine_axis()-Vector2(60,60),Vector2(120,120))
	e.radius=42.0
	e.hp=140.0
	e.max_hp=140.0
	enemies.append(e)

func turbine_gap() -> float:
	return TURBINE_Y+sin(time*1.65)*66.0

func turbine_teeth(gap: float) -> Array[Rect2]:
	var x: float=room_start(room_index(TURBINE_ID))+1130
	return [Rect2(x,750,58,gap-68.0-750.0),Rect2(x,gap+68.0,58,1050.0-gap-68.0)]

func update_turbine(dt: float) -> void:
	if remaining(stage)==0:
		turbine_state=3
		walls[turbine_latch].alive=false
		walls[turbine_shutter].alive=false
		for id in turbine_tooth_ids: walls[id].alive=false
		ring(turbine_axis(),200.0,Color("75d9a6"))
		sound(impact_sound,-5.0,0.6)
		finish_room()
		return
	var x: float=room_start(room)
	if turbine_state==0 and not walls[turbine_latch].alive:
		turbine_state=1
		turbine_window=TURBINE_WINDOW
		walls[turbine_shutter].alive=false
		sound(zap_sound,-8.0,0.75)
	elif turbine_state==1:
		turbine_window=maxf(0.0,turbine_window-dt)
		if turbine_window<=0.0:
			# Never close solid geometry through Charlie. If he crossed, the
			# opportunity was earned; if not, the first gate stays open for retreat.
			if not walls[turbine_shutter].rect.grow(PLAYER_R+4).has_point(pos):
				walls[turbine_shutter].alive=true
				turbine_state=2
				sound(impact_sound,-12.0,0.65)
	elif turbine_state==2 and pos.x<x+730.0:
		walls[turbine_latch].alive=true
		walls[turbine_latch].hp=walls[turbine_latch].max
		walls[turbine_latch].heat=0.0
		turbine_state=0

func draw_turbine_axis(e) -> void:
	var p: Vector2=e.pos
	draw_circle(p,52,Color("3b454d"))
	draw_arc(p,44,0,TAU,32,Color("e6ad77"),9)
	for i in range(6):
		var v: Vector2=Vector2.from_angle(time*2.0+i*TAU/6)
		draw_line(p+v*18,p+v*43,Color("c4d0d5"),7)
	draw_circle(p,16,Color("ff6650"))
	draw_polyline(PackedVector2Array([p+Vector2(-15,-33),p+Vector2(4,-8),p+Vector2(-6,12),p+Vector2(12,32)]),Color("292b30"),4)

func draw_turbine() -> void:
	var x: float=room_start(room_index(TURBINE_ID))
	var latch: Dictionary=walls[turbine_latch]
	var shutter: Dictionary=walls[turbine_shutter]
	var c: Color=Color("75d9a6") if turbine_state==3 else Color("ffac60")
	# Cable links actual latch, return spring and shutter; state is spatial.
	var a: Vector2=Vector2(x+812,736)
	var b: Vector2=Vector2(x+1508,736)
	draw_polyline(PackedVector2Array([a,a+Vector2(0,-38),b+Vector2(0,-38),b]),Color("384b55"),12)
	draw_polyline(PackedVector2Array([a,a+Vector2(0,-38),b+Vector2(0,-38),b]),c,4)
	if latch.alive:
		draw_rect(latch.rect,Color("8b5337").lerp(Color("ffac55"),latch.heat))
		for y in range(770,1040,42):
			draw_line(Vector2(x+794,y),Vector2(x+830,y+14),Color("ffe0a1"),6)
	if shutter.alive:
		draw_rect(shutter.rect,Color("52616c"))
		for y in range(770,1040,42):
			draw_line(Vector2(x+1490,y),Vector2(x+1526,y+14),Color("e8b468"),5)
	var rail: Vector2=Vector2(x+1508,680)
	draw_rect(Rect2(rail-Vector2(94,9),Vector2(188,18)),Color("243039"))
	var ratio: float=clampf(turbine_window/TURBINE_WINDOW,0,1)
	draw_rect(Rect2(rail-Vector2(94,9),Vector2(188*ratio,18)),c)
	for i in range(5):
		draw_line(rail+Vector2(-94+i*47,-9),rail+Vector2(-94+i*47,9),Color("53636a"),2)
	if turbine_state==3: return
	var gap: float=turbine_previous_gap
	for tooth in turbine_teeth(gap):
		draw_rect(tooth,Color("5a3431"))
		draw_rect(tooth,Color("f5a85a"),false,3)
		for y in range(int(tooth.position.y)+6,int(tooth.end.y)-6,18):
			draw_line(Vector2(tooth.position.x+3,y),Vector2(tooth.end.x-3,minf(y+11,tooth.end.y)),Color("eb9b50"),4)
	draw_line(Vector2(x+1108,gap-68),Vector2(x+1210,gap-68),Color("ffb567"),4)
	draw_line(Vector2(x+1108,gap+68),Vector2(x+1210,gap+68),Color("ffb567"),4)
	draw_arc(Vector2(x+1159,gap),25,0,TAU,24,Color("9fe9bd"),3)

func machine_actor(point: Vector2, kind: String, index: int):
	var e=Alvo.new(point,0)
	e.role="kinetic" if kind=="dash" else "ram_guard"
	e.encounter=1000+index
	e.region=Rect2(point-Vector2(55,55),Vector2(110,110))
	e.radius=38.0
	e.mass=8.0
	e.hp=90.0 if kind!="dash" else 140.0
	e.max_hp=e.hp
	e.seal_hp=0.0
	enemies.append(e)
	return e

func can_grab_target(target) -> bool:
	if target.encounter>=1000: return false
	return super.can_grab_target(target)

func electric_candidate(e) -> bool:
	if e!=null and e.encounter>=1000: return false
	return super.electric_candidate(e)

func update_weapons(dt: float) -> void:
	super.update_weapons(dt)
	if room_starts.size()==ROOMS.size() and ROOMS[room].mode=="machine" and not room_done:
		machinery.energy(dt)
	update_discovery_circuit(dt)

# Optional secrets are actual enclosed spaces within the physics world's floor.
# They never control required progression. Collection survives room checkpoint restores.
func build_discoveries() -> void:
	var x: float=room_start(room_index(0))
	structure(Rect2(x+445,1990,110,LEVEL_FLOOR-1990))
	structure(Rect2(x+745,1990,110,LEVEL_FLOOR-1990))
	add_wall(Rect2(x+555,1990,190,34),1)
	secrets.append({"id":"buried","room":0,"wall":walls.size()-1,"point":Vector2(x+650,2110),"kind":"floor","chamber":Rect2(x+555,2024,190,LEVEL_FLOOR-2024)})
	# A sealed niche in the upper wall, outside the main flight line.
	structure(Rect2(x+1280,HALL_TOP,200,38))
	structure(Rect2(x+1440,HALL_TOP+38,40,180))
	structure(Rect2(x+1280,HALL_TOP+178,160,40))
	add_wall(Rect2(x+1280,HALL_TOP+38,32,140),2)
	walls[-1].laser_only=true
	secrets.append({"id":"thermal","room":0,"wall":walls.size()-1,"point":Vector2(x+1374,HALL_TOP+105),"kind":"thermal","chamber":Rect2(x+1312,HALL_TOP+38,128,140)})
	# Breakables are optional toys, not a count requirement.
	for i in range(3):
		add_wall(Rect2(x+900+i*54,LEVEL_FLOOR-48,46,46),i%3,true)

func build_demolition_gallery() -> void:
	var x: float=room_start(room_index(15))
	for i in range(6):
		if i==1: continue # dedicated falling-load bay
		var y: float=1650.0 if i%2==0 else 2000.0
		for j in range(3):
			add_wall(Rect2(x+340+i*235,y+j*42,40,40),j%3,j==0)
	# Clear middle route remains available; destruction is voluntary.

func update_discoveries(dt: float) -> void:
	secret_flash=maxf(0.0,secret_flash-dt)
	if room_id()==15: update_demolition_chain()
	collect_along(pos,pos)

func collect_along(from: Vector2,to: Vector2) -> void:
	for secret in secrets:
		if int(secret.room)!=room_id() or discovered.has(secret.id) or not discovery_open(secret): continue
		var point: Vector2=secret.point
		var movement: Vector2=to-from
		var fraction: float=clampf((point-from).dot(movement)/movement.length_squared(),0.0,1.0) if movement.length_squared()>0.00001 else 0.0
		var contact: Vector2=from+movement*fraction
		if contact.distance_to(point)>39.0 or line_blocked(contact,point): continue
		discovered[secret.id]=true
		secret_flash=0.65
		ring(point,110,Color("ffe19a"))
		burst(point,Vector2.UP*140.0,Color("ffe19a"),20)
		juice_event(point,Vector2.UP,"discovery",0.5,24,1,false)
		play_feedback(3,-10.0)
		sound(impact_sound,-17.0,1.25)

func draw_discoveries() -> void:
	for secret in secrets:
		if int(secret.room)!=room_id(): continue
		var w: Dictionary=walls[secret.wall] if secret.wall>=0 else {}
		var r: Rect2=w.get("rect",Rect2())
		var chamber: Rect2=secret.chamber
		draw_rect(chamber,Color(0.10,0.16,0.20,0.30))
		if not discovery_open(secret):
			if secret.kind=="floor":
				var p: Vector2=r.get_center()
				draw_polyline(PackedVector2Array([p+Vector2(-42,-17),p+Vector2(-12,-3),p+Vector2(-22,9),p+Vector2(9,17)]),Color("312e2d"),4)
				draw_line(p+Vector2(-12,-3),p+Vector2(32,-17),Color("b79d78"),3)
			elif secret.kind=="thermal":
				for y in range(int(r.position.y)+8,int(r.end.y)-6,21):
					draw_line(Vector2(r.position.x+4,y),Vector2(r.end.x-4,y+6),Color("f6b46e"),4)
				draw_line(r.position+Vector2(3,3),Vector2(r.position.x+3,r.end.y-3),Color("ffe1a2"),2)
			elif secret.kind=="electric":
				var terminal: Vector2=secret.terminal
				draw_line(r.get_center(),terminal,Color("739aae"),5)
				draw_circle(terminal,14,Color("405c6b"))
				draw_arc(terminal,17,-PI/2,-PI/2+TAU*float(discovery_circuits.get("charge",0.0)),24,Color("a1edff"),5)
				for side in [-1,1]: draw_line(terminal+Vector2(side*6,-10),terminal+Vector2(side*6,10),Color("a1edff"),4)
			elif secret.kind=="move":
				draw_rect(r.grow(-5),Color("c1a87f"),false,3)
				for side in [-1,1]: draw_line(r.get_center()+Vector2(side*31,-14),r.get_center()+Vector2(side*31,14),Color("c1a87f"),6)
		elif not discovered.has(secret.id):
			var p: Vector2=secret.point
			var glow: float=0.5+0.2*sin(time*4.5)
			draw_circle(p,29,Color(1.0,0.80,0.38,glow*0.28))
			draw_discovery_artifact(p,str(secret.kind))

func break_wall(w: Dictionary,direction: Vector2,force: float,kinetic_contact: bool=true) -> void:
	var was_alive: bool=w.alive
	super.break_wall(w,direction,force,kinetic_contact)
	if not was_alive or w.alive: return
	var at: Vector2=w.rect.get_center()
	var kind: String="mass" if kinetic_contact else "laser"
	if kinetic_contact and boost: kind="dash"
	var strength: float=clampf(0.25+float(w.material)*0.14+minf(force/4500.0,1.0)*0.32+minf(w.rect.size.length()/350.0,1.0)*0.22,0.25,1.0)
	juice_event(at,direction,kind,strength,minf(w.rect.size.length()*0.5,130.0),int(w.material),true)
	if time-last_material_fx>=0.075:
		last_material_fx=time
		play_feedback(2 if w.get("laser_only",false) else int(w.material),-19.0)
	if w.get("laser_only",false):
		burst(at,direction*85.0,Color("ffb16d"),8)
		sound(zap_sound,-15.0,0.76)
	for secret in secrets:
		if secret.wall>=0 and is_same(w,walls[secret.wall]):
			ring(at,95.0,Color("ffe19a"))
			sound(impact_sound,-10.0,0.64)
			break

func check_precision_hazards(from: Vector2,to: Vector2) -> void:
	if room_id()!=5:
		super.check_precision_hazards(from,to)
		return
	var travel: Vector2=to-from
	var length: float=travel.length()
	var best: float=INF
	var surface: Rect2=Rect2()
	for hazard in precision_hazards():
		var bounds: Rect2=hazard.grow(PLAYER_R)
		var distance: float=0.0 if bounds.has_point(from) else (ray_rect(from,travel/length,bounds,length) if length>0.001 else -1.0)
		if distance>=0.0 and distance<best:
			best=distance
			surface=hazard
	if best==INF: return
	var bounds: Rect2=surface.grow(PLAYER_R)
	var at: Vector2=from+travel.normalized()*best
	var faces: Array[float]=[absf(at.x-bounds.position.x),absf(at.x-bounds.end.x),absf(at.y-bounds.position.y),absf(at.y-bounds.end.y)]
	var side: int=faces.find(faces.min())
	var normal: Vector2=[Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN][side]
	if side==0: at.x=bounds.position.x
	elif side==1: at.x=bounds.end.x
	elif side==2: at.y=bounds.position.y
	else: at.y=bounds.end.y
	pos=at+normal*4.0
	vel=Vector2.ZERO
	damage_player(24.0,"hazard",surface.get_center(),at)
	hit_grace=maxf(hit_grace,0.45)

func missile_emitter_powered() -> bool:
	return super.missile_emitter_powered() and relays_remaining()>0

func draw_missile_network() -> void:
	if stage!=4: return
	var p: Vector2=missile_launcher()
	var powered: bool=missile_emitter_powered()
	draw_rect(Rect2(p-Vector2(29,29),Vector2(58,58)),Color("303d47"),false,4)
	for index in relays:
		var w: Dictionary=walls[index]
		var q: Vector2=w.rect.get_center()
		var cable: PackedVector2Array=PackedVector2Array([q,Vector2(p.x,q.y),p])
		draw_polyline(cable,Color(0.95,0.55,0.28,0.55) if w.alive and powered else Color(0.3,0.42,0.46,0.5),3)
	if not powered:
		draw_circle(p,9,Color("53656b"))
		draw_line(p-Vector2(18,18),p+Vector2(18,18),Color("89a89e"),4)

func discovery_count() -> int:
	return discovered.size()

# Local map never shows optional discoveries or gives the next solution.
func map_region() -> Rect2:
	var top: float=TURBINE_TOP if ROOMS[room].mode in ["machine","turbine"] else HALL_TOP
	return Rect2(room_start(room),top,float(ROOMS[room].width),LEVEL_FLOOR-top)

# Short deterministic layers complement the existing approved impact recording.
# No new assets, runtime RNG, gameplay timing changes or unbounded voices.
func make_feedback_sound(kind: int) -> AudioStreamWAV:
	var rate: int=22050
	var duration: float=0.27 if kind>=3 else 0.16
	var count: int=roundi(rate*duration)
	var bytes:=PackedByteArray()
	bytes.resize(count*2)
	for i in range(count):
		var seconds: float=float(i)/rate
		var u: float=seconds/duration
		var attack: float=minf(1.0,seconds/0.005)
		var envelope: float=attack*pow(1.0-u,2.4)
		var sample: float=0.0
		var noise: float=sin(float(i)*12.9898)*sin(float(i)*78.233)
		match kind:
			0: sample=(noise*0.58+sin(TAU*73.0*seconds)*0.42)*envelope
			1: sample=(sin(TAU*287.0*seconds)*0.38+sin(TAU*613.0*seconds)*0.26+noise*0.25)*envelope
			2: sample=(sin(TAU*(154.0+160.0*u)*seconds)*0.38+sin(TAU*419.0*seconds)*0.23+noise*0.28)*envelope
			3:
				var freq: float=523.25 if u<0.46 else 783.99
				var local: float=u if u<0.46 else u-0.46
				sample=(sin(TAU*freq*seconds)+0.24*sin(TAU*freq*2.0*seconds))*minf(1.0,local*40.0)*envelope*0.68
			_: sample=(sin(TAU*196.0*seconds)*0.42+sin(TAU*293.66*seconds)*0.34+sin(TAU*392.0*seconds)*0.18)*envelope
		bytes.encode_s16(i*2,roundi(clampf(sample,-1,1)*26000.0))
	var stream:=AudioStreamWAV.new()
	stream.format=AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate=rate
	stream.data=bytes
	return stream

func play_feedback(kind: int,db: float) -> void:
	if kind>=0 and kind<feedback_sounds.size():
		sound(feedback_sounds[kind],db,1.0)

# Physical hazards are authored as solid walls, not an after-the-fact rewind.
func build_precision_walls() -> void:
	var x: float=room_start(room_index(5))
	for gap in [Vector2(440,1940),Vector2(1000,1640)]:
		for rect in [Rect2(x+gap.x,HALL_TOP,48,gap.y-85-HALL_TOP),Rect2(x+gap.x,gap.y+85,48,LEVEL_FLOOR-gap.y-85)]:
			var id: int=structure(rect)
			walls[id]["hazard_kind"]="hazard"
			walls[id].alive=false
			precision_wall_ids.append(id)

func uses_solid_hazards() -> bool:
	return true

func _physics_process(dt: float) -> void:
	if not presentation_open:
		tick_juice(dt)
		for i in range(landmark_events.size()-1,-1,-1):
			landmark_events[i].age+=dt
			if landmark_events[i].age>landmark_events[i].life: landmark_events.remove_at(i)
	hazard_stopped=false
	if not presentation_open and not finished and death_timer<0.0 and room_id()==TURBINE_ID and not room_done:
		# Evaluate the moving edge before movement; the same rectangles are
		# rendered and queried by the ordinary swept collision solver.
		var gap: float=TURBINE_Y+sin((time+dt)*1.65)*66.0
		var teeth: Array[Rect2]=turbine_teeth(gap)
		for i in range(turbine_tooth_ids.size()):
			var w: Dictionary=walls[turbine_tooth_ids[i]]
			w.rect=teeth[i]
		turbine_previous_gap=gap
		# A moving edge may reach a stationary player. Displace only by
		# the local overlap into the existing clear gap, never through x.
		for tooth in teeth:
			if tooth.grow(PLAYER_R).has_point(pos):
				var at: Vector2=pos
				pos.y=clampf(pos.y,gap-68+PLAYER_R+0.1,gap+68-PLAYER_R-0.1)
				vel.y=0.0
				apply_hazard_contact("turbine",tooth.get_center(),at)
				break
	super._physics_process(dt)

func apply_hazard_contact(kind: String,origin: Vector2,at: Vector2) -> void:
	var was_health: float=health
	damage_player(30.0 if kind=="turbine" else 24.0,kind,origin,at)
	if health<was_health: hit_grace=maxf(hit_grace,0.45)

func player_wall_contact(w: Dictionary,normal: Vector2) -> bool:
	var kind: String=w.get("hazard_kind","")
	if kind=="": return false
	var at: Vector2=pos
	pos+=normal*0.1
	vel=Vector2.ZERO
	apply_hazard_contact(kind,w.rect.get_center(),at)
	hazard_stopped=true
	return true

func player_motion_interrupted() -> bool:
	return hazard_stopped or death_timer>=0.0

func player_frame_interrupted() -> bool:
	return death_timer>=0.0

func player_motion_segment(from: Vector2,to: Vector2) -> void:
	collect_along(from,to)
	if room_id()==18 and not room_done: machinery.observe_compressor_crossing(from,to)
	elif room_id() in [14,17] and not room_done: machinery.observe_balance_crossing(from,to)

# The actual gameplay state drives every instruction, icon, and target.
const BOSS_CORE_WINDOW: float=2.1

func boss_core_exposed(e) -> bool:
	return e.boss_layer==3 and e.boss_core_ready and e.attack>0.0 and e.attack_windup<=0.0

func actor_hit_center(e,source: String) -> Vector2:
	if e.role=="colossus" and e.boss_layer>=0:
		if e.boss_layer==1 and source=="electric": return e.pos+Vector2(0,-56)
		if e.boss_layer==2 and source in ["throw","smash"]: return e.pos+Vector2(0,-16)
		if e.boss_layer==3 and source=="dash" and boss_core_exposed(e): return e.pos+Vector2(0,-62)
	return super.actor_hit_center(e,source)

func actor_hit_radius(e,source: String) -> float:
	if e.role=="colossus":
		if e.boss_layer==2 and source in ["throw","smash"]: return 76.0
		if e.boss_layer==3 and source=="dash" and boss_core_exposed(e): return 48.0
	return super.actor_hit_radius(e,source)

func boss_fire(e) -> void:
	super.boss_fire(e)
	if e.boss_layer==3:
		e.attack=BOSS_CORE_WINDOW
		e.boss_core_ready=true
		ring(actor_hit_center(e,"dash"),82,Color("ffe19a"))
		play_feedback(4,-16.0)

func boss_cue() -> Dictionary:
	var e=boss_actor()
	if e==null: return {}
	var layer: int=clampi(e.boss_layer,0,3)
	var channel: String=["laser","electric","throw","dash"][layer]
	var c: Color=[Color("ff8172"),Color("9be8ff"),Color("ffd39a"),Color("ffe19a")][layer]
	var data: Dictionary={"layer":layer,"control":layer,"point":actor_hit_center(e,channel),"radius":actor_hit_radius(e,channel),"color":c,"open":true,"window":1.0,"title":"","instruction":"","timing":""}
	match layer:
		0:
			data.title="COLOSSO 1/4 | ESCUDO"
			data.instruction="LASER: mire no campo e mantenha"
			data.timing="ABERTO AO LASER AGORA"
		1:
			data.title="COLOSSO 2/4 | CIRCUITO"
			data.instruction="RAIO: mire nos terminais azuis"
			data.timing="TERMINAIS EXPOSTOS AGORA"
			data.radius=66.0
		2:
			data.title="COLOSSO 3/4 | BLINDAGEM"
			var index: int=boss_supply_index()
			if sf.holding():
				data.instruction="Deslize AGARRAR rumo ao alvo"
				data.timing="ARREMESSE A CARGA AGORA"
			else:
				data.point=boss_supply_rect().get_center()
				data.radius=37.0
				if index>=0 and walls[index].alive and not walls[index].flying:
					data.point=walls[index].rect.get_center()
					data.instruction="Aproxime-se da carga e AGARRE"
					data.timing="CARGA DISPONIVEL"
				else:
					data.open=false
					data.instruction="A carga sera reposta no suporte"
					data.timing="AGUARDE A CARGA"
		3:
			data.title="COLOSSO 4/4 | NUCLEO"
			data.point=e.pos+Vector2(0,-62)
			data.radius=48.0
			data.open=boss_core_exposed(e)
			data.window=clampf(e.attack/BOSS_CORE_WINDOW,0,1) if data.open else 0.0
			data.instruction="DASH: atravesse o nucleo aberto" if data.open else "Desvie do ataque; espere abrir"
			data.timing="AGORA! NUCLEO EXPOSTO" if data.open else ("ATAQUE IMINENTE - DESVIE" if e.attack_windup>0.0 else "NUCLEO FECHADO")
	return data

# Glyphs are geometric and distinct even without color. Same helper draws in HUD and world.
func draw_boss_glyph(canvas: Node2D,at: Vector2,layer: int,scale_factor: float,c: Color) -> void:
	canvas.draw_circle(at,20*scale_factor,Color("26323d"))
	canvas.draw_arc(at,20*scale_factor,0,TAU,32,c,2.5*scale_factor)
	match layer:
		0:
			canvas.draw_line(at+Vector2(-12,9)*scale_factor,at+Vector2(12,-9)*scale_factor,c,5*scale_factor)
			canvas.draw_line(at+Vector2(-10,12)*scale_factor,at+Vector2(14,-6)*scale_factor,Color.WHITE,2*scale_factor)
		1:
			canvas.draw_polyline(PackedVector2Array([at+Vector2(4,-13)*scale_factor,at+Vector2(-8,1)*scale_factor,at+Vector2(2,1)*scale_factor,at+Vector2(-3,13)*scale_factor,at+Vector2(10,-3)*scale_factor,at+Vector2(0,-3)*scale_factor]),c,3.5*scale_factor)
		2:
			canvas.draw_rect(Rect2(at-Vector2(7,7)*scale_factor,Vector2(14,14)*scale_factor),c,false,2.5*scale_factor)
			canvas.draw_line(at+Vector2(-14,0)*scale_factor,at+Vector2(-8,0)*scale_factor,c,3*scale_factor)
			canvas.draw_line(at+Vector2(8,0)*scale_factor,at+Vector2(14,0)*scale_factor,c,3*scale_factor)
		3:
			for j in range(2):
				var off: Vector2=Vector2(-9+j*10,0)*scale_factor
				canvas.draw_polyline(PackedVector2Array([at+off+Vector2(-5,-8)*scale_factor,at+off+Vector2(4,0)*scale_factor,at+off+Vector2(-5,8)*scale_factor]),c,3*scale_factor)

func draw_boss_cue() -> void:
	var cue: Dictionary=boss_cue()
	if cue.is_empty(): return
	var p: Vector2=cue.point
	var r: float=float(cue.radius)+8
	var c: Color=cue.color if cue.open else Color("a5aeb8")
	for i in range(4):
		var angle: float=PI*0.25+i*PI*0.5
		draw_arc(p,r,angle-0.28,angle+0.28,14,c,5)
	var icon_point: Vector2=p+Vector2(0,-r-28)
	draw_boss_glyph(self,icon_point,int(cue.layer),1.1,c)
	draw_line(icon_point+Vector2(0,22),p+Vector2(0,-r),c,3)
	if int(cue.layer)==3:
		draw_rect(Rect2(p+Vector2(-49,r+12),Vector2(98,10)),Color("26323d"))
		draw_rect(Rect2(p+Vector2(-49,r+12),Vector2(98*float(cue.window),10)),c)
	if int(cue.layer)==2 and not sf.holding() and cue.open:
		var e=boss_actor()
		var target: Vector2=actor_hit_center(e,"throw")
		draw_arc(target,84,0,TAU,48,Color("ffd39a"),3)

# A central power bus drives the actual launcher. Warning and aim are
# locked before firing. No read of player input or off-camera attacks.
func reset_security_attack() -> void:
	security_windup=0.0
	security_recovery=1.1
	security_aim=Vector2.LEFT

func security_muzzle() -> Vector2:
	return Vector2(room_end(room)-170.0,2050.0)

func security_launcher_powered() -> bool:
	return room_id()==21 and not room_done and walls[security_cores[21]].alive

func update_security_launcher(dt: float) -> void:
	if not security_launcher_powered():
		security_windup=0.0
		return
	var p: Vector2=security_muzzle()
	var offset: Vector2=pos-p
	if not presentation_attack_visible(p):
		security_windup=0.0
		security_recovery=maxf(security_recovery,0.45)
		return
	if security_windup>0.0:
		security_windup=maxf(0.0,security_windup-dt)
		if security_windup<=0.0:
			var active: int=0
			for shot in bullets:
				if shot.get("missile",false): active+=1
			if active<2 and not line_blocked(p,p+security_aim*38.0):
				fire_missile(p+security_aim*24.0,security_aim)
				ring(p,48,Color("ffc079"))
				sound(impact_sound,-16,0.85)
			security_recovery=2.4
		return
	security_recovery=maxf(0.0,security_recovery-dt)
	if security_recovery>0.0 or offset.length()<150.0 or offset.length()>800.0 or line_blocked(p,pos): return
	security_aim=offset.normalized()
	security_windup=SECURITY_WARNING
	priority_sound(zap_sound,-17,0.78,3)

func draw_security_launcher(core: Vector2,hue: Color) -> void:
	var p: Vector2=security_muzzle()
	var powered: bool=security_launcher_powered()
	draw_polyline(PackedVector2Array([core,Vector2(core.x,p.y),p]),Color(hue,0.65),6)
	draw_circle(p,34,Color("303d47"))
	draw_circle(p,25,Color("ad744b") if powered else Color("48535b"))
	if security_windup>0.0:
		var progress: float=1.0-security_windup/SECURITY_WARNING
		draw_arc(p,42,-PI/2,-PI/2+TAU*progress,32,Color("ffe19a"),5)
		draw_line(p,p+security_aim*170,Color(1.0,0.62,0.32,0.75),4)
		draw_circle(p+security_aim*24,9+5*progress,Color("fff0bc"))
	elif not powered:
		draw_line(p-Vector2(15,15),p+Vector2(15,15),Color("84dbb4"),4)

# Extra discoveries use isolated pockets, outside the mandatory flight lane.
func build_extra_discoveries() -> void:
	var x: float=room_start(room_index(10))
	structure(Rect2(x+100,HALL_TOP,36,190))
	structure(Rect2(x+100,HALL_TOP+154,190,36))
	add_wall(Rect2(x+254,HALL_TOP,36,154),2)
	var door: int=walls.size()-1
	walls[door].fixed=true
	var terminal: Vector2=Vector2(x+342,HALL_TOP+76)
	discovery_circuits={"door":door,"terminal":terminal,"charge":0.0}
	secrets.append({"id":"auxiliary","room":10,"wall":door,"point":Vector2(x+195,HALL_TOP+78),"kind":"electric","terminal":terminal,"chamber":Rect2(x+136,HALL_TOP,118,154)})
	x=room_start(room_index(13))
	add_wall(Rect2(x+205,2050,100,100),2,true)
	secrets.append({"id":"cache","room":13,"wall":walls.size()-1,"point":Vector2(x+255,2100),"kind":"move","chamber":Rect2(x+205,2050,100,100)})
	x=room_start(room_index(15))
	structure(Rect2(x+1640,HALL_TOP,36,178))
	structure(Rect2(x+1810,HALL_TOP,36,178))
	secrets.append({"id":"overlook","room":15,"wall":-1,"point":Vector2(x+1743,1510),"kind":"flight","chamber":Rect2(x+1676,HALL_TOP,134,178)})
	# Cut an actual load-bearing strap. Gravity and the ballistic solver
	# decide whether the weak panels below are destroyed.
	var cx: float=x+595
	add_wall(Rect2(cx-14,1460,28,60),2)
	var support: int=walls.size()-1
	walls[support].laser_only=true
	add_wall(Rect2(cx-46,1520,92,68),2)
	var load_id: int=walls.size()-1
	walls[load_id].fixed=true
	var panels: Array[int]=[]
	for y in [1995,2090]:
		add_wall(Rect2(cx-112,y,224,20),0)
		panels.append(walls.size()-1)
	structure(Rect2(cx-148,1995,36,LEVEL_FLOOR-1995))
	structure(Rect2(cx+112,1995,36,LEVEL_FLOOR-1995))
	demolition_chain={"support":support,"load":load_id,"panels":panels}
	secrets.append({"id":"under_press","room":15,"wall":panels[1],"point":Vector2(cx+82,2150),"kind":"chain","chamber":Rect2(cx-112,2110,224,90)})

func discovery_open(secret: Dictionary) -> bool:
	match str(secret.kind):
		"flight": return true
		"move":
			var w: Dictionary=walls[secret.wall]
			return not w.alive or not w.rect.grow(PLAYER_R+5).has_point(secret.point)
		"chain":
			for id in demolition_chain.panels:
				if walls[id].alive: return false
			return true
	return not walls[secret.wall].alive

func update_discovery_circuit(dt: float) -> void:
	if room_id()!=10 or discovery_circuits.is_empty(): return
	var door: Dictionary=walls[discovery_circuits.door]
	if not door.alive: return
	var origin: Vector2=laser_eye()
	var terminal: Vector2=discovery_circuits.terminal
	var offset: Vector2=terminal-origin
	var contact: bool=lightning and electric_chain.is_empty() and offset.length()>0.01 and offset.length()<=ELECTRIC_RANGE and offset.normalized().dot(electric_direction(origin))>=ELECTRIC_CONE_DOT and not line_blocked(origin,terminal)
	var charge: float=float(discovery_circuits.charge)
	charge=clampf(charge+dt*1.6 if contact else charge-dt*0.8,0,1)
	discovery_circuits.charge=charge
	if contact: arcs.assign([origin,terminal])
	if charge>=1:
		door.alive=false
		ring(terminal,70,Color("a1edff"))
		burst(door.rect.get_center(),Vector2.UP*100,Color("a1edff"),12)
		play_feedback(4,-13)

func update_demolition_chain() -> void:
	if demolition_chain.is_empty(): return
	var support: Dictionary=walls[demolition_chain.support]
	var load: Dictionary=walls[demolition_chain.load]
	if not support.alive and load.alive and load.fixed:
		load.fixed=false
		load.movable=true
		load.flying=true
		load.vel=Vector2.ZERO
		load.throw_hits={}
		ring(load.rect.get_center(),78,Color("ffba82"))
		juice_event(load.rect.get_center(),Vector2.DOWN,"mass",0.65,52,2,false)
		sound(impact_sound,-12,0.72)
		landmark_event(load.rect.get_center(),"collapse")

func draw_demolition_chain() -> void:
	if demolition_chain.is_empty(): return
	var support: Dictionary=walls[demolition_chain.support]
	var load: Dictionary=walls[demolition_chain.load]
	if support.alive:
		var r: Rect2=support.rect
		draw_line(r.position+Vector2(5,3),r.end-Vector2(5,3),Color("ffbc82"),5)
	if load.alive:
		var r: Rect2=load.rect
		for x in range(int(r.position.x)+8,int(r.end.x)-6,20):
			draw_line(Vector2(x,r.position.y+5),Vector2(x+8,r.position.y+15),Color("e0b37b"),4)
	for id in demolition_chain.panels:
		var w: Dictionary=walls[id]
		if w.alive:
			var p: Vector2=w.rect.get_center()
			draw_polyline(PackedVector2Array([p+Vector2(-29,-9),p+Vector2(-9,3),p+Vector2(6,-4),p+Vector2(25,9)]),Color("463d36"),3)

func draw_discovery_artifact(p: Vector2,kind: String) -> void:
	var c: Color=Color("ffda84")
	match kind:
		"electric":
			draw_rect(Rect2(p-Vector2(16,12),Vector2(32,24)),Color("547b88"))
			draw_rect(Rect2(p-Vector2(10,7),Vector2(20,14)),Color("a1edff"))
			for side in [-1,1]: draw_line(p+Vector2(side*20,-7),p+Vector2(side*20,7),c,4)
		"move":
			draw_rect(Rect2(p-Vector2(16,18),Vector2(32,36)),c)
			draw_rect(Rect2(p-Vector2(10,12),Vector2(20,15)),Color("394d59"))
			draw_line(p+Vector2(-8,9),p+Vector2(8,9),Color("f9efd2"),3)
		"flight":
			draw_circle(p,15,Color("bce4ed"))
			draw_arc(p,22,0,TAU,28,c,3)
			draw_line(p-Vector2(28,0),p+Vector2(28,0),c,3)
		"chain":
			draw_colored_polygon(PackedVector2Array([p+Vector2(-16,-9),p+Vector2(0,-20),p+Vector2(16,-9),p+Vector2(10,15),p+Vector2(-10,15)]),Color("ffa978"))
			draw_line(p+Vector2(-6,-10),p+Vector2(7,10),Color("fff1cc"),4)
		_:
			draw_colored_polygon(PackedVector2Array([p+Vector2(0,-17),p+Vector2(14,0),p+Vector2(0,17),p+Vector2(-14,0)]),c)
			draw_line(p+Vector2(0,-17),p+Vector2(0,17),Color("fff3c8"),3)

# Presentation-only, no global RNG or physics state mutation. Bounded and
# deterministic: important events use a different silhouette, not more noise.
func reset_juice() -> void:
	juice_events.clear()
	juice_chain=0
	juice_last=-100.0
	juice_last_point=Vector2.INF
	juice_recoil=Vector2.ZERO
	juice_duck=0.0
	juice_clock=0.0
	juice_last_audio=-100.0
	juice_priority_override=-1
	for voice in audio:
		voice.stop()
		voice.set_meta("juice_priority",-1)

func tick_juice(dt: float) -> void:
	juice_clock+=dt
	juice_recoil*=exp(-dt*12.0)
	juice_duck=move_toward(juice_duck,0.0,dt*20.0)
	for i in range(juice_events.size()-1,-1,-1):
		juice_events[i].age+=dt
		if juice_events[i].age>=juice_events[i].life: juice_events.remove_at(i)
	if juice_clock-juice_last>0.24: juice_chain=0

func juice_event(at: Vector2,direction: Vector2,kind: String,strength: float,extent: float,material: int,count_chain: bool) -> void:
	var d: Vector2=direction.normalized() if direction.length_squared()>0.001 else Vector2.UP
	var power: float=clampf(strength,0.15,1.0)
	if count_chain:
		juice_chain=mini(juice_chain+1,6) if juice_clock-juice_last<=0.24 and juice_last_point.distance_to(at)<420 else 1
		juice_last=juice_clock
		juice_last_point=at
	var tier: int=0
	if power>=0.65: tier=1
	if count_chain and juice_chain>=3: tier=2
	if kind=="monument": tier=3
	var lifetime: float=0.25+0.11*tier+0.10*power
	var radius: float=clampf(extent*0.65+30+power*55+float(tier)*24,34,270)
	if juice_events.size()>=JUICE_LIMIT:
		var weakest: int=0
		for i in range(1,juice_events.size()):
			if int(juice_events[i].tier)<int(juice_events[weakest].tier): weakest=i
		if int(juice_events[weakest].tier)>tier: return
		juice_events.remove_at(weakest)
	juice_events.append({"pos":at,"dir":d,"kind":kind,"power":power,"radius":radius,"tier":tier,"material":clampi(material,0,2),"age":0.0,"life":lifetime})
	if kind not in ["release","discovery"]:
		var kick: float=2.0+power*5.0+float(tier)*3.0
		juice_recoil=(juice_recoil-d*kick).limit_length(18.0)
	if tier>=1:
		juice_duck=maxf(juice_duck,3.0+float(tier)*1.5)
		if juice_clock-juice_last_audio>0.085 and juice_sounds.size()==4:
			juice_last_audio=juice_clock
			var id: int=1 if kind=="laser" else (2 if kind=="electric" else (3 if tier>=2 else 0))
			priority_sound(juice_sounds[id],-17.0+float(tier)*2.0,1.0,2 if tier<3 else 3)

func draw_environment_feedback() -> void:
	# Heat and structural damage follow actual contact/HP. Never paint a
	# fake opening or move the collider for presentation.
	var visible: Rect2=render_world_bounds()
	for w in walls:
		if not w.alive or w.fixed or not visible.intersects(w.rect): continue
		var r: Rect2=w.rect
		var wear: float=1.0-clampf(w.hp/maxf(w.max,1.0),0,1)
		if wear>0.20 and r.size.x>18 and r.size.y>18:
			var p: Vector2=r.position+r.size*Vector2(0.25,0.25)
			var q: Vector2=r.position+r.size*Vector2(0.74,0.76)
			var mid: Vector2=p.lerp(q,0.48)
			var points:=PackedVector2Array([p,mid+Vector2(-r.size.x*0.10,0),mid+Vector2(r.size.x*0.09,r.size.y*0.12),q])
			draw_polyline(points,Color(0.17,0.12,0.10,0.8),2.0+wear*2.0)
			if w.heat>0.20: draw_polyline(points,Color(1.0,0.37,0.10,w.heat*0.68),2.0)
		if w.heat>0.05:
			var p: Vector2=w.heat_pos
			var radius: float=7+minf(r.size.length()*0.18,36)*w.heat
			draw_circle(p,radius,Color(1.0,0.27,0.08,0.13*w.heat))
			draw_arc(p,radius,0,TAU,24,Color(1.0,0.61,0.24,0.45*w.heat),2)
	for event in juice_events:
		if not visible.grow(float(event.radius)).has_point(event.pos): continue
		draw_juice_event(event)

func draw_juice_event(event: Dictionary) -> void:
	var u: float=clampf(float(event.age)/float(event.life),0,1)
	var fade: float=pow(1.0-u,1.6)
	var p: Vector2=event.pos
	var d: Vector2=event.dir
	var n: Vector2=d.orthogonal()
	var r: float=event.radius
	var kind: String=event.kind
	var tier: int=event.tier
	var palette: Array[Color]=[Color("d1a779"),Color("c2d0db"),Color("8a9ba8")]
	var c: Color=palette[event.material]
	match kind:
		"laser": c=Color("ff9253")
		"electric": c=Color("8be5ff")
		"dash": c=Color("ff7659")
		"monument": c=Color("ffe1ac")
		"release": c=Color("82dcb0")
		"discovery": c=Color("ffda84")
	c.a=fade*0.77
	var count: int=5+2*tier if not touch_mode else 4+tier
	if kind=="laser":
		# Molten streaks fall away from the contact, not a generic explosion.
		for i in range(count):
			var side: float=sin(i*2.39)*r*0.36
			var a: Vector2=p+n*side*u+Vector2.DOWN*r*u*u*0.8-d*r*u*0.15
			draw_line(a,a+Vector2.UP*(9+18*fade),c,2.0+fade*2)
	elif kind=="electric":
		for i in range(count):
			var axis: Vector2=Vector2.from_angle(i*TAU/count+0.25)
			var a: Vector2=p+axis*r*u*0.30
			var b: Vector2=p+axis*r*(0.28+0.72*u)
			draw_polyline(PackedVector2Array([a,a.lerp(b,0.4)+axis.orthogonal()*9*fade,a.lerp(b,0.7)-axis.orthogonal()*5*fade,b]),c,2.5)
	elif kind in ["release","discovery"]:
		draw_arc(p,r*(0.4+u),0,TAU,32,c,2.5)
		draw_arc(p,r*(0.22+u*0.6),0,TAU,24,c,1.8)
	else:
		# Directional wedges and material splinters, behind actors and shots.
		for i in range(count):
			var spread: float=(float(i)/maxf(count-1,1)-0.5)*2.2
			var axis: Vector2=d.rotated(spread)
			var a: Vector2=p+axis*r*(0.18+u*0.82)
			var tail: Vector2=a-axis*(10+23*fade)
			var wedge: PackedVector2Array=juice_wedge(a,tail,axis,fade)
			if not wedge.is_empty(): draw_colored_polygon(wedge,c)
		draw_arc(p,r*(0.16+u*0.95),d.angle()-1.15,d.angle()+1.15,24,c,2+2*fade)
	if tier>=2:
		var wave: Color=c
		wave.a*=0.45
		draw_arc(p,r*(0.22+u),0,TAU,32,wave,3)
		if tier>=3: draw_arc(p,r*(0.10+u*0.72),0,TAU,32,wave,5)

func sd_draw_offset() -> Vector2:
	var original: Vector2=super.sd_draw_offset()
	if sd_state==2: return original
	var origin: Vector2=-presentation_origin().lerp(sd_origin,sd_mix)*sd_draw_scale()
	# Keep existing camera components but cap their combined displacement.
	# While aiming, a tighter bound protects the point of contact.
	var budget: float=(52.0 if touch_mode else 76.0)
	if laser or lightning: budget=24.0 if touch_mode else 34.0
	return origin+(original-origin+juice_recoil*camera_fx_scale).limit_length(budget)

func power_audio_duck() -> float:
	return juice_duck

# Six existing voices. Reserve the last two for warnings/major events;
# a high-priority event can replace a lower-priority busy voice.
func juice_voice_slot(priorities: Array[int],priority: int) -> int:
	var limit: int=priorities.size() if priority>=2 else maxi(0,priorities.size()-2)
	var weakest: int=-1
	for i in range(limit):
		if priorities[i]<0: return i
		if priorities[i]<priority and (weakest<0 or priorities[i]<priorities[weakest]): weakest=i
	return weakest

func priority_sound(stream: AudioStreamWAV,volume: float,pitch: float,priority: int) -> void:
	if not audio_output_enabled or stream==null: return
	var priorities: Array[int]=[]
	for voice in audio:
		priorities.append(int(voice.get_meta("juice_priority",0)) if voice.playing else -1)
	var slot: int=juice_voice_slot(priorities,priority)
	if slot<0: return
	var voice: AudioStreamPlayer=audio[slot]
	voice.stop()
	voice.stream=stream
	voice.volume_db=clampf(volume,-50.0,-6.0)
	voice.pitch_scale=pitch
	voice.set_meta("juice_priority",priority)
	voice.play()

func sound(stream: AudioStreamWAV,volume: float=-12.0,pitch: float=1.0) -> void:
	var priority: int=0 if volume<=-18 else (2 if volume>=-9 else 1)
	if juice_priority_override>=0: priority=juice_priority_override
	priority_sound(stream,volume,pitch,priority)

func damage_player(amount: float,kind: String="unknown",source: Vector2=Vector2.INF,contact: Vector2=Vector2.INF) -> void:
	juice_priority_override=3
	super.damage_player(amount,kind,source,contact)
	juice_priority_override=-1

func make_juice_sound(kind: int) -> AudioStreamWAV:
	var rate: int=22050
	var duration: float=0.38 if kind==3 else 0.24
	var count: int=roundi(rate*duration)
	var bytes:=PackedByteArray()
	bytes.resize(count*2)
	for i in range(count):
		var t: float=float(i)/rate
		var u: float=t/duration
		var envelope: float=minf(t/0.004,1.0)*pow(1-u,2.5)
		var noise: float=sin(i*12.9898)*sin(i*78.233)
		var sample: float=0.0
		match kind:
			0: sample=sin(TAU*(115*t-80*t*t))*0.62+noise*0.27
			1: sample=sin(TAU*(740*t-850*t*t))*0.30+noise*0.48
			2: sample=sin(TAU*(230*t+650*t*t))*0.35+noise*(0.25+0.22*sin(TAU*43*t))
			_: sample=sin(TAU*(78*t-45*t*t))*0.68+sin(TAU*152*t)*0.15+noise*0.13
		bytes.encode_s16(i*2,roundi(clampf(sample*envelope,-1,1)*23000))
	var stream:=AudioStreamWAV.new()
	stream.format=AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate=rate
	stream.data=bytes
	return stream

# The first reader rewards a brief precise hover instead of prolonged waiting.
func scan_duration() -> float:
	return 0.55 if scan_index==0 else 0.75

# Different architectural rhythms, no new collision surfaces or fictitious
# threats. Palette and visible silhouette identify the current facility.
func draw_environment_backdrop(visible: Rect2) -> void:
	if room_starts.size()!=ROOMS.size(): return
	var hues: Array[Color]=[Color("32434f"),Color("493d39"),Color("354854"),Color("354952"),Color("504637"),Color("334753"),Color("4b3c35"),Color("314751"),Color("44434c"),Color("493c3c"),Color("35444c")]
	for index in range(ROOMS.size()):
		var x: float=room_start(index)
		var width: float=ROOMS[index].width
		var top: float=TURBINE_TOP if ROOMS[index].mode in ["machine","turbine"] else HALL_TOP
		var area:=Rect2(x,top,width,LEVEL_FLOOR-top)
		if not area.intersects(visible): continue
		var tint: Color=hues[int(ROOMS[index].sector)]
		draw_rect(area,tint.darkened(0.55))
		var live: bool=index==room and not room_done
		var lit: Color=tint.lightened(0.35) if live else tint
		# Readable industrial ribs with a quiet middle flight lane.
		for column in range(ceili(maxf(0,visible.position.x-x)/320.0),mini(ceili(width/320.0),ceili((visible.end.x-x)/320.0)+1)):
			var bx: float=x+column*320+24
			draw_rect(Rect2(bx,top+12,24,LEVEL_FLOOR-top-24),tint.darkened(0.20))
			draw_rect(Rect2(bx+24,top+24,4,LEVEL_FLOOR-top-48),tint)
			draw_rect(Rect2(bx+55,top+26,206,14),lit)
			if ROOMS[index].mode=="machine":
				draw_line(Vector2(bx+180,top+40),Vector2(bx+180,top+200),tint,9)
				draw_line(Vector2(bx+180,top+200),Vector2(bx+255,top+250),tint,9)
			elif ROOMS[index].mode=="boss":
				draw_polyline(PackedVector2Array([Vector2(bx+45,top+80),Vector2(bx+155,top+220),Vector2(bx+265,top+80)]),tint,8)
			else:
				draw_rect(Rect2(bx+65,top+70,178,92),tint.darkened(0.37),false,5)
		# Exit lamps report the actual gate state; previous zones stay quiet.
		if index<ROOMS.size()-1:
			var open: bool=not gate_closed(room_gate(index))
			var end_x: float=room_end(index)-GATE_W-12
			for y in [HALL_TOP+45,LEVEL_FLOOR-45]:
				draw_rect(Rect2(end_x-46,y-10,46,20),Color("28313a"))
				draw_rect(Rect2(end_x-42,y-6,38,12),Color("82c5aa") if open else Color("ad7954"))
	for event in landmark_events:
		var u: float=clampf(event.age/event.life,0,1)
		var p: Vector2=event.pos
		if not visible.grow(300).has_point(p): continue
		var c: Color=Color("d4af7c") if event.kind=="collapse" else Color("92c7b4")
		c.a=0.12*(1-u)
		draw_rect(Rect2(p.x-180-u*160,HALL_TOP,360+u*320,LEVEL_FLOOR-HALL_TOP),c)
		for k in range(3):
			var r: float=60+u*230+float(k)*30
			draw_arc(p,r,0,TAU,32,Color(c,0.42*(1-u)),4)

func landmark_event(at: Vector2,kind: String) -> void:
	if landmark_events.size()>=6: landmark_events.pop_front()
	landmark_events.append({"pos":at,"kind":kind,"age":0.0,"life":1.35 if kind=="victory" else 0.9})

# The second battery has two geographically distinct emitters. Surviving
# relays supply them; an emitter locks its aim during a readable windup.
func reset_battery() -> void:
	battery_side=0
	battery_windup=0.0
	battery_aim=Vector2.LEFT
	battery_recover=0.85

func battery_muzzle(side: int) -> Vector2:
	return Vector2(room_end(room)-230,1690.0 if side==0 else 2050.0)

func battery_powered(side: int) -> bool:
	if room_id()!=23 or room_done or relays.size()<3: return false
	return walls[relays[side]].alive or walls[relays[2]].alive

func update_missile_corridor(dt: float) -> void:
	if room_id()!=23:
		super.update_missile_corridor(dt)
		return
	if not missile_emitter_powered():
		battery_windup=0.0
		return
	var muzzle: Vector2=battery_muzzle(battery_side)
	if not battery_powered(battery_side) or not presentation_attack_visible(muzzle):
		battery_windup=0.0
		battery_side=1-battery_side
		battery_recover=maxf(battery_recover,0.25)
		return
	if battery_windup>0.0:
		battery_windup=maxf(0.0,battery_windup-dt)
		missile_clock=battery_windup
		if battery_windup==0.0:
			var count: int=0
			for shot in bullets:
				if shot.get("missile",false): count+=1
			if count<MISSILE_LIMIT and not line_blocked(muzzle,muzzle+battery_aim*24):
				fire_missile(muzzle,battery_aim)
				landmark_event(muzzle,"release")
			battery_side=1-battery_side
			battery_recover=0.85
			missile_clock=1.0
		return
	battery_recover=maxf(0.0,battery_recover-dt)
	missile_clock=1.0
	var offset: Vector2=pos-muzzle
	if battery_recover>0.0 or offset.length()<140 or offset.length()>850 or line_blocked(muzzle,pos): return
	battery_aim=offset.normalized()
	battery_windup=0.75
	missile_clock=battery_windup
	priority_sound(zap_sound,-17,0.82,3)

func draw_battery() -> void:
	for side in range(2):
		var p: Vector2=battery_muzzle(side)
		var powered: bool=battery_powered(side)
		var c: Color=Color("e7af74") if powered else Color("52636d")
		draw_rect(Rect2(p-Vector2(25,25),Vector2(50,50)),Color("2b3740"))
		draw_rect(Rect2(p-Vector2(25,25),Vector2(50,50)),c,false,3)
		draw_circle(p,11,c)
		if powered and side==battery_side and battery_windup>0:
			draw_arc(p,39,-PI/2,-PI/2+TAU*(1-battery_windup/0.75),32,Color("fff0ba"),5)
			draw_line(p,p+battery_aim*185,Color(1,0.65,0.37,0.65),4)
		elif not powered:
			draw_line(p-Vector2(13,13),p+Vector2(13,13),Color("8fb5a5"),3)

# Tiny wedges at the end of the fade can collapse to collinear vertices
# at large world coordinates. Stop drawing below a visible half-width.
func juice_wedge(tip: Vector2,tail: Vector2,axis: Vector2,fade: float) -> PackedVector2Array:
	if fade<0.10 or axis.length_squared()<0.001: return PackedVector2Array()
	var offset: Vector2=axis.orthogonal()*4.0*fade
	var points:=PackedVector2Array([tip,tail+offset,tail-offset])
	if absf((points[1]-points[0]).cross(points[2]-points[0]))<1.0: return PackedVector2Array()
	return points
