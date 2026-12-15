extends RefCounted
## Art-only renderer. No collision, AI, damage, input or camera state writes.
## Six isolated atlas regions per act. Never draw the concept sheets as a collage.
const THEMES: Array[String] = ["casa","bairro","floresta","ferrovia","fabrica","profundezas","complexo","colosso"]
const HEIGHTS = [
	[141,124,129,184,112,131],[140,124,128,198,97,132],
	[140,124,128,184,111,132],[141,124,132,207,89,129],
	[140,124,130,183,112,132],[140,124,128,184,110,134],
	[141,124,129,183,112,132],[141,122,134,179,112,132]]
const ATLAS_WIDTH: int = 1536
const SLOT_HEIGHT: int = 256
const CACHE_LIMIT: int = 3
const TRANSITION: float = 850.0
const X_SCROLL = [0.035,0.12,0.30,0.60,0.72,1.25]
const Y_SCROLL = [0.04,0.12,0.24,0.42,0.54,0.78]
# Measured reference landmarks in the near strip (door, garage, visible
# tree, signal post, cargo door, maintenance door, security door, service door).
const REFERENCE_PIXELS = [78.0,82.0,151.0,125.0,123.0,91.0,112.0,77.0]
const REFERENCE_METRES = [2.05,2.30,4.8,3.8,3.5,2.10,2.40,2.10]
const GROUND_PIXELS = [155.0,166.0,160.0,167.0,160.0,144.0,162.0,132.0]
const CHARLIE_METRES: float=1.30
# Optical depth and physical reference sizes are separate.
const SIZE_FACTORS = [2.3,0.76,0.83,1.0,0.82,0.62]
const OPACITY = [1.0,0.90,0.88,0.90,0.40,0.45]
const BASE = [Color("161a2b"),Color("171e2c"),Color("152027"),Color("172333"),Color("231f2e"),Color("102225"),Color("171f31"),Color("2a1724")]
const SURFACES = [Color("65504e"),Color("64575c"),Color("3d4b43"),Color("52525e"),Color("51444b"),Color("36494a"),Color("454f60"),Color("513e48")]
const LIGHTS = [Color("e4a872"),Color("e5a778"),Color("98aea0"),Color("bcc7dc"),Color("e4a170"),Color("91c5b3"),Color("91b8d8"),Color("e26c5b")]
var cache: Dictionary = {}
var order: Array[int] = []

func layers_for(sector: int) -> Array:
	if cache.has(sector):
		order.erase(sector)
		order.append(sector)
		return cache[sector]
	var path: String = "res://assets/parallax/%s.webp" % THEMES[sector]
	if not ResourceLoader.exists(path):
		return []
	var atlas: Texture2D = load(path) as Texture2D
	if atlas == null or atlas.get_width()!=ATLAS_WIDTH or atlas.get_height()!=SLOT_HEIGHT*6:
		push_warning("Parallax atlas inválido: "+path)
		return []
	var layers: Array[AtlasTexture] = []
	for i in range(6):
		var region := AtlasTexture.new()
		region.atlas = atlas
		region.region = Rect2(0,i*SLOT_HEIGHT+4,ATLAS_WIDTH,int(HEIGHTS[sector][i]))
		region.filter_clip = true
		layers.append(region)
	cache[sector]=layers
	order.append(sector)
	while order.size()>CACHE_LIMIT:
		cache.erase(order.pop_front())
	return layers

func warm(sector: int) -> void:
	# Called on reset and near transitions, not once per draw or on every tick.
	if sector>=0 and sector<THEMES.size() and not cache.has(sector): layers_for(sector)

func sector_mix(x: float,bounds: Array) -> Vector3:
	for i in range(1,bounds.size()-1):
		var edge: float=float(bounds[i])
		if absf(x-edge)<=TRANSITION:
			return Vector3(i-1,i,smoothstep(edge-TRANSITION,edge+TRANSITION,x))
	var current: int=THEMES.size()-1
	for i in range(THEMES.size()):
		if x<float(bounds[i+1]):
			current=i
			break
	return Vector3(current,current,0.0)

func stable_origin(game) -> Vector2:
	if game.sd_state==2: return game.sd_origin
	return Vector2(game.presentation_origin()).lerp(game.sd_origin,game.sd_mix)

func near_world_width(sector: int,body_height: float) -> float:
	return float(ATLAS_WIDTH)*body_height/CHARLIE_METRES*float(REFERENCE_METRES[sector])/float(REFERENCE_PIXELS[sector])

func layer_rect(screen: Vector2,origin: Vector2,scale: float,_flight_line: float,ground_y: float,sector: int,layer: int,clock: float,body_height: float=44.0) -> Rect2:
	var width: float=near_world_width(sector,body_height)*float(SIZE_FACTORS[layer])*scale
	var source_height: float=float(HEIGHTS[sector][layer])
	# The sky/ceiling is an unmeasured atmosphere plate. Only that plate may
	# expand to cover the screen. Architecture never scales to viewport width.
	if layer==0: width=maxf(width,maxf(screen.x,screen.y*float(ATLAS_WIDTH)/source_height))
	var height: float=width*source_height/ATLAS_WIDTH
	var centre: Vector2=origin+screen/(2.0*scale)
	var wind: float=0.0
	if layer==0: wind=clock*2.4
	elif layer==4: wind=clock*(18.0 if sector==3 else 5.0)
	# Use camera centre so zoom is centred, with world-space horizontal phase.
	var x: float=-fposmod(centre.x*scale*float(X_SCROLL[layer])+wind-screen.x*0.5,width)
	var delta: float=(ground_y-centre.y)*scale
	# Optical depth compresses altitude continuously. An illustrated nearby
	# plane is not the collision floor. It must stay in the camera even at
	# the high normal flight lane, without distorting the artwork's size.
	var relative: float=delta/maxf(1.0,screen.y)
	var depth: float=float(Y_SCROLL[layer])
	var drift: float=tanh(relative*depth*1.45)*screen.y*0.29
	var bottom: float=screen.y*0.54+drift
	match layer:
		0:
			var y: float=clampf(-height*0.5+screen.y*0.5+drift,screen.y-height,0.0)
			bottom=y+height
		1: bottom=screen.y*0.56+drift
		2: bottom=screen.y*0.66+drift
		3:
			var tail: float=(source_height-float(GROUND_PIXELS[sector]))*width/ATLAS_WIDTH
			# Keep the measured baseline visible, even during extreme ascent.
			var baseline: float=clampf(screen.y*0.57+drift,screen.y*0.24,screen.y*0.87)
			bottom=baseline+tail
		4: bottom=screen.y*0.77+drift*0.65
		5:
			var cap: float=screen.y*0.17
			if height>cap:
				width*=cap/height
				height=cap
			x=-fposmod(centre.x*scale*float(X_SCROLL[5])-screen.x*0.5,width)
			bottom=screen.y+height*0.14
	# Ensure each non-sky strip retains at least 55% of its height (or 55%
	# of the viewport for larger strips). No scale change or Y wrapping.
	if layer in [1,2,3,4]:
		var required: float=minf(height,screen.y)*0.55
		bottom=clampf(bottom,required,screen.y+height-required)
	return Rect2(x,bottom-height,width,height)

const LIGHT_DEPTH = [0.0,0.12,0.24,0.52,0.32,0.65]

func power_lights(game) -> Array:
	var lights: Array=[]
	if game.laser:
		lights.append([game.sd_world_to_screen(game.laser_eye()),game.sd_world_to_screen(game.beam_end),Color("ff6044"),game.screen_size().y*0.23])
	if game.lightning:
		var points: Array=[game.electric_hand()]
		for p in game.arcs:
			points.append(p)
		for i in range(1,mini(points.size(),7)):
			lights.append([game.sd_world_to_screen(points[i-1]),game.sd_world_to_screen(points[i]),Color("75d8ff"),game.screen_size().y*0.19])
	return lights

func light_weight(p: Vector2,a: Vector2,b: Vector2,radius: float) -> float:
	var delta: Vector2=b-a
	var q: Vector2=a
	if delta.length_squared()>0.0001:
		q=a+delta*clampf((p-a).dot(delta)/delta.length_squared(),0.0,1.0)
	return 1.0-smoothstep(0.0,maxf(1.0,radius),p.distance_to(q))

func ambient_tint(depth: float,alpha: float) -> Color:
	# Leave headroom below 1.0: Compatibility may quantize vertex color to
	# UNORM. The unlit and lit paths share the same base to avoid popping.
	var level: float=1.0-0.40*depth
	return Color(level,level,level,alpha)

func surface_light(p: Vector2,lights: Array,depth: float,alpha: float) -> Color:
	var tint: Color=ambient_tint(depth,alpha)
	for item in lights:
		var strength: float=light_weight(p,item[0],item[1],item[3])*depth
		var hue: Color=item[2]
		# Multiply the actual sampled texture, with a colored local lift.
		tint.r+=strength*hue.r*0.85
		tint.g+=strength*hue.g*0.85
		tint.b+=strength*hue.b*0.85
	return Color(clampf(tint.r,0.0,1.0),clampf(tint.g,0.0,1.0),clampf(tint.b,0.0,1.0),alpha)

func light_intersects(rect: Rect2,lights: Array) -> bool:
	for item in lights:
		var a: Vector2=item[0]
		var b: Vector2=item[1]
		var r:=Rect2(a.min(b),(a-b).abs()).grow(float(item[3]))
		if rect.intersects(r): return true
	return false

func draw_lit_tile(game,texture: AtlasTexture,rect: Rect2,screen: Vector2,alpha: float,layer: int,lights: Array) -> void:
	var clip: Rect2=rect.intersection(Rect2(Vector2.ZERO,screen))
	if not clip.has_area(): return
	var depth: float=float(LIGHT_DEPTH[layer])
	if depth<=0.0 or lights.is_empty() or not light_intersects(clip,lights):
		game.draw_texture_rect(texture,rect,false,ambient_tint(depth,alpha))
		return
	# Subdivide only the visible affected tiles. UVs sample the same atlas
	# region (half-texel inset); no full-screen colored overlay.
	var nx: int=clampi(ceili(clip.size.x/96.0),1,16)
	var ny: int=clampi(ceili(clip.size.y/96.0),1,10)
	var source: Rect2=texture.region.grow(-0.5)
	var dims: Vector2=texture.atlas.get_size()
	for iy in range(ny):
		for ix in range(nx):
			var lo: Vector2=clip.position+clip.size*Vector2(float(ix)/nx,float(iy)/ny)
			var hi: Vector2=clip.position+clip.size*Vector2(float(ix+1)/nx,float(iy+1)/ny)
			var pts:=PackedVector2Array([lo,Vector2(hi.x,lo.y),hi,Vector2(lo.x,hi.y)])
			var colors:=PackedColorArray()
			var uv:=PackedVector2Array()
			for p in pts:
				colors.append(surface_light(p,lights,depth,alpha))
				uv.append((source.position+source.size*((p-rect.position)/rect.size))/dims)
			game.draw_polygon(pts,colors,uv,texture.atlas)

func draw_tiled(game,texture: AtlasTexture,rect: Rect2,screen: Vector2,alpha: float,layer: int,lights: Array) -> void:
	if texture==null or alpha<=0.002 or rect.size.x<=0.0: return
	if rect.end.y<0.0 or rect.position.y>screen.y: return
	var q: Rect2=rect
	# At supported zooms, complete coverage without viewport-driven asset resizing.
	var tiles: int=ceili((screen.x-q.position.x)/q.size.x)
	if tiles>64: return
	for i in range(maxi(0,tiles)):
		draw_lit_tile(game,texture,q,screen,alpha,layer,lights)
		q.position.x+=q.size.x

func draw_layer(game,layers: Array,sector: int,index: int,screen: Vector2,origin: Vector2,scale: float,flight_line: float,ground_y: float,clock: float,weight: float,lights: Array) -> void:
	if layers.size()!=6 or weight<=0.002: return
	var r: Rect2=layer_rect(screen,origin,scale,flight_line,ground_y,sector,index,clock,game.rig_height)
	draw_tiled(game,layers[index],r,screen,float(OPACITY[index])*weight,index,lights)

func glow(game,at: Vector2,radius: float,tint: Color,power: float) -> void:
	if power<=0.001: return
	for i in range(7,0,-1):
		var a: float=power*0.026*(1.0-float(i-1)/9.0)
		game.draw_circle(at,radius*float(i)/7.0,Color(tint.r,tint.g,tint.b,a),true,-1.0,true)

func draw_ambient(game,screen: Vector2,origin: Vector2,scale: float,sector: int) -> void:
	var t: float=game.time
	var count: int=15 if sector<4 else 20
	for i in range(count):
		var speed: float=7.0+float(i%4)*3.0
		if sector==3: speed*=3.0
		var x: float=fposmod(float(i*173)-origin.x*scale*0.47-t*speed,screen.x+24.0)-12.0
		var y: float=fposmod(float(i*113)-origin.y*scale*0.27+t*(3.0 if sector in [0,1,2,3,5] else -5.0),screen.y+24.0)-12.0
		var color: Color=LIGHTS[sector]
		color.a=0.045+0.11*(0.5+0.5*sin(t*1.7+float(i)*1.63))
		game.draw_circle(Vector2(x,y),1.0+float(i%3)*0.55,color,true,-1.0,true)

func draw_background(game,bounds: Array,flight_line: float,ground_y: float) -> void:
	var screen: Vector2=game.screen_size()
	var scale: float=maxf(game.sd_draw_scale(),0.01)
	var origin: Vector2=stable_origin(game)
	var mix: Vector3=sector_mix(game.pos.x,bounds)
	var a: int=int(mix.x)
	var b: int=int(mix.y)
	var t: float=mix.z
	var first: Array=layers_for(a)
	var second: Array=layers_for(b) if b!=a else first
	game.draw_set_transform(Vector2.ZERO)
	game.draw_rect(Rect2(Vector2.ZERO,screen),BASE[a].lerp(BASE[b],t))
	var lights: Array=power_lights(game)
	for i in range(5):
		# Opaque sky uses source-over: keep the outgoing plate opaque and
		# blend incoming over it, avoiding a dip to the fallback flat color.
		var outgoing: float=1.0 if i==0 else 1.0-t
		draw_layer(game,first,a,i,screen,origin,scale,flight_line,ground_y,game.time,outgoing,lights)
		if a!=b: draw_layer(game,second,b,i,screen,origin,scale,flight_line,ground_y,game.time,t,lights)
	draw_ambient(game,screen,origin,scale,int(mix.y) if t>0.5 else int(mix.x))
	game.draw_set_transform(game.sd_draw_offset(),0.0,Vector2.ONE*scale)

func draw_foreground(game,bounds: Array,flight_line: float,ground_y: float) -> void:
	var screen: Vector2=game.screen_size()
	var scale: float=maxf(game.sd_draw_scale(),0.01)
	var origin: Vector2=stable_origin(game)
	var mix: Vector3=sector_mix(game.pos.x,bounds)
	var a: int=int(mix.x)
	var b: int=int(mix.y)
	# No near occlusion in the bedroom or during precise Super Dash planning.
	if (game.pos.x>=785.0 and game.pos.x<=1015.0) or game.sd_state==2: return
	game.draw_set_transform(Vector2.ZERO)
	var lights: Array=power_lights(game)
	draw_layer(game,layers_for(a),a,5,screen,origin,scale,flight_line,ground_y,game.time,1.0-mix.z,lights)
	if a!=b: draw_layer(game,layers_for(b),b,5,screen,origin,scale,flight_line,ground_y,game.time,mix.z,lights)
	game.draw_set_transform(game.sd_draw_offset(),0.0,Vector2.ONE*scale)

func material_color(game,r: Rect2,sector: int,fixed: bool,material: int) -> Color:
	var c: Color=SURFACES[sector]
	if not fixed:
		c=c.lerp([Color("94654e"),Color("8b8279"),Color("687987")][clampi(material,0,2)],0.53)
	else:
		c=c.darkened(0.24)
	if game.laser:
		var near: Vector2=game.laser_eye().clamp(r.position,r.end)
		var light: float=clampf(1.0-near.distance_to(game.laser_eye())/110.0,0.0,1.0)
		c=c.lerp(Color("b95049"),light*0.15)
	if game.lightning:
		var near: Vector2=game.electric_hand().clamp(r.position,r.end)
		var light: float=clampf(1.0-near.distance_to(game.electric_hand())/110.0,0.0,1.0)
		c=c.lerp(Color("6799b8"),light*0.14)
	return c

# Hand-drawn material marks are deterministic and clipped to the actual
# collider. No decor creates a second false collision surface.
func draw_material_marks(game,r: Rect2,clip: Rect2,c: Color,sector: int,fixed: bool) -> void:
	var spacing: float=24.0 if sector<4 else 32.0
	var rows: int=mini(28,ceili(clip.size.y/spacing)+1)
	var cols: int=mini(48,ceili(clip.size.x/spacing)+1)
	var first_x: int=floori(clip.position.x/spacing)
	var first_y: int=floori(clip.position.y/spacing)
	var ink: Color=c.darkened(0.22)
	ink.a=0.60
	var pale: Color=c.lightened(0.13)
	pale.a=0.45
	for j in range(rows):
		for i in range(cols):
			var gx: int=first_x+i
			var gy: int=first_y+j
			var n: int=posmod(gx*127+gy*83,37)
			var p:=Vector2(float(gx)*spacing+float(n%11),float(gy)*spacing+float(n%7))
			if not r.grow(-2.0).has_point(p) or not clip.grow(2.0).has_point(p): continue
			var q: Vector2=p+Vector2(4.0+float(n%9),float(n%5-2))
			q=q.clamp(r.position+Vector2.ONE*2.0,r.end-Vector2.ONE*2.0)
			game.draw_line(p,q,ink,0.9,true)
			if n%4==0:
				game.draw_line(p+Vector2(0,1),q+Vector2(0,1),pale,0.7,true)
			if sector>=3 and not fixed and n%11==0: game.draw_circle(p,1.2,pale)

func draw_wall(game,w: Dictionary,visible: Rect2,sector: int) -> void:
	var r: Rect2=w.rect
	var clipped: Rect2=r.intersection(visible)
	if not clipped.has_area(): return
	var fixed: bool=w.fixed
	var c: Color=material_color(game,r,sector,fixed,int(w.material))
	var ink: Color=Color("171a24") if sector!=5 else Color("101f22")
	var edge: Color=c.lightened(0.25)
	var uid: String=str(w.get("uid",""))
	if uid.begins_with("forest_") and uid.ends_with("_trunk"):
		c=Color("413d40")
		game.draw_rect(r,c)
		game.draw_rect(r,Color("22262a"),false,1.6)
		game.draw_line(r.position+Vector2(4,2),r.position+Vector2(5,r.size.y-2),Color("64574d"),2.0,true)
		game.draw_line(r.position+Vector2(12,10),r.position+Vector2(11,r.size.y-8),Color("302d31"),1.5,true)
		var crown: Vector2=r.position+Vector2(r.size.x*0.5,8)
		for offset in [Vector2(-19,-6),Vector2(13,-12),Vector2(3,-27)]:
			game.draw_circle(crown+offset,24,Color("27353b"))
		return
	if uid.begins_with("forest_") and uid.ends_with("_branch"):
		game.draw_rect(r,Color("574b46"))
		game.draw_rect(r,Color("25272b"),false,1.4)
		return
	if uid=="home_bed":
		game.draw_rect(r,Color("4b3541"))
		game.draw_rect(Rect2(r.position,Vector2(r.size.x,6.0)),Color("9b7c79"))
		game.draw_rect(Rect2(r.position+Vector2(3,1),Vector2(14,5)),Color("c9b1a2"))
		game.draw_rect(r,Color("272029"),false,1.4)
		return
	if uid=="home_desk":
		game.draw_rect(r,Color("765a47"))
		game.draw_rect(Rect2(r.position+Vector2(3,7),Vector2(r.size.x-6,3)),Color("4b3940"))
		game.draw_rect(r,Color("251e26"),false,1.4)
		return
	game.draw_rect(clipped,c)
	if r.size.x>6.0 and r.size.y>6.0:
		draw_material_marks(game,r,clipped,c,sector,fixed)
	var is_mass: bool=fixed and r.size.y>1500.0
	if is_mass:
		var floor: bool=r.position.y>0.01
		var y: float=r.position.y if floor else r.end.y
		# Material edge equals the collision face; no painted false platforms.
		if y>=visible.position.y-8.0 and y<=visible.end.y+8.0:
			game.draw_line(Vector2(clipped.position.x,y),Vector2(clipped.end.x,y),ink,2.0,true)
			var inside: float=1.0 if floor else -1.0
			game.draw_line(Vector2(clipped.position.x,y+inside*2.7),Vector2(clipped.end.x,y+inside*2.7),edge,3.1,true)
			for i in range(floori(clipped.position.x/34.0),mini(floori(clipped.position.x/34.0)+120,ceili(clipped.end.x/34.0))):
				var x: float=float(i)*34.0
				if x<=r.position.x or x>=r.end.x: continue
				var n: float=7.0+float(posmod(i*19,17))
				game.draw_line(Vector2(x,y+inside*5.0),Vector2(x+5.0,y+inside*n),c.darkened(0.17),1.0,true)
		return
	# Walls, roofs, crates and platforms inherit the scene palette, with readable edges.
	var top: float=minf(4.0,r.size.y*0.18)
	if r.position.y>=visible.position.y-4.0 and r.position.y<=visible.end.y:
		game.draw_rect(Rect2(clipped.position.x,r.position.y,clipped.size.x,top),edge)
	game.draw_rect(r,ink,false,1.5)
	if w.movable:
		if r.size.x>15.0 and r.size.y>15.0:
			game.draw_rect(r.grow(-4.0),c.darkened(0.16),false,1.5)
			game.draw_line(r.position+Vector2(5,5),r.end-Vector2(5,5),c.lightened(0.12),2.1,true)
			game.draw_line(Vector2(r.end.x-5,r.position.y+5),Vector2(r.position.x+5,r.end.y-5),ink,1.2,true)
	elif r.size.x>r.size.y*2.4:
		var first: int=floori(clipped.position.x/47.0)
		for i in range(first,mini(first+100,ceili(clipped.end.x/47.0))):
			var x: float=float(i)*47.0
			if x>r.position.x+3.0 and x<r.end.x-3.0:
				game.draw_line(Vector2(x,r.position.y+top),Vector2(x,r.end.y-2.0),c.darkened(0.16),1.0)
				if sector>=3 and r.size.y>12.0: game.draw_circle(Vector2(x+3.0,r.position.y+7.0),1.0,edge)
	else:
		var first: int=floori(clipped.position.y/24.0)
		for i in range(first,mini(first+100,ceili(clipped.end.y/24.0))):
			var y: float=float(i)*24.0
			if y>r.position.y+5.0 and y<r.end.y-2.0:
				game.draw_line(Vector2(clipped.position.x,y),Vector2(clipped.end.x,y),c.darkened(0.13),1.0)

func draw_home(game,visible: Rect2,ground: float,left: float,right: float,height: float) -> void:
	var room:=Rect2(left+10.0,ground-height,right-left-10.0,height)
	var clip: Rect2=room.intersection(visible)
	if not clip.has_area(): return
	game.draw_rect(clip,Color("51414a"))
	game.draw_rect(Rect2(room.position,Vector2(room.size.x,4.0)),Color("776064"))
	for i in range(1,ceili(room.size.x/15.0)):
		var x: float=room.position.x+i*15.0
		game.draw_line(Vector2(x,room.position.y+4),Vector2(x,ground-5),Color("5a4850"),0.7)
	game.draw_rect(Rect2(room.position.x,ground-5,room.size.x,5),Color("3a2d35"))
	var window:=Rect2(900.0,ground-91.0,44.0,39.0)
	game.draw_rect(window.grow(2.0),Color("282532"))
	game.draw_rect(window,Color("8190a7"))
	game.draw_rect(window.grow(-2.0),Color("2e4059"))
	game.draw_circle(window.position+Vector2(30,10),6,Color("b9c4cb"))
	game.draw_line(window.position+Vector2(22,0),window.position+Vector2(22,39),Color("40303c"),2.0)
	game.draw_line(window.position+Vector2(0,19),window.position+Vector2(44,19),Color("40303c"),2.0)
	game.draw_rect(Rect2(window.position-Vector2(2,1),Vector2(7,41)),Color("79606a"))
	game.draw_rect(Rect2(window.position+Vector2(39,-1),Vector2(7,41)),Color("79606a"))
	for x in [814.0,843.0,873.0]:
		var picture:=Rect2(x,ground-82.0,13.0,17.0)
		game.draw_rect(picture.grow(1.0),Color("2d252b"))
		game.draw_rect(picture,Color("a18978"))
		game.draw_rect(picture.grow(-2.0),Color("615662"))
	game.draw_circle(Vector2(865.0,ground-height+10.0),3.5,Color("d4a371"))
	for i in range(5,0,-1):
		game.draw_circle(Vector2(865.0,ground-height+10.0),float(i)*5.0,Color(0.95,0.62,0.35,0.035))
