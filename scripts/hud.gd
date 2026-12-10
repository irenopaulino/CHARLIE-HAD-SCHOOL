extends Node2D

@onready var game = get_parent().get_parent()
var font: Font = ThemeDB.fallback_font

func _process(_dt: float) -> void:
	queue_redraw()

func label(at: Vector2, value: String, size: int = 18, color: Color = Color.WHITE) -> void:
	draw_string(font, at, value, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)

func center_label(at: Vector2, value: String, size: int = 14, color: Color = Color.WHITE) -> void:
	var width: float = font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	label(at + Vector2(-width * 0.5, size * 0.32), value, size, color)

func _draw() -> void:
	if not is_instance_valid(game): return
	if game.sd_state == 2:
		draw_super_dash()
		return
	var s: Vector2 = get_viewport_rect().size
	draw_rect(Rect2(12, 12, 340, 118), Color(0.04, 0.06, 0.09, 0.87))
	label(Vector2(25, 39), "METEORO  /  GODOT 4.5", 23)
	label(Vector2(25, 61), "LABORATORIO DE PODER INFINITO", 13, Color("9aabb9"))
	label(Vector2(25, 85), "ONDA %d    ALVOS %d    DERROTADOS %d" % [game.wave, game.enemies.size(), game.kills], 15)
	var speed: int = roundi(game.vel.length())
	label(Vector2(25, 111), "%04d u/s    %s" % [speed, "METEORO" if game.boost else "LEVITACAO"], 17, Color("ff786d") if game.boost else Color("b6dbea"))
	draw_rect(Rect2(s.x - 232, 12, 100, 44), Color(0.14, 0.18, 0.23, 0.95))
	draw_rect(Rect2(s.x - 122, 12, 110, 44), Color(0.14, 0.18, 0.23, 0.95))
	center_label(Vector2(s.x - 182, 34), "+ INIMIGOS")
	center_label(Vector2(s.x - 67, 34), "REINICIAR")
	if game.touch_mode:
		draw_joystick(game.left_center(), game.left_id, "LEVITAR", Color("b7d9e6"))
		draw_joystick(game.right_center(), game.right_id, "METEORO", Color("ff6c62"))
		draw_power(game.button_center(0), "LASER", game.laser, Color("ff6c62"))
		draw_power(game.button_center(1), "RAIO", game.lightning, Color("87dfff"))
		draw_power(game.button_center(2), "LANCAR" if game.held != null or game.held_wall >= 0 else "AGARRAR", game.held != null or game.held_wall >= 0, Color("ffc079"))
		center_label(Vector2(s.x / 2, s.y - 24), "Arraste os poderes para mirar  /  Force o analógico direito para acelerar", 14, Color("c3d1dd"))
	else:
		draw_rect(Rect2(12, s.y - 43, s.x - 24, 31), Color(0.04, 0.06, 0.09, 0.9))
		center_label(Vector2(s.x / 2, s.y - 27), "WASD / SETAS: levitar   SHIFT / ESPACO: meteoro   MOUSE E: laser   MOUSE D: raio   E: agarrar/lancar   N: onda   R: reiniciar", 15)
	# Minimap, useful for locating the remaining robots.
	var map := Rect2(s.x - 232, 65, 220, 69)
	draw_rect(map, Color(0.04, 0.06, 0.09, 0.86))
	draw_rect(map, Color("52616e"), false, 1)
	var p: Vector2 = map.position + game.pos / game.SIZE * map.size
	draw_circle(p, 3.5, Color.WHITE)
	for e in game.enemies:
		if e.alive: draw_circle(map.position + e.pos / game.SIZE * map.size, 2.0, Color("ff7569"))
	if game.held != null or game.held_wall >= 0:
		center_label(Vector2(s.x / 2, 26), "OBJETO CAPTURADO — E / AGARRAR PARA LANCAR", 16, Color("ffc079"))
	if game.enemies.is_empty():
		center_label(Vector2(s.x / 2, 90), "ARENA LIMPA  /  PROXIMA ONDA", 22, Color("ffc079"))
	draw_fullscreen_control()
	draw_dash_option()
	draw_super_dash()

func draw_dash_option() -> void:
	var rect: Rect2 = game.dash_option_rect()
	draw_rect(rect, Color("375448") if game.segmented_dash else Color("35424e"))
	draw_rect(rect, Color("9eabb9"), false, 1.0)
	center_label(rect.get_center(), "DASH SEQUENCIAL: ON" if game.segmented_dash else "DASH SEQUENCIAL: OFF", 14)

func draw_fullscreen_control() -> void:
	var rect: Rect2 = game.fullscreen_rect()
	draw_rect(rect, Color("35424e"))
	draw_rect(rect, Color("9eabb9"), false, 1.0)
	var active: bool = game.is_fullscreen()
	center_label(rect.get_center(), "SAIR DA TELA" if active else "TELA CHEIA", 14)
	var hint: String = game.display_hint()
	if not hint.is_empty():
		var s: Vector2 = get_viewport_rect().size
		draw_rect(Rect2(s.x * 0.5 - 250, 160, 500, 42), Color(0.04, 0.06, 0.09, 0.95))
		center_label(Vector2(s.x * 0.5, 181), hint, 15, Color("ffc079"))

func draw_joystick(base: Vector2, id: int, title: String, color: Color) -> void:
	var c: Vector2 = base
	if id >= 0 and game.touch_origins.has(id): c = game.touch_origins[id]
	var fill := Color(color, 0.10)
	draw_circle(c, 70, fill)
	draw_arc(c, 70, 0, TAU, 48, Color(color, 0.6), 2, true)
	draw_circle(c + game.joy(id) * 66, 24, Color(color, 0.65))
	center_label(c + Vector2(0, -87), title, 14, color)

func draw_power(c: Vector2, title: String, active: bool, color: Color) -> void:
	draw_circle(c, 43, Color(color, 0.5 if active else 0.13))
	draw_arc(c, 43, 0, TAU, 48, color, 2, true)
	center_label(c, title, 13, color.lightened(0.25))

func draw_super_dash() -> void:
	var s: Vector2 = get_viewport_rect().size
	var rect: Rect2 = game.sd_option_rect()
	if game.sd_state == 2:
		draw_rect(Rect2(Vector2.ZERO, s), Color(0.03, 0.05, 0.10, 0.19))
		var last: Vector2 = game.sd_world_to_screen(game.pos)
		for i in range(game.sd_targets.size()):
			var e = game.sd_targets[i]
			if not e.alive: continue
			var p: Vector2 = game.sd_world_to_screen(e.pos)
			draw_line(last, p, Color(1.0, 0.32, 0.22, 0.26), 12.0, true)
			draw_line(last, p, Color("ffc079"), 3.0, true)
			last = p
		for e in game.sd_pool:
			if not game.sd_candidate(e): continue
			var p: Vector2 = game.sd_world_to_screen(e.pos)
			var index: int = game.sd_targets.find(e)
			var radius: float = maxf(18.0, e.radius * game.sd_draw_scale() + 7.0)
			if index >= 0:
				draw_circle(p, radius, Color(1.0, 0.65, 0.22, 0.24))
				draw_arc(p, radius, 0.0, TAU, 32, Color("ffc079"), 3.0, true)
				center_label(p + Vector2(0, -radius - 12.0), str(index + 1), 18, Color("ffc079"))
			else:
				draw_circle(p, radius, Color(0.85, 0.91, 1.0, 0.12))
		# Preview the actual stick motion as a moving comet, not a laser from the last target.
		var count: int = game.sd_preview_trail.size()
		for i in range(1, count):
			var t: float = float(i) / float(count)
			var a: Vector2 = game.sd_world_to_screen(game.sd_preview_trail[i - 1])
			var b: Vector2 = game.sd_world_to_screen(game.sd_preview_trail[i])
			draw_line(a, b, Color(1.0, 0.45, 0.20, t * 0.38), 5.0 + t * 20.0, true)
			draw_line(a, b, Color(1.0, 0.84, 0.48, t * 0.82), 2.0 + t * 5.0, true)
		var cursor: Vector2 = game.sd_world_to_screen(game.sd_cursor)
		var forward: Vector2 = game.sd_preview_dir
		var side: Vector2 = forward.orthogonal()
		draw_circle(cursor, 23.0, Color(1.0, 0.40, 0.16, 0.26))
		draw_colored_polygon(PackedVector2Array([cursor + forward * 19.0, cursor - forward * 11.0 + side * 10.0, cursor - forward * 24.0, cursor - forward * 11.0 - side * 10.0]), Color("ffc079"))
		draw_circle(cursor + forward * 5.0, 7.0, Color("fff0c2"))
		if game.touch_mode: draw_joystick(game.right_center(), game.sd_pointer, "PASSE PELOS ROBOS", Color("ff786d"))
		draw_rect(Rect2(s.x * 0.5 - 190, 12, 380, 66), Color(0.03, 0.05, 0.08, 0.91))
		center_label(Vector2(s.x * 0.5, 29), "SUPER DASH  /  PASSE PERTO DOS ROBOS", 17, Color("ffc079"))
		draw_rect(Rect2(s.x * 0.5 - 165, 46, 330, 7), Color("39414b"))
		draw_rect(Rect2(s.x * 0.5 - 165, 46, 330 * clampf(game.sd_plan_left / game.SD_DURATION, 0.0, 1.0), 7), Color("ffc079"))
		center_label(Vector2(s.x * 0.5, 65), "%d/10   %.1fs  /  SOLTE PARA EXECUTAR" % [game.sd_targets.size(), maxf(0.0, game.sd_plan_left)], 13)
	else:
		if game.super_dash_enabled:
			var p: Vector2 = game.sd_button()
			draw_circle(p, 47.0, Color(0.12, 0.16, 0.21, 0.94))
			draw_arc(p, 46.0, 0.0, TAU, 40, Color("ffc079"), 2.0, true)
			center_label(p - Vector2(0, 8), "SUPER", 15, Color("ffc079"))
			center_label(p + Vector2(0, 9), "DASH  INF", 14)
			center_label(p + Vector2(0, 57), "SEGURE + SWIPE / G", 12)
		if game.sd_state == 4:
			center_label(Vector2(s.x * 0.5, 110), "ENERGIA  /  %d%%" % roundi(clampf(game.sd_charge_time / 0.7, 0.0, 1.0) * 100.0), 22, Color("ffc079"))
		if game.sd_state == 3:
			center_label(Vector2(s.x * 0.5, 110), "SUPER DASH  /  %d IMPACTOS" % game.sd_hits, 25, Color("ffc079"))
		if game.sd_message_left > 0.0:
			center_label(Vector2(s.x * 0.5, s.y * 0.20), game.sd_message, 20, Color("ffc079"))
	if game.sd_flash > 0.0:
		draw_rect(Rect2(Vector2.ZERO, s), Color(1.0, 0.56, 0.30, game.sd_flash * 0.13))
		draw_rect(Rect2(3, 3, s.x - 6, s.y - 6), Color(1.0, 0.45, 0.25, game.sd_flash * 0.6), false, 4.0)
	draw_rect(rect, Color("654734") if game.super_dash_enabled else Color("35424e"))
	draw_rect(rect, Color("9eabb9"), false, 1.0)
	center_label(rect.get_center(), "SUPER DASH: ON" if game.super_dash_enabled else "SUPER DASH: OFF", 14)
