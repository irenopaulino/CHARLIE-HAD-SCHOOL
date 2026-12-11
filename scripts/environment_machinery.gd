extends RefCounted
# Authored dependency graphs; state remains independent of renderer and controls.
const DEFINITIONS := {
	3: [{"kind":"dash","x":550,"y":1840,"deps":[],"axis":[1,0]},{"kind":"dash","x":1300,"y":850,"deps":[0],"axis":[0,-1]},{"kind":"dash","x":1350,"y":1850,"deps":[0],"axis":[0,1]},{"kind":"dash","x":2100,"y":1250,"deps":[1,2],"axis":[-1,0]},{"kind":"dash","x":2880,"y":1780,"deps":[3],"axis":[1,0]}],
	6: [{"kind":"cut","x":500,"y":1830,"deps":[]},{"kind":"chain","x":1450,"y":850,"deps":[0]},{"kind":"charge","x":650,"y":900,"deps":[0]},{"kind":"charge","x":2200,"y":1850,"deps":[1,2],"pulse":9},{"kind":"charge","x":2860,"y":1000,"deps":[1],"pulse":9},{"kind":"merge","x":2650,"y":1450,"deps":[3,4]},{"kind":"dash","x":2950,"y":1850,"deps":[5],"axis":[0,1]}],
	8: [{"kind":"cut","x":520,"y":1800,"deps":[]},{"kind":"beam","x":1200,"y":1050,"deps":[0],"pulse":10},{"kind":"beam","x":1770,"y":1050,"deps":[0],"pulse":10},{"kind":"merge","x":1500,"y":1350,"deps":[1,2]},{"kind":"cut","x":2150,"y":1820,"deps":[3]},{"kind":"beam","x":2860,"y":830,"deps":[4]},{"kind":"cut","x":2850,"y":1770,"deps":[5]}],
	9: [{"kind":"cut","x":540,"y":850,"deps":[]},{"kind":"fall","x":950,"y":1740,"deps":[0]},{"kind":"cut","x":1650,"y":900,"deps":[1]},{"kind":"fall","x":2050,"y":1780,"deps":[2]},{"kind":"dash","x":2850,"y":900,"deps":[1,3],"axis":[0,-1]},{"kind":"cut","x":2850,"y":1850,"deps":[4]}],
	11: [{"kind":"charge","x":500,"y":1800,"deps":[]},{"kind":"charge","x":1250,"y":850,"deps":[0],"pulse":10},{"kind":"charge","x":1250,"y":1850,"deps":[0],"pulse":10},{"kind":"merge","x":1700,"y":1350,"deps":[1,2]},{"kind":"charge","x":2200,"y":850,"deps":[3],"pulse":10},{"kind":"charge","x":2850,"y":1820,"deps":[3],"pulse":10},{"kind":"merge","x":2700,"y":1350,"deps":[4,5]},{"kind":"charge","x":2950,"y":850,"deps":[6]}],
	12: [{"kind":"cut","x":500,"y":1820,"deps":[]},{"kind":"chain","x":1350,"y":900,"deps":[0]},{"kind":"chain","x":2200,"y":1840,"deps":[0]},{"kind":"charge","x":2800,"y":900,"deps":[1,2],"pulse":12},{"kind":"beam","x":1250,"y":1780,"deps":[1,2],"pulse":12},{"kind":"merge","x":1950,"y":1300,"deps":[3,4]},{"kind":"throw","x":2900,"y":1800,"deps":[5]}],
	14: [{"kind":"weight","x":600,"y":850,"deps":[]},{"kind":"weight","x":1200,"y":1800,"deps":[]},{"kind":"merge","x":1500,"y":1400,"deps":[0,1]},{"kind":"throw","x":2150,"y":850,"deps":[2]},{"kind":"weight","x":2850,"y":850,"deps":[3]},{"kind":"throw","x":2850,"y":1800,"deps":[2,4]}],
	17: [{"kind":"cut","x":500,"y":850,"deps":[]},{"kind":"cut","x":500,"y":1800,"deps":[]},{"kind":"weight","x":1350,"y":850,"deps":[0]},{"kind":"weight","x":1350,"y":1800,"deps":[1]},{"kind":"merge","x":1800,"y":1350,"deps":[2,3]},{"kind":"throw","x":2300,"y":850,"deps":[4]},{"kind":"dash","x":2870,"y":1800,"deps":[5],"axis":[0,1]}],
	18: [{"kind":"beam","x":500,"y":1750,"deps":[]},{"kind":"dash","x":1250,"y":850,"deps":[0],"axis":[0,-1]},{"kind":"charge","x":1800,"y":1800,"deps":[1],"pulse":10},{"kind":"beam","x":2200,"y":850,"deps":[1],"pulse":10},{"kind":"merge","x":2400,"y":1350,"deps":[2,3]},{"kind":"throw","x":2850,"y":850,"deps":[4]},{"kind":"dash","x":2850,"y":1800,"deps":[5],"axis":[0,1]}],
	20: [{"kind":"cut","x":500,"y":850,"deps":[]},{"kind":"weight","x":500,"y":1810,"deps":[]},{"kind":"chain","x":1400,"y":850,"deps":[0,1]},{"kind":"throw","x":1400,"y":1800,"deps":[0,1]},{"kind":"charge","x":2200,"y":850,"deps":[2,3],"pulse":12},{"kind":"beam","x":2200,"y":1800,"deps":[2,3],"pulse":12},{"kind":"merge","x":2600,"y":1320,"deps":[4,5]},{"kind":"dash","x":2880,"y":850,"deps":[6],"axis":[-1,0]},{"kind":"dash","x":2880,"y":1800,"deps":[7],"axis":[0,1]}]
}
const DONE_COLOR := Color("8ee2b4")
const READY_COLOR := Color("e7b56d")
const LOCK_COLOR := Color("596773")
var game
var rooms: Dictionary={}
var nodes: Array=[]
var current_room: int=-1

func build() -> void:
	rooms.clear()
	nodes.clear()
	for key in DEFINITIONS:
		var list: Array=[]
		for original in DEFINITIONS[key]:
			var n: Dictionary=original.duplicate(true)
			n.p=Vector2(game.room_start(key)+float(n.x),float(n.y))
			n.wall=-1
			n.load=-1
			n.done=false
			n.active=false
			n.charge=0.0
			n.left=0.0
			n.seated=false
			n.retry=0.0
			n.retired=false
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
			list.append(n)
		rooms[key]=list

func enter(index: int) -> void:
	current_room=index
	nodes=rooms[index].duplicate(true)
	for n in nodes:
		if n.wall>=0: game.walls[n.wall].alive=true
		if n.load>=0: game.walls[n.load].alive=false
	refresh()

func restore(index: int,state: Array) -> void:
	current_room=index
	nodes=state.duplicate(true)

func load_start(n: Dictionary) -> Vector2:
	var p: Vector2=n.p
	match n.kind:
		"fall": return p-Vector2(0,700)
		"chain": return p+Vector2(-370,170)
		"weight": return p+Vector2(-230,180)
		_: return p+Vector2(-340,0)

func socket(n: Dictionary) -> Vector2:
	return Vector2(n.p)-Vector2(210,0) if n.kind=="chain" else Vector2(n.p)

func actor(index: int):
	for e in game.enemies:
		if e.encounter==1000+index: return e
	return null

func live(n: Dictionary) -> bool:
	return bool(n.done) or float(n.left)>0.0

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
	w.rect=Rect2(load_start(n)-Vector2(27,24),Vector2(54,48))
	w.alive=true
	w.fixed=false
	w.movable=n.kind!="fall"
	w.flying=n.kind=="fall"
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
		if n.kind=="merge": resolve(n)

func resolve(n: Dictionary) -> void:
	if live(n): return
	if n.get("pulse",0.0)>0.0:
		n.left=float(n.pulse)
	else: n.done=true
	game.ring(n.p,85.0,DONE_COLOR)
	game.sound(game.zap_sound,-12.0,1.18)

func accept_impact(e,channel: String,impulse: Vector2) -> bool:
	var i: int=e.encounter-1000
	if i<0 or i>=nodes.size(): return false
	var n: Dictionary=nodes[i]
	if not ready(n): return false
	if n.kind=="dash":
		var axis: Vector2=Vector2(float(n.axis[0]),float(n.axis[1]))
		return channel=="dash" and impulse.normalized().dot(axis)>=0.72
	return channel in ["throw","smash"] if n.kind=="throw" else channel=="throw"

func tick(dt: float) -> void:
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
		if n.load<0 or n.seated or n.done: continue
		var w: Dictionary=game.walls[n.load]
		var p: Vector2=w.rect.get_center()
		if not w.alive or p.x<game.room_start(current_room)+70 or p.x>game.room_end(current_room)-70 or (n.kind=="fall" and not w.flying):
			n.retry+=dt
			if n.retry>=0.8 and game.held_wall!=n.load: reset_load(n)
			continue
		n.retry=0.0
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
	retire_consumed_pulses()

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
			if n.kind=="chain" and not n.seated: continue
			var point: Vector2=Vector2(n.p)-Vector2(420,0) if n.kind=="chain" else Vector2(n.p)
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
				var bridge: Vector2=socket(n)
				var last: Vector2=n.p
				contact=first.distance_to(bridge)<=game.ELECTRIC_JUMP and bridge.distance_to(last)<=game.ELECTRIC_JUMP and not game.line_blocked(first,bridge) and not game.line_blocked(bridge,last)
				if contact: game.arcs.assign([origin,first,bridge,last])
			else:
				contact=true
				game.arcs.assign([origin,n.p])
		elif n.kind=="beam" and game.laser:
			var end: Vector2=game.beam_end
			var offset: Vector2=end-origin
			if offset.length()>0.01:
				contact=game.ray_circle(origin,offset.normalized(),n.p,32.0,offset.length())>=0.0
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
	for n in nodes:
		var p: Vector2=n.p
		for dep in n.deps:
			var previous: Dictionary=nodes[int(dep)]
			var q: Vector2=previous.p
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
		var p: Vector2=n.p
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
			"throw","fall":
				game.draw_rect(Rect2(p-Vector2(28,20),Vector2(56,40)),c,false,5)
				game.draw_line(p+Vector2(-20,0),p+Vector2(20,0),c,7)
				if n.kind=="fall":
					game.draw_line(load_start(n),p-Vector2(0,45),Color(c,0.35),3)
			"charge","chain":
				for side in [-1,1]:
					game.draw_line(p+Vector2(side*19,23),p+Vector2(side*19,-23),c,7)
					game.draw_circle(p+Vector2(side*19,-23),7,c)
				if n.kind=="chain":
					var first: Vector2=p-Vector2(420,0)
					var mid: Vector2=socket(n)
					game.draw_circle(first,20,c,false,4)
					game.draw_rect(Rect2(mid-Vector2(32,28),Vector2(64,56)),c,false,3)
					game.draw_line(first,mid,Color(c,0.45),3)
					game.draw_line(mid,p,Color(c,0.45),3)
			"beam":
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
		if n.seated:
			game.draw_rect(Rect2(socket(n)-Vector2(27,24),Vector2(54,48)),DONE_COLOR)
		if n.load>=0 and not n.seated and game.walls[n.load].alive:
			var w: Dictionary=game.walls[n.load]
			game.draw_rect(w.rect.grow(-4),c,false,4)
			game.draw_line(w.rect.get_center()-Vector2(16,0),w.rect.get_center()+Vector2(16,0),c,5)
		if n.get("pulse",0.0)>0.0 and n.left>0.0 and not consumed:
			game.draw_arc(p,57,-PI/2,-PI/2+TAU*float(n.left)/float(n.pulse),40,DONE_COLOR,5)
		elif n.charge>0.0 and not live(n):
			game.draw_arc(p,57,-PI/2,-PI/2+TAU*float(n.charge),40,c,5)
