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
	print("OK: 48 art regions, bounded cache, transitions, repeat coverage and isotropic scale")
	quit()
