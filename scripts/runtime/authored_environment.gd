extends RefCounted
# Authored art for the compact production campaign. Every object is anchored
# to a real horizon, floor, ceiling or structure. No random screen-height rows.
const Modules=preload("res://scripts/runtime/environment_modules.gd")
const Palette=preload("res://scripts/runtime/charlie_palette.gd")
const X=[0.035,0.16,0.34,0.62,0.88,1.15]
const Y=[0.06,0.20,0.38,0.66,0.88,1.0]
const SIZES=[0.30,0.28,0.45,0.69,0.91,1.0]
const HEIGHT_OFFSETS=[0.0,100.0,62.0,34.0,12.0,0.0]
const SKY=[Palette.STEEL,Palette.STEEL,Palette.STEEL,Palette.STEEL,Palette.ABYSS,Palette.ABYSS,Palette.ABYSS,Palette.ABYSS]
const HORIZON=[Palette.COLD,Palette.COLD,Palette.COLD,Palette.COLD,Palette.STEEL,Palette.STEEL,Palette.STEEL,Palette.THREAT]
const AIR=[Palette.COLD,Palette.COLD,Palette.COLD,Palette.COLD,Palette.STEEL,Palette.STEEL,Palette.STEEL,Palette.STEEL]
# x fractions within each arena. Only authored combinations of believable
# objects: no silo next to bedroom, no pipes floating through windows.
const DISTANT=[
	[["barn",0.22],["silo",0.33],["windpump",0.73]],
	[["house",0.16],["house",0.69],["water_tower",0.87]],
	[["oak",0.12],["autumn_tree",0.36],["oak",0.64],["bare_tree",0.92]],
	[["water_tower",0.16],["silo",0.46],["factory",0.75]],
	[["factory",0.25],["silo",0.72]],
	[["cliff",0.16],["cliff",0.8]],
	[["gantry",0.25],["gantry",0.77]],
	[["gantry",0.19],["gantry",0.78]]
]
const NEAR=[
	[["oak",0.19],["fence",0.30],["barn",0.52],["utility_pole",0.67],["autumn_tree",0.93]],
	[["school",0.52],["autumn_tree",0.14],["oak",0.88],["utility_pole",0.06],["utility_pole",0.95]],
	[["oak",0.04],["bare_tree",0.24],["autumn_tree",0.48],["oak",0.72],["autumn_tree",0.94]],
	[["gantry",0.22],["water_tower",0.55],["gantry",0.86]],
	[["gantry",0.18],["pipe_bank",0.48],["gantry",0.82]],
	[["pipe_bank",0.14],["gantry",0.46],["pipe_bank",0.83]],
	[["gantry",0.20],["pipe_bank",0.68]],
	[["gantry",0.12],["pipe_bank",0.50],["gantry",0.90]]
]
const DETAILS=[
	[["fence",0.27],["shrub",0.43],["grass",0.57],["rock",0.72],["grass",0.94]],
	[["bench",0.21],["lamp",0.38],["hydrant",0.65],["shrub",0.79],["lamp",0.92]],
	[["log",0.17],["shrub",0.34],["rock",0.62],["grass",0.87]],
	[["fence",0.12],["utility_pole",0.38],["utility_pole",0.78],["rock",0.91]],
	[["pipe_bank",0.17],["lamp",0.42],["pipe_bank",0.85]],
	[["rock",0.18],["pipe_bank",0.46],["rock",0.83]],
	[["lamp",0.18],["pipe_bank",0.48],["lamp",0.83]],
	[["pipe_bank",0.21],["gantry",0.79]]
]
const SCENERY=[preload("res://assets/phase01_atmosphere/casa.svg"),preload("res://assets/phase01_atmosphere/bairro.svg"),preload("res://assets/phase01_atmosphere/floresta.svg"),preload("res://assets/phase01_atmosphere/ferrovia.svg"),preload("res://assets/phase01_atmosphere/fabrica.svg"),preload("res://assets/phase01_atmosphere/profundezas.svg"),preload("res://assets/phase01_atmosphere/complexo.svg"),preload("res://assets/phase01_atmosphere/colosso.svg")]
var bank=Modules.new()

func projected_ground(screen: Vector2,origin: Vector2,scale: float,ground: float,layer: int) -> float:
	var real: float=(ground-origin.y)*scale
	var horizon: float=screen.y*0.60
	return horizon+(real-horizon)*float(Y[layer])-float(HEIGHT_OFFSETS[layer])*scale

func projected_x(screen: Vector2,origin: Vector2,scale: float,x: float,anchor: float,layer: int) -> float:
	var camera_x: float=origin.x+screen.x/(2.0*scale)
	return screen.x*0.5+((x-anchor)-(camera_x-anchor)*float(X[layer]))*scale

func sprite_rect(screen: Vector2,origin: Vector2,scale: float,ground: float,anchor: float,x: float,id: String,layer: int,variation: float=1.0) -> Rect2:
	var size: Vector2=bank.size_for(id,float(SIZES[layer]),variation)*scale
	var bottom: float=projected_ground(screen,origin,scale,ground,layer)
	return Rect2(Vector2(projected_x(screen,origin,scale,x,anchor,layer)-size.x*0.5,bottom-size.y),size)

func tint(sector: int,layer: int,alpha: float) -> Color:
	# Atmospheric depth is desaturation through a cool veil, not multiplying
	# every object by near-black gray. Keep a readable warm near plane.
	var base: Color=Color.WHITE.lerp(AIR[sector],float([0.34,0.25,0.18,0.10,0.06,0.12][layer]))
	base.a=alpha
	return base

func draw_sprite(game,art,screen: Vector2,origin: Vector2,scale: float,ground: float,anchor: float,x: float,id: String,sector: int,layer: int,variation: float,alpha: float,lights: Array) -> void:
	var r: Rect2=sprite_rect(screen,origin,scale,ground,anchor,x,id,layer,variation)
	if not r.intersects(Rect2(Vector2.ZERO,screen)): return
	var tex: Texture2D=bank.texture(id)
	if tex==null: return
	var c: Color=tint(sector,layer,alpha)
	if layer>=3 and not lights.is_empty():
		var light: Color=art.surface_light(r.get_center(),lights,0.65,1.0)
		var ambient: Color=art.ambient_tint(0.65,1.0)
		c.r=minf(1.0,c.r+maxf(0.0,light.r-ambient.r)*0.6)
		c.g=minf(1.0,c.g+maxf(0.0,light.g-ambient.g)*0.6)
		c.b=minf(1.0,c.b+maxf(0.0,light.b-ambient.b)*0.6)
	game.draw_texture_rect(tex,r,false,c)

func strip(game,art,screen: Vector2,origin: Vector2,scale: float,ground: float,anchor: float,sector: int,layer: int,id: String,alpha: float,lights: Array) -> void:
	var size: Vector2=bank.size_for(id,float(SIZES[layer]))
	var step: float=size.x*0.94
	var camera: float=anchor+(origin.x+screen.x/(2.0*scale)-anchor)*float(X[layer])
	var cell: int=floori((camera-anchor)/step)
	var count: int=mini(18,ceili(screen.x/(step*scale)*0.5)+2)
	for k in range(cell-count,cell+count+1):
		draw_sprite(game,art,screen,origin,scale,ground,anchor,anchor+float(k)*step,id,sector,layer,1.0,alpha,lights)

func landscape_edge(game,screen: Vector2,y: float,depth: float,shift: float,c: Color) -> void:
	var pts:=PackedVector2Array()
	for i in range(-1,82):
		var x: float=float(i)*screen.x/80.0
		var u: float=(x+shift)/maxf(screen.x,1.0)
		pts.append(Vector2(x,y+sin(u*TAU*1.4)*depth+sin(u*TAU*3.1)*depth*0.37))
	pts.append(Vector2(screen.x*1.02,screen.y))
	pts.append(Vector2(-screen.x*0.02,screen.y))
	game.draw_colored_polygon(pts,c)

func ground_band(game,screen: Vector2,y0: float,y1: float,c: Color) -> void:
	var top: float=clampf(y0,0,screen.y)
	var bottom: float=clampf(y1,0,screen.y)
	if bottom>top: game.draw_rect(Rect2(0,top,screen.x,bottom-top),c)

func tile(game,id: String,r: Rect2,visible: Rect2,cell: Vector2,anchor: Vector2,c: Color) -> void:
	var clip: Rect2=r.intersection(visible)
	if not clip.has_area(): return
	var tex: Texture2D=bank.texture(id)
	if tex==null: return
	var low: Vector2=(clip.position-anchor)/cell
	var high: Vector2=(clip.end-anchor)/cell
	for y in range(floori(low.y),mini(ceili(high.y),floori(low.y)+32)):
		for x in range(floori(low.x),mini(ceili(high.x),floori(low.x)+64)):
			var unit:=Rect2(anchor+Vector2(x,y)*cell,cell)
			var dest: Rect2=unit.intersection(clip)
			if not dest.has_area(): continue
			var src:=Rect2((dest.position-unit.position)/cell*tex.get_size(),dest.size/cell*tex.get_size())
			game.draw_texture_rect_region(tex,dest,src,c)

func draw_back(game,art,visible: Rect2,sector: int) -> void:
	var screen: Vector2=game.screen_size()
	var scale: float=maxf(game.sd_draw_scale(),0.01)
	var origin: Vector2=art.stable_origin(game)
	var ground: float=game.FLOOR_Y
	var left: float=game.room_left(sector)
	var right: float=game.room_right(sector)
	var anchor: float=(left+right)*0.5
	var lights: Array=art.power_lights(game)
	game.draw_set_transform(Vector2.ZERO)
	var pts:=PackedVector2Array([Vector2.ZERO,Vector2(screen.x,0),screen,Vector2(0,screen.y)])
	var cols:=PackedColorArray([SKY[sector],SKY[sector],HORIZON[sector],HORIZON[sector]])
	game.draw_polygon(pts,cols)
	# Unique composed backgrounds, not repeating geometric blocks. Exterior
	# image follows both camera axes but remains below the open flight sky.
	var tex: Texture2D=SCENERY[sector]
	if sector<4:
		var sky_top:=Color("1b263e")
		var sky_low:=Color("8a7370") if sector in [0,1] else Color("526779")
		game.draw_polygon(pts,PackedColorArray([sky_top,sky_top,sky_low,sky_low]))
		for j in range(28):
			var sx: float=fposmod(float(j*137+19)-origin.x*scale*0.035,screen.x)
			var sy: float=fposmod(float(j*71+11)-origin.y*scale*0.04,maxf(1.0,screen.y*0.67))
			game.draw_circle(Vector2(sx,sy),1.1 if j%5==0 else 0.65,Color(0.83,0.85,0.83,0.48))
		var world_w: float=(right-left)*1.55
		var world_h: float=world_w*0.5
		var bottom: float=projected_ground(screen,origin,scale,ground,2)+40.0*scale
		var center: float=projected_x(screen,origin,scale,anchor,anchor,2)
		game.draw_texture_rect(tex,Rect2(Vector2(center-world_w*scale*0.5,bottom-world_h*scale),Vector2(world_w,world_h)*scale),false)
		ground_band(game,screen,bottom,screen.y,Palette.ORGANIC.darkened(0.25))
	else:
		# A separate continuous composition for each interior, locked to the actual room.
		game.draw_set_transform(game.sd_draw_offset(),0.0,Vector2.ONE*scale)
		var wall:=Rect2(left,game.ceiling_at(sector),right-left,ground-game.ceiling_at(sector))
		game.draw_texture_rect(tex,wall,false)
		game.draw_set_transform(Vector2.ZERO)
	# Render independent depth planes in far-to-near order; objects are placed
	# deliberately rather than interleaved randomly at different heights.
	for layer in [3,4]:
		var entries: Array=DISTANT[sector] if layer==2 else (NEAR[sector] if layer==3 else DETAILS[sector])
		for item in entries:
			var x: float=lerpf(left,right,float(item[1]))
			var opacity: float=0.66 if layer==2 else (0.94 if layer==3 else 1.0)
			if sector>=4: opacity=0.45 if layer==3 else 0.72
			draw_sprite(game,art,screen,origin,scale,ground,anchor,x,str(item[0]),sector,layer,1.0,opacity,lights)
	# Cable spans connect the actual poles on the two exterior sets.
	if sector in [1,3]:
		var a: float=projected_x(screen,origin,scale,lerpf(left,right,0.06 if sector==1 else 0.38),anchor,3 if sector==1 else 4)
		var b: float=projected_x(screen,origin,scale,lerpf(left,right,0.95 if sector==1 else 0.78),anchor,3 if sector==1 else 4)
		var base: float=projected_ground(screen,origin,scale,ground,3 if sector==1 else 4)
		var height: float=bank.size_for("utility_pole",float(SIZES[3 if sector==1 else 4])).y*scale
		for offset in [0.12,0.18]:
			var points:=PackedVector2Array()
			for j in range(21):
				var u: float=float(j)/20.0
				points.append(Vector2(lerpf(a,b,u),base-height*(1.0-float(offset))+sin(u*PI)*height*0.12))
			game.draw_polyline(points,Color("252a30"),1.5,true)
	game.draw_set_transform(game.sd_draw_offset(),0.0,Vector2.ONE*scale)

func draw_front(game,art,sector: int) -> void:
	if game.sd_state==2 or (game.pos.x>=game.HOME_LEFT and game.pos.x<=game.HOME_RIGHT): return
	var screen: Vector2=game.screen_size()
	var scale: float=maxf(game.sd_draw_scale(),0.01)
	var origin: Vector2=art.stable_origin(game)
	var anchor: float=game.room_center(sector)
	var left: float=game.room_left(sector)
	var right: float=game.room_right(sector)
	var floor: float=projected_ground(screen,origin,scale,game.FLOOR_Y,5)
	# Foreground roots follow the physical ground; if the player flies
	# above it, foreground leaves disappear naturally rather than follow camera.
	if floor>screen.y+80 or floor<0: return
	game.draw_set_transform(Vector2.ZERO)
	var lights: Array=art.power_lights(game)
	if sector<4:
		for f in [0.08,0.30,0.56,0.82,0.97]:
			draw_sprite(game,art,screen,origin,scale,game.FLOOR_Y+12.0,anchor,lerpf(left,right,float(f)),"grass",sector,5,0.77,0.89,lights)
	else:
		for f in [0.09,0.89]:
			draw_sprite(game,art,screen,origin,scale,game.FLOOR_Y+17.0,anchor,lerpf(left,right,float(f)),"rock",sector,5,0.48,0.85,lights)
	game.draw_set_transform(game.sd_draw_offset(),0.0,Vector2.ONE*scale)

func draw_container(game,r: Rect2,sector: int,small: bool) -> void:
	# Orthographic oblique view, constant depth/light direction, within
	# the physical object. Distinct wooden freight and industrial cases.
	var p: Vector2=r.position
	var s: Vector2=r.size
	var d: float=minf(s.x,s.y)*0.17
	var a:=p+Vector2(0,d)
	var b:=p+Vector2(s.x-d,d)
	var c:=p+Vector2(s.x,0)
	var q:=p+Vector2(s.x-d,s.y)
	var wood: bool=sector<4
	var face: Color=Color("99704a") if wood else Color("596a75")
	var top: Color=Color("c5a076") if wood else Color("8d9ba0")
	var shade: Color=Color("604331") if wood else Color("37434e")
	var ink: Color=Color("30292b")
	game.draw_rect(r,ink)
	game.draw_colored_polygon(PackedVector2Array([a,b,q,p+Vector2(0,s.y)]),face)
	game.draw_colored_polygon(PackedVector2Array([a,p+Vector2(d,0),c,b]),top)
	game.draw_colored_polygon(PackedVector2Array([b,c,p+Vector2(s.x,s.y-d),q]),shade)
	if wood:
		for j in range(1,5):
			var y: float=d+(s.y-d)*float(j)/5.0
			game.draw_line(Vector2(p.x+3,y),Vector2(b.x-3,y),shade,0.9,true)
			game.draw_line(Vector2(p.x+4,y+1),Vector2(b.x-5,y+1),top.darkened(0.14),0.55,true)
		for side in [3.0,s.x-d-5.0]:
			game.draw_rect(Rect2(p+Vector2(side,d+2),Vector2(3,s.y-d-4)),top.darkened(0.12))
	else:
		for j in [0.25,0.76]:
			var y: float=d+(s.y-d)*float(j)
			game.draw_rect(Rect2(p+Vector2(2,y),Vector2(s.x-d-4,3)),shade)
		game.draw_rect(Rect2(p+Vector2((s.x-d)*0.31,d+5),Vector2((s.x-d)*0.38,4)),ink)
		var label:=Rect2(p+Vector2(6,s.y-14),Vector2(s.x*0.42,8))
		game.draw_rect(label,Color("b9ad83"))
		for j in range(3):
			game.draw_line(label.position+Vector2(2,2+j*2),label.position+Vector2(label.size.x-2,2+j*2),shade,0.6)
	for corner in [a+Vector2(3,3),b+Vector2(-3,3),q+Vector2(-3,-3),p+Vector2(3,s.y-3)]:
		game.draw_circle(corner,1.0,ink)
	game.draw_polyline(PackedVector2Array([a,p+Vector2(d,0),c,p+Vector2(s.x,s.y-d),q,p+Vector2(0,s.y),a,b,c]),ink,0.9,true)
	game.draw_line(b,q,ink,0.9,true)

func draw_surface(game,art,w: Dictionary,visible: Rect2,sector: int) -> void:
	var r: Rect2=w.rect
	var clipped: Rect2=r.intersection(visible)
	if not clipped.has_area(): return
	var id: String=str(w.get("uid",""))
	if id.begins_with("floor_"):
		# One continuous world-space material, no slab borders or repeating
		# grass in subterranean soil. The walkable top exactly equals collider.
		if sector<3:
			game.draw_rect(clipped,Color("675040"))
			tile(game,"earth",r,visible,Vector2(480,300),Vector2(0,r.position.y),Color.WHITE)
			var cap:=Rect2(r.position,Vector2(r.size.x,21))
			tile(game,"grass_ground",cap,visible,Vector2(336,105),Vector2(0,r.position.y),Color.WHITE)
			game.draw_line(Vector2(clipped.position.x,r.position.y),Vector2(clipped.end.x,r.position.y),Color("a49a58"),1.25,true)
		else:
			game.draw_rect(clipped,Color("42464a"))
			tile(game,"stone" if sector in [3,5] else "metal_panel",r,visible,Vector2(480,300),Vector2(0,r.position.y),Color("ada6a5"))
			var lip:=Rect2(r.position,Vector2(r.size.x,13.0))
			game.draw_rect(lip,Color("69645a") if sector==3 else Color("656c6c"))
			game.draw_line(lip.position,Vector2(lip.end.x,lip.position.y),Color("ada79a"),2.0,true)
			game.draw_line(lip.position+Vector2(0,10),Vector2(lip.end.x,lip.position.y+10),Color("313638"),2.0)
			if sector==3:
				for i in range(floori(clipped.position.x/23.0),ceili(clipped.end.x/23.0)):
					var x: float=float(i)*23.0
					game.draw_rect(Rect2(x,r.position.y+3,15,8),Color("725c48"))
				game.draw_line(Vector2(clipped.position.x,r.position.y+2),Vector2(clipped.end.x,r.position.y+2),Color("b6b0a3"),2.5)
		return
	if id.begins_with("ceiling_"):
		if sector<4:
			# Exterior roof collider is a flight boundary, not a solid masonry
			# sky. A restrained dark upper vignette denotes the limit.
			var band:=Rect2(Vector2(clipped.position.x,r.end.y-12),Vector2(clipped.size.x,12))
			game.draw_rect(band,Color(0.11,0.15,0.19,0.46))
			game.draw_line(Vector2(clipped.position.x,r.end.y),Vector2(clipped.end.x,r.end.y),Color(0.67,0.70,0.70,0.20),1.0,true)
		else:
			game.draw_rect(clipped,Color("333a3d"))
			tile(game,"metal_panel",r,visible,Vector2(480,294),Vector2(0,r.end.y),Color("898294"))
			var lip:=Rect2(r.position.x,r.end.y-17,r.size.x,17)
			game.draw_rect(lip,Color("41494b"))
			game.draw_line(Vector2(clipped.position.x,r.end.y-2),Vector2(clipped.end.x,r.end.y-2),Color("938d7e"),2.0,true)
		return
	if id.begins_with("crate_") or id=="boss_cover":
		draw_container(game,r,sector,id.begins_with("crate_b"))
		return
	if id.begins_with("weight_") or id.begins_with("circuit_"):
		var c: Color=Color("837966") if id.begins_with("weight_") else Color("677e83")
		game.draw_rect(r,Color("292d2e"))
		game.draw_rect(r.grow(-2),c)
		game.draw_rect(r.grow(-6),c.darkened(0.31))
		for corner in [Vector2(4,4),Vector2(r.size.x-4,4),Vector2(4,r.size.y-4),r.size-Vector2(4,4)]:
			game.draw_circle(r.position+corner,1.5,Color("c8baa2"))
		if id.begins_with("weight_"):
			game.draw_rect(Rect2(r.get_center()-Vector2(11,9),Vector2(22,18)),Color("444039"))
			game.draw_string(ThemeDB.fallback_font,r.get_center()+Vector2(-6,5),"1",HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color("dfcba6"))
		else:
			game.draw_circle(r.get_center(),8.0,Color("2f4648"))
			game.draw_circle(r.get_center(),4.0,Color("b8dbb2"))
			game.draw_line(r.get_center()+Vector2(-13,13),r.get_center()+Vector2(13,13),Color("b9a27f"),2.2)
		return
	art.draw_wall(game,w,visible,sector)

func draw_robot(game,e) -> void:
	var p: Vector2=e.pos
	var r: float=e.radius
	var dark: Color=Color("283138")
	var plate: Color=Color("9c9d91") if e.kind==2 else Color("91a0a2")
	var edge: Color=Color("d0c7b0")
	var core: Color=Color("ed7952")
	if e.flash>0.0: plate=plate.lightened(0.38)
	if e.kind in [0,3]:
		var v: Vector2=e.vel.normalized() if e.vel.length()>20.0 else Vector2(signf(game.pos.x-p.x),0)
		if v.length_squared()<0.1: v=Vector2.RIGHT
		var normal: Vector2=v.orthogonal()
		for side in [-1,1]:
			var end: Vector2=p+normal*float(side)*r*0.80-v*r*0.28
			game.draw_line(p,end,dark,r*0.37,true)
			game.draw_line(p,end,plate,r*0.18,true)
			game.draw_circle(end,r*0.22,dark)
			game.draw_arc(end,r*0.16,0,TAU,14,edge,1.2,true)
			game.draw_line(end-v*r*0.18,end-v*r*0.65,Color("eab578"),r*0.11,true)
		var shape:=PackedVector2Array([p+v*r,p+v*r*0.30+normal*r*0.45,p-v*r*0.64+normal*r*0.36,p-v*r*0.88,p-v*r*0.64-normal*r*0.36,p+v*r*0.30-normal*r*0.45])
		game.draw_colored_polygon(shape,dark)
		var inner:=PackedVector2Array()
		for q in shape: inner.append(p+(q-p)*0.87)
		game.draw_colored_polygon(inner,plate)
		game.draw_line(p+v*r*0.20-normal*r*0.26,p+v*r*0.20+normal*r*0.26,dark,r*0.22,true)
		game.draw_line(p+v*r*0.29-normal*r*0.17,p+v*r*0.29+normal*r*0.17,core,r*0.10,true)
	else:
		# Articulated limbs with separate joint housings, pistons and armor.
		var stride: float=sin(game.time*8.0)*minf(absf(e.vel.x)/100.0,1.0)*r*0.16
		for side in [-1,1]:
			var hip: Vector2=p+Vector2(float(side)*r*0.43,r*0.20)
			var knee: Vector2=hip+Vector2(float(side)*r*0.13+stride*float(side),r*0.41)
			var foot: Vector2=p+Vector2(float(side)*r*0.55+stride*float(side),r*0.86)
			game.draw_line(hip,knee,dark,r*0.27,true)
			game.draw_line(knee,foot,plate,r*0.23,true)
			game.draw_line(hip+Vector2(2,0),knee+Vector2(2,0),edge,r*0.07,true)
			game.draw_circle(knee,r*0.13,dark)
			game.draw_rect(Rect2(foot-Vector2(r*0.18,r*0.03),Vector2(r*0.36,r*0.15)),dark)
		var body:=PackedVector2Array([p+Vector2(-r*0.71,-r*0.40),p+Vector2(-r*0.48,-r*0.72),p+Vector2(r*0.48,-r*0.72),p+Vector2(r*0.71,-r*0.40),p+Vector2(r*0.54,r*0.39),p+Vector2(-r*0.54,r*0.39)])
		game.draw_colored_polygon(body,dark)
		var inner:=PackedVector2Array()
		for q in body: inner.append(p+(q-p)*0.90)
		game.draw_colored_polygon(inner,plate)
		game.draw_line(p+Vector2(-r*0.45,-r*0.55),p+Vector2(r*0.45,-r*0.55),edge,1.7,true)
		game.draw_rect(Rect2(p-Vector2(r*0.36,r*0.31),Vector2(r*0.72,r*0.25)),dark)
		game.draw_line(p+Vector2(-r*0.23,-r*0.20),p+Vector2(r*0.23,-r*0.20),core,maxf(2.0,r*0.09),true)
		for side in [-1,1]:
			game.draw_circle(p+Vector2(float(side)*r*0.49,r*0.12),r*0.10,dark)
			game.draw_circle(p+Vector2(float(side)*r*0.49,r*0.12),r*0.04,edge)
	if e.attack_windup>0.0:
		var muzzle: Vector2=p+e.attack_aim*(r+5)
		game.draw_line(p,muzzle,Color("ef9971"),3.0)
		game.draw_circle(muzzle,4+3*absf(sin(game.time*24)),Color("ffe8b0"))
		game.draw_line(muzzle,muzzle+e.attack_aim*100,Color(1,0.36,0.23,0.6),2.0)
	if e.electric>0.01: game.draw_arc(p,r*0.9,game.time*11,game.time*11+3.2,22,Color("9be8ff"),3.0)
	game.draw_rect(Rect2(p+Vector2(-r,-r-11),Vector2(r*2,3)),dark)
	game.draw_rect(Rect2(p+Vector2(-r,-r-11),Vector2(r*2*clampf(e.hp/e.max_hp,0,1),3)),Color("eab76e"))
