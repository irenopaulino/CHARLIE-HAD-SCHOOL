extends SceneTree
const Art=preload("res://scripts/runtime/parallax_art.gd")
func _initialize() -> void:
	var art=Art.new()
	for i in range(8):
		var layers: Array=art.layers_for(i)
		assert(layers.size()==6)
		for j in range(6):
			assert(layers[j].get_width()==1536)
			assert(layers[j].get_height()==Art.HEIGHTS[i][j])
			assert(layers[j].filter_clip)
		assert(art.cache.size()<=Art.CACHE_LIMIT)
	var bounds: Array=[0,22500,56250,106875,157500,208125,258750,309375,343125]
	var blend: Vector3=art.sector_mix(22500,bounds)
	assert(int(blend.x)==0 and int(blend.y)==1 and absf(blend.z-0.5)<0.001)
	for sector in range(8):
		for j in range(6):
			var screen:=Vector2(1152,648)
			var a: Rect2=art.layer_rect(screen,Vector2(12000,5800),2.45,6000,6600,sector,j,0)
			var b: Rect2=art.layer_rect(screen,Vector2(12020,5820),2.45,6000,6600,sector,j,0)
			assert(a.size.x>0 and a.size.y>0 and b.size.x>0)
			assert(absf(a.size.x/a.size.y-1536.0/float(Art.HEIGHTS[sector][j]))<0.01)
			assert(a.position.x<=0 and a.end.x>=0)
	for sector in range(8):
		var width: float=art.near_world_width(sector,44.0)
		var metres: float=width/1536.0*float(Art.REFERENCE_PIXELS[sector])/44.0*Art.CHARLIE_METRES
		assert(absf(metres-float(Art.REFERENCE_METRES[sector]))<0.001)
		for aspect in [Vector2(1152,648),Vector2(1920,648),Vector2(864,648)]:
			var a: Rect2=art.layer_rect(aspect,Vector2(12000,5800),2.0,6000,6600,sector,3,0,44.0)
			assert(is_equal_approx(a.size.x,width*2.0))
			var sky: Rect2=art.layer_rect(aspect,Vector2(12000,5800),2.0,6000,6600,sector,0,0,44.0)
			assert(sky.position.y<=0.001 and sky.end.y>=aspect.y-0.001)
	# Eight sectors, three aspect ratios, four zooms, seven altitude levels.
	# Validate actual screen intersection rather than only texture dimensions.
	var cases: int=0
	var flights: Array=[650.0,730.0,1000.0,1050.0,1200.0,1050.0,1500.0,2300.0]
	for sector in range(8):
		for screen in [Vector2(1152,648),Vector2(1920,648),Vector2(864,648)]:
			for zoom in [0.60,1.35,2.45,4.20]:
				for altitude in [15.0,60.0,200.0,float(flights[sector]),3200.0,12000.0,-300.0]:
					var ground: float=20000.0
					var origin:=Vector2(12000.0,ground-altitude-screen.y/(2.0*zoom))
					for layer in [1,2,3,4]:
						var tile: Rect2=art.layer_rect(screen,origin,zoom,ground-float(flights[sector]),ground,sector,layer,0,44.0)
						var overlap: float=maxf(0.0,minf(tile.end.y,screen.y)-maxf(tile.position.y,0.0))
						assert(overlap>=minf(tile.size.y,screen.y)*0.55-0.05,"visible layer %d/%d altitude=%s"%[sector,layer,str(altitude)])
						assert(ceili((screen.x-tile.position.x)/tile.size.x)<=64)
						cases+=1
	var light: Array=[[Vector2(0,0),Vector2(150,0),Color("ff6044"),100.0]]
	var hit: Color=art.surface_light(Vector2(50,0),light,0.52,1.0)
	var far: Color=art.surface_light(Vector2(50,500),light,0.52,1.0)
	assert(hit.r>hit.b and hit.r>far.r and far==art.ambient_tint(0.52,1.0))
	assert(hit.r<=1.0 and hit.g<=1.0 and hit.b<=1.0)
	assert(art.surface_light(Vector2(50,0),light,0.0,1.0)==Color.WHITE)
	print("OK: ",cases," visible layer cases; local power falloff and depth; 48 atlas regions")
	quit()
