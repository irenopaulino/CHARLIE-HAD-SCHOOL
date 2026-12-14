extends "res://scripts/fase_01_expandida.gd"

# P1: authored continuous opening. Reuse the approved solver and the old
# campaign after the entrance to room 6. The old scene remains a regression fixture.
const HANDOFF: int=6
const COURIER_DOCK:=Vector2(3020,1700)
const OPENING_TOP: float=850.0
var opening_active: bool=false
var opening_beat: int=0
var courier_result: String="pending"
var ambush_started: bool=false
var alarm_reinforcements: bool=false
var collapse_done: bool=false
var giant_started: bool=false
var giant_progress: float=0.0
var bridge_id: int=-1
var rubble_id: int=-1
var opening_secret_id: int=-1

func reset() -> void:
	opening_active=false
	opening_beat=0
	courier_result="pending"
	ambush_started=false
	alarm_reinforcements=false
	collapse_done=false
	giant_started=false
	giant_progress=0.0
	super.reset()
	# Remove five artificial compartment gates. The sixth is a real
	# loading barrier opened by the maintenance machine.
	for i in range(HANDOFF-1):
		set_gate(room_gate(i),false)
	for i in range(HANDOFF-1):
		for w in walls:
			var r: Rect2=w.rect
			if w.fixed and is_equal_approx(r.position.x,room_start(i)) and is_zero_approx(r.position.y) and is_equal_approx(r.size.x,float(ROOMS[i].width)):
				w.rect=Rect2(r.position,Vector2(r.size.x,OPENING_TOP))
				break
	# Optional patrol remains alive across the former room boundaries.
	for e in enemies:
		e.region=Rect2(80,OPENING_TOP+30,4700,LEVEL_FLOOR-OPENING_TOP-30)
	# A supported elevated deck, with free flight below. Its collapse opens
	# the upper route and leaves actual rubble at the lower edge.
	bridge_id=structure(Rect2(4720,1240,440,44))
	rubble_id=structure(Rect2(4870,1980,210,220))
	walls[rubble_id].alive=false
	# Spatial deduction: old upper maintenance route is physically sealed;
	# the lower freight lane connects to the loading corridor.
	structure(Rect2(6180,1510,620,38))
	structure(Rect2(6740,OPENING_TOP,60,660))
	# Optional buried artifact: actual enclosure, destructible lid, free bypass.
	structure(Rect2(5730,1990,38,210))
	structure(Rect2(5948,1990,38,210))
	add_wall(Rect2(5768,1990,180,34),1)
	opening_secret_id=walls.size()-1
	secrets.append({"id":"opening_archive","room":0,"wall":opening_secret_id,"point":Vector2(5858,2110),"kind":"floor","chamber":Rect2(5768,2024,180,176)})
	for i in range(6):
		add_wall(Rect2(5320+i*105,1850+float(i%2)*210,54,50),i%3,true)
	# The freight hall still has its original roof at HALL_TOP.
	opening_active=true
	stage=0
	pos=Vector2(250,TRAVEL_Y)
	save_checkpoint()
	announce("SAIA DA INSTALACAO")

func opening_actor(at: Vector2, kind: int, role: String):
	var e=Alvo.new(at,kind)
	e.role=role
	e.encounter=stage
	e.region=Rect2(80,OPENING_TOP+30,room_start(HANDOFF)-150,LEVEL_FLOOR-OPENING_TOP-30)
	e.attack=0.8
	enemies.append(e)
	return e

func courier_actor():
	for e in enemies:
		if e.role=="courier": return e
	return null

func enemy_motion_goal(e) -> Vector2:
	if opening_active and e.role=="courier":
		return (COURIER_DOCK-e.pos).limit_length(620.0)
	return super.enemy_motion_goal(e)

func enemy_profile(e) -> Dictionary:
	var profile: Dictionary=super.enemy_profile(e)
	if opening_active and e.role=="courier":
		profile=profile.duplicate()
		profile["range"]=0.0
	return profile

func opening_signal(at: Vector2, message: String, hue: Color) -> void:
	announce(message)
	ring(at,125.0,hue)
	burst(at,Vector2.UP*120.0,hue,14)
	sound(zap_sound,-11.0,0.85)

func advance_stage(dt: float) -> void:
	if not opening_active:
		super.advance_stage(dt)
		return
	update_discoveries(dt)
	var changed: bool=false
	if opening_beat==0 and pos.x>=1150.0:
		opening_beat=1
		opening_actor(Vector2(1680,1700),3,"courier")
		announce("DRONE DE ALERTA EM FUGA")
		changed=true
	if courier_result=="pending":
		var courier=courier_actor()
		if courier==null and opening_beat>=1:
			# The inherited solver removes defeated actors before advance_stage.
			courier_result="intercepted"
			opening_signal(pos,"SINAL INTERROMPIDO",Color("8ee2b4"))
			changed=true
		elif courier!=null:
			if not courier.alive:
				courier_result="intercepted"
				opening_signal(courier.pos,"SINAL INTERROMPIDO",Color("8ee2b4"))
				changed=true
			elif courier!=held and courier.pos.distance_to(COURIER_DOCK)<35.0:
				courier_result="escaped"
				courier.alive=false
				opening_signal(COURIER_DOCK,"ALERTA TRANSMITIDO",Color("ff805f"))
				changed=true
	if not ambush_started and pos.x>=2780.0:
		ambush_started=true
		opening_beat=maxi(opening_beat,2)
		opening_actor(Vector2(3380,1110),3,"interceptor")
		opening_actor(Vector2(3540,1840),0,"drone")
		opening_actor(Vector2(3850,2150),1,"ground")
		announce("A SEGURANCA FECHOU O CERCO")
		changed=true
	if ambush_started and courier_result=="escaped" and not alarm_reinforcements:
		alarm_reinforcements=true
		opening_actor(Vector2(3670,1360),3,"interceptor")
		opening_actor(Vector2(3980,1630),0,"drone")
		opening_signal(Vector2(3670,1360),"REFORCOS A CAMINHO",Color("ff805f"))
		changed=true
	if not collapse_done and pos.x>=4380.0:
		collapse_done=true
		opening_beat=maxi(opening_beat,3)
		var at: Vector2=walls[bridge_id].rect.get_center()
		walls[bridge_id].alive=false
		walls[rubble_id].alive=true
		burst(at,Vector2.DOWN*240,Color("c9b294"),25)
		juice_event(at,Vector2.DOWN,"monument",0.9,120,2,false)
		landmark_event(at,"collapse")
		sound(impact_sound,-7,0.65)
		announce("PASSARELA CEDEU")
		changed=true
	if opening_beat<4 and pos.x>=5180.0:
		opening_beat=4
		announce("GALERIA DE CARGA")
		changed=true
	if opening_beat<5 and pos.x>=6000.0:
		opening_beat=5
		announce("LOCALIZE A ROTA DE SAIDA")
		changed=true
	if not giant_started and pos.x>=6970.0:
		giant_started=true
		opening_beat=6
		announce("MAQUINA DE MANUTENCAO EM MOVIMENTO")
		changed=true
	if giant_started and giant_progress<1.0:
		giant_progress=minf(1.0,giant_progress+dt*0.70)
		if giant_progress>=1.0:
			var barrier: Vector2=walls[gates[room_gate(HANDOFF-1)]].rect.get_center()
			set_gate(room_gate(HANDOFF-1),false)
			burst(barrier,Vector2.RIGHT*260,Color("e1ae77"),24)
			juice_event(barrier,Vector2.RIGHT,"monument",1.0,150,2,false)
			landmark_event(barrier,"collapse")
			sound(impact_sound,-6,0.55)
			announce("A MAQUINA ROMPEU A BARREIRA")
			changed=true
	if giant_progress>=1.0 and pos.x>room_start(HANDOFF)+PLAYER_R+10.0:
		opening_active=false
		enter_room(HANDOFF)
		return
	if changed: save_checkpoint()

func save_checkpoint() -> void:
	super.save_checkpoint()
	checkpoint["opening_active"]=opening_active
	checkpoint["opening_beat"]=opening_beat
	checkpoint["courier_result"]=courier_result
	checkpoint["ambush_started"]=ambush_started
	checkpoint["alarm_reinforcements"]=alarm_reinforcements
	checkpoint["collapse_done"]=collapse_done
	checkpoint["giant_started"]=giant_started
	checkpoint["giant_progress"]=giant_progress

func restore_checkpoint() -> void:
	opening_active=bool(checkpoint.get("opening_active",false))
	opening_beat=int(checkpoint.get("opening_beat",0))
	courier_result=str(checkpoint.get("courier_result","pending"))
	ambush_started=bool(checkpoint.get("ambush_started",false))
	alarm_reinforcements=bool(checkpoint.get("alarm_reinforcements",false))
	collapse_done=bool(checkpoint.get("collapse_done",false))
	giant_started=bool(checkpoint.get("giant_started",false))
	giant_progress=float(checkpoint.get("giant_progress",0.0))
	super.restore_checkpoint()

func objective_text() -> String:
	if not opening_active: return super.objective_text()
	match opening_beat:
		1: return "DRONE DE ALERTA EM FUGA"
		2: return "ATRAVESSE O CERCO"
		3: return "A ESTRUTURA ESTA CEDENDO"
		4: return "EXPLORE A GALERIA"
		5: return "LOCALIZE A ROTA DE SAIDA"
		6: return "ATRAVESSE O CORREDOR DE CARGA"
	return "SAIA DA INSTALACAO"

func objective_detail() -> String:
	if not opening_active: return super.objective_detail()
	match courier_result:
		"intercepted": return "COMUNICACAO INTERROMPIDA"
		"escaped": return "SEGURANCA EM ALERTA"
	return "INSTALACAO DE CONTENCAO"

func objective_hint() -> String:
	return "" if opening_active else super.objective_hint()

func objective_target() -> Vector2:
	if not opening_active: return super.objective_target()
	if opening_beat==1 and courier_result=="pending":
		var courier=courier_actor()
		if courier!=null and courier.alive: return courier.pos
	# Do not reveal the deduction answer via the minimap.
	if opening_beat in [4,5]: return Vector2(-1,-1)
	return Vector2(minf(room_start(HANDOFF),pos.x+650),TRAVEL_Y)

func map_region() -> Rect2:
	if not opening_active: return super.map_region()
	var left: float=clampf(pos.x-1200.0,0.0,room_start(HANDOFF)-2400.0)
	return Rect2(left,OPENING_TOP,2400,LEVEL_FLOOR-OPENING_TOP)

func opening_label(at: Vector2, value: String, hue: Color) -> void:
	draw_string(ThemeDB.fallback_font,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,25,hue)

func draw_environment_backdrop(visible: Rect2) -> void:
	super.draw_environment_backdrop(visible)
	if not opening_active: return
	# The upper hangar is physically traversable, not merely a painted vista.
	for i in range(HANDOFF-1):
		var area:=Rect2(room_start(i),OPENING_TOP,float(ROOMS[i].width),HALL_TOP-OPENING_TOP)
		if not area.intersects(visible): continue
		draw_rect(area,Color("202d37"))
		for x in range(int(area.position.x)+80,int(area.end.x),300):
			draw_rect(Rect2(x,OPENING_TOP+25,20,area.size.y-25),Color("354752"))
			draw_rect(Rect2(x+30,OPENING_TOP+40,155,10),Color("657e84"))
	if visible.grow(100).has_point(COURIER_DOCK):
		var hue: Color=Color("ff805f") if courier_result=="escaped" else Color("94d7b5")
		draw_rect(Rect2(COURIER_DOCK-Vector2(20,72),Vector2(46,145)),Color("435563"))
		draw_circle(COURIER_DOCK,18,hue)
		opening_label(COURIER_DOCK+Vector2(-120,-90),"COMUNICACOES",hue)
	if visible.intersects(Rect2(6020,900,800,1200)):
		opening_label(Vector2(6040,1280),"A / MANUTENCAO",Color("b2c3cb"))
		opening_label(Vector2(6040,1740),"B / CARGAS",Color("b2c3cb"))
		# Cross-reference: obsolete plan A->exit; live engineering board shows A sealed.
		opening_label(Vector2(6040,1430),"MAPA ANTIGO: A > SAIDA",Color("c3a577"))
		opening_label(Vector2(6040,1590),"STATUS ATUAL: A ISOLADA",Color("e59a78"))
		draw_line(Vector2(6190,1320),Vector2(6660,1320),Color("c3a577"),5)
		draw_line(Vector2(6190,1770),Vector2(6750,1770),Color("86b5ba"),5)
	if giant_started and giant_progress<1.0:
		var p:=Vector2(lerpf(7120,8030,giant_progress),1750)
		if visible.grow(400).has_point(p):
			var body:=Rect2(p-Vector2(170,220),Vector2(340,290))
			draw_rect(body,Color("3b4a51"))
			draw_rect(body.grow(-12),Color("82929a"),false,8)
			draw_rect(Rect2(p-Vector2(100,170),Vector2(200,40)),Color("d5a768"))
			for side in [-1,1]:
				var joint: Vector2=p+Vector2(side*135,60)
				var foot: Vector2=p+Vector2(side*180+sin(giant_progress*TAU*3+side)*55,420)
				draw_line(joint,foot,Color("6f7d83"),42)
				draw_circle(joint,38,Color("9bafb2"))
				draw_rect(Rect2(foot-Vector2(55,10),Vector2(110,30)),Color("44545b"))
			draw_line(p+Vector2(165,-50),p+Vector2(295,30),Color("9bafb2"),50)

func draw_enemy(e) -> void:
	super.draw_enemy(e)
	if opening_active and e.role=="courier":
		draw_arc(e.pos,e.radius+12,0,TAU,24,Color("ffbc70"),3)
		draw_line(e.pos+Vector2(0,-e.radius-18),e.pos+Vector2(0,-e.radius-32),Color("ffbc70"),3)
