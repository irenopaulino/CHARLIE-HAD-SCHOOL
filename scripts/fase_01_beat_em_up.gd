extends "res://scripts/runtime/world_runtime.gd"
# CHARLIE KILLING ROBOTS — Phase 01: city. All ten rooms share the approved power runtime.
const LENGTH: float=15900.0
const FLOOR_Y: float=880.0
const HEIGHT: float=1120.0
const BOUNDS=[0,1700,3450,4950,6800,8500,10000,11650,13150,14350,15900]
const CEILINGS=[550.0,360.0,430.0,360.0,270.0,420.0,380.0,420.0,310.0,250.0]
const NAMES=["RUA DE CASA","AVENIDA","SUBESTACAO","TERMINAL DE ONIBUS","CENTRO","OBRAS PUBLICAS","GARAGEM","PORTAO DE SEGURANCA","PRACA","COLOSSO"]
const TYPES=["combat","combat","puzzle","mixed","combat","puzzle","combat","mixed","combat","boss"]
const WAVE_COUNTS=[1,2,0,2,2,0,2,1,2,1]
const CLUES={0:"ROBO: ALVO IDENTIFICADO. BIOLOGIA NAO HUMANA.",3:"CHARLIE: TODOS ELES TRAZEM O MESMO EMBLEMA.",6:"CHARLIE: ESSES ROBOS NAO SAO DAQUI.",9:"CHARLIE: PRECISO SAIR DA CIDADE."}
const HOME_LEFT: float=785.0
const HOME_RIGHT: float=1005.0
const HOME_HEIGHT: float=104.0
const Camera=preload("res://scripts/runtime/flight_camera.gd")
const Art=preload("res://scripts/runtime/parallax_art.gd")
const AuthoredEnvironment=preload("res://scripts/runtime/authored_environment.gd")
const CityEnvironment=preload("res://scripts/runtime/city_environment.gd")
var flight_camera=Camera.new()
var parallax_art=Art.new()
var environment=AuthoredEnvironment.new()
var city=CityEnvironment.new()
var rig_height: float=44.0
var product_ready: bool=false
var act: int=0
var cleared: bool=false
var encounter_started: bool=false
var wave_index: int=0
var wave_delay: float=0.0
var puzzle_solved: bool=false
var grid_on: Array[bool]=[true,true,true,true]
var valves: Array[bool]=[true,false,false]
var water_levels: Array[float]=[0.90,0.40]
var relay_on: Array[bool]=[true,false,true]
var switch_contact: int=-1
var hazard_wait: float=0.0
var completed_missions: Dictionary={}
var story_clues: Dictionary={}
var room_state: Dictionary={}
var zoom_blend: float=0.82

func zone(x: float) -> int:
	for i in range(NAMES.size()):
		if x<float(BOUNDS[i+1]): return i
	return NAMES.size()-1

func room_left(i: int) -> float: return float(BOUNDS[i])
func room_right(i: int) -> float: return float(BOUNDS[i+1])
func room_center(i: int) -> float: return (room_left(i)+room_right(i))*0.5
func ceiling_at(i: int) -> float: return float(CEILINGS[i])
func home_ground() -> float: return FLOOR_Y
func solid_ground_at(_x: float) -> float: return FLOOR_Y
func flight_y(x: float) -> float: return (FLOOR_Y+ceiling_at(zone(x)))*0.5
func point(x: float) -> Vector2: return Vector2(x,flight_y(x))

func prop(id: String,r: Rect2,material: int=1,movable: bool=false) -> int:
	add_wall(r,material,movable)
	walls[-1]["uid"]=id
	return walls.size()-1

func fixed_prop(id: String,r: Rect2) -> int:
	var index: int=prop(id,r,2)
	walls[index].fixed=true
	return index

func named_index(id: String) -> int:
	for i in range(walls.size()):
		if str(walls[i].get("uid",""))==id: return i
	return -1

func alive_prop(id: String) -> bool:
	var i: int=named_index(id)
	return i>=0 and bool(walls[i].alive)

func urban(id: String,kind: String,r: Rect2,material: int=1,movable: bool=true,paint: String="74625a",load_t: float=0.0) -> int:
	var i: int=prop(id,r,material,movable)
	walls[i]["urban"]=kind
	walls[i]["paint"]=paint
	walls[i]["load_t"]=load_t
	if not movable: walls[i].fixed=true
	return i

func car(i: int,dx: float,id: String,paint: String="74625a",ground: float=FLOOR_Y) -> void:
	urban(id,"car",Rect2(room_left(i)+dx,ground-52,148,52),1,true,paint,2.0)

func bus(i: int,dx: float,id: String,ground: float=FLOOR_Y) -> void:
	urban(id,"bus",Rect2(room_left(i)+dx,ground-86,282,86),2,true,"726e54",6.0)

func bin_prop(i: int,dx: float,id: String,ground: float=FLOOR_Y) -> void:
	urban(id,"dumpster",Rect2(room_left(i)+dx,ground-45,72,45),1,true,"586b57",1.0)

func beam(i: int,dx: float,y: float,w: float,h: float,id: String) -> void:
	urban(id,"beam",Rect2(room_left(i)+dx,y,w,h),2,false)

func switch_id(i: int,j: int) -> String:
	return "%s_%d"%[{2:"grid",5:"valve",7:"relay"}.get(i,"switch"),j]

func switch_count(i: int) -> int: return 4 if i==2 else 3

func puzzle_point(i: int,j: int) -> Vector2:
	var spacing: float=180.0
	var count: int=switch_count(i)
	return Vector2(room_center(i)+(float(j)-float(count-1)*0.5)*spacing,730.0-float(j%2)*108.0)

func switch_lit(id: String) -> bool:
	var bits: PackedStringArray=id.split("_")
	if bits.size()!=2 or not bits[1].is_valid_int(): return false
	var j: int=int(bits[1])
	match bits[0]:
		"grid": return j>=0 and j<grid_on.size() and grid_on[j]
		"valve": return j>=0 and j<valves.size() and valves[j]
		"relay": return j>=0 and j<relay_on.size() and relay_on[j]
	return false

func reset() -> void:
	product_ready=false
	super.reset()
	world_size=Vector2(LENGTH,HEIGHT)
	world_floor=FLOOR_Y
	act=0
	stage=1
	cleared=false
	encounter_started=false
	wave_index=0
	wave_delay=0.0
	puzzle_solved=false
	grid_on.assign([true,true,true,true])
	valves.assign([true,false,false])
	water_levels.assign([0.90,0.40])
	relay_on.assign([true,false,true])
	switch_contact=-1
	hazard_wait=0.0
	completed_missions.clear()
	story_clues.clear()
	room_state.clear()
	zoom_blend=0.82
	flight_camera.gameplay_profile=true
	flight_camera.rest_ground=0.80
	flight_camera.reset()
	for i in range(NAMES.size()):
		var x: float=room_left(i)
		fixed_prop("ceiling_%d"%i,Rect2(x,0,room_right(i)-x,ceiling_at(i)))
		fixed_prop("floor_%d"%i,Rect2(x,FLOOR_Y,room_right(i)-x,HEIGHT-FLOOR_Y))
		if i<NAMES.size()-1: gate("front_%d"%i,Rect2(room_right(i)-12,0,24,FLOOR_Y),true)
		if i>0: gate("rear_%d"%i,Rect2(x-12,0,24,FLOOR_Y),false)
	var y: float=home_ground()
	fixed_prop("home_roof",Rect2(HOME_LEFT,y-HOME_HEIGHT-10,HOME_RIGHT-HOME_LEFT+10,10))
	fixed_prop("home_left",Rect2(HOME_LEFT,y-HOME_HEIGHT,10,HOME_HEIGHT))
	fixed_prop("home_window_top",Rect2(HOME_RIGHT,y-HOME_HEIGHT,10,16))
	fixed_prop("home_window_sill",Rect2(HOME_RIGHT,y-40,10,40))
	prop("home_bed",Rect2(802,y-20,62,20),1,true)
	prop("home_desk",Rect2(925,y-27,43,27),1,true)
	# Street furnishings, vehicles and architecture are collision geometry, not decoration.
	car(0,1380,"car_home")
	bin_prop(0,1545,"bin_home")
	car(1,480,"car_avenue_a","556b70")
	bus(1,900,"bus_avenue")
	bin_prop(1,1400,"bin_avenue")
	urban("hydrant_avenue","hydrant",Rect2(room_left(1)+300,843,24,37),1,true,"8e4144",0.2)
	beam(1,660,646,170,23,"avenue_awning")
	# Substation: the grid powers an actual service gate and essential street equipment.
	beam(2,300,785,120,95,"substation_transformer")
	beam(2,1070,810,150,70,"substation_cabinet")
	# Bus terminal: three real objects on the load plate.
	var plate: Rect2=scale_plate()
	urban("terminal_scale","platform",plate,2,false)
	bus(3,room_center(3)-room_left(3)-300,"bus_scale",plate.position.y)
	car(3,room_center(3)-room_left(3)+5,"car_scale","675b73",plate.position.y)
	bin_prop(3,room_center(3)-room_left(3)+195,"bin_scale",plate.position.y)
	beam(3,330,608,290,24,"terminal_canopy")
	beam(3,1360,685,100,195,"terminal_column")
	# Center: high and low alternatives; traffic can be thrown or used as cover.
	car(4,280,"car_center_a","7a5554")
	car(4,1050,"car_center_b","4a606d")
	bin_prop(4,1400,"bin_center")
	beam(4,550,610,320,24,"center_balcony")
	beam(4,1180,ceiling_at(4),80,315,"center_sign_support")
	# Works: local water network, valves and exposed energized ground.
	beam(5,270,780,130,100,"works_pump")
	beam(5,1100,804,95,76,"works_drain")
	bin_prop(5,1300,"bin_works")
	# Parking garage: ramps, pillars and cover create tight flying lanes.
	beam(6,340,ceiling_at(6),105,300,"garage_overhang")
	beam(6,740,748,125,132,"garage_ramp")
	beam(6,1060,630,300,24,"garage_deck")
	car(6,500,"car_garage_a","526b63")
	car(6,1380,"car_garage_b","695e57")
	bin_prop(6,920,"bin_garage")
	# Security gate: linked circuit plus defenders.
	beam(7,200,770,120,110,"security_housing")
	bin_prop(7,1220,"bin_security")
	# Public square and final urban arena.
	car(8,320,"car_square","665e71")
	bus(8,730,"bus_square")
	beam(8,580,648,120,22,"square_shelter")
	bin_prop(9,185,"bin_boss")
	car(9,1190,"car_boss","745d51")
	for i in [2,5,7]:
		for j in range(switch_count(i)):
			var q: Vector2=puzzle_point(i,j)
			urban(switch_id(i,j),"valve" if i==5 else "switch",Rect2(q+Vector2(-24,-49),Vector2(48,30)),2,false)
	pos=Vector2(950,y-64)
	rig_height=maxf(1.0,charlie_visual.standing_bounds().size.y)
	parallax_art.warm(0)
	parallax_art.warm(1)
	product_ready=true
	update_camera(0.0)
	announce("FASE 01 | CIDADE")
	save_checkpoint()

func enter_room(i: int) -> void:
	act=i
	stage=5 if i==9 else 1
	cleared=false
	encounter_started=false
	wave_index=0
	wave_delay=0.0
	puzzle_solved=false
	switch_contact=-1
	hazard_wait=0.0
	bullets.clear()
	set_gate("rear_%d"%i,true)
	announce(NAMES[i])
	if TYPES[i] in ["combat","mixed"]: start_wave(i,0)
	elif TYPES[i]=="boss": start_boss()
	save_checkpoint()

func arena_rect(i: int) -> Rect2:
	var left: float=1050.0 if i==0 else room_left(i)+35.0
	return Rect2(left,ceiling_at(i)+22,room_right(i)-left-35,FLOOR_Y-ceiling_at(i)-44)

func start_wave(i: int,index: int) -> void:
	encounter_started=true
	wave_index=index
	wave_delay=0.0
	var kinds: Array=[]
	var armor: int=-1
	match i:
		0: kinds=[0,3]
		1: kinds=[0,0,3,1] if index==0 else [3,3,2,0,1]
		3: kinds=[1,3,0,2] if index==0 else [3,3,2,1]
		4:
			kinds=[3,0,3,1,2] if index==0 else [2,3,3,0,1]
			if index==1: armor=0
		6: kinds=[1,1,2,0] if index==0 else [3,3,2,0,1]
		7: kinds=[3,1,2,3]
		8:
			kinds=[0,3,3,2,1] if index==0 else [2,2,3,0,3,1]
			if index==1: armor=0
	var area: Rect2=arena_rect(i)
	var left: float=clampf(pos.x-90.0,area.position.x,maxf(area.position.x,area.end.x-680.0))
	var local:=Rect2(left,area.position.y,minf(880.0,area.end.x-left),area.size.y)
	var first: int=enemies.size()
	spawn_group(kinds,local,i,armor)
	for k in range(first,enemies.size()): enemies[k].region=area
	announce("ROBOS | "+NAMES[i])

func active_enemies() -> int: return remaining(act)

func combat_done() -> bool:
	if TYPES[act]=="puzzle": return true
	return encounter_started and wave_index>=WAVE_COUNTS[act]-1 and active_enemies()==0

func try_open_route() -> void:
	if cleared: return
	if TYPES[act] in ["combat","mixed","boss"] and not combat_done(): return
	if TYPES[act] in ["puzzle","mixed"] and not puzzle_solved: return
	cleared=true
	completed_missions[act]=true
	bullets.clear()
	if act<NAMES.size()-1:
		set_gate("front_%d"%act,false)
		if act>0: set_gate("rear_%d"%act,false)
		announce("PASSAGEM LIBERADA")
		if CLUES.has(act):
			story_clues[act]=CLUES[act]
			announce(str(CLUES[act]))
			notice_time=5.0
	else:
		story_clues[act]=CLUES[act]
		finished=true
		announce("FASE CONCLUIDA")
	save_checkpoint()

func grid_load() -> int:
	var total: int=0
	for j in range(4):
		if grid_on[j]: total+=[2,3,3,2][j]
	return total

func scale_plate() -> Rect2:
	return Rect2(room_center(3)-330,FLOOR_Y-16,660,16)

func scale_load() -> float:
	var plate: Rect2=scale_plate()
	var load_t: float=0.0
	for w in walls:
		if not w.alive or not w.movable: continue
		var r: Rect2=w.rect
		if r.end.x>plate.position.x and r.position.x<plate.end.x and absf(r.end.y-plate.position.y)<14.0 and not w.flying:
			load_t+=float(w.get("load_t",0.0))
	return load_t

func contact_switch() -> int:
	if act not in [2,5,7]: return -1
	for j in range(switch_count(act)):
		if pos.distance_to(puzzle_point(act,j))<22.0: return j
	return -1

func update_puzzle(dt: float) -> void:
	if puzzle_solved: return
	var touch: int=contact_switch()
	if touch>=0 and touch!=switch_contact:
		match act:
			2: grid_on[touch]=not grid_on[touch]
			5: valves[touch]=not valves[touch]
			7:
				for j in range(maxi(0,touch-1),mini(2,touch+1)+1):
					relay_on[j]=not relay_on[j]
		sound(zap_sound,-15.0,1.1)
	switch_contact=touch
	match act:
		2:
			puzzle_solved=grid_on[0] and grid_on[1] and grid_load()<=7
		3:
			puzzle_solved=scale_load()<=4.0
		5:
			if valves[0]: water_levels[0]=minf(1.0,water_levels[0]+dt*0.20)
			if valves[1]:
				var flow: float=minf(water_levels[0],minf(1.0-water_levels[1],dt*0.26))
				water_levels[0]-=flow
				water_levels[1]+=flow
			if valves[2]: water_levels[1]=maxf(0.0,water_levels[1]-dt*0.36)
			puzzle_solved=not valves[0] and valves[1] and valves[2] and water_levels[0]<=0.08 and water_levels[1]<=0.08
		7:
			puzzle_solved=relay_on.count(true)==3
	if puzzle_solved:
		sound(zap_sound,-12.0,0.85)
		announce("MECANISMO LIBERADO")

func boss_zone() -> Rect2: return arena_rect(9)
func boss_spawn_position() -> Vector2: return Vector2(room_center(9)+180,610)
func boss_supply_rect() -> Rect2: return Rect2(room_left(9)+180,800,72,45)
func start_boss() -> void:
	encounter_started=true
	stage=5
	wave=1
	var e=Alvo.new(boss_spawn_position(),2)
	e.role="colossus"
	e.region=boss_zone()
	e.encounter=9
	e.radius=150.0
	e.mass=32.0
	e.hp=BOSS_HP
	e.max_hp=BOSS_HP
	e.boss_layer=0
	e.boss_layer_hp=BOSS_LAYERS[0]
	e.attack=1.4
	enemies.append(e)
	spawn_group([0,3],boss_zone(),9)
	announce("COLOSSO | DESTRUA A BLINDAGEM")

func traversal_hazards() -> Array[Rect2]:
	var result: Array[Rect2]=[]
	if act==5 and not puzzle_solved and water_levels[0]+water_levels[1]>0.30:
		result.append(Rect2(room_left(5)+480,852,510,28))
	return result

func update_traversal(dt: float) -> void:
	hazard_wait=maxf(0.0,hazard_wait-dt)
	if hazard_wait>0.0: return
	for hazard in traversal_hazards():
		var r: Rect2=hazard.grow(PLAYER_R*0.65)
		var delta: Vector2=pos-player_before_tick
		var hit: bool=r.has_point(pos) or r.has_point(player_before_tick)
		if not hit and absf(delta.x)>0.01:
			for edge in [r.position.x,r.end.x]:
				var t: float=(float(edge)-player_before_tick.x)/delta.x
				if t>=0.0 and t<=1.0:
					var y: float=lerpf(player_before_tick.y,pos.y,t)
					if y>=r.position.y and y<=r.end.y: hit=true
		if hit:
			damage_player(9.0,"hazard",hazard.get_center(),pos)
			hazard_wait=0.65
			break

func advance_stage(dt: float) -> void:
	if not product_ready or finished: return
	if cleared:
		if act<NAMES.size()-1 and pos.x>=room_right(act)+42.0: enter_room(act+1)
		return
	update_traversal(dt)
	if act==0 and not encounter_started:
		if pos.x>HOME_RIGHT+85.0: start_wave(0,0)
		else: return
	if TYPES[act] in ["puzzle","mixed"]: update_puzzle(dt)
	if TYPES[act] in ["combat","mixed"] and encounter_started and active_enemies()==0 and wave_index<WAVE_COUNTS[act]-1:
		wave_delay+=dt
		if wave_delay>=0.85: start_wave(act,wave_index+1)
	try_open_route()

func save_checkpoint() -> void:
	if not product_ready: return
	super.save_checkpoint()
	room_state={"act":act,"cleared":cleared,"started":encounter_started,"wave":wave_index,"delay":wave_delay,"puzzle":puzzle_solved,"grid":grid_on.duplicate(),"valves":valves.duplicate(),"water":water_levels.duplicate(),"relays":relay_on.duplicate(),"contact":switch_contact,"hazard":hazard_wait,"missions":completed_missions.duplicate(),"clues":story_clues.duplicate()}

func restore_checkpoint() -> void:
	super.restore_checkpoint()
	if room_state.is_empty(): return
	act=int(room_state.act)
	cleared=bool(room_state.cleared)
	encounter_started=bool(room_state.started)
	wave_index=int(room_state.wave)
	wave_delay=float(room_state.delay)
	puzzle_solved=bool(room_state.puzzle)
	grid_on.assign(room_state.grid)
	valves.assign(room_state.valves)
	water_levels.assign(room_state.water)
	relay_on.assign(room_state.relays)
	switch_contact=int(room_state.contact)
	hazard_wait=float(room_state.hazard)
	completed_missions=room_state.missions.duplicate()
	story_clues=room_state.clues.duplicate()
	flight_camera.reset()
	update_camera(0.0)

func local_floor() -> float:
	var ground: float=FLOOR_Y
	for w in walls:
		if w.alive and not w.flying and w.rect.size.x>=36.0 and pos.x>=w.rect.position.x-PLAYER_R and pos.x<=w.rect.end.x+PLAYER_R and w.rect.position.y>=pos.y:
			ground=minf(ground,w.rect.position.y)
	return ground

func campaign_zoom() -> float:
	return flight_camera.zoom(screen_size(),rig_height,presentation_zoom)*zoom_blend

func presentation_visible_size() -> Vector2: return screen_size()/campaign_zoom()
func presentation_origin() -> Vector2: return flight_camera.fit(cam,pos,presentation_visible_size(),world_size)
func presentation_attack_visible(at: Vector2) -> bool: return Rect2(presentation_origin(),presentation_visible_size()).grow(-8).has_point(at)
func sd_draw_scale() -> float:
	if sd_state==2: return sd_zoom
	return lerpf(campaign_zoom(),sd_zoom,sd_mix)
func articulated_power_origins() -> bool: return true
func _physics_process(dt: float) -> void:
	city.prepare(self)
	super._physics_process(dt)

func presentation_particle_ratio() -> float:
	return 0.55 if touch_mode else super.presentation_particle_ratio()

func update_camera(dt: float) -> void:
	var moving_fast: bool=boost or sd_state in [1,3]
	var target_zoom: float=0.68 if act==9 else (0.74 if moving_fast else 0.82)
	zoom_blend=lerpf(zoom_blend,target_zoom,1.0-exp(-dt*3.5))
	var threat:=Vector2.ZERO
	var weight: float=0.0
	var view: Vector2=presentation_visible_size()
	for e in enemies:
		if not e.alive or e.encounter!=act: continue
		var offset: Vector2=e.pos-pos
		if absf(offset.x)>view.x*0.8 or absf(offset.y)>view.y*0.8: continue
		var w: float=1.0/maxf(60.0,offset.length())
		threat+=offset*w
		weight+=w
	if weight>0.0: threat/=weight
	cam=flight_camera.tick(dt,pos,vel,hover_input,visual_flight_side(),view,world_size,local_floor(),rig_height,hover_speed,moving_fast,threat)
	shake=move_toward(shake,0.0,dt*72.0)
	camera_kick*=exp(-dt*20.0)
	shake_offset=(camera_kick+Vector2(sin(time*89.0),cos(time*113.0))*shake*0.35).limit_length(8.0)*camera_fx_scale

func player_visual_ground_offset(bounds: Rect2) -> Vector2:
	var blend: float=1.0-smoothstep(PLAYER_R+2.0,PLAYER_R+16.0,local_floor()-pos.y)
	return Vector2(0,(PLAYER_R-bounds.end.y)*blend)

func objective_text() -> String:
	if finished: return "FASE 01 CONCLUIDA"
	if cleared: return "AVANCE PARA A DIREITA"
	if act==0 and not encounter_started: return "SAIA PELA JANELA"
	if act==2: return "RESTABELECA A REDE ELETRICA"
	if act==5: return "DRENE A AREA ALAGADA"
	if act==3 and not puzzle_solved: return "LIBERE A BALANCA E DESTRUA OS ROBOS"
	if act==7 and not puzzle_solved: return "ATIVE A REDE E DESTRUA OS ROBOS"
	if act==9: return "DERROTE O COLOSSO"
	return "DESTRUA TODOS OS ROBOS"

func objective_detail() -> String:
	var extra: String=""
	if TYPES[act] in ["combat","mixed","boss"] and encounter_started and not cleared:
		extra=" | ROBOS %d | ONDA %d/%d"%[active_enemies(),wave_index+1,WAVE_COUNTS[act]]
	if TYPES[act] in ["puzzle","mixed"] and not cleared:
		extra+=" | "+("PUZZLE OK" if puzzle_solved else "PUZZLE PENDENTE")
	return "%s %d/10"%[NAMES[act],act+1]+extra

func objective_hint() -> String:
	if cleared or finished: return ""
	if act==2: return "7 kW | SINAL E PORTAO SAO ESSENCIAIS"
	if act==3 and not puzzle_solved: return "BALANCA: %.1f t / LIMITE 4 t"%scale_load()
	if act==5: return "ISOLE A ENTRADA, ESVAZIE OS DOIS TANQUES"
	if act==7 and not puzzle_solved: return "CADA RELE INVERTE A SI E OS VIZINHOS"
	if act==9:
		var boss=boss_actor()
		if boss!=null: return ["BLINDAGEM EXTERNA","PLACA INTERNA","DEFESA DO NUCLEO","NUCLEO EXPOSTO"][clampi(boss.boss_layer,0,3)]
	return ""

func objective_target() -> Vector2:
	if act==0 and not encounter_started: return Vector2(HOME_RIGHT+55,FLOOR_Y-64)
	if cleared and act<NAMES.size()-1: return Vector2(room_right(act)+50,765)
	return Vector2(-1,-1)

func map_region() -> Rect2: return Rect2(room_left(act),ceiling_at(act),room_right(act)-room_left(act),FLOOR_Y-ceiling_at(act))
func exit_marker() -> Vector2: return Vector2(LENGTH-100,765)
func show_movable_debug_mark(_w: Dictionary) -> bool: return false

func draw_environment_wall(w: Dictionary,visible: Rect2) -> bool:
	if city.surface(self,w,visible): return true
	environment.draw_surface(self,parallax_art,w,visible,0)
	return true

func draw_environment_backdrop(visible: Rect2) -> void:
	city.back(self,visible)
	if visible.position.x<HOME_RIGHT and visible.end.x>HOME_LEFT:
		environment.draw_home(self,visible,home_ground(),HOME_LEFT,HOME_RIGHT,HOME_HEIGHT)
	if act==5:
		for j in range(2):
			var p:=Vector2(room_center(5)+float(j*2-1)*230.0,570)
			var r:=Rect2(p,Vector2(135,240))
			city.panel(self,r,Color("465968"))
			var h: float=water_levels[j]*(r.size.y-12)
			draw_rect(Rect2(r.position.x+6,r.end.y-6-h,r.size.x-12,h),Color("426978"))
			draw_line(Vector2(r.position.x+6,r.end.y-6-h),Vector2(r.end.x-6,r.end.y-6-h),Color("8cb2b7"),2)
			city.draw_sign(self,p+Vector2(0,-24),"TANQUE "+str(j+1),135)
	if act in [2,5,7]:
		for j in range(switch_count(act)-1):
			var a: Vector2=puzzle_point(act,j)-Vector2(0,34)
			var b: Vector2=puzzle_point(act,j+1)-Vector2(0,34)
			draw_line(a,a-Vector2(0,85),Color("28343d"),7)
			draw_line(a-Vector2(0,85),Vector2(b.x,a.y-85),Color("596e78"),5)
			draw_line(Vector2(b.x,a.y-85),b,Color("28343d"),7)

func draw_environment_foreground() -> void:
	# No foreground overlay that obscures the small player or hides collision.
	pass

func draw_enemy(e) -> void:
	if e.role=="colossus" or e.role in ["armored","kinetic","magnetic","ram_guard"]:
		super.draw_enemy(e)
	else:
		environment.draw_robot(self,e)
		if e.alive:
			draw_arc(e.pos,5.0,0.0,TAU,12,Color("b48d6c"),1.2)
			draw_line(e.pos-Vector2(3,0),e.pos+Vector2(3,0),Color("b48d6c"),1.0)

func _draw() -> void:
	super._draw()
	if not product_ready: return
	draw_set_transform(sd_draw_offset(),0.0,Vector2.ONE*sd_draw_scale())
	if act in [2,5,7]:
		var labels: Array={2:["SINAL 2","PORTAO 3","BOMBA 3","LUZES 2"],5:["ENTRADA","TRANSFERENCIA","DRENO"],7:["A","B","C"]}[act]
		for j in range(switch_count(act)):
			var q: Vector2=puzzle_point(act,j)
			var lit: bool=switch_lit(switch_id(act,j))
			var hue: Color=Color("a9d7a0") if lit else Color("d16d58")
			city.draw_sign(self,q+Vector2(-54,-73),str(labels[j]),108)
			draw_arc(q,14.0,0,TAU,20,hue,1.5)
			draw_string(ThemeDB.fallback_font,q+Vector2(-18,27),"ON" if lit else "OFF",HORIZONTAL_ALIGNMENT_LEFT,-1,12,hue)
	if act==2:
		city.draw_sign(self,Vector2(room_center(2)-66,510),"REDE %d / 7 kW"%grid_load(),132)
	elif act==3:
		var p: Vector2=scale_plate().get_center()
		city.draw_sign(self,p+Vector2(-85,-155),"PESO %.1f / 4 t"%scale_load(),170)
		draw_line(p-Vector2(330,7),p+Vector2(330,-7),Color("a9d7a0") if puzzle_solved else Color("d16d58"),3)
	for hazard in traversal_hazards():
		draw_rect(hazard,Color("31505d"))
		draw_line(hazard.position,Vector2(hazard.end.x,hazard.position.y),Color("8db6bf"),2)
		for j in range(0,int(hazard.size.x),40):
			var q: Vector2=hazard.position+Vector2(j+12,8)
			draw_line(q,q+Vector2(8,12),Color(0.89,0.71,0.35,0.55+sin(time*13+j)*0.35),2)
	draw_set_transform(Vector2.ZERO)
