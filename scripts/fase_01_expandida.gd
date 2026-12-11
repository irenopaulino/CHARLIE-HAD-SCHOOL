extends "res://scripts/fase_01.gd"

# Greybox: sequential rooms, not timed waves. Geometry is separate from visual art.
# Each room belongs to one of the 11 authored sectors. Reuse the original combat solver.
const ROOMS := [
	{"sector":0,"width":1150,"mode":"fight","name":"ENTRADA","hint":"EXPERIMENTE VOAR E ATACAR","roles":["drone","ground","drone"],"layout":"","variant":0},
	{"sector":0,"width":1250,"mode":"free","name":"AREA DE DESTRUICAO","hint":"AVANCE OU DESTRUA O CENARIO","roles":[],"layout":"cargo","variant":0},
	{"sector":1,"width":1250,"mode":"fight","name":"GALERIA CINETICA","hint":"DASH: DESTRUA O CINETICO","roles":["kinetic"],"layout":"","variant":0},
	{"sector":1,"width":1550,"mode":"fight","name":"TRAJETORIAS","hint":"DASH: ALTERNE ALTURA E DIRECAO","roles":["kinetic","drone","kinetic","interceptor","drone","ground"],"layout":"stagger","variant":0},
	{"sector":1,"width":1950,"mode":"fight","name":"COLUNAS DE IMPACTO","hint":"DASH: ATRAVESSE OS ALVOS","roles":["kinetic","drone","ground","interceptor","kinetic","drone","ground","kinetic"],"layout":"stagger","variant":0},
	{"sector":2,"width":1650,"mode":"precision","name":"CORROSAO","hint":"VOE PELOS VAOS VERDES","roles":[],"layout":"","variant":0},
	{"sector":2,"width":2250,"mode":"precision","name":"ZIGUE-ZAGUE","hint":"FREIE E MUDE DE ALTURA","roles":[],"layout":"","variant":1},
	{"sector":3,"width":1250,"mode":"fight","name":"ESCUDO MAGNETICO","hint":"LASER: DESTRUA O ESCUDO","roles":["magnetic"],"layout":"","variant":0},
	{"sector":3,"width":1600,"mode":"thermal","name":"SEGURANCA TERMICA","hint":"LASER: ELIMINE OS MAGNETICOS","roles":["magnetic","drone","magnetic","interceptor","ground"],"layout":"low","variant":0},
	{"sector":3,"width":1900,"mode":"thermal","name":"FORNALHA","hint":"LASER: ABRA CAMINHO","roles":["magnetic","ground","magnetic","interceptor","magnetic","drone"],"layout":"stagger","variant":0},
	{"sector":4,"width":1250,"mode":"fight","name":"CURTO CIRCUITO","hint":"RAIO: DESTRUA O BLINDADO","roles":["armored"],"layout":"","variant":0},
	{"sector":4,"width":1500,"mode":"fight","name":"REDE ELETRICA","hint":"RAIO: ACERTE OS GRUPOS","roles":["armored","ground","drone","armored","drone","interceptor"],"layout":"cargo","variant":0},
	{"sector":4,"width":1900,"mode":"fight","name":"CONDUTORES","hint":"RAIO: CONTROLE OS GRUPOS","roles":["armored","ground","drone","ground","armored","interceptor","drone","ground"],"layout":"low","variant":0},
	{"sector":5,"width":1300,"mode":"fight","name":"PATIO FISICO","hint":"AGARRE E ARREMESSE O GUARDA","roles":["physical"],"layout":"cargo","variant":0},
	{"sector":5,"width":1550,"mode":"fight","name":"ARIETE","hint":"USE CARGAS E ARREMESSOS","roles":["physical","ground","drone","physical","ground","interceptor"],"layout":"cargo","variant":0},
	{"sector":5,"width":1950,"mode":"fight","name":"CORREDOR DE CARGAS","hint":"SUPERFORCA: ABRA A PASSAGEM","roles":["physical","ground","physical","drone","ground","physical"],"layout":"cargo","variant":0},
	{"sector":6,"width":1450,"mode":"fight","name":"TRAVA TERMICA","hint":"LASER NA TRAVA, DEPOIS ARREMESSE","roles":["ram_guard"],"layout":"cargo","variant":0},
	{"sector":6,"width":1500,"mode":"fight","name":"GUARDAS E ESCOLTAS","hint":"LASER + SUPERFORCA","roles":["ram_guard","drone","ground","ram_guard","interceptor"],"layout":"low","variant":0},
	{"sector":6,"width":2000,"mode":"fight","name":"DUPLA TRAVA","hint":"LASER + SUPERFORCA SOB PRESSAO","roles":["ram_guard","interceptor","ground","ram_guard","drone","ground","ram_guard"],"layout":"cargo","variant":0},
	{"sector":7,"width":1700,"mode":"fight","name":"INTERCEPTORES","hint":"COMBINE RAIO E DASH","roles":["kinetic","armored","interceptor","drone","ground","interceptor","kinetic","drone"],"layout":"stagger","variant":0},
	{"sector":7,"width":1800,"mode":"fight","name":"DEFESA CRUZADA","hint":"VARIE OS PODERES","roles":["magnetic","ground","armored","ram_guard","drone","interceptor","kinetic","ground","magnetic"],"layout":"stagger","variant":0},
	{"sector":7,"width":2150,"mode":"fight","name":"CERCO","hint":"TODAS AS HABILIDADES","roles":["magnetic","armored","kinetic","ground","interceptor","physical","drone","ram_guard","kinetic","ground"],"layout":"cargo","variant":0},
	{"sector":8,"width":2000,"mode":"puzzle","name":"MISSEIS E RELES","hint":"DESTRUA OS RELES","roles":[],"layout":"","variant":0},
	{"sector":8,"width":2450,"mode":"puzzle","name":"BATERIA DE MISSEIS","hint":"DESTRUA OS TRES RELES","roles":[],"layout":"","variant":1},
	{"sector":9,"width":2350,"mode":"boss","name":"COLOSSO","hint":"DESTRUA AS QUATRO DEFESAS","roles":[],"layout":"","variant":0},
	{"sector":10,"width":1200,"mode":"exit","name":"SAIDA","hint":"ALCANCE A SAIDA","roles":[],"layout":"","variant":0}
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
	relay_rooms.clear()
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
	# Continuous roof and floor prevent bypassing room gates vertically.
	structure(Rect2(0,0,x,HALL_TOP))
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
	if index==0 or ROOMS[index-1].sector!=ROOMS[index].sector: health=HEALTH_MAX
	relays.clear()
	stage=1
	var mode: String=ROOMS[room].mode
	match mode:
		"precision": stage=2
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
	if int(ROOMS[room].sector) in [5,6]:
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
	if ROOMS[room].mode=="puzzle": return "SETOR %02d/11 | RELES %d/%d" % [sector,relays_remaining(),relays.size()]
	if ROOMS[room].mode in ["precision","exit","free"]: return "SETOR %02d/11 | SIGA A SETA" % sector
	return "SETOR %02d/11 | RESTAM %d" % [sector,remaining(stage)]

func precision_gaps() -> Array[Vector2]:
	var gaps: Array[Vector2]=[Vector2(440,1940),Vector2(1000,1640)]
	if int(ROOMS[room].variant)==1: gaps.append(Vector2(1580,1930))
	return gaps

func precision_hazards() -> Array[Rect2]:
	var result: Array[Rect2]=[]
	if ROOMS[room].mode=="precision":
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
	if mode=="precision":
		for point in precision_waypoints():
			if point.x>pos.x+20.0: return point
	if mode=="puzzle":
		for id in relays:
			if walls[id].alive: return walls[id].rect.get_center()
		return Vector2(room_end(room)-GATE_W*0.5,TRAVEL_Y)
	if mode=="boss":
		var boss=boss_actor()
		if boss!=null:
			if boss.boss_layer==2 and not sf.holding(): return boss_supply_rect().get_center()
			return boss.pos
	var target: Vector2=Vector2(room_end(room)-100.0,TRAVEL_Y)
	var nearest: float=INF
	for e in enemies:
		if not e.alive: continue
		var distance: float=pos.distance_squared_to(e.pos)
		if distance<nearest:
			nearest=distance
			target=e.pos
	return target

func objective_hint() -> String:
	if room_done: return "SIGA A SETA VERDE"
	if idle_progress<7.0: return ""
	var mode: String=ROOMS[room].mode
	if mode=="precision": return "SOLTE O DASH; AJUSTE O VOO"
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
	draw_colored_polygon(PackedVector2Array([marker+Vector2(-30,-22),marker+Vector2(8,-22),marker+Vector2(8,-36),marker+Vector2(42,0),marker+Vector2(8,36),marker+Vector2(8,22),marker+Vector2(-30,22)]),c)
	draw_string(ThemeDB.fallback_font,marker+Vector2(-125,-55),"SAIDA" if room_done else str(ROOMS[room].name),HORIZONTAL_ALIGNMENT_LEFT,-1,17,c)
	if ROOMS[room].mode=="precision" and not room_done:
		for p in precision_waypoints(): draw_arc(p,23.0,0.0,TAU,24,Color("75d9a6"),2.0)
	draw_set_transform(Vector2.ZERO)
