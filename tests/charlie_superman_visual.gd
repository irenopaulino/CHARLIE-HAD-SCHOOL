extends SceneTree
const Art = preload("res://scripts/runtime/charlie_art.gd")
func _initialize() -> void:
	var art = Art.new()
	for i in range(8):
		var direction := Vector2.from_angle(float(i)*TAU/8.0)
		var side: float = Art.direction_mirror(direction,1.0)
		var body_forward := Vector2.UP.rotated(deg_to_rad(82.0))*Vector2(side,1.0)
		body_forward=body_forward.rotated(Art.direction_rotation(direction,side))
		assert(body_forward.dot(direction)>0.9999)
	for p in [0.0,0.5,1.0]:
		var svg: String = art.svg_pose(0.34,p,0)
		assert(svg.contains('stroke-width="4"'))
		var img := Image.new()
		assert(img.load_svg_from_string(svg,0.32)==OK)
		assert(not img.is_empty())
	var bounds: Rect2=art.standing_bounds()
	assert(art.neutral_measured and bounds.size.y>30.0 and bounds.size.y<55.0)
	for n in range(8):
		var direction:=Vector2.from_angle(float(n)*TAU/8.0)
		art.prepare(1.0+n*0.016,true,direction,1.0,0.0,false,false,false,4500.0)
		assert(art.amount==1.0)
		var forward:=Vector2.UP.rotated(deg_to_rad(82.0))*Vector2(art.mirror,1.0)
		assert(forward.rotated(art.angle).dot(direction)>0.999)
	assert(art.svg_pose(0.25,0.0,0,0.0,0.0)!=art.svg_pose(0.25,0.0,0,0.0,1.0))
	assert(art.svg_pose(0.25,0.0,1,0.0,0.0,-1.0)!=art.svg_pose(0.25,0.0,1,0.0,0.0,1.0))
	print("OK: Charlie rig, eight exact dash directions, descent and gaze")
	quit()
