extends SceneTree
const Art=preload("res://scripts/runtime/parallax_art.gd")
const Modular=preload("res://scripts/runtime/modular_environment.gd")
const Modules=preload("res://scripts/runtime/environment_modules.gd")
const Authored=preload("res://scripts/runtime/authored_environment.gd")
func _initialize() -> void:
	var art=Art.new()
	var m=Modular.new()
	assert(Modules.DATA.size()==30)
	for id in Modules.DATA:
		var tex: Texture2D=m.bank.texture(id)
		assert(tex!=null,id)
		assert(maxf(tex.get_width(),tex.get_height())>=1536,id)
		var ratio: float=float(tex.get_width())/float(tex.get_height())
		assert(absf(ratio-float(Modules.DATA[id][1]))<0.03,id)
	var checks: int=0
	for sector in range(8):
		for layer in range(6):
			assert(not m.ids_for(sector,layer).is_empty())
			for screen in [Vector2(1152,648),Vector2(864,648),Vector2(1920,648)]:
				for zoom in [0.6,1.35,2.45,4.2]:
					for altitude in [15.0,200.0,1200.0,3200.0,12000.0,-300.0]:
						var origin:=Vector2(12000.0,20000.0-altitude-screen.y/(2.0*zoom))
						var center: float=(origin.x+screen.x/(2.0*zoom))*float(Modular.X[layer])
						var cell: int=roundi(center/float(Modular.SPACING[layer]))
						var r: Rect2=m.module_rect(screen,origin,zoom,20000.0,sector,layer,cell)
						var moved: Rect2=m.module_rect(screen,origin+Vector2(10,0),zoom,20000.0,sector,layer,cell)
						assert(r.size.x>0 and r.size.y>0)
						assert(absf((r.position.x-moved.position.x)-10.0*zoom*float(Modular.X[layer]))<0.03)
						assert(r.end.y>0 and r.position.y<screen.y)
						if layer>0 and layer<5:
							var shifted: Rect2=m.module_rect(screen,origin+Vector2(0,80),zoom,20000.0,sector,layer,cell)
							assert(is_equal_approx(r.size.y,shifted.size.y))
						checks+=1
	var layout=Authored.new()
	var view:=Vector2(1152,648)
	var origin:=Vector2(1500,630)
	for layer in range(6):
		var x: float=layout.projected_x(view,origin,2.4,1700,1800,layer)
		var moved: float=layout.projected_x(view,origin+Vector2(20,0),2.4,1700,1800,layer)
		assert(absf(x-moved-48.0*float(Authored.X[layer]))<0.02)
		var y: float=layout.projected_ground(view,origin,2.4,880,layer)
		var moved_y: float=layout.projected_ground(view,origin+Vector2(0,20),2.4,880,layer)
		assert(absf(y-moved_y-48.0*float(Authored.Y[layer]))<0.02)
	assert(absf(layout.projected_ground(view,origin,2.4,880,5)-600.0)<0.02)
	var bounds: Array=[0,22500,56250,106875,157500,208125,258750,309375,343125]
	var blend: Vector3=art.sector_mix(22500,bounds)
	assert(int(blend.x)==0 and int(blend.y)==1 and absf(blend.z-0.5)<0.001)
	var light: Array=[[Vector2(0,0),Vector2(150,0),Color("ff6044"),100.0]]
	var hit: Color=art.surface_light(Vector2(50,0),light,0.52,1.0)
	assert(hit.r>hit.b)
	print("OK: 30 native SVG modules, ",checks," modular depth/zoom/altitude cases, transition and local light")
	quit()
