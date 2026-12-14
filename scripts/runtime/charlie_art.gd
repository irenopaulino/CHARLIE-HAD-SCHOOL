extends RefCounted
# Articulated visual rig. All textures are the exact original vector groups,
# not approximations, and all coordinates refer to the approved source SVG.
const ART_SCALE: float = 0.055
const ANCHOR := Vector2(242.272727,443.636364)
const VIEW_ORIGIN := Vector2(0,35)
const VIEW_SIZE := Vector2(424,830)
const SCARF_FAR = preload("res://art/charlie/rig/scarf_far.svg")
const SCARF_NEAR = preload("res://art/charlie/rig/scarf_near.svg")
const LEG_FAR = preload("res://art/charlie/rig/leg_far.svg")
const LEG_NEAR = preload("res://art/charlie/rig/leg_near.svg")
const BOOT = preload("res://art/charlie/rig/boot.svg")
const BODY = preload("res://art/charlie/rig/body.svg")
const ARM = preload("res://art/charlie/rig/arm.svg")
const SLEEVE = preload("res://art/charlie/rig/sleeve.svg")
const COLLAR = preload("res://art/charlie/rig/collar.svg")
const HEAD = preload("res://art/charlie/rig/head.svg")
const SHOULDER := Vector2(218,450)
const ELBOW := Vector2(220,550)
const WRIST := Vector2(236,602)
const HIP_NEAR := Vector2(222,660)
const KNEE_NEAR := Vector2(221,700)
const ANKLE_NEAR := Vector2(219,744)
const HIP_FAR := Vector2(235,660)
const KNEE_FAR := Vector2(232,700)
const ANKLE_FAR := Vector2(230,744)
const NECK := Vector2(226,372)
const SCARF_ROOT := Vector2(174,409)
const ARM_ROWS := [475.0, 510.0, 530.0, 540.0, 550.0, 560.0, 570.0, 588.0, 595.0, 602.0, 609.0, 618.0, 654.0]
const LEG_ROWS := [650.0, 670.0, 682.0, 691.0, 700.0, 709.0, 718.0, 738.0, 754.0]
const SCARF_COLS := [12.0, 32.0, 55.0, 75.0, 95.0, 115.0, 135.0, 150.0, 164.0, 184.0, 190.0]
var angles := PackedFloat32Array()
var last_clock: float = -1.0

# Pose channels in degrees: shoulder/elbow/wrist, opposite arm, hip/knee/ankle,
# opposite leg, head, then the two scarf roots and their free ends.
static func target_pose(clock: float, flight: float, laser: bool, dash: bool, electric: bool, grabbing: bool, vertical: float) -> PackedFloat32Array:
	var w: float = sin(clock * 3.4)
	var v: float = sin(clock * 3.4 + 1.1)
	var flutter: float = sin(clock * 7.0)
	var p := PackedFloat32Array([5.0+5.0*w, -8.0+5.0*v, 3.0*w, -5.0-5.0*w, -8.0-5.0*v, -3.0*w,
		4.0+6.0*v, -10.0+4.0*w, 5.0, -5.0-6.0*v, -8.0-4.0*w, 5.0, 2.0*w, 3.0+4.0*flutter, 4.0*v, -2.0-4.0*flutter, 5.0*w])
	var fly := PackedFloat32Array([25.0+7.0*w, -23.0, 6.0, 38.0-7.0*w, -19.0, -5.0,
		18.0+9.0*v+vertical*8.0, -23.0, 7.0, 29.0-9.0*v, -34.0, 9.0, -4.0, -12.0+3.0*flutter, -12.0+6.0*v, -16.0-3.0*flutter, -15.0+5.0*w])
	for i in range(p.size()):
		p[i] = lerpf(p[i], fly[i], flight)
	if dash:
		p = PackedFloat32Array([42.0, -15.0, 4.0, 53.0, -22.0, -4.0, 10.0, -12.0, 4.0, 24.0, -26.0, 8.0, -5.0, -23.0, -11.0+3.0*flutter, -28.0, -13.0-3.0*flutter])
	elif grabbing:
		p = PackedFloat32Array([-40.0, -35.0, 8.0, -25.0, -30.0, -6.0, 10.0, -20.0, 6.0, -8.0, -18.0, 6.0, 0.0, 4.0+flutter*3.0, 5.0*v, -4.0, 5.0*w])
	elif electric:
		p = PackedFloat32Array([-37.0, -24.0, 9.0, 32.0, -30.0, -6.0, -8.0, -20.0, 6.0, 18.0, -29.0, 9.0, -2.0, 6.0+3.0*flutter, 6.0*v, -5.0-3.0*flutter, 6.0*w])
	elif laser:
		p = PackedFloat32Array([17.0, -20.0, 4.0, -12.0, -17.0, -3.0, 9.0, -16.0, 5.0, -8.0, -21.0, 7.0, 0.0, 4.0+3.0*flutter, 5.0*v, -4.0-3.0*flutter, 5.0*w])
	if laser:
		p[12] = 0.0
	return p

static func pivot(point: Vector2, degrees: float) -> Transform2D:
	var a: float = deg_to_rad(degrees)
	return Transform2D(a, point - point.rotated(a))

static func world_point(source: Vector2) -> Vector2:
	return (source-ANCHOR)*ART_SCALE

static func weight(value: float, center: float, half_span: float) -> float:
	return smoothstep(center-half_span, center+half_span, value)

# Indexed mesh: adjacent strips literally share vertices. No disconnected
# rectangular cutouts, no outline duplication, and no world-space tessellation.
static func mesh_strip(canvas: CanvasItem, texture: Texture2D, bounds: Rect2, cuts: Array, transforms: Array[Transform2D], horizontal: bool, tint: Color) -> void:
	var pts := PackedVector2Array()
	var uv := PackedVector2Array()
	var ids := PackedInt32Array()
	var colors := PackedColorArray()
	for i in range(cuts.size()):
		var cut: float = float(cuts[i])
		for side in range(2):
			var src := Vector2(cut, bounds.position.y + bounds.size.y*side) if horizontal else Vector2(bounds.position.x + bounds.size.x*side, cut)
			pts.append(world_point(transforms[i]*src))
			uv.append((src-VIEW_ORIGIN)/VIEW_SIZE)
			colors.append(tint)
		if i > 0:
			var a: int = (i-1)*2
			ids.append_array(PackedInt32Array([a,a+1,a+2,a+1,a+3,a+2]))
	RenderingServer.canvas_item_add_triangle_array(canvas.get_canvas_item(),ids,pts,colors,uv,PackedInt32Array(),PackedFloat32Array(),texture.get_rid())

static func rigid(canvas: CanvasItem, texture: Texture2D, bounds: Rect2, transform: Transform2D, tint: Color) -> void:
	var rows: Array = [bounds.position.y, bounds.end.y]
	var ts: Array[Transform2D] = [transform,transform]
	mesh_strip(canvas,texture,bounds,rows,ts,false,tint)

static func arm(canvas: CanvasItem, a: float, b: float, c: float, rear: bool, tint: Color) -> void:
	var shoulder: Transform2D = pivot(SHOULDER,a)
	var rows: Array[Transform2D] = []
	for y in ARM_ROWS:
		rows.append(shoulder*pivot(ELBOW,b*weight(y,ELBOW.y,22.0))*pivot(WRIST,c*weight(y,WRIST.y,14.0)))
	var color: Color = tint*Color(0.78,0.76,0.74,1.0) if rear else tint
	mesh_strip(canvas,ARM,Rect2(188,475,88,179),ARM_ROWS,rows,false,color)
	rigid(canvas,SLEEVE,Rect2(185,408,72,96),shoulder,color)

static func leg(canvas: CanvasItem, a: float, b: float, c: float, rear: bool, tint: Color) -> void:
	var h: Vector2 = HIP_FAR if rear else HIP_NEAR
	var k: Vector2 = KNEE_FAR if rear else KNEE_NEAR
	var ankle: Vector2 = ANKLE_FAR if rear else ANKLE_NEAR
	var hip: Transform2D = pivot(h,a)
	var rows: Array[Transform2D] = []
	for y in LEG_ROWS:
		rows.append(hip*pivot(k,b*weight(y,k.y,18.0)))
	mesh_strip(canvas,LEG_FAR if rear else LEG_NEAR,Rect2(190,650,76,104),LEG_ROWS,rows,false,tint)
	var boot_transform: Transform2D = hip*pivot(k,b)*pivot(ankle,c)
	var boot_color: Color = tint*Color(0.75,0.74,0.72,1.0) if rear else tint
	rigid(canvas,BOOT,Rect2(174,727,149,132),boot_transform,boot_color)

static func scarf(canvas: CanvasItem, texture: Texture2D, a: float, b: float, far: bool, tint: Color) -> void:
	var root: Transform2D = pivot(SCARF_ROOT,a)
	var bend: Vector2 = Vector2(108,455) if far else Vector2(113,484)
	var rows: Array[Transform2D] = []
	for x in SCARF_COLS:
		rows.append(root*pivot(bend,b*(1.0-weight(x,bend.x,32.0))))
	mesh_strip(canvas,texture,Rect2(12,391,178,182),SCARF_COLS,rows,true,tint)

static func render_pose(canvas: CanvasItem, p: PackedFloat32Array, powered: bool, tint: Color) -> void:
	scarf(canvas,SCARF_FAR,p[13],p[14],true,tint)
	scarf(canvas,SCARF_NEAR,p[15],p[16],false,tint)
	arm(canvas,p[3],p[4],p[5],true,tint)
	leg(canvas,p[9],p[10],p[11],true,tint)
	leg(canvas,p[6],p[7],p[8],false,tint)
	rigid(canvas,BODY,Rect2(159,401,136,284),Transform2D.IDENTITY,tint)
	arm(canvas,p[0],p[1],p[2],false,tint)
	rigid(canvas,COLLAR,Rect2(155,345,130,93),Transform2D.IDENTITY,tint)
	rigid(canvas,HEAD,Rect2(15,35,365,432),pivot(NECK,p[12]),tint)
	if powered:
		canvas.draw_circle(Vector2(4,-9),1.15,Color(1,0.15,0.13,0.40))
		canvas.draw_circle(Vector2(4,-9),0.62,Color("ff4b35"))
		canvas.draw_circle(Vector2(4,-9),0.23,Color("fff1cf"))

func draw_pose(canvas: CanvasItem, clock: float, flight: float, powered: bool, dash: bool, electric: bool, grabbing: bool, vertical: float) -> void:
	var goal: PackedFloat32Array = target_pose(clock,flight,powered,dash,electric,grabbing,vertical)
	if last_clock < 0.0 or clock < last_clock or angles.size() != goal.size():
		angles = goal.duplicate()
	else:
		var dt: float = clampf(clock-last_clock,0.0,0.1)
		var alpha: float = 1.0-exp(-dt*(30.0 if dash else 15.0))
		for i in range(goal.size()):
			angles[i] = lerpf(angles[i],goal[i],alpha)
	last_clock = clock
	# The existing laser origin stays fixed, including on the first active frame.
	if powered:
		angles[12] = 0.0
	render_pose(canvas,angles,powered,Color.WHITE)

static func draw_echo(canvas: CanvasItem, tint: Color) -> void:
	render_pose(canvas,target_pose(0.0,1.0,false,true,false,false,0.0),false,tint)
