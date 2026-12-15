extends RefCounted
# City-specific world art. Every interactive object uses its real collision rectangle.
const INK=Color("141a23")
const ASPHALT=Color("343c46")
const STEEL=Color("526779")
const COLD=Color("29343f")
const AMBER=Color("d9a96c")
const RED=Color("a7464b")
const STREET = preload("res://assets/phase01_atmosphere/street.webp")
const DRESS=preload("res://scripts/runtime/phase01_set_dressing.gd")
var dress=DRESS.new()

# Static architecture is baked into bounded, reusable viewport textures.
# Dynamic walls, switches, hazards, and combat never use this cache.
const TILE_CELLS: int=4
const TILE_CACHE_LIMIT: int=18
var tile_cache: Dictionary={}
var tile_pending: Dictionary={}
var tile_prepare_frame: int=-1

func mark_tile_ready(key: String, viewport: SubViewport) -> void:
	if tile_cache.has(key) and tile_cache[key].viewport==viewport:
		tile_cache[key].ready=true

func prepare(g) -> void:
	var frame: int=Engine.get_process_frames()
	if tile_prepare_frame==frame: return
	tile_prepare_frame=frame
	# At most one new texture per rendered frame; discard requests left behind by a dash.
	var chosen: String=""
	for key in tile_pending.keys():
		if frame-int(tile_pending[key].seen)>3:
			tile_pending.erase(key)
		elif chosen.is_empty():
			chosen=key
	if chosen.is_empty(): return
	while tile_cache.size()>=TILE_CACHE_LIMIT:
		var oldest: String=""
		var age: int=frame
		for key in tile_cache:
			if int(tile_cache[key].seen)<age:
				oldest=key
				age=int(tile_cache[key].seen)
		if oldest.is_empty() or frame-age<3: return
		var old_viewport: SubViewport=tile_cache[oldest].viewport
		tile_cache.erase(oldest)
		old_viewport.queue_free()
	var item: Dictionary=tile_pending[chosen]
	tile_pending.erase(chosen)
	var rect: Rect2=item.rect
	var density: float=1.0 if g.touch_mode else 1.5
	var vp:=SubViewport.new()
	vp.disable_3d=true
	vp.transparent_bg=true
	vp.size=Vector2i(ceili(rect.size.x*density),ceili(rect.size.y*density))
	vp.render_target_update_mode=SubViewport.UPDATE_DISABLED
	g.add_child(vp)
	var canvas:=Node2D.new()
	vp.add_child(canvas)
	var paint: Callable=item.paint
	canvas.draw.connect(func():
		canvas.draw_set_transform(-rect.position*density,0.0,Vector2.ONE*density)
		paint.call(canvas)
	)
	tile_cache[chosen]={"viewport":vp,"ready":false,"seen":frame}
	RenderingServer.frame_post_draw.connect(mark_tile_ready.bind(chosen,vp),CONNECT_ONE_SHOT)
	vp.render_target_update_mode=SubViewport.UPDATE_ONCE

func cached_tile(g,key: String,r: Rect2,paint: Callable) -> void:
	var frame: int=Engine.get_process_frames()
	if tile_cache.has(key):
		var item: Dictionary=tile_cache[key]
		item.seen=frame
		if item.ready:
			var vp: SubViewport=item.viewport
			g.draw_texture_rect(vp.get_texture(),r,false)
			return
	else:
		tile_pending[key]={"rect":r,"paint":paint,"seen":frame}
	# First exposure retains the original art while the texture is prepared.
	paint.call(g)

func sky_chunk(canvas,first: int,layer: int,step: float) -> void:
	for k in range(first,first+TILE_CELLS):
		var h: float=[125.0,195.0][layer]+float(posmod(k*71+layer*37,128))
		facade(canvas,float(k)*step,0.0,step-10.0,h,k,layer)

func street_chunk(canvas,g,first: int,floor: float) -> void:
	for k in range(first,first+TILE_CELLS):
		var x: float=float(k)*190.0
		var sector: int=g.zone(x+90)
		var h: float=110.0+float(posmod(k*43,100))
		if sector in [0,1]: continue
		if sector in [2,3,5,6,7]:
			facade(canvas,x+4,floor-16,177,h*0.82,k,2)
			var sign_text: String={2:"ENERGIA",3:"TERMINAL",5:"OBRAS",6:"GARAGEM",7:"ACESSO"}.get(sector,"")
			if posmod(k,3)==0: draw_sign(canvas,Vector2(x+28,floor-66),sign_text,124.0)
		else:
			facade(canvas,x+4,floor-16,177,h+70,k,2)
			if posmod(k,3)==0: draw_sign(canvas,Vector2(x+22,floor-65),"COMERCIO" if sector==4 else "CENTRO",124.0)
		if posmod(k,2)==0:
			dress.lamp(canvas,x+177,floor-13,108.0)
		canvas.draw_rect(Rect2(x,floor-16,190,12),Color("6d6b64"))
		canvas.draw_line(Vector2(x,floor-5),Vector2(x+190,floor-5),Color("9b9583"),2)
		canvas.draw_line(Vector2(x+5,floor-9),Vector2(x+5,floor-4),Color("46484a"),0.8)


func box(g,r: Rect2,c: Color,outline: float=1.0) -> void:
	g.draw_rect(r,c)
	if outline>0.0: g.draw_rect(r,INK,false,outline)

func panel(g,r: Rect2,c: Color) -> void:
	box(g,r,c,1.8)
	box(g,r.grow(-3),c.darkened(0.19),0.8)
	g.draw_line(r.position+Vector2(4,4),Vector2(r.end.x-4,r.position.y+4),c.lightened(0.24),1.4)
	for p in [r.position+Vector2(5,5),r.end-Vector2(5,5),Vector2(r.end.x-5,r.position.y+5),Vector2(r.position.x+5,r.end.y-5)]:
		g.draw_circle(p,1.2,Color("9caaac"))

func poly(g,p: Array,c: Color) -> void:
	var pts:=PackedVector2Array(p)
	g.draw_colored_polygon(pts,c)
	pts.append(pts[0])
	g.draw_polyline(pts,INK,1.5,true)

func facade(g,x: float,y: float,w: float,h: float,seed: int,layer: int) -> void:
	var c: Color=[Color("46515f"),Color("535962"),Color("65554d"),Color("3e505a")][posmod(seed,4)]
	if layer<2: c=c.lerp(Color("364758"),0.62)
	var r:=Rect2(x,y-h,w,h)
	box(g,r,c,1.2 if layer==2 else 0.0)
	box(g,Rect2(x-3,y-h,w+6,7),c.darkened(0.25),0.8)
	box(g,Rect2(x+w-10,y-h+7,10,h-7),c.darkened(0.30),0)
	var columns: int=maxi(1,floori((w-15)/35))
	var rows: int=maxi(1,floori((h-25)/42))
	for j in range(rows):
		var yy: float=y-h+17+float(j)*42
		if yy+24>y-9: continue
		for k in range(columns):
			var xx: float=x+9+float(k)*35
			var lit: bool=posmod(seed+j*11+k*7,5)==0
			var wr:=Rect2(xx,yy,22,23)
			box(g,wr,Color("b39369") if lit else Color("253747"),0.8)
			g.draw_line(wr.position+Vector2(11,0),wr.position+Vector2(11,23),c.darkened(0.4),0.8)
			g.draw_line(wr.position+Vector2(0,12),wr.position+Vector2(22,12),c.darkened(0.4),0.8)
		g.draw_line(Vector2(x+2,yy+31),Vector2(x+w-2,yy+31),c.darkened(0.18),0.7)
	if layer==2:
		box(g,Rect2(x+10,y-37,w-29,37),c.darkened(0.27),0.8)
		box(g,Rect2(x+8,y-45,w-25,8),Color("757269"),1.0)
		for j in range(4):
			var xx: float=x+14+float(j)*(w-32)/4.0
			g.draw_line(Vector2(xx,y-34),Vector2(xx,y-3),c.lightened(0.15),0.8)

# Alternate the direction at each join so both edges share the same pixels.
func neighborhood(g,visible: Rect2,ground: float) -> void:
	const WIDTH := 427.5
	const HEIGHT := 285.0
	var top := ground-HEIGHT
	if visible.end.y<top: return
	for i in range(maxi(0,floori(visible.position.x/WIDTH)),mini(8,ceili(visible.end.x/WIDTH))):
		var x := float(i)*WIDTH
		var u := float(i%2)
		# Feather the skyline into the distant city above the rooftops.
		for band in range(2):
			var a := 0.0 if band==0 else 0.18
			var b := 0.18 if band==0 else 1.0
			var y := top+HEIGHT*a
			var bottom := top+HEIGHT*b
			var tint := Color(1,1,1,float(band))
			g.draw_polygon(PackedVector2Array([Vector2(x,y),Vector2(x+WIDTH,y),Vector2(x+WIDTH,bottom),Vector2(x,bottom)]),
				PackedColorArray([tint,tint,Color.WHITE,Color.WHITE]),
				PackedVector2Array([Vector2(u,a),Vector2(1-u,a),Vector2(1-u,b),Vector2(u,b)]),STREET)

func masonry(g,r: Rect2) -> void:
	box(g,r,Color("e1b089"),0)
	for row in range(ceili(r.size.y/5.0)):
		var y := r.position.y+float(row)*5
		for col in range(-1,ceili(r.size.x/12.0)):
			var x := r.position.x+float(col)*12+float(row%2)*6
			var brick := Rect2(x,y,11.4,4.4).intersection(r)
			if brick.has_area():
				g.draw_rect(brick,Color("a45444") if posmod(row+col,3) else Color("814043"))
	g.draw_rect(r,INK,false,1.2)

func back(g,visible: Rect2) -> void:
	var scale: float=maxf(g.sd_draw_scale(),0.01)
	var stable: Vector2=g.presentation_origin()
	var screen: Vector2=g.screen_size()
	var floor: float=g.FLOOR_Y
	var room: int=g.act
	g.draw_set_transform(Vector2.ZERO)
	g.draw_polygon(PackedVector2Array([Vector2.ZERO,Vector2(screen.x,0),screen,Vector2(0,screen.y)]),PackedColorArray([Color("192737"),Color("192737"),Color("6a6266"),Color("6a6266")]))
	for j in range(22):
		var p:=Vector2(fposmod(float(j*137+19)-stable.x*scale*0.045,screen.x),fposmod(float(j*71+11)-stable.y*scale*0.035,maxf(1.0,screen.y*0.56)))
		g.draw_circle(p,0.9,Color(0.76,0.79,0.81,0.40))
	for layer in range(2):
		var depth: float=[0.22,0.52][layer]
		var step: float=[180.0,145.0][layer]
		var base_x: float=stable.x*depth
		var y: float=screen.y*0.78-(stable.y+screen.y/scale*0.5-floor)*scale*depth
		var first: int=floori(base_x/step)-2
		var last: int=first+ceili(screen.x/scale/step)+5
		g.draw_set_transform(Vector2(-base_x*scale,y),0.0,Vector2.ONE*scale)
		for chunk in range(floori(float(first)/TILE_CELLS),ceili(float(last)/TILE_CELLS)):
			var k: int=chunk*TILE_CELLS
			var area:=Rect2(float(k)*step-4.0,-335.0,float(TILE_CELLS)*step+8.0,337.0)
			var paint: Callable=func(canvas): sky_chunk(canvas,k,layer,step)
			cached_tile(g,"sky_%d_%d"%[layer,chunk],area,paint)
		g.draw_rect(Rect2(base_x-2,0,screen.x/scale+4,screen.y/scale+400),Color("28333c"))
	g.draw_set_transform(g.sd_draw_offset(),0.0,Vector2.ONE*scale)
	neighborhood(g,visible,floor)
	var a: int=floori(visible.position.x/190.0)-1
	var b: int=ceili(visible.end.x/190.0)+1
	for chunk in range(floori(float(a)/TILE_CELLS),ceili(float(b)/TILE_CELLS)):
		var k: int=chunk*TILE_CELLS
		var area:=Rect2(float(k)*190.0-18.0,floor-310.0,float(TILE_CELLS)*190.0+65.0,312.0)
		var paint: Callable=func(canvas): street_chunk(canvas,g,k,floor)
		cached_tile(g,"street_%d"%chunk,area,paint)
	# Shadow strip and road markings live behind the playable plane.
	g.draw_rect(Rect2(visible.position.x,floor-3,visible.size.x,3),Color("242d35"))
	g.draw_set_transform(g.sd_draw_offset(),0.0,Vector2.ONE*scale)

func draw_sign(g,p: Vector2,label: String,w: float) -> void:
	box(g,Rect2(p,Vector2(w,17)),Color("33434b"),1.0)
	g.draw_string(ThemeDB.fallback_font,p+Vector2(6,12),label,HORIZONTAL_ALIGNMENT_LEFT,-1,10,Color("d4c7a8"))

func vehicle(g,r: Rect2,kind: String,tint: Color) -> void:
	var x: float=r.position.x
	var y: float=r.position.y
	var w: float=r.size.x
	var h: float=r.size.y
	var body_y: float=y+h*0.81
	var wheel: float=h*0.145
	if kind=="bus":
		poly(g,[Vector2(x,y+h*0.12),Vector2(x+w*0.04,y),Vector2(x+w*0.94,y),Vector2(x+w,y+h*0.13),Vector2(x+w,body_y),Vector2(x,body_y)],tint)
		for i in range(6):
			var q:=Rect2(x+w*0.055+float(i)*w*0.148,y+h*0.12,w*0.124,h*0.32)
			box(g,q,Color("314759"),1.0)
			g.draw_line(q.position+Vector2(2,2),Vector2(q.end.x-2,q.position.y+2),Color("849da5"),1)
		box(g,Rect2(x+w*0.76,y+h*0.45,w*0.13,h*0.36),tint.darkened(0.25),1)
		g.draw_line(Vector2(x+w*0.825,y+h*0.45),Vector2(x+w*0.825,body_y),INK,1)
		box(g,Rect2(x+2,y+h*0.53,w-4,h*0.12),Color("d1bd91"),0)
	else:
		poly(g,[Vector2(x,y+h*0.47),Vector2(x+w*0.19,y+h*0.40),Vector2(x+w*0.31,y),Vector2(x+w*0.65,y),Vector2(x+w*0.82,y+h*0.39),Vector2(x+w,y+h*0.48),Vector2(x+w,body_y),Vector2(x,body_y)],tint)
		poly(g,[Vector2(x+w*0.26,y+h*0.40),Vector2(x+w*0.34,y+h*0.07),Vector2(x+w*0.48,y+h*0.07),Vector2(x+w*0.48,y+h*0.40)],Color("344b5d"))
		poly(g,[Vector2(x+w*0.52,y+h*0.07),Vector2(x+w*0.63,y+h*0.07),Vector2(x+w*0.76,y+h*0.40),Vector2(x+w*0.52,y+h*0.40)],Color("344b5d"))
		g.draw_line(Vector2(x+w*0.51,y+h*0.43),Vector2(x+w*0.51,body_y),INK,1.2)
		g.draw_line(Vector2(x+w*0.55,y+h*0.50),Vector2(x+w*0.60,y+h*0.50),Color("aeb1ae"),2)
	box(g,Rect2(x+2,body_y-4,w-4,5),tint.darkened(0.30),0.6)
	for f in [0.20,0.80]:
		var p:=Vector2(x+w*float(f),r.end.y-wheel)
		g.draw_circle(p,wheel,INK)
		g.draw_circle(p,wheel*0.58,Color("606a71"))
		g.draw_circle(p,wheel*0.22,Color("a0a7a4"))
	box(g,Rect2(x+2,y+h*0.56,5,h*0.12),Color("b34c4c"),0)
	box(g,Rect2(r.end.x-7,y+h*0.56,5,h*0.12),Color("d9bf86"),0)

func dumpster(g,r: Rect2) -> void:
	var x: float=r.position.x
	var y: float=r.position.y
	var w: float=r.size.x
	var h: float=r.size.y
	var c:=Color("586b57")
	poly(g,[Vector2(x,y+6),Vector2(r.end.x,y+6),Vector2(r.end.x-5,r.end.y-7),Vector2(x+5,r.end.y-7)],c)
	box(g,Rect2(x,y,w,8),Color("344b40"),1.0)
	for k in range(4):
		box(g,Rect2(x+8+float(k)*(w-18)/4,y+12,4,h-23),c.darkened(0.22),0)
	box(g,Rect2(x+w*0.32,y+h*0.27,w*0.36,9),Color("a7ad92"),0.6)
	for f in [0.18,0.82]: g.draw_circle(Vector2(x+w*float(f),r.end.y-4),4,INK)

func surface(g,w: Dictionary,visible: Rect2) -> bool:
	var r: Rect2=w.rect
	var id: String=str(w.get("uid",""))
	var kind: String=str(w.get("urban",""))
	if id in ["home_roof","home_left","home_window_top","home_window_sill"]:
		masonry(g,r)
		return true
	if id.begins_with("floor_"):
		var part: Rect2=r.intersection(visible)
		box(g,part,ASPHALT,0)
		box(g,Rect2(part.position.x,r.position.y,part.size.x,8),Color("666b6e"),0)
		for j in range(floori(part.position.x/85.0),ceili(part.end.x/85.0)):
			var x: float=float(j)*85.0
			g.draw_rect(Rect2(x,r.position.y+26,44,3),Color("8e8877"))
			g.draw_line(Vector2(x,r.position.y+47),Vector2(x+34,r.position.y+49),Color("2b323b"),1.0)
		return true
	if id.begins_with("ceiling_"):
		if g.zone(r.get_center().x) in [2,3,5,6,7]:
			var cap:=Rect2(maxf(visible.position.x,r.position.x),r.end.y-18,minf(visible.end.x,r.end.x)-maxf(visible.position.x,r.position.x),18)
			box(g,cap,Color("35434d"),1.0)
			g.draw_line(cap.position+Vector2(0,3),Vector2(cap.end.x,cap.position.y+3),STEEL,2)
		else:
			g.draw_line(Vector2(r.position.x,r.end.y),Vector2(r.end.x,r.end.y),Color(0.58,0.64,0.70,0.18),1)
		return true
	match kind:
		"car","bus":
			vehicle(g,r,kind,Color(str(w.get("paint","74625a"))))
		"dumpster":
			dumpster(g,r)
		"hydrant":
			box(g,r,Color("8e4144"),1)
			g.draw_circle(r.get_center(),r.size.x*0.31,Color("b07560"))
			box(g,Rect2(r.position.x,r.position.y,r.size.x,5),Color("bd8270"),1)
		"beam","platform","bollard":
			panel(g,r,Color("5c6267"))
			g.draw_line(r.position+Vector2(2,3),Vector2(r.end.x-2,r.position.y+3),Color("a49b84"),2.0)
		"switch","valve":
			panel(g,r,Color("455968"))
			var p: Vector2=r.get_center()
			var on: bool=g.switch_lit(id)
			var c: Color=Color("a9d7a0") if on else Color("d16d58")
			g.draw_circle(p, minf(r.size.x,r.size.y)*0.26,INK)
			g.draw_circle(p, minf(r.size.x,r.size.y)*0.17,c)
			if kind=="valve":
				g.draw_arc(p, minf(r.size.x,r.size.y)*0.38,0,TAU,24,c,2)
		_:
			return false
	return true
