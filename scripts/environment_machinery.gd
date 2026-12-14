extends RefCounted
# Authored dependency graphs; state remains independent of renderer and controls.
const DEFINITIONS := {
	3: [{"kind":"dash","x":550,"y":1840,"deps":[],"axis":[1,0]},{"kind":"dash","x":1300,"y":850,"deps":[0],"axis":[0,-1]},{"kind":"dash","x":1350,"y":1850,"deps":[0],"axis":[0,1]},{"kind":"dash","x":2100,"y":1250,"deps":[1,2],"axis":[-1,0]},{"kind":"dash","x":2880,"y":1780,"deps":[3],"axis":[1,0]}],
	6: [{"kind":"cut","x":500,"y":1830,"deps":[]},{"kind":"chain","x":1450,"y":850,"deps":[0]},{"kind":"charge","x":650,"y":900,"deps":[0]},{"kind":"charge","x":2200,"y":1850,"deps":[1,2],"pulse":9},{"kind":"charge","x":2860,"y":1000,"deps":[1],"pulse":9},{"kind":"merge","x":2650,"y":1450,"deps":[3,4]},{"kind":"dash","x":2950,"y":1850,"deps":[5],"axis":[0,1]}],
	8: [{"kind":"cut","x":520,"y":1800,"deps":[]},{"kind":"beam","x":1200,"y":1050,"deps":[0],"pulse":10},{"kind":"beam","x":1770,"y":1050,"deps":[0],"pulse":10},{"kind":"merge","x":1500,"y":1350,"deps":[1,2]},{"kind":"cut","x":2150,"y":1820,"deps":[3]},{"kind":"beam","x":2860,"y":830,"deps":[4]},{"kind":"cut","x":2850,"y":1770,"deps":[5]}],
	9: [{"kind":"cut","x":720,"y":945,"deps":[]},{"kind":"fall","x":950,"y":1740,"deps":[0]},{"kind":"cut","x":1820,"y":985,"deps":[1]},{"kind":"fall","x":2050,"y":1780,"deps":[2]},{"kind":"dash","x":2850,"y":900,"deps":[1,3],"axis":[0,-1]},{"kind":"cut","x":2850,"y":1850,"deps":[4]}],
	11: [{"kind":"charge","x":500,"y":1800,"deps":[]},{"kind":"charge","x":1250,"y":850,"deps":[0],"pulse":10},{"kind":"charge","x":1250,"y":1850,"deps":[0],"pulse":10},{"kind":"merge","x":1700,"y":1350,"deps":[1,2]},{"kind":"charge","x":2200,"y":850,"deps":[3],"pulse":10},{"kind":"charge","x":2850,"y":1820,"deps":[3],"pulse":10},{"kind":"merge","x":2700,"y":1350,"deps":[4,5]},{"kind":"charge","x":2950,"y":850,"deps":[6]}],
	12: [{"kind":"cut","x":500,"y":1820,"deps":[]},{"kind":"chain","x":1350,"y":900,"deps":[0]},{"kind":"chain","x":2200,"y":1840,"deps":[0]},{"kind":"charge","x":2800,"y":900,"deps":[1,2],"pulse":12},{"kind":"beam","x":1250,"y":1780,"deps":[1,2],"pulse":12},{"kind":"merge","x":1950,"y":1300,"deps":[3,4]},{"kind":"throw","x":2900,"y":1800,"deps":[5]}],
	14: [{"kind":"weight","x":600,"y":850,"deps":[]},{"kind":"weight","x":1200,"y":1800,"deps":[]},{"kind":"merge","x":1500,"y":1400,"deps":[0,1]},{"kind":"throw","x":2350,"y":850,"deps":[2]},{"kind":"beam","x":2850,"y":850,"deps":[3]},{"kind":"throw","x":2850,"y":1800,"deps":[2,4]}],
	17: [{"kind":"cut","x":500,"y":850,"deps":[]},{"kind":"cut","x":500,"y":1800,"deps":[]},{"kind":"weight","x":1350,"y":850,"deps":[0]},{"kind":"weight","x":1350,"y":1800,"deps":[1]},{"kind":"merge","x":1800,"y":1350,"deps":[2,3]},{"kind":"throw","x":2450,"y":850,"deps":[4]},{"kind":"dash","x":2870,"y":1800,"deps":[5],"axis":[0,1]}],
	18: [{"kind":"beam","x":500,"y":1750,"deps":[]},{"kind":"dash","x":1250,"y":850,"deps":[0],"axis":[0,-1]},{"kind":"charge","x":1800,"y":1800,"deps":[1],"pulse":9},{"kind":"beam","x":2200,"y":850,"deps":[1],"pulse":7},{"kind":"merge","x":2400,"y":1350,"deps":[2,3]},{"kind":"throw","x":3020,"y":1450,"deps":[4]},{"kind":"dash","x":2850,"y":1800,"deps":[5],"axis":[0,1]}],
	20: [{"kind":"cut","x":500,"y":850,"deps":[]},{"kind":"weight","x":500,"y":1810,"deps":[]},{"kind":"chain","x":1400,"y":850,"deps":[0,1]},{"kind":"throw","x":1400,"y":1800,"deps":[0,1]},{"kind":"charge","x":2200,"y":850,"deps":[2,3],"pulse":12},{"kind":"beam","x":2200,"y":1800,"deps":[2,3],"pulse":12},{"kind":"merge","x":2600,"y":1320,"deps":[4,5]},{"kind":"dash","x":2880,"y":850,"deps":[6],"axis":[-1,0]},{"kind":"dash","x":2880,"y":1800,"deps":[7],"axis":[0,1]}]
}
const DONE_COLOR := Color("8ee2b4")
const READY_COLOR := Color("e7b56d")
const LOCK_COLOR := Color("596773")
var game
var rooms: Dictionary={}
var nodes: Array=[]
var current_room: int=-1
var torque_shutter: int=-1
var induction_shutter: int=-1
var compressor_shutter: int=-1
var balance_shutters: Dictionary={}

func build() -> void:
	rooms.clear()
	nodes.clear()
	torque_shutter=-1
	induction_shutter=-1
	compressor_shutter=-1
	balance_shutters.clear()
	for key in DEFINITIONS:
		var index: int=game.room_index(key)
		var list: Array=[]
		for original in DEFINITIONS[key]:
			var n: Dictionary=original.duplicate(true)
			n.p=Vector2(game.room_start(index)+float(n.x),float(n.y))
			n.wall=-1
			n.load=-1
			n.done=false
			n.active=false
			n.charge=0.0
			n.left=0.0
			n.seated=false
			n.retry=0.0
			n.retired=false
			n.angle=0.0
			n.omega=0.0
			n.released=false
			n.recovered=false
			n.dynamic_chain=key==6 and n.kind=="chain"
			n.flywheel=key==3 and n.kind=="dash" and not n.deps.is_empty()
			n.moving_contact=(key==6 and n.kind=="charge" and n.get("pulse",0.0)>0.0) or (key==8 and n.kind=="beam")
			n.optical=key==8 and n.kind=="beam"
			n.crossing=key in [14,17,18] and n.kind=="merge"
			n.physical_weight=key in [14,17] and n.kind=="weight"
			n.plate=-1
			n.mass_on=0.0
			n.travel=0.0
			if n.kind=="cut":
				game.add_wall(Rect2(n.p-Vector2(28,35),Vector2(56,70)),2)
				n.wall=game.walls.size()-1
				var w: Dictionary=game.walls[n.wall]
				w.laser_only=true
				w.hp=270.0
				w.max=270.0
				w.fixed=true
				w.alive=false
			if n.kind in ["weight","chain","throw","fall"]:
				var start: Vector2=load_start(n)
				game.add_wall(Rect2(start-Vector2(27,24),Vector2(54,48)),2,true)
				n.load=game.walls.size()-1
				game.walls[n.load].alive=false
			if n.physical_weight:
				var p: Vector2=n.p
				n.plate=game.structure(Rect2(p+Vector2(-112,26),Vector2(224,22)))
			list.append(n)
		rooms[index]=list
	# Divided spaces, not merely wires drawn across an empty chamber.
	var x: float=game.room_start(game.room_index(3))+2460.0
	game.structure(Rect2(x,game.TURBINE_TOP,54,1120.0-game.TURBINE_TOP))
	game.structure(Rect2(x,1380,54,game.LEVEL_FLOOR-1380))
	torque_shutter=game.structure(Rect2(x,1120,54,260))
	x=game.room_start(game.room_index(6))+1900.0
	game.structure(Rect2(x,game.TURBINE_TOP,54,1330.0-game.TURBINE_TOP))
	game.structure(Rect2(x,1570,54,game.LEVEL_FLOOR-1570))
	induction_shutter=game.structure(Rect2(x,1330,54,240))
	x=game.room_start(game.room_index(18))+2580.0
	game.structure(Rect2(x,game.TURBINE_TOP,54,1330.0-game.TURBINE_TOP))
	game.structure(Rect2(x,1570,54,game.LEVEL_FLOOR-1570))
	compressor_shutter=game.structure(Rect2(x,1330,54,240))
	for id in [14,17]:
		x=game.room_start(game.room_index(id))+(1850.0 if id==14 else 1950.0)
		game.structure(Rect2(x,game.TURBINE_TOP,54,1330.0-game.TURBINE_TOP))
		game.structure(Rect2(x,1570,54,game.LEVEL_FLOOR-1570))
		balance_shutters[id]=game.structure(Rect2(x,1330,54,240))

func enter(index: int) -> void:
	current_room=index
	nodes=rooms[index].duplicate(true)
	for n in nodes:
		if n.wall>=0: game.walls[n.wall].alive=true
		if n.load>=0:
			game.walls[n.load].alive=false
			if game.room_id(index)==9 and n.kind=="fall":
				# The load is visible and supported BEFORE the cut. Its offset
				# means an unattended fall cannot hit the remote receiver.
				var w: Dictionary=game.walls[n.load]
				w.rect=Rect2(load_start(n)-Vector2(27,24),Vector2(54,48))
				w.alive=true
				w.fixed=true
				w.movable=false
				w.flying=false
	for n in nodes:
		if n.get("physical_weight",false):
			game.walls[n.plate].rect.position=Vector2(n.p)+Vector2(-112,26)
	if balance_shutters.has(game.room_id(index)):
		var gate: Dictionary=game.walls[balance_shutters[game.room_id(index)]]
		gate.rect.size.y=240.0
		gate.alive=true
	if game.room_id(index)==3: game.walls[torque_shutter].alive=true
	if game.room_id(index)==6: game.walls[induction_shutter].alive=true
	if game.room_id(index)==18:
		var shutter: Dictionary=game.walls[compressor_shutter]
		shutter.alive=true
		shutter.rect.size.y=240.0
	refresh()

func restore(index: int,state: Array) -> void:
	current_room=index
	nodes=state.duplicate(true)

func load_start(n: Dictionary) -> Vector2:
	var p: Vector2=n.p
	match n.kind:
		"fall": return p+Vector2(-230,-700)
		"chain": return p+Vector2(-370,170)
		"weight": return p+Vector2(-230,180)
		_: return p+Vector2(-340,0)

func socket(n: Dictionary) -> Vector2:
	if n.get("physical_weight",false):
		var r: Rect2=game.walls[n.plate].rect
		return Vector2(r.get_center().x,r.position.y-26)
	return Vector2(n.p)-Vector2(210,0) if n.kind=="chain" else Vector2(n.p)

func actor(index: int):
	for e in game.enemies:
		if e.encounter==1000+index: return e
	return null

func live(n: Dictionary) -> bool:
	return bool(n.done) or float(n.left)>0.0 or (n.get("physical_weight",false) and n.seated)

func ready(n: Dictionary) -> bool:
	for dep in n.deps:
		if not live(nodes[int(dep)]): return false
	return true

func complete() -> bool:
	return not nodes.is_empty() and bool(nodes[-1].done)

func progress() -> int:
	var count: int=0
	for n in nodes:
		if n.done or n.get("retired",false): count+=1
	return count

func retire_consumed_pulses() -> void:
	for i in range(nodes.size()):
		var n: Dictionary=nodes[i]
		if n.get("pulse",0.0)<=0.0 or n.get("retired",false): continue
		var consumers: int=0
		var complete_consumers: int=0
		for other in nodes:
			if i not in other.deps: continue
			consumers+=1
			if other.done: complete_consumers+=1
		if consumers>0 and consumers==complete_consumers:
			n.retired=true

func next_index() -> int:
	# Test/marker preference only; actual gameplay never auto-executes a node.
	for i in range(nodes.size()):
		var n: Dictionary=nodes[i]
		if ready(n) and not live(n) and not n.get("retired",false) and n.kind!="merge":
			if n.get("pulse",0.0)>0.0:
				var needed: bool=false
				for other in nodes:
					if i in other.deps and not other.done: needed=true
				if not needed: continue
			return i
	return -1

func objective() -> Vector2:
	# Show the machine's output, not the next solution. The causal wiring
	# and active components are the clues; the solver preference is test-only.
	return Vector2(nodes[-1].p) if not nodes.is_empty() else Vector2(game.room_end(current_room)-100,game.TRAVEL_Y)

func reset_load(n: Dictionary) -> void:
	var w: Dictionary=game.walls[n.load]
	var falling: bool=game.room_id(current_room)==9 and n.kind=="fall"
	var start: Vector2=load_start(n)
	if falling and n.released:
		start=Vector2(n.p)-Vector2(340,0)
		n.recovered=true
	w.rect=Rect2(start-Vector2(27,24),Vector2(54,48))
	w.alive=true
	w.fixed=false
	w.movable=true if falling else n.kind!="fall"
	w.flying=n.kind=="fall" and not n.recovered
	if falling: n.released=true
	w.vel=Vector2.ZERO
	w.throw_hits={}
	w.hp=w.max
	n.retry=0.0

func refresh() -> void:
	for i in range(nodes.size()):
		var n: Dictionary=nodes[i]
		if n.done or not ready(n): continue
		if not n.active:
			n.active=true
			if n.wall>=0: game.walls[n.wall].fixed=false
			if n.kind in ["dash","throw","fall"]: game.machine_actor(n.p,n.kind,i)
			if n.load>=0: reset_load(n)
		if n.kind=="merge" and not n.get("crossing",false): resolve(n)

func resolve(n: Dictionary) -> void:
	if live(n): return
	if n.get("pulse",0.0)>0.0:
		n.left=float(n.pulse)
	else: n.done=true
	var at: Vector2=contact_point(n)
	game.ring(at,85.0,DONE_COLOR)
	if n.kind in ["dash","throw","fall","weight"]:
		game.sound(game.impact_sound,-12.0,0.83)
	elif n.kind in ["cut","beam"]:
		game.sound(game.zap_sound,-14.0,0.92)
	else: game.sound(game.zap_sound,-12.0,1.18)

func accept_impact(e,channel: String,impulse: Vector2) -> bool:
	var i: int=e.encounter-1000
	if i<0 or i>=nodes.size(): return false
	var n: Dictionary=nodes[i]
	if not ready(n): return false
	if n.kind=="dash":
		var axis: Vector2=Vector2(float(n.axis[0]),float(n.axis[1]))
		return channel=="dash" and impulse.normalized().dot(axis)>=0.72
	return channel in ["throw","smash"] if n.kind=="throw" else channel=="throw"

func is_flywheel(e) -> bool:
	var i: int=e.encounter-1000
	return i>=0 and i<nodes.size() and nodes[i].get("flywheel",false)

func apply_torque(e,impulse: Vector2) -> void:
	var n: Dictionary=nodes[e.encounter-1000]
	var axis: Vector2=Vector2(float(n.axis[0]),float(n.axis[1]))
	# Actual momentum projected onto the drive face, with damping and a mechanical stop.
	n.omega=clampf(float(n.omega)+maxf(0.0,impulse.dot(axis))*0.014,0.0,5.2)
	e.flash=0.12
	e.impact_lock=0.22
	game.ring(e.pos,62.0,READY_COLOR)

func tick_flywheels(dt: float) -> void:
	for i in range(nodes.size()):
		var n: Dictionary=nodes[i]
		if not n.get("flywheel",false) or n.done or not n.active: continue
		n.angle=minf(1.65,float(n.angle)+float(n.omega)*dt)
		n.omega=move_toward(float(n.omega),0.0,2.2*dt)
		if n.angle>=1.649:
			var e=actor(i)
			if e!=null: e.alive=false
			resolve(n)

func contact_point(n: Dictionary) -> Vector2:
	var p: Vector2=n.p
	if n.get("optical",false):
		return p+Vector2(0,sin(game.time*1.35+float(n.x))*95.0)
	if n.get("moving_contact",false):
		return p+Vector2(sin(game.time*1.15+float(n.x))*52.0,sin(game.time*1.6+float(n.x))*145.0)
	return p

func bridge_point(n: Dictionary) -> Vector2:
	var w: Dictionary=game.walls[n.load]
	return w.rect.get_center() if w.alive else Vector2.INF

func bridge_connected(n: Dictionary) -> bool:
	var w: Dictionary=game.walls[n.load]
	if not w.alive: return false
	var first: Vector2=Vector2(n.p)-Vector2(420,0)
	var last: Vector2=n.p
	var p: Vector2=w.rect.get_center()
	return first.distance_to(p)<=game.ELECTRIC_JUMP and last.distance_to(p)<=game.ELECTRIC_JUMP and game.sf.visible(first,p,n.load) and game.sf.visible(p,last,n.load)

func tick(dt: float) -> void:
	tick_flywheels(dt)
	if game.room_id(current_room)==3: game.walls[torque_shutter].alive=not nodes[3].done
	if game.room_id(current_room)==6: game.walls[induction_shutter].alive=not (nodes[1].done and nodes[2].done)
	# Capacitors store charge for a finite interval. Their light and ring drain with it.
	for n in nodes:
		if n.left>0.0:
			n.left=maxf(0.0,float(n.left)-dt)
			if n.left<=0.0: n.charge=0.0
	refresh()
	for i in range(nodes.size()):
		var n: Dictionary=nodes[i]
		if n.done or not n.active or not ready(n): continue
		match n.kind:
			"cut":
				if not game.walls[n.wall].alive: resolve(n)
			"dash","throw","fall":
				var e=actor(i)
				if e!=null and not e.alive:
					resolve(n)
					continue
		if n.load<0 or (n.seated and not n.get("dynamic_chain",false) and not n.get("physical_weight",false)) or n.done: continue
		var w: Dictionary=game.walls[n.load]
		var p: Vector2=w.rect.get_center()
		if not w.alive or p.x<game.room_start(current_room)+70 or p.x>game.room_end(current_room)-70 or (n.kind=="fall" and game.room_id(current_room)!=9 and not w.flying):
			n.retry+=dt
			if n.get("dynamic_chain",false): n.seated=false
			if n.retry>=0.8 and game.held_wall!=n.load: reset_load(n)
			continue
		n.retry=0.0
		if n.get("physical_weight",false): continue
		if n.get("dynamic_chain",false):
			# No snap, removal or hidden socket. A correctly positioned free
			# conductor can rest on its support; moving/destroying it breaks the route.
			if bridge_connected(n) and game.held_wall!=n.load and w.vel.length()<160.0:
				w.flying=false
				w.vel=Vector2.ZERO
			n.seated=bridge_connected(n) and game.held_wall!=n.load and not w.flying
			continue
		if n.kind in ["weight","chain"] and game.held_wall!=n.load and p.distance_to(socket(n))<=38.0 and w.vel.length()<160.0:
			n.seated=true
			w.rect=Rect2(socket(n)-Vector2(27,24),Vector2(54,48))
			w.alive=false
			w.flying=false
			w.vel=Vector2.ZERO
			game.ring(socket(n),55,DONE_COLOR)
			game.sound(game.impact_sound,-10.0,1.05)
			if n.kind=="weight": resolve(n)
	refresh()
	if game.room_id(current_room) in [14,17]:
		tick_balance(dt)
		refresh()
	if game.room_id(current_room)==18:
		tick_compressor(dt)
		refresh()
	retire_consumed_pulses()

func tick_compressor(dt: float) -> void:
	var n: Dictionary=nodes[4]
	var w: Dictionary=game.walls[compressor_shutter]
	var x: float=game.room_start(current_room)+2580.0
	var available: bool=n.done or ready(n)
	var target: float=1.0 if available else 0.0
	var next: float=move_toward(float(n.travel),target,dt*2.5)
	var candidate:=Rect2(x,1330,54,maxf(0.1,240.0*(1.0-next)))
	# A closing safety edge stalls rather than intersecting the player.
	var blocks_payload: bool=false
	if game.held_wall>=0:
		var payload: Dictionary=game.walls[game.held_wall]
		blocks_payload=payload.alive and candidate.intersects(payload.rect)
	if next<float(n.travel) and (candidate.grow(game.PLAYER_R+3).has_point(game.pos) or blocks_payload):
		next=float(n.travel)
		candidate=Rect2(x,1330,54,maxf(0.1,240.0*(1.0-next)))
	n.travel=next
	w.rect=candidate
	w.alive=next<0.999

func observe_compressor_crossing(from: Vector2,to: Vector2) -> void:
	if game.room_id(current_room)!=18 or nodes.size()<5: return
	var n: Dictionary=nodes[4]
	if n.done: return
	var x: float=game.room_start(current_room)+2580.0+27.0
	if from.x>=x or to.x<x or to.x<=from.x: return
	var y: float=lerpf(from.y,to.y,(x-from.x)/(to.x-from.x))
	var w: Dictionary=game.walls[compressor_shutter]
	var top: float=w.rect.end.y if w.alive else 1330.0
	# Crossing the real aperture during the closing stroke is valid too.
	# The safety edge stalls for an overlapping player, so no timer race.
	if y<top+game.PLAYER_R-0.01 or y>1570-game.PLAYER_R+0.01: return
	resolve(n)
	game.burst(Vector2(x,1450),Vector2.UP*120,DONE_COLOR,16)

func compressor_crossing_ready() -> bool:
	return game.room_id(current_room)==18 and not nodes[4].done and ready(nodes[4])

func electric_contact(origin: Vector2,direction: Vector2,point: Vector2) -> bool:
	var delta: Vector2=point-origin
	return delta.length()>0.01 and delta.length()<=game.ELECTRIC_RANGE and delta.normalized().dot(direction)>=game.ELECTRIC_CONE_DOT and not game.line_blocked(origin,point)

func energy(dt: float) -> void:
	var origin: Vector2=game.laser_eye()
	var direction: Vector2=game.electric_direction(origin)
	var best: int=-1
	var distance: float=INF
	# Select a single real electrical contact, no phantom parallel weapon damage.
	if game.lightning and game.electric_chain.is_empty():
		for i in range(nodes.size()):
			var n: Dictionary=nodes[i]
			if live(n) or n.get("retired",false) or not ready(n) or n.kind not in ["charge","chain"]: continue
			if n.kind=="chain" and not (bridge_connected(n) if n.get("dynamic_chain",false) else n.seated): continue
			var point: Vector2=Vector2(n.p)-Vector2(420,0) if n.kind=="chain" else contact_point(n)
			if electric_contact(origin,direction,point) and origin.distance_to(point)<distance:
				best=i
				distance=origin.distance_to(point)
	for i in range(nodes.size()):
		var n: Dictionary=nodes[i]
		if live(n) or n.get("retired",false) or not ready(n): continue
		var contact: bool=false
		if i==best:
			if n.kind=="chain":
				var first: Vector2=Vector2(n.p)-Vector2(420,0)
				var dynamic: bool=n.get("dynamic_chain",false)
				var bridge: Vector2=bridge_point(n) if dynamic else socket(n)
				var last: Vector2=n.p
				contact=bridge_connected(n) if dynamic else (first.distance_to(bridge)<=game.ELECTRIC_JUMP and bridge.distance_to(last)<=game.ELECTRIC_JUMP and not game.line_blocked(first,bridge) and not game.line_blocked(bridge,last))
				if contact: game.arcs.assign([origin,first,bridge,last])
			else:
				contact=true
				game.arcs.assign([origin,contact_point(n)])
		elif n.kind=="beam" and game.laser:
			var end: Vector2=game.beam_end
			var offset: Vector2=end-origin
			if offset.length()>0.01:
				contact=game.ray_circle(origin,offset.normalized(),contact_point(n),32.0,offset.length())>=0.0
		if n.kind in ["charge","chain","beam"]:
			n.charge=clampf(float(n.charge)+(dt if contact else -dt*0.55),0.0,1.0)
			if n.charge>=0.999: resolve(n)

func draw_actor(e) -> void:
	var p: Vector2=e.pos
	game.draw_circle(p,e.radius,Color("36454f"))
	game.draw_arc(p,e.radius-3,0,TAU,30,READY_COLOR,8)
	game.draw_circle(p,13,Color("d98d54"))

func draw() -> void:
	if nodes.is_empty(): return
	if game.room_id(current_room) in [14,17]: draw_balance()
	if game.room_id(current_room)==18:
		var x: float=game.room_start(current_room)+2580.0
		var p: Vector2=Vector2(x+27,1330)
		var travel: float=nodes[4].travel
		game.draw_rect(Rect2(p-Vector2(57,80),Vector2(114,80)),Color("34424c"))
		game.draw_line(p-Vector2(0,65),p+Vector2(0,240*(1-travel)),READY_COLOR,13)
		for y in range(1350,1570,30):
			game.draw_line(Vector2(x-12,y),Vector2(x-5,y),DONE_COLOR if nodes[4].done else READY_COLOR,5)
	for n in nodes:
		var p: Vector2=contact_point(n)
		for dep in n.deps:
			var previous: Dictionary=nodes[int(dep)]
			var q: Vector2=contact_point(previous)
			var elbow: Vector2=Vector2(p.x,q.y)
			var points: PackedVector2Array=PackedVector2Array([q,elbow,p])
			game.draw_polyline(points,Color("26323c"),13)
			var connected: bool=live(previous) or n.done or previous.get("retired",false)
			game.draw_polyline(points,DONE_COLOR if connected else LOCK_COLOR,4)
			# Repeated directional chevrons communicate transmission, not input sequence.
			var delta: Vector2=p-elbow
			if delta.length()<30: delta=elbow-q
			if delta.length()>30:
				var v: Vector2=delta.normalized()
				var tip: Vector2=p-v*65
				var side: Vector2=v.orthogonal()
				var color: Color=DONE_COLOR if connected else LOCK_COLOR
				game.draw_polyline(PackedVector2Array([tip-v*13+side*8,tip,tip-v*13-side*8]),color,3)
	for i in range(nodes.size()):
		var n: Dictionary=nodes[i]
		if n.get("physical_weight",false): continue
		var p: Vector2=contact_point(n)
		var consumed: bool=n.get("retired",false)
		var c: Color=DONE_COLOR if live(n) or consumed else (READY_COLOR if ready(n) else LOCK_COLOR)
		# Different housings express the component type even without color.
		if n.kind in ["dash","merge"]:
			game.draw_circle(p,48,Color(0.08,0.12,0.16,0.85))
			game.draw_arc(p,46,0,TAU,32,c,3)
		elif n.kind in ["charge","chain"]:
			game.draw_rect(Rect2(p-Vector2(37,44),Vector2(74,88)),Color("263b48"))
			game.draw_rect(Rect2(p-Vector2(37,44),Vector2(74,88)),c,false,3)
			for j in range(4): game.draw_line(p+Vector2(-33,-32+j*21),p+Vector2(-26,-32+j*21),c,3)
		elif n.kind=="beam":
			game.draw_colored_polygon(PackedVector2Array([p+Vector2(-42,-26),p+Vector2(0,-46),p+Vector2(42,-26),p+Vector2(42,26),p+Vector2(0,46),p+Vector2(-42,26)]),Color("493b36"))
			game.draw_arc(p,42,-PI/2,PI/2,20,c,3)
		else:
			game.draw_rect(Rect2(p-Vector2(46,39),Vector2(92,78)),Color("39434a"))
			game.draw_rect(Rect2(p-Vector2(46,39),Vector2(92,78)),c,false,3)
		game.draw_circle(p+Vector2(34,-34),5,c)
		match n.kind:
			"cut":
				game.draw_rect(Rect2(p-Vector2(23,30),Vector2(46,60)),c,false,4)
				for j in range(3): game.draw_line(p+Vector2(-20,-20+j*18),p+Vector2(20,-10+j*18),c,4)
			"dash":
				var axis: Vector2=Vector2(float(n.axis[0]),float(n.axis[1]))
				var side: Vector2=axis.orthogonal()
				game.draw_colored_polygon(PackedVector2Array([p+axis*26,p-axis*12+side*20,p-axis*12-side*20]),c)
				game.draw_line(p-axis*45,p-axis*13,c,7)
				if n.get("flywheel",false):
					# Spokes and the mechanical stop move with the actual state.
					game.draw_arc(p,58,-PI/2,-PI/2+1.65,24,Color("53636e"),8)
					game.draw_arc(p,58,-PI/2,-PI/2+float(n.angle),24,c,8)
					for k in range(4):
						var spoke: Vector2=Vector2.from_angle(float(n.angle)+k*PI/2)
						game.draw_line(p+spoke*15,p+spoke*38,c,6)
			"throw","fall":
				game.draw_rect(Rect2(p-Vector2(28,20),Vector2(56,40)),c,false,5)
				game.draw_line(p+Vector2(-20,0),p+Vector2(20,0),c,7)
				if n.kind=="fall":
					var at: Vector2=load_start(n)
					if not n.released:
						var support: Vector2=nodes[int(n.deps[0])].p
						game.draw_line(support,at,Color("b9c4cb"),9)
					else:
						game.draw_line(p-Vector2(40,50),p+Vector2(40,-50),Color(c,0.45),4)
			"charge","chain":
				for side in [-1,1]:
					game.draw_line(p+Vector2(side*19,23),p+Vector2(side*19,-23),c,7)
					game.draw_circle(p+Vector2(side*19,-23),7,c)
				if n.kind=="chain":
					var first: Vector2=p-Vector2(420,0)
					var mid: Vector2=socket(n)
					game.draw_circle(first,20,c,false,4)
					if n.get("dynamic_chain",false):
						# Two physical reach zones overlap, not an exact socket.
						game.draw_arc(first,game.ELECTRIC_JUMP,-0.68,0.68,24,Color(c,0.35),2)
						game.draw_arc(p,game.ELECTRIC_JUMP,PI-0.68,PI+0.68,24,Color(c,0.35),2)
						if bridge_connected(n):
							var bridge: Vector2=bridge_point(n)
							game.draw_polyline(PackedVector2Array([first,bridge,p]),DONE_COLOR,4)
					else:
						game.draw_rect(Rect2(mid-Vector2(32,28),Vector2(64,56)),c,false,3)
						game.draw_line(first,mid,Color(c,0.45),3)
						game.draw_line(mid,p,Color(c,0.45),3)
			"beam":
				if n.get("optical",false):
					var rail: Vector2=n.p
					game.draw_line(rail-Vector2(55,115),rail+Vector2(-55,115),Color("788b94"),7)
					game.draw_line(p-Vector2(55,0),p-Vector2(34,0),c,6)
				game.draw_arc(p,26,-PI*0.8,PI*0.8,24,c,9)
				game.draw_circle(p,11,c)
			"weight":
				game.draw_rect(Rect2(p-Vector2(34,29),Vector2(68,58)),c,false,5)
				game.draw_line(p+Vector2(-42,36),p+Vector2(42,36),c,6)
			"merge":
				for a in range(6):
					var v: Vector2=Vector2.from_angle(a*TAU/6)
					game.draw_line(p+v*13,p+v*34,c,10)
				game.draw_circle(p,18,c,false,4)
		if n.seated and not n.get("dynamic_chain",false):
			game.draw_rect(Rect2(socket(n)-Vector2(27,24),Vector2(54,48)),DONE_COLOR)
		if n.load>=0 and game.walls[n.load].alive:
			var w: Dictionary=game.walls[n.load]
			game.draw_rect(w.rect.grow(-4),c,false,4)
			game.draw_line(w.rect.get_center()-Vector2(16,0),w.rect.get_center()+Vector2(16,0),c,5)
			if n.get("dynamic_chain",false):
				for side in [-1,1]:
					var terminal: Vector2=w.rect.get_center()+Vector2(side*22,0)
					game.draw_line(terminal-Vector2(0,11),terminal+Vector2(0,11),Color("a6e7ff"),5)
		if n.get("pulse",0.0)>0.0 and n.left>0.0 and not consumed:
			game.draw_arc(p,57,-PI/2,-PI/2+TAU*float(n.left)/float(n.pulse),40,DONE_COLOR,5)
		elif n.charge>0.0 and not live(n):
			game.draw_arc(p,57,-PI/2,-PI/2+TAU*float(n.charge),40,c,5)

# Navigation helper is a test utility; the actual route is solid geometry.
func passage_route(target: Vector2) -> Vector2:
	var x: float=game.room_start(current_room)
	var id: int=game.room_id(current_room)
	if id not in [3,6,14,17,18]: return target
	var offsets: Dictionary={3:2460.0,6:1900.0,14:1850.0,17:1950.0,18:2580.0}
	var wall_x: float=x+float(offsets[id])
	var gap_y: float=1250.0 if id==3 else 1450.0
	var clearance: float=game.PLAYER_R+8.0
	var crossing_right: bool=target.x>wall_x+54+clearance and game.pos.x<=wall_x+54+clearance
	var crossing_left: bool=target.x<wall_x-clearance and game.pos.x>=wall_x-clearance
	if crossing_right or crossing_left:
		if absf(game.pos.y-gap_y)>55: return Vector2(game.pos.x,gap_y)
		return Vector2(wall_x+(175.0 if crossing_right else -150.0),gap_y)
	return target

# A pressure surface reads actual released cargo, regardless of its authored ID.
# The original payloads remain recoverable, but are never consumed by a socket.
func plate_loads(n: Dictionary) -> Array[int]:
	var result: Array[int]=[]
	if not n.active: return result
	var r: Rect2=game.walls[n.plate].rect
	for i in range(game.walls.size()):
		var w: Dictionary=game.walls[i]
		if not w.alive or w.fixed or not w.movable or game.held_wall==i or w.vel.length()>160.0: continue
		var box: Rect2=w.rect
		if absf(box.end.y-r.position.y)>(4.0 if w.flying else 13.0): continue
		if box.get_center().x<r.position.x+box.size.x*0.5 or box.get_center().x>r.end.x-box.size.x*0.5: continue
		# Resolve low-speed top contact as a resting support; do not remove cargo.
		w.rect.position.y=r.position.y-box.size.y
		w.flying=false
		w.vel=Vector2.ZERO
		result.append(i)
	return result

func plate_mass(loads: Array[int]) -> float:
	var mass: float=0.0
	for i in loads: mass+=game.sf.mass_of(game.walls[i])
	return mass

func move_plate(n: Dictionary,loads: Array[int],target: float,dt: float) -> void:
	var plate: Dictionary=game.walls[n.plate]
	var next: float=move_toward(float(n.travel),target,dt*1.8)
	var movement: float=(next-float(n.travel))*104.0
	if absf(movement)<0.001: return
	var candidate: Rect2=plate.rect
	candidate.position.y+=movement
	if candidate.grow(game.PLAYER_R+2).has_point(game.pos): return
	if game.held_wall>=0 and candidate.intersects(game.walls[game.held_wall].rect): return
	# Supported masses follow the plate, not an animation detached from collision.
	for index in loads:
		var payload: Dictionary=game.walls[index]
		var moved: Rect2=payload.rect
		moved.position.y+=movement
		if moved.grow(game.PLAYER_R+2).has_point(game.pos): return
	for index in loads:
		game.walls[index].rect.position.y+=movement
	plate.rect=candidate
	n.travel=next

func balance_merge() -> Dictionary:
	return nodes[2 if game.room_id(current_room)==14 else 4]

func tick_balance(dt: float) -> void:
	var id: int=game.room_id(current_room)
	var left: Dictionary=nodes[0 if id==14 else 2]
	var right: Dictionary=nodes[1 if id==14 else 3]
	var merge: Dictionary=balance_merge()
	var a: Array[int]=plate_loads(left)
	var b: Array[int]=plate_loads(right)
	left.mass_on=plate_mass(a)
	right.mass_on=plate_mass(b)
	if not merge.done:
		left.seated=left.mass_on>=1.6
		right.seated=right.mass_on>=1.6
	var balanced: bool=absf(float(left.mass_on)-float(right.mass_on))<=0.65
	if id==14:
		move_plate(left,a,clampf(float(left.mass_on)/2.2,0,1),dt)
		move_plate(right,b,clampf(float(right.mass_on)/2.2,0,1),dt)
	else:
		var difference: float=clampf((float(left.mass_on)-float(right.mass_on))/2.2,-1,1)
		move_plate(left,a,difference,dt)
		move_plate(right,b,-difference,dt)
	var condition: bool=left.seated and right.seated and (minf(left.travel,right.travel)>0.65 if id==14 else (balanced and absf(left.travel)<0.25 and absf(right.travel)<0.25))
	var gate: Dictionary=game.walls[balance_shutters[id]]
	var next: float=move_toward(float(merge.travel),1.0 if merge.done or condition else 0.0,dt*1.6)
	var candidate: Rect2=gate.rect
	candidate.size.y=maxf(0.1,240.0*(1.0-next))
	if next<float(merge.travel) and (candidate.grow(game.PLAYER_R+3).has_point(game.pos) or (game.held_wall>=0 and candidate.intersects(game.walls[game.held_wall].rect))): return
	merge.travel=next
	gate.rect=candidate
	gate.alive=next<0.999

func balance_crossing_ready() -> bool:
	return not balance_merge().done and float(balance_merge().travel)>0.85

func observe_balance_crossing(from: Vector2,to: Vector2) -> void:
	var id: int=game.room_id(current_room)
	if id not in [14,17]: return
	var merge: Dictionary=balance_merge()
	if merge.done: return
	var gate: Dictionary=game.walls[balance_shutters[id]]
	var x: float=gate.rect.get_center().x
	if from.x>=x or to.x<x or to.x<=from.x: return
	var y: float=lerpf(from.y,to.y,(x-from.x)/(to.x-from.x))
	var top: float=gate.rect.end.y if gate.alive else 1330.0
	if y<top+game.PLAYER_R-0.01 or y>1570-game.PLAYER_R+0.01: return
	for dep in merge.deps: nodes[int(dep)].done=true
	resolve(merge)
	game.burst(Vector2(x,1450),Vector2.UP*120,DONE_COLOR,18)

func draw_balance() -> void:
	var id: int=game.room_id(current_room)
	var merge: Dictionary=balance_merge()
	for n in nodes:
		if not n.get("physical_weight",false): continue
		var r: Rect2=game.walls[n.plate].rect
		var p: Vector2=r.get_center()
		var start: Vector2=Vector2(n.p)+Vector2(0,37)
		var hue: Color=DONE_COLOR if n.seated or n.done else READY_COLOR
		for side in [-1,1]:
			var rail: Vector2=start+Vector2(side*122,0)
			game.draw_line(rail-Vector2(0,120),rail+Vector2(0,120),Color("687986"),7)
			game.draw_line(rail+Vector2(0,p.y-start.y),p+Vector2(side*103,0),hue,7)
		game.draw_rect(r,Color("54636d"))
		game.draw_rect(r,hue,false,3)
		for j in range(4):
			var active: bool=float(n.mass_on)>float(j)*0.55
			game.draw_rect(Rect2(p+Vector2(-42+j*23,16),Vector2(16,8)),hue if active else LOCK_COLOR)
		if n.load>=0 and game.walls[n.load].alive:
			var w: Dictionary=game.walls[n.load]
			game.draw_rect(w.rect.grow(-4),READY_COLOR,false,3)
	var gate: Dictionary=game.walls[balance_shutters[id]]
	var g: Vector2=Vector2(gate.rect.get_center().x,1330)
	game.draw_rect(Rect2(g-Vector2(48,55),Vector2(96,55)),Color("33434d"))
	game.draw_line(g-Vector2(0,43),g+Vector2(0,240*(1-float(merge.travel))),DONE_COLOR if merge.done else READY_COLOR,11)
