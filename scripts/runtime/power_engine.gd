extends Node2D
# Production engine: input, motion, collision, powers and feedback only.
# No authored level, debug spawn command or automatic wave progression.

const Alvo = preload("res://scripts/alvo.gd")
const SIZE = Vector2(3000, 1180)
const FLOOR = 1100.0
var world_size: Vector2 = SIZE
var world_floor: float = FLOOR
const PLAYER_R = 15.0
const RED = Color("ff514d")
const BLUE = Color("86dfff")
const GOLD = Color("ffc079")
@export var hover_speed: float = 450.0
@export var meteor_speed: float = 1800.0
@export var acceleration: float = 7200.0
@export var braking: float = 5200.0
@export var laser_dps: float = 450.0
@export var lightning_dps: float = 180.0
@export var auto_waves: bool = false # legacy fixture compatibility; engine never spawns waves
@export var segmented_dash: bool = false
@export var instant_dash: bool = false
@export_range(4500.0, 18000.0, 4500.0) var instant_dash_speed: float = 4500.0
@export_range(1.0, 20.0) var laser_turn_rate: float = 8.0
@export_range(0.1, 1.0) var laser_move_ratio: float = 0.75

@export_group("Game feel")
@export_range(0.0, 1.0) var impact_pause_scale: float = 1.0
@export_range(0.0, 1.0) var camera_fx_scale: float = 1.0
@export var continuous_audio: bool = true
@export var mobile_haptics: bool = false
const MAX_WRECKS: int = 24
const MAX_RINGS: int = 64
const WRECK_LIFETIME: float = 6.0

var pos: Vector2 = Vector2(250, 820)
var vel: Vector2 = Vector2.ZERO
var aim: Vector2 = Vector2.RIGHT
var facing: float = 1.0
var cam: Vector2 = Vector2.ZERO
var shake: float = 0.0
var shake_offset: Vector2 = Vector2.ZERO
var time: float = 0.0
var camera_kick: Vector2 = Vector2.ZERO
var camera_lead: Vector2 = Vector2.ZERO
var visual_angle: float = 0.0
var fast_flight: bool = false
var last_haptic: float = -10.0
var next_laser_fx: float = 0.0
var next_electric_fx: float = 0.0
var laser_contacts: Array[Vector2] = []
var wrecks: Array[Dictionary] = []
var power_loops: Array[AudioStreamPlayer] = []
var boost: bool = false
var laser: bool = false
var lightning: bool = false
var charge: float = 0.0
var kills: int = 0
var wave: int = 0
var wave_wait: float = -1.0
var enemies: Array = []
var walls: Array[Dictionary] = []
var debris: Array[Dictionary] = []
var bullets: Array[Dictionary] = []
var rings: Array[Dictionary] = []
var trail: Array[Vector2] = []
# Visual-only dash events; no collision, gameplay timers or shared RNG.
const DASH_FX_LIMIT: int = 20
const DASH_GHOST_LIMIT: int = 12
var dash_fx: Array[Dictionary] = []
var dash_ghosts: Array[Dictionary] = []
var dash_fx_clock: float = 0.0
var dash_fx_recoil: Vector2 = Vector2.ZERO
var dash_fx_energy: float = 0.0
var arcs: Array[Vector2] = []
var beam_end: Vector2 = Vector2.ZERO
var held = null
var held_wall: int = -1
var sf = preload("res://scripts/superforca.gd").new()
var touch_origins: Dictionary = {}
var touch_positions: Dictionary = {}
var left_id: int = -1
var right_id: int = -1
var laser_id: int = -1
var lightning_id: int = -1
# Electric input owns its own root direction; never writes movement or laser aim.
var electric_aim: Vector2 = Vector2.RIGHT
var electric_manual: bool = false
var electric_anchor: Vector2 = Vector2.RIGHT
var electric_mouse: bool = false
var electric_primary = null
var electric_chain: Array = []
var electric_was_active: bool = false
const ELECTRIC_RANGE: float = 700.0
const ELECTRIC_JUMP: float = 235.0
const ELECTRIC_MAX_TARGETS: int = 4
const ELECTRIC_FALLOFF: float = 0.72
const ELECTRIC_CONE_DOT: float = 0.55
const ELECTRIC_STUN: float = 0.12
const ELECTRIC_BOSS_BUDGET: float = 0.35
const ELECTRIC_BOSS_RECOVERY: float = 1.1
var touch_mode: bool = false
const PRESENTATION_REF := Vector2(1152, 648)
const PRESENTATION_PATH := "user://presentation.cfg"
const PRESENTATION_ZOOMS := [0.9, 1.0, 1.1]
var presentation_camera: int = 1
var presentation_camera_chosen: bool = false
# Three fixed positions per hand, no independent spacing.
var presentation_hands: Array[int] = [1, 1]
var presentation_saved_hands: Array[int] = [1, 1]
var presentation_saved_camera: int = 1
var presentation_saved_camera_chosen: bool = false
const PRESENTATION_HAND_OFFSETS := [Vector2(64, 0), Vector2.ZERO, Vector2(0, -64)]
var presentation_zoom: float = 1.0
const presentation_controls: float = 1.0
const presentation_opacity: float = 1.0
const presentation_shake: float = 1.0
var presentation_open: bool = false
var presentation_laser_tab: bool = false
var presentation_saved_laser: Array = []
var laser_deadzone: float = 6.0
var laser_sweep_distance: float = 14.0
var laser_sweep_ms: float = 350.0
var laser_assist: bool = true
var laser_acquire_deg: float = 16.0
var laser_manual_anchor: Vector2 = Vector2.RIGHT
var laser_mouse_flick: Vector2 = Vector2.ZERO
var presentation_pointer: int = -1
var presentation_mouse: bool = false
var presentation_pressed_choice: int = -1
var presentation_auto_touch: bool = false
var previous_boost: bool = false
var segment_direction: Vector2 = Vector2.ZERO
var segment_charge: float = 0.0
var segment_wait: bool = false
var hover_input: Vector2 = Vector2.ZERO
var dash_travel_protected: bool = false
var dash_option_touches: Dictionary = {}
var dash_option_mouse: bool = false
var instant_option_mouse: bool = false
var instant_speed_mouse: int = 0
var last_instant_turn: float = -10.0
var laser_aim: Vector2 = Vector2.RIGHT
var laser_lock = null
var laser_gesture_age: float = 0.0
var laser_gesture_started: int = 0
var laser_swipe_direction: Vector2 = Vector2.ZERO
var laser_manual_left: float = 0.0
var laser_pressure_fx: Array[Dictionary] = []
var laser_mouse_gesture: bool = false
var laser_mouse_origin: Vector2 = Vector2.ZERO
var laser_fx_strength: float = 0.0
var laser_fx_direction: Vector2 = Vector2.RIGHT
var laser_bolts: Array[Dictionary] = []
var laser_pending: Array[Dictionary] = []
const LASER_RANGE: float = 1100.0
const LASER_SWEEP_TIME: float = 0.32
const LASER_SWEEP_DISTANCE: float = 20.0
const LASER_ROOT_DEADZONE: float = 8.0
const LASER_LOCK_SETTLE: float = 0.07
const LASER_LOCK_ACQUIRE: float = 16.0
const LASER_LOCK_RELEASE: float = 30.0
const LASER_BOLT_SPEED: float = 4200.0
const LASER_BOLT_DAMAGE: float = 36.0
var laser_block_time: float = 0.0
var laser_block_distance: float = 0.0
var prev_e: bool = false
var prev_r: bool = false
var prev_n: bool = false
var fullscreen_touch_id: int = -1
var fullscreen_hint: String = ""
var fullscreen_hint_until: int = 0
var fullscreen_requested_at: int = -1
var fullscreen_expected: bool = false
var audio: Array[AudioStreamPlayer] = []
# The dummy audio backend does not reliably release active WAV playback on headless exit.
var audio_output_enabled: bool = true
var impact_sound = preload("res://audio/impact.wav")
var dash_sound = preload("res://audio/dash.wav")
var zap_sound = preload("res://audio/zap.wav")
var last_zap: float = -10.0
var last_impact: float = -10.0

# Experimental cinematic special. OFF preserves the original input and simulation.
@export var super_dash_enabled: bool = false
const SD_SPEED: float = 4500.0
const SD_DAMAGE: float = 405.0
const SD_RANGE: float = 1150.0
const SD_MAX: int = 10
const SD_DURATION: float = 3.0
const SD_TIP_SPEED: float = 850.0 # logical screen units per real second
const SD_STICK_DEADZONE: float = 0.12
const SD_AIM_MIN_RADIUS: float = 32.0
const SD_DRAG_GAIN: float = 6.0 # virtual mouse units per logical touch unit
# Spatial anti-jitter in finger coordinates, never time smoothing.
const SD_DRAG_CURVE_EVIDENCE: float = 5.5
const SD_DRAG_AXIS_ADAPT: float = 0.55
const SD_DRAG_REVERSE: float = 2.5
const SD_DRAG_REST: float = 2.0
const SD_DRAG_MICRO: float = 0.65
const SD_DRAG_FAST: float = 4.0
const SD_DRAG_TURN_DOT: float = 0.60
# Purely cosmetic anticipation frames, in real seconds and logical screen units.
const SD_GHOST_SPACING: float = 24.0
const SD_GHOST_LIFE: float = 0.38
const SD_GHOST_MAX: int = 9
var sd_state: int = 0 # idle, dive, plan, execute, charge, launch beat
var sd_charge_time: float = 0.0
var sd_swipe_ready: bool = false
var sd_tip_world: Vector2 = Vector2.ZERO
# Ordinary flight contacts only; never shared with the Super Dash planner.
var surface_contacts: Dictionary = {}
var sd_drag_axis: Vector2 = Vector2.ZERO
var sd_drag_residual: Vector2 = Vector2.ZERO
var sd_drag_last_side: float = 0.0
var sd_drag_turn_evidence: float = 0.0
# Only the unconfirmed freehand stroke; confirmed route is sd_targets.
var sd_stroke: PackedVector2Array = PackedVector2Array()
var sd_ghost_frames: Array[Dictionary] = []
var sd_ghost_angle: float = 0.0
var sd_ghost_clock: float = 0.0
var sd_ghost_carry: float = 0.0
var sd_fx_clock: float = 0.0
var sd_shake: float = 0.0
var sd_kick: Vector2 = Vector2.ZERO
var sd_crater: Vector2 = Vector2.ZERO
var sd_crater_left: float = 0.0
var sd_charge_pulse: float = 0.0
var sd_armed: int = -1
var sd_pointer: int = -1
var sd_arm_origin: Vector2 = Vector2.ZERO
var sd_last_touch: Vector2 = Vector2.ZERO
var sd_mouse_block: bool = false
var sd_ui: Dictionary = {}
var sd_pool: Array = []
var sd_targets: Array = []
var sd_index: int = 0
var sd_hits: int = 0
var sd_deadline: int = 0
var sd_plan_left: float = 0.0
var sd_run_left: float = 0.0
var sd_zoom: float = 1.0
var sd_origin: Vector2 = Vector2.ZERO
var sd_mix: float = 0.0
var sd_flash: float = 0.0
var sd_message: String = ""
var sd_message_left: float = 0.0
var sd_audio: Array[AudioStreamPlayer] = []
var sd_voice: int = 0

func _ready() -> void:
	sf.game = self
	audio_output_enabled = DisplayServer.get_name() != "headless"
	for i in range(6):
		var p := AudioStreamPlayer.new()
		add_child(p)
		audio.append(p)
	setup_power_audio()
	presentation_auto_touch = OS.has_feature("mobile") or DisplayServer.is_touchscreen_available()
	presentation_load()
	presentation_apply()
	reset()

func reset() -> void:
	sd_cancel()
	sd_mix = 0.0
	sd_flash = 0.0
	sd_shake = 0.0
	sd_kick = Vector2.ZERO
	sd_crater_left = 0.0
	sd_message_left = 0.0
	pos = Vector2(250, 820)
	vel = Vector2.ZERO
	aim = Vector2.RIGHT
	facing = 1.0
	cam = Vector2.ZERO
	kills = 0
	wave = 0
	wave_wait = -1.0
	held = null
	held_wall = -1
	boost = false
	previous_boost = false
	reset_combat_transients()
	laser = false
	lightning = false
	camera_kick = Vector2.ZERO
	camera_lead = Vector2.ZERO
	visual_angle = 0.0
	fast_flight = false
	shake = 0.0
	shake_offset = Vector2.ZERO
	last_haptic = -10.0
	last_impact = -10.0
	last_zap = -10.0
	next_laser_fx = 0.0
	next_electric_fx = 0.0
	laser_contacts.clear()
	wrecks.clear()
	for p in power_loops:
		p.stop()
	enemies.clear()
	walls.clear()
	debris.clear()
	bullets.clear()
	rings.clear()
	trail.clear()
	arcs.clear()

func add_wall(r: Rect2, material: int, movable: bool = false) -> void:
	var health: Array[float] = [65.0, 130.0, 235.0]
	walls.append({"rect": r, "hp": health[material], "max": health[material], "material": material, "alive": true, "movable": movable, "vel": Vector2.ZERO, "flying": false, "heat": 0.0, "heat_pos": r.get_center(), "fixed": false})

func sound(stream: AudioStreamWAV, volume: float = -12.0, pitch: float = 1.0) -> void:
	if not audio_output_enabled: return
	for p in audio:
		if not p.playing:
			p.stream = stream
			p.volume_db = volume
			p.pitch_scale = pitch
			p.play()
			return

# Three low-volume seamless synthesized layers. Existing one-shots stay separate.
func setup_power_audio() -> void:
	for kind in range(3):
		var stream := AudioStreamWAV.new()
		var samples: int = 22050
		var data := PackedByteArray()
		data.resize(samples * 2)
		for i in range(samples):
			var t: float = float(i) / samples
			var sample: float = 0.0
			match kind:
				0: sample = sin(TAU * 52.0 * t) * 0.6 + sin(TAU * 83.0 * t) * 0.22 + sin(TAU * 137.0 * t) * 0.1
				1: sample = sin(TAU * 160.0 * t) * 0.45 + sin(TAU * 320.0 * t) * 0.18 + sin(TAU * 641.0 * t) * 0.09
				2: sample = (sin(TAU * 97.0 * t) * 0.4 + sin(TAU * 291.0 * t) * 0.18 + sin(TAU * 733.0 * t) * 0.12) * (0.72 + 0.28 * sin(TAU * 14.0 * t))
			data.encode_s16(i * 2, int(clampf(sample, -1.0, 1.0) * 22000.0))
		stream.format = AudioStreamWAV.FORMAT_16_BITS
		stream.mix_rate = samples
		stream.data = data
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = samples
		var p := AudioStreamPlayer.new()
		p.stream = stream
		p.volume_db = -60.0
		add_child(p)
		power_loops.append(p)

func power_audio_duck() -> float:
	return 0.0

func update_power_audio(dt: float) -> void:
	if not audio_output_enabled: return
	var speed_ratio: float = clampf(vel.length() / active_dash_speed(), 0.0, 1.0)
	var moving_boost: bool = boost and (sd_state != 0 or surface_contacts.is_empty() or vel.length() > 2.0)
	var levels: Array[float] = [-34.0 + speed_ratio * 12.0 if moving_boost else -60.0, -25.0 if laser else -60.0, -28.0 if lightning else -60.0]
	for i in range(power_loops.size()):
		var p: AudioStreamPlayer = power_loops[i]
		if i == 0 and instant_dash and not moving_boost:
			p.stop()
			p.volume_db = -60.0
			continue
		var target: float = maxf(-60.0,levels[i]-power_audio_duck()) if continuous_audio else -60.0
		if target > -59.0 and not p.playing:
			p.volume_db = -60.0
			p.play()
		p.volume_db = move_toward(p.volume_db, target, dt * 300.0)
		if target <= -59.0 and p.volume_db <= -58.0 and p.playing:
			p.stop()

func haptic(power: float) -> void:
	if not mobile_haptics or not touch_mode or not OS.has_feature("mobile"): return
	if power < 0.45 or time - last_haptic < 0.15: return
	Input.vibrate_handheld(int(12.0 + 24.0 * power), clampf(power * 0.7, 0.0, 1.0))
	last_haptic = time

func presentation_apply() -> void:
	touch_mode = presentation_auto_touch
	if not presentation_camera_chosen: presentation_camera = 2 if touch_mode else 1
	presentation_zoom = PRESENTATION_ZOOMS[presentation_camera]

func presentation_load() -> void:
	if DisplayServer.get_name() == "headless": return
	var cfg := ConfigFile.new()
	if cfg.load(PRESENTATION_PATH) != OK: return
	presentation_camera_chosen = cfg.has_section_key("presets", "camera")
	presentation_camera = clampi(int(cfg.get_value("presets", "camera", 1)), 0, 2)
	for hand in range(2):
		var inward: int = int(cfg.get_value("presets", "shift_%d" % (hand * 2), 0))
		var upward: int = int(cfg.get_value("presets", "shift_%d" % (hand * 2 + 1), 0))
		var migrated: int = 2 if upward > inward else (0 if inward > 0 else 1)
		presentation_hands[hand] = clampi(int(cfg.get_value("presets", "hand_%d" % hand, migrated)), 0, 2)
	laser_deadzone = clampf(float(cfg.get_value("laser", "deadzone", 6.0)), 2.0, 20.0)
	laser_sweep_distance = clampf(float(cfg.get_value("laser", "distance", 14.0)), 8.0, 50.0)
	laser_sweep_ms = clampf(float(cfg.get_value("laser", "duration_ms", 350.0)), 100.0, 600.0)
	laser_acquire_deg = clampf(float(cfg.get_value("laser", "acquire_deg", 16.0)), 3.0, 35.0)
	laser_assist = bool(cfg.get_value("laser", "assist", true))

func presentation_save() -> void:
	if DisplayServer.get_name() == "headless": return
	var cfg := ConfigFile.new()
	cfg.set_value("presets", "camera", presentation_camera)
	for hand in range(2):
		cfg.set_value("presets", "hand_%d" % hand, presentation_hands[hand])
	cfg.set_value("laser", "deadzone", laser_deadzone)
	cfg.set_value("laser", "distance", laser_sweep_distance)
	cfg.set_value("laser", "duration_ms", laser_sweep_ms)
	cfg.set_value("laser", "acquire_deg", laser_acquire_deg)
	cfg.set_value("laser", "assist", laser_assist)
	cfg.save(PRESENTATION_PATH)

func presentation_button() -> Rect2:
	return Rect2(Vector2(screen_size().x * 0.5 - 75.0, 12.0), Vector2(150, 44))

func presentation_panel() -> Rect2:
	return Rect2((screen_size() - Vector2(720, 430)) * 0.5, Vector2(720, 430))

func presentation_choice_rect(row: int, k: int) -> Rect2:
	return Rect2(presentation_panel().position + Vector2(24 + k * 226, 72 + row * 96), Vector2(220, 62))

func presentation_done_rect() -> Rect2:
	return Rect2(presentation_panel().position + Vector2(366, 358), Vector2(330, 48))

func presentation_cancel_rect() -> Rect2:
	return Rect2(presentation_panel().position + Vector2(24, 358), Vector2(330, 48))

func presentation_preset_offset(left: bool, preset: int) -> Vector2:
	var offset: Vector2 = PRESENTATION_HAND_OFFSETS[preset]
	return Vector2(offset.x if left else -offset.x, offset.y)

func presentation_hand_offset(left: bool) -> Vector2:
	return presentation_preset_offset(left, presentation_hands[0 if left else 1])

func presentation_stick_center(left: bool, s: Vector2) -> Vector2:
	var base := Vector2(112, s.y - 112) if left else s - Vector2(112, 112)
	return base + presentation_hand_offset(left)

func presentation_adjusted_power(k: int, s: Vector2) -> Vector2:
	return presentation_button_center(k, s) + presentation_hand_offset(k == 2)

func presentation_debug_x() -> float:
	return screen_size().x - 252.0

func laser_cal_tab_rect() -> Rect2:
	return Rect2(presentation_panel().position + Vector2(526, 9), Vector2(170, 37))

func laser_cal_slider(row: int) -> Rect2:
	return Rect2(presentation_panel().position + Vector2(330, 62 + row * 55), Vector2(350, 38))

func laser_cal_assist_rect() -> Rect2:
	return Rect2(presentation_panel().position + Vector2(24, 290), Vector2(326, 48))

func laser_cal_reset_rect() -> Rect2:
	return Rect2(presentation_panel().position + Vector2(366, 290), Vector2(330, 48))

func laser_cal_values() -> Array:
	return [laser_deadzone, laser_sweep_distance, laser_sweep_ms, laser_acquire_deg, laser_assist]

func laser_cal_restore(values: Array) -> void:
	laser_deadzone = float(values[0])
	laser_sweep_distance = float(values[1])
	laser_sweep_ms = float(values[2])
	laser_acquire_deg = float(values[3])
	laser_assist = bool(values[4])
	laser_lock = null

func laser_cal_apply(row: int, point: Vector2) -> void:
	var r: Rect2 = laser_cal_slider(row)
	var t: float = clampf((point.x-r.position.x)/r.size.x,0.0,1.0)
	match row:
		0: laser_deadzone = roundf(lerpf(2.0,20.0,t))
		1: laser_sweep_distance = roundf(lerpf(8.0,50.0,t))
		2: laser_sweep_ms = roundf(lerpf(100.0,600.0,t)/10.0)*10.0
		3: laser_acquire_deg = roundf(lerpf(3.0,35.0,t))
	laser_lock = null
	queue_redraw()

func presentation_choice_at(point: Vector2) -> int:
	if not presentation_open:
		return 10 if presentation_button().has_point(point) else -1
	if laser_cal_tab_rect().has_point(point): return 12
	if presentation_laser_tab:
		for row in range(4):
			if laser_cal_slider(row).has_point(point): return 20 + row
		if laser_cal_assist_rect().has_point(point): return 24
		if laser_cal_reset_rect().has_point(point): return 25
	else:
		for row in range(3):
			for k in range(3):
				if presentation_choice_rect(row, k).has_point(point): return row * 3 + k
	if presentation_done_rect().has_point(point): return 9
	if presentation_cancel_rect().has_point(point): return 11
	return -1

func presentation_toggle() -> void:
	if sd_state != 0: return
	if presentation_open:
		presentation_cancel()
		return
	presentation_saved_camera = presentation_camera
	presentation_saved_camera_chosen = presentation_camera_chosen
	presentation_saved_hands.assign(presentation_hands)
	presentation_saved_laser = laser_cal_values()
	presentation_laser_tab = false
	presentation_open = true
	sd_clear_controls()
	dash_option_touches.clear()
	dash_option_mouse = false
	instant_option_mouse = false
	instant_speed_mouse = 0
	queue_redraw()

func presentation_cancel() -> void:
	presentation_camera = presentation_saved_camera
	presentation_camera_chosen = presentation_saved_camera_chosen
	presentation_hands.assign(presentation_saved_hands)
	if not presentation_saved_laser.is_empty(): laser_cal_restore(presentation_saved_laser)
	presentation_laser_tab = false
	presentation_apply()
	presentation_open = false
	queue_redraw()

func presentation_confirm() -> void:
	presentation_save()
	presentation_laser_tab = false
	presentation_open = false
	queue_redraw()

func presentation_input(event: InputEvent) -> bool:
	if event is InputEventKey and event.pressed and not event.echo and (event.physical_keycode == KEY_F2 or (presentation_open and event.physical_keycode == KEY_ESCAPE)):
		presentation_toggle()
		return true
	if sd_state != 0 and not presentation_open: return false
	var id: int = -1
	var point := Vector2.ZERO
	var down: bool = false
	var up: bool = false
	var canceled: bool = false
	if event is InputEventScreenTouch:
		id = event.index
		point = event.position
		down = event.pressed
		up = not down
		canceled = event.canceled
	elif event is InputEventScreenDrag:
		id = event.index
		point = event.position
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		id = -2
		point = event.position
		down = event.pressed
		up = not down
	elif event is InputEventMouseMotion and presentation_mouse:
		id = -2
		point = event.position
	else:
		return presentation_open
	if down and presentation_pointer == -1 and (presentation_open or presentation_button().has_point(point)):
		presentation_pointer = id
		presentation_mouse = id == -2
		presentation_pressed_choice = presentation_choice_at(point)
		if presentation_pressed_choice in [20,21,22,23]: laser_cal_apply(presentation_pressed_choice-20,point)
		if id >= 0:
			presentation_auto_touch = true
			presentation_apply()
		return true
	if id == presentation_pointer and id != -1:
		if not up and presentation_pressed_choice in [20,21,22,23]: laser_cal_apply(presentation_pressed_choice-20,point)
		if up:
			var choice: int = presentation_pressed_choice
			presentation_pointer = -1
			presentation_mouse = false
			presentation_pressed_choice = -1
			if choice in [20,21,22,23]:
				if not canceled: laser_cal_apply(choice-20,point)
				return true
			if canceled or choice != presentation_choice_at(point): return true
			if choice >= 0 and choice < 3:
				presentation_camera = choice
				presentation_camera_chosen = true
				presentation_apply()
			elif choice >= 3 and choice < 9:
				var hand: int = floori(float(choice - 3) / 3.0)
				presentation_hands[hand] = (choice - 3) % 3
			elif choice == 9: presentation_confirm()
			elif choice == 10: presentation_toggle()
			elif choice == 11: presentation_cancel()
			elif choice == 12: presentation_laser_tab = not presentation_laser_tab
			elif choice == 24:
				laser_assist = not laser_assist
				laser_lock = null
			elif choice == 25: laser_cal_restore([6.0,14.0,350.0,16.0,true])
			queue_redraw()
		return true
	return presentation_open

func presentation_visible_size() -> Vector2:
	return screen_size() / presentation_zoom

func presentation_origin() -> Vector2:
	var s := presentation_visible_size()
	var limit := (world_size - s).max(Vector2.ZERO)
	var origin := (cam + PRESENTATION_REF * 0.5 - s * 0.5).clamp(Vector2.ZERO, limit)
	return origin.clamp((pos - s * 0.83).clamp(Vector2.ZERO, limit), (pos - s * 0.17).clamp(Vector2.ZERO, limit))

func presentation_attack_visible(at: Vector2) -> bool:
	# A wider monitor cannot activate extra threats; a cropped view cannot fire unseen.
	return Rect2(cam, PRESENTATION_REF).grow(-22.0).has_point(at) and Rect2(presentation_origin(), presentation_visible_size()).grow(-22.0).has_point(at)

func presentation_particle_ratio() -> float:
	return 0.75 if touch_mode else 1.0

func screen_size() -> Vector2:
	return get_viewport_rect().size

func left_center() -> Vector2:
	return presentation_stick_center(true, screen_size())

func right_center() -> Vector2:
	return presentation_stick_center(false, screen_size())

# One source of geometry for HUD, hit testing, and menu previews.
func presentation_button_center(k: int, s: Vector2) -> Vector2:
	match k:
		0: return s - Vector2(245, 146)
		1: return s - Vector2(177, 250)
		_: return Vector2(242, s.y - 257)

func button_center(k: int) -> Vector2:
	return presentation_adjusted_power(k, screen_size())

func joy(id: int) -> Vector2:
	if id < 0 or not touch_positions.has(id):
		return Vector2.ZERO
	var offset: Vector2 = touch_positions[id] - touch_origins[id]
	return (offset / (66.0 * presentation_controls)).limit_length(1.0)

# Display-only control. Shared by the laboratory and campaign; never fires weapons.
func fullscreen_rect() -> Rect2:
	return Rect2(screen_size().x - 362.0, 12.0, 122.0, 44.0)

func dash_option_rect() -> Rect2:
	return Rect2(presentation_debug_x(), 138.0, 240.0, 42.0)

func reset_combat_transients() -> void:
	dash_fx.clear()
	dash_ghosts.clear()
	dash_fx_clock = 0.0
	dash_fx_recoil = Vector2.ZERO
	dash_fx_energy = 0.0
	sf.reset()
	surface_contacts.clear()
	segment_direction = Vector2.ZERO
	segment_charge = 0.0
	segment_wait = false
	dash_travel_protected = false
	laser_block_time = 0.0
	laser_block_distance = 0.0
	laser_aim = aim
	clear_laser_gestures()
	clear_electric_gestures()
	dash_option_touches.clear()
	dash_option_mouse = false
	instant_option_mouse = false
	instant_speed_mouse = 0
	last_instant_turn = -10.0

func instant_option_rect() -> Rect2:
	return Rect2(presentation_debug_x(), 188.0, 240.0, 42.0)

func instant_speed_rect() -> Rect2:
	return Rect2(presentation_debug_x(), 238.0, 240.0, 42.0)

# Consume the entire settings row, including its non-interactive speed label.
func instant_speed_mode(point: Vector2) -> int:
	if not instant_dash or not instant_speed_rect().has_point(point): return 0
	var offset: float = point.x - instant_speed_rect().position.x
	if offset < 48.0: return 3
	if offset >= 192.0: return 4
	return 5

func adjust_instant_speed(mode: int) -> void:
	if mode == 3: instant_dash_speed = maxf(4500.0, instant_dash_speed - 4500.0)
	elif mode == 4: instant_dash_speed = minf(18000.0, instant_dash_speed + 4500.0)

func toggle_instant_dash() -> void:
	instant_dash = not instant_dash
	if instant_dash: segmented_dash = false
	segment_direction = Vector2.ZERO
	segment_charge = 0.0
	segment_wait = false
	vel = Vector2.ZERO
	previous_boost = false

func active_dash_speed() -> float:
	return instant_dash_speed if instant_dash else meteor_speed

func dash_impact_strength() -> float:
	return clampf(pow(vel.length() / active_dash_speed(), 2.0), 0.0, 1.0)

func toggle_segmented_dash() -> void:
	segmented_dash = not segmented_dash
	if segmented_dash: instant_dash = false
	segment_direction = Vector2.ZERO
	segment_charge = 0.0
	segment_wait = false

func is_fullscreen() -> bool:
	var mode: int = DisplayServer.window_get_mode()
	return mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN

func toggle_fullscreen() -> void:
	if DisplayServer.get_name() == "headless": return
	var target: bool = not is_fullscreen()
	fullscreen_expected = target
	fullscreen_requested_at = Time.get_ticks_msec()
	# Invoke synchronously from the input event, not a deferred physics update.
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if target else DisplayServer.WINDOW_MODE_WINDOWED)

func display_hint() -> String:
	if fullscreen_requested_at >= 0 and Time.get_ticks_msec() - fullscreen_requested_at > 900:
		if fullscreen_expected and not is_fullscreen():
			fullscreen_hint = "Tela cheia bloqueada. Abra o jogo diretamente no navegador."
			fullscreen_hint_until = Time.get_ticks_msec() + 5000
		fullscreen_requested_at = -1
	return fullscreen_hint if Time.get_ticks_msec() < fullscreen_hint_until else ""

func _input(event: InputEvent) -> void:
	# Finish captured electrical input before UI can consume release.
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and not event.pressed and electric_mouse:
		electric_mouse = false
		lightning = lightning_id >= 0
		if not lightning: electric_clear_target()
		get_viewport().set_input_as_handled()
		return
	# Record the mouse flick on motion, including gestures returning to the origin.
	if event is InputEventMouseMotion:
		sf.keyboard_motion(event.position)
		if laser_mouse_gesture: laser_mouse_sample(event.position)
	# Finish a captured mouse gesture before any UI can steal its release.
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed and laser_mouse_gesture:
		laser_mouse_sample(event.position)
		if laser_gesture_seconds() <= laser_sweep_ms * 0.001 and laser_mouse_flick != Vector2.ZERO:
			queue_laser_burst(laser_mouse_flick)
		laser_mouse_flick = Vector2.ZERO
		laser_mouse_gesture = false
		laser_lock = null
		laser = laser_id >= 0
		get_viewport().set_input_as_handled()
		return
	if presentation_input(event):
		get_viewport().set_input_as_handled()
		return
	if sd_input(event):
		get_viewport().set_input_as_handled()
		return
	# Consume the whole option gesture; never let it become a power input.
	if event is InputEventScreenTouch:
		var speed_mode: int = instant_speed_mode(event.position)
		if event.pressed and (speed_mode != 0 or dash_option_rect().has_point(event.position) or instant_option_rect().has_point(event.position)):
			dash_option_touches[event.index] = speed_mode if speed_mode != 0 else (2 if instant_option_rect().has_point(event.position) else 1)
			get_viewport().set_input_as_handled()
			return
		if dash_option_touches.has(event.index):
			if not event.pressed:
				var mode: int = dash_option_touches[event.index]
				dash_option_touches.erase(event.index)
				if not event.canceled:
					if mode == 1 and dash_option_rect().has_point(event.position): toggle_segmented_dash()
					elif mode == 2 and instant_option_rect().has_point(event.position): toggle_instant_dash()
					elif mode >= 3 and mode == instant_speed_mode(event.position): adjust_instant_speed(mode)
			get_viewport().set_input_as_handled()
			return
	elif event is InputEventScreenDrag and dash_option_touches.has(event.index):
		get_viewport().set_input_as_handled()
		return
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed and instant_speed_mode(event.position) != 0:
			instant_speed_mouse = instant_speed_mode(event.position)
			get_viewport().set_input_as_handled()
			return
		if not event.pressed and instant_speed_mouse != 0:
			if instant_speed_mouse == instant_speed_mode(event.position): adjust_instant_speed(instant_speed_mouse)
			instant_speed_mouse = 0
			get_viewport().set_input_as_handled()
			return
		if event.pressed and instant_option_rect().has_point(event.position):
			instant_option_mouse = true
			get_viewport().set_input_as_handled()
			return
		if not event.pressed and instant_option_mouse:
			instant_option_mouse = false
			if instant_option_rect().has_point(event.position): toggle_instant_dash()
			get_viewport().set_input_as_handled()
			return
		if event.pressed and dash_option_rect().has_point(event.position):
			dash_option_mouse = true
			get_viewport().set_input_as_handled()
			return
		if not event.pressed and dash_option_mouse:
			dash_option_mouse = false
			if dash_option_rect().has_point(event.position): toggle_segmented_dash()
			get_viewport().set_input_as_handled()
			return
	if segmented_dash and event is InputEventKey and not event.pressed and event.physical_keycode in [KEY_SHIFT, KEY_SPACE]:
		if not Input.is_physical_key_pressed(KEY_SHIFT) and not Input.is_physical_key_pressed(KEY_SPACE):
			segment_wait = false
			segment_direction = Vector2.ZERO
			segment_charge = 0.0
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_F11:
		toggle_fullscreen()
		get_viewport().set_input_as_handled()
		return
	if event is InputEventScreenTouch:
		if event.pressed and fullscreen_rect().has_point(event.position):
			if fullscreen_touch_id < 0: fullscreen_touch_id = event.index
			get_viewport().set_input_as_handled()
			return
		if event.index == fullscreen_touch_id:
			if not event.pressed:
				fullscreen_touch_id = -1
				# Touchend carries browser user activation on mobile.
				if not event.canceled: toggle_fullscreen()
			get_viewport().set_input_as_handled()
			return
	elif event is InputEventScreenDrag and event.index == fullscreen_touch_id:
		get_viewport().set_input_as_handled()
		return
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and fullscreen_rect().has_point(event.position):
		toggle_fullscreen()
		get_viewport().set_input_as_handled()
		return
	if event is InputEventScreenTouch:
		presentation_auto_touch = true
		presentation_apply()
		var id: int = event.index
		var point: Vector2 = event.position
		if event.pressed:
			touch_positions[id] = point
			touch_origins[id] = point
			if Rect2(screen_size() - Vector2(122, screen_size().y - 12), Vector2(110, 44)).has_point(point):
				reset()
			elif point.distance_to(button_center(0)) < 45.0 * presentation_controls:
				# A second finger on the laser cannot accidentally start a dash.
				if laser_id >= 0: return
				laser_id = id
				laser_aim = aim.normalized() if aim.length_squared() > 0.001 else Vector2.RIGHT
				laser_manual_anchor = laser_aim
				laser_lock = null
				laser_gesture_age = 0.0
				laser_gesture_started = Time.get_ticks_msec()
				laser_swipe_direction = Vector2.ZERO
				laser_manual_left = 0.0
			elif point.distance_to(button_center(1)) < 45.0 * presentation_controls:
				if lightning_id >= 0: return
				lightning_id = id
				electric_aim = aim
				electric_anchor = aim
				electric_manual = false
				electric_clear_target()
			elif point.distance_to(button_center(2)) < 45.0 * presentation_controls:
				sf.press(id, point)
			elif point.x < screen_size().x * 0.48 and left_id < 0:
				left_id = id
			elif right_id < 0:
				right_id = id
		else:
			if sf.touch_id == id: sf.release(id, point, event.canceled)
			if left_id == id: left_id = -1
			if right_id == id:
				right_id = -1
				# A release/repress between physics frames must still rearm the dash.
				if segmented_dash:
					segment_wait = false
					segment_direction = Vector2.ZERO
					segment_charge = 0.0
			if laser_id == id:
				if not event.canceled:
					laser_root_sample(point - touch_origins.get(id, point))
					if laser_gesture_seconds() <= laser_sweep_ms * 0.001 and laser_swipe_direction != Vector2.ZERO:
						queue_laser_burst(laser_swipe_direction)
				laser_id = -1
				laser_lock = null
				laser_swipe_direction = Vector2.ZERO
				laser_manual_left = 0.0
				laser = laser_mouse_gesture
			if lightning_id == id:
				lightning_id = -1
				electric_manual = false
				lightning = electric_mouse
				if not lightning: electric_clear_target()
			touch_positions.erase(id)
			touch_origins.erase(id)
	elif event is InputEventScreenDrag:
		if not touch_positions.has(event.index): return
		if sf.touch_id == event.index: sf.drag(event.index, event.position)
		touch_positions[event.index] = event.position
		if event.index == laser_id:
			laser_root_sample(event.position - touch_origins.get(event.index, event.position))
		if event.index == lightning_id:
			electric_root_sample(event.position - touch_origins.get(event.index, event.position))
		if segmented_dash and event.index == right_id and joy(right_id).length() <= 0.12:
			segment_wait = false
			segment_direction = Vector2.ZERO
			segment_charge = 0.0
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
		if lightning_id < 0 and not laser_mouse_ui(event.position):
			electric_mouse = true
			electric_clear_target()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var point: Vector2 = event.position
		if Rect2(Vector2(screen_size().x - 122, 12), Vector2(110, 44)).has_point(point):
			reset()
		elif laser_id < 0 and not laser_mouse_ui(point):
			laser_mouse_gesture = true
			laser_mouse_flick = Vector2.ZERO
			laser_mouse_origin = point
			laser_gesture_age = 0.0
			laser_gesture_started = Time.get_ticks_msec()

func read_controls(dt: float = 1.0 / 60.0) -> Vector2:
	var move := Vector2(float(Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT)) - float(Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT)), float(Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN)) - float(Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP))).limit_length(1.0)
	var j := joy(left_id)
	var right := joy(right_id)
	if j.length() > 0.10:
		move = j
	hover_input = move
	var mouse: Vector2 = laser_aim_world(get_global_mouse_position())
	var mouse_aim: Vector2 = (mouse - pos).normalized()
	if not touch_mode or left_id < 0 and right_id < 0 and laser_id < 0 and lightning_id < 0:
		if (not touch_mode or laser_mouse_gesture) and mouse_aim != Vector2.ZERO: aim = mouse_aim
	if touch_mode and move.length() > 0.1: aim = move.normalized()
	if right.length() > 0.12: aim = right.normalized()
	for id in [laser_id, lightning_id]:
		if id >= 0 and touch_positions.has(id):
			var d: Vector2 = touch_positions[id] - touch_origins[id]
			if id == laser_id:
				laser_root_sample(d)
			else:
				electric_root_sample(d)
	if lightning_id >= 0 and not electric_manual: electric_set_direction(aim)
	laser = laser_id >= 0 or laser_mouse_gesture
	lightning = lightning_id >= 0 or electric_mouse
	boost = right.length() > 0.12 or Input.is_physical_key_pressed(KEY_SHIFT) or Input.is_physical_key_pressed(KEY_SPACE)
	charge = 0.0
	if boost:
		charge = clampf(right.length(), 0.15, 1.0) if right.length() > 0.12 else 1.0
		if right.length() > 0.12: move = right.normalized()
		elif move.length() < 0.1: move = aim
		if instant_dash:
			charge = 1.0
			move = move.normalized()
	var e: bool = Input.is_physical_key_pressed(KEY_E)
	var r: bool = Input.is_physical_key_pressed(KEY_R)
	if e != prev_e: sf.keyboard(e)
	if r and not prev_r: reset()
	prev_e = e
	prev_r = r
	if absf(move.x) > 0.12: facing = signf(move.x)
	elif absf(aim.x) > 0.12: facing = signf(aim.x)
	return move

func _physics_process(delta: float) -> void:
	if presentation_open:
		queue_redraw()
		return
	var real_dt: float = delta
	dash_fx_tick(real_dt)
	sf.tick_fx(real_dt)
	sd_fx_clock += real_dt
	sd_shake = move_toward(sd_shake, 0.0, real_dt * (42.0 if sd_state == 2 else 68.0))
	sd_kick *= exp(-real_dt * 9.0)
	sd_crater_left = maxf(0.0, sd_crater_left - real_dt)
	sd_flash = maxf(0.0, sd_flash - real_dt * 3.5)
	sd_message_left = maxf(0.0, sd_message_left - real_dt)
	sd_mix = move_toward(sd_mix, 1.0 if sd_state in [2, 3, 5] else 0.0, real_dt * 5.0)
	if sd_state != 0:
		surface_contacts.clear()
		var world_dt: float = sd_world_dt(delta)
		time += world_dt
		sd_tick(real_dt)
		sd_world_update(world_dt, real_dt)
		return
	if laser_id >= 0 or laser_mouse_gesture: laser_gesture_age += delta
	var movement: Vector2 = read_controls(delta)
	sf.message_left = maxf(0.0, sf.message_left - delta)
	dash_travel_protected = false
	laser_block_time = maxf(0.0, laser_block_time - delta)
	var new_segment: bool = false
	if segmented_dash:
		if not boost:
			segment_wait = false
			segment_direction = Vector2.ZERO
			segment_charge = 0.0
		elif movement.length() > 0.1:
			var requested: Vector2 = movement.normalized()
			# Only the impact latches the command. In flight, steering is always free.
			# A fresh direction or neutral/repress re-launches on the first available tick.
			if segment_wait:
				var fresh_command: bool = requested.dot(segment_direction) < cos(deg_to_rad(15.0))
				if fresh_command:
					segment_wait = false
					new_segment = true
				else:
					boost = false
					# The left stick remains independent while the right command is latched.
					movement = hover_input
			if not segment_wait:
				new_segment = new_segment or not previous_boost or segment_direction == Vector2.ZERO
				segment_direction = requested
				segment_charge = charge
	time += delta
	# No global freeze. Player, input, camera and powers always advance.
	var instant_active: bool = instant_dash and boost
	if instant_active and previous_boost and vel.length() > hover_speed and movement.dot(vel.normalized()) < 0.5:
		dash_emit(pos, movement.normalized(), 0.85, 1)
	elif boost and not previous_boost:
		dash_emit(pos, movement.normalized(), 1.0, 0)
	var instant_exit: bool = instant_dash and previous_boost and not boost
	if instant_active and previous_boost and vel.length() > hover_speed and movement.dot(vel.normalized()) < 0.5 and time - last_instant_turn >= 0.06:
		sound(dash_sound, -20.0, 1.28)
		last_instant_turn = time
	if boost and not previous_boost:
		if instant_active: trail.clear()
		ring(pos, 65, RED)
		sound(dash_sound, -11)
	previous_boost = boost
	var speed: float = lerpf(hover_speed, active_dash_speed(), charge) if boost else hover_speed
	if laser and not boost: speed *= laser_move_ratio
	var desired: Vector2 = movement * speed
	var accel: float = acceleration * (2.1 if boost else 1.0)
	if movement.length() < 0.10: accel = braking
	# Launch/relaunch immediately; subsequent frames retain normal analog steering.
	# No forced flight direction, timed cooldown or automatic target selection.
	if instant_active or instant_exit or new_segment:
		vel = desired
		# Align the pose with the fresh trajectory, without changing free-flight steering.
		if vel.length() > 12.0: visual_angle = wrapf(vel.angle() + PI / 2.0, -PI, PI) * clampf(vel.length() / 900.0, 0.0, 1.0)
	else: vel = vel.move_toward(desired, accel * delta)
	if laser and not boost: vel = vel.limit_length(hover_speed * laser_move_ratio)
	if vel.length() < 2: vel = Vector2.ZERO
	var dash_motion: bool = boost and vel.length() > 450.0
	var old: Vector2 = pos
	var new_pos: Vector2 = pos + vel * delta
	# Continuous sweep avoids skipping enemies or thin walls at high speed.
	var travel: float = old.distance_to(new_pos)
	var steps: int = maxi(1, ceili(travel / 9.0))
	var step_motion: Vector2 = (new_pos - old) / float(steps)
	var contacts: Dictionary = {}
	var damaged_walls: Dictionary = {}
	for step in range(steps):
		var prior: Vector2 = pos
		var payload_before: Dictionary = sf.payload()
		step_motion = move_player_surface_step(step_motion, contacts, damaged_walls)
		if player_motion_interrupted(): break
		if sf.holding():
			sf.ram_walls(payload_before,pos-prior,damaged_walls)
			sf.carry()
			sf.smash_step(payload_before, pos - prior)
		else:
			sf.smash_contacts.clear()
			sf.smash_wall_contacts.clear()
		if pos.distance_squared_to(prior) <= 0.000001:
			if step_motion.length_squared() <= 0.000001: break
			continue
		if boost and vel.length() > 450:
			if segmented_dash:
				var first = null
				var nearest: float = INF
				var direction: Vector2 = (pos - prior).normalized()
				for e in enemies:
					if not e.alive or e == held or sf.smash_contacts.has(e.get_instance_id()) or (e.impact_lock > 0 and not dash_reflects(e)): continue
					var hit: float = ray_circle(prior,direction,actor_hit_center(e,"dash"),actor_hit_radius(e,"dash")+PLAYER_R,prior.distance_to(pos))
					if hit >= 0.0 and hit < nearest:
						nearest = hit
						first = e
				if first != null:
					pos = prior + direction * nearest
					if dash_reflects(first):
						reflect_magnetic(first, direction, prior)
						break
					var strength: float = dash_impact_strength()
					first.impact_lock = 0.22
					hurt(first, 65.0 + strength * 340.0, direction * (420.0 + strength * 1300.0) / first.mass,false,"dash")
					impact(first.pos, clampf(strength, 0.25, 1.0), GOLD, enemy_impact_pause(first.kind, strength), first)
					dash_emit(first.pos, direction, maxf(0.35, strength), 2)
					trail.push_front(pos)
					if trail.size() > 15: trail.pop_back()
					vel = Vector2.ZERO
					boost = false
					previous_boost = false
					segment_wait = true
					break
				continue
			var reflected: bool = false
			for e in enemies:
				if not e.alive or e == held or sf.smash_contacts.has(e.get_instance_id()) or (e.impact_lock > 0 and not dash_reflects(e)): continue
				if segment_distance(prior,pos,actor_hit_center(e,"dash"))<=actor_hit_radius(e,"dash")+PLAYER_R:
					if dash_reflects(e):
						reflect_magnetic(e, (pos - prior).normalized(), prior)
						reflected = true
						break
					var strength: float = dash_impact_strength()
					e.impact_lock = 0.22
					hurt(e, 65.0 + strength * 340.0, vel.normalized() * (420.0 + strength * 1300.0) / e.mass,false,"dash")
					impact(e.pos, clampf(strength, 0.25, 1.0), GOLD, enemy_impact_pause(e.kind, strength), e)
					dash_emit(e.pos, vel.normalized(), maxf(0.35, strength), 2)
					if not instant_active: vel *= 0.90 if e.kind == 2 else 0.98
			if reflected: break
	surface_contacts = contacts
	dash_travel_protected = dash_motion and old.distance_to(pos) > 0.001
	if dash_motion and old.distance_squared_to(pos) > 1.0:
		dash_record_motion(old, pos)
	var now_fast: bool = boost and vel.length() >= active_dash_speed() * 0.8
	if now_fast and not fast_flight:
		ring(pos, 92.0, RED)
		sound(dash_sound, -16.0, 0.82)
	fast_flight = now_fast
	if instant_active and old.distance_squared_to(pos) > 0.001:
		# Capture the launch point too, so the first high-speed tick has a visible streak.
		if trail.is_empty() or trail[0].distance_squared_to(old) > 0.001: trail.push_front(old)
		trail.push_front(pos)
		while trail.size() > 15: trail.pop_back()
	elif boost and vel.length() > 480 and not instant_dash:
		trail.push_front(pos)
		if trail.size() > 15: trail.pop_back()
	elif not trail.is_empty(): trail.pop_back()
	if player_frame_interrupted():
		queue_redraw()
		return
	update_enemies(delta)
	update_weapons(delta)
	update_held(delta)
	update_debris(delta)
	update_wrecks(delta)
	update_bullets(delta)
	update_power_audio(delta)
	for w in walls:
		if w.alive:
			w.heat = maxf(0.0, w.heat - delta * 0.55)
	for i in range(rings.size() - 1, -1, -1):
		rings[i].life -= delta
		rings[i].hold = maxf(0.0, rings[i].hold - delta)
		if rings[i].life <= 0: rings.remove_at(i)
	for i in range(enemies.size() - 1, -1, -1):
		if not enemies[i].alive: enemies.remove_at(i)
	update_camera(delta)
	var pose_target: float = 0.0
	if vel.length() > 12.0:
		pose_target = wrapf(vel.angle() + PI / 2.0, -PI, PI) * clampf(vel.length() / 900.0, 0.0, 1.0)
	visual_angle = pose_target if instant_active or instant_exit else lerp_angle(visual_angle, pose_target, 1.0 - exp(-delta * 18.0))
	queue_redraw()

# Swept face contact against an expanded rectangle. Exact tangent travel
# along a face is allowed; only an inward crossing counts as a collision.
func player_wall_hit(start: Vector2, motion: Vector2, bounds: Rect2) -> Vector3:
	var best: float = 2.0
	var normal: Vector2 = Vector2.ZERO
	for axis in range(2):
		var amount: float = motion[axis]
		if absf(amount) < 0.000001: continue
		var face: float = bounds.position[axis] if amount > 0.0 else bounds.end[axis]
		var fraction: float = (face - start[axis]) / amount
		if fraction < -0.0001 or fraction > 1.0: continue
		var other: int = 1 - axis
		var cross_at: float = start[other] + motion[other] * maxf(0.0, fraction)
		if cross_at < bounds.position[other] - 0.0001 or cross_at > bounds.end[other] + 0.0001: continue
		if cross_at <= bounds.position[other] + 0.0001 and motion[other] <= 0.0: continue
		if cross_at >= bounds.end[other] - 0.0001 and motion[other] >= 0.0: continue
		if fraction < best:
			best = maxf(0.0, fraction)
			normal = Vector2.ZERO
			normal[axis] = -signf(amount)
	# Recover from a pre-existing overlap (e.g. checkpoint or moved module)
	# without trapping movement that reduces the overlap.
	if best > 1.0 and start.x > bounds.position.x and start.x < bounds.end.x and start.y > bounds.position.y and start.y < bounds.end.y:
		var distances: Array[float] = [start.x - bounds.position.x, bounds.end.x - start.x, start.y - bounds.position.y, bounds.end.y - start.y]
		var nearest: int = distances.find(distances.min())
		var escape: Vector2 = [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN][nearest]
		if motion.dot(escape) < 0.0:
			best = 0.0
			normal = escape
	return Vector3(best, normal.x, normal.y)

func player_motion_segment(_from: Vector2,_to: Vector2) -> void:
	pass

func player_wall_contact(_wall: Dictionary,_normal: Vector2) -> bool:
	return false

func player_motion_interrupted() -> bool:
	return false

func player_frame_interrupted() -> bool:
	return false

func move_player_surface_step(step_motion: Vector2, contacts: Dictionary, damaged_walls: Dictionary) -> Vector2:
	var remaining: Vector2 = step_motion
	var next_motion: Vector2 = step_motion
	# At most two independent blocking axes; each destroyed module is removed.
	for iteration in range(walls.size() + 3):
		if remaining.length_squared() <= 0.000001: break
		var fraction: float = 2.0
		var normal: Vector2 = Vector2.ZERO
		var hit_wall: int = -1
		var key: String = ""
		var limits := Rect2(Vector2(PLAYER_R, PLAYER_R), Vector2(world_size.x - PLAYER_R * 2.0, world_floor - PLAYER_R * 2.0))
		for axis in range(2):
			var amount: float = remaining[axis]
			if absf(amount) < 0.000001: continue
			var face: float = limits.end[axis] if amount > 0.0 else limits.position[axis]
			var at: float = (face - pos[axis]) / amount
			if at < -0.0001 or at > 1.0 or at >= fraction: continue
			fraction = maxf(0.0, at)
			normal = Vector2.ZERO
			normal[axis] = -signf(amount)
			key = "edge:%d:%d" % [axis, int(normal[axis])]
		for index in range(walls.size()):
			var w: Dictionary = walls[index]
			if not w.alive or w.flying: continue
			var bounds: Rect2=w.rect.grow(PLAYER_R)
			if not swept_wall_candidate(pos,remaining,bounds): continue
			var hit: Vector3 = player_wall_hit(pos, remaining, bounds)
			if hit.x > 1.0 or hit.x >= fraction: continue
			fraction = hit.x
			normal = Vector2(hit.y, hit.z)
			hit_wall = index
			key = "wall:%d:%d:%d" % [index, int(normal.x), int(normal.y)]
		# Armed grip takes precedence over destroying a grabbable element.
		if boost and sf.wants_dash_capture():
			var grabbed: Dictionary = sf.dash_capture(pos, remaining, fraction, hit_wall)
			if not grabbed.is_empty():
				var capture_fraction: float = grabbed.fraction
				var before_capture: Vector2=pos
				pos += remaining * capture_fraction
				player_motion_segment(before_capture,pos)
				remaining *= 1.0 - capture_fraction
				sf.acquire(grabbed)
				continue
		if fraction > 1.0:
			var before_free: Vector2=pos
			pos += remaining
			player_motion_segment(before_free,pos)
			break
		if hit_wall >= 0:
			var w: Dictionary = walls[hit_wall]
			# Preserve authored breakable momentum/damage, once per tick.
			if boost and vel.length() > 550.0 and not w.fixed and not w.get("laser_only", false) and not damaged_walls.has(hit_wall):
				damaged_walls[hit_wall] = true
				var kinetic: float = 80.0 + dash_impact_strength() * 400.0
				w.hp -= kinetic
				if w.hp <= 0.0:
					break_wall(w, vel.normalized(), vel.length())
					if not instant_dash: vel *= 0.87 if w.material == 2 else 0.96
					continue
		var before_contact: Vector2=pos
		pos += remaining * fraction
		player_motion_segment(before_contact,pos)
		if hit_wall>=0 and player_wall_contact(walls[hit_wall],normal):
			return Vector2.ZERO
		var normal_speed: float = maxf(0.0, -vel.dot(normal))
		if boost and normal_speed > 750.0 and not surface_contacts.has(key) and not contacts.has(key):
			impact(pos, 0.7, RED, 2.0 / 60.0, null, -normal)
			dash_emit(pos, -normal, 0.85, 2)
		contacts[key] = true
		# Cancel inward velocity, keep tangential momentum and the unused time.
		if vel.dot(normal) < 0.0: vel = vel.slide(normal)
		if next_motion.dot(normal) < 0.0: next_motion = next_motion.slide(normal)
		remaining = remaining * (1.0 - fraction)
		if remaining.dot(normal) < 0.0: remaining = remaining.slide(normal)
	return next_motion

func update_camera(dt: float) -> void:
	var s: Vector2 = PRESENTATION_REF
	# The instant mode reverses too quickly for a large velocity-driven lookahead.
	var lead_limit: float = 0.04 if instant_dash and boost else 0.18
	var lead: Vector2 = (vel * 0.12).clamp(-s * lead_limit, s * lead_limit) * camera_fx_scale
	camera_lead = camera_lead.lerp(lead, 1.0 - exp(-dt * 10.0))
	var limit: Vector2 = (world_size - s).max(Vector2.ZERO)
	var target: Vector2 = (pos - s * 0.5 + camera_lead).clamp(Vector2.ZERO, limit)
	cam = cam.lerp(target, 1.0 - exp(-dt * (11.0 if boost else 8.0)))
	# Keep Charlie in a safe framing zone without moving the player.
	var lower: Vector2 = (pos - s * 0.83).clamp(Vector2.ZERO, limit)
	var upper: Vector2 = (pos - s * 0.17).clamp(Vector2.ZERO, limit)
	cam = cam.clamp(lower, upper)
	shake = move_toward(shake, 0.0, dt * 72.0)
	camera_kick *= exp(-dt * 20.0)
	shake_offset = (camera_kick + Vector2(sin(time * 89.0), cos(time * 113.0)) * shake * 0.35).limit_length(14.0) * camera_fx_scale

func segment_distance(a: Vector2, b: Vector2, p: Vector2) -> float:
	var v: Vector2 = b - a
	if v.length_squared() < 0.001: return a.distance_to(p)
	return p.distance_to(a + v * clampf((p - a).dot(v) / v.length_squared(), 0, 1))

func dash_reflects(e) -> bool:
	return e.role=="magnetic"

func reflect_magnetic(e, direction: Vector2, safe_pos: Vector2) -> void:
	pos = safe_pos
	vel = -direction * hover_speed
	boost = false
	segment_wait = false
	segment_direction = Vector2.ZERO
	previous_boost = false
	ring(e.pos, e.radius + 22.0, BLUE)
	impact(e.pos, 0.65, BLUE, 0.0, null, -direction)
	dash_emit(e.pos, direction, 0.8, 3)

func actor_hit_center(e,_source: String) -> Vector2:
	return e.pos

func actor_hit_radius(e,_source: String) -> float:
	return e.radius

func combat_accepts(e, source: String) -> bool:
	match e.role:
		"magnetic": return source == "laser"
		"armored": return source == "electric"
		"kinetic": return source == "dash"
		"ram_guard": return e.seal_hp <= 0.0 and source in ["throw", "smash"]
	return true

func hurt(e, amount: float, impulse: Vector2 = Vector2.ZERO, from_laser: bool = false, source: String = "generic") -> void:
	if not e.alive or amount <= 0.0: return
	if from_laser: source = "laser"
	# Laser melts only the latch; no overflow to core HP. Open state survives the encounter.
	if e.role == "ram_guard" and source == "laser" and e.seal_hp > 0.0:
		e.seal_hp = maxf(0.0,e.seal_hp-amount)
		e.flash = 0.12
		if e.seal_hp <= 0.0:
			ring(e.pos,e.radius+18.0,GOLD)
			sound(impact_sound,-12.0,1.15)
		return
	if not combat_accepts(e,source): return
	e.hp -= amount
	e.vel += impulse
	e.flash = 0.12
	if impulse.length() > 80: e.stun = maxf(e.stun, 0.35)
	if e.hp <= 0:
		e.alive = false
		kills += 1
		if e == held: held = null
		spawn_wreck(e)
		burst(e.pos, e.vel * 0.45, GOLD, 15 if e.kind == 2 else 8)
		ring(e.pos, e.radius * 2.1, GOLD)

# Hit-stop is local to a surviving target and does not stack.
func enemy_impact_pause(kind: int, strength: float) -> float:
	if kind == 2: return (3.0 if strength >= 0.65 else 2.0) / 60.0
	if kind == 1: return (2.0 if strength >= 0.65 else 1.0) / 60.0
	return (1.0 if strength >= 0.65 else 0.0) / 60.0

func wall_impact_pause(material: int, power: float) -> float:
	if material == 2: return (4.0 if power >= 0.85 else 2.0) / 60.0
	if material == 1: return (2.0 if power >= 0.65 else 1.0) / 60.0
	return (1.0 if power >= 0.65 else 0.0) / 60.0

func impact(at: Vector2, power: float, color: Color, pause_seconds: float = 0.0, target = null, direction: Vector2 = Vector2.ZERO) -> void:
	var pause: float = pause_seconds * impact_pause_scale
	if target != null and target.alive:
		target.hit_pause = maxf(target.hit_pause, pause)
	shake = maxf(shake, 2.0 + power * 10.0)
	var hit_dir: Vector2 = direction.normalized() if direction != Vector2.ZERO else vel.normalized()
	camera_kick = (camera_kick - hit_dir * (3.0 + power * 7.0)).limit_length(10.0)
	ring(at, 48.0 + power * 90.0, color, pause)
	burst(at, hit_dir * vel.length() * 0.12, color, 8)
	if time - last_impact > 0.06:
		sound(impact_sound, lerpf(-16.0, -8.0, power), lerpf(1.12, 0.83, power) * randf_range(0.96, 1.04))
		last_impact = time
	if pause_seconds > 0.0: haptic(power)

func ring(at: Vector2, radius: float, color: Color, hold: float = 0.0) -> void:
	if rings.size() >= MAX_RINGS: rings.pop_front()
	rings.append({"pos": at, "radius": radius, "life": 0.3, "color": color, "hold": hold + 0.025 if hold > 0.0 else 0.0})

func burst(at: Vector2, impulse: Vector2, color: Color, count: int) -> void:
	var budget: int = maxi(1, roundi(count * presentation_particle_ratio()))
	for i in range(count):
		# Consume identical RNG samples even at low detail.
		var particle := {"pos": at, "vel": impulse + Vector2.from_angle(randf() * TAU) * randf_range(100, 450), "life": randf_range(0.45, 1.7), "size": randf_range(2, 9), "color": color}
		if i >= budget: continue
		if debris.size() >= 450: debris.pop_front()
		debris.append(particle)

func break_wall(w: Dictionary, direction: Vector2, force: float, kinetic_contact: bool = true) -> void:
	if not w.alive or w.fixed or (w.get("laser_only", false) and kinetic_contact): return
	w.alive = false
	var r: Rect2 = w.rect
	var colors: Array[Color] = [Color("ae916f"), Color("86949d"), Color("65717e")]
	burst(r.get_center(), direction * force * 0.30, colors[w.material], 12)
	var power: float = clampf(force / meteor_speed, 0.15, 1.0)
	var pause: float = wall_impact_pause(w.material, power) if kinetic_contact else 0.0
	impact(r.get_center(), power, GOLD, pause, null, direction)
	if kinetic_contact and boost: dash_emit(r.get_center(), direction, power, 2)

func update_enemies(dt: float) -> void:
	for e in enemies:
		if not e.alive: continue
		e.impact_lock = maxf(0.0, e.impact_lock - dt)
		e.flash = maxf(0.0, e.flash - dt)
		e.stun = maxf(0.0, e.stun - dt)
		e.heat = maxf(0.0, e.heat - dt * 0.7)
		e.electric = maxf(0.0, e.electric - dt * 3.0)
		electric_tick_recovery(e,dt)
		if e == held:
			e.hit_pause = 0.0
			continue
		if e.throw_active: continue
		if e.hit_pause > 0.0001:
			e.hit_pause = maxf(0.0, e.hit_pause - dt)
			continue
		var to_player: Vector2 = pos - e.pos
		var flying: bool = e.kind == 0 or e.kind == 3
		if e.stun <= 0:
			var goal: Vector2 = Vector2.ZERO
			if flying:
				var orbit: Vector2 = Vector2.from_angle(time * (0.7 if e.kind == 0 else 1.4) + e.phase) * (150.0 if e.kind == 0 else 95.0)
				goal = (pos + orbit - e.pos).limit_length(170.0 if e.kind == 0 else 350.0)
			else:
				goal.x = clampf(to_player.x, -95.0 if e.kind == 2 else -155.0, 95.0 if e.kind == 2 else 155.0)
				goal.y = e.vel.y + 920.0 * dt
			e.vel = e.vel.move_toward(goal, 720.0 * dt)
		else:
			if not flying: e.vel.y += 850.0 * dt
			e.vel *= exp(-dt * 1.3)
		var before: Vector2 = e.pos
		e.pos += e.vel * dt
		for w in walls:
			if not w.alive or w.flying: continue
			var r: Rect2 = w.rect
			if r.grow(e.radius * 0.75).has_point(e.pos):
				if e.stun > 0 and e.vel.length() > 400 and not w.fixed:
					w.hp -= e.vel.length() * e.mass * 0.10
					if w.hp <= 0:
						break_wall(w, e.vel.normalized(), e.vel.length())
						continue
				e.pos = before
				e.vel *= -0.3
				break
		e.pos = e.pos.clamp(Vector2(e.radius, e.radius), Vector2(world_size.x - e.radius, world_floor - e.radius))
		if e.pos.y >= world_floor - e.radius: e.vel.y = minf(0.0, e.vel.y)
		e.attack -= dt
		if e.attack <= 0 and e.stun <= 0 and to_player.length() < 850 and bullets.size() < 150:
			var dir: Vector2 = to_player.normalized()
			bullets.append({"pos": e.pos + dir * e.radius, "vel": dir * (440.0 if e.kind == 2 else 620.0), "life": 2.0})
			e.attack = randf_range(0.8, 1.7) if e.kind != 2 else 2.4

func laser_eye() -> Vector2:
	return pos + Vector2(facing * 4.0, -9.0)

func laser_aim_world(point: Vector2) -> Vector2:
	# Aim in the stable camera frame, never in the screen shake frame.
	if sd_state != 0: return sd_screen_to_world(point)
	return point / presentation_zoom + presentation_origin()

func laser_mouse_ui(point: Vector2) -> bool:
	return presentation_mouse or presentation_open or presentation_button().has_point(point) or (point.y < 65 and point.x > screen_size().x - 370) or dash_option_rect().has_point(point) or dash_option_mouse or instant_option_mouse or instant_option_rect().has_point(point) or instant_speed_mouse != 0 or instant_speed_mode(point) != 0 or sd_mouse_block or sd_option_rect().has_point(point)

func laser_gesture_seconds() -> float:
	var real_age: float = float(Time.get_ticks_msec() - laser_gesture_started) * 0.001
	return maxf(laser_gesture_age, real_age)

func laser_sweep_valid(swipe: Vector2) -> bool:
	return laser_gesture_seconds() <= laser_sweep_ms * 0.001 and swipe.length() >= laser_sweep_distance

func laser_mouse_sample(point: Vector2) -> void:
	if laser_sweep_valid(point-laser_mouse_origin):
		var direction: Vector2 = (laser_aim_world(point)-laser_eye()).normalized()
		if direction != Vector2.ZERO: laser_mouse_flick = direction

func laser_root_sample(command: Vector2) -> void:
	# The thumb commands the emission direction, not the beam endpoint.
	# Normalize by control scale so mobile presets keep identical thumb sensitivity.
	var relative: Vector2 = command / maxf(presentation_controls,0.01)
	if relative.length_squared() < laser_deadzone * laser_deadzone: return
	var direction: Vector2 = relative.normalized()
	# Accumulate small directional changes against the last manual anchor.
	# A slow deliberate turn must break a lock just as a fast turn does.
	if laser_manual_anchor.dot(direction) < cos(deg_to_rad(3.0)):
		laser_lock = null
		laser_manual_left = LASER_LOCK_SETTLE
		laser_manual_anchor = direction
	laser_aim = direction
	if laser_sweep_valid(relative):
		laser_swipe_direction = direction

func clear_laser_gestures() -> void:
	laser_mouse_gesture = false
	laser_mouse_flick = Vector2.ZERO
	laser_fx_strength = 0.0
	laser_lock = null
	laser_gesture_age = 0.0
	laser_swipe_direction = Vector2.ZERO
	laser_manual_left = 0.0
	laser_pressure_fx.clear()
	laser_bolts.clear()
	laser_pending.clear()

func laser_visible(origin: Vector2, target: Vector2) -> bool:
	var offset: Vector2 = target - origin
	var distance: float = offset.length()
	if distance <= 0.01 or distance > LASER_RANGE: return false
	for w in walls:
		if w.alive and ray_rect(origin, offset / distance, w.rect, distance) >= 0.0: return false
	return true

func locked_laser_direction(origin: Vector2, manual: Vector2) -> Vector2:
	var requested: Vector2 = manual
	if not laser_assist:
		laser_lock = null
		return requested
	# Assistance never fights a fresh manual turn.
	if laser_manual_left > 0.0:
		laser_lock = null
		return requested
	if laser_lock != null:
		if not laser_lock.alive or laser_lock == held or not laser_visible(origin, laser_lock.pos) or requested.dot((laser_lock.pos - origin).normalized()) < cos(deg_to_rad(laser_acquire_deg + 4.0)):
			laser_lock = null
		else:
			return (laser_lock.pos - origin).normalized()
	var score: float = INF
	for e in enemies:
		if not e.alive or e == held: continue
		var offset: Vector2 = e.pos - origin
		var direction: Vector2 = offset.normalized()
		if requested.dot(direction) < cos(deg_to_rad(laser_acquire_deg)): continue
		if not laser_visible(origin, e.pos): continue
		var candidate: float = (1.0 - requested.dot(direction)) * 2200.0 + offset.length() * 0.12
		if candidate < score:
			score = candidate
			laser_lock = e
	return (laser_lock.pos - origin).normalized() if laser_lock != null else manual

func queue_laser_burst(direction: Vector2) -> void:
	if direction.length_squared() < 0.001: return
	var origin: Vector2 = laser_eye()
	# Three directional bolts; staggered visually, no homing or player cooldown.
	for i in range(3):
		if laser_pending.size() >= 24: break
		laser_pending.append({"dir": direction.normalized(), "delay": float(i) * 0.045})
	laser_lock = null
	laser_fx_strength = maxf(laser_fx_strength, 1.0)
	laser_fx_direction = direction.normalized()
	sound(zap_sound, -8.0, 1.35)
	ring(origin, 32.0, RED)

func laser_pressure_emit(at: Vector2, direction: Vector2) -> void:
	if laser_pressure_fx.size() >= 12: laser_pressure_fx.pop_front()
	laser_pressure_fx.append({"pos": at, "dir": direction.normalized(), "age": 0.0})

func laser_pressure_tick(dt: float) -> void:
	for i in range(laser_pressure_fx.size() - 1, -1, -1):
		laser_pressure_fx[i].age += dt
		if laser_pressure_fx[i].age >= 0.18: laser_pressure_fx.remove_at(i)

func draw_laser_pressure() -> void:
	for fx in laser_pressure_fx:
		var t: float = clampf(float(fx.age) / 0.18, 0.0, 1.0)
		var fade: float = 1.0 - t
		var d: Vector2 = fx.dir
		var n: Vector2 = d.orthogonal()
		var at: Vector2 = fx.pos + d * t * 46.0
		var radius: float = 12.0 + t * 57.0
		for j in range(2):
			var points := PackedVector2Array()
			for i in range(13):
				var angle: float = -PI * 0.42 + float(i) / 12.0 * PI * 0.84 + PI * j
				points.append(at + d * cos(angle) * radius * 0.32 + n * sin(angle) * radius)
			draw_polyline(points, Color(1.0, 0.24, 0.12, fade * 0.72), 3.0 + fade * 4.0, true)
			draw_polyline(points, Color(1.0, 0.93, 0.76, fade), 1.5, true)
		if t < 0.32:
			var size: float = 16.0 * (1.0 - t / 0.32)
			draw_world_polygon(PackedVector2Array([at + d * size * 2.2, at + n * size, at - d * size, at - n * size]), Color(1.0, 0.93, 0.76, fade))

func update_laser_bolts(dt: float) -> void:
	for i in range(laser_pending.size() - 1, -1, -1):
		var pending: Dictionary = laser_pending[i]
		pending.delay -= dt
		if pending.delay > 0.0: continue
		if laser_bolts.size() >= 48: laser_bolts.pop_front()
		laser_bolts.append({"pos": laser_eye(), "dir": pending.dir, "left": LASER_RANGE})
		laser_pressure_emit(laser_eye(), pending.dir)
		laser_pending.remove_at(i)
	for i in range(laser_bolts.size() - 1, -1, -1):
		var bolt: Dictionary = laser_bolts[i]
		var origin: Vector2 = bolt.pos
		var direction: Vector2 = bolt.dir
		var distance: float = minf(float(bolt.left), LASER_BOLT_SPEED * dt)
		var hit_wall: Dictionary = {}
		var target = null
		var shot_index: int = -1
		for w in walls:
			if not w.alive: continue
			var hit: float = ray_rect(origin, direction, w.rect, distance)
			if hit >= 0.0 and hit <= distance:
				distance = hit
				hit_wall = w
		for j in range(bullets.size()):
			var shot: Dictionary = bullets[j]
			var hit: float = ray_circle(origin, direction, shot.pos, 15.0 if shot.get("missile", false) else 8.0, distance)
			if hit >= 0.0 and hit < distance:
				distance = hit
				shot_index = j
				hit_wall = {}
		for e in enemies:
			if not e.alive or e == held: continue
			var hit: float = ray_circle(origin, direction, e.pos, e.radius + 9.0, distance)
			if hit >= 0.0 and hit < distance:
				distance = hit
				target = e
				hit_wall = {}
				shot_index = -1
		bolt.pos = origin + direction * distance
		bolt.left -= distance
		if target != null:
			target.heat = minf(1.0, target.heat + 0.22)
			hurt(target, LASER_BOLT_DAMAGE, direction * 35.0, true)
		elif shot_index >= 0:
			var shot: Dictionary = bullets[shot_index]
			bullets.remove_at(shot_index)
			if shot.get("missile", false):
				burst(bolt.pos, Vector2.ZERO, GOLD, 14)
				ring(bolt.pos, 58.0, GOLD)
		elif not hit_wall.is_empty():
			if not hit_wall.fixed: hit_wall.hp -= LASER_BOLT_DAMAGE
			hit_wall.heat = minf(1.0, hit_wall.heat + 0.22)
			hit_wall.heat_pos = bolt.pos
			if hit_wall.hp <= 0.0: break_wall(hit_wall, direction, 300.0, false)
		if target != null or shot_index >= 0 or not hit_wall.is_empty():
			burst(bolt.pos, -direction * 120.0, GOLD, 5)
			ring(bolt.pos, 24.0, RED)
			sound(impact_sound, -16.0, 1.35)
			laser_fx_strength = maxf(laser_fx_strength, 0.75)
			laser_fx_direction = direction
			laser_bolts.remove_at(i)
		elif bolt.left <= 0.001:
			laser_bolts.remove_at(i)

func update_weapons(dt: float) -> void:
	arcs.clear()
	laser_contacts.clear()
	var origin: Vector2 = laser_eye()
	laser_manual_left = maxf(0.0, laser_manual_left - dt)
	laser_pressure_tick(dt)
	laser_fx_strength = move_toward(laser_fx_strength, 0.0, dt * 5.0)
	update_laser_bolts(dt)
	if not laser: laser_lock = null
	beam_end = origin + aim * 1100
	if laser:
		var beam_direction: Vector2 = laser_aim if laser_id >= 0 else aim
		if laser_mouse_gesture and laser_id < 0:
			var mouse_direction: Vector2 = (laser_aim_world(get_global_mouse_position())-origin).normalized()
			if mouse_direction != Vector2.ZERO: beam_direction = mouse_direction
		if laser_id >= 0: beam_direction = locked_laser_direction(origin, beam_direction)
		laser_fx_direction = beam_direction
		laser_fx_strength = maxf(laser_fx_strength, 0.30)
		var distance: float = 1100.0
		var hit_wall: Dictionary = {}
		for w in walls:
			if not w.alive: continue
			var hit: float = ray_rect(origin, beam_direction, w.rect, distance)
			if hit >= 0 and hit < distance:
				distance = hit
				hit_wall = w
		if laser_block_time > 0.0001 and laser_block_distance < distance:
			distance = laser_block_distance
			hit_wall = {}
		var shot_index: int = -1
		for i in range(bullets.size()):
			var shot: Dictionary = bullets[i]
			var hit: float = ray_circle(origin, beam_direction, shot.pos, 15.0 if shot.get("missile", false) else 8.0, distance)
			if hit >= 0.0 and hit < distance:
				distance = hit
				shot_index = i
				hit_wall = {}
		beam_end = origin + beam_direction * distance
		if shot_index >= 0 and laser_block_time <= 0.0001:
			var shot: Dictionary = bullets[shot_index]
			bullets.remove_at(shot_index)
			laser_block_time = 3.0 / 60.0
			laser_block_distance = distance
			laser_contacts.append(beam_end)
			burst(beam_end, -shot.vel * 0.15, BLUE, 7)
			ring(beam_end, 22.0, GOLD)
			if shot.get("missile", false):
				burst(beam_end, Vector2.ZERO, GOLD, 14)
				ring(beam_end, 58.0, GOLD)
		for e in enemies:
			if e.alive and e != held and ray_circle(origin, beam_direction, e.pos, e.radius + 9.0, distance) >= 0.0:
				e.heat = minf(1.0, e.heat + dt * 4.0)
				var contact: Vector2 = origin + beam_direction * clampf((e.pos - origin).dot(beam_direction), 0.0, distance)
				laser_contacts.append(contact)
				hurt(e, laser_dps * dt, beam_direction * 20.0 * dt, true)
		if not hit_wall.is_empty():
			if not hit_wall.fixed: hit_wall.hp -= laser_dps * dt
			hit_wall.heat = minf(1.0, hit_wall.heat + dt * 4.0)
			hit_wall.heat_pos = beam_end
			laser_contacts.append(beam_end)
			if hit_wall.hp <= 0: break_wall(hit_wall, beam_direction, 300, false)
		if not laser_contacts.is_empty(): laser_fx_strength = maxf(laser_fx_strength, 0.80)
		if not laser_contacts.is_empty() and time >= next_laser_fx:
			for i in range(mini(laser_contacts.size(), 4)):
				burst(laser_contacts[i], -beam_direction * 150.0, GOLD, 4)
			next_laser_fx = time + 0.055
	if lightning: update_electric(origin, dt)
	else: electric_clear_target()

func electric_set_direction(direction: Vector2) -> void:
	if direction.length_squared() < 0.001: return
	var requested: Vector2 = direction.normalized()
	if electric_anchor.dot(requested) < cos(deg_to_rad(8.0)):
		electric_primary = null
		electric_anchor = requested
	electric_aim = requested

func electric_root_sample(command: Vector2) -> void:
	var relative: Vector2 = command / maxf(presentation_controls,0.01)
	if relative.length() < 8.0: return
	electric_manual = true
	electric_set_direction(relative)

func electric_direction(origin: Vector2) -> Vector2:
	if lightning_id >= 0: return electric_aim
	if electric_mouse:
		var mouse_dir: Vector2 = (laser_aim_world(get_global_mouse_position()) - origin).normalized()
		if mouse_dir != Vector2.ZERO: return mouse_dir
	return aim.normalized() if aim.length_squared() > 0.001 else Vector2.RIGHT

func electric_clear_target() -> void:
	electric_primary = null
	electric_chain.clear()
	arcs.clear()
	electric_was_active = false

func clear_electric_gestures() -> void:
	electric_clear_target()
	if lightning_id >= 0:
		touch_positions.erase(lightning_id)
		touch_origins.erase(lightning_id)
	lightning_id = -1
	electric_mouse = false
	electric_manual = false
	lightning = false
	electric_aim = aim
	electric_anchor = aim

func electric_candidate(e) -> bool:
	return e != null and e.alive and e != held and e.role != "magnetic"

func electric_score(e, origin: Vector2, direction: Vector2) -> float:
	if not electric_candidate(e): return INF
	var target_point: Vector2=actor_hit_center(e,"electric")
	var offset: Vector2=target_point-origin
	var distance: float=offset.length()
	var alignment: float = offset.normalized().dot(direction) if distance > 0.001 else 1.0
	if distance > ELECTRIC_RANGE or alignment < ELECTRIC_CONE_DOT or not electric_reachable(origin,target_point): return INF
	# Direction is the primary intention; distance resolves nearby alternatives.
	return distance + (1.0-alignment)*450.0

func electric_select(origin: Vector2, direction: Vector2):
	var best = null
	var score: float = INF
	for e in enemies:
		var candidate: float = electric_score(e,origin,direction)
		if candidate < score:
			best = e
			score = candidate
	# Small hysteresis prevents two almost equal robots trading the root each tick.
	if electric_primary in enemies:
		var previous_score: float = electric_score(electric_primary,origin,direction)
		if previous_score < INF and previous_score <= score+55.0: return electric_primary
	return best

func electric_next(current, visited: Array):
	var nearest = null
	var distance: float = ELECTRIC_JUMP
	for e in enemies:
		if not electric_candidate(e) or e in visited: continue
		var from: Vector2=actor_hit_center(current,"electric")
		var to: Vector2=actor_hit_center(e,"electric")
		var d: float=to.distance_to(from)
		if d < distance and electric_reachable(from,to):
			distance = d
			nearest = e
	return nearest

func electric_tick_recovery(e, dt: float) -> void:
	if e.role != "colossus": return
	if e.electric_recovery > 0.0:
		e.electric_recovery = maxf(0.0,e.electric_recovery-dt)
		if e.electric_recovery <= 0.0: e.electric_exposure = 0.0
	elif e.electric <= 0.001:
		e.electric_exposure = 0.0

func electric_apply(e, amount: float, dt: float) -> void:
	# Specialists with insulated circuits do not become indefinitely stun-locked.
	if not combat_accepts(e,"electric"): return
	# Preserve stronger physical stuns; electricity never overwrites them.
	if e.role != "colossus":
		e.stun = maxf(e.stun,ELECTRIC_STUN)
	elif e.electric_recovery <= 0.0:
		e.electric_exposure += dt
		e.stun = maxf(e.stun,ELECTRIC_STUN)
		if e.electric_exposure >= ELECTRIC_BOSS_BUDGET:
			e.electric_recovery = ELECTRIC_BOSS_RECOVERY
	e.electric = 1.0
	hurt(e,electric_damage(e,amount),Vector2.ZERO,false,"electric")

func electric_empty_tip(origin: Vector2, direction: Vector2) -> Vector2:
	var distance: float = 230.0
	for w in walls:
		if not w.alive: continue
		var hit: float = ray_rect(origin,direction,w.rect,distance)
		if hit >= 0.0: distance = minf(distance,hit)
	return origin+direction*distance

func update_electric(origin: Vector2, dt: float) -> void:
	var direction: Vector2 = electric_direction(origin)
	if electric_mouse and lightning_id < 0: electric_set_direction(direction)
	arcs.append(origin)
	electric_chain.clear()
	electric_primary = electric_select(origin,direction)
	var current = electric_primary
	# Snapshot an ordered route before damage so dying conductors can complete this tick.
	for index in range(ELECTRIC_MAX_TARGETS):
		if current == null: break
		electric_chain.append(current)
		arcs.append(actor_hit_center(current,"electric"))
		current = electric_next(current,electric_chain)
	for index in range(electric_chain.size()):
		var e = electric_chain[index]
		electric_apply(e,lightning_dps*dt*pow(ELECTRIC_FALLOFF,index),dt)
	if electric_chain.is_empty():
		arcs.append(electric_empty_tip(origin,direction))
	elif time >= next_electric_fx:
		for index in range(1,arcs.size()):
			burst(arcs[index],Vector2.ZERO,BLUE,2)
		next_electric_fx = time+0.085
	if not electric_was_active or time-last_zap>0.14:
		var pitch: float = randf_range(0.85,1.2)
		sound(zap_sound,-18.0 if electric_chain.is_empty() else -15.0,pitch)
		last_zap = time
	electric_was_active = true

func electric_damage(_target, amount: float) -> float:
	return amount

func electric_reachable(origin: Vector2, destination: Vector2) -> bool:
	var offset: Vector2 = destination-origin
	var distance: float = offset.length()
	if distance < 0.001: return true
	for w in walls:
		if w.alive and ray_rect(origin,offset/distance,w.rect,distance)>=0.0: return false
	return true

func can_grab_target(_target) -> bool:
	return true

func ray_circle(origin: Vector2, direction: Vector2, center: Vector2, radius: float, maximum: float) -> float:
	var offset: Vector2 = origin - center
	var c: float = offset.length_squared() - radius * radius
	if c <= 0.0: return 0.0
	if direction.length_squared() < 0.001: return -1.0
	var b: float = offset.dot(direction)
	var disc: float = b * b - c
	if disc < 0.0: return -1.0
	var hit: float = -b - sqrt(disc)
	return hit if hit >= 0.0 and hit <= maximum else -1.0

func ray_rect(origin: Vector2, direction: Vector2, r: Rect2, maximum: float) -> float:
	var low: float = 0.0
	var high: float = maximum
	for i in range(2):
		if absf(direction[i]) < 0.0001:
			if origin[i] < r.position[i] or origin[i] > r.end[i]: return -1.0
		else:
			var a: float = (r.position[i] - origin[i]) / direction[i]
			var b: float = (r.end[i] - origin[i]) / direction[i]
			low = maxf(low, minf(a, b))
			high = minf(high, maxf(a, b))
			if high < low: return -1.0
	return low

func toggle_grab() -> void:
	sf.toggle()

func update_held(dt: float) -> void:
	sf.carry()
	sf.flights(dt)
	# Ordinary dash-induced secondary impacts stay separate.
	for e in enemies:
		if not e.alive or e == held or e.throw_active or e.hit_pause > 0.0001 or e.stun <= 0 or e.vel.length() < 500: continue
		for other in enemies:
			if other == e or not other.alive or other == held or other.impact_lock > 0: continue
			if other.pos.distance_to(e.pos) < other.radius + e.radius:
				other.impact_lock = 0.25
				hurt(other, e.vel.length() * e.mass * 0.18, e.vel * 0.6 / other.mass)
				impact(other.pos, 0.6, GOLD, enemy_impact_pause(other.kind, 0.6), other, e.vel)
				e.vel *= 0.55
				break

func spawn_wreck(e) -> void:
	if wrecks.size() >= MAX_WRECKS:
		var discard: int = -1
		for i in range(wrecks.size()):
			if not is_same(wrecks[i], sf.held_wreck) and not wrecks[i].get("throw_active", false):
				discard = i
				break
		if discard < 0: return
		wrecks.remove_at(discard)
	var color: Color = Color("687c88")
	if e.kind == 2: color = Color("927d60")
	if e.kind == 3: color = Color("7399a4")
	wrecks.append({"pos": e.pos, "vel": e.vel.limit_length(1500.0), "radius": e.radius, "mass": e.mass, "color": color, "life": WRECK_LIFETIME, "angle": 0.0, "spin": clampf(e.vel.x / 100.0, -9.0, 9.0), "heat": e.heat, "electric": e.electric, "grabbable": e.kind == 2 and e.role != "colossus" and e.role != "magnetic"})

func update_wrecks(dt: float) -> void:
	for i in range(wrecks.size() - 1, -1, -1):
		var w: Dictionary = wrecks[i]
		if not sf.held_wreck.is_empty() and is_same(w, sf.held_wreck): continue
		w.life -= dt
		if w.get("throw_active", false) and w.life > 0.0: continue
		if w.life <= 0.0:
			wrecks.remove_at(i)
			continue
		var v: Vector2 = w.vel
		var p: Vector2 = w.pos
		var r: float = w.radius * 0.55
		v.y += 720.0 * dt
		v *= exp(-dt * 0.45)
		var next: Vector2 = p + v * dt
		if next.y > world_floor - r:
			next.y = world_floor - r
			v.y = -absf(v.y) * 0.28 if absf(v.y) > 70.0 else 0.0
			v.x *= exp(-dt * 7.0)
			w.spin *= exp(-dt * 7.0)
		if next.x < r or next.x > world_size.x - r:
			next.x = clampf(next.x, r, world_size.x - r)
			v.x *= -0.28
		if next.y < r:
			next.y = r
			v.y = absf(v.y) * 0.28
		for wall in walls:
			if not wall.alive or wall.flying: continue
			var rect: Rect2 = wall.rect
			if rect.grow(r).has_point(next) and not rect.grow(r).has_point(p):
				next = p
				v *= -0.24
				break
		w.pos = next
		w.vel = v
		w.angle += w.spin * dt
		w.heat = maxf(0.0, w.heat - dt * 0.4)
		w.electric = maxf(0.0, w.electric - dt * 1.8)

func update_debris(dt: float) -> void:
	for i in range(debris.size() - 1, -1, -1):
		var d: Dictionary = debris[i]
		d.life -= dt
		if d.life <= 0:
			debris.remove_at(i)
			continue
		var v: Vector2 = d.vel
		var p: Vector2 = d.pos
		v.y += 720 * dt
		p += v * dt
		if p.y > world_floor:
			p.y = world_floor
			v.y *= -0.32
			v.x *= 0.7
		d.vel = v
		d.pos = p

func update_bullets(dt: float) -> void:
	for i in range(bullets.size() - 1, -1, -1):
		var b: Dictionary = bullets[i]
		b.life -= dt
		var before: Vector2 = b.pos
		b.pos += b.vel * dt
		if segment_distance(before, b.pos, pos) < PLAYER_R + 4:
			burst(pos, -b.vel * 0.2, BLUE, 3)
			bullets.remove_at(i)
			continue
		if b.life <= 0: bullets.remove_at(i)

func dash_fx_tick(dt: float) -> void:
	dash_fx_clock += dt
	dash_fx_recoil *= exp(-dt * 19.0)
	dash_fx_energy = move_toward(dash_fx_energy, 0.0, dt * 7.0)
	for i in range(dash_fx.size() - 1, -1, -1):
		if dash_fx_clock - float(dash_fx[i].born) >= float(dash_fx[i].life): dash_fx.remove_at(i)
	for i in range(dash_ghosts.size() - 1, -1, -1):
		if dash_fx_clock - float(dash_ghosts[i].born) >= 0.13: dash_ghosts.remove_at(i)

func dash_emit(at: Vector2, direction: Vector2, strength: float, kind: int) -> void:
	if direction.length_squared() < 0.001 or sd_state != 0: return
	var d: Vector2 = direction.normalized()
	var power: float = clampf(strength, 0.2, 1.0)
	if dash_fx.size() >= DASH_FX_LIMIT: dash_fx.pop_front()
	dash_fx.append({"pos": at, "dir": d, "power": power, "kind": kind, "born": dash_fx_clock, "life": 0.19 if kind < 2 else 0.27})
	dash_fx_recoil = (dash_fx_recoil - d * (5.0 if kind < 2 else 14.0) * power).limit_length(19.0)
	dash_fx_energy = maxf(dash_fx_energy, power * (0.4 if kind < 2 else 1.0))

func dash_record_motion(a: Vector2, b: Vector2) -> void:
	var direction: Vector2 = (b - a).normalized()
	var count: int = clampi(ceili(a.distance_to(b) / 55.0), 1, 4)
	for i in range(count):
		if dash_ghosts.size() >= DASH_GHOST_LIMIT: dash_ghosts.pop_front()
		var at: Vector2 = a.lerp(b, float(i) / float(count))
		dash_ghosts.append({"pos": at, "angle": direction.angle() + PI * 0.5, "dir": direction, "born": dash_fx_clock})

func dash_visual_camera_offset() -> Vector2:
	if sd_state != 0: return Vector2.ZERO
	return dash_fx_recoil.limit_length(19.0) * camera_fx_scale

func draw_dash_visuals() -> void:
	# Actual sampled motion only: silhouettes never predict a collision path.
	for ghost in dash_ghosts:
		var fade: float = clampf(1.0 - (dash_fx_clock - float(ghost.born)) / 0.13, 0.0, 1.0)
		var at: Vector2 = ghost.pos
		var d: Vector2 = ghost.dir
		draw_line(at - d * 42.0, at + d * 11.0, Color(1.0, 0.22, 0.12, fade * 0.36), 4.0 + fade * 10.0)
		draw_set_transform(sd_world_to_screen(at), float(ghost.angle), Vector2(0.72, 1.45) * sd_draw_scale())
		draw_charlie_body(self, Color(1.0, 0.68, 0.50, fade * 0.38), Color(0.55, 0.08, 0.10, fade * 0.46), Color(0.95, 0.22, 0.17, fade * 0.44), Color(0.65, 0.10, 0.12, fade * 0.42), Color(1.0, 0.92, 0.78, fade * 0.75))
		draw_set_transform(sd_draw_offset(), 0.0, Vector2.ONE * sd_draw_scale())
	for fx in dash_fx:
		var t: float = clampf((dash_fx_clock - float(fx.born)) / float(fx.life), 0.0, 1.0)
		var fade: float = 1.0 - t
		var at: Vector2 = fx.pos
		var d: Vector2 = fx.dir
		var n: Vector2 = d.orthogonal()
		var p: float = fx.power
		var kind: int = fx.kind
		var hot: Color = Color(0.32, 0.8, 1.0, fade) if kind == 3 else Color(1.0, 0.25, 0.12, fade)
		var core := Color(1.0, 0.93, 0.76, fade)
		var radius: float = (25.0 + t * (100.0 if kind < 2 else 135.0)) * p
		# Sharp directional fragments, without pressure waves.
		var rays: int = 8 if touch_mode else 12
		for i in range(rays):
			var side: float = -1.0 if i % 2 == 0 else 1.0
			var spread: float = (float(i / 2) + 1.0) / float(rays / 2)
			var ray: Vector2 = (d * (0.8 if kind >= 2 else -0.9) + n * side * spread * 0.95).normalized()
			var start: Vector2 = at + ray * radius * (0.25 + t * 0.5)
			var tip: Vector2 = start + ray * (26.0 + 75.0 * fade) * p
			var width: float = 2.0 + fade * 4.0 * p
			draw_world_polygon(PackedVector2Array([start + ray.orthogonal() * width, tip, start - ray.orthogonal() * width]), Color(hot, fade * 0.75))
			if i % 3 == 0: draw_line(start, start.lerp(tip, 0.7), core, 1.5)
		if t < 0.23:
			var size: float = (20.0 if kind < 2 else 32.0) * p * (1.0 - t / 0.23)
			draw_world_polygon(PackedVector2Array([at + d * size * 2.4, at + n * size, at - d * size * 1.5, at - n * size]), Color(hot, fade * 0.8))
			draw_world_polygon(PackedVector2Array([at + d * size * 1.4, at + n * size * 0.45, at - d * size, at - n * size * 0.45]), core)

func draw_environment_feedback() -> void:
	pass

func draw_environment_backdrop(_visible: Rect2) -> void:
	pass

func render_world_bounds() -> Rect2:
	var scale: float=maxf(sd_draw_scale(),0.01)
	return Rect2(-sd_draw_offset()/scale,screen_size()/scale).grow(160.0)

func swept_wall_candidate(start: Vector2,motion: Vector2,bounds: Rect2) -> bool:
	var end: Vector2=start+motion
	# Tolerance covers the solver's accepted boundary epsilon and overlaps.
	return maxf(start.x,end.x)>=bounds.position.x-0.001 and minf(start.x,end.x)<=bounds.end.x+0.001 and maxf(start.y,end.y)>=bounds.position.y-0.001 and minf(start.y,end.y)<=bounds.end.y+0.001

func _draw() -> void:
	var s: Vector2 = screen_size()
	draw_rect(Rect2(Vector2.ZERO, s), Color("111923"))
	draw_set_transform(sd_draw_offset(), 0.0, Vector2.ONE * sd_draw_scale())
	var visible: Rect2=render_world_bounds()
	draw_environment_backdrop(visible)
	draw_rect(Rect2(0, world_floor, world_size.x, world_size.y - world_floor), Color("242b30"))
	draw_line(Vector2(0, world_floor), Vector2(world_size.x, world_floor), Color("65747c"), 3)
	draw_rect(Rect2(Vector2.ZERO, Vector2(world_size.x, world_floor)), Color("4b5d67"), false, 2)
	for w in walls:
		if not w.alive: continue
		var r: Rect2 = w.rect
		if not visible.intersects(r): continue
		var colors: Array[Color] = [Color("846f58"), Color("596775"), Color("42515e")]
		draw_rect(r, Color("303943") if w.fixed else colors[w.material])
		draw_rect(r, Color("596776") if w.fixed else Color("9aabb7"), false, 1)
		var ratio: float = w.hp / w.max
		if ratio < 0.95: draw_rect(Rect2(r.position, Vector2(r.size.x * ratio, 3)), GOLD)
		if w.movable: draw_line(r.position + Vector2(5, 5), r.end - Vector2(5, 5), Color("b7a68a"), 2)
		if w.heat > 0.01:
			draw_circle(w.heat_pos, 4.0 + 7.0 * w.heat, Color(1.0, 0.26, 0.06, w.heat * 0.7))
			draw_circle(w.heat_pos, 2.0, Color(1.0, 0.83, 0.45, w.heat))
	draw_environment_feedback()
	for d in debris:
		var p: Vector2 = d.pos
		var size: float = d.size
		var c: Color = d.color
		c.a = minf(1.0, d.life * 2)
		draw_rect(Rect2(p, Vector2(size, size)), c)
	for w in wrecks:
		draw_wreck(w)
	for b in bullets:
		var shot_color: Color = b.get("color", GOLD)
		if b.get("missile", false):
			var d: Vector2 = b.vel.normalized()
			var n: Vector2 = d.orthogonal()
			draw_world_polygon(PackedVector2Array([b.pos + d * 12.0, b.pos - d * 7.0 + n * 6.0, b.pos - d * 7.0 - n * 6.0]), Color("ffad52"))
			draw_line(b.pos - d * 8.0, b.pos - d * 22.0, RED, 4.0)
		else:
			draw_circle(b.pos, 4.5 if b.has("damage") else 3.0, shot_color)
			draw_line(b.pos, b.pos - b.vel * 0.015, shot_color, 2)
	for e in enemies:
		if e.alive: draw_enemy(e)
	if sd_state == 0: draw_dash_visuals()
	for i in range(trail.size() - 1):
		var alpha: float = 1.0 - float(i) / trail.size()
		draw_line(trail[i], trail[i + 1], Color(1, 0.25, 0.22, alpha * 0.55), alpha * 19 + 1, true)
		if instant_dash and sd_state == 0:
			draw_line(trail[i], trail[i + 1], Color(1.0, 0.72, 0.55, alpha * 0.65), 2.0 + alpha * 2.0, true)
	if fast_flight and trail.size() > 1:
		var direction: Vector2 = vel.normalized()
		var side: Vector2 = direction.orthogonal()
		for i in range(5):
			var offset: Vector2 = side * (float(i) - 2.0) * 8.0
			var front: Vector2 = pos - direction * (20.0 + i * 7.0) + offset
			draw_line(front, front - direction * (24.0 + i * 6.0), Color(1.0, 0.45, 0.35, 0.22), 1.5)
	for r in rings:
		var progress: float = 1.0 - r.life / 0.3
		var color: Color = r.color
		color.a = (1.0 - progress) * 0.8
		draw_arc(r.pos, 6 + r.radius * progress, 0, TAU, 40, color, 2, true)
		if r.hold > 0.0001:
			draw_circle(r.pos, 4.0 + r.radius * 0.045, Color(1.0, 0.88, 0.7, 0.72))
	if laser:
		var origin: Vector2 = laser_eye()
		var pulse: float = 0.5 + 0.5 * sin(time * 95.0)
		draw_line(origin, beam_end, Color(1, 0.12, 0.10, 0.19), 22 + pulse * 5, true)
		draw_line(origin, beam_end, RED, 7 + pulse * 2, true)
		draw_circle(origin, 8 + pulse * 2, Color(1.0, 0.28, 0.12, 0.42))
		draw_line(origin, beam_end, Color("fff3df"), 2, true)
		for contact in laser_contacts:
			draw_circle(contact, 10.0, Color(1.0, 0.28, 0.07, 0.25))
			draw_circle(contact, 5.0, GOLD)
			draw_circle(contact, 2.0, Color("fff3df"))
	if laser and laser_lock != null and laser_lock.alive:
		var lock_pos: Vector2 = laser_lock.pos
		var lock_radius: float = laser_lock.radius + 13.0
		draw_arc(lock_pos, lock_radius, 0.0, TAU, 28, Color(1.0, 0.35, 0.26, 0.8), 2.0, true)
		for i in range(4):
			var direction: Vector2 = Vector2.from_angle(float(i) * PI * 0.5)
			draw_line(lock_pos + direction * lock_radius, lock_pos + direction * (lock_radius + 7.0), RED, 2.0)
	draw_laser_pressure()
	for bolt in laser_bolts:
		var tip: Vector2 = bolt.pos
		var tail: Vector2 = tip - Vector2(bolt.dir) * minf(85.0, LASER_RANGE - float(bolt.left))
		draw_line(tail, tip, Color(1.0, 0.13, 0.08, 0.3), 15.0, true)
		draw_line(tail, tip, RED, 6.0, true)
		draw_line(tail, tip, Color("fff3df"), 2.0, true)
	if lightning:
		for i in range(arcs.size() - 1): draw_arc_lightning(arcs[i], arcs[i + 1], i)
	sd_draw_energy()
	draw_player()
	if sd_state == 0: sf.draw_feedback()
	sf.draw_ballistic_fx()
	draw_set_transform(Vector2.ZERO)

func draw_wreck(w: Dictionary) -> void:
	var p: Vector2 = w.pos
	var r: float = w.radius
	var c: Color = w.color
	c = c.darkened(0.36).lerp(Color("bd5328"), w.heat * 0.8)
	c.a = clampf(w.life, 0.0, 1.0)
	draw_set_transform(sd_world_to_screen(p), w.angle, Vector2.ONE * sd_draw_scale())
	draw_colored_polygon(PackedVector2Array([Vector2(-r * 0.8, -r * 0.4), Vector2(r * 0.6, -r * 0.55), Vector2(r * 0.8, r * 0.2), Vector2(r * 0.3, r * 0.45), Vector2(-r * 0.65, r * 0.4)]), c)
	draw_line(Vector2(-r * 0.45, -r * 0.4), Vector2(r * 0.25, r * 0.35), Color(0.11, 0.13, 0.16, c.a), 3.0)
	if w.electric > 0.01:
		draw_line(Vector2(-r * 0.5, 0.0), Vector2(r * 0.5, -r * 0.2), Color(0.52, 0.87, 1.0, w.electric * c.a), 2.0)
	draw_set_transform(sd_draw_offset(), 0.0, Vector2.ONE * sd_draw_scale())

func draw_enemy(e) -> void:
	var c: Color = Color("687c88")
	if e.kind == 2: c = Color("927d60")
	if e.kind == 3: c = Color("7399a4")
	if e.flash > 0: c = Color("ffe3be")
	c = c.lerp(Color("d45b28"), e.heat * 0.65)
	var r: float = e.radius
	var p: Vector2 = e.pos
	# Mechanical vibration is visual only; collision geometry stays unchanged.
	if e.electric > 0.01:
		p += Vector2(sin(time * 104.0 + e.phase), cos(time * 91.0 + e.phase)) * e.electric * 2.0
	if e.kind == 0 or e.kind == 3:
		draw_world_polygon(PackedVector2Array([p + Vector2(-r, 0), p + Vector2(-r * 0.45, -r * 0.65), p + Vector2(r * 0.45, -r * 0.65), p + Vector2(r, 0), p + Vector2(r * 0.5, r * 0.6), p + Vector2(-r * 0.5, r * 0.6)]), c)
		draw_line(p + Vector2(-r, 0), p + Vector2(-r * 1.5, 4), c, 5)
		draw_line(p + Vector2(r, 0), p + Vector2(r * 1.5, 4), c, 5)
	else:
		draw_rect(Rect2(p - Vector2(r * 0.75, r * 0.7), Vector2(r * 1.5, r * 1.05)), c)
		draw_rect(Rect2(p - Vector2(r * 0.38, r), Vector2(r * 0.76, r * 0.5)), c.lightened(0.15))
		for dx in [-0.55, 0.55]:
			draw_line(p + Vector2(dx * r, 5), p + Vector2(dx * r, r), c, r * 0.35)
	if e.electric > 0.01:
		var a: Vector2 = p + Vector2(-r * 0.7, -r * 0.3)
		var b: Vector2 = p + Vector2(r * 0.6, r * 0.4)
		draw_polyline(PackedVector2Array([a, p + Vector2(4.0, -8.0), p + Vector2(-5.0, 4.0), b]), Color(0.52, 0.87, 1.0, e.electric * 0.85), 1.7)
	draw_rect(Rect2(p - Vector2(8, 4), Vector2(16, 4)), RED if e.stun <= 0 else BLUE)
	draw_rect(Rect2(p - Vector2(r, r + 12), Vector2(r * 2, 3)), Color("252b30"))
	draw_rect(Rect2(p - Vector2(r, r + 12), Vector2(r * 2 * clampf(e.hp / e.max_hp, 0, 1), 3)), GOLD)

func draw_arc_lightning(a: Vector2, b: Vector2, index: int) -> void:
	var length: float = a.distance_to(b)
	if length < 0.001: return
	var direction: Vector2 = (b-a)/length
	var normal: Vector2 = direction.orthogonal()
	var points := PackedVector2Array([a])
	var count: int = clampi(ceili(length/36.0),4,12)
	var amplitude: float = minf(13.0,length*0.12)
	for j in range(1,count):
		var t: float = float(j)/count
		points.append(a.lerp(b,t)+normal*sin(time*92.0+j*7.0+index)*amplitude*sin(t*PI))
	points.append(b)
	var strength: float = pow(ELECTRIC_FALLOFF,index)
	draw_polyline(points,Color(0.2,0.55,1.0,0.28),9.0+4.0*strength,true)
	draw_polyline(points,BLUE,2.8+1.2*strength,true)
	draw_polyline(points,Color.WHITE,1.4,true)
	# Short sparks only on actual contacts; no decorative branches pretending to hit.
	if not electric_chain.is_empty() and index < electric_chain.size():
		var target = electric_chain[index]
		var r: float = minf(target.radius,24.0)
		for k in range(2):
			var d: Vector2 = Vector2.from_angle(time*26.0+index*1.7+k*PI)
			draw_line(b+d*r*0.5,b+d*r,Color(0.62,0.90,1.0,0.8),1.5,true)

# CHARLIE: direct procedural illustration. No textures, sprite sheets or frame assets.
# Animated parameters alter the geometry itself, not a stack of rotated cutouts.
# Rendering only: all motion, collisions, damage and input remain in the power engine.
func charlie_contour(xy: Array, closed: bool=true, tension: float=0.32) -> PackedVector2Array:
	var vertices := PackedVector2Array()
	for i in range(0,xy.size(),2):
		vertices.append(Vector2(float(xy[i]),float(xy[i+1])))
	var n: int=vertices.size()
	var points := PackedVector2Array()
	var count: int=n if closed else n-1
	for i in range(count):
		var a: Vector2=vertices[(i+n-1)%n] if closed or i>0 else vertices[i]
		var b: Vector2=vertices[i]
		var d: Vector2=vertices[(i+1)%n]
		var e: Vector2=vertices[(i+2)%n] if closed or i+2<n else d
		for j in range(4):
			var t: float=float(j)/4.0
			points.append(b.bezier_interpolate(b+(d-a)*tension/3.0,d-(e-b)*tension/3.0,d,t))
	if not closed: points.append(vertices[n-1])
	return points

func charlie_shape(c: CanvasItem, xy: Array, fill: Color, ink: Color, width: float=0.8, tension: float=0.32) -> void:
	var p:=charlie_contour(xy,true,tension)
	if Geometry2D.triangulate_polygon(p).is_empty():
		p=PackedVector2Array()
		for i in range(0,xy.size(),2): p.append(Vector2(float(xy[i]),float(xy[i+1])))
		if Geometry2D.triangulate_polygon(p).is_empty(): return
	c.draw_colored_polygon(p,fill)
	if width>0.0:
		p.append(p[0])
		c.draw_polyline(p,ink,width,true)

func charlie_stroke(c: CanvasItem, xy: Array, hue: Color, width: float=0.6) -> void:
	c.draw_polyline(charlie_contour(xy,false),hue,width,true)

func draw_player() -> void:
	var hover: float=sin(time*3.5)*1.15 if vel.length()<15.0 and not laser else 0.0
	var angle: float=0.0 if laser else visual_angle
	var mirror: float=-1.0 if facing<0 else 1.0
	draw_set_transform(sd_world_to_screen(pos+Vector2(0,hover)),angle,Vector2(mirror,1.0)*sd_draw_scale())
	var flight: float=clampf(vel.length()/maxf(hover_speed,1.0),0.0,1.0)
	draw_charlie_illustration(self,time,flight,1.0 if boost else 0.0,1.0 if lightning else 0.0,laser,1.0,false)
	draw_set_transform(sd_draw_offset(),0.0,Vector2.ONE*sd_draw_scale())

# Existing callers (dash echoes and projections) retain their public signature.
func draw_charlie_body(canvas: CanvasItem, skin: Color, _hair: Color, _shirt: Color, _pants: Color, _eyes: Color) -> void:
	draw_charlie_illustration(canvas,0.0,1.0,1.0,0.0,false,skin.a,true)

func charlie_color(normal: String, echo: String, alpha: float, ghost: bool) -> Color:
	var hue:=Color(echo if ghost else normal)
	hue.a=alpha
	return hue

func draw_charlie_illustration(c: CanvasItem, clock: float, flight: float, dash: float, attack: float, powered: bool, opacity: float, ghost: bool) -> void:
	var ink:=charlie_color("30212b","69202a",opacity,ghost)
	var skin:=charlie_color("ffc38d","ff9c72",opacity,ghost)
	var shade:=charlie_color("d78b6b","b33d39",opacity,ghost)
	var red:=charlie_color("e82d38","f33932",opacity,ghost)
	var red_dark:=charlie_color("aa2535","a32631",opacity,ghost)
	var navy:=charlie_color("35466c","943137",opacity,ghost)
	var navy_dark:=charlie_color("263451","702632",opacity,ghost)
	var gold:=charlie_color("f2ba49","ef6f4d",opacity,ghost)
	var gold_dark:=charlie_color("b97937","a63b33",opacity,ghost)
	var brown:=charlie_color("a95530","a63b33",opacity,ghost)
	var brown_dark:=charlie_color("703728","68252b",opacity,ghost)
	var cream:=charlie_color("ffebc6","ffc58a",opacity,ghost)
	var cream_dark:=charlie_color("d8b58f","d25a46",opacity,ghost)
	var hair:=charlie_color("523028","6b252c",opacity,ghost)
	var hair_light:=charlie_color("88523a","a13a37",opacity,ghost)
	var wave: float=sin(clock*5.2)
	var wave2: float=sin(clock*5.2-1.35)
	var tail: float=6.0*flight+6.0*dash
	var tuck: float=2.5*dash+1.3*flight
	var reach: float=attack*5.0
	var swing: float=sin(clock*3.4)*0.65*(1.0-flight)
	# Cloth: dynamically changing ribbon contours; fixed attachment at the neck.
	charlie_shape(c,[-4,-3,-9,-2,-15-tail,-5+wave,-22-tail,-4+wave,-23-tail,0+wave,-19-tail,-1+wave,-13-tail,3+wave2,-8,2,-3,1],gold,ink)
	charlie_shape(c,[-4,-1,-10,3,-16-tail,5+wave2,-19-tail,7+wave2,-16-tail,11+wave2,-11-tail,9+wave,-7,5,-3,3],gold_dark,ink)
	for k in range(3):
		var y: float=-3.0+float(k)*1.25+wave
		charlie_stroke(c,[-22-tail,y,-24-tail,y+0.2,-25-tail,y+0.5],gold,0.65)
	# Far arm; the entire contour follows a continuous pose.
	charlie_shape(c,[4,-1,7,0,8,4,9+reach,8,10+reach,12,8+reach,14,6+reach,12,6,7,4,4],shade,ink)
	# Legs and boots are redrawn around live joint positions.
	for side in [1,-1]:
		var x: float=float(side)*3.65
		var d: float=tuck+float(side)*swing
		charlie_shape(c,[x-2.1,11,x+2.1,11,x+2.3,15,x+2-d,20,x-1.8-d,20,x-2.2-d,16],skin,ink)
		var z: float=x-d
		charlie_shape(c,[z-2.6,18,z+2.4,18,z+2.9,21,z+4,24.6,z+3.5,26.4,z+1.8,27.1,z-1.2,26.6,z-3,24.5,z-3.1,21],gold,ink)
		charlie_shape(c,[z-3,23.7,z-1.4,25.4,z+1.5,25.9,z+3.8,24.8,z+3.5,26.5,z+1.6,27.2,z-1.4,26.7,z-3,25.2],brown_dark,ink,0.45)
		charlie_stroke(c,[z-2.4,18.9,z-0.7,20,z+2.2,19.3],brown_dark,0.95)
		for j in range(3):
			var yy: float=21.0+float(j)*1.25
			charlie_stroke(c,[z-0.9,yy,z+0.4,yy+0.55,z+1.6,yy],ink,0.42)
	# Shorts and shirt: unified silhouette instead of overlapping cardboard panels.
	charlie_shape(c,[-6.2,7,6.1,7,6.9,12,6.7,15.3,2.1,15.8,0.4,14.8,-0.2,12.6,-1.3,15.6,-5.9,15.6,-6.8,13.7],navy,ink)
	charlie_shape(c,[-6,9,-2,9,-2,12.5,-3.1,15,-5.8,15],navy_dark,ink,0.0)
	charlie_shape(c,[-5,-3,0,-4,5,-3,7.5,-1,9,3.2,6.1,5.1,5.8,4.2,6.4,9.6,2,10.6,-3,10.6,-6.2,9,-6.1,4.4,-8.9,4.8,-9.6,2,-8,-1],red,ink)
	charlie_shape(c,[-5.5,-1,-4.5,0.8,-5,4.5,-3.9,7,-1.8,8.5,1.9,9.9,-3.2,10,-5.8,8.6,-5.9,5],red_dark,ink,0.0)
	# Near arm and hand share one smooth outline; no visible shoulder/elbow seams.
	charlie_shape(c,[-8.7,4.1,-6.2,4.4,-6.6,7.4,-7.2-tuck,10,-6.2-tuck,11.8,-6.9-tuck,13.5,-9.6-tuck,13.5,-10.2-tuck,11.5,-9.3-tuck,9.5,-9.2,6.4],skin,ink)
	charlie_stroke(c,[-8.8-tuck,11.8,-8.6-tuck,12.4,-8.4-tuck,13.0],shade,0.5)
	charlie_shape(c,[-4.5,-6.2,3.8,-6.2,5.1,-4.4,4.1,-1.8,0,-0.5,-4.8,-1.5,-6,-3.6],gold,ink)
	charlie_stroke(c,[-4.5,-4.7,-1,-3.2,2.7,-3.2,4.2,-4.2],gold_dark,0.75)
	# Large face and organic hairline in three-quarter view.
	charlie_shape(c,[-9,-17,-6,-22,1,-23,8,-20,10,-15,9.3,-9,7,-5,2,-3.2,-4,-4,-8.5,-7,-10.2,-11],skin,ink)
	charlie_shape(c,[-9.5,-15,-7.5,-13,-7.4,-9,-4,-5,0.1,-3.8,-4.2,-4.4,-8.7,-7.4,-10,-11],shade,ink,0.0)
	charlie_shape(c,[-10,-19,-6,-23,1,-24,8,-21,10.6,-17,9.8,-13.2,8,-15.4,6.6,-12.4,4.8,-15.8,2.6,-12.8,0.3,-15.8,-1.8,-12.6,-4,-14.1,-5.8,-11,-7.2,-12,-8.5,-9,-10.5,-12],hair,ink)
	charlie_stroke(c,[-8.9,-18,-6.8,-20,-4.2,-20.5],hair_light,0.8)
	charlie_stroke(c,[-0.9,-19,1.8,-18.5,3.8,-20],hair_light,0.7)
	# Bear hat crown and moving ear flaps, with fur as curved silhouettes.
	var flap: float=wave2*(0.45+flight*0.45)
	charlie_shape(c,[-10,-21,-12,-15,-11,-9,-10,-3,-11+flap,1,-8.6+flap,2,-7.3,-2,-7.4,-7,-6.2,-13,-6,-18],brown,ink)
	charlie_shape(c,[8,-20,11,-17,12,-12,11.4,-7,10.4+flap,-1,8.2+flap,-1,8.2,-6,7.4,-11,6.8,-17],brown,ink)
	charlie_shape(c,[-11,-16,-13,-20,-11,-25,-7,-28,-1,-30,5,-29,10,-26,12,-21,10,-17,3,-18,-4,-17],brown,ink)
	charlie_stroke(c,[-10.6,-20,-9.6,-24,-6.2,-27],brown_dark,0.75)
	charlie_stroke(c,[-3.4,-28.5,0.5,-28,4.7,-25.7],brown_dark,0.7)
	charlie_shape(c,[-9.5,-23,-11.7,-25,-10.5,-28.5,-7.6,-29,-5.5,-26,0,-27,5.4,-27.4,6.4,-30.6,9.1,-30.5,11,-28,10.3,-25,12.2,-22.4,11.6,-19,9.3,-17.7,7.5,-18.6,5.3,-17.1,3.1,-18.2,0.7,-16.7,-1.5,-17.6,-4.1,-16.1,-6.5,-17.1,-9.7,-15.8,-11.3,-18.6],cream,ink)
	charlie_shape(c,[-10.5,-21,-9.2,-19.5,-7.7,-19,-6.2,-18,-3,-18.2,-4.1,-16.4,-6.5,-17.3,-9.6,-16.2,-10.9,-18.5],cream_dark,ink,0.0)
	charlie_stroke(c,[-9.7,-26.3,-8.8,-27.5,-7.5,-26.3],brown_dark,0.6)
	charlie_stroke(c,[7.3,-28.3,8.3,-29.2,9.3,-28.2],brown_dark,0.6)
	# Embroidered bear eyes/nose, and fur lining.
	c.draw_circle(Vector2(-3,-22.3),0.73,ink)
	c.draw_circle(Vector2(6.3,-23.1),0.73,ink)
	charlie_shape(c,[0,-21.5,2,-22.2,4,-21.4,3.7,-20.3,1.9,-19.7,0.3,-20.3],brown_dark,ink,0.42)
	charlie_stroke(c,[-4.5,-20.2,-3.6,-20.6,-2.5,-20.7],ink,0.42)
	charlie_stroke(c,[6,-21.1,7.2,-21.5,8.5,-21.4],ink,0.42)
	charlie_stroke(c,[-10,-15,-9.6,-10,-9.5,-6,-8.6,-4],cream,1.85)
	charlie_stroke(c,[10.3,-16,10.8,-12.5,10.2,-9.1,9.8,-7.5],cream,1.8)
	# Existing laser source is (facing*4,-9). Only the eye color changes with power.
	var eye: Color=Color(1.0,0.13,0.16,opacity) if powered else ink
	var blink: float=0.23 if not powered and fposmod(clock,4.7)>4.54 else 1.0
	charlie_stroke(c,[-3,-9-blink,-3.1,-9,-3,-9+blink],eye,1.24)
	charlie_stroke(c,[4,-9-blink,4,-9,4,-9+blink],eye,1.24)
	charlie_stroke(c,[-4.5,-12,-3.2,-12.7,-1.8,-12.2],hair,0.54)
	charlie_stroke(c,[2.8,-12.5,4,-13,5.5,-12.7],hair,0.54)
	charlie_stroke(c,[1,-5.5,2.1,-6.2,3.3,-5.6],ink,0.55)

func sd_clear_ghost() -> void:
	sd_ghost_frames.clear()
	sd_ghost_angle = 0.0
	sd_ghost_clock = 0.0
	sd_ghost_carry = 0.0

func sd_age_ghost(dt: float) -> void:
	sd_ghost_clock += dt
	while not sd_ghost_frames.is_empty():
		if sd_ghost_clock - float(sd_ghost_frames[0]["born"]) < SD_GHOST_LIFE: break
		sd_ghost_frames.pop_front()

func sd_record_ghost(before: Vector2, after: Vector2) -> void:
	var delta: Vector2 = after - before
	var distance: float = delta.length()
	if distance <= 0.001: return
	var direction: Vector2 = delta / distance
	var angle: float = wrapf(direction.angle() + PI / 2.0, -PI, PI)
	# Emit poses at actual sampled positions along the gesture, not along
	# the confirmed attack lines. Never interpolate a gameplay cursor.
	if sd_ghost_frames.is_empty() and sd_ghost_carry <= 0.001:
		sd_ghost_frames.append({"pos": sd_screen_to_world(before), "angle": sd_ghost_angle, "born": sd_ghost_clock})
	var offset: float = SD_GHOST_SPACING - sd_ghost_carry
	while offset <= distance:
		sd_ghost_frames.append({"pos": sd_screen_to_world(before + direction * offset), "angle": angle, "born": sd_ghost_clock})
		if sd_ghost_frames.size() > SD_GHOST_MAX: sd_ghost_frames.pop_front()
		offset += SD_GHOST_SPACING
	sd_ghost_carry = fposmod(sd_ghost_carry + distance, SD_GHOST_SPACING)
	sd_ghost_angle = angle


# Super Dash -- input, physical execution and independent cinematic view.
func sd_option_rect() -> Rect2:
	return Rect2(12, 138, 205, 42)

func sd_button() -> Vector2:
	return left_center() + Vector2(0.0, -168.0)

func sd_draw_scale() -> float:
	if sd_state == 2: return sd_zoom
	return lerpf(presentation_zoom, sd_zoom, sd_mix)

func laser_camera_offset() -> Vector2:
	if laser_fx_strength <= 0.001 or sd_state != 0: return Vector2.ZERO
	var direction: Vector2 = laser_fx_direction.normalized()
	var lateral: Vector2 = direction.orthogonal()
	return (-direction * (4.0 + 4.0 * sin(time * 101.0)) + lateral * sin(time * 137.0) * 9.0) * laser_fx_strength * camera_fx_scale

func sd_draw_offset() -> Vector2:
	# Lock the planning view; lingering impact shake must never move the aim.
	if sd_state == 2: return -sd_origin * sd_zoom
	var origin: Vector2 = presentation_origin().lerp(sd_origin, sd_mix)
	var cinematic: Vector2 = Vector2(sin(sd_fx_clock * 93.0), cos(sd_fx_clock * 117.0)) * sd_shake + sd_kick
	return -origin * sd_draw_scale() + shake_offset * presentation_shake * (1.0 - sd_mix * (1.0 if sd_state == 2 else 0.45)) + cinematic * camera_fx_scale * presentation_shake + (sf.camera_offset() + laser_camera_offset() + dash_visual_camera_offset()) * presentation_shake

func sd_world_to_screen(p: Vector2) -> Vector2:
	return p * sd_draw_scale() + sd_draw_offset()

func sd_screen_to_world(p: Vector2) -> Vector2:
	return (p - sd_draw_offset()) / sd_draw_scale()

func sd_world_dt(dt: float) -> float:
	return dt * 0.1 if sd_state == 2 else dt

func sd_allowed() -> bool:
	return true

func sd_candidate(e) -> bool:
	return e.alive and e != held and not dash_reflects(e)

func sd_notice(value: String) -> void:
	sd_message = value
	sd_message_left = 1.6

func sd_sound(stream: AudioStreamWAV, db: float, pitch: float) -> void:
	if not audio_output_enabled: return
	# Dedicated voices: normal impact throttling cannot swallow selection or combo notes.
	if sd_audio.is_empty():
		for i in range(8):
			var p := AudioStreamPlayer.new()
			add_child(p)
			sd_audio.append(p)
	var player: AudioStreamPlayer = sd_audio[sd_voice % sd_audio.size()]
	sd_voice += 1
	player.stop()
	player.stream = stream
	player.volume_db = db
	player.pitch_scale = pitch
	player.play()

func sd_clear_controls() -> void:
	clear_laser_gestures()
	clear_electric_gestures()
	sf.clear_gesture()
	touch_positions.clear()
	touch_origins.clear()
	left_id = -1
	right_id = -1
	laser_id = -1
	lightning_id = -1
	boost = false
	previous_boost = false
	laser = false
	lightning = false
	charge = 0.0
	segment_wait = false
	segment_direction = Vector2.ZERO
	segment_charge = 0.0
	dash_travel_protected = false
	for p in power_loops: p.stop()

func sd_cancel() -> void:
	if sd_state != 0:
		sd_clear_controls()
		vel = Vector2.ZERO
		fast_flight = false
	sd_state = 0
	sd_charge_time = 0.0
	sd_swipe_ready = false
	sd_tip_world = pos
	sd_stroke.clear()
	sd_clear_ghost()
	sd_reset_drag_filter()
	sd_armed = -1
	sd_pointer = -1
	sd_targets.clear()
	sd_pool.clear()
	sd_index = 0
	sd_plan_left = 0.0
	sd_run_left = 0.0

func sd_toggle() -> void:
	super_dash_enabled = not super_dash_enabled
	if not super_dash_enabled:
		sd_cancel()
		sd_mix = 0.0
		sd_shake = 0.0
		sd_kick = Vector2.ZERO
		sd_crater_left = 0.0
		sd_flash = 0.0

func sd_ground() -> float:
	var ground: float = world_floor - PLAYER_R
	for w in walls:
		if not w.alive or w.flying: continue
		var r: Rect2 = w.rect.grow(PLAYER_R)
		if pos.x >= r.position.x and pos.x <= r.end.x and r.position.y >= pos.y - 0.01:
			ground = minf(ground, r.position.y)
	return ground

func sd_can_start() -> bool:
	if not super_dash_enabled or sd_state != 0 or not sd_allowed(): return false
	if sf.holding():
		sd_notice("SOLTE O OBJETO PRIMEIRO")
		return false
	if sd_ground() - pos.y < 65.0:
		sd_notice("LEVITE ANTES DO SUPER DASH")
		return false
	var available: bool = false
	for e in enemies:
		if sd_candidate(e) and absf(e.pos.x - pos.x) <= SD_RANGE:
			available = true
			break
	if not available:
		sd_notice("SEM ALVOS ALCANCAVEIS")
		return false
	return true

func sd_start_charge() -> bool:
	if not sd_can_start(): return false
	sd_clear_controls()
	sd_state = 4
	sd_charge_time = 0.0
	sd_charge_pulse = 0.0
	sd_swipe_ready = false
	vel = Vector2.ZERO
	visual_angle = 0.0
	sd_sound(dash_sound, -17.0, 0.50)
	return true

func sd_begin() -> bool:
	if sd_state != 4 and not sd_can_start(): return false
	sd_clear_controls()
	sd_state = 1
	sd_hits = 0
	sd_run_left = 2.0
	vel = Vector2.DOWN * 3800.0
	sd_shake = 8.0
	sd_sound(dash_sound, -4.0, 0.78)
	burst(pos, Vector2.UP * 500.0, RED, 24)
	ring(pos, 85.0, RED)
	return true

func sd_input(event: InputEvent) -> bool:
	if event is InputEventKey and event.physical_keycode == KEY_G and super_dash_enabled:
		if event.pressed and not event.echo: sd_start_charge()
		elif not event.pressed and sd_state == 4: sd_begin()
		return true
	if event is InputEventKey and sd_state == 2 and event.physical_keycode == KEY_SPACE:
		if not event.pressed and not sd_targets.is_empty(): sd_execute()
		return true
	if event is InputEventKey and event.pressed and not event.echo:
		if sd_state != 0 and event.physical_keycode == KEY_ESCAPE:
			sd_cancel()
			return true
		if sd_state != 0 and event.physical_keycode == KEY_R:
			reset()
			return true
	var id: int = -1
	var point: Vector2 = Vector2.ZERO
	var pressed: bool = false
	var released: bool = false
	var dragged: bool = false
	var canceled: bool = false
	if event is InputEventScreenTouch:
		id = event.index
		point = event.position
		pressed = event.pressed
		released = not event.pressed
		canceled = event.canceled
	elif event is InputEventScreenDrag:
		id = event.index
		point = event.position
		dragged = true
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		id = -2
		point = event.position
		pressed = event.pressed
		released = not event.pressed
		if released: sd_mouse_block = false
	elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		id = -2
		point = event.position
		dragged = true
	else:
		return sd_state != 0
	if pressed and sd_option_rect().has_point(point):
		sd_ui[id] = true
		if id == -2: sd_mouse_block = true
		return true
	if sd_ui.has(id):
		if released:
			sd_ui.erase(id)
			if not canceled and sd_option_rect().has_point(point): sd_toggle()
		return true
	if id == sd_armed and sd_armed != -1:
		if dragged and sd_state == 4 and point.y - sd_arm_origin.y >= 60.0:
			sd_swipe_ready = true
		if released:
			sd_armed = -1
			if sd_state == 4:
				if not canceled and (sd_swipe_ready or point.y - sd_arm_origin.y >= 60.0): sd_begin()
				else: sd_cancel()
		return true
	if sd_state == 0:
		if super_dash_enabled and pressed and point.distance_to(sd_button()) < 48.0:
			if sd_start_charge():
				sd_armed = id
				sd_arm_origin = point
			if id == -2: sd_mouse_block = true
			return true
		return false
	if id == -2 and pressed: sd_mouse_block = true
	if pressed and Rect2(screen_size().x - 122.0, 12.0, 110.0, 44.0).has_point(point):
		reset()
		return true
	if sd_state != 2: return true
	# The right-hand meteor joystick is a relative virtual mouse during planning.
	if pressed and sd_pointer == -1 and sd_armed == -1 and point.distance_to(right_center()) <= 105.0:
		sd_pointer = id
		sd_reset_drag_filter()
		touch_origins[id] = point
		touch_positions[id] = point
	elif id == sd_pointer and sd_pointer != -1:
		if dragged:
			var previous: Vector2 = touch_positions[id]
			touch_positions[id] = point
			# Every drag sample is processed once, including fast turns between ticks.
			sd_move_tip(sd_filter_drag(point - previous) * SD_DRAG_GAIN)
		if released:
			touch_origins.erase(id)
			touch_positions.erase(id)
			sd_pointer = -1
			sd_reset_drag_filter()
			if canceled: sd_cancel()
			# Neutral/regrip pauses steering; the independent planning timer commits the route.
	return true

func sd_slam() -> void:
	# Leave a tiny separation from the expanded floor before tracing upward.
	pos.y = maxf(PLAYER_R, pos.y - 0.5)
	vel = Vector2.ZERO
	fast_flight = false
	sd_flash = 1.0
	sd_shake = 32.0
	sd_kick = Vector2(0, 21)
	sd_crater = pos + Vector2(0, PLAYER_R)
	sd_crater_left = 1.1
	shake = maxf(shake, 22.0)
	camera_kick = Vector2(0, 10)
	ring(pos, SD_RANGE * 0.72, GOLD)
	ring(pos, 260.0, RED)
	burst(pos + Vector2(0, PLAYER_R), Vector2.UP * 560.0, GOLD, 80)
	burst(pos, Vector2.UP * 310.0, Color("8d8171"), 50)
	burst(pos, Vector2.ZERO, Color("fff0c2"), 30)
	sd_sound(impact_sound, -3.0, 0.56)
	sd_sound(impact_sound, -10.0, 1.05)
	sd_sound(dash_sound, -15.0, 0.62)
	haptic(1.0)
	sd_pool.clear()
	for e in enemies:
		if not sd_candidate(e) or e.pos.distance_to(pos) > SD_RANGE: continue
		if not sd_path_clear(pos, e.pos, false): continue
		if e.kind in [1, 2] and e.role != "colossus" and absf(e.pos.y + e.radius - pos.y - PLAYER_R) < 115.0:
			e.vel.y = -clampf(1550.0 / sqrt(maxf(e.mass, 0.1)), 700.0, 1450.0)
			e.stun = maxf(e.stun, 1.2)
			e.hit_pause = 0.0
			e.attack_windup = 0.0
			burst(e.pos, Vector2.UP * 160.0, GOLD, 5)
		sd_pool.append(e)
	if sd_pool.is_empty():
		sd_notice("SEM ALVOS NESTA AREA")
		sd_cancel()
		return
	var low: Vector2 = pos
	var high: Vector2 = pos
	for e in sd_pool:
		low = low.min(e.pos)
		high = high.max(e.pos)
	var s: Vector2 = screen_size()
	var extent: Vector2 = high - low + Vector2(220.0, 300.0)
	sd_zoom = clampf(minf(s.x / extent.x, s.y / extent.y), 0.50, 1.0)
	var visible: Vector2 = s / sd_zoom
	sd_origin = ((low + high) * 0.5 - Vector2(0, 75) - visible * 0.5).clamp(Vector2.ZERO, (world_size - visible).max(Vector2.ZERO))
	sd_state = 5
	sd_run_left = 0.13
	sd_tip_world = pos
	sd_targets.clear()
	sd_pointer = -1

func sd_start_plan() -> void:
	sd_state = 2
	sd_mix = 1.0
	sd_shake = 0.0
	sd_kick = Vector2.ZERO
	sd_tip_world = pos
	sd_stroke.clear()
	sd_clear_ghost()
	sd_reset_drag_filter()
	sd_plan_left = SD_DURATION
	sd_deadline = Time.get_ticks_msec() + int(SD_DURATION * 1000.0)
	sd_targets.clear()
	sd_pointer = -1

func sd_path_clear(a: Vector2, b: Vector2, all_walls: bool) -> bool:
	var distance: float = a.distance_to(b)
	if distance < 0.01: return true
	var direction: Vector2 = (b - a) / distance
	for w in walls:
		if not w.alive or w.flying: continue
		if not all_walls and not w.fixed and not w.get("laser_only", false): continue
		if ray_rect(a, direction, w.rect.grow(PLAYER_R), distance) >= 0.0: return false
	return true

func sd_select_segment(a: Vector2, b: Vector2) -> float:
	# Return the first contact distance along the actual cursor motion.
	var sweep: Vector2 = b - a
	var length: float = sweep.length()
	if length < 0.001 or sd_targets.size() >= SD_MAX: return -1.0
	var axis: Vector2 = sweep / length
	var first = null
	var nearest: float = INF
	var nearest_center: float = INF
	for e in sd_pool:
		if not sd_candidate(e) or sd_targets.has(e): continue
		var p: Vector2 = sd_world_to_screen(e.pos)
		if not Rect2(Vector2.ZERO, screen_size()).has_point(p): continue
		var r: float = maxf(SD_AIM_MIN_RADIUS, e.radius * sd_draw_scale() + 16.0)
		var hit: float = ray_circle(a, axis, p, r, length)
		if hit < 0.0 or not sd_path_clear(sd_aim_anchor(), e.pos, false): continue
		var center: float = a.distance_to(p)
		if hit < nearest or (is_equal_approx(hit, nearest) and center < nearest_center):
			first = e
			nearest = hit
			nearest_center = center
	if first == null: return -1.0
	sd_targets.append(first)
	sd_sound(zap_sound, -15.0, 0.95 + sd_targets.size() * 0.09)
	ring(first.pos, first.radius + 22.0, Color("ff4848"))
	haptic(0.25)
	return nearest

func sd_execute() -> void:
	if sd_targets.is_empty():
		sd_notice("SEM TRAJETORIA")
		sd_cancel()
		return
	sd_state = 3
	sd_stroke.clear()
	sd_clear_ghost()
	sd_reset_drag_filter()
	sd_shake = maxf(sd_shake, 7.0)
	sd_index = 0
	sd_pointer = -1
	sd_run_left = 5.0
	sd_flash = 0.32
	sd_sound(dash_sound, -7.0, 1.06)
	trail.clear()

func sd_tick(dt: float) -> void:
	dash_travel_protected = false
	if sd_state == 4:
		sd_charge_time += dt
		sd_charge_pulse -= dt
		vel = Vector2.ZERO
		visual_angle = 0.0
		var energy: float = clampf(sd_charge_time / 0.7, 0.0, 1.0)
		sd_shake = maxf(sd_shake, energy * 3.0)
		if sd_charge_pulse <= 0.0:
			sd_charge_pulse = 0.20
			sd_sound(zap_sound, -25.0 + energy * 8.0, 0.65 + energy * 0.6)
			for i in range(5):
				var start: Vector2 = pos + Vector2(randf_range(-65, 65), randf_range(20, 75))
				if debris.size() >= 450: debris.pop_front()
				debris.append({"pos": start, "vel": Vector2(randf_range(-15, 15), -randf_range(160, 340)), "life": 0.6, "size": randf_range(3, 7), "color": GOLD})
		return
	if sd_state == 5:
		sd_run_left -= dt
		boost = false
		if sd_run_left <= 0.0: sd_start_plan()
		return
	if sd_state == 1:
		sd_run_left -= dt
		var ground: float = sd_ground()
		var before: Vector2 = pos
		pos.y = minf(ground, pos.y + 3800.0 * dt)
		dash_travel_protected = before.distance_to(pos) > 0.001
		visual_angle = PI
		boost = true
		fast_flight = true
		sd_add_trail()
		if pos.y >= ground - 0.01: sd_slam()
		elif sd_run_left <= 0.0: sd_cancel()
	elif sd_state == 2:
		boost = false
		sd_age_ghost(dt)
		sd_plan_left = minf(sd_plan_left - dt, float(sd_deadline - Time.get_ticks_msec()) / 1000.0)
		var stick: Vector2 = Vector2.ZERO
		# Touch is event-driven; a stationary finger cannot move the cursor.
		if sd_pointer == -1 and not touch_mode:
			stick = Vector2(float(Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT)) - float(Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT)), float(Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN)) - float(Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP))).limit_length(1.0)
		sd_steer(stick, dt)
		if sd_plan_left <= 0.0: sd_execute()
	elif sd_state == 3:
		sd_run_left -= dt
		if sd_run_left <= 0.0:
			sd_finish()
			return
		while sd_index < sd_targets.size() and not sd_candidate(sd_targets[sd_index]):
			sd_index += 1
		if sd_index >= sd_targets.size():
			sd_finish()
			return
		var e = sd_targets[sd_index]
		var target_point: Vector2=actor_hit_center(e,"dash")
		var target_radius: float=actor_hit_radius(e,"dash")
		var direction: Vector2=(target_point-pos).normalized()
		var travel: float=minf(SD_SPEED*dt,pos.distance_to(target_point))
		var contact: float=maxf(0.0,pos.distance_to(target_point)-target_radius-PLAYER_R)
		var reach: float = minf(travel, contact)
		var blocked: float = INF
		var wall_hit: Dictionary = {}
		var shield = null
		if reach > 0.001:
			for w in walls:
				if not w.alive or w.flying: continue
				var hit: float = ray_rect(pos, direction, w.rect.grow(PLAYER_R), reach)
				if hit >= 0.0 and hit < blocked:
					blocked = hit
					wall_hit = w
			for actor in enemies:
				if not actor.alive or not dash_reflects(actor): continue
				var hit: float = 0.0 if pos.distance_to(actor.pos) <= actor.radius + PLAYER_R else ray_circle(pos, direction, actor.pos, actor.radius + PLAYER_R, reach)
				if hit >= 0.0 and hit < blocked:
					blocked = hit
					shield = actor
		if blocked < INF:
			var before: Vector2 = pos
			pos += direction * maxf(0.0, blocked - 0.5)
			if shield != null:
				reflect_magnetic(shield, direction, before)
				sd_notice("ESCUDO MAGNETICO")
			elif not wall_hit.is_empty() and not wall_hit.fixed and not wall_hit.get("laser_only", false):
				wall_hit.hp -= 480.0
				if wall_hit.hp <= 0.0:
					break_wall(wall_hit, direction, meteor_speed)
					return
			sd_notice("TRAJETORIA BLOQUEADA")
			sd_cancel()
			return
		var before: Vector2 = pos
		pos += direction * reach
		pos = pos.clamp(Vector2(PLAYER_R, PLAYER_R), Vector2(world_size.x - PLAYER_R, world_floor - PLAYER_R))
		vel = direction * SD_SPEED
		boost = true
		fast_flight = true
		dash_travel_protected = before.distance_to(pos) > 0.001
		visual_angle = wrapf(direction.angle() + PI / 2.0, -PI, PI)
		sd_add_trail()
		if pos.distance_to(target_point)<=target_radius+PLAYER_R+0.5:
			e.impact_lock = 0.22
			hurt(e, SD_DAMAGE, direction * 1720.0 / maxf(e.mass, 0.1),false,"dash")
			sd_hits += 1
			sd_index += 1
			sd_flash = 0.65
			sd_shake = maxf(sd_shake, 15.0)
			sd_kick = -direction * 15.0
			shake = maxf(shake, 13.0)
			camera_kick = -direction * 8.0
			ring(e.pos, 115.0, GOLD)
			burst(e.pos, direction * 520.0, GOLD, 26)
			burst(e.pos, direction * 220.0, Color("fff0c2"), 12)
			ring(e.pos, 175.0, RED)
			sd_sound(impact_sound, -5.0, 0.78 + float(sd_hits % 4) * 0.09)
			sd_sound(dash_sound, -17.0, 1.22)
			haptic(0.8)
			if sd_index >= sd_targets.size(): sd_finish()

func sd_stick_throttle(magnitude: float) -> float:
	var normalized: float = clampf((magnitude - SD_STICK_DEADZONE) / (1.0 - SD_STICK_DEADZONE), 0.0, 1.0)
	return normalized

# Connect-the-dots: an independent freehand stroke and an ordered straight route.
func sd_aim_anchor() -> Vector2:
	for i in range(sd_targets.size() - 1, -1, -1):
		if sd_candidate(sd_targets[i]): return sd_targets[i].pos
	return pos

func sd_aim_screen() -> Vector2:
	# The cursor is never attached to, or repositioned by, a robot.
	return sd_world_to_screen(sd_tip_world)

# Confirmed points alone define execution geometry. The drawn detours are not
# part of the attack route and are discarded as soon as a robot is captured.
func sd_confirmed_screen_points() -> PackedVector2Array:
	var points := PackedVector2Array([sd_world_to_screen(pos)])
	for e in sd_targets:
		if sd_candidate(e): points.append(sd_world_to_screen(e.pos))
	return points

func sd_stroke_screen_points() -> PackedVector2Array:
	var points := PackedVector2Array([sd_world_to_screen(sd_aim_anchor())])
	for point in sd_stroke:
		points.append(sd_world_to_screen(point))
	return points

# All input devices feed the same relative pointer motion. Capture commits
# a connection; it never consumes the rest of the gesture or repositions the pen.
# Small variations are absorbed in a spatial corridor around the current
# direction. No time interpolation, queued motion or target-dependent state.
func sd_reset_drag_filter() -> void:
	sd_drag_axis = Vector2.ZERO
	sd_drag_residual = Vector2.ZERO
	sd_drag_last_side = 0.0
	sd_drag_turn_evidence = 0.0

func sd_filter_drag(delta: Vector2) -> Vector2:
	if delta.length_squared() <= 0.000001: return Vector2.ZERO
	# Unmistakable deliberate turns stay immediate, with no target dependence.
	if delta.length() >= SD_DRAG_FAST:
		var direction: Vector2 = delta.normalized()
		# A large lateral displacement in a single event is an intentional
		# sweep, not micro-jitter. Preserve that full sample immediately.
		if sd_drag_axis == Vector2.ZERO or direction.dot(sd_drag_axis) < SD_DRAG_TURN_DOT or absf(delta.cross(sd_drag_axis)) >= SD_DRAG_CURVE_EVIDENCE:
			sd_reset_drag_filter()
			sd_drag_axis = direction
			return delta
	var pending: Vector2 = sd_drag_residual + delta
	if sd_drag_axis == Vector2.ZERO:
		if pending.length() <= SD_DRAG_REST:
			sd_drag_residual = pending
			return Vector2.ZERO
		sd_drag_axis = pending.normalized()
		sd_drag_residual = Vector2.ZERO
		return pending
	var along: float = pending.dot(sd_drag_axis)
	var normal: Vector2 = sd_drag_axis.orthogonal()
	var side: float = delta.dot(normal)
	if along < -SD_DRAG_REVERSE:
		sd_reset_drag_filter()
		sd_drag_axis = pending.normalized()
		return pending
	# Alternating lateral deviations cancel, even outside V15's corridor.
	# Consistent lateral intent gradually restores the actual turning angle.
	# There is no accumulated sideways displacement to dump in a single jump.
	if absf(side) <= 0.001:
		sd_drag_last_side = 0.0
		sd_drag_turn_evidence = 0.0
	else:
		if sd_drag_last_side * side > 0.0:
			sd_drag_turn_evidence = minf(SD_DRAG_CURVE_EVIDENCE, sd_drag_turn_evidence + absf(side))
		else:
			sd_drag_turn_evidence = 0.0
		sd_drag_last_side = side
	var weight: float = smoothstep(0.0, SD_DRAG_CURVE_EVIDENCE, sd_drag_turn_evidence)
	var forward: float = along if along > SD_DRAG_MICRO else 0.0
	var accepted: Vector2 = sd_drag_axis * forward + normal * side * weight
	# Keep only subthreshold longitudinal precision input, never lateral debt.
	sd_drag_residual = sd_drag_axis * (along - forward)
	if weight > 0.001 and accepted.length_squared() > 0.000001:
		sd_drag_axis = sd_drag_axis.lerp(delta.normalized(), SD_DRAG_AXIS_ADAPT * weight).normalized()
	return accepted

func sd_move_tip(delta: Vector2) -> void:
	var before: Vector2 = sd_aim_screen()
	var after: Vector2 = (before + delta).clamp(Vector2.ZERO, screen_size())
	if before.distance_to(after) <= 0.001: return
	var start: Vector2 = before
	var axis: Vector2 = (after - before).normalized()
	# A single fast drag may cross several targets. Process them in encounter order.
	while sd_targets.size() < SD_MAX and start.distance_to(after) > 0.001:
		var hit: float = sd_select_segment(start, after)
		if hit < 0.0: break
		start += axis * hit
		sd_stroke.clear()
	# Preserve exact pointer motion, including the remainder after a capture.
	sd_tip_world = sd_screen_to_world(after)
	# Observe the actual cursor path without influencing input or capture.
	sd_record_ghost(before, after)
	if sd_stroke.is_empty() and sd_aim_anchor().distance_to(sd_tip_world) < 0.01: return
	sd_stroke.append(sd_tip_world)
	# Bound visual history only; it never participates in hit detection or execution.
	if sd_stroke.size() > 512: sd_stroke.remove_at(0)

func sd_steer(stick: Vector2, dt: float) -> void:
	# Keyboard fallback: direct velocity, no inertia or target-dependent behavior.
	var command: Vector2 = stick.limit_length(1.0)
	var magnitude: float = command.length()
	if magnitude <= SD_STICK_DEADZONE or dt <= 0.0: return
	sd_move_tip(command.normalized() * SD_TIP_SPEED * sd_stick_throttle(magnitude) * dt)

func sd_add_trail() -> void:
	trail.push_front(pos)
	if trail.size() > 15: trail.pop_back()

func sd_finish() -> void:
	var protected_travel: bool = dash_travel_protected
	if sd_hits > 0:
		sd_notice("SUPER DASH  /  %d IMPACTOS" % sd_hits)
		sd_sound(impact_sound, -13.0, 0.64)
		sd_flash = 0.28
	sd_cancel()
	dash_travel_protected = protected_travel

func sd_world_update(dt: float, real_dt: float) -> void:
	update_enemies(dt)
	sf.flights(dt)
	update_debris(dt)
	update_wrecks(dt)
	update_bullets(dt)
	update_power_audio(dt)
	for w in walls:
		if w.alive: w.heat = maxf(0.0, w.heat - dt * 0.55)
	for i in range(rings.size() - 1, -1, -1):
		rings[i].life -= dt
		rings[i].hold = maxf(0.0, rings[i].hold - dt)
		if rings[i].life <= 0.0: rings.remove_at(i)
	for i in range(enemies.size() - 1, -1, -1):
		if not enemies[i].alive: enemies.remove_at(i)
	update_camera(real_dt)
	queue_redraw()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		presentation_pointer = -1
		presentation_mouse = false
		presentation_pressed_choice = -1
		clear_laser_gestures()
		clear_electric_gestures()
		if sf.touch_id >= 0:
			touch_positions.erase(sf.touch_id)
			touch_origins.erase(sf.touch_id)
		sf.clear_gesture()
		if laser_id >= 0:
			touch_positions.erase(laser_id)
			touch_origins.erase(laser_id)
		laser_id = -1
		laser = false
		if sd_state != 0 or sd_armed != -1: sd_cancel()
		sd_mix = 0.0
		sd_ui.clear()
		sd_mouse_block = false

func sd_draw_energy() -> void:
	if sd_state == 4:
		var power: float = clampf(sd_charge_time / 0.7, 0.0, 1.0)
		for i in range(3):
			var phase: float = fposmod(sd_fx_clock * (1.4 + i * 0.3) + i * 0.33, 1.0)
			draw_arc(pos, 22.0 + phase * (42.0 + power * 25.0), 0, TAU, 36, Color(1.0, 0.48, 0.19, (1.0 - phase) * (0.25 + power * 0.55)), 2.0 + power * 2.0)
		for i in range(12):
			var t: float = fposmod(sd_fx_clock * (1.2 + float(i % 4) * 0.25) + float(i) / 12.0, 1.0)
			var p: Vector2 = pos + Vector2(sin(float(i) * 2.4) * (35.0 + power * 25.0), 65.0 - t * 155.0)
			draw_line(p, p + Vector2(0, 12.0 + power * 16.0), Color(1.0, 0.78, 0.34, (1.0 - t) * 0.9), 3.0)
		draw_circle(pos, 28.0 + power * 13.0, Color(1.0, 0.35, 0.14, 0.15 + power * 0.12))
	if sd_state in [1, 3] and vel.length() > 0.1:
		var dir: Vector2 = vel.normalized()
		draw_line(pos - dir * 12.0, pos - dir * 110.0, Color(1.0, 0.32, 0.16, 0.55), 25.0)
		draw_line(pos, pos - dir * 70.0, Color("fff0c2"), 6.0)
	if sd_crater_left > 0.0:
		var progress: float = 1.0 - sd_crater_left / 1.1
		var radius: float = 30.0 + 720.0 * progress
		var points := PackedVector2Array()
		for i in range(41):
			var angle: float = float(i) / 40.0 * TAU
			points.append(sd_crater + Vector2(cos(angle) * radius, sin(angle) * radius * 0.16))
		draw_polyline(points, Color(1.0, 0.62, 0.28, (1.0 - progress) * 0.92), 5.0)
		for i in range(7):
			var x: float = float(i - 3) * 48.0
			draw_polyline(PackedVector2Array([sd_crater + Vector2(x, 0), sd_crater + Vector2(x + 15, 7), sd_crater + Vector2(x + 4, 14)]), Color(0.17, 0.12, 0.09, (1.0 - progress) * 0.85), 3.0)

# At large map coordinates, triangulate relative to the first vertex. This
# preserves the exact world shape and avoids catastrophic area cancellation
# in Godot's polygon tessellator. Only truly degenerate effects are skipped.
func draw_world_polygon(points: PackedVector2Array, hue: Color) -> void:
	if points.size()<3: return
	var anchor: Vector2=points[0]
	var local:=PackedVector2Array()
	for p in points: local.append(p-anchor)
	if Geometry2D.triangulate_polygon(local).is_empty(): return
	draw_set_transform(sd_world_to_screen(anchor),0.0,Vector2.ONE*sd_draw_scale())
	draw_colored_polygon(local,hue)
	draw_set_transform(sd_draw_offset(),0.0,Vector2.ONE*sd_draw_scale())
