extends "res://scripts/runtime/world_runtime.gd"
# A INOCENCIA — direct beat 'em up route. No tracking, open world, or fetch chain.
# Existing player power engine, physics, AI, controls and art stay shared.
const LENGTH: float=15400.0
const FLOOR_Y: float=880.0
const HEIGHT: float=1120.0
const BOUNDS=[0,1800,4000,5750,7950,9950,12150,13900,15400]
const CEILINGS=[560.0,410.0,320.0,480.0,460.0,390.0,430.0,290.0]
const WEIGHT_VALUES=[1,2,4]
const COUNTERWEIGHT=4
const NAMES=["CASA","BAIRRO","FLORESTA","FERROVIA","FABRICA","PROFUNDEZAS","COMPLEXO","COLOSSO"]
const HOME_LEFT: float=785.0
const HOME_RIGHT: float=1005.0
const HOME_HEIGHT: float=104.0
const Camera=preload("res://scripts/runtime/flight_camera.gd")
const Art=preload("res://scripts/runtime/parallax_art.gd")
var flight_camera=Camera.new()
var parallax_art=Art.new()
const AuthoredEnvironment=preload("res://scripts/runtime/authored_environment.gd")
var environment=AuthoredEnvironment.new()
var rig_height: float=44.0
var product_ready: bool=false
var act: int=0
var cleared: bool=false
var encounter_started: bool=false
var wave_index: int=0
var wave_delay: float=0.0
var puzzle_failed: bool=false
var relay_on: Array[bool]=[true,false,true]
var relay_contact: int=-1
var hazard_wait: float=0.0
var completed_missions: Dictionary={}
var room_state: Dictionary={}
var zoom_blend: float=1.0

func zone(x: float) -> int:
	for i in range(8):
		if x<float(BOUNDS[i+1]): return i
	return 7

func room_left(i: int) -> float: return float(BOUNDS[i])
func room_right(i: int) -> float: return float(BOUNDS[i+1])
func room_center(i: int) -> float: return (room_left(i)+room_right(i))*0.5
func ceiling_at(i: int) -> float: return float(CEILINGS[i])
func home_ground() -> float: return FLOOR_Y
func solid_ground_at(_x: float) -> float: return FLOOR_Y
func flight_y(x: float) -> float: return 665.0 if zone(x)==7 else 765.0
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

func puzzle_point(i: int,j: int) -> Vector2:
	return Vector2(room_center(i)+float(j-1)*150.0,758.0)

func reset() -> void:
	product_ready=false
	super.reset()
	world_size=Vector2(LENGTH,HEIGHT)
	world_floor=FLOOR_Y
	act=0
	stage=0
	cleared=false
	encounter_started=false
	wave_index=0
	wave_delay=0.0
	puzzle_failed=false
	relay_on.assign([true,false,true])
	relay_contact=-1
	hazard_wait=0.0
	completed_missions.clear()
	room_state.clear()
	zoom_blend=1.0
	flight_camera.reset()
	for i in range(8):
		var x: float=room_left(i)
		fixed_prop("ceiling_%d"%i,Rect2(x,0,room_right(i)-x,ceiling_at(i)))
		fixed_prop("floor_%d"%i,Rect2(x,FLOOR_Y,room_right(i)-x,HEIGHT-FLOOR_Y))
		if i<7: gate("front_%d"%i,Rect2(room_right(i)-12,0,24,FLOOR_Y),true)
		if i>0: gate("rear_%d"%i,Rect2(x-12,0,24,FLOOR_Y),false)
	var y: float=home_ground()
	fixed_prop("home_roof",Rect2(HOME_LEFT,y-HOME_HEIGHT-10,HOME_RIGHT-HOME_LEFT+10,10))
	fixed_prop("home_left",Rect2(HOME_LEFT,y-HOME_HEIGHT,10,HOME_HEIGHT))
	fixed_prop("home_window_top",Rect2(HOME_RIGHT,y-HOME_HEIGHT,10,16))
	fixed_prop("home_window_sill",Rect2(HOME_RIGHT,y-40,10,40))
	prop("home_bed",Rect2(802,y-20,62,20),1,true)
	prop("home_desk",Rect2(925,y-27,43,27),1,true)
	# Cover belongs to the actual arena, not a random strip of background.
	for i in [1,3,5,6]:
		var x: float=room_center(i)
		prop("crate_%d"%i,Rect2(x-70,FLOOR_Y-52,54,52),1,true)
		prop("crate_b_%d"%i,Rect2(x+160,FLOOR_Y-38,44,38),0,true)
	# Physical geometry with alternate flight paths.
	fixed_prop("branch_bridge",Rect2(room_left(2)+380,630,250,24))
	prop("fallen_trunk",Rect2(room_left(2)+690,800,65,80),1,false)
	fixed_prop("rail_platform",Rect2(room_left(3)+430,710,285,24))
	prop("rail_barrier",Rect2(room_left(3)+780,770,55,110),2,false)
	fixed_prop("depths_overhang",Rect2(room_left(5)+340,ceiling_at(5),110,300))
	fixed_prop("depths_rise",Rect2(room_left(5)+665,730,125,150))
	fixed_prop("depths_platform",Rect2(room_left(5)+1200,650,240,24))
	# Forest: match the four-unit counterweight.
	for j in range(3):
		var q: Vector2=puzzle_point(2,j)
		var idx: int=prop("weight_%d"%j,Rect2(q-Vector2(24,24),Vector2(48,48)),2,true)
		walls[idx]["home"]=q
		walls[idx]["weight_value"]=WEIGHT_VALUES[j]
	# Factory: 6 supply, 4 production, 3 cooling, 3 lift.
	for j in range(3):
		var q: Vector2=puzzle_point(4,j)
		prop("circuit_%d"%j,Rect2(q-Vector2(23,23),Vector2(46,46)),1,true)
	# Three linked, reversible switches; no investigation or records.
	for j in range(3):
		var q: Vector2=puzzle_point(6,j)
		fixed_prop("relay_base_%d"%j,Rect2(q+Vector2(-27,32),Vector2(54,12)))
	pos=Vector2(950,y-64)
	rig_height=maxf(1.0,charlie_visual.standing_bounds().size.y)
	parallax_art.warm(0)
	parallax_art.warm(1)
	product_ready=true
	update_camera(0.0)
	announce("A INOCENCIA | SAIA PELA JANELA")
	save_checkpoint()

func enter_room(i: int) -> void:
	act=i
	stage=5 if i==7 else i
	cleared=false
	encounter_started=false
	wave_index=0
	wave_delay=0.0
	puzzle_failed=false
	relay_on.assign([true,false,true])
	relay_contact=-1
	hazard_wait=0.0
	bullets.clear()
	parallax_art.warm(i)
	announce(NAMES[i])
	save_checkpoint()

func arena_rect(i: int) -> Rect2:
	var left: float=1035.0 if i==0 else room_left(i)+35.0
	return Rect2(left,ceiling_at(i)+22,room_right(i)-left-35,FLOOR_Y-ceiling_at(i)-44)

func start_wave(i: int,index: int) -> void:
	encounter_started=true
	wave_index=index
	wave_delay=0.0
	if i>0: set_gate("rear_%d"%i,true)
	var kinds: Array=[]
	var armor: int=-1
	match i:
		0: kinds=[0,3]
		1: kinds=[0,0,3,1] if index==0 else [3,3,2,0,1]
		2: kinds=[1,3,2]
		3:
			kinds=[3,3,0,1] if index==0 else [2,3,3]
			if index==1: armor=0
		4: kinds=[3,2,0]
		5: kinds=[1,1,2,0] if index==0 else [3,3,2,0,1]
		6: kinds=[3,1,2,3]
	var area: Rect2=arena_rect(i)
	var left: float=clampf(pos.x-120.0,area.position.x,maxf(area.position.x,area.end.x-520.0))
	var local:=Rect2(left,area.position.y,minf(780.0,area.end.x-left),area.size.y)
	var first: int=enemies.size()
	spawn_group(kinds,local,i,armor)
	for k in range(first,enemies.size()): enemies[k].region=area
	announce(["DEFENDA-SE","CERCO ROBOTICO","SEGURANCA DO GUINCHO","GUARNICAO FERROVIARIA","SEGURANCA INDUSTRIAL","ATAQUE NAS PROFUNDEZAS","DEFESA DO PORTAO","COLOSSO"][i])

func active_enemies() -> int:
	return remaining(act)

func open_route() -> void:
	if cleared: return
	cleared=true
	completed_missions[act]=true
	if act<7:
		set_gate("front_%d"%act,false)
		if act>0: set_gate("rear_%d"%act,false)
		announce("PASSAGEM LIBERADA")
	else:
		finished=true
		announce("FASE CONCLUIDA")
	save_checkpoint()

func displaced(id: String) -> bool:
	var i: int=named_index(id)
	if i<0 or not walls[i].alive: return true
	var w: Dictionary=walls[i]
	return w.rect.get_center().distance_to(Vector2(w.get("home",w.rect.get_center())))>58.0

func forest_load() -> int:
	var total: int=0
	for j in range(3):
		if not displaced("weight_%d"%j): total+=WEIGHT_VALUES[j]
	return total

func update_forest() -> void:
	if puzzle_failed:
		if active_enemies()==0: open_route()
		return
	if forest_load()==COUNTERWEIGHT:
		open_route()
		return
	var available: int=0
	for j in range(3):
		if alive_prop("weight_%d"%j): available+=WEIGHT_VALUES[j]
	if available<COUNTERWEIGHT:
		puzzle_failed=true
		start_wave(2,0)
		announce("TRAVA DE EMERGENCIA ATIVADA")

func update_factory() -> void:
	var production: bool=alive_prop("circuit_0")
	var cooling: bool=alive_prop("circuit_1")
	var lift: bool=alive_prop("circuit_2")
	if not puzzle_failed and (not cooling or not lift):
		puzzle_failed=true
		start_wave(4,0)
		announce("EMERGENCIA | DERROTE A SEGURANCA")
	elif not puzzle_failed and not production and cooling and lift:
		open_route()
	if puzzle_failed and active_enemies()==0: open_route()

func update_relays() -> void:
	if encounter_started:
		if active_enemies()==0: open_route()
		return
	var touch: int=-1
	for j in range(3):
		if pos.distance_to(puzzle_point(6,j))<32.0: touch=j
	if touch>=0 and touch!=relay_contact:
		for j in range(maxi(0,touch-1),mini(2,touch+1)+1):
			relay_on[j]=not relay_on[j]
		sound(zap_sound,-15.0,1.1)
		if relay_on.count(true)==3:
			start_wave(6,0)
			announce("REDE ATIVA | DEFENDA O PORTAO")
	relay_contact=touch

func boss_zone() -> Rect2: return arena_rect(7)
func boss_spawn_position() -> Vector2: return Vector2(room_center(7)+100,620)
func boss_supply_rect() -> Rect2: return Rect2(room_left(7)+160,780,54,48)
func start_boss() -> void:
	encounter_started=true
	set_gate("rear_7",true)
	stage=5
	wave=1
	var e=Alvo.new(boss_spawn_position(),2)
	e.role="colossus"
	e.region=boss_zone()
	e.encounter=7
	e.radius=150.0
	e.mass=32.0
	e.hp=BOSS_HP
	e.max_hp=BOSS_HP
	e.boss_layer=0
	e.boss_layer_hp=BOSS_LAYERS[0]
	e.attack=1.4
	enemies.append(e)
	spawn_group([0,3],boss_zone(),7)
	prop("boss_cover",boss_supply_rect(),2,true)
	announce("COLOSSO | DESTRUA A BLINDAGEM")

func traversal_hazards() -> Array[Rect2]:
	var result: Array[Rect2]=[]
	if act==3:
		result.append(Rect2(room_left(3)+265,846,440,34))
	elif act==5:
		result.append(Rect2(room_left(5)+440,840,350,40))
		result.append(Rect2(room_left(5)+1040,840,260,40))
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
	update_traversal(dt)
	if cleared:
		if act<7 and pos.x>=room_right(act)+42.0:
			enter_room(act+1)
		return
	match act:
		0:
			if not encounter_started and pos.x>HOME_RIGHT+85.0:
				start_wave(0,0)
			if encounter_started and active_enemies()==0: open_route()
		1,3,5:
			if not encounter_started:
				var trigger: float=room_left(act)+(850.0 if act in [3,5] else 320.0)
				if pos.x>=trigger: start_wave(act,0)
			elif active_enemies()==0:
				if wave_index==0:
					wave_delay+=dt
					if wave_delay>=0.85: start_wave(act,1)
				else: open_route()
		2: update_forest()
		4: update_factory()
		6: update_relays()
		7:
			if not encounter_started:
				if pos.x>=room_left(7)+245.0: start_boss()
			elif active_enemies()==0: open_route()

func save_checkpoint() -> void:
	if not product_ready: return
	super.save_checkpoint()
	room_state={"act":act,"cleared":cleared,"started":encounter_started,"wave":wave_index,"delay":wave_delay,"failed":puzzle_failed,"relays":relay_on.duplicate(),"contact":relay_contact,"hazard_wait":hazard_wait,"missions":completed_missions.duplicate()}

func restore_checkpoint() -> void:
	super.restore_checkpoint()
	if room_state.is_empty(): return
	act=int(room_state.act)
	cleared=bool(room_state.cleared)
	encounter_started=bool(room_state.started)
	wave_index=int(room_state.wave)
	wave_delay=float(room_state.delay)
	puzzle_failed=bool(room_state.failed)
	relay_on.assign(room_state.relays)
	relay_contact=int(room_state.contact)
	hazard_wait=float(room_state.hazard_wait)
	completed_missions=room_state.missions.duplicate()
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
func update_camera(dt: float) -> void:
	zoom_blend=lerpf(zoom_blend,0.69 if act==7 else 1.0,1.0-exp(-dt*4.0))
	cam=flight_camera.tick(dt,pos,vel,hover_input,visual_flight_side(),presentation_visible_size(),world_size,local_floor(),rig_height,hover_speed,boost or sd_state in [1,3])
	shake=move_toward(shake,0.0,dt*72.0)
	camera_kick*=exp(-dt*20.0)
	shake_offset=(camera_kick+Vector2(sin(time*89.0),cos(time*113.0))*shake*0.35).limit_length(14.0)*camera_fx_scale

func player_visual_ground_offset(bounds: Rect2) -> Vector2:
	var blend: float=1.0-smoothstep(PLAYER_R+2.0,PLAYER_R+16.0,local_floor()-pos.y)
	return Vector2(0,(PLAYER_R-bounds.end.y)*blend)

func objective_text() -> String:
	if finished: return "FASE 01 CONCLUIDA"
	if cleared: return "AVANCE PARA A DIREITA"
	if act==0 and not encounter_started: return "SAIA PELA JANELA"
	if act==2 and not puzzle_failed: return "EQUILIBRE O GUINCHO"
	if act==4 and not puzzle_failed: return "DISTRIBUA A ENERGIA"
	if act==6 and not encounter_started: return "ATIVE OS TRES RELES"
	if act==7: return "DERROTE O COLOSSO"
	return ["DEFENDA SUA CASA","ROMPA O CERCO ROBOTICO","ROMPA A TRAVA DE EMERGENCIA","ATRAVESSE A FERROVIA","CONTENHA A SEGURANCA","ABRA CAMINHO NAS PROFUNDEZAS","DEFENDA O PORTAO","DERROTE O COLOSSO"][act]

func objective_detail() -> String:
	if encounter_started and not cleared: return "%s | INIMIGOS: %d"%[NAMES[act],active_enemies()]
	return "%s | ATO %d/8"%[NAMES[act],act+1]

func objective_hint() -> String:
	if cleared or finished: return ""
	if act==2 and not puzzle_failed: return "CARGAS E CONTRAPESO DEVEM TER O MESMO VALOR"
	if act==4 and not puzzle_failed: return "CAPACIDADE: 6 | FRIO E ELEVADOR SAO ESSENCIAIS"
	if act==6 and not encounter_started: return "CADA RELE INVERTE A SI MESMO E OS VIZINHOS"
	if act==3 and not encounter_started: return "TRILHO ENERGIZADO | VOE ACIMA DO CONTATO"
	if act==5 and not encounter_started: return "CONTORNE AS ESTRUTURAS E EVITE O PISO ENERGIZADO"
	if act==7 and encounter_started:
		var boss=boss_actor()
		if boss!=null:
			return ["BLINDAGEM EXTERNA","PLACA INTERNA","DEFESA DO NUCLEO","NUCLEO EXPOSTO"][clampi(boss.boss_layer,0,3)]
	return ""

func objective_target() -> Vector2:
	if act==0 and not encounter_started: return Vector2(HOME_RIGHT+55,FLOOR_Y-64)
	if cleared and act<7: return Vector2(room_right(act)+50,765)
	return Vector2(-1,-1)

func map_region() -> Rect2: return Rect2(room_left(act),ceiling_at(act),room_right(act)-room_left(act),FLOOR_Y-ceiling_at(act))
func exit_marker() -> Vector2: return Vector2(LENGTH-100,765)

func show_movable_debug_mark(_w: Dictionary) -> bool:
	return false

func draw_environment_wall(w: Dictionary,visible: Rect2) -> bool:
	environment.draw_surface(self,parallax_art,w,visible,zone(w.rect.get_center().x))
	return true

func draw_environment_backdrop(visible: Rect2) -> void:
	environment.draw_back(self,parallax_art,visible,act)
	if visible.position.x<HOME_RIGHT and visible.end.x>HOME_LEFT:
		environment.draw_home(self,visible,home_ground(),HOME_LEFT,HOME_RIGHT,HOME_HEIGHT)
	if act==2:
		var center:=Vector2(room_center(2),695)
		draw_line(center-Vector2(200,0),center+Vector2(200,0),Color("ac9d83"),7,true)
		draw_line(center,center+Vector2(0,45),Color("ac9d83"),5,true)
	if act==4:
		var source:=Vector2(room_center(4),695)
		draw_rect(Rect2(source-Vector2(35,20),Vector2(70,40)),Color("38575c"))
		draw_string(ThemeDB.fallback_font,source-Vector2(28,-5),"6 kW",HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("c3e6c9"))
		for j in range(3):
			var q: Vector2=puzzle_point(4,j)
			draw_line(source,q,Color("89c8a2") if alive_prop("circuit_%d"%j) else Color("664b4b"),3,true)

func draw_environment_foreground() -> void:
	environment.draw_front(self,parallax_art,act)

func draw_enemy(e) -> void:
	if e.role=="colossus" or e.role in ["armored","kinetic","magnetic","ram_guard"]:
		super.draw_enemy(e)
	else:
		environment.draw_robot(self,e)

func _draw() -> void:
	super._draw()
	if not product_ready: return
	draw_set_transform(sd_draw_offset(),0.0,Vector2.ONE*sd_draw_scale())
	if act==2 and not cleared and not puzzle_failed:
		draw_string(ThemeDB.fallback_font,Vector2(room_center(2)-92,675),"CARGA %d / CONTRAPESO %d"%[forest_load(),COUNTERWEIGHT],HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("efcd91"))
		for j in range(3):
			if not displaced("weight_%d"%j):
				var q: Vector2=puzzle_point(2,j)
				draw_string(ThemeDB.fallback_font,q+Vector2(-32,-36),"PESO %d"%WEIGHT_VALUES[j],HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("efcd91"))
	elif act==4 and not cleared:
		for j in range(3):
			var q: Vector2=puzzle_point(4,j)
			draw_string(ThemeDB.fallback_font,q+Vector2(-55,-37),["PRODUCAO 4","FRIO 3","ELEVADOR 3"][j],HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("c4d9c8"))
	elif act==6 and not encounter_started:
		for j in range(2):
			draw_line(puzzle_point(6,j),puzzle_point(6,j+1),Color("89a5b0"),4,true)
		for j in range(3):
			var q: Vector2=puzzle_point(6,j)
			var hue: Color=Color("98d0b4") if relay_on[j] else Color("cb8469")
			draw_rect(Rect2(q-Vector2(36,24),Vector2(72,48)),Color("223341"))
			draw_rect(Rect2(q-Vector2(36,24),Vector2(72,48)),hue,false,1.5)
			draw_string(ThemeDB.fallback_font,q+Vector2(-32,4),["A","B","C"][j]+(" ON" if relay_on[j] else " OFF"),HORIZONTAL_ALIGNMENT_LEFT,-1,11,hue)
	for hazard in traversal_hazards():
		draw_rect(hazard,Color("483b32"))
		draw_rect(hazard,Color("dfac6e"),false,2)
		for j in range(0,int(hazard.size.x),24):
			var q: Vector2=hazard.position+Vector2(j,0)
			draw_line(q,q+Vector2(12,hazard.size.y),Color("bd854a"),2)
		var pulse: float=0.55+sin(time*15.0)*0.3
		draw_line(hazard.position,Vector2(hazard.end.x,hazard.position.y),Color(0.95,0.71,0.32,pulse),3,true)
	draw_set_transform(Vector2.ZERO)
