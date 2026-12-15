extends RefCounted
# Six independently positioned depth planes, composed of individual SVG modules.
# This renderer never modifies gameplay, collision, AI, or camera state.
const Modules=preload("res://scripts/runtime/environment_modules.gd")
const X=[0.035,0.12,0.30,0.60,0.72,1.25]
const Y=[0.04,0.12,0.24,0.42,0.54,0.78]
const DEPTH=[0.27,0.17,0.38,0.76,0.70,1.0]
const SPACING=[270.0,120.0,165.0,195.0,88.0,95.0]
const LANDMARKS=[
	["house","barn","windpump"],["school","house","utility_pole"],["oak","bare_tree","autumn_tree"],["water_tower","gantry","utility_pole"],["factory","silo","gantry"],["pipe_bank","cliff","gantry"],["factory","metal_panel","gantry"],["gantry","pipe_bank","factory"]
]
const COLORS=[Color("9c9cae"),Color("a8a5aa"),Color("93a49d"),Color("a3a9b2"),Color("be9e8b"),Color("8ca6a1"),Color("9aaabc"),Color("bd8990")]
const NEAR=[
	["house","barn","silo","windpump","fence","autumn_tree"],
	["school","house","utility_pole","lamp","bench","hydrant","fence"],
	["oak","autumn_tree","bare_tree","oak","rock","log"],
	["water_tower","utility_pole","gantry","barn","fence"],
	["factory","gantry","pipe_bank","metal_panel","lamp"],
	["pipe_bank","gantry","metal_panel","cliff"],
	["factory","metal_panel","gantry","pipe_bank","lamp"],
	["gantry","factory","pipe_bank","metal_panel","cliff"]
]
const MID=[
	["house","barn","oak","water_tower"],["house","school","oak","utility_pole"],
	["oak","bare_tree","autumn_tree"],["utility_pole","water_tower","silo"],
	["factory","silo","gantry"],["cliff","pipe_bank","gantry"],
	["factory","gantry","metal_panel"],["gantry","factory","cliff"]
]
const DETAIL=[
	["shrub","grass","fence"],["bench","hydrant","shrub","grass"],
	["shrub","grass","log","rock"],["grass","rock","utility_pole"],
	["metal_panel","pipe_bank"],["rock","pipe_bank","stone"],["metal_panel","pipe_bank"],["rock","metal_panel"]
]
var bank=Modules.new()

func ids_for(sector: int,layer: int) -> Array:
	match layer:
		0: return ["cloud"] if sector<4 else ["gantry"]
		1: return ["hills","forest_line"] if sector<4 else ["cliff","factory"]
		2: return MID[sector]
		3: return NEAR[sector]
		4: return DETAIL[sector]
		5: return ["grass","shrub","rock"] if sector<4 else ["metal_panel","rock","pipe_bank"]
	return []

func warm(sector: int) -> void:
	if sector<0 or sector>=8: return
	bank.texture(NEAR[sector][0])
	bank.texture(ids_for(sector,1)[0])

func hash_cell(cell: int,salt: int) -> int:
	return posmod(cell*7919+salt*104729+cell*cell*31,100003)

func module_rect(screen: Vector2,origin: Vector2,scale: float,ground: float,sector: int,layer: int,cell: int) -> Rect2:
	var ids: Array=ids_for(sector,layer)
	var key: int=hash_cell(cell,sector*13+layer*5)
	var id: String=ids[key%ids.size()]
	var variation: float=0.90+float(key%19)*0.01
	var world_size: Vector2=bank.size_for(id,float(DEPTH[layer]),variation)
	var size: Vector2=world_size*scale
	if layer==5 and size.y>screen.y*0.17: size*=screen.y*0.17/size.y
	var centre: Vector2=origin+screen/(2.0*scale)
	var step: float=float(SPACING[layer])
	var x: float=(float(cell)*step+float(key%31)-centre.x*float(X[layer]))*scale+screen.x*0.5-size.x*0.5
	var relative: float=(ground-centre.y)*scale/maxf(screen.y,1.0)
	var drift: float=tanh(relative*float(Y[layer])*1.45)*screen.y*0.22
	var baseline: float=screen.y*float([0.32,0.55,0.67,0.78,0.88,1.04][layer])+drift
	if layer==0: baseline=screen.y*0.28+drift*0.45
	elif layer==5: baseline=screen.y+size.y*0.12+drift*0.08
	else: baseline=clampf(baseline,screen.y*0.21,screen.y*0.96)
	return Rect2(Vector2(x,baseline-size.y),size)

func tint_for(sector: int,layer: int,weight: float) -> Color:
	var base: Color=COLORS[sector]
	var light: float=float([0.72,0.65,0.74,0.89,0.86,0.73][layer])
	return Color(base.r*light,base.g*light,base.b*light,weight*float([0.52,0.72,0.80,0.95,0.90,0.68][layer]))

func draw_layer(game,renderer,screen: Vector2,origin: Vector2,scale: float,ground: float,sector: int,layer: int,weight: float,lights: Array) -> void:
	if weight<0.002: return
	var ids: Array=ids_for(sector,layer)
	var center: float=(origin.x+screen.x/(2.0*scale))*float(X[layer])
	var step: float=float(SPACING[layer])
	var count: int=mini(42,ceili(screen.x/(scale*step)*0.5)+5)
	var c: int=floori(center/step)
	for cell in range(c-count,c+count+1):
		var r: Rect2=module_rect(screen,origin,scale,ground,sector,layer,cell)
		if not r.intersects(Rect2(Vector2.ZERO,screen)): continue
		var id: String=ids[hash_cell(cell,sector*13+layer*5)%ids.size()]
		var tex: Texture2D=bank.texture(id)
		if tex==null: continue
		var tint: Color=tint_for(sector,layer,weight)
		if layer>=2 and not lights.is_empty():
			var depth: float=float(renderer.LIGHT_DEPTH[layer])
			var col: Color=renderer.surface_light(r.get_center(),lights,depth,1.0)
			var ambient: Color=renderer.ambient_tint(depth,1.0)
			tint.r=minf(1.0,tint.r+maxf(0.0,col.r-ambient.r)*0.75)
			tint.g=minf(1.0,tint.g+maxf(0.0,col.g-ambient.g)*0.75)
			tint.b=minf(1.0,tint.b+maxf(0.0,col.b-ambient.b)*0.75)
		game.draw_texture_rect(tex,r,false,tint)

func draw_landscape_mass(game,screen: Vector2,origin: Vector2,scale: float,ground: float,sector: int,weight: float) -> void:
	if weight<=0.002: return
	var center: Vector2=origin+screen/(2.0*scale)
	var rel: float=(ground-center.y)*scale/screen.y
	for plane in [1,2]:
		var factor: float=float(X[plane])
		var step: float=160.0 if plane==1 else 95.0
		var start: int=floori((center.x*factor-screen.x/(2.0*scale))/step)-1
		var stop: int=ceili((center.x*factor+screen.x/(2.0*scale))/step)+1
		var baseline: float=screen.y*(0.56 if plane==1 else 0.70)+tanh(rel*float(Y[plane]))*screen.y*0.16
		var points:=PackedVector2Array()
		points.append(Vector2(-screen.x,screen.y))
		for cell in range(start,mini(stop,start+200)+1):
			var x: float=(float(cell)*step-center.x*factor)*scale+screen.x*0.5
			var h: float=(float(hash_cell(cell,sector*17+plane)%61)/60.0-0.5)*screen.y*(0.11 if plane==1 else 0.14)
			if sector>=4: h=roundf(h/24.0)*24.0
			points.append(Vector2(x,baseline+h))
		points.append(Vector2(screen.x*2.0,screen.y))
		var color: Color=COLORS[sector].darkened(0.70 if plane==1 else 0.77)
		color.a=weight*(0.66 if plane==1 else 0.58)
		game.draw_colored_polygon(points,color)

func backdrop(game,renderer,bounds: Array,ground: float) -> void:
	var screen: Vector2=game.screen_size()
	var scale: float=maxf(game.sd_draw_scale(),0.01)
	var origin: Vector2=renderer.stable_origin(game)
	var mix: Vector3=renderer.sector_mix(game.pos.x,bounds)
	var a: int=int(mix.x)
	var b: int=int(mix.y)
	var t: float=mix.z
	game.draw_set_transform(Vector2.ZERO)
	var base: Color=renderer.BASE[a].lerp(renderer.BASE[b],t)
	game.draw_rect(Rect2(Vector2.ZERO,screen),base)
	var pts:=PackedVector2Array([Vector2.ZERO,Vector2(screen.x,0),screen,Vector2(0,screen.y)])
	var cols:=PackedColorArray([base.darkened(0.32),base.darkened(0.32),base.lightened(0.18),base.lightened(0.18)])
	game.draw_polygon(pts,cols)
	var lights: Array=renderer.power_lights(game)
	# Atmospheric silhouettes fill the horizon continuously; individual
	# structures, trees, fixtures and foreground remain independent modules.
	draw_landscape_mass(game,screen,origin,scale,ground,a,1.0-t)
	if a!=b: draw_landscape_mass(game,screen,origin,scale,ground,b,t)
	for layer in range(5):
		draw_layer(game,renderer,screen,origin,scale,ground,a,layer,1.0-t,lights)
		if a!=b: draw_layer(game,renderer,screen,origin,scale,ground,b,layer,t,lights)
	renderer.draw_ambient(game,screen,origin,scale,b if t>0.5 else a)
	game.draw_set_transform(game.sd_draw_offset(),0.0,Vector2.ONE*scale)

func foreground(game,renderer,bounds: Array,ground: float) -> void:
	if (game.pos.x>=785.0 and game.pos.x<=1015.0) or game.sd_state==2: return
	var screen: Vector2=game.screen_size()
	var scale: float=maxf(game.sd_draw_scale(),0.01)
	var origin: Vector2=renderer.stable_origin(game)
	var mix: Vector3=renderer.sector_mix(game.pos.x,bounds)
	game.draw_set_transform(Vector2.ZERO)
	var lights: Array=renderer.power_lights(game)
	draw_layer(game,renderer,screen,origin,scale,ground,int(mix.x),5,1.0-mix.z,lights)
	if int(mix.x)!=int(mix.y): draw_layer(game,renderer,screen,origin,scale,ground,int(mix.y),5,mix.z,lights)
	game.draw_set_transform(game.sd_draw_offset(),0.0,Vector2.ONE*scale)

func surface(game,w: Dictionary,visible: Rect2,sector: int) -> void:
	var r: Rect2=w.rect
	var clip: Rect2=r.intersection(visible)
	if not clip.has_area(): return
	var uid: String=str(w.get("uid",""))
	var id: String=""
	if uid.begins_with("forest_") and uid.ends_with("_trunk"):
		# Anchor the artwork's trunk to the collision trunk, not its foliage.
		var tree_id: String="oak" if hash_cell(floori(r.position.x),sector)%2==0 else "autumn_tree"
		var tex: Texture2D=bank.texture(tree_id)
		if tex!=null:
			var height: float=r.size.y
			var width: float=height*float(Modules.DATA[tree_id][1])
			var art_rect:=Rect2(Vector2(r.get_center().x-width*0.5,r.position.y),Vector2(width,height))
			game.draw_texture_rect(tex,art_rect,false,COLORS[sector])
		return
	if uid.begins_with("street_pole_"):
		id="utility_pole"
	elif w.fixed and r.size.y>1500.0:
		id="earth" if sector<3 else ("stone" if sector==5 else "metal_panel")
	elif w.fixed:
		id="stone" if sector<4 else "metal_panel"
	elif r.size.x>r.size.y*2.0:
		id="grass_ground" if sector<3 else "metal_panel"
	else:
		id="brick" if sector<2 else ("stone" if sector<4 else "metal_panel")
	var tex: Texture2D=bank.texture(id)
	if tex==null: return
	# Texture cell is physically scaled, clipped to exact geometry. No
	# enlargement of an entire floor slab or stretching a small object.
	var unit: Vector2=bank.size_for(id)
	var cell_x: float=maxf(16.0,unit.x)
	var cell_y: float=maxf(12.0,unit.y)
	var x0: int=floori((clip.position.x-r.position.x)/cell_x)
	var x1: int=ceili((clip.end.x-r.position.x)/cell_x)
	var y0: int=floori((clip.position.y-r.position.y)/cell_y)
	var y1: int=ceili((clip.end.y-r.position.y)/cell_y)
	var tint: Color=COLORS[sector].darkened(0.14)
	# Earth caps match the collision edge; no transparent floating platforms.
	if sector<3 and w.fixed and r.size.y>1500.0 and r.position.y>0.0 and r.position.y>=visible.position.y-40.0:
		var cap: Texture2D=bank.texture("grass_ground")
		var cap_size: Vector2=bank.size_for("grass_ground")
		var first: int=floori((clip.position.x-r.position.x)/cap_size.x)
		var last: int=ceili((clip.end.x-r.position.x)/cap_size.x)
		for i in range(first,mini(last,first+48)):
			var tile:=Rect2(Vector2(r.position.x+float(i)*cap_size.x,r.position.y),cap_size)
			var dest: Rect2=tile.intersection(clip)
			if dest.has_area():
				var src:=Rect2((dest.position-tile.position)/tile.size*cap.get_size(),dest.size/tile.size*cap.get_size())
				game.draw_texture_rect_region(cap,dest,src,tint)
	for j in range(y0,mini(y1,y0+36)):
		for i in range(x0,mini(x1,x0+48)):
			var q:=Rect2(r.position+Vector2(i*cell_x,j*cell_y),Vector2(cell_x,cell_y))
			var dest: Rect2=q.intersection(clip)
			if not dest.has_area(): continue
			if sector<3 and w.fixed and r.size.y>1500.0 and r.position.y>0.0:
				var top: float=r.position.y+bank.size_for("grass_ground").y
				if dest.end.y<=top: continue
				if dest.position.y<top: dest=Rect2(Vector2(dest.position.x,top),Vector2(dest.size.x,dest.end.y-top))
			var src:=Rect2((dest.position-q.position)/q.size*tex.get_size(),dest.size/q.size*tex.get_size())
			game.draw_texture_rect_region(tex,dest,src,tint)
