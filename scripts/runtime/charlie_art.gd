extends RefCounted
# One authoritative illustration: the director-reviewed profile with the revised boot.
# Draw exactly the same complete texture in gameplay and in the echoes. Do not
# reconstruct the profile from independently clipped/warped textures.
const COMPLETE: Texture2D = preload("res://art/charlie/charlie.svg")
const ART_SCALE: float = 0.055
const ANCHOR: Vector2 = Vector2(242.272727,443.636364)
const VIEW_ORIGIN: Vector2 = Vector2(0,35)
const VIEW_SIZE: Vector2 = Vector2(424,830)

static func art_rect() -> Rect2:
	return Rect2((VIEW_ORIGIN-ANCHOR)*ART_SCALE,VIEW_SIZE*ART_SCALE)

static func draw_pose(canvas: CanvasItem, _clock: float, _flight: float, powered: bool) -> void:
	# Preserve the entire reviewed silhouette, hat, scarf, fingers and boot.
	# The scarf remains static until a faithful independent animation is verified.
	canvas.draw_texture_rect(COMPLETE,art_rect(),false,Color.WHITE)
	if powered:
		canvas.draw_circle(Vector2(4,-9),1.15,Color(1,0.15,0.13,0.40))
		canvas.draw_circle(Vector2(4,-9),0.62,Color("ff4b35"))
		canvas.draw_circle(Vector2(4,-9),0.23,Color("fff1cf"))

static func draw_echo(canvas: CanvasItem, tint: Color) -> void:
	canvas.draw_texture_rect(COMPLETE,art_rect(),false,tint)
