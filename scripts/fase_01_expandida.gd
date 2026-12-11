extends "res://scripts/fase_01.gd"

# Greybox: sequential rooms, not timed waves. Geometry is separate from visual art.
# Each room belongs to one of the 11 authored sectors. Reuse the original combat solver.
const ROOMS := [
	{"sector":0,"width":1150,"mode":"fight","name":"ENTRADA","hint":"EXPERIMENTE VOAR E ATACAR","roles":["drone","ground","drone"],"layout":"","variant":0},
	{"sector":0,"width":1250,"mode":"scan","name":"LEITOR DE SEGURANCA","hint":"ACOMPANHE O LEITOR EM VOO","roles":[],"layout":"cargo","variant":0},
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
	{"sector":5,"width":1950,"mode":"cargo","name":"REATOR SEM ENERGIA","hint":"LEVE A CELULA AO ENCAIXE","roles":[],"layout":"","variant":0},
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
var scan_index: int = 0
var scan_charge: float = 0.0
var cargo_cells: Dictionary = {}
var cargo_respawn: float = 0.0
var rejection: Dictionary = {}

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
		"precision","scan": stage=2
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
	save_checkpoint()
	announce(str(ROOMS[room].name))

func save_checkpoint() -> void:
	super.save_checkpoint()
	checkpoint["room"]=room
	checkpoint["room_done"]=room_done
	checkpoint["room_started_at"]=room_started_at
	checkpoint["scan_index"]=scan_index

func restore_checkpoint() -> void:
	if checkpoint.is_empty():
		reset()
		return
	room=int(checkpoint.get("room",0))
	room_done=bool(checkpoint.get("room_done",false))
	room_started_at=float(checkpoint.get("room_started_at",level_seconds))
	scan_index=int(checkpoint.get("scan_index",0))
	scan_charge=0.0
	cargo_respawn=0.0
	rejection.clear()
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
	if mode=="scan": return "ACOMPANHE O ANEL DO LEITOR"
	if mode=="cargo": return "ENCAIXE A CELULA" if held_wall==cargo_cells.get(room,-2) else "AGARRE A CELULA DE ENERGIA"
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
	if ROOMS[room].mode=="scan": return "SETOR %02d/11 | LEITOR %d/2" % [sector,scan_index+1]
	if ROOMS[room].mode=="cargo": return "SETOR %02d/11 | REATOR" % sector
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
	if mode=="scan": return scan_center()
	if mode=="cargo":
		var id: int=int(cargo_cells[room])
		return cargo_socket() if held_wall==id else walls[id].rect.get_center()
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
	if mode=="scan": return "ACOMPANHE O ANEL COM O VOO LENTO"
	if mode=="cargo": return "LEVE A CELULA PELO VAO ATE O REATOR"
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
	if not room_done and ROOMS[room].mode=="scan": draw_scan()
	if ROOMS[room].mode=="cargo": draw_cargo()
	if ROOMS[room].mode=="precision" and not room_done:
		for p in precision_waypoints(): draw_arc(p,23.0,0.0,TAU,24,Color("75d9a6"),2.0)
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
	if scan_charge>=1.2:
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
	draw_arc(p,57.0,-PI*0.5,-PI*0.5+TAU*clampf(scan_charge/1.2,0,1),40,Color.WHITE,5)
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
	return super.dash_reflects(e) or e.role in ["armored","ram_guard"]

func reflect_magnetic(e,direction: Vector2,safe_pos: Vector2) -> void:
	super.reflect_magnetic(e,direction,safe_pos)
	mark_rejection(e,"dash")

func hurt(e,amount: float,impulse: Vector2=Vector2.ZERO,from_laser: bool=false,source: String="generic") -> void:
	var channel: String="laser" if from_laser else source
	if e.alive and amount>0.0 and not combat_accepts(e,channel) and not (e.role=="ram_guard" and e.seal_hp>0.0 and channel=="laser"):
		mark_rejection(e,channel)
		return
	super.hurt(e,amount,impulse,from_laser,source)

func electric_apply(e,amount: float,dt: float) -> void:
	if not combat_accepts(e,"electric"): mark_rejection(e,"electric")
	super.electric_apply(e,amount,dt)

# Keep readable windups. Later interceptors carry a real missile instead of
# harmless energy shots during dash; the projectile remains dodgeable/laser-interceptable.
func enemy_profile(e) -> Dictionary:
	var profile: Dictionary=super.enemy_profile(e)
	if room_starts.size()==ROOMS.size() and int(ROOMS[room].sector)>=7 and e.kind==3 and e.role=="interceptor":
		profile=profile.duplicate()
		profile.windup=0.80
		profile.recovery=1.6
	return profile

func enemy_fire_profile(e,profile: Dictionary) -> void:
	if int(ROOMS[room].sector)>=7 and e.kind==3 and e.role=="interceptor":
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
			if int(ROOMS[room].sector)>=7:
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
			draw_arc(p,r+4,0,TAU,64,Color("83ecf4"),7)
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
			draw_rect(Rect2(p-Vector2(26,22),Vector2(52,44)),Color("e8b46c"))
		3:
			draw_circle(p,73,dark)
			draw_circle(p,48,Color("ff5444"))
			draw_circle(p,24,Color("fff0a5"))
			for side in [-1,1]: draw_line(p+Vector2(side*32,-35),p+Vector2(side*65,-70),steel.lightened(0.2),10)
	if e.attack_windup>0.0:
		var muzzle: Vector2=p+e.attack_aim*(r+5)
		if e.boss_attack_mode=="missile":
			draw_line(p,muzzle,Color("ffb25c"),12)
			draw_colored_polygon(PackedVector2Array([muzzle+e.attack_aim*18,muzzle-e.attack_aim*12+e.attack_aim.orthogonal()*10,muzzle-e.attack_aim*12-e.attack_aim.orthogonal()*10]),Color("fff1c6"))
		elif e.boss_attack_mode=="spread":
			for angle in [-0.30,-0.15,0.0,0.15,0.30]:
				draw_line(muzzle,muzzle+e.attack_aim.rotated(angle)*220,Color(1.0,0.35,0.2,0.65),3)
		else:
			draw_line(p+Vector2(-65,-145),p+Vector2(65,-145),Color("ffebbd"),12)
		draw_circle(muzzle,12+6*absf(sin(time*22)),Color("fff0bc"))
	if time-float(rejection.get(e.get_instance_id(),-100.0))<0.24:
		draw_arc(p,r+12,0,TAU,48,Color("ebf0fa"),5)
	var c: Color=[Color("83ecf4"),Color("8be5ff"),Color("e8b46c"),Color("ff6855")][clampi(e.boss_layer,0,3)]
	draw_rect(Rect2(p+Vector2(-130,-212),Vector2(260,9)),dark)
	draw_rect(Rect2(p+Vector2(-130,-212),Vector2(260*clampf(e.boss_layer_hp/float(BOSS_LAYERS[clampi(e.boss_layer,0,3)]),0,1),9)),c)
	for i in range(4):
		draw_rect(Rect2(p+Vector2(-67+i*36,-230),Vector2(28,8)),Color("525d65") if i<e.boss_layer else (c if i==e.boss_layer else Color("a7b1b8")))

