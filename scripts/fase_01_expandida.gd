extends "res://scripts/fase_01.gd"

# Greybox: sequential rooms, not timed waves. Geometry is separate from visual art.
# Each room belongs to one of the 11 authored sectors. Reuse the original combat solver.
const ROOMS := [
	{"sector":0,"width":1150,"mode":"fight","name":"ENTRADA","hint":"EXPERIMENTE VOAR E ATACAR","roles":["drone","ground","drone"]},
	{"sector":1,"width":1250,"mode":"fight","name":"GALERIA CINETICA","hint":"DASH: DESTRUA O CINETICO","roles":["kinetic"]},
	{"sector":1,"width":1550,"mode":"fight","name":"TRAJETORIAS","hint":"DASH: ALTERNE ALTURA E DIRECAO","roles":["kinetic","drone","kinetic","interceptor","drone","ground"]},
	{"sector":2,"width":1650,"mode":"precision","name":"CORROSAO","hint":"VOE PELOS VAOS VERDES","roles":[]},
	{"sector":3,"width":1250,"mode":"fight","name":"ESCUDO MAGNETICO","hint":"LASER: DESTRUA O ESCUDO","roles":["magnetic"]},
	{"sector":3,"width":1600,"mode":"thermal","name":"SEGURANCA TERMICA","hint":"LASER: ELIMINE OS MAGNETICOS","roles":["magnetic","drone","magnetic","interceptor","ground"]},
	{"sector":4,"width":1250,"mode":"fight","name":"CURTO CIRCUITO","hint":"RAIO: DESTRUA O BLINDADO","roles":["armored"]},
	{"sector":4,"width":1500,"mode":"fight","name":"REDE ELETRICA","hint":"RAIO: ACERTE OS GRUPOS","roles":["armored","ground","drone","armored","drone","interceptor"]},
	{"sector":5,"width":1300,"mode":"fight","name":"PATIO FISICO","hint":"AGARRE E ARREMESSE O GUARDA","roles":["physical"]},
	{"sector":5,"width":1550,"mode":"fight","name":"ARÍETE","hint":"USE CARGAS E ARREMESSOS","roles":["physical","ground","drone","physical","ground","interceptor"]},
	{"sector":6,"width":1450,"mode":"fight","name":"TRAVA TERMICA","hint":"LASER NA TRAVA, DEPOIS ARREMESSE","roles":["ram_guard"]},
	{"sector":6,"width":1500,"mode":"fight","name":"GUARDAS E ESCOLTAS","hint":"LASER + SUPERFORCA","roles":["ram_guard","drone","ground","ram_guard","interceptor"]},
	{"sector":7,"width":1700,"mode":"fight","name":"INTERCEPTORES","hint":"COMBINE RAIO E DASH","roles":["kinetic","armored","interceptor","drone","ground","interceptor","kinetic","drone"]},
	{"sector":7,"width":1800,"mode":"fight","name":"DEFESA CRUZADA","hint":"VARIE OS PODERES","roles":["magnetic","ground","armored","ram_guard","drone","interceptor","kinetic","ground","magnetic"]},
	{"sector":8,"width":2000,"mode":"puzzle","name":"MISSEIS E RELES","hint":"DESTRUA OS DOIS RELES","roles":[]},
	{"sector":9,"width":2350,"mode":"boss","name":"COLOSSO","hint":"DESTRUA AS QUATRO DEFESAS","roles":[]},
	{"sector":10,"width":1200,"mode":"exit","name":"SAIDA","hint":"ALCANCE A SAIDA","roles":[]}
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
var boss_room: int = 15
var idle_progress: float = 0.0
var progress_key: String = ""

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
	return Vector2(room_end(puzzle_room)-230.0,1790) if room_starts.size()==ROOMS.size() else super.missile_launcher()

func missile_start_x() -> float:
	return room_start(puzzle_room)+100.0 if room_starts.size()==ROOMS.size() else super.missile_start_x()

func exit_marker() -> Vector2:
	return Vector2(room_end(ROOMS.size()-1)-170.0,TRAVEL_Y) if room_starts.size()==ROOMS.size() else super.exit_marker()

func reset() -> void:
	room=0
	room_done=false
	room_starts.clear()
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
	for definition in ROOMS:
		room_starts.append(x)
		x+=float(definition.width)
	world_size=Vector2(x,LEVEL_SIZE.y)
	world_floor=LEVEL_FLOOR
	# Continuous roof and floor prevent bypassing room gates vertically.
	structure(Rect2(0,0,x,HALL_TOP))
	for index in range(ROOMS.size()-1):
		gate(room_gate(index),Rect2(room_end(index)-GATE_W,HALL_TOP,GATE_W,LEVEL_FLOOR-HALL_TOP),true)
	# Reuse boss and missile methods with spatial hooks.
	gates["boss_in"]=gates[room_gate(boss_room-1)]
	gates["boss_out"]=gates[room_gate(boss_room)]
	gates["puzzle"]=gates[room_gate(puzzle_room)]
	walls[gates["puzzle"]].laser_only=true
	walls[gates[room_gate(5)]].laser_only=true
	for index in [2,7,9,11,12,13]:
		var left: float=room_start(index)
		add_wall(Rect2(left+420,LEVEL_FLOOR-48,54,46),1,true)
		add_wall(Rect2(left+660,LEVEL_FLOOR-48,54,46),2,true)
		if index in [2,12,13]:
			add_wall(Rect2(left+550,1710,100,28),1)
			add_wall(Rect2(left+800,1960,100,28),2)
	for index in [8,10]:
		add_wall(Rect2(room_start(index)+380,LEVEL_FLOOR-50,54,48),2,true)
	# Relays are initially inactive so other sectors cannot destroy future objectives.
	for offset in [Vector2(650,1580),Vector2(1250,2050)]:
		add_wall(Rect2(Vector2(room_start(puzzle_room),0)+Vector2(offset),Vector2(90,90)),2)
		relays.append(walls.size()-1)
		walls[-1].alive=false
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
		e.attack=0.65+float(slot%7)*0.14
		enemies.append(e)
		roster.append(e)
	if int(definition.sector)==7 and roster.size()>=6:
		for slot in range(roster.size()):
			roster[slot].squad_id=index*10+floori(float(slot)/3.0)
			roster[slot].squad_slot=slot%3

func enter_room(index: int) -> void:
	room=index
	room_done=false
	room_started_at=level_seconds
	idle_progress=0.0
	progress_key=""
	if index>0: set_gate(room_gate(index-1),true)
	# Completed encounters contain no living mandatory actor.
	enemies.clear()
	bullets.clear()
	health=HEALTH_MAX
	stage=1
	var mode: String=ROOMS[room].mode
	match mode:
		"precision": stage=2
		"puzzle":
			stage=4
			for id in relays: walls[id].alive=true
			missile_clock=1.0
		"boss":
			start_boss()
			return
		"exit": stage=6
		_:
			stage=0 if room==0 else 1
			spawn_room_roster(room)
	save_checkpoint()
	announce(str(ROOMS[room].name))

func save_checkpoint() -> void:
	super.save_checkpoint()
	checkpoint["room"]=room
	checkpoint["room_done"]=room_done
	checkpoint["room_started_at"]=room_started_at

func restore_checkpoint() -> void:
	if checkpoint.is_empty():
		reset()
		return
	room=int(checkpoint.get("room",0))
	room_done=bool(checkpoint.get("room_done",false))
	room_started_at=float(checkpoint.get("room_started_at",level_seconds))
	idle_progress=0.0
	progress_key=""
	super.restore_checkpoint()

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
	elapsed_rooms[room]=level_seconds-room_started_at
	if room<ROOMS.size()-1: set_gate(room_gate(room),false)
	bullets.clear()
	save_checkpoint()
	announce("PASSAGEM LIBERADA - AVANCE")

func advance_stage(dt: float) -> void:
	if finished: return
	if room_done:
		if room<ROOMS.size()-1 and pos.x>room_end(room)+PLAYER_R+10.0:
			enter_room(room+1)
		return
	var mode: String=ROOMS[room].mode
	match mode:
		"precision":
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
			if remaining(stage)==0: finish_room()
	var key: String="%d:%d:%d:%s" % [room,remaining(stage),relays_remaining(),objective_text()]
	if key!=progress_key:
		progress_key=key
		idle_progress=0.0
	else: idle_progress+=dt

func objective_text() -> String:
	if finished: return "FASE CONCLUIDA"
	if room_done: return "AVANCE PELA PASSAGEM >"
	var mode: String=ROOMS[room].mode
	if mode=="boss":
		var boss=boss_actor()
		if boss!=null: return BOSS_HINTS[boss.boss_layer]
		return "ELIMINE AS ESCOLTAS"
	if mode=="puzzle" and relays_remaining()==0: return "LASER: DERRETA A PORTA"
	if mode=="thermal" and remaining(stage)==0: return "LASER: DERRETA A PORTA"
	if room in [10,11]:
		for e in enemies:
			if e.alive and e.role=="ram_guard" and e.seal_hp>0.0: return "LASER: ABRA A TRAVA DO GUARDA"
		return "ARREMESSE O GUARDA"
	return str(ROOMS[room].hint)

func objective_detail() -> String:
	var sector: int=int(ROOMS[room].sector)+1
	if finished: return "11/11 SETORES CONCLUIDOS"
	if room_done: return "SETOR %02d/11 | SAIDA ABERTA" % sector
	if ROOMS[room].mode=="puzzle": return "SETOR %02d/11 | RELES %d/2" % [sector,relays_remaining()]
	if ROOMS[room].mode in ["precision","exit"]: return "SETOR %02d/11 | SIGA A SETA" % sector
	return "SETOR %02d/11 | RESTAM %d" % [sector,remaining(stage)]

func precision_hazards() -> Array[Rect2]:
	var result: Array[Rect2]=[]
	if ROOMS[room].mode=="precision":
		var x: float=room_start(room)
		result.assign([Rect2(x+440,HALL_TOP,48,410),Rect2(x+440,2020,48,LEVEL_FLOOR-2020),Rect2(x+1000,HALL_TOP,48,100),Rect2(x+1000,1740,48,LEVEL_FLOOR-1740)])
	return result

func precision_waypoints() -> Array[Vector2]:
	var x: float=room_start(room)
	var points: Array[Vector2]=[Vector2(x+300,1940),Vector2(x+600,1940),Vector2(x+800,1640),Vector2(x+1150,1640),Vector2(room_end(room)-110,TRAVEL_Y)]
	return points

func _draw() -> void:
	super._draw()
	if room_starts.size()!=ROOMS.size(): return
	draw_set_transform(sd_draw_offset(),0.0,Vector2.ONE*sd_draw_scale())
	var x: float=room_end(room)-100.0
	var marker: Vector2=Vector2(x,TRAVEL_Y)
	var c: Color=Color("75d9a6") if room_done or ROOMS[room].mode=="exit" else Color("ffc079")
	draw_colored_polygon(PackedVector2Array([marker+Vector2(-30,-22),marker+Vector2(8,-22),marker+Vector2(8,-36),marker+Vector2(42,0),marker+Vector2(8,36),marker+Vector2(8,22),marker+Vector2(-30,22)]),c)
	draw_string(ThemeDB.fallback_font,marker+Vector2(-125,-55),"SAIDA" if room_done else str(ROOMS[room].name),HORIZONTAL_ALIGNMENT_LEFT,-1,17,c)
	if ROOMS[room].mode=="precision" and not room_done:
		for p in precision_waypoints(): draw_arc(p,23.0,0.0,TAU,24,Color("75d9a6"),2.0)
	draw_set_transform(Vector2.ZERO)
