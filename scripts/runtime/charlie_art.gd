extends RefCounted
# Approved right-facing profile: original 424 x 830 vector artwork, no redrawing.
# The body and scarf layers are an exact partition of the director-reviewed SVG.
const BODY: Texture2D = preload("res://art/charlie/body.svg")
const SCARF: Texture2D = preload("res://art/charlie/scarf.svg")
const COMPLETE: Texture2D = preload("res://art/charlie/charlie.svg")

# Preserve the previous 44-world-unit body footprint and existing eye origin.
# SVG viewBox starts at y=35; the visible pupil is centered at approximately (315,280).
const ART_SCALE: float = 0.055
const ANCHOR: Vector2 = Vector2(242.272727,443.636364)
const VIEW_ORIGIN: Vector2 = Vector2(0,35)
const VIEW_SIZE: Vector2 = Vector2(424,830)
const STRIPS: int = 24

static func local_point(x: float, y: float) -> Vector2:
	return (Vector2(x,y)-ANCHOR)*ART_SCALE

static func art_rect() -> Rect2:
	return Rect2((VIEW_ORIGIN-ANCHOR)*ART_SCALE,VIEW_SIZE*ART_SCALE)

static func wind_offset(x: float, clock: float, flight: float) -> float:
	# Same anchored field as the reviewed procedural prototype.
	# The collar and head never stretch; all scarf hems/fringes move together.
	var weight: float=clampf((174.0-x)/145.0,0.0,1.0)
	return lerpf(15.0,29.0,clampf(flight,0.0,1.0))*pow(weight,1.7)*sin(clock*4.6-x/65.0)

static func draw_scarf(canvas: CanvasItem, clock: float, flight: float) -> void:
	# Texture comes from the approved scarf vectors. Each adjacent strip shares
	# identical boundary vertices and UVs, so no rotating cutout or detached hem.
	var colors:=PackedColorArray([Color.WHITE,Color.WHITE,Color.WHITE,Color.WHITE])
	for i in range(STRIPS):
		var x0: float=196.0*float(i)/float(STRIPS)
		var x1: float=196.0*float(i+1)/float(STRIPS)
		var a: float=wind_offset(x0,clock,flight)
		var b: float=wind_offset(x1,clock,flight)
		var pts:=PackedVector2Array([local_point(x0,380.0+a),local_point(x1,380.0+b),local_point(x1,580.0+b),local_point(x0,580.0+a)])
		var uv:=PackedVector2Array([Vector2(x0,345.0)/VIEW_SIZE,Vector2(x1,345.0)/VIEW_SIZE,Vector2(x1,545.0)/VIEW_SIZE,Vector2(x0,545.0)/VIEW_SIZE])
		canvas.draw_polygon(pts,colors,uv,SCARF)

static func draw_pose(canvas: CanvasItem, clock: float, flight: float, powered: bool) -> void:
	draw_scarf(canvas,clock,flight)
	canvas.draw_texture_rect(BODY,art_rect(),false)
	if powered:
		# Visual-only emission over the actual pupil, aligned to laser_eye().
		canvas.draw_circle(Vector2(4,-9),1.15,Color(1,0.15,0.13,0.40))
		canvas.draw_circle(Vector2(4,-9),0.62,Color("ff4b35"))
		canvas.draw_circle(Vector2(4,-9),0.23,Color("fff1cf"))

static func draw_echo(canvas: CanvasItem, tint: Color) -> void:
	canvas.draw_texture_rect(COMPLETE,art_rect(),false,tint)
