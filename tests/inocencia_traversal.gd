extends "res://tests/phase_integration.gd"
# Input-driven campaign acceptance attempt. Never writes position, HP, puzzle
# flags, completed missions or checkpoints. Fixture tests cover rules separately.
const LIMIT: int=60*1200
var detours: Array[Vector2]=[]
var detour_mission: int=-2

# Input-only navigation. Required mission outcomes remain mandatory.
func travel_target(game,target: Vector2,id: int) -> Vector2:
	if detour_mission!=id:
		detour_mission=id
		detours.clear()
	while not detours.is_empty() and game.pos.distance_to(detours[0])<32.0:
		detours.pop_front()
	if not detours.is_empty(): return detours[0]
	var delta: Vector2=target-game.pos
	if absf(delta.x)<100.0: return target
	var direction: float=signf(delta.x)
	var ahead: float=minf(absf(delta.x),950.0)
	var nearest: float=INF
	var obstacle:=Rect2()
	for w in game.walls:
		if not w.alive or w.flying: continue
		var r: Rect2=w.rect.grow(game.PLAYER_R+24.0)
		var face: float=r.position.x if direction>0.0 else r.end.x
		var d: float=(face-game.pos.x)*direction
		if d< -40.0 or d>ahead or d>=nearest: continue
		var y: float=game.pos.y+delta.y*clampf(d/absf(delta.x),0.0,1.0)
		if y<r.position.y or y>r.end.y: continue
		if r.size.y>1800.0: continue
		nearest=d
		obstacle=r
	if not obstacle.has_area(): return target
	var side_x: float=obstacle.position.x-35.0 if direction>0.0 else obstacle.end.x+35.0
	var exit_x: float=obstacle.end.x+55.0 if direction>0.0 else obstacle.position.x-55.0
	var above: float=obstacle.position.y-45.0
	var below: float=obstacle.end.y+45.0
	var ceiling: float=maxf(game.ceiling_y(side_x),game.ceiling_y(exit_x))+game.PLAYER_R+35.0
	var floor: float=minf(game.solid_ground_at(side_x),game.solid_ground_at(exit_x))-game.PLAYER_R-35.0
	var y: float=above
	if above<ceiling or (below<floor and absf(below-game.pos.y)<absf(above-game.pos.y)): y=below
	if y<ceiling or y>floor: return target
	detours.assign([Vector2(side_x,game.pos.y),Vector2(side_x,y),Vector2(exit_x,y)])
	return detours[0]

func pilot(game) -> Dictionary:
	var id: int=game.next_mission()
	var target: Vector2=game.objective_target()
	var result: Dictionary={"target":target,"aim":target,"fire":false,"fight":false,"hold":false,"precision":false}
	if game.home_exit_pending():
		detours.clear()
		result.target=game.home_exit_target()
		result.precision=true
		return result
	if absf(game.pos.x-target.x)>2400.0:
		var step: float=signf(target.x-game.pos.x)*950.0
		result.target=travel_target(game,game.point(clampf(game.pos.x+step,100.0,game.exit_marker().x)),id)
		return result
	if id==1 and game.mechanisms.has("signal"):
		var m: Dictionary=game.mechanisms["signal"]
		result.target=m.target
		for j in range(3):
			if m.observed.count(true)<2 and not m.observed[j]:
				result.target=game.signal_point(m,j)
				break
	elif id in [2,3,7] or (id==6 and game.mechanism_done("records")):
		var name: String={2:"spider",3:"rail",6:"jailer",7:"colossus"}[id]
		var e=game.get_actor("machine_"+name)
		if e!=null and e.pos.distance_to(game.pos)<950.0 and (id!=6 or game.mechanism_done("records")):
			result.target=e.pos
			result.aim=e.pos
			result.fire=true
			result.fight=true
	elif id==6 and game.mechanisms.has("records") and not game.mechanism_done("records"):
		var m: Dictionary=game.mechanisms["records"]
		var next: int=-1
		if m.read.size()<3:
			for j in range(3):
				if not m.read.has(j): next=j; break
		else:
			var order: Array=[2,0,1]
			if m.order.size()<3: next=int(order[m.order.size()])
		if next>=0:
			result.target=game.record_point(m,next)
			if int(m.contact)==next: result.target=Vector2(m.p)+Vector2(0,180.0)
	elif id in [4,5]:
		var name: String="power" if id==4 else "water2"
		if game.mechanisms.has(name) and not game.mechanism_done(name):
			var m: Dictionary=game.mechanisms[name]
			var keys: Array=["power_0"] if id==4 else ["water2_valve_2","water2_valve_1","water2_valve_0"]
			var key: String=""
			for k in keys:
				if not game.disconnected(str(k)):
					key=str(k)
					break
			if key!="":
				var q: Vector2=game.marks[key].rect.get_center()
				var offset:=Vector2(0,200)
				result.target=q+offset
				result.aim=q
				result.fire=game.pos.distance_to(q)<420.0
				result.hold=result.fire and game.pos.distance_to(Vector2(result.target))<35.0
			else:
				result.target=Vector2(m.p)
				result.hold=game.pos.distance_to(Vector2(result.target))<45.0
	if id==0 and game.pos.distance_to(target)<100.0:
		result.hold=true
	return result

func run() -> void:
	var scene: PackedScene=load("res://scenes/fase_01_inocencia.tscn")
	var game=scene.instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.continuous_audio=false
	var zones: Dictionary={}
	var last: Vector2=game.pos
	var stuck: int=0
	var last_count: int=-1
	var left_house: bool=false
	for tick in range(LIMIT):
		if game.finished: break
		zones[game.act]=true
		if game.completed_missions.size()!=last_count:
			last_count=game.completed_missions.size()
			print("INOCENCIA operations=",last_count," next=",game.next_mission()," t=",float(tick)/60.0)
		if game.death_timer>=0.0:
			detours.clear()
			drive(game,Vector2.ZERO,Vector2.RIGHT,false,false)
		else:
			var plan: Dictionary=pilot(game)
			var target: Vector2=plan.target
			var delta: Vector2=target-game.pos
			var direction: Vector2=(delta/(35.0 if plan.precision else 130.0)).limit_length(1.0)
			var aiming: Vector2=Vector2(plan.aim)-game.laser_eye()
			if plan.fight:
				var radial: Vector2=delta.normalized()
				var move: Vector2=radial*clampf((delta.length()-320.0)/250.0,-0.7,0.85)+radial.orthogonal()*0.65
				drive(game,move.limit_length(1.0),aiming,false,true)
			elif plan.hold:
				drive(game,Vector2.ZERO,aiming,false,bool(plan.fire))
				stuck=0
			else:
				if stuck>75 and not plan.precision:
					var up:=Vector2(0,-1 if (stuck/100)%2==0 else 1)
					direction=(direction*0.3+up).normalized()
				drive(game,direction,aiming,delta.length()>350.0 and not plan.fire and detours.is_empty() and not plan.precision,bool(plan.fire) or (stuck>75 and not plan.precision))
		game._physics_process(DT)
		if game.pos.distance_to(last)<0.5: stuck+=1
		else: stuck=0
		last=game.pos
		if not left_house and game.pos.x>game.HOME_RIGHT+50.0:
			left_house=true
			print("INOCENCIA home exit cleared: ",game.pos," t=",float(tick)/60.0)
		if tick%3600==0:
			print("INOCENCIA navigation: pos=",game.pos," next=",game.next_mission()," objective=",game.objective_target()," detours=",detours)
		if tick%120==0: await process_frame
	print("INOCENCIA result: sectors=",zones.size()," operations=",game.completed_missions.size()," finished=",game.finished," x=",game.pos.x," deaths=",game.deaths," seconds=",game.level_seconds)
	if not game.finished or zones.size()!=8 or game.completed_missions.size()!=8:
		failures+=1
		printerr("FAIL: input-driven route did not complete all eight operations")
	game.queue_free()
	await process_frame
	quit(failures)
