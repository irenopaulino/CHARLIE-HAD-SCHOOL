extends "res://tests/phase_integration.gd"
# Input-driven campaign acceptance attempt. Never writes position, HP, puzzle
# flags, completed missions or checkpoints. Fixture tests cover rules separately.
const LIMIT: int=60*1200
var detours: Array[Vector2]=[]
var detour_mission: int=-2

# Test-only local collision-aware route planner. It never moves the game
# state directly. Unlike the old single-wall detour, routes account for
# every streamed collider, including terrain, crates and moving machinery.
const GRID: float=48.0
var route_goal:=Vector2.INF
var plan_cooldown: int=0
var no_route: bool=false
var valve_attempt: String=""
var valve_ticks: int=0
var valve_mode: int=0

func service_position(game,q: Vector2,mode: int) -> Vector2:
	# Actual attack approach, from a clear side of the valve; no fixture flags.
	var offsets: Array[Vector2]=[Vector2(0,-170),Vector2(160,0),Vector2(-160,0),Vector2(0,170),Vector2(100,-120),Vector2(-100,-120)]
	for i in range(offsets.size()):
		var at: Vector2=q+offsets[(mode+i)%offsets.size()]
		if not game.spawn_clear(at,game.PLAYER_R+12.0): continue
		var clear: bool=true
		var d: Vector2=q-at
		for wall in game.walls:
			if not wall.alive or wall.rect.has_point(q): continue
			if game.ray_rect(at,d.normalized(),wall.rect,d.length())>=0.0:
				clear=false
				break
		if clear: return at
	return q+Vector2(0,-170)


func line_clear(game,a: Vector2,b: Vector2,margin: float=0.0) -> bool:
	var d: Vector2=b-a
	if d.length()<0.01: return true
	var length: float=d.length()
	var direction: Vector2=d/length
	var broad:=Rect2(a.min(b),(a-b).abs()).grow(game.PLAYER_R+margin+2.0)
	for w in game.walls:
		if not w.alive or w.flying: continue
		var r: Rect2=w.rect
		if not broad.intersects(r): continue
		var hit: float=game.ray_rect(a,direction,r.grow(game.PLAYER_R-0.5+margin),length)
		if hit>=0.0: return false
	return true

func grid_id(p: Vector2) -> Vector2i:
	return Vector2i(roundi(p.x/GRID),roundi(p.y/GRID))

func world_point(id: Vector2i) -> Vector2:
	return Vector2(id)*GRID

func nearest_free(grid: AStarGrid2D,at: Vector2,game,from_player: bool) -> Vector2i:
	var center: Vector2i=grid_id(at)
	var best:=Vector2i(-1,-1)
	var cost: float=INF
	for radius in range(0,7):
		for y in range(-radius,radius+1):
			for x in range(-radius,radius+1):
				if maxi(absi(x),absi(y))!=radius: continue
				var id: Vector2i=center+Vector2i(x,y)
				if not grid.region.has_point(id) or grid.is_point_solid(id): continue
				var p: Vector2=world_point(id)
				if from_player and not line_clear(game,at,p): continue
				var d: float=p.distance_squared_to(at)
				if d<cost:
					best=id
					cost=d
		if best.x>=0: return best
	return best

func plan_route(game,target: Vector2) -> void:
	detours.clear()
	no_route=false
	route_goal=target
	plan_cooldown=18
	var a: Vector2=game.pos
	var lo: Vector2=(a.min(target)-Vector2(580,1800)).max(Vector2.ONE*GRID)
	var hi: Vector2=(a.max(target)+Vector2(580,1800)).min(game.world_size-Vector2.ONE*GRID)
	var first:=Vector2i(floori(lo.x/GRID),floori(lo.y/GRID))
	var last:=Vector2i(ceili(hi.x/GRID),ceili(hi.y/GRID))
	var area:=Rect2i(first,last-first+Vector2i.ONE)
	if area.size.x<2 or area.size.y<2 or area.size.x*area.size.y>40000:
		no_route=true
		return
	var grid:=AStarGrid2D.new()
	grid.region=area
	grid.cell_size=Vector2.ONE*GRID
	grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	var bounds:=Rect2(Vector2(first)*GRID,Vector2(area.size)*GRID)
	for w in game.walls:
		if not w.alive or w.flying: continue
		var r: Rect2=w.rect.grow(game.PLAYER_R+7.0)
		if not r.intersects(bounds): continue
		var low:=Vector2i(ceili(r.position.x/GRID),ceili(r.position.y/GRID))
		var high:=Vector2i(floori(r.end.x/GRID),floori(r.end.y/GRID))
		if high.x<low.x or high.y<low.y: continue
		var blocked: Rect2i=Rect2i(low,high-low+Vector2i.ONE).intersection(area)
		if blocked.has_area(): grid.fill_solid_region(blocked,true)
	var begin: Vector2i=nearest_free(grid,a,game,true)
	var goal: Vector2i=nearest_free(grid,target,game,false)
	if begin.x<0 or goal.x<0:
		no_route=true
		return
	var path: Array[Vector2i]=grid.get_id_path(begin,goal,true)
	if path.size()<2:
		no_route=true
		return
	# Simplify only by verified line of sight. Keep room around corners.
	var current: Vector2=a
	var cursor: int=0
	while cursor<path.size():
		var next: int=cursor
		for j in range(cursor,mini(path.size(),cursor+28)):
			if line_clear(game,current,world_point(path[j]),2.0): next=j
			else: break
		var q: Vector2=world_point(path[next])
		if current.distance_to(q)>10.0: detours.append(q)
		current=q
		cursor=next+1
	if line_clear(game,current,target,2.0): detours.append(target)
	if detours.is_empty(): no_route=true

func travel_target(game,target: Vector2,id: int) -> Vector2:
	plan_cooldown=maxi(0,plan_cooldown-1)
	if detour_mission!=id:
		detour_mission=id
		detours.clear()
		route_goal=Vector2.INF
		plan_cooldown=0
	while not detours.is_empty() and game.pos.distance_to(detours[0])<24.0:
		detours.pop_front()
	if line_clear(game,game.pos,target,2.0):
		detours.clear()
		no_route=false
		return target
	if not detours.is_empty():
		if route_goal.distance_to(target)>850.0 or not line_clear(game,game.pos,detours[0]):
			detours.clear()
			plan_cooldown=0
		else:
			return detours[0]
	if plan_cooldown==0: plan_route(game,target)
	if not detours.is_empty(): return detours[0]
	return target

func pilot(game) -> Dictionary:
	var id: int=game.next_mission()
	var target: Vector2=game.objective_target()
	var result: Dictionary={"target":target,"aim":target,"fire":false,"fight":false,"hold":false,"precision":false,"ram":false}
	if game.home_exit_pending():
		detours.clear()
		result.target=game.home_exit_target()
		result.precision=true
		return result
	if absf(game.pos.x-target.x)>2400.0:
		var step: float=signf(target.x-game.pos.x)*1250.0
		result.target=game.point(clampf(game.pos.x+step,100.0,game.exit_marker().x))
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
				if valve_attempt!=key:
					valve_attempt=key
					valve_ticks=0
					valve_mode=0
				if game.pos.distance_to(q)<500.0: valve_ticks+=1
				if valve_ticks>=180:
					valve_ticks=0
					valve_mode+=1
					detours.clear()
					plan_cooldown=0
					print("INOCENCIA service retry ",key," hp=",game.marks[key].hp," mode=",valve_mode)
				result.target=service_position(game,q,valve_mode)
				result.aim=q
				result.fire=game.pos.distance_to(q)<300.0
				result.hold=result.fire and game.pos.distance_to(Vector2(result.target))<22.0
				# After two attempts, deliberately ram the destructible valve
				# using existing dash input, rather than holding a blocked beam.
				if valve_mode%3==2 and game.pos.distance_to(q)<280.0 and line_clear(game,game.pos,q+(game.pos-q).normalized()*65.0):
					result.target=q
					result.ram=true
					result.hold=false
					result.fire=false
			else:
				result.target=Vector2(m.p)
				result.hold=game.pos.distance_to(Vector2(result.target))<45.0
	if id==0 and game.pos.distance_to(target)<100.0:
		result.hold=true
	return result

func run() -> void:
	var scene: PackedScene=load("res://tests/fixtures/inocencia_exploratoria.tscn")
	var game=scene.instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.continuous_audio=false
	var zones: Dictionary={}
	var last: Vector2=game.pos
	var stuck: int=0
	var last_count: int=-1
	var left_house: bool=false
	var progress_anchor: Vector2=game.pos
	var progress_ticks: int=0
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
			if not plan.precision and not plan.fight and not plan.hold and not plan.ram:
				target=travel_target(game,target,game.next_mission())
			var delta: Vector2=target-game.pos
			var divisor: float=35.0 if plan.precision else (65.0 if not detours.is_empty() else 130.0)
			var direction: Vector2=(delta/divisor).limit_length(1.0)
			var aiming: Vector2=Vector2(plan.aim)-game.laser_eye()
			if plan.ram:
				drive(game,delta.normalized(),aiming,true,false)
			elif plan.fight:
				var radial: Vector2=delta.normalized()
				var move: Vector2=radial*clampf((delta.length()-320.0)/250.0,-0.7,0.85)+radial.orthogonal()*0.65
				drive(game,move.limit_length(1.0),aiming,false,true)
			elif plan.hold:
				drive(game,Vector2.ZERO,aiming,false,bool(plan.fire))
				stuck=0
			else:
				if stuck>75 and no_route and detours.is_empty() and not plan.precision:
					var up:=Vector2(0,-1 if (stuck/100)%2==0 else 1)
					direction=(direction*0.3+up).normalized()
				drive(game,direction,aiming,delta.length()>350.0 and not plan.fire and detours.is_empty() and not plan.precision and not no_route,bool(plan.fire) or (stuck>75 and no_route and not plan.precision))
		game._physics_process(DT)
		if game.pos.distance_to(last)<0.5: stuck+=1
		else: stuck=0
		last=game.pos
		progress_ticks+=1
		if progress_ticks>=120:
			if game.pos.distance_to(progress_anchor)<18.0 and not game.home_exit_pending():
				detours.clear()
				plan_cooldown=0
			progress_anchor=game.pos
			progress_ticks=0
		if not left_house and game.pos.x>game.HOME_RIGHT+50.0:
			left_house=true
			print("INOCENCIA home exit cleared: ",game.pos," t=",float(tick)/60.0)
		if tick%3600==0:
			print("INOCENCIA navigation: pos=",game.pos," next=",game.next_mission()," objective=",game.objective_target()," detours=",detours)
			if stuck>75:
				for wall in game.walls:
					if wall.alive and wall.rect.grow(game.PLAYER_R+90.0).has_point(game.pos):
						print("INOCENCIA nearby collider: ",wall.get("uid","")," ",wall.rect," fixed=",wall.fixed)
		if tick%120==0: await process_frame
	print("INOCENCIA result: sectors=",zones.size()," operations=",game.completed_missions.size()," finished=",game.finished," x=",game.pos.x," deaths=",game.deaths," seconds=",game.level_seconds)
	if not game.finished or zones.size()!=8 or game.completed_missions.size()!=8:
		failures+=1
		printerr("FAIL: input-driven route did not complete all eight operations")
	game.queue_free()
	await process_frame
	quit(failures)
