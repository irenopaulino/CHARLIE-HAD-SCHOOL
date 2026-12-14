extends RefCounted

var pos: Vector2
var vel: Vector2 = Vector2.ZERO
var kind: int
var hp: float
var max_hp: float
var mass: float
var radius: float
var attack: float = 0.0
var attack_windup: float = 0.0
# Fair scheduler: time spent eligible but waiting for an attack slot.
var attack_wait: float = 0.0
var attack_aim: Vector2 = Vector2.RIGHT
var impact_lock: float = 0.0
var hit_pause: float = 0.0
var heat: float = 0.0
var electric: float = 0.0
var electric_exposure: float = 0.0
var electric_recovery: float = 0.0
var stun: float = 0.0
var flash: float = 0.0
var phase: float = 0.0
var alive: bool = true
var throw_active: bool = false
var throw_hits: Dictionary = {}
# Campaign metadata; the lab keeps the default role and behavior.
var role: String = ""
# Persistent thermal latch for the authored two-power challenge.
var seal_hp: float = 0.0
# Only the authored campaign Colossus opts into layered boss combat.
var boss_layer: int = -1
var boss_layer_hp: float = 0.0
var boss_pattern: int = 0
var boss_attack_mode: String = ""
var boss_lane_y: float = 0.0
var boss_core_ready: bool = false
var boss_core_impacts: int = 0
var encounter: int = -1
# Authored formation metadata; no references to other actors are retained.
var squad_id: int = -1
var squad_slot: int = -1
var region: Rect2 = Rect2()

func _init(p: Vector2, k: int) -> void:
	pos = p
	kind = k
	var health_values: Array[float] = [65.0, 115.0, 260.0, 90.0]
	var masses: Array[float] = [0.7, 1.6, 4.5, 0.9]
	var radii: Array[float] = [17.0, 24.0, 36.0, 19.0]
	hp = health_values[k]
	max_hp = hp
	mass = masses[k]
	radius = radii[k]
	phase = randf() * TAU
	attack = randf_range(0.2, 1.8)
