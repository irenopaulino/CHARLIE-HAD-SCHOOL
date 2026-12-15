extends RefCounted
# Port of the approved charlie_dash_inclinacao.py / charlie_dash_vento.py /
# charlie_dash_superman.py / charlie_rig_quadril_corrigido.py pose geometry.
# Evaluate Bezier controls, not cropped limb textures or stretched sprites.
const GEO = preload("res://scripts/runtime/charlie_vector_geometry.gd")
const ART_SCALE: float = 0.055
const ANCHOR := Vector2(242.272727,443.636364)
const VIEW_ORIGIN := Vector2(-350,-120)
const VIEW_SIZE := Vector2(1200,1160)
const HEAD_PIVOT := Vector2(228,373)
const BODY_PIVOT := Vector2(227,510)
const SHOULDER := Vector2(221,439)
const ELBOW := Vector2(220,545)
const HIP := Vector2(227,589)
const KNEE := Vector2(226,650)
const ANKLE := Vector2(219,755)
const EYE := Vector2(315,280)
const INK := "#261c18"
const CLOSED := "M 203,483 C 212,480 229,481 238,484 C 237,514 236,541 242,569 L 248,591 C 254,597 258,603 258,611 Q 257,617 251,615 L 246,610 C 250,616 251,620 247,623 Q 243,626 240,622 Q 236,628 231,624 Q 225,628 222,622 Q 217,625 215,619 C 215,614 213,610 216,607 C 216,599 211,592 209,584 C 204,563 203,543 202,524 Z"
const TINTS := {"#ffd1a1":"#d99a79","#e9a17b":"#b87962","#e7a17c":"#bf8068","#efb550":"#d29a47","#f8c76a":"#e4ad59","#344d80":"#2c406b","#f33439":"#c92d34","#ffe09a":"#e1be7d"}
const PHASES: int = 16
const BLENDS: int = 6
const CACHE_LIMIT: int = 128
const WIND_STEPS: int = 3
var neutral_bounds := Rect2(-12.0, -21.8, 25.0, 44.0)
var neutral_measured: bool = false
var wind_amount: float = 0.0
var descent_amount: float=0.0
var current_hand:=Vector2(9,5)
var pupil_offset:=Vector2.ZERO
var pair_regex := RegEx.new()
var parsed: Dictionary = {}
var cache: Dictionary = {}
var cache_order: Array[String] = []
var amount: float = 0.0
var last_clock: float = -1.0
var heading := Vector2.RIGHT
var mirror: float = 1.0
var angle: float = 0.0
var current_texture: Texture2D
var current_eye := Vector2(4,-9)

func _init() -> void:
	pair_regex.compile("(-?\\d+(?:\\.\\d+)?),(-?\\d+(?:\\.\\d+)?)")

static func R(v: Vector2, center: Vector2, degrees: float) -> Vector2:
	return center + (v-center).rotated(deg_to_rad(degrees))

static func smooth_unit(x: float) -> float:
	x = clampf(x,0.0,1.0)
	return x*x*(3.0-2.0*x)

static func art_rect() -> Rect2:
	return Rect2((VIEW_ORIGIN-ANCHOR)*ART_SCALE,VIEW_SIZE*ART_SCALE)

static func direction_mirror(d: Vector2, previous: float) -> float:
	return signf(d.x) if absf(d.x) > 0.001 else (-1.0 if previous < 0.0 else 1.0)

# In the approved right-facing pose the torso rotates +82 degrees. After
# reflection, its forward axis is -8 degrees (right) or -172 degrees (left).
static func direction_rotation(d: Vector2, side: float) -> float:
	var base: float = -deg_to_rad(8.0) if side > 0.0 else PI+deg_to_rad(8.0)
	return wrapf(d.angle()-base,-PI,PI)

func path_points(d: String) -> Array:
	if parsed.has(d):
		return parsed[d]
	var out: Array = []
	var last: int = 0
	for m in pair_regex.search_all(d):
		out.append(d.substr(last,m.get_start()-last))
		out.append(Vector2(float(m.get_string(1)),float(m.get_string(2))))
		last=m.get_end()
	out.append(d.substr(last))
	# Cache only source paths (including a few variants of finger creases).
	if parsed.size() < 256:
		parsed[d]=out
	return out

func map_path(d: String, fn: Callable) -> String:
	var parts := PackedStringArray()
	for token in path_points(d):
		if token is Vector2:
			var v: Vector2 = fn.call(token)
			parts.append("%.3f,%.3f" % [v.x,v.y])
		else:
			parts.append(str(token))
	return "".join(parts)

func make_path(d: String, fill: String, ink: bool, far: bool=false, tf: String="") -> String:
	if far:
		fill = TINTS.get(fill,fill)
		if fill == "#2c406b":
			fill = "#293b60"
	var stroke: String = INK if ink else "none"
	return '<path d="%s" fill="%s" stroke="%s" stroke-width="4" stroke-linecap="round" stroke-linejoin="round" transform="%s"/>' % [d,fill,stroke,tf]

func group_paths(name: String, fn: Callable=Callable(), tf: String="", far: bool=false) -> String:
	var result := PackedStringArray()
	for path in GEO.GROUPS[name]:
		var d: String = path[0]
		if fn.is_valid():
			d = map_path(d,fn)
		result.append(make_path(d,path[1],path[2],far,tf))
	return "".join(result)

func rot(a: float, v: Vector2) -> String:
	return "rotate(%.4f %.3f %.3f)" % [a,v.x,v.y]

func arm(sa: float, ea: float, p: float, far: bool) -> String:
	var offset := Vector2(10,-2) if far else Vector2.ZERO
	var bend: Callable = func(v: Vector2) -> Vector2:
		return R(R(v,ELBOW,ea*smooth_unit((v.y-ELBOW.y+12.0)/24.0)),SHOULDER,sa)+offset
	var arr: Array = GEO.GROUPS["arm"]
	var closed_tokens: Array = path_points(CLOSED)
	var tokens: Array = path_points(arr[0][0])
	var hand := PackedStringArray()
	for i in range(tokens.size()):
		if tokens[i] is Vector2:
			var v: Vector2 = tokens[i]
			var c: Vector2 = closed_tokens[i]
			v = bend.call(v.lerp(c,p))
			hand.append("%.3f,%.3f" % [v.x,v.y])
		else:
			hand.append(str(tokens[i]))
	var result: String = make_path("".join(hand),arr[0][1],true,far)
	var fingers: String = "M 224,%.3f Q 225,%.3f 222,%.3f M 234,%.3f Q 235,%.3f 231,%.3f M 243,%.3f Q 244,%.3f 240,%.3f" % [624.0-10.0*p,633.0-15.0*p,640.0-18.0*p,625.0-10.0*p,634.0-15.0*p,642.0-18.0*p,623.0-10.0*p,632.0-15.0*p,638.0-16.0*p]
	result += make_path(map_path(fingers,bend),"none",true,far)
	result += group_paths("sleeve",Callable(),"translate(%.3f %.3f) " % [offset.x,offset.y]+rot(sa,SHOULDER),far)
	return result

func leg(ha: float, ka: float, ba: float, p: float, far: bool) -> String:
	var offset := Vector2(8,-3) if far else Vector2.ZERO
	var shin: Callable = func(v: Vector2) -> Vector2:
		return R(R(v,KNEE,ka*smooth_unit((v.y-639.0)/24.0)),HIP,ha)+offset
	var cloth: Callable = func(v: Vector2) -> Vector2:
		var w: float = smooth_unit((v.y-585.0)/38.0)
		return R(v,HIP,ha*w)+offset*w
	var boot_tf: String = "translate(%.3f %.3f) " % [offset.x,offset.y]+rot(ha,HIP)+" "+rot(ka,KNEE)+" "+rot(ba-27.0*p,ANKLE)+" translate(0 %.3f)" % (-5.0*p)
	return group_paths("leg_near",shin,"",far)+group_paths("boot",Callable(),boot_tf,far)+group_paths("shorts",cloth,"",far)

func scarf(name: String,t: float,p: float,wind: float = 0.0) -> String:
	var far: bool = name == "scarf_far"
	var warp: Callable = func(v: Vector2) -> Vector2:
		var w: float = clampf((174.0-v.x)/145.0,0.0,1.0)
		return v+Vector2(0,(18.0+22.0*wind)*pow(w,1.7)*sin(TAU*t*(1.0 if wind < 0.5 else 2.0)-v.x/48.0))
	var idle_angle: float = (12.0 if far else 35.0)*wind + (5.0+6.0*wind)*sin(t*TAU*2.0+(0.0 if far else 1.7))
	var dash_angle: float = (-72.0 if far else -68.0)+4.0*sin(t*TAU*5.0+(0.0 if far else 1.7))
	var a: float = lerpf(idle_angle,dash_angle,p)
	return group_paths(name,warp,rot(a,Vector2(174,404)))

func head(t: float,p: float,wind: float = 0.0,descent: float=0.0,gaze: float=0.0) -> String:
	var tf: String = "translate(%.3f %.3f) " % [12.0*p,30.0*p]+rot(-74.0*p+(1.0-p)*(2.0*sin(TAU*t)+18.0*descent+8.0*gaze),HEAD_PIVOT)
	var result: String = ""
	for name in ["hair_back","face","expression","hair","hat_crown","hat_band","hat_fur","hat_flap","hat_lining"]:
		if name == "hat_flap":
			var idle_flap: float = 9.0 + 65.0*wind + (7.0+10.0*wind)*sin(t*TAU*2.0+1.0)
			var theta: float = deg_to_rad(lerpf(idle_flap,105.0+7.0*sin(t*TAU*5.0+1.0),p))
			var warp: Callable = func(v: Vector2) -> Vector2:
				var s: float = v.y-351.0
				if s <= 0.0 or absf(theta)<0.000001:
					return v
				var k: float = theta/40.0
				var a: float = k*minf(s,40.0)
				var x: float = 190.0+(cos(a)-1.0)/k
				var y: float = 351.0+sin(a)/k
				if s>40.0:
					x-=sin(a)*(s-40.0)
					y+=cos(a)*(s-40.0)
				return Vector2(x+(v.x-190.0)*cos(a),y+(v.x-190.0)*sin(a))
			result+=group_paths(name,warp,tf)
		else:
			result+=group_paths(name,Callable(),tf)
	return result

func svg_pose(t: float,p: float,mode: int,wind: float = 0.0,descent: float=0.0,gaze: float=0.0) -> String:
	var a: float = TAU*t
	var sa: float = -3.0+7.0*sin(a)-13.0*wind
	var ea: float = -11.0-9.0*sin(a-0.5)-9.0*wind
	var sf: float = 4.0+5.0*sin(a+1.2)-9.0*wind
	var ef: float = -9.0-6.0*sin(a+0.8)
	var ha: float = -5.0-6.0*sin(a)-7.0*wind
	var ka: float = 12.0+8.0*sin(a-0.5)+5.0*wind
	var ba: float = 19.0+3.0*sin(a)
	var hf: float = 3.0+3.0*sin(a+0.6)
	var kf: float = 17.0+5.0*sin(a+1.0)
	var bf: float = 18.0+3.0*sin(a+1.0)
	# Retain separate non-dash power poses; these are not new mechanics.
	if mode == 1:
		sa=17.0; ea=-20.0; sf=-12.0; ef=-17.0
	elif mode == 2:
		sa=-37.0; ea=-24.0; sf=32.0; ef=-30.0
	elif mode == 3:
		sa=-40.0; ea=-35.0; sf=-25.0; ef=-30.0
	if mode==0:
		sa=lerpf(sa,25.0,descent); ea=lerpf(ea,-22.0,descent)
		sf=lerpf(sf,-24.0,descent); ef=lerpf(ef,-16.0,descent)
	ha=lerpf(ha,-67.0,descent); ka=lerpf(ka,105.0,descent); ba=lerpf(ba,-24.0,descent)
	hf=lerpf(hf,-54.0,descent); kf=lerpf(kf,99.0,descent); bf=lerpf(bf,-19.0,descent)
	sa=lerpf(sa,-165.0,p); ea=lerpf(ea,-7.0,p)
	sf=lerpf(sf,28.0,p); ef=lerpf(ef,-100.0,p)
	ha=lerpf(ha,-1.0,p); ka=lerpf(ka,2.0,p); ba=lerpf(ba,61.0,p)
	hf=lerpf(hf,6.0,p); kf=lerpf(kf,7.0,p); bf=lerpf(bf,57.0,p)
	var tails: String = scarf("scarf_far",t,p,wind)+scarf("scarf_near",t,p,wind)
	var body: String = ""
	if p<=0.35:
		body+=tails
	body+=arm(sf,ef,p,true)+leg(hf,kf,bf,p,true)+leg(ha,ka,ba,p,false)
	body+=group_paths("shirt")+arm(sa,ea,p,false)
	if p>0.35:
		body+=tails
	var neck_tf: String = "translate(%.3f 0) translate(228 373) scale(1 %.4f) translate(-228 -373)" % [5.0*p,1.0-0.32*p]
	body+=group_paths("neck",Callable(),neck_tf)+group_paths("scarf_collar")+head(t,p,wind,descent,gaze)
	return '<svg xmlns="http://www.w3.org/2000/svg" width="1200" height="1160" viewBox="-350 -120 1200 1160"><g transform="%s">%s</g></svg>' % [rot(82.0*p,BODY_PIVOT),body]

func texture_for(t: float,p: float,mode: int,wind: float = 0.0,descent: float=0.0,gaze: float=0.0) -> Texture2D:
	var pi: int = clampi(roundi(p*float(BLENDS)),0,BLENDS)
	var ti: int = posmod(roundi(t*float(PHASES)),PHASES)
	# During a complete dash the approved silhouette is independent of power mode.
	var wi: int = clampi(roundi(wind*WIND_STEPS),0,WIND_STEPS)
	var di: int=clampi(roundi(descent*3.0),0,3)
	var gi: int=clampi(roundi(gaze),-1,1)
	if pi==BLENDS:
		mode=0
		wi=0
		di=0
		gi=0
	var key: String = "%d:%d:%d:%d:%d:%d" % [pi,ti,mode,wi,di,gi]
	if cache.has(key):
		return cache[key]
	var image := Image.new()
	var err: Error = image.load_svg_from_string(svg_pose(float(ti)/float(PHASES),float(pi)/float(BLENDS),mode,float(wi)/float(WIND_STEPS),float(di)/3.0,float(gi)),0.32)
	if err != OK or image.is_empty():
		push_error("Charlie procedural vector rasterization failed: %s" % str(err))
		return null
	if pi==0 and ti==0 and mode==0 and wi==0 and di==0 and gi==0:
		var used: Rect2i = image.get_used_rect()
		if used.size.y > 0:
			var scale: Vector2 = VIEW_SIZE * ART_SCALE / Vector2(image.get_size())
			neutral_bounds = Rect2(art_rect().position + Vector2(used.position)*scale, Vector2(used.size)*scale)
			neutral_measured = true
	var tex := ImageTexture.create_from_image(image)
	cache[key]=tex
	cache_order.append(key)
	if cache_order.size()>CACHE_LIMIT:
		cache.erase(cache_order.pop_front())
	return tex

func standing_bounds() -> Rect2:
	if not neutral_measured: texture_for(0.0,0.0,0,0.0)
	return neutral_bounds

func prepare(clock: float,dashing: bool,direction: Vector2,previous_facing: float,ordinary_angle: float,powered: bool,electric: bool,grabbing: bool,air_speed: float = 0.0,descend: float=0.0,gaze_direction: Vector2=Vector2.ZERO) -> void:
	var dt: float = clampf(clock-last_clock,0.0,0.1) if last_clock>=0.0 and clock>=last_clock else 0.0
	if last_clock<0.0 or clock<last_clock:
		amount=0.0
		wind_amount=0.0
		descent_amount=0.0
	last_clock=clock
	wind_amount=move_toward(wind_amount,clampf(air_speed/360.0,0.0,1.0),maxf(dt,1.0/60.0)*5.0)
	descent_amount=move_toward(descent_amount,0.0 if dashing else clampf(descend,0.0,1.0),dt*8.0)
	# Full pose, exact heading on first frame.
	if dashing:
		amount=1.0
		descent_amount=0.0
		if direction.length_squared()>0.0001:
			heading=direction.normalized()
		mirror=direction_mirror(heading,previous_facing)
	else:
		amount=0.0
		# Flight must mirror immediately, including the first frame after a dash.
		mirror=-1.0 if previous_facing<0.0 else 1.0
		if direction.length_squared()>0.0001:
			heading=direction.normalized()
	var p: float = float(roundi(amount*float(BLENDS)))/float(BLENDS)
	angle=lerp_angle(ordinary_angle,direction_rotation(heading,mirror),p)
	var mode: int = 3 if grabbing else (2 if electric else (1 if powered else 0))
	var t: float = fposmod(clock/1.72,1.0)
	var gaze: float=roundf(clampf(gaze_direction.y,-1.0,1.0)) if powered and not dashing else 0.0
	current_texture=texture_for(t,p,mode,wind_amount,descent_amount,gaze)
	# Match the eye to the same sampled geometry used to rasterize the body.
	var sampled: float = float(posmod(roundi(t*PHASES),PHASES))/float(PHASES)
	var sampled_descent: float=float(roundi(descent_amount*3.0))/3.0
	var eye: Vector2 = R(R(EYE,HEAD_PIVOT,-74.0*p+(1.0-p)*(2.0*sin(TAU*sampled)+18.0*sampled_descent+8.0*gaze))+Vector2(12.0*p,30.0*p),BODY_PIVOT,82.0*p)
	current_eye=(eye-ANCHOR)*ART_SCALE
	pupil_offset=gaze_direction.rotated(-angle)*Vector2(mirror,1.0)*0.65 if powered else Vector2.ZERO
	current_eye+=pupil_offset
	# Palm uses the same near-arm articulation as the rendered pose.
	var w: float=float(roundi(wind_amount*WIND_STEPS))/float(WIND_STEPS)
	var sa: float=-3.0+7.0*sin(TAU*sampled)-13.0*w
	var ea: float=-11.0-9.0*sin(TAU*sampled-0.5)-9.0*w
	match mode:
		1: sa=17.0; ea=-20.0
		2: sa=-37.0; ea=-24.0
		3: sa=-40.0; ea=-35.0
		_: sa=lerpf(sa,25.0,sampled_descent); ea=lerpf(ea,-22.0,sampled_descent)
	var palm: Vector2=Vector2(234,629).lerp(Vector2(234,615),p)
	palm=R(R(palm,ELBOW,lerpf(ea,-7.0,p)),SHOULDER,lerpf(sa,-165.0,p))
	current_hand=(R(palm,BODY_PIVOT,82.0*p)-ANCHOR)*ART_SCALE

func draw_prepared(canvas: CanvasItem,powered: bool,tint: Color=Color.WHITE) -> void:
	if current_texture!=null:
		canvas.draw_texture_rect(current_texture,art_rect(),false,tint)
		if powered:
			canvas.draw_circle(current_eye,1.15,Color(1,0.15,0.13,0.40))
			canvas.draw_circle(current_eye,0.62,Color("ff4b35"))
			canvas.draw_circle(current_eye,0.23,Color("fff1cf"))

func draw_echo(canvas: CanvasItem,tint: Color) -> void:
	var tex: Texture2D = texture_for(0.0,1.0,0)
	if tex!=null:
		canvas.draw_texture_rect(tex,art_rect(),false,tint)
