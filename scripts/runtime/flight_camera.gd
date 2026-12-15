extends RefCounted
# Dynamic flight camera. Shake and cinematic overlays remain separate.
const PLAYER_FRACTION: float=0.17
const REST_GROUND: float=0.60
const DEAD_ZONE := Vector2(0.035,0.035)
const SAFE_MIN := Vector2(0.29,0.25)
const SAFE_MAX := Vector2(0.71,0.75)
var bias:=Vector2.ZERO
var origin:=Vector2.ZERO
var initialized: bool=false

func reset() -> void:
	bias=Vector2.ZERO
	initialized=false

func zoom(screen: Vector2,body_height: float,preset: float=1.0) -> float:
	return screen.y*PLAYER_FRACTION/maxf(1.0,body_height)*preset

func fit(at: Vector2,player: Vector2,view: Vector2,world: Vector2) -> Vector2:
	var limit: Vector2=(world-view).max(Vector2.ZERO)
	return at.clamp((player-view*SAFE_MAX).clamp(Vector2.ZERO,limit),(player-view*SAFE_MIN).clamp(Vector2.ZERO,limit))

func tick(dt: float,player: Vector2,velocity: Vector2,intent: Vector2,facing: float,view: Vector2,world: Vector2,ground: float,body_height: float,hover_speed: float,dashing: bool) -> Vector2:
	var motion: Vector2=(velocity/maxf(1.0,hover_speed)).limit_length(1.0)
	var moving: Vector2=motion if dashing else motion*0.72+intent.limit_length(1.0)*0.28
	var target_bias:=Vector2(moving.x*0.15,moving.y*0.18)
	if absf(moving.x)<0.08: target_bias.x=facing*0.055
	if absf(moving.y)<0.05: target_bias.y=0.0
	bias=bias.lerp(target_bias,1.0-exp(-dt*(9.0 if dashing else 5.5)))
	var target: Vector2=player-view*(Vector2(0.5,0.5)-bias)
	var clearance: float=ground-player.y
	# Near a real surface, reserve the selected 40% under it. In free
	# flight, release the ground reference so we can see the travel lane.
	var floor_mix: float=(1.0-smoothstep(body_height*0.65,view.y*0.45,clearance))*(1.0-smoothstep(0.08,0.55,absf(moving.y)))
	if clearance>=0.0: target.y=lerpf(target.y,ground-view.y*REST_GROUND,floor_mix)
	target=fit(target,player,view,world)
	if not initialized:
		origin=target
		initialized=true
		return origin
	var error: Vector2=target-origin
	var dead: Vector2=view*DEAD_ZONE
	# Ground alignment converges exactly when resting next to a surface.
	if floor_mix>0.98: dead.y=0.0
	var excess:=Vector2(signf(error.x)*maxf(0.0,absf(error.x)-dead.x),signf(error.y)*maxf(0.0,absf(error.y)-dead.y))
	origin=fit(origin+excess*(1.0-exp(-dt*(13.0 if dashing else 8.0))),player,view,world)
	return origin
