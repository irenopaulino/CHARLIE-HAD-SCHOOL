extends "res://scripts/fase_01_expandida.gd"

# HISTORICAL REGRESSION FIXTURE ONLY. Never instantiate from the active campaign.
# Original campaign and P1 remain unchanged for comparison.
const WIDTH: float=18000.0
const TOP: float=300.0
const DOCK:=Vector2(2800,1450)
const FACTORY:=Vector2(4200,1370)
const RELAY:=Vector2(6350,1110)
const CARRIER_DOCK:=Vector2(9700,1440)
const PROJECTOR:=Vector2(13750,900)
const BOSS_HATCH:=Vector2(13920,1160)
const PADS: Array[Vector2]=[Vector2(8800,1100),Vector2(9190,1100),Vector2(8800,1700),Vector2(9190,1700)]
const BOSS_AREA:=Rect2(11200,600,3000,1600)
var product_ready: bool=false
var act: int=0
var courier_state: String="waiting"
var factory_state: String="waiting"
var factory_clock: float=0.0
var produced: int=0
var siege_state: String="waiting"
var relay_health: float=100.0
var pad_mask: int=0
var pad_contact: int=-1
var logic_solved: bool=false
var logic_errors: int=0
var boss_started: bool=false
var last_layer: int=0
var boss_won: bool=false
var support_id: int=-1
var falling_id: int=-1
var cover_ids: Array[int]=[]
var shelter_id: int=-1
var siege_shots: Array[Dictionary]=[]
var world_notice: String=""
var checkpoint_events: int=0
var carrier_state: String="waiting"
var projector_spawned: bool=false
var boss_reinforcements: int=0
var reinforcement_clock: float=0.0
var cover_lost: bool=false
var ambush_started: bool=false
var giant_state: String="waiting"
var bridge_support: int=-1
var bridge_deck: int=-1
var press_id: int=-1
var press_clock: float=0.0
var press_contact_wait: float=0.0
var demolition_support: int=-1
var demolition_load: int=-1
var demolition_panel: int=-1
var battery_started: bool=false
var rupture_started: bool=false
var evacuation_step: int=0
var evacuation_supports: Array[int]=[]
var evacuation_loads: Array[int]=[]
var escape_barriers: Array[int]=[]
var descent_hazards: Array[Rect2]=[]
const BALANCE_POINTS: Array[Vector2]=[Vector2(10480,1500),Vector2(10480,1700),Vector2(10480,1900)]
const BALANCE_PIVOT:=Vector2(10480,1240)
var balance_slot: int=0
var balance_contact: int=-1
var balance_distance: float=1.0
var balance_tilt: float=-0.24
var balance_settle: float=0.0
var balance_solved: bool=false
var archive_found: bool=false
var rupture_leak: float=0.0
var rupture_stopped: bool=false
var rupture_support: int=-1
var rupture_deck: int=-1
var exit_cleared: bool=false
var alarm_reinforced: bool=false
var industrial_raid: bool=false
var bridge_squad: bool=false
var escape_warning: int=0
var ambience_clock: float=0.0
var lockdown_started: bool=false
var lockdown_cleared: bool=false
var battery_cleared: bool=false
var exterior_started: bool=false
var escape_damage_wait: float=0.0

func reset() -> void:
	product_ready=false
	act=0
	courier_state="waiting"
	factory_state="waiting"
	factory_clock=0
	produced=0
	siege_state="waiting"
	relay_health=100
	pad_mask=0
	pad_contact=-1
	logic_solved=false
	logic_errors=0
	boss_started=false
	last_layer=0
	boss_won=false
	cover_ids.clear()
	siege_shots.clear()
	world_notice=""
	checkpoint_events=0
	carrier_state="waiting"
	projector_spawned=false
	boss_reinforcements=0
	reinforcement_clock=0
	cover_lost=false
	ambush_started=false
	giant_state="waiting"
	press_clock=0.0
	press_contact_wait=0.0
	battery_started=false
	rupture_started=false
	evacuation_step=0
	evacuation_supports.clear()
	evacuation_loads.clear()
	escape_barriers.clear()
	descent_hazards.clear()
	balance_slot=0
	balance_contact=-1
	balance_distance=1.0
	balance_tilt=-0.24
	balance_settle=0.0
	balance_solved=false
	archive_found=false
	rupture_leak=0.0
	rupture_stopped=false
	exit_cleared=false
	alarm_reinforced=false
	industrial_raid=false
	bridge_squad=false
	escape_warning=0
	ambience_clock=0.0
	lockdown_started=false
	lockdown_cleared=false
	battery_cleared=false
	exterior_started=false
	escape_damage_wait=0.0
	super.reset()
	# Retain original simulation/FX objects, not the room layout.
	walls.clear()
	enemies.clear()
	bullets.clear()
	gates.clear()
	relays.clear()
	secrets.clear()
	discovered.clear()
	discovery_circuits.clear()
	demolition_chain.clear()
	security_cores.clear()
	room=0
	room_done=false
	stage=1
	world_size=Vector2(WIDTH,2400)
	world_floor=LEVEL_FLOOR
	structure(Rect2(0,0,15880,TOP))
	# Hangar: objects can be thrown, smashed or ignored.
	for i in range(9):
		add_wall(Rect2(570+i*116,1950+float(i%3)*54,52,50),i%3,true)
	for x in [1150,2300,3350]:
		structure(Rect2(x,TOP,95,400))
	# Opening: vertical cover and a suspended passarela.
	structure(Rect2(1450,1260,220,58))
	structure(Rect2(1900,500,200,65))
	add_wall(Rect2(2180,700,42,380),1)
	bridge_support=walls.size()-1
	add_wall(Rect2(2110,1080,370,62),2)
	bridge_deck=walls.size()-1
	walls[bridge_deck].fixed=true
	# A physical security lockdown. The command unit controls the shutter,
	# and its mobile escort screens it rather than demanding a particular power.
	gate("lockdown",Rect2(3290,TOP,65,LEVEL_FLOOR-TOP),true)
	add_wall(Rect2(2770,1340,85,190),2)
	add_wall(Rect2(3060,760,85,170),1)
	# Separate vertical lanes: short bursts through openings, cover on both elevations.
	structure(Rect2(2850,1030,280,55))
	structure(Rect2(3110,1600,260,65))
	add_wall(Rect2(3420,840,48,270),1)
	add_wall(Rect2(3500,1550,260,46),0)
	for i in range(4):
		add_wall(Rect2(3820+float(i)*90.0,2020,60,58),i%3,true)
	# Industrial press: the visible piston and physical collider share one rect.
	structure(Rect2(4430,TOP,260,150))
	press_id=structure(Rect2(4470,470,180,350))
	# Optional demolition chamber, not a gate on the main route.
	structure(Rect2(4910,1940,50,260))
	structure(Rect2(5220,1940,50,260))
	add_wall(Rect2(4960,1940,260,38),1)
	demolition_panel=walls.size()-1
	add_wall(Rect2(5080,850,35,400),1)
	demolition_support=walls.size()-1
	add_wall(Rect2(5000,1250,220,84),2)
	demolition_load=walls.size()-1
	walls[demolition_load].fixed=true
	secrets.append({"id":"industrial_archive","room":0,"wall":demolition_panel,"point":Vector2(5090,2075),"kind":"floor","chamber":Rect2(4960,1978,260,222)})
	# A real suspended load: cutting/breaking the support releases it.
	add_wall(Rect2(4850,TOP,45,420),1)
	support_id=walls.size()-1
	add_wall(Rect2(4630,720,480,95),2)
	falling_id=walls.size()-1
	walls[falling_id].fixed=true
	for i in range(5):
		add_wall(Rect2(4660+i*88,2020,85,32),0)
	# Siege relay grants a short high route; losing it closes only that route.
	gate("shortcut",Rect2(6700,TOP,75,820),false)
	structure(Rect2(6700,1120,75,470))
	for x in [5680,7160]:
		structure(Rect2(x,TOP,100,440))
	# Optional sealed niche; destruction does not advance the campaign.
	structure(Rect2(7370,1900,50,300))
	structure(Rect2(7630,1900,50,300))
	add_wall(Rect2(7420,1900,210,38),1)
	secrets.append({"id":"siege_archive","room":0,"wall":walls.size()-1,"point":Vector2(7525,2060),"kind":"floor","chamber":Rect2(7420,1938,210,262)})
	# Optional investigation: three service tunnels, one open eastbound route.
	# Signs on the west approach and a second maintenance notice provide clues.
	structure(Rect2(7300,460,430,28))
	structure(Rect2(7300,635,430,28))
	structure(Rect2(7300,800,430,28))
	structure(Rect2(7730,TOP,65,160))
	structure(Rect2(7730,663,65,137))
	secrets.append({"id":"maintenance_map","room":0,"wall":-1,"point":Vector2(7685,555),"kind":"flight","chamber":Rect2(7400,488,330,147)})
	# Two distinct routes beyond the battery. The maintenance route bypasses
	# the active artillery shutter only if the player finds the archive.
	gate("battery_lower",Rect2(8310,830,60,LEVEL_FLOOR-830),true)
	gate("battery_upper",Rect2(8310,TOP,60,530),true)
	# Four physical circuit contacts with a deducible, reversible state.
	gate("logic",Rect2(10000,TOP,78,LEVEL_FLOOR-TOP),true)
	# A descending route with alternate vertical gaps and a visible corrosive sump.
	structure(Rect2(10200,TOP,100,720))
	structure(Rect2(10620,800,110,650))
	add_wall(Rect2(10380,1180,190,50),1)
	add_wall(Rect2(10830,1460,180,55),2)
	descent_hazards.append(Rect2(10280,2100,310,100))
	descent_hazards.append(Rect2(10730,2100,270,100))
	# Balance station: real gate responds to counterweight torque, not attack type.
	gate("balance",Rect2(11005,TOP,58,LEVEL_FLOOR-TOP),true)
	add_wall(Rect2(10885,TOP,38,420),1)
	rupture_support=walls.size()-1
	add_wall(Rect2(10760,720,260,64),2)
	rupture_deck=walls.size()-1
	walls[rupture_deck].fixed=true
	# Boss arena is genuinely open vertically; cover is lost in phases.
	gate("boss_in",Rect2(11100,TOP,80,LEVEL_FLOOR-TOP),false)
	gate("boss_out",Rect2(14250,TOP,80,LEVEL_FLOOR-TOP),true)
	for rect in [Rect2(11850,700,80,240),Rect2(12480,1650,100,200),Rect2(13150,700,80,240)]:
		cover_ids.append(structure(rect))
	# Exit: two lanes around a central structural column.
	structure(Rect2(14950,1050,220,460))
	add_wall(Rect2(15420,1870,120,95),1,true)
	shelter_id=structure(Rect2(15550,TOP,90,900))
	walls[shelter_id].alive=false
	# Real suspended debris for the escape; the center/lower lane remains open.
	for x in [14550.0,15150.0,15700.0]:
		add_wall(Rect2(x+85,TOP,32,420),1)
		evacuation_supports.append(walls.size()-1)
		add_wall(Rect2(x,720,205,75),2)
		evacuation_loads.append(walls.size()-1)
		walls[evacuation_loads[-1]].fixed=true
	# Breached exterior wall and exposed sky distinguish the final approach.
	structure(Rect2(15880,TOP,70,470))
	add_wall(Rect2(15880,770,70,410),1)
	# Beyond the breach, rooftops and collapsing exterior cover create
	# a real final flight rather than an immediate victory overlay.
	structure(Rect2(16220,1740,400,460))
	structure(Rect2(16800,1910,420,290))
	add_wall(Rect2(16540,1240,300,55),1)
	add_wall(Rect2(17140,1480,210,60),1)
	# Breakable barriers give a physical route change without forcing a power.
	for x in [14790.0,15780.0]:
		add_wall(Rect2(x,1130,55,410),0)
		escape_barriers.append(walls.size()-1)
	pos=Vector2(250,1450)
	cam=(pos-PRESENTATION_REF*0.5).clamp(Vector2.ZERO,(world_size-PRESENTATION_REF).max(Vector2.ZERO))
	product_ready=true
	for i in range(6):
		actor(Vector2(780+i*180,1050+float(i%3)*380),0 if i%2==0 else 3,"patrol",Rect2(80,TOP+40,4000,LEVEL_FLOOR-TOP-40))
	save_checkpoint()
	announce("ESCAPE DA INSTALACAO")

func actor(at: Vector2,kind: int,role: String,region: Rect2):
	var e=Alvo.new(at,kind)
	e.role=role
	e.encounter=stage
	e.region=region
	e.attack=0.85
	enemies.append(e)
	return e

func world_actor(role: String):
	for e in enemies:
		if e.alive and e.role==role: return e
	return null

func boss_zone() -> Rect2:
	return BOSS_AREA if product_ready else super.boss_zone()

func boss_spawn_position() -> Vector2:
	return Vector2(13400,1900) if product_ready else super.boss_spawn_position()

func boss_supply_rect() -> Rect2:
	return Rect2(11540,1850,54,48) if product_ready else super.boss_supply_rect()

func exit_marker() -> Vector2:
	return Vector2(17740,1540) if product_ready else super.exit_marker()

func static_environment_actor(e) -> bool:
	if product_ready and e.role in ["fabricator","field_projector","artillery","rupture_pump"]: return true
	return super.static_environment_actor(e)

func can_grab_target(target) -> bool:
	if product_ready and target.role in ["fabricator","field_projector","maintenance_giant","artillery","rupture_pump"]: return false
	return super.can_grab_target(target)

func enemy_profile(e) -> Dictionary:
	var profile: Dictionary=super.enemy_profile(e)
	if product_ready and e.role in ["courier","saboteur","carrier","maintenance_giant"]:
		profile=profile.duplicate()
		profile["range"]=0.0
	if product_ready and e.role in ["raider","bridge_interceptor","containment_guard"]:
		profile=profile.duplicate()
		profile["windup"]=0.72
		profile["recovery"]=1.65
	return profile

func enemy_motion_goal(e) -> Vector2:
	if product_ready:
		if e.role=="courier": return (DOCK-e.pos).limit_length(580.0)
		if e.role=="carrier": return (CARRIER_DOCK-e.pos).limit_length(460.0)
		if e.role=="colossus":
			var home:=Vector2(12800.0+sin(time*0.47)*700.0,1350.0+sin(time*0.63+float(e.boss_layer))*380.0)
			return (home-e.pos).limit_length(180.0+float(e.boss_layer)*45.0)
		if e.role=="maintenance_giant": return (Vector2(3220,920)-e.pos).limit_length(250.0)
		if e.role=="security_commander":
			var anchor:=Vector2(3070.0,1260.0+sin(time*0.74)*410.0)
			return (anchor-e.pos).limit_length(245.0)
		if e.role=="security_escort":
			var leader=world_actor("security_commander")
			if leader!=null:
				var radial: Vector2=(pos-leader.pos).normalized()
				var side: float=sin(e.phase+time*0.7)
				var screen: Vector2=leader.pos+radial*155.0+radial.orthogonal()*side*220.0
				return (screen-e.pos).limit_length(340.0)
		if e.role=="exterior_hunter":
			var approach:=Vector2(-130.0,sin(time*1.25+e.phase)*280.0)
			return (pos+approach-e.pos).limit_length(360.0)
		if e.role=="raider":
			var offset:=Vector2(sin(time*1.1+e.phase)*190.0,cos(time*0.8+e.phase)*260.0)
			return (pos+offset-e.pos).limit_length(320.0)
		if e.role=="bridge_interceptor":
			var anchor:=Vector2(6880.0,1250.0+sin(time+e.phase)*320.0)
			return ((pos+anchor)*0.5-e.pos).limit_length(280.0)
		if e.role=="ambush":
			var anchor:=Vector2(2450,clampf(e.pos.y,760.0,1800.0))
			if pos.x>2800: return (anchor-e.pos).limit_length(240.0)
			return (pos+Vector2(70,sin(time+e.phase)*160)-e.pos).limit_length(310.0)
		if e.role=="saboteur" and siege_state=="active":
			var delta: Vector2=RELAY-e.pos
			return delta.normalized()*clampf((delta.length()-150.0)*2.0,0,300)
		if e.role=="escort" and factory_state=="active":
			var target: Vector2=FACTORY+(pos-FACTORY).normalized()*180.0
			return (target-e.pos).limit_length(300.0)
	return super.enemy_motion_goal(e)

# All existing attack channels are valid in the product encounter.
# Layer thresholds now represent armor damage and changes in behavior, not power locks.
func combat_accepts(e,source: String) -> bool:
	if product_ready and e.role=="colossus": return true
	return super.combat_accepts(e,source)

func dash_reflects(e) -> bool:
	if product_ready and e.role=="colossus": return false
	return super.dash_reflects(e)

func actor_hit_center(e,source: String) -> Vector2:
	if product_ready and e.role=="colossus": return e.pos
	return super.actor_hit_center(e,source)

func actor_hit_radius(e,source: String) -> float:
	if product_ready and e.role=="colossus": return e.radius
	return super.actor_hit_radius(e,source)

func start_boss() -> void:
	super.start_boss()
	if not product_ready: return
	var boss=boss_actor()
	if boss!=null:
		boss.kind=3
		boss.pos=Vector2(13300,1450)
		boss.vel=Vector2.ZERO
	# The inherited supply is now ordinary cover ammunition, not a mandatory key.
	var index: int=boss_supply_index()
	if index>=0: walls[index].alive=true
	save_checkpoint()

func boss_cue() -> Dictionary:
	if not product_ready: return super.boss_cue()
	var e=boss_actor()
	if e==null: return {}
	return {"point":e.pos,"radius":e.radius,"layer":e.boss_layer,"control":0,"color":Color("ff966d"),"open":false,"window":0.0,"show_power":false,"title":"COLOSSO","instruction":"DESTRUA O GUARDIAO","timing":""}

func draw_boss_cue() -> void:
	if not product_ready:
		super.draw_boss_cue()
		return
	var e=boss_actor()
	if e==null: return
	var fraction: float=clampf(e.hp/e.max_hp,0,1)
	var at: Vector2=e.pos+Vector2(-100,-e.radius-30)
	draw_rect(Rect2(at,Vector2(200,12)),Color("26323d"))
	draw_rect(Rect2(at,Vector2(200*fraction,12)),Color("ff966d"))

func boss_core_exposed(e) -> bool:
	if product_ready and e.role=="colossus": return e.boss_layer==3
	return super.boss_core_exposed(e)

func boss_choose_attack(e) -> void:
	if not product_ready:
		super.boss_choose_attack(e)
		return
	var patterns: Array=["spread","missile","lane"]
	if e.boss_layer>=2: patterns=["lane","spread","missile","spread"]
	e.boss_attack_mode=patterns[e.boss_pattern%patterns.size()]
	e.boss_pattern+=1
	e.boss_lane_y=clampf(pos.y,BOSS_AREA.position.y+BOSS_LANE_HALF,BOSS_AREA.end.y-BOSS_LANE_HALF)
	e.attack_windup=0.85 if e.boss_attack_mode=="lane" else (0.70 if e.boss_attack_mode=="missile" else 0.55)

# The projector is a real destructible support, not another damage-type lock.
func hurt(e,amount: float,impulse: Vector2=Vector2.ZERO,from_laser: bool=false,source: String="generic") -> void:
	if product_ready and e.role=="security_commander":
		var guards: int=0
		for ally in enemies:
			if ally.alive and ally.role=="security_escort" and ally.pos.distance_to(e.pos)<390.0: guards+=1
		if guards>0: amount*=maxf(0.28,1.0-float(guards)*0.23)
	if product_ready and e.role=="colossus":
		# Frontal armor still takes damage; recovery and flanking reward positioning.
		if world_actor("field_projector")!=null: amount*=0.45
		if e.attack_windup>0.0 and (pos-e.pos).normalized().dot(e.attack_aim)>0.45: amount*=0.32
	super.hurt(e,amount,impulse,from_laser,source)

func update_boss_context(dt: float) -> void:
	if carrier_state=="delivered" and not projector_spawned:
		projector_spawned=true
		var p=actor(PROJECTOR,2,"field_projector",BOSS_AREA)
		p.hp=220
		p.max_hp=220
		p.radius=48
		p.mass=8
		signal_event(PROJECTOR,"O TRANSPORTE ALIMENTOU O ESCUDO AUXILIAR",Color("8fe9f1"))
	if siege_state=="lost" and not cover_lost:
		cover_lost=true
		var w: Dictionary=walls[cover_ids[0]]
		w.alive=false
		burst(w.rect.get_center(),Vector2.DOWN*180,Color("dfaf78"),15)
		signal_event(w.rect.get_center(),"A PONTE PERDIDA CORTOU A COBERTURA",Color("ffb372"))
	if factory_state=="active" and boss_reinforcements<8:
		reinforcement_clock+=dt
		var active: int=0
		for e in enemies:
			if e.alive and e.role=="factory_reinforcement": active+=1
		if reinforcement_clock>=2.8 and active<3:
			reinforcement_clock=0
			boss_reinforcements+=1
			var kind: int=3 if boss_reinforcements%2==0 else 0
			actor(BOSS_HATCH+Vector2(0,float(boss_reinforcements%3-1)*100),kind,"factory_reinforcement",BOSS_AREA)
			ring(BOSS_HATCH,80,Color("ffb372"))

func signal_event(at: Vector2,message: String,hue: Color) -> void:
	world_notice=message
	announce(message)
	ring(at,110,hue)
	burst(at,Vector2.UP*100,hue,12)
	sound(zap_sound,-10,0.8)

func phase_mark(value: int) -> void:
	if value<=act: return
	act=value
	checkpoint_events+=1
	save_checkpoint()

func advance_stage(dt: float) -> void:
	if not product_ready:
		super.advance_stage(dt)
		return
	update_discoveries(dt)
	update_product_ambience(dt)
	if not archive_found and discovered.has("maintenance_map"):
		archive_found=true
		set_gate("battery_upper",false)
		signal_event(Vector2(7685,555),"ARQUIVO DE MANUTENCAO ENCONTRADO",Color("83dab4"))
		save_checkpoint()
	if courier_state=="waiting" and pos.x>=900:
		courier_state="flying"
		actor(Vector2(1500,1450),3,"courier",Rect2(100,TOP+50,3100,LEVEL_FLOOR-TOP-50))
		signal_event(Vector2(1500,1450),"INTERCEPTE O ALERTA",Color("ffb372"))
	if courier_state=="flying":
		var drone=world_actor("courier")
		if drone==null:
			courier_state="intercepted"
			signal_event(pos,"ALERTA INTERROMPIDO",Color("83dab4"))
		elif drone!=held and drone.pos.distance_to(DOCK)<40:
			courier_state="sent"
			drone.alive=false
			signal_event(DOCK,"REFORCOS ACIONADOS",Color("ff805f"))
	if ambush_started and courier_state=="sent" and not alarm_reinforced:
		alarm_reinforced=true
		for i in range(2):
			actor(Vector2(2780,980+float(i)*620.0),3,"ambush",Rect2(1700,TOP+40,1450,LEVEL_FLOOR-TOP-40))
	if not ambush_started and pos.x>=1700:
		ambush_started=true
		var count: int=5 if courier_state=="sent" else 3
		alarm_reinforced=courier_state=="sent"
		for i in range(count):
			actor(Vector2(2500+float(i%2)*110,760+float(i%3)*430),3,"ambush",Rect2(1700,TOP+40,1450,LEVEL_FLOOR-TOP-40))
		signal_event(Vector2(2500,1190),"A SEGURANCA BLOQUEIA A FUGA",Color("ffb372"))
	if giant_state=="waiting" and pos.x>=1850:
		giant_state="crossing"
		var machine=actor(Vector2(1900,920),3,"maintenance_giant",Rect2(1650,740,1800,380))
		machine.radius=125.0
		machine.mass=24.0
		machine.hp=900.0
		machine.max_hp=900.0
		signal_event(machine.pos,"MAQUINA DE MANUTENCAO EM MOVIMENTO",Color("e2bb87"))
	if giant_state=="crossing":
		var machine=world_actor("maintenance_giant")
		if machine==null:
			giant_state="destroyed"
		elif machine.pos.x>=2080 and walls[bridge_support].alive:
			break_wall(walls[bridge_support],Vector2.RIGHT,800.0,false)
		if machine!=null and machine.pos.x>=3190:
			giant_state="passed"
	if not walls[bridge_support].alive and walls[bridge_deck].alive and walls[bridge_deck].fixed:
		release_product_load(bridge_deck)
		signal_event(walls[bridge_deck].rect.get_center(),"PASSARELA ROMPIDA",Color("e2bb87"))
	if not lockdown_started and pos.x>=2310:
		lockdown_started=true
		var commander=actor(Vector2(3080,1250),3,"security_commander",Rect2(2300,TOP+60,960,LEVEL_FLOOR-TOP-60))
		commander.hp=520.0
		commander.max_hp=520.0
		commander.radius=54.0
		commander.mass=5.0
		for i in range(4):
			actor(Vector2(2860+float(i%2)*230.0,790+float(i)*350.0),3,"security_escort",Rect2(2300,TOP+45,960,LEVEL_FLOOR-TOP-45))
		signal_event(Vector2(3290,1250),"BLOQUEIO DE SEGURANCA - COMANDO EM CAMPO",Color("ffb372"))
		save_checkpoint()
	if lockdown_started and not lockdown_cleared and world_actor("security_commander")==null:
		lockdown_cleared=true
		set_gate("lockdown",false)
		signal_event(Vector2(3290,1250),"COMANDO NEUTRALIZADO - ROTA LIBERADA",Color("83dab4"))
		save_checkpoint()
	update_industrial_press(dt)
	if not walls[demolition_support].alive and walls[demolition_load].alive and walls[demolition_load].fixed:
		release_product_load(demolition_load)
	if factory_state=="waiting" and pos.x>=2700:
		factory_state="active"
		var f=actor(FACTORY,2,"fabricator",Rect2(3500,TOP+50,1600,LEVEL_FLOOR-TOP-50))
		f.hp=300
		f.max_hp=300
		f.radius=65
		f.mass=12
		for i in range(3 if courier_state=="sent" else 2):
			actor(Vector2(3720+i*180,1020+float(i%2)*650),3,"escort",Rect2(3000,TOP+50,3000,LEVEL_FLOOR-TOP-50))
		signal_event(FACTORY,"A FABRICA ESTA PRODUZINDO ROBOS",Color("ffb372"))
		phase_mark(1)
	if not industrial_raid and pos.x>=3550:
		industrial_raid=true
		for i in range(4):
			actor(Vector2(4070+float(i%2)*460.0,960+float(i%3)*480.0),3 if i%2==0 else 0,"raider",Rect2(3350,TOP+45,2000,LEVEL_FLOOR-TOP-45))
		signal_event(Vector2(4250,1400),"PATRULHA INDUSTRIAL EM INTERCEPTACAO",Color("ffb372"))
	if factory_state=="active":
		if world_actor("fabricator")==null:
			factory_state="destroyed"
			signal_event(FACTORY,"PRODUCAO INTERROMPIDA",Color("83dab4"))
			save_checkpoint()
		else:
			factory_clock+=dt
			if factory_clock>=1.8 and produced<10:
				factory_clock=0
				produced+=1
				actor(FACTORY+Vector2(100,float(produced%3-1)*120),3,"interceptor",Rect2(3000,TOP+50,6200,LEVEL_FLOOR-TOP-50))
				ring(FACTORY,65,Color("ffb372"))
	# Actual physical dependency; the load falls using the inherited solver.
	if not walls[support_id].alive and walls[falling_id].alive and walls[falling_id].fixed:
		walls[falling_id].fixed=false
		walls[falling_id].movable=true
		walls[falling_id].flying=true
		walls[falling_id].vel=Vector2.ZERO
		walls[falling_id].throw_hits={}
		juice_event(walls[falling_id].rect.get_center(),Vector2.DOWN,"monument",1,145,2,false)
		landmark_event(walls[falling_id].rect.get_center(),"collapse")
		sound(impact_sound,-7,0.65)
	if siege_state=="waiting" and pos.x>=5200:
		siege_state="active"
		for i in range(4):
			actor(Vector2(5750+i*140,800+float(i%2)*620),3,"saboteur",Rect2(5200,TOP+50,1600,LEVEL_FLOOR-TOP-50))
		signal_event(RELAY,"ROBOS ATACAM A PONTE AEREA",Color("ffb372"))
		phase_mark(2)
	if siege_state=="active":
		var attackers: int=0
		for e in enemies:
			if not e.alive or e.role!="saboteur": continue
			attackers+=1
			if e==held or e.throw_active or e.stun>0 or e.pos.distance_to(RELAY)>220 or line_blocked(e.pos,RELAY): continue
			# These are real objective shots, not the ordinary shots aimed at Charlie.
			if e.attack<=0:
				e.attack=0.9
				siege_shots.append({"pos":e.pos,"vel":(RELAY-e.pos).normalized()*500.0,"life":1.0})
		if relay_health<=0:
			siege_state="lost"
			# Never materialize a solid collider on the player.
			if not walls[gates["shortcut"]].rect.grow(PLAYER_R+10).has_point(pos): set_gate("shortcut",true)
			signal_event(RELAY,"PONTE AEREA PERDIDA",Color("ff805f"))
			save_checkpoint()
		elif attackers==0:
			siege_state="saved"
			signal_event(RELAY,"PONTE AEREA PRESERVADA",Color("83dab4"))
			save_checkpoint()
	# A delayed closure must actually happen once the player clears its volume.
	if siege_state=="lost" and not gate_closed("shortcut") and not walls[gates["shortcut"]].rect.grow(PLAYER_R+10).has_point(pos):
		set_gate("shortcut",true)
		save_checkpoint()
	if not bridge_squad and pos.x>=6600:
		bridge_squad=true
		for i in range(3):
			actor(Vector2(7030+float(i)*120.0,1000+float(i)*380.0),3,"bridge_interceptor",Rect2(6250,TOP+40,1800,LEVEL_FLOOR-TOP-40))
	# The moving supply transport is an optional interception with a consequence
	# at the final encounter, unlike a checkmark that opens a door.
	if carrier_state=="waiting" and pos.x>=6250:
		carrier_state="moving"
		var carrier=actor(Vector2(7350,900),3,"carrier",Rect2(7000,TOP+50,3000,LEVEL_FLOOR-TOP-50))
		carrier.hp=180
		carrier.max_hp=180
		carrier.radius=31
		carrier.mass=2.4
		signal_event(carrier.pos,"TRANSPORTE DE ESCUDO EM FUGA",Color("ffb372"))
	if carrier_state=="moving":
		var carrier=world_actor("carrier")
		if carrier==null:
			carrier_state="intercepted"
			signal_event(pos,"SUPRIMENTO INIMIGO INTERROMPIDO",Color("83dab4"))
		elif carrier!=held and carrier.pos.distance_to(CARRIER_DOCK)<40:
			carrier_state="delivered"
			carrier.alive=false
			signal_event(CARRIER_DOCK,"SUPRIMENTO ENTREGUE AO COLOSSO",Color("ff805f"))
	# If Charlie leaves, the result persists. No mandatory extermination.
	if not battery_started and pos.x>=6900:
		battery_started=true
		for p in [Vector2(7850,780),Vector2(8040,1630)]:
			var turret=actor(p,2,"artillery",Rect2(7350,TOP+50,1500,LEVEL_FLOOR-TOP-50))
			turret.radius=48.0
			turret.hp=220.0
			turret.max_hp=220.0
			turret.mass=8.0
			# Negative phase is a ready-to-acquire marker, saved by existing actor snapshots.
			turret.phase=-1.0
	if battery_started:
		update_artillery(dt)
		if not battery_cleared and world_actor("artillery")==null:
			battery_cleared=true
			set_gate("battery_lower",false)
			signal_event(Vector2(8310,1400),"ARTILHARIA NEUTRALIZADA - PASSAGEM LIVRE",Color("83dab4"))
			save_checkpoint()
	if pos.x>=7900: phase_mark(3)
	if logic_solved and not rupture_started and pos.x>=10180:
		rupture_started=true
		for i in range(3):
			actor(Vector2(10920-float(i%2)*160,650+float(i)*320),3,"containment_guard",Rect2(10100,TOP+40,1100,LEVEL_FLOOR-TOP-40))
		var pump=actor(Vector2(10820,1980),2,"rupture_pump",Rect2(10680,1650,310,550))
		pump.radius=46.0
		pump.mass=8.0
		pump.hp=180.0
		pump.max_hp=180.0
		break_wall(walls[rupture_support],Vector2.DOWN,650.0,false)
		release_product_load(rupture_deck)
		signal_event(Vector2(10830,1100),"CONTENCAO EM RUPTURA",Color("ff805f"))
		save_checkpoint()
	if logic_solved and not boss_started:
		update_balance(dt)
		update_rupture(dt)
	if not logic_solved:
		update_logic()
	if logic_solved and balance_solved and not boss_started and pos.x>=11240:
		boss_started=true
		# Let pursuing enemies remain; only the boss arena door closes behind.
		act=4
		start_boss()
	if boss_started and not boss_won:
		update_boss_context(dt)
		var boss=boss_actor()
		if boss==null:
			boss_won=true
			act=5
			stage=1
			set_gate("boss_in",false)
			set_gate("boss_out",false)
			health=HEALTH_MAX
			# Exit structure closes the upper lane, lower route remains clear.
			# Do not materialize a new solid wall on top of the player.
			if not walls[shelter_id].rect.grow(PLAYER_R+8.0).has_point(pos): walls[shelter_id].alive=true
			signal_event(Vector2(14300,1600),"COLOSSO DESTRUIDO - EVACUE",Color("83dab4"))
			save_checkpoint()
		elif boss.boss_layer>last_layer:
			for i in range(last_layer,mini(boss.boss_layer,cover_ids.size())):
				var w: Dictionary=walls[cover_ids[i]]
				if w.alive:
					w.alive=false
					burst(w.rect.get_center(),Vector2.DOWN*200,Color("e2bb87"),20)
					landmark_event(w.rect.get_center(),"collapse")
			last_layer=boss.boss_layer
			save_checkpoint()
	if boss_won:
		update_evacuation()
		update_escape_hazards(dt)
		if not exterior_started and pos.x>=16030:
			exterior_started=true
			for i in range(4):
				actor(Vector2(16400+float(i)*190.0,950+float(i%3)*390.0),3,"exterior_hunter",Rect2(15890,100,2050,LEVEL_FLOOR-100))
			signal_event(Vector2(16400,1200),"EXTERIOR - ULTIMA PERSEGUICAO",Color("ffb372"))
			save_checkpoint()
	if boss_won and pos.x>=exit_marker().x:
		exit_cleared=true
		finished=true
		stage=7
		vel=Vector2.ZERO
		announce("FASE CONCLUIDA")

# Counterweight stays on a captive rail: contact with one of three
# mechanical detents changes the lever arm. No cargo-fetch objective.
func update_balance(dt: float) -> void:
	if balance_solved: return
	var contact: int=-1
	for i in range(BALANCE_POINTS.size()):
		if pos.distance_to(BALANCE_POINTS[i])<58.0:
			contact=i
			break
	if contact>=0 and contact!=balance_contact:
		balance_slot=contact
		balance_settle=0.0
		ring(BALANCE_POINTS[contact],68,Color("e5ca9a"))
		sound(impact_sound,-16.0,1.1)
	balance_contact=contact
	balance_distance=move_toward(balance_distance,float(balance_slot+1),2.8*dt)
	var net: float=4.0-2.0*balance_distance
	balance_tilt=move_toward(balance_tilt,clampf(-net*0.12,-0.30,0.30),1.2*dt)
	if absf(net)<0.06 and absf(balance_tilt)<0.035:
		balance_settle+=dt
		if balance_settle>=0.40:
			balance_solved=true
			set_gate("balance",false)
			signal_event(BALANCE_PIVOT,"COMPORTA EQUILIBRADA - PASSAGEM LIVRE",Color("83dab4"))
			save_checkpoint()
	else:
		balance_settle=0.0

func update_rupture(dt: float) -> void:
	if not rupture_started: return
	if not rupture_stopped and world_actor("rupture_pump")==null:
		rupture_stopped=true
		signal_event(Vector2(10820,1980),"VAZAMENTO INTERROMPIDO",Color("83dab4"))
		save_checkpoint()
	if rupture_stopped: rupture_leak=move_toward(rupture_leak,0.0,80.0*dt)
	else: rupture_leak=minf(rupture_leak+dt*24.0,170.0)
	# The exact visible volume is also the contact volume, including a swept check.
	for hazard in descent_hazards:
		var wet:=Rect2(hazard.position-Vector2(0,rupture_leak),hazard.size+Vector2(0,rupture_leak))
		var bounds: Rect2=wet.grow(PLAYER_R)
		var travel: Vector2=pos-player_before_tick
		var distance: float=ray_rect(player_before_tick,travel.normalized(),bounds,travel.length()) if travel.length()>0.01 else -1.0
		if bounds.has_point(pos) or bounds.has_point(player_before_tick) or distance>=0.0:
			damage_player(16.0,"hazard",wet.get_center(),pos)
			break

func update_product_ambience(dt: float) -> void:
	ambience_clock=maxf(0.0,ambience_clock-dt)
	if ambience_clock>0.0: return
	if boss_won:
		ambience_clock=2.6
		sound(impact_sound,-20.0,0.55)
	elif pos.x<3000 and courier_state=="sent":
		ambience_clock=3.0
		sound(zap_sound,-22.0,0.65)
	elif pos.x>=2700 and pos.x<5200 and factory_state=="active":
		ambience_clock=1.9
		sound(impact_sound,-26.0,0.8)
	elif rupture_started and not rupture_stopped and not boss_started:
		ambience_clock=3.2
		sound(zap_sound,-24.0,0.5)
	else: ambience_clock=1.0

func update_artillery(dt: float) -> void:
	var missiles: int=0
	for b in bullets:
		if b.get("missile",false): missiles+=1
	for e in enemies:
		if not e.alive or e.role!="artillery": continue
		var visible: bool=presentation_attack_visible(e.pos) and e.pos.distance_to(pos)<950.0
		if not visible:
			e.attack_windup=0.0
			continue
		e.attack=maxf(0.0,e.attack-dt)
		if e.attack_windup>0.0:
			e.attack_windup=maxf(0.0,e.attack_windup-dt)
			if e.attack_windup<=0.0:
				if missiles<2:
					fire_missile(e.pos+e.attack_aim*(e.radius+8.0),e.attack_aim)
					missiles+=1
				e.attack=2.6
		elif e.attack<=0.0 and not line_blocked(e.pos,pos):
			e.attack_aim=(pos-e.pos).normalized()
			e.attack_windup=0.85

func update_evacuation() -> void:
	# Advance by proximity to a visible failing structure, not elapsed time.
	for i in range(evacuation_supports.size()):
		var threshold: float=14500.0+float(i)*570.0
		if pos.x>=threshold-420.0 and escape_warning<=i:
			escape_warning=i+1
			ring(walls[evacuation_loads[i]].rect.get_center(),95,Color("ffb372"))
			sound(zap_sound,-17.0,0.65)
		if pos.x<threshold: continue
		var support: Dictionary=walls[evacuation_supports[i]]
		if support.alive: break_wall(support,Vector2.DOWN,700.0,false)
		if walls[evacuation_loads[i]].alive and walls[evacuation_loads[i]].fixed:
			release_product_load(evacuation_loads[i])
			evacuation_step=maxi(evacuation_step,i+1)
			if i<escape_barriers.size():
				var barrier: Dictionary=walls[escape_barriers[i]]
				if barrier.alive: break_wall(barrier,Vector2.DOWN,700.0,false)
			signal_event(walls[evacuation_loads[i]].rect.get_center(),"ESTRUTURA CEDENDO",Color("ffb372"))

func update_escape_hazards(dt: float) -> void:
	escape_damage_wait=maxf(0.0,escape_damage_wait-dt)
	if escape_damage_wait>0.0: return
	for index in evacuation_loads:
		var w: Dictionary=walls[index]
		if not w.alive or not w.flying or w.vel.length()<160.0: continue
		if w.rect.grow(PLAYER_R).has_point(pos):
			escape_damage_wait=0.7
			damage_player(18.0,"hazard",w.rect.get_center(),pos)
			return

func release_product_load(index: int) -> void:
	var w: Dictionary=walls[index]
	w.fixed=false
	w.movable=true
	w.flying=true
	w.vel=Vector2.ZERO
	w.throw_hits={}
	juice_event(w.rect.get_center(),Vector2.DOWN,"monument",0.85,100,2,false)
	landmark_event(w.rect.get_center(),"collapse")
	sound(impact_sound,-8,0.7)

func update_industrial_press(dt: float) -> void:
	if absf(pos.x-4560.0)>1400.0: return
	press_clock=fposmod(press_clock+dt,4.8)
	press_contact_wait=maxf(0.0,press_contact_wait-dt)
	var target_y: float=470.0
	if press_clock>=1.2 and press_clock<2.6: target_y=1080.0
	var w: Dictionary=walls[press_id]
	var before: Rect2=w.rect
	var after: Rect2=before
	after.position.y=move_toward(before.position.y,target_y,440.0*minf(dt,0.05))
	if is_equal_approx(after.position.y,before.position.y): return
	var sweep: Rect2=before.merge(after)
	if sweep.grow(PLAYER_R+1.0).has_point(pos):
		if after.position.y>before.position.y and press_contact_wait<=0.0:
			press_contact_wait=0.7
			damage_player(14.0,"hazard",before.get_center(),pos)
		return
	for e in enemies:
		if e.alive and sweep.grow(float(e.radius)).has_point(e.pos): return
	for i in range(walls.size()):
		if i==press_id: continue
		var other: Dictionary=walls[i]
		if other.alive and other.movable and sweep.intersects(other.rect): return
	w.rect=after

func update_logic() -> void:
	var contact: int=-1
	for i in range(PADS.size()):
		if pos.distance_to(PADS[i])<64:
			contact=i
			break
	if contact>=0 and contact!=pad_contact:
		pad_mask=pad_mask^(1<<contact)
		var count: int=0
		var demand: int=0
		var loads: Array[int]=[2,3,4,1]
		for i in range(4):
			if pad_mask&(1<<i):
				count+=1
				demand+=loads[i]
		if (pad_mask&3)==3 and demand<=5:
			logic_solved=true
			set_gate("logic",false)
			signal_event(PADS[contact],"REDE ESTAVEL - ACESSO LIBERADO",Color("83dab4"))
			save_checkpoint()
		elif demand>5 or count>=2:
			logic_errors+=1
			signal_event(PADS[contact],"CONFIGURACAO INSTAVEL",Color("ff805f"))
		else:
			ring(PADS[contact],65,Color("83dab4"))
	pad_contact=contact

func update_bullets(dt: float) -> void:
	super.update_bullets(dt)
	if not product_ready: return
	for i in range(siege_shots.size()-1,-1,-1):
		var s: Dictionary=siege_shots[i]
		s.life-=dt
		var prior: Vector2=s.pos
		var next: Vector2=prior+s.vel*dt
		if line_blocked(prior,next):
			siege_shots.remove_at(i)
		elif laser and (Geometry2D.segment_intersects_segment(laser_eye(),beam_end,prior,next)!=null or segment_distance(laser_eye(),beam_end,prior)<13.0):
			siege_shots.remove_at(i)
		elif segment_distance(prior,next,RELAY)<34.0:
			relay_health=maxf(0,relay_health-9)
			ring(RELAY,45,Color("ff805f"))
			siege_shots.remove_at(i)
		elif s.life<=0:
			siege_shots.remove_at(i)
		else:
			s.pos=next

func save_checkpoint() -> void:
	super.save_checkpoint()
	if not product_ready: return
	checkpoint["product"]={"act":act,"courier":courier_state,"factory":factory_state,"clock":factory_clock,"produced":produced,"siege":siege_state,"relay":relay_health,"mask":pad_mask,"solved":logic_solved,"errors":logic_errors,"boss":boss_started,"layer":last_layer,"won":boss_won,"marks":checkpoint_events,"carrier":carrier_state,"projector":projector_spawned,"reinforcements":boss_reinforcements,"reinforcement_clock":reinforcement_clock,"cover_lost":cover_lost,"ambush":ambush_started,"giant":giant_state,"press_clock":press_clock,"press_wait":press_contact_wait,"battery":battery_started,"rupture":rupture_started,"evacuation":evacuation_step,"balance_slot":balance_slot,"balance_distance":balance_distance,"balance_tilt":balance_tilt,"balance_settle":balance_settle,"balance_solved":balance_solved,"archive":archive_found,"leak":rupture_leak,"rupture_stopped":rupture_stopped,"exit":exit_cleared,"alarm_reinforced":alarm_reinforced,"industrial_raid":industrial_raid,"bridge_squad":bridge_squad,"escape_warning":escape_warning,"lockdown_started":lockdown_started,"lockdown_cleared":lockdown_cleared,"battery_cleared":battery_cleared,"exterior_started":exterior_started,"escape_damage_wait":escape_damage_wait}

func restore_checkpoint() -> void:
	if product_ready and checkpoint.has("product"):
		var d: Dictionary=checkpoint.product
		act=d.act
		courier_state=d.courier
		factory_state=d.factory
		factory_clock=d.clock
		produced=d.produced
		siege_state=d.siege
		relay_health=d.relay
		pad_mask=d.mask
		logic_solved=d.solved
		logic_errors=d.errors
		boss_started=d.boss
		last_layer=d.layer
		boss_won=d.won
		checkpoint_events=d.marks
		carrier_state=d.get("carrier","waiting")
		projector_spawned=d.get("projector",false)
		boss_reinforcements=d.get("reinforcements",0)
		reinforcement_clock=d.get("reinforcement_clock",0.0)
		cover_lost=d.get("cover_lost",false)
		ambush_started=d.get("ambush",false)
		giant_state=d.get("giant","waiting")
		press_clock=float(d.get("press_clock",0.0))
		press_contact_wait=float(d.get("press_wait",0.0))
		battery_started=d.get("battery",false)
		rupture_started=d.get("rupture",false)
		evacuation_step=int(d.get("evacuation",0))
		balance_slot=int(d.get("balance_slot",0))
		balance_distance=float(d.get("balance_distance",1.0))
		balance_tilt=float(d.get("balance_tilt",-0.24))
		balance_settle=float(d.get("balance_settle",0.0))
		balance_solved=bool(d.get("balance_solved",false))
		archive_found=bool(d.get("archive",false))
		rupture_leak=float(d.get("leak",0.0))
		rupture_stopped=bool(d.get("rupture_stopped",false))
		exit_cleared=bool(d.get("exit",false))
		alarm_reinforced=bool(d.get("alarm_reinforced",false))
		industrial_raid=bool(d.get("industrial_raid",false))
		bridge_squad=bool(d.get("bridge_squad",false))
		escape_warning=int(d.get("escape_warning",0))
		lockdown_started=bool(d.get("lockdown_started",false))
		lockdown_cleared=bool(d.get("lockdown_cleared",false))
		battery_cleared=bool(d.get("battery_cleared",false))
		exterior_started=bool(d.get("exterior_started",false))
		escape_damage_wait=float(d.get("escape_damage_wait",0.0))
		balance_contact=-1
		pad_contact=-1
		siege_shots.clear()
	super.restore_checkpoint()

func objective_text() -> String:
	if not product_ready: return super.objective_text()
	if finished: return "FASE CONCLUIDA"
	if boss_won: return "ESCAPE DA INSTALACAO"
	if boss_started: return str(boss_cue().get("title","COLOSSO"))
	if lockdown_started and not lockdown_cleared and pos.x<3350: return "ROMPA O BLOQUEIO DE SEGURANCA"
	if battery_started and not battery_cleared and not archive_found and pos.x>=7300 and pos.x<8360: return "NEUTRALIZE A ARTILHARIA OU ENCONTRE O DESVIO"
	if logic_solved and not balance_solved: return "ATRAVESSE A COMPORTA DE EQUILIBRIO"
	if logic_solved: return "ALCANCE A CENTRAL"
	if act>=3: return "ESTABILIZE A REDE DE CIRCUITOS"
	if act==2: return "ATRAVESSE O SETOR DE CARGA"
	if act==1: return "INTERROMPA A PRODUCAO OU AVANCE"
	if courier_state=="flying": return "DRONE DE ALERTA EM FUGA"
	return "ESCAPE DA INSTALACAO"

func objective_detail() -> String:
	if not product_ready: return super.objective_detail()
	if finished: return "INSTALACAO SUPERADA"
	if boss_started and not boss_won: return str(boss_cue().get("instruction",""))
	if logic_solved and not balance_solved: return "CONTRAPESO E SUSTENTACAO"
	if act>=3 and not logic_solved: return "PAINEL DE ENGENHARIA | 4 CIRCUITOS"
	if act==2: return "PONTE AEREA: %d%%"%roundi(relay_health)
	if act==1: return "ROBOS PRODUZIDOS: %d"%produced
	return "ALERTA: "+courier_state.to_upper()

func objective_hint() -> String:
	if not product_ready: return super.objective_hint()
	if boss_started and not boss_won: return str(boss_cue().get("timing",""))
	return ""

func objective_target() -> Vector2:
	if not product_ready: return super.objective_target()
	if boss_won: return exit_marker()
	if boss_started: return boss_cue().get("point",boss_spawn_position())
	if lockdown_started and not lockdown_cleared and pos.x<3350:
		var commander=world_actor("security_commander")
		if commander!=null: return commander.pos
	if battery_started and not battery_cleared and not archive_found and pos.x>=7300 and pos.x<8360:
		var turret=world_actor("artillery")
		if turret!=null: return turret.pos
	if act>=3 and not logic_solved: return Vector2(-1,-1)
	if logic_solved and not balance_solved: return BALANCE_PIVOT
	if courier_state=="flying":
		var e=world_actor("courier")
		if e!=null: return e.pos
	if act==1 and factory_state=="active": return FACTORY
	if act==2 and siege_state=="active": return RELAY
	return Vector2(minf(WIDTH-100,pos.x+600),1450)

func map_region() -> Rect2:
	if not product_ready: return super.map_region()
	return Rect2(clampf(pos.x-1200,0,WIDTH-2400),TOP,2400,LEVEL_FLOOR-TOP)

func draw_label(at: Vector2,value: String,hue: Color,size: int=28) -> void:
	draw_string(ThemeDB.fallback_font,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,hue)

func draw_environment_backdrop(visible: Rect2) -> void:
	if not product_ready:
		super.draw_environment_backdrop(visible)
		return
	var zones: Array[Dictionary]=[
		{"x":0,"w":2700,"name":"HANGAR / CONTENCAO","c":Color("344c59")},
		{"x":2700,"w":2500,"name":"FABRICA AUTOMATICA","c":Color("594436")},
		{"x":5200,"w":2700,"name":"PONTE DE CARGA","c":Color("304e48")},
		{"x":7900,"w":2200,"name":"DISTRIBUICAO DE ENERGIA","c":Color("39465f")},
		{"x":10100,"w":4200,"name":"CENTRAL / COLOSSO","c":Color("513c47")},
		{"x":14300,"w":1580,"name":"EVACUACAO","c":Color("514939")}]
	for z in zones:
		var area:=Rect2(float(z.x),TOP,float(z.w),LEVEL_FLOOR-TOP)
		if not area.intersects(visible): continue
		var tint: Color=z.c
		draw_rect(area,tint.darkened(0.55))
		var start_x: int=maxi(int(z.x)+100,int(visible.position.x)-380)
		var end_x: int=mini(int(float(z.x)+float(z.w)),int(visible.end.x)+380)
		# Align the architectural ribs to the sector, so scrolling never shifts them.
		start_x=int(z.x)+100+maxi(0,int(floor(float(start_x-int(z.x)-100)/380.0)))*380
		for x in range(start_x,end_x,380):
			draw_rect(Rect2(x,TOP+35,30,LEVEL_FLOOR-TOP-35),tint.darkened(0.15))
			draw_rect(Rect2(x+55,TOP+80,240,18),tint.lightened(0.25))
			draw_rect(Rect2(x+80,TOP+160,190,250),tint.darkened(0.2),false,5)
			var y: float=TOP+520.0+float(posmod(x,3))*130.0
			if float(z.x)<2700.0:
				draw_rect(Rect2(x+70,y,220,340),Color("26343d"))
				draw_rect(Rect2(x+88,y+18,184,304),tint.darkened(0.32),false,5)
			elif float(z.x)<5200.0:
				draw_line(Vector2(x+90,y-180),Vector2(x+90,y+500),tint.lightened(0.12),18)
				draw_circle(Vector2(x+180,y+220),68,tint.darkened(0.32))
				draw_arc(Vector2(x+180,y+220),50,0,TAU,20,tint.lightened(0.13),8)
			elif float(z.x)<7900.0:
				draw_polyline(PackedVector2Array([Vector2(x+40,y+400),Vector2(x+140,y+220),Vector2(x+300,y+400)]),tint.darkened(0.10),18)
			elif float(z.x)<10100.0:
				for k in range(3): draw_line(Vector2(x+85,y+float(k)*22.0),Vector2(x+295,y+float(k)*22.0),tint.lightened(0.16),5)
			else:
				draw_circle(Vector2(x+190,y+300),95,tint.darkened(0.25))
				draw_arc(Vector2(x+190,y+300),95,0,TAU,24,tint.lightened(0.1),8)
		draw_label(Vector2(float(z.x)+110,TOP+70),str(z.name),tint.lightened(0.65),38)
	if visible.intersects(Rect2(15880,0,WIDTH-15880,LEVEL_FLOOR)):
		draw_rect(Rect2(15880,0,WIDTH-15880,LEVEL_FLOOR),Color("506e80"))
		draw_rect(Rect2(15880,0,WIDTH-15880,650),Color("394e66"))
		draw_circle(Vector2(17460,490),110,Color("e5c79a"))
		for i in range(17):
			var x: float=15890.0+float(i)*130.0
			var height: float=250.0+float(posmod(i*7,5))*140.0
			draw_rect(Rect2(x,LEVEL_FLOOR-height,118,height),Color("304451"))
			for k in range(3):
				draw_rect(Rect2(x+18,LEVEL_FLOOR-height+30.0+float(k)*55.0,28,16),Color("546b71"))
		draw_label(Vector2(15910,1320),"EXTERIOR",Color("d5e6eb"),32)
		draw_label(Vector2(17470,1430),"SAIDA",Color("b9f0d6"),32)
	if visible.intersects(Rect2(6950,300,1000,600)):
		draw_label(Vector2(7230,410),"A | CALOR",Color("e1a384"),25)
		draw_label(Vector2(7230,550),"B | AZUL",Color("9adff0"),25)
		draw_label(Vector2(7230,730),"C | AZUL",Color("9adff0"),25)
		draw_colored_polygon(PackedVector2Array([Vector2(7450,710),Vector2(7438,740),Vector2(7462,740)]),Color("efae79"))
		draw_label(Vector2(6850,870),"MAPA: CABO AZUL LEVA AO LESTE",Color("b5d5df"),24)
		draw_label(Vector2(7400,850),"MANUTENCAO: EVITAR TRIANGULO",Color("d9bd9b"),24)
	if visible.intersects(Rect2(10080,850,950,1250)): draw_balance_station()
	if visible.intersects(Rect2(4350,TOP,450,1450)):
		var warning: bool=press_clock>=0.65 and press_clock<1.2
		var live: Color=Color("ffb372") if warning else Color("77868c")
		draw_rect(Rect2(4390,TOP+120,340,75),Color("353b40"))
		for i in range(6): draw_rect(Rect2(4400+i*54,TOP+137,25,22),live)
		draw_line(Vector2(4560,TOP+170),walls[press_id].rect.get_center(),Color("768189"),24)
		draw_label(Vector2(4380,TOP+235),"PRENSA",live)
	if visible.grow(200).has_point(FACTORY):
		draw_rect(Rect2(FACTORY-Vector2(170,180),Vector2(340,360)),Color("4f443d"))
		draw_rect(Rect2(FACTORY-Vector2(145,155),Vector2(290,310)),Color("ab8a6b"),false,10)
		var live: Color=Color("ffae68") if factory_state=="active" else Color("677c7d")
		for i in range(5): draw_circle(FACTORY+Vector2(-130+i*65,-135),12,live)
		draw_label(FACTORY+Vector2(-120,210),"FABRICA",live)
	for hazard in descent_hazards:
		var wet:=Rect2(hazard.position-Vector2(0,rupture_leak),hazard.size+Vector2(0,rupture_leak))
		if not visible.intersects(wet): continue
		draw_rect(wet,Color("597f31"))
		for i in range(8):
			var at:=wet.position+Vector2(15.0+float(i)*35.0,12.0+sin(time*2.0+float(i))*5.0)
			draw_circle(at,7.0,Color("b5e26c"))
	if visible.grow(160).has_point(RELAY):
		var tint: Color=Color("81e4b6") if relay_health>0 else Color("ff805f")
		draw_circle(RELAY,35,tint.darkened(0.3))
		draw_arc(RELAY,43,0,TAU*relay_health/100,32,tint,6)
		draw_label(RELAY+Vector2(-80,-65),"PONTE",tint)
		draw_line(RELAY,Vector2(6700,1120),tint,6)
	if visible.intersects(Rect2(8070,500,1900,1600)):
		var at:=Vector2(8100,650)
		draw_rect(Rect2(at-Vector2(20,55),Vector2(665,240)),Color("202c3a"))
		draw_label(at,"GERADOR | CAPACIDADE: 5",Color("e5d8b6"),29)
		draw_label(at+Vector2(0,45),"A: ventilacao 2   B: comporta 3",Color("d3e5f2"),26)
		draw_label(at+Vector2(0,85),"C: guindaste 4   D: luz 1",Color("d3e5f2"),26)
		draw_label(at+Vector2(0,125),"Ventilacao e acesso precisam de energia.",Color("d3e5f2"),24)
		var total: int=0
		var loads: Array[int]=[2,3,4,1]
		for i in range(4):
			if pad_mask&(1<<i): total+=loads[i]
		draw_label(at+Vector2(0,165),"CONSUMO: %d / 5"%total,Color("ff805f") if total>5 else Color("83dab4"),27)
		for i in range(PADS.size()):
			var p: Vector2=PADS[i]
			var on: bool=(pad_mask&(1<<i))!=0
			var c: Color=Color("83dab4") if on else Color("8999ad")
			draw_circle(p,63,Color(c,0.18))
			draw_arc(p,63,0,TAU,36,c,5)
			draw_label(p+Vector2(-13,12),["A","B","C","D"][i],c,38)
		for i in range(4):
			draw_line(PADS[i]+Vector2(65,0),Vector2(10000,PADS[i].y),Color(0.35,0.55,0.68,0.22),3)

func draw_balance_station() -> void:
	var p: Vector2=BALANCE_PIVOT
	var axis:=Vector2.RIGHT.rotated(balance_tilt)
	var left: Vector2=p-axis*100.0
	var right: Vector2=p+axis*balance_distance*100.0
	draw_rect(Rect2(p-Vector2(300,335),Vector2(570,155)),Color("202c34"))
	draw_label(p+Vector2(-280,-295),"COMPORTA | EQUILIBRIO",Color("e5d8b6"),27)
	draw_label(p+Vector2(-280,-250),"Carga fixa: 4 x 1 m | Contrapeso: 2",Color("d3e5f2"),24)
	draw_label(p+Vector2(-280,-210),"Momento = massa x distancia",Color("d3e5f2"),24)
	draw_colored_polygon(PackedVector2Array([p,p+Vector2(-40,110),p+Vector2(40,110)]),Color("52636a"))
	draw_line(p-axis*130.0,p+axis*320.0,Color("9eaaae"),16)
	for i in range(1,4):
		var tick: Vector2=p+axis*float(i)*100.0
		draw_line(tick-Vector2(0,10),tick+Vector2(0,12),Color("d5c19e"),4)
		draw_label(tick+Vector2(-12,36),str(i)+"m",Color("d5c19e"),18)
	draw_rect(Rect2(left-Vector2(32,64),Vector2(64,56)),Color("b99570"))
	draw_label(left+Vector2(-10,-27),"4",Color("222e35"),24)
	draw_rect(Rect2(right-Vector2(25,48),Vector2(50,40)),Color("88abb5"))
	draw_label(right+Vector2(-8,-21),"2",Color("222e35"),23)
	for i in range(BALANCE_POINTS.size()):
		var at: Vector2=BALANCE_POINTS[i]
		var hue: Color=Color("83dab4") if i==balance_slot else Color("a2aeb3")
		draw_circle(at,52,Color(hue,0.14))
		draw_arc(at,52,0,TAU,28,hue,4)
		draw_label(at+Vector2(-21,8),str(i+1)+"m",hue,23)
	var label: String="EQUILIBRADO" if balance_solved else ("PESO A ESQUERDA" if balance_tilt< -0.035 else ("PESO A DIREITA" if balance_tilt>0.035 else "ESTABILIZANDO"))
	draw_label(p+Vector2(-185,165),label,Color("83dab4") if balance_solved else Color("e5ca9a"),24)

func _draw() -> void:
	super._draw()
	if not product_ready: return
	draw_set_transform(sd_draw_offset(),0,Vector2.ONE*sd_draw_scale())
	for shot in siege_shots:
		var p: Vector2=shot.pos
		draw_line(p-shot.vel.normalized()*23,p,Color("ffb66f"),5)
		draw_circle(p,6,Color("ffe0a3"))
	if boss_started and not boss_won:
		draw_boss_cue()
		var projector=world_actor("field_projector")
		var boss=boss_actor()
		if projector!=null and boss!=null:
			draw_line(projector.pos,boss.pos,Color(0.45,0.92,1.0,0.55),10)
			draw_arc(boss.pos,boss.radius+25,0,TAU,48,Color("8fe9f1"),4)
		if factory_state=="active":
			draw_rect(Rect2(BOSS_HATCH-Vector2(38,140),Vector2(76,280)),Color("7a604a"),false,6)
			draw_label(BOSS_HATCH+Vector2(-140,-160),"REFORCOS DA FABRICA",Color("ffb372"),24)
	draw_set_transform(Vector2.ZERO)

func draw_enemy(e) -> void:
	if product_ready and e.role=="security_commander":
		var p: Vector2=e.pos
		var hue: Color=Color("ffb372") if e.flash>0.0 else Color("8d9aa2")
		draw_circle(p,e.radius,Color("303c49"))
		draw_colored_polygon(PackedVector2Array([p+Vector2(-52,0),p+Vector2(-28,-40),p+Vector2(30,-38),p+Vector2(53,0),p+Vector2(27,38),p+Vector2(-30,38)]),hue)
		draw_circle(p,18,Color("f0b66d"))
		draw_arc(p,e.radius+8,0,TAU*clampf(e.hp/e.max_hp,0,1),36,Color("ffcb82"),5)
		for ally in enemies:
			if ally.alive and ally.role=="security_escort" and ally.pos.distance_to(p)<390.0:
				draw_line(p,ally.pos,Color(0.49,0.82,0.92,0.30),4)
		return
	if product_ready and e.role=="rupture_pump":
		var p: Vector2=e.pos
		draw_rect(Rect2(p-Vector2(48,48),Vector2(96,96)),Color("4d6155"))
		draw_circle(p,30,Color("93c05f"))
		draw_line(p+Vector2(0,45),p+Vector2(0,108),Color("93c05f"),14)
		draw_arc(p,40,0,TAU*clampf(e.hp/e.max_hp,0,1),28,Color("d5eba3"),5)
		return
	if product_ready and e.role=="artillery":
		var p: Vector2=e.pos
		var aim: Vector2=e.attack_aim if e.attack_windup>0.0 else (pos-p).normalized()
		draw_circle(p,e.radius,Color("57636a"))
		draw_line(p,p+aim*75.0,Color("a4aeb1"),20.0)
		draw_circle(p,19.0,Color("ffad73") if e.attack_windup>0.0 else Color("6c838d"))
		if e.attack_windup>0.0: draw_line(p+aim*78.0,p+aim*320.0,Color(1.0,0.55,0.25,0.45),3.0)
		return
	if product_ready and e.role=="maintenance_giant":
		var p: Vector2=e.pos
		var r: float=e.radius
		draw_circle(p,r,Color("39474d"))
		draw_rect(Rect2(p-Vector2(105,67),Vector2(210,134)),Color("839397"))
		draw_rect(Rect2(p-Vector2(75,49),Vector2(150,98)),Color("303f46"))
		for i in range(4):
			var x: float=-84.0+float(i)*56.0
			draw_rect(Rect2(p+Vector2(x,53),Vector2(34,48)),Color("586971"))
			draw_rect(Rect2(p+Vector2(x,78),Vector2(34,14)),Color("efb06d"))
		draw_circle(p+Vector2(65,-13),22,Color("ffcb8e"))
		draw_arc(p,r+8,0,TAU*clampf(e.hp/e.max_hp,0,1),42,Color("ffb372"),4)
		return
	if product_ready and e.role in ["fabricator","field_projector"]:
		var p: Vector2=e.pos
		draw_rect(Rect2(p-Vector2(65,65),Vector2(130,130)),Color("6c7980"))
		var hue: Color=Color("8fe9f1") if e.role=="field_projector" else Color("df9a58")
		draw_circle(p,40,hue)
		draw_arc(p,48,0,TAU*clampf(e.hp/e.max_hp,0,1),36,Color("ffe6a5"),6)
		return
	super.draw_enemy(e)
	if product_ready and e.role in ["courier","carrier"]:
		draw_arc(e.pos,e.radius+12,0,TAU,24,Color("ffbc70"),3)
		if e.role=="carrier": draw_rect(Rect2(e.pos-Vector2(18,18),Vector2(36,36)),Color("8fe9f1"))
	elif product_ready and e.role=="saboteur" and siege_state=="active":
		draw_line(e.pos,RELAY,Color(1.0,0.5,0.2,0.15),2)
