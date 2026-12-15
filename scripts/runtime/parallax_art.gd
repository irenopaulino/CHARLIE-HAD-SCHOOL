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
const WIDTHS = [1800.0,1600.0,1400.0,1300.0,900.0,420.0]
const BOTTOMS = [0.63,0.78,0.97,1.10,1.02,1.04]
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

func layer_rect(screen: Vector2,origin: Vector2,scale: float,flight_line: float,ground_y: float,sector: int,layer: int,clock: float) -> Rect2:
	var width: float=maxf(screen.x*0.70,float(WIDTHS[layer])*scale)
	var height: float=width*float(HEIGHTS[sector][layer])/ATLAS_WIDTH
	# Scale remains isotropic. Fast camera motion changes position, never texture size.
	var altitude: float=clampf((flight_line-(origin.y+screen.y/(2.0*scale)))*scale/screen.y,-1.2,1.2)
	var drift_y: float=altitude*screen.y*float(Y_SCROLL[layer])*0.32
	var wind: float=0.0
	if layer==0: wind=clock*2.4
	elif layer==4: wind=clock*(18.0 if sector==3 else 5.0)
	var x: float=-fposmod(origin.x*scale*float(X_SCROLL[layer])+wind,width)
	var bottom: float=screen.y*float(BOTTOMS[layer])+drift_y
	if layer==3:
		var ground_screen: float=(ground_y-origin.y)*scale
		var near_ground: float=1.0-smoothstep(0.0,screen.y*0.7,absf(ground_screen-screen.y*0.72))
		bottom=lerpf(bottom,ground_screen+screen.y*0.13,near_ground*0.82)
	if layer==5:
		# The foreground is confined to the lower edge so it cannot conceal combat.
		bottom=screen.y+height*0.13
		height=minf(height,screen.y*0.19)
		width=height*ATLAS_WIDTH/float(HEIGHTS[sector][layer])
		width=maxf(width,screen.x*0.48)
		height=width*float(HEIGHTS[sector][layer])/ATLAS_WIDTH
		x=-fposmod(origin.x*scale*float(X_SCROLL[layer]),width)
		bottom=screen.y+height*0.17
	return Rect2(x,bottom-height,width,height)

func draw_tiled(game,texture: Texture2D,rect: Rect2,screen: Vector2,alpha: float) -> void:
	if texture==null or alpha<=0.002 or rect.size.x<=0.0: return
	if rect.end.y<0.0 or rect.position.y>screen.y: return
	var q: Rect2=rect
	# Bounded by design: foreground tile width >= 48% screen, others >= 70%.
	var tiles: int=mini(5,ceili((screen.x-q.position.x)/q.size.x))
	for i in range(maxi(0,tiles)):
		game.draw_texture_rect(texture,q,false,Color(1,1,1,alpha))
		q.position.x+=q.size.x

func draw_layer(game,layers: Array,sector: int,index: int,screen: Vector2,origin: Vector2,scale: float,flight_line: float,ground_y: float,clock: float,weight: float) -> void:
	if layers.size()!=6 or weight<=0.002: return
	var r: Rect2=layer_rect(screen,origin,scale,flight_line,ground_y,sector,index,clock)
	draw_tiled(game,layers[index],r,screen,float(OPACITY[index])*weight)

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
	# Power light is an art response, not a hit indicator or gameplay effect.
	if game.laser:
		glow(game,game.sd_world_to_screen(game.laser_eye()),screen.y*0.23,Color("ff4434"),0.85)
		glow(game,game.sd_world_to_screen(game.beam_end),screen.y*0.12,Color("ff7844"),0.5)
	if game.lightning:
		glow(game,game.sd_world_to_screen(game.electric_hand()),screen.y*0.20,Color("72d8ff"),0.8)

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
	for i in range(5):
		draw_layer(game,first,a,i,screen,origin,scale,flight_line,ground_y,game.time,1.0-t)
		if a!=b: draw_layer(game,second,b,i,screen,origin,scale,flight_line,ground_y,game.time,t)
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
	if game.pos.x<1305.0 or game.sd_state==2: return
	game.draw_set_transform(Vector2.ZERO)
	draw_layer(game,layers_for(a),a,5,screen,origin,scale,flight_line,ground_y,game.time,1.0-mix.z)
	if a!=b: draw_layer(game,layers_for(b),b,5,screen,origin,scale,flight_line,ground_y,game.time,mix.z)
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

func draw_wall(game,w: Dictionary,visible: Rect2,sector: int) -> void:
	var r: Rect2=w.rect
	var clipped: Rect2=r.intersection(visible)
	if not clipped.has_area(): return
	var fixed: bool=w.fixed
	var c: Color=material_color(game,r,sector,fixed,int(w.material))
	var ink: Color=Color("171a24") if sector!=5 else Color("101f22")
	var edge: Color=c.lightened(0.25)
	game.draw_rect(clipped,c)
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

func draw_home(game,visible: Rect2,ground: float) -> void:
	# Interior decor is deliberately non-interactive; all collision remains in make_chunk.
	var room:=Rect2(325.0,ground-1110.0,915.0,1110.0)
	var clip: Rect2=room.intersection(visible)
	if not clip.has_area(): return
	game.draw_rect(clip,Color("413640"))
	var light_band:=Rect2(room.position,Vector2(room.size.x,26.0)).intersection(visible)
	if light_band.has_area(): game.draw_rect(light_band,Color("605057"))
	for i in range(floori((clip.position.x-room.position.x)/42.0),ceili((clip.end.x-room.position.x)/42.0)):
		var x: float=room.position.x+i*42.0
		if x>room.position.x and x<room.end.x: game.draw_line(Vector2(x,clip.position.y),Vector2(x,clip.end.y),Color("4b3d46"),1.0)
	var window:=Rect2(930.0,ground-1010.0,140.0,102.0)
	if visible.intersects(window):
		game.draw_rect(window.grow(6.0),Color("211c27"))
		game.draw_rect(window,Color("69778e"))
		game.draw_rect(window.grow(-4.0),Color("29364f"))
		game.draw_circle(window.position+Vector2(104,27),14,Color("a7b0c0"))
		game.draw_line(window.position+Vector2(70,0),window.position+Vector2(70,102),Color("2b2531"),4.0)
		game.draw_line(window.position+Vector2(0,51),window.position+Vector2(140,51),Color("2b2531"),4.0)
		game.draw_rect(Rect2(window.position-Vector2(5,3),Vector2(24,108)),Color("635060"))
		game.draw_rect(Rect2(window.position+Vector2(121,-3),Vector2(24,108)),Color("635060"))
	for x in [450.0,615.0,785.0]:
		var picture:=Rect2(x,ground-970.0,44.0,57.0)
		if visible.intersects(picture):
			game.draw_rect(picture.grow(3.0),Color("201c24"))
			game.draw_rect(picture,Color("8a7566"))
			game.draw_rect(picture.grow(-4.0),Color("544c55"))
			game.draw_circle(picture.get_center(),9.0,Color("a69a83"))
