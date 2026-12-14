extends "res://scripts/runtime/campaign_runtime.gd"
# Shared production presentation, physical hazards and discoveries.
var secrets: Array[Dictionary]=[]
var discovered: Dictionary={}
var secret_flash: float=0.0
var feedback_sounds: Array[AudioStreamWAV]=[]
var last_material_fx: float=-100.0
var rejection: Dictionary={}
var hazard_stopped: bool=false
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
var juice_last_audio: float=-100.0

func _ready() -> void:
	super._ready()
	for kind in range(5): feedback_sounds.append(make_feedback_sound(kind))
	for kind in range(4): juice_sounds.append(make_juice_sound(kind))

func reset() -> void:
	landmark_events.clear()
	reset_juice()
	last_material_fx=-100.0
	secrets.clear()
	discovered.clear()
	secret_flash=0.0
	rejection.clear()
	hazard_stopped=false
	super.reset()

func restore_checkpoint() -> void:
	landmark_events.clear()
	reset_juice()
	rejection.clear()
	hazard_stopped=false
	super.restore_checkpoint()
	for secret in secrets:
		if discovered.has(secret.id) and secret.wall>=0 and secret.kind=="floor":
			walls[secret.wall].alive=false
	secret_flash=0.0

func _physics_process(dt: float) -> void:
	if not presentation_open:
		tick_juice(dt)
		for i in range(landmark_events.size()-1,-1,-1):
			landmark_events[i].age+=dt
			if landmark_events[i].age>landmark_events[i].life: landmark_events.remove_at(i)
	hazard_stopped=false
	super._physics_process(dt)

func _draw() -> void:
	super._draw()
	draw_set_transform(sd_draw_offset(),0.0,Vector2.ONE*sd_draw_scale())
	draw_discoveries()
	draw_set_transform(Vector2.ZERO)

func boss_cue() -> Dictionary:
	return {}

func draw_boss_cue() -> void:
	pass

func boss_core_exposed(e) -> bool:
	return e.boss_layer==3

func map_region() -> Rect2:
	return Rect2(Vector2.ZERO,world_size)

func player_motion_segment(from: Vector2,to: Vector2) -> void:
	collect_along(from,to)

func discovery_open(secret: Dictionary) -> bool:
	if secret.kind=="flight": return true
	return secret.wall>=0 and not walls[secret.wall].alive

func update_discoveries(dt: float) -> void:
	secret_flash=maxf(0.0,secret_flash-dt)
	collect_along(pos,pos)

func mark_rejection(e, source: String) -> void:
	var id: int=e.get_instance_id()
	var previous: float=float(rejection.get(id,-100.0))
	if time-previous<0.18: return
	rejection[id]=time
	ring(e.pos,e.radius+12.0,Color("9aa9b5"))
	sound(impact_sound,-18.0,0.55)

func reflect_magnetic(e,direction: Vector2,safe_pos: Vector2) -> void:
	super.reflect_magnetic(e,direction,safe_pos)
	mark_rejection(e,"dash")

func electric_apply(e,amount: float,dt: float) -> void:
	if not combat_accepts(e,"electric"): mark_rejection(e,"electric")
	super.electric_apply(e,amount,dt)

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

func discovery_count() -> int:
	return discovered.size()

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

func landmark_event(at: Vector2,kind: String) -> void:
	if landmark_events.size()>=6: landmark_events.pop_front()
	landmark_events.append({"pos":at,"kind":kind,"age":0.0,"life":1.35 if kind=="victory" else 0.9})

func juice_wedge(tip: Vector2,tail: Vector2,axis: Vector2,fade: float) -> PackedVector2Array:
	if fade<0.10 or axis.length_squared()<0.001: return PackedVector2Array()
	var offset: Vector2=axis.orthogonal()*4.0*fade
	var points:=PackedVector2Array([tip,tail+offset,tail-offset])
	if absf((points[1]-points[0]).cross(points[2]-points[0]))<1.0: return PackedVector2Array()
	return points

func hurt(e,amount: float,impulse: Vector2=Vector2.ZERO,from_laser: bool=false,source: String="generic") -> void:
	var channel: String="laser" if from_laser else source
	if e.alive and amount>0.0 and not combat_accepts(e,channel) and not (e.role=="ram_guard" and e.seal_hp>0.0 and channel=="laser"):
		mark_rejection(e,channel)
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

func collect_along(from: Vector2,to: Vector2) -> void:
	for secret in secrets:
		if discovered.has(secret.id) or not discovery_open(secret): continue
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
			elif secret.kind=="move":
				draw_rect(r.grow(-5),Color("c1a87f"),false,3)
				for side in [-1,1]: draw_line(r.get_center()+Vector2(side*31,-14),r.get_center()+Vector2(side*31,14),Color("c1a87f"),6)
		elif not discovered.has(secret.id):
			var p: Vector2=secret.point
			var glow: float=0.5+0.2*sin(time*4.5)
			draw_circle(p,29,Color(1.0,0.80,0.38,glow*0.28))
			draw_discovery_artifact(p,str(secret.kind))

