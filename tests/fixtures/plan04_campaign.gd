extends "res://scripts/runtime/world_runtime.gd"
# PLAN 04: authored adventure, separate from historical level layouts.
const MAP_W: float=19800.0
const MAP_H: float=2700.0
const GROUND: float=2500.0
const BOSS_HALL:=Rect2(13920,250,2850,2250)
const EXIT_AT:=Vector2(19450,850)
const ZONES=[
	[0,1800,"A RUPTURA","142f42"],[1800,2400,"A CACADA","233952"],
	[4200,2900,"O ATRIO","493344"],[7100,2900,"A FORJA","503b30"],
	[10000,3400,"OS ARQUIVOS","213d43"],[13400,3400,"O COLOSSO","442c3a"],
	[16800,3000,"A QUEDA","3d4b62"]]
const LOCK_PADS: Array[Vector2]=[Vector2(11050,890),Vector2(11600,890),Vector2(11050,1560),Vector2(11600,1560)]
const CLUE_A:=Vector2(10380,570)
const CLUE_B:=Vector2(12100,2040)
var product_ready: bool=false
var chapter: int=0
var seen: Dictionary={}
var story_clock: float=0.0
var route_upper: bool=false
var alarm_sent: bool=false
var containment_id: int=-1
var quarry_id: int=-1
var crane_links: Array[Vector2i]=[]
var piston_id: int=-1
var piston_clock: float=0.0
var lock_mask: int=0
var lock_contact: int=-1
var clue_a: bool=false
var clue_b: bool=false
var wrong_attempts: int=0
var reported_records: Dictionary={}
var lock_open: bool=false
var boss_started: bool=false
var boss_won: bool=false
var boss_layers_seen: int=0
var collapse_front: float=16800.0
var collapse_clock: float=0.0
var escape_links: Array[Vector2i]=[]
var escape_released: int=0
var courier_waypoint: int=0
var foundry_route: String=""
var bridge_open: bool=false
var pressure_core_id: int=-1
var foundry_shutter: int=-1
var giant_active: bool=false
var giant_clock: float=0.0
var giant_target: Vector2=Vector2.ZERO
var boss_cover_broken: int=0
var reveal_clock: float=0.0
var alert_flash: float=0.0
var music_player: AudioStreamPlayer
var music_target: float=-24.0
var opening_clock: float=0.0
var boss_charge_origin: Vector2=Vector2.ZERO
var boss_charge_target: Vector2=Vector2.ZERO
var boss_charge_left: float=0.0

func reset() -> void:
	product_ready=false
	super.reset()
	world_size=Vector2(MAP_W,MAP_H)
	world_floor=GROUND
	chapter=0
	stage=1
	seen.clear()
	story_clock=0
	route_upper=false
	alarm_sent=false
	crane_links.clear()
	escape_links.clear()
	piston_clock=0
	lock_mask=0
	lock_contact=-1
	clue_a=false
	clue_b=false
	wrong_attempts=0
	reported_records.clear()
	lock_open=false
	boss_started=false
	boss_won=false
	boss_layers_seen=0
	collapse_front=16800
	collapse_clock=0
	escape_released=0
	courier_waypoint=0
	foundry_route=""
	bridge_open=false
	giant_active=false
	giant_clock=0
	boss_cover_broken=0
	reveal_clock=0
	alert_flash=0
	opening_clock=0
	boss_charge_left=0
	build_map()
	pos=Vector2(370,1510)
	cam=(pos-PRESENTATION_REF*0.5).clamp(Vector2.ZERO,(world_size-PRESENTATION_REF).max(Vector2.ZERO))
	product_ready=true
	save_checkpoint()
	announce("CONTENCAO 07 | A NOITE DA RUPTURA")

func _ready() -> void:
	super._ready()
	if audio_output_enabled:
		music_player=AudioStreamPlayer.new()
		add_child(music_player)
		music_player.stream=make_score()
		music_player.volume_db=-26.0
		music_player.play()

func make_score() -> AudioStreamWAV:
	var rate: int=22050
	var duration: float=16.0
	var count: int=int(rate*duration)
	var data:=PackedByteArray()
	data.resize(count*2)
	var roots: Array[float]=[55.0,43.65,48.999,36.708]
	for i in range(count):
		var t: float=float(i)/rate
		var root: float=roots[mini(3,int(t/4.0))]
		var pulse: float=exp(-fmod(t,0.5)*8.0)
		var chord: float=sin(TAU*root*t)*0.23+sin(TAU*root*1.5*t)*0.12+sin(TAU*root*2.0*t)*0.06
		var beat: float=sin(TAU*44.0*t)*pulse*0.28
		var fade: float=minf(1.0,minf(t,duration-t)*2.0)
		data.encode_s16(i*2,roundi(clampf((chord+beat)*fade,-1,1)*19000))
	var stream:=AudioStreamWAV.new()
	stream.format=AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate=rate
	stream.data=data
	stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
	stream.loop_end=count
	return stream

func solid(x: float,y: float,w: float,h: float) -> int:
	return structure(Rect2(x,y,w,h))

func destructible(r: Rect2, material: int=1, loose: bool=false) -> int:
	add_wall(r,material,loose)
	return walls.size()-1

func partition(x: float, low: float, high: float, key: String="") -> void:
	if low>180: solid(x,180,80,low-180)
	if high<GROUND: solid(x,high,80,GROUND-high)
	if key!="": gate(key,Rect2(x,low,80,high-low),true)

func suspended(x: float,y: float,width: float,links: Array[Vector2i]) -> void:
	var support: int=destructible(Rect2(x+width*0.5-15,y-200,30,200),1)
	var load: int=destructible(Rect2(x,y,width,65),2)
	walls[load].fixed=true
	links.append(Vector2i(support,load))

func build_map() -> void:
	# Actual boundaries and doglegs; every partition connects to roof or floor.
	solid(0,0,16800,180)
	solid(0,180,80,GROUND-180)
	# Containment cell opens through destruction, not a prescribed power.
	solid(80,1160,820,80)
	solid(80,1800,820,80)
	solid(900,180,85,1160)
	solid(900,1710,85,790)
	containment_id=destructible(Rect2(900,1340,85,370),0)
	# Security shaft: two different elevations, connected by a loop around a spine.
	solid(1650,710,1100,90)
	solid(1650,1510,1100,100)
	solid(2700,710,70,390)
	solid(2700,1400,70,210)
	partition(4100,420,1130,"security")
	solid(3320,180,90,860)
	solid(3550,1550,370,100)
	# Atrium: elevated balconies, exposed floor and multiple destructible bridges.
	for y in [750,1430]:
		solid(4420,y,430,85)
		solid(6230,y,570,85)
	for x in [5050.0,5660.0,6190.0]:
		destructible(Rect2(x,1110,220,55),1)
		destructible(Rect2(x,2250,70,70),0,true)
	partition(7000,1590,2370,"atrium")
	# Foundry: upper catwalks and lower machinery. Cross through either lane,
	# then descend through the only passage into the archives.
	solid(7330,1050,770,95)
	solid(8350,1050,960,95)
	solid(9310,180,85,720)
	# A mechanically linked counterweight opens a shorter route under the forge.
	foundry_shutter=solid(9310,1800,85,420)
	pressure_core_id=destructible(Rect2(8890,1410,75,110),1)
	solid(9310,1460,85,340)
	solid(9310,2220,85,280)
	solid(7740,1930,620,75)
	solid(8570,1910,550,75)
	suspended(7520,1420,420,crane_links)
	suspended(8560,1420,440,crane_links)
	piston_id=solid(8200,180,175,460)
	solid(8200,1960,175,540)
	# Exit from foundry can be approached from the upper shaft or a lower shortcut.
	solid(9900,180,80,170)
	solid(9900,950,80,850)
	solid(9900,2220,80,280)
	gate("forge_shortcut",Rect2(9900,1800,80,420),true)
	# Archives: a high gallery, lower records and two different approaches.
	solid(10150,1160,1650,100)
	solid(11980,1160,1250,100)
	solid(10850,180,65,420)
	solid(11860,1740,80,760)
	solid(10430,2220,960,80)
	solid(12600,350,80,730)
	solid(12600,1600,80,900)
	partition(13300,1080,1600,"archive")
	# Boss chamber, tall enough for aerial attacks and a real pursuit.
	partition(13800,1080,1600)
	gate("boss_in",Rect2(13800,1080,80,520),false)
	partition(16700,530,1320,"boss_out")
	for x in [14380.0,15140.0,16000.0]:
		suspended(x,760,300,crane_links)
		destructible(Rect2(x,1800,115,185),2)
		destructible(Rect2(x+100,2210,65,65),1,true)
	# Exit: broken exterior with skyline and vertical escape route.
	solid(17050,1570,650,930)
	solid(18000,1860,470,640)
	solid(18800,1300,650,1200)
	for x in [16950.0,17740.0,18520.0]:
		suspended(x,650,220,escape_links)
		destructible(Rect2(x+260,990,60,420),1)
	solid(17650,180,70,350)
	solid(18470,180,70,470)
	# Optional discoveries have no dependency on power quotas.
	var cache: int=destructible(Rect2(2990,2030,310,55),1)
	secrets.append({"id":"security_record","wall":cache,"point":Vector2(3140,2170),"kind":"floor","chamber":Rect2(2990,2085,310,260)})
	secrets.append({"id":"foundry_record","wall":-1,"point":Vector2(8870,640),"kind":"flight","chamber":Rect2(8700,460,350,350)})
	secrets.append({"id":"identity_record","wall":-1,"point":Vector2(12950,420),"kind":"flight","chamber":Rect2(12800,250,330,350)})

func actor(at: Vector2,kind: int,role: String,region: Rect2):
	var e=Alvo.new(at,kind)
	e.role=role
	e.region=region
	e.encounter=chapter
	e.attack=0.7+float(enemies.size()%4)*0.18
	enemies.append(e)
	return e

func find_actor(role: String):
	for e in enemies:
		if e.alive and e.role==role: return e
	return null

func count_role(prefix: String) -> int:
	var count: int=0
	for e in enemies:
		if e.alive and e.role.begins_with(prefix): count+=1
	return count

func burst_group(center: Vector2, count: int, role: String, region: Rect2) -> void:
	for i in range(count):
		var p:=center+Vector2(float(i%4)*120.0,floorf(float(i)/4.0)*150.0)
		if not spawn_clear(p,24.0): p=spawn_position(region,0,24.0,i)
		actor(p,0 if i%3!=0 else 3,role,region)

func entered(key: String, area: Rect2) -> bool:
	if seen.has(key) or not area.grow(PLAYER_R).has_point(pos): return false
	seen[key]=true
	return true

func cue(at: Vector2, message: String, color: Color=Color("ffc080")) -> void:
	announce(message)
	alert_flash=0.45
	ring(at,120,color)
	burst(at,Vector2.UP*160,color,10)
	landmark_event(at,"release")
	sound(zap_sound,-12,0.8)

func next_chapter(value: int, message: String) -> void:
	chapter=value
	announce(message)
	save_checkpoint()

func advance_stage(dt: float) -> void:
	if not product_ready: return
	story_clock+=dt
	opening_clock+=dt
	alert_flash=maxf(0,alert_flash-dt)
	update_discoveries(dt)
	for record in discovered:
		if not reported_records.has(record):
			reported_records[record]=true
			var messages: Dictionary={"security_record":"ORDEM INTERNA: NENHUM SUJEITO DEVE SAIR","foundry_record":"A FABRICA OPERAVA PARA CONTER CHARLIE","identity_record":"SUJEITO 07: ORIGEM CLASSIFICADA"}
			announce(str(messages.get(record,"REGISTRO RECUPERADO")))
	if music_player!=null:
		music_target=-15.0 if boss_started or boss_won else (-18.0 if count_role("atrium")>0 or chapter==1 else -25.0)
		music_player.volume_db=move_toward(music_player.volume_db,music_target,dt*5.0)
	if chapter==0:
		if not walls[containment_id].alive:
			chapter=1
			announce("ALARME | A CONTENCAO FOI ROMPIDA")
			var zone:=Rect2(1000,200,3020,2300)
			burst_group(Vector2(1280,1290),4,"pursuer",zone)
			actor(Vector2(2010,480),3,"courier",zone)
			cue(Vector2(970,1500),"FUGITIVO LOCALIZADO")
			save_checkpoint()
		else: return
	if chapter==1:
		var courier=find_actor("courier")
		if courier!=null and courier.pos.distance_to(Vector2(3900,550))<65:
			courier.alive=false
			alarm_sent=true
			cue(Vector2(3900,550),"O ALERTA CHEGOU A SEGURANCA")
		if entered("upper",Rect2(1800,200,850,490)):
			route_upper=true
			cue(pos,"PASSARELA SUPERIOR",Color("8ddac5"))
		if entered("lower",Rect2(1800,1640,850,810)):
			cue(pos,"SUBSOLO | ROTA DE SERVICO",Color("8ddac5"))
		if entered("security",Rect2(3100,180,980,2320)):
			var captain=actor(Vector2(3760,780),3,"captain",Rect2(3450,200,640,2280))
			captain.hp=340
			captain.max_hp=340
			captain.radius=43
			captain.mass=5
			burst_group(Vector2(3550,1210),5 if alarm_sent else 2,"security",Rect2(3450,200,630,2280))
			cue(captain.pos,"O COMANDANTE TRANCOU A SAIDA")
			save_checkpoint()
		if seen.has("security") and find_actor("captain")==null and gate_closed("security"):
			set_gate("security",false)
			cue(Vector2(4140,780),"ACESSO LIBERADO",Color("8ddac5"))
		if entered("atrium",Rect2(4240,180,2500,2320)):
			next_chapter(2,"O ATRIO | RESISTA A CONTRAOFENSIVA")
			var zone:=Rect2(4250,200,2650,2280)
			for center in [Vector2(4600,350),Vector2(5100,1750),Vector2(5700,550),Vector2(6300,1760)]:
				burst_group(center,4,"atrium",zone)
			var heavy=actor(Vector2(6650,2120),2,"atrium_commander",zone)
			heavy.hp=520
			heavy.max_hp=520
			heavy.radius=55
			heavy.mass=10
			# Heavy demolition walker changes the battlefield rather than acting as another HP target.
			var giant=actor(Vector2(5900,2180),2,"atrium_giant",zone)
			giant.radius=94
			giant.mass=22
			giant.hp=760
			giant.max_hp=760
			giant_active=true
			save_checkpoint()
	if chapter==2:
		update_giant(dt)
		if count_role("atrium")==0 and gate_closed("atrium"):
			set_gate("atrium",false)
			cue(Vector2(7040,1990),"O ATRIO ESTA LIVRE",Color("8ddac5"))
		if entered("foundry",Rect2(7140,180,2700,2320)):
			next_chapter(3,"A FORJA | ESCOLHA SUA ROTA")
			var zone:=Rect2(7140,200,2680,2280)
			burst_group(Vector2(7600,500),5,"hunter",zone)
			var sentry=actor(Vector2(8750,2200),2,"sentry",zone)
			sentry.hp=360
			sentry.max_hp=360
			save_checkpoint()
	if chapter==3:
		piston_clock+=dt
		var piston: Dictionary=walls[piston_id]
		piston.rect=Rect2(8200,180,175,460+maxf(0.0,sin(piston_clock*1.2))*1050)
		piston.hazard_kind="press"
		if piston.rect.grow(PLAYER_R).has_point(pos):
			pos.x=8180 if pos.x<8287 else 8395
			damage_player(24,"hazard",piston.rect.get_center(),pos)
		update_links(crane_links)
		if not walls[pressure_core_id].alive and not bridge_open:
			bridge_open=true
			walls[foundry_shutter].alive=false
			set_gate("forge_shortcut",false)
			cue(Vector2(9350,2010),"PRESSAO ALIVIADA | ROTA INFERIOR ABERTA",Color("91ddcf"))
		if foundry_route=="" and pos.x>9430:
			foundry_route="lower" if pos.y>1700 else "upper"
			cue(pos,"DUTO DE SERVICO" if foundry_route=="lower" else "PASSARELA DE MANUTENCAO",Color("91ddcf"))
		if entered("archive",Rect2(10040,180,3160,2320)):
			next_chapter(4,"ARQUIVOS | DESCUBRA O QUE ELES ESCONDEM")
			if foundry_route=="upper" and not discovered.has("security_record"):
				burst_group(Vector2(10450,730),3,"archive_patrol",Rect2(10040,180,900,950))
				save_checkpoint()
	if chapter==4:
		if pos.distance_to(CLUE_A)<100 and not clue_a:
			clue_a=true
			cue(CLUE_A,"REGISTROS DOS SETORES A E B",Color("91ddcf"))
		if pos.distance_to(CLUE_B)<100 and not clue_b:
			clue_b=true
			cue(CLUE_B,"REGISTROS DOS SETORES C E D",Color("91ddcf"))
		update_archive_lock()
		if lock_open and entered("boss_approach",Rect2(13400,180,380,2320)):
			next_chapter(5,"A CENTRAL | O GUARDIAO DESPERTOU")
	if chapter==5 and not boss_started and entered("boss",Rect2(13980,250,2700,2250)):
		start_boss()
	if boss_started and not boss_won:
		var boss=boss_actor()
		if boss==null:
			boss_won=true
			boss_charge_left=0
			chapter=6
			stage=6
			set_gate("boss_out",false)
			cue(Vector2(16650,900),"REATOR INSTAVEL | FUJA!")
			collapse_front=16800
			save_checkpoint()
		else:
			if boss.boss_layer>boss_layers_seen:
				boss_layers_seen=boss.boss_layer
				var index: int=mini(boss_layers_seen+1,crane_links.size()-1)
				var link: Vector2i=crane_links[index]
				if walls[link.x].alive: break_wall(walls[link.x],Vector2.DOWN,1000,false)
				cue(boss.pos,"A ESTRUTURA CEDE")
			update_links(crane_links)
			update_boss_charge(boss,dt)
	if boss_won:
		update_escape(dt)
		if pos.distance_to(EXIT_AT)<110:
			finished=true
			chapter=7
			announce("FIM DO CAPITULO | CHARLIE ESTA LIVRE")
			juice_event(pos,Vector2.UP,"monument",1,120,2,false)

func update_links(links: Array[Vector2i]) -> void:
	for link in links:
		if not walls[link.x].alive and walls[link.y].alive and walls[link.y].fixed:
			var load: Dictionary=walls[link.y]
			load.fixed=false
			load.movable=true
			load.flying=true
			load.vel=Vector2.DOWN*90
			load.throw_hits={}
			juice_event(load.rect.get_center(),Vector2.DOWN,"monument",0.9,120,2,false)
			sound(impact_sound,-8,0.7)

func update_archive_lock() -> void:
	if lock_open: return
	var contact: int=-1
	for i in range(LOCK_PADS.size()):
		if pos.distance_to(LOCK_PADS[i])<60: contact=i
	if contact>=0 and contact!=lock_contact:
		lock_mask=1<<contact
		# Logs: A says B or D; B says not C; C says A; D says not D.
		# Truth counts for suspects A/B/C/D: 3,3,1,2. Exactly two statements are true.
		var truth_count: int=0
		if contact in [1,3]: truth_count+=1
		if contact!=2: truth_count+=1
		if contact==0: truth_count+=1
		if contact!=3: truth_count+=1
		if truth_count==2:
			lock_open=true
			set_gate("archive",false)
			cue(Vector2(13340,1330),"ORDEM FALSA: SETOR D | ACESSO RESTAURADO",Color("8ddac5"))
			save_checkpoint()
		else:
			wrong_attempts+=1
			cue(LOCK_PADS[contact],"INCONSISTENCIA: %d DECLARACOES VERDADEIRAS"%truth_count,Color("ff9676"))
	lock_contact=contact

func boss_zone() -> Rect2:
	return BOSS_HALL

func boss_spawn_position() -> Vector2:
	return Vector2(15500,1250)

func boss_supply_rect() -> Rect2:
	return Rect2(14550,2130,65,60)

func exit_marker() -> Vector2:
	return EXIT_AT

func start_boss() -> void:
	boss_started=true
	super.start_boss()
	var boss=boss_actor()
	if boss!=null:
		boss.kind=3
		boss.pos=boss_spawn_position()
		boss.vel=Vector2.ZERO
		boss.radius=200
		boss.mass=36
		boss.attack=1.5
	var supply: int=boss_supply_index()
	if supply>=0: walls[supply].alive=true
	if alarm_sent:
		burst_group(Vector2(16100,420),4,"boss_backup",BOSS_HALL)
	if discovered.has("identity_record"):
		health=HEALTH_MAX
	save_checkpoint()
	cue(boss_spawn_position(),"COLOSSO | O ULTIMO GUARDIAO",Color("ff9874"))

func boss_choose_attack(e) -> void:
	var patterns: Array=["spread","missile","lane","charge"] if e.boss_layer<2 else ["charge","lane","missile","spread","charge"]
	e.boss_attack_mode=patterns[e.boss_pattern%patterns.size()]
	e.boss_pattern+=1
	e.boss_lane_y=clampf(pos.y,BOSS_HALL.position.y+BOSS_LANE_HALF,BOSS_HALL.end.y-BOSS_LANE_HALF)
	e.attack_windup=1.0 if e.boss_attack_mode=="charge" else (0.85 if e.boss_attack_mode=="lane" else 0.65)

func boss_fire(e) -> void:
	if e.boss_attack_mode!="charge":
		super.boss_fire(e)
		return
	boss_charge_origin=e.pos
	boss_charge_target=(e.pos+e.attack_aim*900).clamp(BOSS_HALL.position+Vector2.ONE*e.radius,BOSS_HALL.end-Vector2.ONE*e.radius)
	boss_charge_left=0.64
	e.attack=1.8
	e.attack_windup=0
	e.attack_wait=0
	e.boss_attack_mode=""
	juice_event(e.pos,e.attack_aim,"monument",0.8,160,2,false)

func update_boss_charge(e,dt: float) -> void:
	if boss_charge_left<=0: return
	boss_charge_left=maxf(0,boss_charge_left-dt)
	var before: Vector2=e.pos
	var move: Vector2=(boss_charge_target-before).limit_length(1350*dt)
	e.vel=move/maxf(dt,0.001)
	move_actor(e,dt)
	if segment_distance(before,e.pos,pos)<e.radius+PLAYER_R:
		damage_player(24,"lane",e.pos,pos)
	for w in walls:
		if w.alive and not w.fixed and w.rect.grow(e.radius).has_point(e.pos):
			break_wall(w,e.vel.normalized(),1400,false)
	if before.distance_to(e.pos)<1 or e.pos.distance_to(boss_charge_target)<10: boss_charge_left=0

func enemy_motion_goal(e) -> Vector2:
	if e.role=="courier":
		var points: Array[Vector2]=[Vector2(2950,480),Vector2(3000,1220),Vector2(3500,1220),Vector2(3900,550)]
		if e.pos.distance_to(points[courier_waypoint])<45 and courier_waypoint<points.size()-1: courier_waypoint+=1
		return (points[courier_waypoint]-e.pos).limit_length(370)
	if e.role=="atrium_giant":
		return Vector2(clampf(pos.x-e.pos.x,-105,105),e.vel.y)
	if e.role=="captain":
		var anchor:=Vector2(3760,780)+Vector2(sin(time*0.7)*170,cos(time*0.8)*240)
		return (anchor-e.pos).limit_length(270)
	if e.role=="colossus":
		var target: Vector2=pos+Vector2(cos(time*0.6)*370,sin(time*0.7)*230)
		return (target.clamp(BOSS_HALL.position+Vector2.ONE*e.radius,BOSS_HALL.end-Vector2.ONE*e.radius)-e.pos).limit_length(250.0 if e.boss_layer>=2 else 165.0)
	if e.role in ["hunter","pursuer","escape_hunter"]:
		return (pos+vel.limit_length(500)*0.35-e.pos).limit_length(330)
	return super.enemy_motion_goal(e)

func enemy_profile(e) -> Dictionary:
	var p: Dictionary=super.enemy_profile(e).duplicate()
	if e.role=="captain":
		p.speed=270.0
		p.windup=0.6
		p.spread=[-0.22,0.0,0.22]
		p.recovery=1.1
	if e.role=="atrium_giant":
		p.range=1000.0
		p.windup=0.9
		p.spread=[-0.35,-0.16,0.0,0.16,0.35]
		p.recovery=2.0
	if e.role=="sentry":
		p.spread=[-0.25,0.0,0.25]
		p.windup=0.85
	if e.role=="colossus":
		p.range=1400.0
		p.speed=260.0
	return p

func combat_accepts(e,source: String) -> bool:
	return true

func dash_reflects(e) -> bool:
	return false

func can_grab_target(e) -> bool:
	return e.role not in ["colossus","atrium_commander","atrium_giant","captain","sentry"]

func hurt(e,amount: float,impulse: Vector2=Vector2.ZERO,from_laser: bool=false,source: String="generic") -> void:
	if e.role=="colossus":
		if e.attack_windup>0 and (pos-e.pos).normalized().dot(e.attack_aim)>0.55: amount*=0.55
		if boss_charge_left>0: amount*=0.65
	super.hurt(e,amount,impulse,from_laser,source)

func update_escape(dt: float) -> void:
	collapse_clock+=dt
	if pos.x>=16800:
		collapse_front=minf(19200.0,collapse_front+120.0*dt)
		if pos.x<collapse_front-100:
			damage_player(18,"hazard",Vector2(collapse_front,1500),pos)
		if entered("escape_hunters",Rect2(16900,180,2700,2320)):
			burst_group(Vector2(17250,900),5,"escape_hunter",Rect2(16850,180,2900,2320))
		for link in escape_links:
			if walls[link.x].rect.position.x<pos.x+380 and walls[link.x].alive:
				break_wall(walls[link.x],Vector2.DOWN,1600,false)
		update_links(escape_links)

func boss_cue() -> Dictionary:
	var e=boss_actor()
	if e==null: return {}
	return {"point":e.pos,"radius":e.radius,"layer":e.boss_layer,"control":0,"color":Color("ff9d76"),"open":false,"show_power":false,"window":0.0,"title":"COLOSSO","instruction":"Observe o ataque e procure uma abertura","timing":""}

func objective_text() -> String:
	match chapter:
		0: return "ROMPA A CONTENCAO"
		1: return "FUJA DA SEGURANCA"
		2: return "SOBREVIVA A CONTRAOFENSIVA"
		3: return "ATRAVESSE A FORJA"
		4: return "RESTABELECA O ACESSO A CENTRAL"
		5: return "DERROTE O COLOSSO"
		6: return "ESCAPE DO COLAPSO"
	return "CAPITULO CONCLUIDO"

func objective_detail() -> String:
	if chapter==4: return "REGISTROS ENCONTRADOS: %d/2"%[int(clue_a)+int(clue_b)]
	if chapter==2: return "DEFENSORES RESTANTES: %d"%count_role("atrium")
	if chapter==5 and boss_actor()!=null: return "INTEGRIDADE DO GUARDIAO: %d%%"%roundi(100*boss_actor().hp/boss_actor().max_hp)
	if chapter==6: return "A INSTALACAO ESTA DESABANDO"
	return ""

func objective_hint() -> String:
	if chapter==4: return "Duas declaracoes sao verdadeiras"
	return ""

func objective_target() -> Vector2:
	if chapter==0: return walls[containment_id].rect.get_center()
	if chapter==1 and find_actor("captain")!=null: return find_actor("captain").pos
	if chapter==1: return Vector2(4140,780)
	if chapter==2: return Vector2(7040,1990)
	if chapter==3: return Vector2(9940,650)
	if chapter==4: return Vector2(13340,1340)
	if chapter==5 and boss_actor()!=null: return boss_actor().pos
	if chapter==5: return Vector2(13900,1340)
	return EXIT_AT

func map_region() -> Rect2:
	return Rect2(clampf(pos.x-1500,0,MAP_W-3000),180,3000,GROUND-180)

func save_checkpoint() -> void:
	super.save_checkpoint()
	if not product_ready: return
	checkpoint["adventure"]={"chapter":chapter,"seen":seen.duplicate(true),"upper":route_upper,"alarm":alarm_sent,"mask":lock_mask,"a":clue_a,"b":clue_b,"open":lock_open,"boss":boss_started,"won":boss_won,"layers":boss_layers_seen,"front":collapse_front,"piston":piston_clock,"courier_wp":courier_waypoint,"foundry_route":foundry_route,"bridge_open":bridge_open,"giant_active":giant_active,"giant_clock":giant_clock,"wrong_attempts":wrong_attempts,"reported_records":reported_records.duplicate(true)}

func restore_checkpoint() -> void:
	if checkpoint.has("adventure"):
		var d: Dictionary=checkpoint.adventure
		chapter=d.chapter
		seen=d.seen.duplicate(true)
		route_upper=d.upper
		alarm_sent=d.alarm
		lock_mask=d.mask
		clue_a=d.a
		clue_b=d.b
		lock_open=d.open
		boss_started=d.boss
		boss_won=d.won
		boss_layers_seen=d.layers
		collapse_front=d.front
		piston_clock=d.piston
		courier_waypoint=int(d.get("courier_wp",0))
		foundry_route=str(d.get("foundry_route",""))
		bridge_open=bool(d.get("bridge_open",false))
		giant_active=bool(d.get("giant_active",false))
		giant_clock=float(d.get("giant_clock",0))
		wrong_attempts=int(d.get("wrong_attempts",0))
		reported_records=d.get("reported_records",{}).duplicate(true)
		lock_contact=-1
		boss_charge_left=0
	super.restore_checkpoint()

func update_giant(dt: float) -> void:
	var giant=find_actor("atrium_giant")
	if giant==null: return
	giant_clock+=dt
	var cycle: float=fmod(giant_clock,4.8)
	if cycle<1.15:
		giant_target=Vector2(pos.x,giant.pos.y)
	elif cycle<1.25 and fmod(giant_clock-dt,4.8)<1.15:
		# Visible ground impact, limited to the vicinity of the walker.
		ring(giant.pos,390,Color("ff9869"))
		juice_event(giant.pos,Vector2.UP,"monument",0.9,180,2,false)
		if pos.distance_to(giant.pos)<390: damage_player(20,"hazard",giant.pos,pos)
		for w in walls:
			if w.alive and not w.fixed and w.rect.get_center().distance_to(giant.pos)<420:
				break_wall(w,Vector2.UP,1200,false)
		for ally in enemies:
			if ally!=giant and ally.alive and ally.pos.distance_to(giant.pos)<310:
				ally.vel+=Vector2.UP*170

# Production art layers: world-space silhouettes, sector-specific architecture,
# state-dependent lighting, and functional visual cues. No debug grid.
func inscription(at: Vector2, value: String, hue: Color, size: int=25) -> void:
	draw_string(ThemeDB.fallback_font,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,hue)

func panel(at: Vector2, width: float, lines: Array, hue: Color) -> void:
	var height: float=45+float(lines.size())*35.0
	draw_rect(Rect2(at,Vector2(width,height)),Color("14212d"))
	draw_rect(Rect2(at,Vector2(width,height)),hue.darkened(0.38),false,3)
	draw_rect(Rect2(at,Vector2(7,height)),hue)
	for i in range(lines.size()):
		inscription(at+Vector2(22,38+float(i)*35),str(lines[i]),hue if i==0 else Color("d3e3e8"),25 if i==0 else 22)

func draw_environment_backdrop(visible: Rect2) -> void:
	for i in range(ZONES.size()):
		var z: Array=ZONES[i]
		var area:=Rect2(float(z[0]),0,float(z[1]),GROUND)
		if not area.intersects(visible): continue
		var hue:=Color(str(z[3]))
		draw_rect(area,hue.darkened(0.5))
		# Wide shapes read as rooms instead of repeated debug cells.
		for band in range(5):
			var fraction: float=float(band)/5.0
			draw_rect(Rect2(area.position.x,area.position.y+GROUND*fraction,area.size.x,GROUND/5.0+1),hue.darkened(0.49-fraction*0.20))
		var x0: int=int(area.position.x)
		var end: int=int(area.end.x)
		match i:
			0:
				for x in range(x0+160,end,440):
					draw_rect(Rect2(x,300,350,740),Color("10212d"))
					draw_rect(Rect2(x+20,320,310,700),Color("396274"),false,12)
					draw_circle(Vector2(x+175,670),130,Color("203d4f"))
					draw_arc(Vector2(x+175,670),130,0,TAU,40,Color("608b9b"),9)
				draw_rect(Rect2(80,1200,820,600),Color("203343"))
				draw_rect(Rect2(120,1260,740,470),Color("53707f"),false,10)
				for j in range(5):
					draw_line(Vector2(150+j*145,1250),Vector2(150+j*145,1760),Color("364f5d"),8)
				draw_circle(Vector2(370,1510),120,Color(0.27,0.64,0.82,0.10))
				inscription(Vector2(140,1310),"SUJEITO 07 // CONTENCAO",Color("a1dce6"),30)
			1:
				for x in range(x0+50,end,530):
					draw_colored_polygon(PackedVector2Array([Vector2(x,220),Vector2(x+140,220),Vector2(x+400,GROUND),Vector2(x+260,GROUND)]),hue.lightened(0.10))
					draw_rect(Rect2(x+110,350,260,210),Color("162632"))
					draw_rect(Rect2(x+125,370,230,175),Color("476f80"),false,7)
					for k in range(3): draw_line(Vector2(x+145,405+k*45),Vector2(x+335,405+k*45),Color("2f505d"),5)
				draw_line(Vector2(1660,680),Vector2(2740,680),Color("79a7ab"),8)
				draw_line(Vector2(1660,1640),Vector2(2740,1640),Color("b7a179"),8)
				inscription(Vector2(1840,620),"CONTROLE SUPERIOR",Color("8bd1d9"))
				inscription(Vector2(1840,1720),"DUTO DE SERVICO",Color("d4b88c"))
			2:
				for x in range(x0+120,end,680):
					draw_rect(Rect2(x,220,130,GROUND-220),hue.lightened(0.14))
					draw_rect(Rect2(x+180,300,420,820),Color("182332"))
					draw_arc(Vector2(x+390,600),180,PI,TAU,36,Color("5b7887"),14)
					for j in range(4):
						draw_line(Vector2(x+210,430+j*150),Vector2(x+570,430+j*150),Color("2a3d4c"),9)
				draw_rect(Rect2(4470,1970,2250,220),Color("1b2835"))
				draw_line(Vector2(4470,1980),Vector2(6720,1980),Color("b46b5c"),6)
				for j in range(8):
					draw_colored_polygon(PackedVector2Array([Vector2(4540+j*280,2150),Vector2(4650+j*280,2020),Vector2(4700+j*280,2020),Vector2(4590+j*280,2150)]),Color("74544b"))
			3:
				for x in range(x0+100,end,590):
					draw_rect(Rect2(x,320,420,1850),Color("25262e"))
					draw_rect(Rect2(x+35,430,350,1470),hue.lightened(0.04))
					draw_circle(Vector2(x+210,650),150,Color("302d30"))
					for k in range(8):
						var angle: float=float(k)*TAU/8.0+time*0.16
						draw_line(Vector2(x+210,650),Vector2(x+210,650)+Vector2.from_angle(angle)*126,Color("77717a"),12)
					draw_arc(Vector2(x+210,650),150,0,TAU,36,Color("92736a"),10)
					draw_line(Vector2(x+60,920),Vector2(x+360,920),Color("a16b4a"),15)
					draw_line(Vector2(x+360,920),Vector2(x+360,1690),Color("a16b4a"),15)
					for j in range(4):
						draw_rect(Rect2(x+60,1200+j*160,120,70),Color("b27548").darkened(float(j)*0.11))
				var heat: float=0.55+0.15*sin(time*4)
				draw_rect(Rect2(8170,230,235,135),Color(1,0.48,0.18,heat))
				draw_line(Vector2(8930,1460),Vector2(9350,1460),Color("72c6a7") if bridge_open else Color("db9354"),9)
				inscription(Vector2(8620,1375),"ALIVIO DE PRESSAO",Color("e4b184"))
			4:
				for x in range(x0+80,end,390):
					draw_rect(Rect2(x,240,315,800),Color("182b36"))
					for j in range(6):
						draw_rect(Rect2(x+20,280+j*112,275,74),Color("31505a"))
						draw_rect(Rect2(x+35,300+j*112,10,22),Color("77b7a9"))
						draw_line(Vector2(x+62,318+j*112),Vector2(x+262,318+j*112),Color("57828a"),3)
					draw_rect(Rect2(x,1480,315,620),Color("192c35"))
					for j in range(5):
						draw_rect(Rect2(x+18,1510+j*105,275,65),Color("35515a"))
				panel(Vector2(10130,280),530,["GRAVACOES A / B","A: a ordem veio de B ou D.","B: a ordem nao veio de C."],Color("91ddcf"))
				panel(Vector2(11940,2080),610,["GRAVACOES C / D","C: a ordem veio de A.","D: a ordem nao veio de D."],Color("91ddcf"))
				panel(Vector2(11020,660),720,["QUAL SETOR EMITIU A ORDEM FALSA?","Somente DUAS declaracoes sao verdadeiras.","Consulte as quatro gravacoes. Escolha o setor."],Color("a6cbc9"))
				for j in range(4):
					var p: Vector2=LOCK_PADS[j]
					var active: bool=(lock_mask&(1<<j))!=0
					var c: Color=Color("8ce3b5") if active else Color("8499aa")
					draw_line(p,Vector2(12480,p.y),c.darkened(0.4),6)
					draw_circle(p,60,Color(c,0.18))
					draw_arc(p,60,0,TAU,36,c,6)
					inscription(p+Vector2(-13,12),["A","B","C","D"][j],c,38)
				inscription(Vector2(12220,1370),"CENTRAL",Color("99c7c7"),33)
			5:
				draw_circle(Vector2(15500,1250),850,Color("2a2635"))
				for j in range(6):
					draw_arc(Vector2(15500,1250),300+j*100,0,TAU,48,hue.lightened(0.06),9)
				for x in range(x0+160,end,520):
					draw_colored_polygon(PackedVector2Array([Vector2(x,200),Vector2(x+90,200),Vector2(x+260,GROUND),Vector2(x+160,GROUND)]),Color("514052"))
					draw_rect(Rect2(x+105,400,230,68),Color("9a5453"))
					draw_rect(Rect2(x+135,425,170,18),Color("df9e74"))
				inscription(Vector2(14200,500),"NUCLEO // PROTOCOLO FINAL",Color("e3a98b"),34)
			6:
				draw_rect(Rect2(x0,0,float(z[1]),GROUND),Color("283b55"))
				draw_circle(Vector2(19050,420),230,Color("e3bf93"))
				for j in range(13):
					var x: float=float(x0)+j*260.0
					var h: float=550+float(posmod(j*7,5))*225.0
					draw_rect(Rect2(x,GROUND-h,225,h),Color("19283e"))
					for k in range(4):
						for row in range(5):
							draw_rect(Rect2(x+22+k*46,GROUND-h+85+row*120,22,32),Color("52687a"))
				draw_rect(Rect2(x0,1840,float(z[1]),660),Color("354252"))
				inscription(Vector2(19200,750),"AMANHECER",Color("f1cda0"),38)
		inscription(Vector2(area.position.x+150,235),str(z[2]),hue.lightened(0.65),35)

func draw_enemy(e) -> void:
	if e.role=="atrium_giant":
		var p: Vector2=e.pos
		var hue: Color=Color("c49b78") if e.flash>0 else Color("758697")
		var stride: float=sin(time*5.0)*20.0
		for side in [-1,1]:
			draw_line(p+Vector2(side*50,45),p+Vector2(side*68+stride*side,94),Color("3b4653"),29)
			draw_line(p+Vector2(side*58,-26),p+Vector2(side*102,42),hue,32)
		draw_colored_polygon(PackedVector2Array([p+Vector2(-70,-66),p+Vector2(70,-66),p+Vector2(92,12),p+Vector2(42,75),p+Vector2(-42,75),p+Vector2(-92,12)]),hue)
		draw_rect(Rect2(p-Vector2(49,37),Vector2(98,43)),Color("182934"))
		draw_line(p+Vector2(-32,-16),p+Vector2(32,-16),Color("f7ab6b"),9)
		draw_arc(p,110,0,TAU*clampf(e.hp/e.max_hp,0,1),42,Color("e4b178"),5)
		var cycle: float=fmod(giant_clock,4.8)
		if cycle<1.15:
			draw_arc(p,390,0,TAU,52,Color(1,0.39,0.18,0.4+cycle*0.3),4)
		return
	if e.role=="captain":
		var p: Vector2=e.pos
		draw_colored_polygon(PackedVector2Array([p+Vector2(48,0),p+Vector2(-26,-36),p+Vector2(-52,0),p+Vector2(-26,36)]),Color("b0a1a0"))
		draw_circle(p,20,Color("5b4b57"))
		draw_circle(p,10,Color("f39d71"))
		draw_arc(p,51,0,TAU*clampf(e.hp/e.max_hp,0,1),36,Color("f39d71"),4)
		if e.attack_windup>0:
			for angle in [-0.22,0.0,0.22]:
				draw_line(p,p+e.attack_aim.rotated(angle)*170,Color(1,0.5,0.3,0.55),3)
		return
	super.draw_enemy(e)
	if e.role=="courier":
		draw_arc(e.pos,e.radius+12,0,TAU,24,Color("eab86e"),4)

func _draw() -> void:
	super._draw()
	if not product_ready: return
	draw_set_transform(sd_draw_offset(),0,Vector2.ONE*sd_draw_scale())
	if chapter==3:
		var piston: Rect2=walls[piston_id].rect
		draw_rect(piston,Color("687986"))
		draw_rect(Rect2(piston.position+Vector2(16,piston.size.y-50),Vector2(piston.size.x-32,35)),Color("d89958"))
		for j in range(6):
			draw_line(piston.position+Vector2(15+j*24,piston.size.y-45),piston.position+Vector2(32+j*24,piston.size.y-15),Color("31323b"),7)
	if chapter==4:
		if not clue_a: draw_arc(CLUE_A,38,0,TAU,32,Color("91ddcf"),4)
		if not clue_b: draw_arc(CLUE_B,38,0,TAU,32,Color("91ddcf"),4)
	if boss_started and not boss_won:
		var b=boss_actor()
		if b!=null and b.boss_attack_mode=="charge" and b.attack_windup>0:
			draw_line(b.pos,b.pos+b.attack_aim*900,Color(1,0.45,0.2,0.26),b.radius*1.2)
			draw_line(b.pos,b.pos+b.attack_aim*900,Color("ffd19a"),5)
		if b!=null and boss_charge_left>0:
			draw_line(boss_charge_origin,b.pos,Color(1,0.6,0.35,0.5),80)
	if boss_won and pos.x>=16800:
		draw_rect(Rect2(16800,0,maxf(0,collapse_front-16800),GROUND),Color(0.5,0.19,0.12,0.22))
		for j in range(12):
			var y: float=float(j)*220.0+sin(time*4+j)*35
			draw_circle(Vector2(collapse_front+sin(time*3+j)*38,y),80,Color(0.72,0.29,0.13,0.16))
		draw_line(Vector2(collapse_front,0),Vector2(collapse_front,GROUND),Color(1,0.5,0.28,0.6),8)
	draw_set_transform(Vector2.ZERO)
	# Short non-blocking title treatment, never steals the player's controls.
	var viewport: Vector2=screen_size()
	if opening_clock<3.6 and chapter==0:
		var fade: float=clampf((3.6-opening_clock)*1.4,0,1)
		draw_rect(Rect2(0,viewport.y*0.24,viewport.x,94),Color(0.04,0.08,0.13,0.66*fade))
		inscription(Vector2(viewport.x*0.12,viewport.y*0.24+40),"CHARLIE HAD SCHOOL",Color(0.86,0.93,0.97,fade),34)
		inscription(Vector2(viewport.x*0.12,viewport.y*0.24+70),"CAPITULO I  /  A NOITE DA RUPTURA",Color(0.64,0.78,0.85,fade),21)
