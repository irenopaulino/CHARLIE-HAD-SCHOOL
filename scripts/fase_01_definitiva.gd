extends "res://scripts/runtime/world_runtime.gd"
# Campaign authored around the world's response to Charlie; no power changes.
const MAP_W: float = 316800.0
const MAP_H: float = 59400.0
const GROUND: float = 59000.0
const CELL: float = 4950.0
const CELLS: int = 64
const BOSS_START: float = 277200.0
const ZONE_NAMES = ["CONTENCAO","LOGISTICA","MOBILIZACAO","USINA","PESQUISA","LANCAMENTO","TORRE"]
const ZONE_END = [6,16,26,37,46,55,64]
const ZONE_COLORS = ["253c4e","344b50","474453","514632","294650","394254","35445c"]
# Individually placed set pieces, not kill quotas or automatically respawned waves.
# Cell, operation, player-facing cue.
const EVENTS = [
	[0,"breach","A CONTENCAO CAIU"],
	[1,"retreat","ELES ESTAO RECUANDO"],
	[2,"courier","O ALERTA ESTA A CAMINHO"],
	[3,"ambush","UNIDADES DE INTERCEPCAO"],
	[4,"drop","CARGA SOBRE A PASSAGEM"],
	[5,"swarm","A SEGURANCA PERDEU O CONTROLE"],
	[6,"convoy","UM COMBOIO ESTA EVACUANDO"],
	[7,"collapse","A CARGA DO EIXO PERDEU SUSTENTACAO"],
	[8,"carrier","TRANSPORTADORA EM MOVIMENTO"],
	[9,"duel","UM INTERCEPTADOR ACOMPANHA CHARLIE"],
	[10,"crossfire","O INTERCEPTADOR ATRAIU A DEMOLIDORA"],
	[11,"drop","O GUINDASTE ESTA SOBRE A ESCOLTA"],
	[13,"escort","A ESCOLTA PROTEGE A CARGA"],
	[15,"retreat","OS SOBREVIVENTES CORREM PARA O HANGAR"],
	[16,"swarm","A FROTA ESTA SENDO MOBILIZADA"],
	[18,"titan","A MAQUINA DE DEMOLICAO DESPERTOU"],
	[20,"crossfire","DUAS MAQUINAS DISPUTAM O ESPACO"],
	[21,"collapse","O HANGAR ESTA DESABANDO"],
	[22,"carrier","REFORCOS ESTAO ABANDONANDO O HANGAR"],
	[24,"duel","O INTERCEPTADOR CORTA O CAMINHO"],
	[25,"drop","A PASSARELA ESTA SOB PRESSAO"],
	[26,"patrol","A USINA AINDA ESTA EM OPERACAO"],
	[28,"pressure","REFRIGERACAO: OBSERVE O CIRCUITO"],
	[30,"titan","A DEMOLIDORA DEFENDE A TURBINA"],
	[31,"convoy","A CARGA EMERGE DA USINA"],
	[32,"ambush","OS GUARDAS PERDERAM A COBERTURA"],
	[34,"escort","A ENERGIA DO COLOSSO SEGUE PARA A TORRE"],
	[36,"drop","O DUTO DE MANUTENCAO ESTA EXPOSTO"],
	[37,"record","AQUI ESTUDAVAM CHARLIE"],
	[39,"counter","O CONTRAPESO SUSTENTA A PLATAFORMA"],
	[41,"patrol","AS CAMARAS ESTAO SENDO ESVAZIADAS"],
	[43,"record","PROTOCOLO DE RASTREAMENTO"],
	[44,"collapse","O EIXO DE PESQUISA CEDEU"],
	[45,"duel","A ULTIMA UNIDADE DE INTERCEPCAO"],
	[46,"convoy","A CENTRAL ESTA EVACUANDO"],
	[48,"carrier","A ULTIMA TRANSPORTADORA"],
	[49,"duel","A ESCOLTA CORTA O ESPACO AEREO"],
	[50,"crossfire","O COMPLEXO ESTA EM CONFLITO"],
	[52,"swarm","A DEFESA FOI MOBILIZADA"],
	[54,"escort","A TORRE ESTA PREPARANDO O COLOSSO"],
	[55,"warning","O GUARDIAO ESTA A SUBIR"]
]
var product_ready: bool = false
var chapter: int = 0
var seen: Dictionary = {}
var resolved: Dictionary = {}
var anchors: Dictionary = {}
var equipment: Dictionary = {}
var machinery: Dictionary = {}
var falling: Array[Dictionary] = []
var rival_runs: Dictionary = {}
var alarms: int = 0
var shipments: int = 0
var research_found: bool = false
var pressure_safe: bool = false
var counter_open: bool = false
var boss_started: bool = false
var boss_won: bool = false
var boss_charge_left: float = 0.0
var boss_charge_target: Vector2 = Vector2.ZERO
var boss_charge_origin: Vector2 = Vector2.ZERO
var boss_recovery: float = 0.0
var music_player: AudioStreamPlayer
var checkpoint_zone: int = 0

func sector(cell: int) -> int:
	for i in range(ZONE_END.size()):
		if cell < int(ZONE_END[i]): return i
	return 6

func cell_at(x: float) -> int:
	return clampi(floori(x / CELL),0,CELLS-1)

func mid(cell: int) -> float:
	# Continuous ascending spine, with local changes in elevation.
	return lerpf(50700.0,4300.0,float(cell)/63.0) + sin(float(cell)*0.53)*510.0

func half_height(cell: int) -> float:
	return [1800.0,2150.0,2650.0,2350.0,1950.0,2550.0,3200.0][sector(cell)]

func airspace(cell: int) -> Rect2:
	var h: float = half_height(cell)
	return Rect2(float(cell)*CELL,mid(cell)-h,CELL,h*2.0)

func safe_point(cell: int, local_x: float, dy: float = 0.0) -> Vector2:
	var r: Rect2 = airspace(cell)
	return Vector2(r.position.x+local_x,clampf(mid(cell)+dy,r.position.y+340.0,r.end.y-340.0))

func solid(r: Rect2) -> int:
	return structure(r)

func breakable(r: Rect2, material: int = 1, movable: bool = false) -> int:
	add_wall(r,material,movable)
	return walls.size()-1

func intact(id: int) -> bool:
	return id>=0 and id<walls.size() and bool(walls[id].alive)

func reset() -> void:
	product_ready=false
	super.reset()
	world_size=Vector2(MAP_W,MAP_H)
	world_floor=GROUND
	stage=1
	chapter=0
	checkpoint_zone=0
	seen.clear()
	resolved.clear()
	anchors.clear()
	equipment.clear()
	machinery.clear()
	falling.clear()
	rival_runs.clear()
	alarms=0
	shipments=0
	research_found=false
	pressure_safe=false
	counter_open=false
	boss_started=false
	boss_won=false
	boss_charge_left=0.0
	boss_recovery=0.0
	build_map()
	pos=safe_point(0,420.0)
	cam=(pos-PRESENTATION_REF*0.5).clamp(Vector2.ZERO,(world_size-PRESENTATION_REF).max(Vector2.ZERO))
	product_ready=true
	save_checkpoint()
	announce("SUJEITO 07 | A RUPTURA")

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


func build_map() -> void:
	# Physical contiguous corridor. Adjacent openings overlap by thousands of units.
	for cell in range(CELLS):
		var r: Rect2=airspace(cell)
		solid(Rect2(r.position.x,0,CELL,r.position.y))
		solid(Rect2(r.position.x,r.end.y,CELL,GROUND-r.end.y))
		# Distinct architectural shapes, preserving a wide connected central flight path.
		match sector(cell):
			0:
				solid(Rect2(r.position.x+1000,r.position.y+250,1600,90))
				solid(Rect2(r.position.x+2750,r.end.y-720,1150,100))
			1:
				solid(Rect2(r.position.x+800,r.end.y-440,2400,130))
				breakable(Rect2(r.position.x+3450,r.position.y+740,420,75),1)
			2:
				solid(Rect2(r.position.x+950,r.end.y-850,650,140))
				solid(Rect2(r.position.x+3500,r.position.y+700,800,90))
			3:
				solid(Rect2(r.position.x+550,r.position.y+500,900,100))
				solid(Rect2(r.position.x+3250,r.end.y-500,900,95))
			4:
				solid(Rect2(r.position.x+600,r.end.y-850,1100,85))
				solid(Rect2(r.position.x+3100,r.position.y+660,1200,90))
			5:
				breakable(Rect2(r.position.x+3500,r.end.y-800,500,90),1)
			6:
				breakable(Rect2(r.position.x+1900,r.end.y-650,500,90),2)
	# Only the initial cell is a genuine prison; its exit accepts all damage.
	var p: Vector2=safe_point(0,420)
	solid(Rect2(p.x-280,p.y-290,660,90))
	solid(Rect2(p.x-280,p.y+210,660,90))
	solid(Rect2(p.x-280,p.y-200,85,410))
	equipment["cell_door"]=breakable(Rect2(p.x+380,p.y-200,80,410),0)
	for entry in EVENTS:
		var cell: int=int(entry[0])
		var kind: String=str(entry[1])
		var q: Vector2=safe_point(cell,2750)
		if kind in ["drop","collapse"]:
			var support: int=breakable(Rect2(q.x-20,q.y-700,40,280),1)
			var load: int=breakable(Rect2(q.x-285,q.y-420,570,125),2)
			walls[load].fixed=true
			var cover: int=breakable(Rect2(q.x-285,q.y+580,570,110),1)
			machinery[str(cell)]={"type":"crane","support":support,"load":load,"cover":cover,"released":false,"landing":q.y+580,"p":q}
			if kind=="collapse":
				var second: Vector2=q+Vector2(1080,200)
				var s2: int=breakable(Rect2(second.x-20,second.y-920,40,280),1)
				var l2: int=breakable(Rect2(second.x-340,second.y-640,680,150),2)
				walls[l2].fixed=true
				var c2: int=breakable(Rect2(second.x-340,second.y+710,680,110),1)
				machinery[str(cell)+"b"]={"type":"crane","support":s2,"load":l2,"cover":c2,"released":false,"landing":second.y+710,"p":second,"offset":640.0}
		elif kind in ["convoy","carrier","escort"]:
			equipment["cargo_%d"%cell]=breakable(Rect2(q.x+390,q.y+490,105,75),1,true)
		elif kind in ["titan","crossfire","ambush","swarm"]:
			breakable(Rect2(q.x-300,q.y+240,170,70),1,true)
			breakable(Rect2(q.x+500,q.y-300,70,330),1)
		elif kind=="record":
			var cache: Vector2=safe_point(cell,3250,-1000)
			var cover: int=breakable(Rect2(cache.x-200,cache.y-110,70,220),0)
			secrets.append({"id":"record_%d"%cell,"wall":cover,"point":cache,"kind":"floor","chamber":Rect2(cache-Vector2(120,120),Vector2(240,240))})
	# Hydraulic circuit: releasing the bypass before the feed preserves the water
	# route; smashing the feed is faster but vents pressure into the lower lane.
	p=safe_point(28,2250)
	var feed: int=breakable(Rect2(p+Vector2(-440,-360),Vector2(100,100)),1)
	var drain: int=breakable(Rect2(p+Vector2(340,550),Vector2(100,100)),1)
	var shutter: int=solid(Rect2(p+Vector2(900,-510),Vector2(110,1020)))
	machinery["pressure"]={"type":"pressure","feed":feed,"drain":drain,"shutter":shutter,"p":p,"mode":"","vent":0.0}
	# Balanced lift: cutting the lock releases a counterweight. Breaking the
	# weight instead drops the lift. Neither outcome is a command-specific lock.
	p=safe_point(39,2350)
	var lock: int=breakable(Rect2(p+Vector2(-420,-630),Vector2(100,90)),1)
	var weight: int=breakable(Rect2(p+Vector2(-460,-220),Vector2(180,200)),2)
	var platform: int=solid(Rect2(p+Vector2(300,-440),Vector2(140,880)))
	machinery["counter"]={"type":"counter","lock":lock,"weight":weight,"platform":platform,"p":p,"mode":"","travel":0.0}

func actor(at: Vector2, kind: int, role: String, region: Rect2, hp: float = 0.0, radius: float = 0.0):
	var e=Alvo.new(at,kind)
	e.role=role
	e.region=region
	e.encounter=cell_at(at.x)
	if hp>0.0:
		e.hp=hp
		e.max_hp=hp
	if radius>0.0: e.radius=radius
	if not spawn_clear(at,e.radius):
		e.pos=spawn_position(region,kind,e.radius,enemies.size())
	e.attack=0.5+float(enemies.size()%4)*0.22
	enemies.append(e)
	return e

func find_actor(role: String):
	for e in enemies:
		if e.alive and e.role==role: return e
	return null

func prefix(e, role: String) -> bool:
	return e.role.begins_with(role)

func event_region(cell: int, extended: bool = false) -> Rect2:
	var r: Rect2=airspace(cell).grow(-160)
	if extended and cell<CELLS-1:
		r.size.x+=CELL*0.65
		var next: Rect2=airspace(cell+1)
		var top: float=maxf(r.position.y,next.position.y+160)
		var bottom: float=minf(r.end.y,next.end.y-160)
		r.position.y=top
		r.size.y=bottom-top
	return r

func spawn_flock(_cell: int, n: int, at: Vector2, role: String, region: Rect2) -> void:
	for i in range(n):
		var d:=Vector2(float(i%3)*128.0-128.0,floorf(float(i)/3.0)*135.0-140.0)
		actor((at+d).clamp(region.position+Vector2.ONE*70,region.end-Vector2.ONE*70),0 if i%2==0 else 3,role,region)

func activate(cell: int, kind: String, message: String) -> void:
	var id: String=str(cell)
	if seen.has(id): return
	seen[id]=true
	announce(message)
	var r: Rect2=event_region(cell,kind in ["duel","convoy","carrier","escort","retreat","courier"])
	var x: float=clampf(pos.x+650.0,r.position.x+400.0,r.end.x-400.0)
	var y: float=clampf(pos.y,r.position.y+500.0,r.end.y-500.0)
	var at:=Vector2(x,y)
	match kind:
		"breach":
			spawn_flock(cell,3,at,"retreat_%d"%cell,r)
		"retreat","courier":
			actor(at+Vector2(240,-80),3,"courier_%d"%cell,r,90)
			spawn_flock(cell,3,at+Vector2(-160,170),"guard_%d"%cell,r)
		"ambush":
			spawn_flock(cell,2,at+Vector2(-300,-260),"intercept_%d"%cell,r)
			spawn_flock(cell,2,at+Vector2(300,260),"intercept_%d"%cell,r)
		"swarm":
			spawn_flock(cell,9,at,"swarm_%d"%cell,r)
		"drop","collapse":
			var m: Dictionary=machinery[id]
			var q: Vector2=m.p
			spawn_flock(cell,4,q+Vector2(0,380),"guard_%d"%cell,r)
			if kind=="collapse":
				# A failing industrial module changes the fight even if Charlie does nothing.
				m["release_at"]=time+1.0
				machinery[id+"b"]["release_at"]=time+3.2
				spawn_flock(cell,3,q+Vector2(1100,300),"intercept_%d"%cell,r)
		"convoy","carrier","escort":
			var transport=actor(at+Vector2(270,-120),3,"transport_%d"%cell,r,620 if kind=="carrier" else 360,98 if kind=="carrier" else 65)
			transport.mass=8.0
			anchors[id]={"role":transport.role,"last":transport.pos,"end":r.end.x-240.0,"kind":"carrier" if kind=="carrier" else "convoy"}
			if kind=="carrier":
				var engine=actor(transport.pos+Vector2(-130,30),3,"propulsor_%d"%cell,r,190,42)
				engine.mass=6.0
				anchors[id]["engine"]=engine.role
			spawn_flock(cell,5 if kind=="carrier" else 3,at+Vector2(-20,-130),"escort_%d"%cell,r)
		"duel":
			var e=actor(at,3,"rival_%d"%cell,r,540,32)
			e.mass=2.3
		"titan","crossfire":
			var e=actor(at+Vector2(180,0),3,"titan_%d"%cell,r,720,125)
			e.mass=15.0
			if kind=="crossfire":
				var other=actor(at+Vector2(-430,180),3,"titanb_%d"%cell,r,540,105)
				other.mass=12.0
			else:
				spawn_flock(cell,4,at+Vector2(-200,250),"guard_%d"%cell,r)
		"patrol","pressure","counter":
			spawn_flock(cell,3,at,"guard_%d"%cell,r)
		"record":
			pass
		"warning":
			pass

func update_transports(_dt: float) -> void:
	for id in anchors:
		if resolved.has(id): continue
		var a: Dictionary=anchors[id]
		var e=find_actor(str(a.role))
		if e!=null:
			a.last=e.pos
			if a.has("engine"):
				var engine=find_actor(str(a.engine))
				if engine==null:
					hurt(e,e.hp,Vector2.DOWN*250.0,false,"environment")
					continue
				engine.pos=e.pos+Vector2(-130,30)
				engine.impact_lock=maxf(0.0,engine.impact_lock-_dt)
				engine.flash=maxf(0.0,engine.flash-_dt)
				engine.hit_pause=0.0
				engine.stun=maxf(0.0,engine.stun-_dt)
				electric_tick_recovery(engine,_dt)
			if e.pos.x>=float(a.end)-60.0:
				e.alive=false
				shipments+=1
				resolved[id]="escaped"
				if a.has("engine"):
					var engine=find_actor(str(a.engine))
					if engine!=null: engine.alive=false
				announce("A CARGA ALCANCOU A TORRE")
		else:
			resolved[id]="destroyed"
			if a.has("engine"):
				var engine=find_actor(str(a.engine))
				if engine!=null: engine.alive=false
			var point: Vector2=a.last
			if a.kind=="carrier":
				var cell: int=cell_at(point.x)
				var landing: float=airspace(cell).end.y-190.0
				falling.append({"p":point,"v":Vector2(140,0),"landing":landing,"radius":155.0,"id":id})
				announce("TRANSPORTADORA EM QUEDA")
			else:
				shock_world(point,270.0,140.0,null)
				announce("CARGA DE CONTENCAO DESTRUIDA")

func shock_world(point: Vector2, radius: float, force: float, origin) -> void:
	ring(point,radius,GOLD)
	juice_event(point,Vector2.DOWN,"monument",0.9,160,2,false)
	for w in walls:
		if w.alive and not w.fixed and w.rect.grow(radius).has_point(point):
			w.hp-=force
			if w.hp<=0.0: break_wall(w,(w.rect.get_center()-point).normalized(),1300.0,false)
	for e in enemies:
		if e==origin or not e.alive or e.pos.distance_to(point)>radius+e.radius: continue
		hurt(e,force,(e.pos-point).normalized()*minf(800.0,force*3.0),false,"environment")

func update_falling(dt: float) -> void:
	for i in range(falling.size()-1,-1,-1):
		var f: Dictionary=falling[i]
		var p: Vector2=f.p
		var v: Vector2=f.v
		var previous: Vector2=p
		v.y+=720.0*dt
		p+=v*dt
		f.p=p
		f.v=v
		var hits: Dictionary=f.get("hits",{})
		for e in enemies:
			if not e.alive or hits.has(e.get_instance_id()): continue
			if segment_distance(previous,p,e.pos)<float(f.radius)*0.75+e.radius:
				hits[e.get_instance_id()]=true
				hurt(e,180.0,Vector2.DOWN*500.0,false,"environment")
		f["hits"]=hits
		if not f.get("player_hit",false) and segment_distance(previous,p,pos)<float(f.radius)*0.65+PLAYER_R:
			f["player_hit"]=true
			hazard_damage(18.0,p)
		if p.y>=float(f.landing):
			shock_world(p,float(f.radius)+220.0,270.0,null)
			if pos.distance_to(p)<float(f.radius)+130.0: hazard_damage(18.0,p)
			falling.remove_at(i)

func hazard_damage(amount: float, at: Vector2) -> void:
	# Preserve dash protection for the newly authored physical encounters.
	if dash_travel_protected: return
	damage_player(amount,"hazard",at,pos)

func update_machinery(dt: float) -> void:
	for id in machinery:
		var m: Dictionary=machinery[id]
		var p: Vector2=m.p
		match str(m.type):
			"crane":
				if m.has("release_at") and time>=float(m.release_at) and intact(int(m.support)):
					break_wall(walls[int(m.support)],Vector2.DOWN,1300.0,false)
				if not m.released and not intact(int(m.support)):
					m.released=true
					walls[int(m.load)].fixed=false
					walls[int(m.load)].alive=false
					falling.append({"p":p+Vector2(0,-float(m.get("offset",420.0))),"v":Vector2.ZERO,"landing":float(m.landing),"radius":290.0,"id":id})
					announce("A CARGA PERDEU SUSTENTACAO")
			"pressure":
				if m.mode=="":
					if not intact(int(m.drain)) and intact(int(m.feed)):
						m.mode="drain_ready"
						announce("DESVIO ABERTO | ISOLE A ALIMENTACAO")
					elif not intact(int(m.feed)):
						m.mode="rupture"
						m.vent=4.0
						announce("RUPTURA | A PRESSAO VAI PARA O DUTO")
				if m.mode=="drain_ready" and not intact(int(m.feed)):
					m.mode="bypass"
					pressure_safe=true
					announce("FLUXO DESVIADO | REFRIGERACAO RESTAURADA")
				if m.mode in ["bypass","rupture"]:
					var w: Dictionary=walls[int(m.shutter)]
					var rect: Rect2=w.rect
					rect.position.y=move_toward(rect.position.y,p.y-1700.0,900.0*dt)
					w.rect=rect
					if absf(rect.position.y-(p.y-1700.0))<2.0: w.alive=false
				if float(m.vent)>0.0:
					m.vent=maxf(0.0,float(m.vent)-dt)
					var plume:=Rect2(p+Vector2(150,400),Vector2(1100,280))
					if plume.has_point(pos): hazard_damage(10.0,p+Vector2(150,500))
			"counter":
				if m.mode=="":
					if not intact(int(m.weight)):
						m.mode="fall"
						announce("CONTRAPESO ROMPIDO | PLATAFORMA DESCENDO")
					elif not intact(int(m.lock)):
						m.mode="lift"
						counter_open=true
						announce("TRAVA LIBERADA | CONTRAPESO DESCENDO")
				if m.mode!="":
					var w: Dictionary=walls[int(m.platform)]
					var rect: Rect2=w.rect
					var target: float=p.y-1950.0 if m.mode=="lift" else p.y+900.0
					rect.position.y=move_toward(rect.position.y,target,560.0*dt)
					w.rect=rect
					if absf(rect.position.y-target)<2.0: w.alive=false

func advance_stage(dt: float) -> void:
	if not product_ready: return
	var cell: int=cell_at(pos.x)
	chapter=sector(cell)
	for event in EVENTS:
		var c: int=int(event[0])
		var trigger: float=float(c)*CELL+650.0
		if c==0 and intact(int(equipment["cell_door"])): continue
		if absf(pos.x-trigger)<1550.0 or (player_before_tick.x<trigger and pos.x>=trigger):
			activate(c,str(event[1]),str(event[2]))
	update_transports(dt)
	update_rivals(dt)
	update_falling(dt)
	update_machinery(dt)
	update_discoveries(dt)
	if discovered.has("record_43") and not research_found:
		research_found=true
		announce("O COLOSSO CARREGA O RASTREADOR DE CHARLIE")
	# Retreating messengers actually carry the alarm. Killing them prevents backup.
	for e in enemies:
		if not e.alive: continue
		if prefix(e,"courier_") and e.pos.x>=e.region.end.x-160.0:
			e.alive=false
			alarms+=1
	# Keep distant actors dormant; retire completed operations without counting kills.
	for e in enemies:
		if e.alive and not prefix(e,"boss_") and e.role!="colossus" and e!=held and not e.throw_active and e.pos.x<pos.x-12500.0:
			if prefix(e,"transport_") or prefix(e,"courier_"): continue
			e.alive=false
	if chapter>checkpoint_zone and not boss_started:
		checkpoint_zone=chapter
		save_checkpoint()
	if pos.x>=BOSS_START and not boss_started:
		start_boss()
	if boss_started and not boss_won:
		update_colossus(dt)
	if boss_won:
		if pos.distance_to(exit_marker())<850.0 or (pos.x>=MAP_W-1900.0 and absf(pos.y-exit_marker().y)<1600.0):
			finished=true
			announce("CHARLIE ESTA LIVRE")
	if music_player!=null:
		var target: float=-15.0 if boss_started and not boss_won else -24.0
		music_player.volume_db=move_toward(music_player.volume_db,target,dt*4.0)

func static_environment_actor(e) -> bool:
	return prefix(e,"boss_part_") or prefix(e,"propulsor_") or (absf(e.pos.x-pos.x)>4600.0 and not prefix(e,"transport_") and not prefix(e,"courier_") and e.role!="colossus")

func update_enemies(dt: float) -> void:
	# The inherited scheduler counts windups before skipping inactive actors.
	# Cancel distant telegraphs first, so old encounters never reserve slots.
	for e in enemies:
		if e.alive and static_environment_actor(e) and e.attack_windup>0.0:
			enemy_cancel_attack(e)
	super.update_enemies(dt)

func combat_accepts(_e,_source: String) -> bool:
	return true

func dash_reflects(_e) -> bool:
	return false

func can_grab_target(e) -> bool:
	return e.role!="colossus" and not prefix(e,"boss_part_") and not prefix(e,"titan") and not prefix(e,"transport_") and not prefix(e,"propulsor_")

func enemy_motion_goal(e) -> Vector2:
	if prefix(e,"transport_") or prefix(e,"courier_"):
		var destination:=Vector2(e.region.end.x-100.0,e.region.get_center().y)
		return (destination-e.pos).limit_length(740.0 if prefix(e,"transport_") else 940.0)
	if prefix(e,"escort_"):
		var transport=find_actor(e.role.replace("escort_","transport_"))
		if transport!=null:
			var orbit: Vector2=Vector2.from_angle(time*0.85+e.phase)*155.0
			return (transport.pos+orbit-e.pos).limit_length(920.0)
		return (Vector2(e.region.end.x-100.0,e.region.get_center().y)-e.pos).limit_length(720.0)
	if prefix(e,"retreat_"):
		return (Vector2(e.region.end.x-120.0,e.region.get_center().y)-e.pos).limit_length(480.0)
	if prefix(e,"rival_"):
		if rival_runs.has(e.role): return Vector2.ZERO
		# Predict current motion only. Move between intercept and lateral retreat.
		var direction: Vector2=(pos-e.pos).normalized()
		var target: Vector2=pos+vel.limit_length(900.0)*0.32+direction.orthogonal()*sin(time*2.0+e.phase)*240.0
		return (target.clamp(e.region.position+Vector2.ONE*70,e.region.end-Vector2.ONE*70)-e.pos).limit_length(2100.0)
	if prefix(e,"titan"):
		return (pos-e.pos).limit_length(290.0)
	if prefix(e,"swarm_"):
		return (pos+Vector2.from_angle(e.phase+time)*110.0-e.pos).limit_length(450.0)
	if prefix(e,"intercept_"):
		return (pos+vel.limit_length(650.0)*0.4-e.pos).limit_length(750.0)
	if e.role=="colossus":
		if boss_charge_left>0.0: return Vector2.ZERO
		var forward: float=clampf(pos.x+420.0,BOSS_START+500.0,MAP_W-2400.0)
		var target: Vector2=Vector2(forward,mid(cell_at(forward)))
		if e.pos.distance_to(pos)<1000.0: target=pos+Vector2.from_angle(time*0.5)*420.0
		var speed: float=760.0 if find_actor("boss_part_drive")!=null else 340.0
		return (target-e.pos).limit_length(speed)
	return super.enemy_motion_goal(e)

func enemy_profile(e) -> Dictionary:
	var p: Dictionary=super.enemy_profile(e).duplicate()
	if prefix(e,"transport_") or prefix(e,"courier_") or prefix(e,"retreat_"):
		p.range=0.0
	elif prefix(e,"rival_"):
		p.windup=0.48
		p.recovery=1.6
		p.range=750.0
	elif prefix(e,"titan"):
		p.windup=1.0
		p.recovery=2.8
		p.range=850.0
	elif prefix(e,"swarm_"):
		p.recovery=2.6
		p.damage=2.0
	elif e.role=="colossus":
		p.range=1250.0
	return p

func enemy_fire_profile(e, profile: Dictionary) -> void:
	if prefix(e,"rival_"):
		rival_runs[e.role]={"direction":e.attack_aim,"left":0.38,"hit":false,"hits":{}}
		e.attack=2.0
		e.attack_wait=0.0
		e.attack_windup=0.0
		return
	if prefix(e,"titan"):
		var direction: Vector2=e.attack_aim
		var at: Vector2=e.pos+direction*240.0
		shock_world(at,230.0,115.0,e)
		if pos.distance_to(at)<245.0: hazard_damage(18.0,at)
		e.attack=2.8
		e.attack_wait=0.0
		e.attack_windup=0.0
		return
	super.enemy_fire_profile(e,profile)

func update_rivals(dt: float) -> void:
	for id in rival_runs.keys():
		var run: Dictionary=rival_runs[id]
		var e=find_actor(str(id))
		if e==null or e.stun>0.0 or e==held or e.throw_active:
			rival_runs.erase(id)
			continue
		var previous: Vector2=e.pos
		var direction: Vector2=run.direction
		e.vel=direction*3100.0
		move_actor(e,dt)
		if not run.hit and segment_distance(previous,e.pos,pos)<e.radius+PLAYER_R:
			run.hit=true
			hazard_damage(16.0,e.pos)
		for other in enemies:
			if other==e or not other.alive or run.hits.has(other.get_instance_id()): continue
			if segment_distance(previous,e.pos,other.pos)<e.radius+other.radius:
				run.hits[other.get_instance_id()]=true
				hurt(other,105.0,direction*350.0,false,"environment")
		for w in walls:
			if w.alive and not w.fixed and w.rect.grow(e.radius+18.0).has_point(e.pos):
				break_wall(w,direction,1550.0,false)
		run.left=float(run.left)-dt
		if run.left<=0.0 or previous.distance_to(e.pos)<1.0:
			rival_runs.erase(id)

func boss_zone() -> Rect2:
	return Rect2(BOSS_START,0,MAP_W-BOSS_START,GROUND)

func boss_spawn_position() -> Vector2:
	return safe_point(60,2600)

func exit_marker() -> Vector2:
	return safe_point(63,4100)

func start_boss() -> void:
	boss_started=true
	stage=5
	var e=actor(boss_spawn_position(),3,"colossus",boss_zone(),1450.0,155.0)
	e.mass=30.0
	e.boss_layer=0
	e.boss_layer_hp=e.hp
	var left=actor(e.pos+Vector2(-210,-60),3,"boss_part_arm",boss_zone(),320,68)
	var right=actor(e.pos+Vector2(210,70),3,"boss_part_drive",boss_zone(),340,72)
	left.mass=15.0
	right.mass=15.0
	if not pressure_safe:
		var shield=actor(e.pos+Vector2(0,-245),3,"boss_part_coil",boss_zone(),300,62)
		shield.mass=12.0
	var n: int=mini(4,alarms+shipments)
	if counter_open: n=maxi(0,n-2)
	if n>0:
		spawn_flock(60,n,e.pos+Vector2(0,400),"guard_60",event_region(60))
	save_checkpoint()
	announce("COLOSSO | DESTRUA O RASTREADOR")

func boss_choose_attack(e) -> void:
	var patterns: Array=["ram","pulse","sweep"]
	if find_actor("boss_part_arm")==null: patterns.erase("sweep")
	if find_actor("boss_part_coil")==null: patterns.erase("pulse")
	if patterns.size()==1: patterns.append("spread")
	e.boss_attack_mode=str(patterns[e.boss_pattern%patterns.size()])
	e.boss_pattern+=1
	e.attack_windup=0.95 if e.boss_attack_mode=="ram" else 1.15

func boss_fire(e) -> void:
	var mode: String=e.boss_attack_mode
	if mode=="ram":
		boss_charge_origin=e.pos
		boss_charge_target=e.pos+e.attack_aim*1050.0
		boss_charge_left=0.7
	elif mode=="pulse":
		shock_world(e.pos,510.0,125.0,e)
		if pos.distance_to(e.pos)<510.0: hazard_damage(22.0,e.pos)
	elif mode=="sweep":
		var tip: Vector2=e.pos+e.attack_aim*520.0
		shock_world(tip,290.0,170.0,e)
		if segment_distance(e.pos,tip,pos)<155.0: hazard_damage(24.0,e.pos)
	else:
		for angle in [-0.22,0.0,0.22]:
			fire_energy(e.pos+e.attack_aim*180.0,e.attack_aim.rotated(angle),700.0,7.0)
	e.attack=1.6
	e.attack_wait=0.0
	e.attack_windup=0.0
	e.boss_attack_mode=""
	boss_recovery=0.65

func hurt(e,amount: float,impulse: Vector2=Vector2.ZERO,from_laser: bool=false,source: String="generic") -> void:
	var was_alive: bool=e.alive
	# Destroying an attached part changes the attack repertoire, but every
	# weapon can still damage the central chassis directly.
	if e.role=="colossus" and boss_recovery>0.0: amount*=1.25
	super.hurt(e,amount,impulse,from_laser,source)
	if was_alive and not e.alive and prefix(e,"boss_part_"):
		announce("COMPONENTE DO COLOSSO DESTRUIDO")
		var b=boss_actor()
		if b!=null:
			b.boss_layer_hp=maxf(1.0,b.boss_layer_hp-100.0)
			b.hp=maxf(1.0,b.hp-100.0)

func update_colossus(dt: float) -> void:
	var b=boss_actor()
	if b==null:
		boss_won=true
		boss_charge_left=0.0
		for e in enemies:
			if prefix(e,"boss_part_") or e.role=="guard_60": e.alive=false
		announce("O RASTREADOR CAIU | A SUPERFICIE ESTA LIVRE")
		save_checkpoint()
		return
	boss_recovery=maxf(0.0,boss_recovery-dt)
	if boss_charge_left>0.0:
		boss_charge_left=maxf(0.0,boss_charge_left-dt)
		var old: Vector2=b.pos
		b.vel=(boss_charge_target-b.pos).limit_length(1600.0)
		move_actor(b,dt)
		if segment_distance(old,b.pos,pos)<b.radius+PLAYER_R: hazard_damage(24.0,b.pos)
		for w in walls:
			if w.alive and not w.fixed and w.rect.grow(b.radius).has_point(b.pos):
				break_wall(w,b.vel.normalized(),1600.0,false)
	for data in [["boss_part_arm",Vector2(-210,-60)],["boss_part_drive",Vector2(210,70)],["boss_part_coil",Vector2(0,-245)]]:
		var e=find_actor(str(data[0]))
		if e!=null:
			e.pos=b.pos+Vector2(data[1])
			e.impact_lock=maxf(0.0,e.impact_lock-dt)
			e.flash=maxf(0.0,e.flash-dt)
			e.hit_pause=0.0
			e.stun=maxf(0.0,e.stun-dt)
			electric_tick_recovery(e,dt)

func boss_cue() -> Dictionary:
	return {}

func objective_text() -> String:
	if finished: return "FASE CONCLUIDA"
	if boss_won: return "ALCANCE A SUPERFICIE"
	if boss_started: return "DESTRUA O COLOSSO"
	if intact(int(equipment.get("cell_door",-1))): return "ROMPA A CONTENCAO"
	return "ALCANCE A TORRE | "+str(ZONE_NAMES[chapter])

func objective_detail() -> String:
	if boss_started and not boss_won:
		var b=boss_actor()
		if b!=null: return "COLOSSO: %d%%"%roundi(100.0*b.hp/b.max_hp)
	return "%d%% DO COMPLEXO | CARGAS ESCAPARAM: %d"%[roundi(100.0*pos.x/MAP_W),shipments]

func objective_hint() -> String:
	var c: int=cell_at(pos.x)
	if c==28:
		if machinery["pressure"].mode=="drain_ready": return "DESVIO ABERTO; ISOLE A ALIMENTACAO"
		return "ABRIR O DESVIO ANTES DE CORTAR O FLUXO"
	if c==39: return "OBSERVE O PESO E A TRAVA"
	if boss_started and not boss_won and research_found: return "REGISTRO: DESTRUA OS COMPONENTES EXTERNOS"
	return ""

func objective_target() -> Vector2:
	if boss_won: return exit_marker()
	if boss_started:
		var b=boss_actor()
		if b!=null: return b.pos
	if intact(int(equipment.get("cell_door",-1))): return walls[int(equipment["cell_door"])].rect.get_center()
	var c: int=mini(CELLS-1,cell_at(pos.x)+1)
	return safe_point(c,850)

func map_region() -> Rect2:
	return Rect2(Vector2(clampf(pos.x-3500.0,0,MAP_W-7000.0),clampf(pos.y-2300.0,0,MAP_H-4600.0)),Vector2(7000,4600))

func save_checkpoint() -> void:
	super.save_checkpoint()
	if not product_ready: return
	checkpoint["campaign_state"]={"seen":seen.duplicate(true),"resolved":resolved.duplicate(true),"anchors":anchors.duplicate(true),"machinery":machinery.duplicate(true),"falling":falling.duplicate(true),"alarms":alarms,"shipments":shipments,"research":research_found,"pressure":pressure_safe,"counter":counter_open,"boss":boss_started,"won":boss_won,"zone":checkpoint_zone,"chapter":chapter,"discovered":discovered.duplicate(true)}

func restore_checkpoint() -> void:
	if checkpoint.has("campaign_state"):
		var s: Dictionary=checkpoint.campaign_state
		seen=s.seen.duplicate(true)
		resolved=s.resolved.duplicate(true)
		anchors=s.anchors.duplicate(true)
		machinery=s.machinery.duplicate(true)
		falling.assign(s.falling.duplicate(true))
		alarms=int(s.alarms)
		shipments=int(s.shipments)
		research_found=bool(s.research)
		pressure_safe=bool(s.pressure)
		counter_open=bool(s.counter)
		boss_started=bool(s.boss)
		boss_won=bool(s.won)
		checkpoint_zone=int(s.zone)
		chapter=int(s.chapter)
		discovered=s.discovered.duplicate(true)
		boss_charge_left=0.0
		boss_recovery=0.0
		rival_runs.clear()
	super.restore_checkpoint()

func inscription(at: Vector2, value: String, hue: Color, size: int=26) -> void:
	draw_string(ThemeDB.fallback_font,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,hue)

func draw_environment_backdrop(visible: Rect2) -> void:
	var first: int=cell_at(visible.position.x)
	var last: int=cell_at(visible.end.x)
	for c in range(first,last+1):
		var r: Rect2=airspace(c)
		var hue:=Color(str(ZONE_COLORS[sector(c)]))
		draw_rect(r,hue.darkened(0.45))
		# Readable functional landmarks; no new artistic direction.
		for x in range(int(r.position.x)+450,int(r.end.x),900):
			draw_line(Vector2(x,r.position.y+90),Vector2(x,r.end.y-90),hue,20)
			draw_line(Vector2(x,r.position.y+90),Vector2(x+500,r.position.y+620),hue.lightened(0.12),15)
		draw_line(Vector2(r.position.x,r.get_center().y+1050),Vector2(r.end.x,r.get_center().y+1050),hue.lightened(0.16),8)
		inscription(Vector2(r.position.x+180,r.get_center().y-180),str(ZONE_NAMES[sector(c)])+" // %02d"%c,hue.lightened(0.7),34)
	for id in machinery:
		var m: Dictionary=machinery[id]
		var p: Vector2=m.p
		if not visible.grow(1300.0).has_point(p): continue
		if m.type=="pressure":
			var hue: Color=Color("71c9d1") if m.mode in ["drain_ready","bypass"] else Color("c08a60")
			draw_polyline(PackedVector2Array([p+Vector2(-390,-310),p+Vector2(0,-310),p+Vector2(0,600),p+Vector2(390,600),p+Vector2(1100,600)]),hue,22)
			draw_line(p+Vector2(0,-310),p+Vector2(950,-310),Color("cc9875"),16)
			inscription(p+Vector2(-520,-400),"ALIMENTACAO",Color("e6b999"))
			inscription(p+Vector2(230,520),"DESVIO / DRENAGEM",Color("a6e1df"))
		elif m.type=="counter":
			draw_polyline(PackedVector2Array([p+Vector2(-370,-120),p+Vector2(-370,-800),p+Vector2(370,-800),walls[int(m.platform)].rect.get_center()]),Color("9baeb6"),12)
			inscription(p+Vector2(-520,-690),"TRAVA DO CABO",Color("e6c190"))
			inscription(p+Vector2(-590,40),"CONTRAPESO",Color("d2dce0"))
		elif m.type=="crane":
			draw_line(p+Vector2(-460,-700),p+Vector2(460,-700),Color("8797a1"),14)

func draw_enemy(e) -> void:
	if e.role=="colossus" or prefix(e,"titan") or prefix(e,"transport_") or prefix(e,"boss_part_") or prefix(e,"propulsor_"):
		var r: float=e.radius
		var p: Vector2=e.pos
		var c: Color=Color("b6c2c9") if e.flash>0.0 else Color("798e9e")
		if prefix(e,"transport_"):
			draw_rect(Rect2(p-Vector2(r,r*0.48),Vector2(r*2,r*0.96)),c)
			draw_line(p+Vector2(-r,0),p+Vector2(-r-45,0),Color("e6ad69"),14)
		else:
			draw_circle(p,r,c)
			draw_circle(p,r*0.65,Color("26343e"))
			draw_line(p-Vector2(r*0.5,0),p+Vector2(r*0.5,0),Color("ef8268"),9)
		draw_arc(p,r+8,0,TAU*clampf(e.hp/e.max_hp,0,1),36,GOLD,4)
		if prefix(e,"titan") and e.attack_windup>0.0:
			draw_line(p,p+e.attack_aim*240.0,Color(1,0.45,0.25,0.45),28)
			draw_arc(p+e.attack_aim*240.0,230.0,0,TAU,40,Color("ed9873"),4)
		return
	super.draw_enemy(e)
	if prefix(e,"rival_") and e.attack_windup>0.0:
		draw_line(e.pos,e.pos+e.attack_aim*1100.0,Color(1,0.5,0.28,0.35),45)
		draw_line(e.pos,e.pos+e.attack_aim*1100.0,Color("ffd299"),3)
	elif prefix(e,"rival_") and rival_runs.has(e.role):
		draw_line(e.pos,e.pos-Vector2(rival_runs[e.role].direction)*180.0,Color("ffab71"),12)

func _draw() -> void:
	super._draw()
	if not product_ready: return
	draw_set_transform(sd_draw_offset(),0,Vector2.ONE*sd_draw_scale())
	for f in falling:
		var p: Vector2=f.p
		var r: float=float(f.radius)
		draw_rect(Rect2(p-Vector2(r,r*0.25),Vector2(r*2,r*0.5)),Color("8396a5"))
		draw_line(p,p-Vector2(f.v)*0.1,Color("dcad72"),6)
	var pressure: Dictionary=machinery.get("pressure",{})
	if not pressure.is_empty() and float(pressure.vent)>0.0:
		draw_rect(Rect2(Vector2(pressure.p)+Vector2(150,400),Vector2(1100,280)),Color(0.9,0.65,0.42,0.24))
	var b=boss_actor()
	if b!=null and b.attack_windup>0.0:
		if b.boss_attack_mode=="ram" or b.boss_attack_mode=="sweep":
			var length: float=1050.0 if b.boss_attack_mode=="ram" else 520.0
			draw_line(b.pos,b.pos+b.attack_aim*length,Color(1,0.44,0.25,0.3),180)
			draw_line(b.pos,b.pos+b.attack_aim*length,Color("ffd299"),4)
		elif b.boss_attack_mode=="pulse":
			draw_arc(b.pos,510,0,TAU,64,Color("fca879"),6)
	draw_set_transform(Vector2.ZERO)
