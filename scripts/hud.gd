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
		draw_joystick(game.right_center(), game.right_id, "DASH %d" % roundi(game.instant_dash_speed) if game.instant_dash else "METEORO", Color("ff6c62"))
		draw_power(game.button_center(0), "LASER", game.laser, Color("ff6c62"))
		center_label(game.button_center(0) + Vector2(0, 55), "SWIPE RAPIDO: 3 TIROS", 11, Color("ffc079"))
		draw_power(game.button_center(1), "RAIO", game.lightning, Color("87dfff"))
		draw_power(game.button_center(2), "PRESO" if game.sf.holding() else ("CAPTURAR" if game.sf.armed() else "AGARRAR"), game.sf.holding() or game.sf.armed(), Color("ffc079"))
		center_label(Vector2(s.x / 2, s.y - 24), ("Arraste os poderes para mirar  /  DASH: velocidade fixa" if game.instant_dash else "Arraste os poderes para mirar  /  Force o analógico direito para acelerar"), 14, Color("c3d1dd"))
	else:
		draw_rect(Rect2(12, s.y - 43, s.x - 24, 31), Color(0.04, 0.06, 0.09, 0.9))
		center_label(Vector2(s.x / 2, s.y - 27), "WASD / SETAS: levitar   SHIFT / ESPACO: meteoro   MOUSE E: laser / swipe: rajada   MOUSE D: raio   E: agarrar/largar; E + mover mouse: lancar   N: onda   R: reiniciar", 15)
	# Minimap, useful for locating the remaining robots.
	var map := Rect2(s.x - 232, 65, 220, 69)
	draw_rect(map, Color(0.04, 0.06, 0.09, 0.86))
	draw_rect(map, Color("52616e"), false, 1)
	var p: Vector2 = map.position + game.pos / game.SIZE * map.size
	draw_circle(p, 3.5, Color.WHITE)
	for e in game.enemies:
		if e.alive: draw_circle(map.position + e.pos / game.SIZE * map.size, 2.0, Color("ff7569"))
	if game.sf.holding():
		center_label(Vector2(s.x / 2, 26), "CLIQUE: LARGAR / SWIPE: LANCAR / DASH: SMASH", 16, Color("ffc079"))
	if game.enemies.is_empty():
		center_label(Vector2(s.x / 2, 90), "ARENA LIMPA  /  PROXIMA ONDA", 22, Color("ffc079"))
	draw_fullscreen_control()
	draw_dash_option()
	draw_super_dash()
	draw_presentation()

func draw_dash_option() -> void:
	var rect: Rect2 = game.dash_option_rect()
	draw_rect(rect, Color("375448") if game.segmented_dash else Color("35424e"))
	draw_rect(rect, Color("9eabb9"), false, 1.0)
	center_label(rect.get_center(), "DASH SEQUENCIAL: ON" if game.segmented_dash else "DASH SEQUENCIAL: OFF", 14)
	var instant: Rect2 = game.instant_option_rect()
	draw_rect(instant, Color("684435") if game.instant_dash else Color("35424e"))
	draw_rect(instant, Color("ffc079") if game.instant_dash else Color("9eabb9"), false, 1.0)
	center_label(instant.get_center(), "DASH INSTANTANEO: ON" if game.instant_dash else "DASH INSTANTANEO: OFF", 14)
	if game.instant_dash:
		var speed_rect: Rect2 = game.instant_speed_rect()
		draw_rect(speed_rect, Color("35424e"))
		draw_rect(speed_rect, Color("9eabb9"), false, 1.0)
		draw_rect(Rect2(speed_rect.position, Vector2(48, 42)), Color("684435"))
		draw_rect(Rect2(speed_rect.end - Vector2(48, 42), Vector2(48, 42)), Color("684435"))
		center_label(speed_rect.position + Vector2(24, 21), "-", 22)
		center_label(speed_rect.end - Vector2(24, 21), "+", 22)
		center_label(speed_rect.get_center(), "%d u/s" % roundi(game.instant_dash_speed), 15, Color("ffc079"))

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
	var scale_ui: float = game.presentation_controls
	var alpha: float = game.presentation_opacity
	var fill := Color(color, 0.10 * alpha)
	draw_circle(c, 70 * scale_ui, fill)
	draw_arc(c, 70 * scale_ui, 0, TAU, 48, Color(color, 0.6 * alpha), 2, true)
	draw_circle(c + game.joy(id) * 66 * scale_ui, 24 * scale_ui, Color(color, 0.65 * alpha))
	center_label(c + Vector2(0, -87 * scale_ui), title, roundi(14 * scale_ui), Color(color, alpha))

func draw_power(c: Vector2, title: String, active: bool, color: Color) -> void:
	var radius: float = 43.0 * game.presentation_controls
	var alpha: float = game.presentation_opacity
	draw_circle(c, radius, Color(color, (0.5 if active else 0.13) * alpha))
	draw_arc(c, radius, 0, TAU, 48, Color(color, alpha), 2, true)
	center_label(c, title, roundi(13 * game.presentation_controls), Color(color.lightened(0.25), alpha))

func draw_sd_projection() -> void:
	var cursor: Vector2 = game.sd_aim_screen()
	var scale: float = game.sd_draw_scale()
	for i in range(game.sd_ghost_frames.size()):
		var frame: Dictionary = game.sd_ghost_frames[i]
		var at: Vector2 = game.sd_world_to_screen(frame["pos"])
		if at.distance_to(cursor) < 12.0: continue
		var age: float = game.sd_ghost_clock - float(frame["born"])
		var fade: float = clampf(1.0 - age / game.SD_GHOST_LIFE, 0.0, 1.0)
		var order: float = float(i + 1) / float(game.sd_ghost_frames.size())
		var opacity: float = 0.42 * fade * lerpf(0.25, 1.0, order)
		draw_sd_ghost_pose(at, float(frame["angle"]), scale, opacity)
	# Main ghost sits exactly on the unchanged virtual mouse position.
	# Small soft halo and bright eyes distinguish it from fading afterimages.
	draw_circle(cursor, 25.0 * scale, Color(1.0, 0.12, 0.16, 0.055))
	draw_circle(cursor, 19.0 * scale, Color(1.0, 0.14, 0.18, 0.08))
	draw_sd_ghost_pose(cursor, game.sd_ghost_angle, scale, 0.82)
	draw_set_transform(Vector2.ZERO)

func draw_sd_ghost_pose(at: Vector2, angle: float, scale: float, opacity: float) -> void:
	draw_set_transform(at, angle, Vector2.ONE * scale)
	game.draw_charlie_body(self, Color(1.0, 0.40, 0.43, opacity), Color(0.72, 0.08, 0.15, opacity), Color(0.94, 0.19, 0.25, opacity), Color(0.66, 0.08, 0.15, opacity), Color(1.0, 0.82, 0.84, opacity))
	draw_set_transform(Vector2.ZERO)

func draw_super_dash() -> void:
	var s: Vector2 = get_viewport_rect().size
	var rect: Rect2 = game.sd_option_rect()
	if game.sd_state == 2:
		draw_rect(Rect2(Vector2.ZERO, s), Color(0.03, 0.05, 0.10, 0.19))
		var ink := Color("ff4848")
		# Draw the confirmed route as straight connections, never the freehand detours.
		var confirmed: PackedVector2Array = game.sd_confirmed_screen_points()
		if confirmed.size() >= 2:
			draw_polyline(confirmed, ink, 2.0, true)
		# Ordered target confirmations.
		for i in range(game.sd_targets.size()):
			var e = game.sd_targets[i]
			if not e.alive: continue
			var p: Vector2 = game.sd_world_to_screen(e.pos)
			var radius: float = maxf(18.0, e.radius * game.sd_draw_scale() + 7.0)
			draw_arc(p, radius, 0.0, TAU, 32, Color(1.0, 0.28, 0.28, 0.8), 2.0, true)
			center_label(p + Vector2(0, -radius - 12.0), str(i + 1), 18, ink)
		# No freehand scribble: only the real Charlie's mental projection and
		# discrete, fading snapshots of the positions/poses he just planned.
		draw_sd_projection()
		if game.touch_mode: draw_joystick(game.right_center(), game.sd_pointer, "PLANEJE O PERCURSO", ink)
		draw_rect(Rect2(s.x * 0.5 - 190, 12, 380, 66), Color(0.03, 0.05, 0.08, 0.91))
		center_label(Vector2(s.x * 0.5, 29), "SUPER DASH  /  PLANEJE OS IMPACTOS", 17, ink)
		draw_rect(Rect2(s.x * 0.5 - 165, 46, 330, 7), Color("39414b"))
		draw_rect(Rect2(s.x * 0.5 - 165, 46, 330 * clampf(game.sd_plan_left / game.SD_DURATION, 0.0, 1.0), 7), ink)
		center_label(Vector2(s.x * 0.5, 65), "%d/10   %.1fs  /  EXECUCAO NO FIM" % [game.sd_targets.size(), maxf(0.0, game.sd_plan_left)], 13)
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

func draw_presentation() -> void:
	if game.sd_state != 0: return
	var button: Rect2 = game.presentation_button()
	draw_rect(button, Color("35424e"))
	draw_rect(button, Color("9eabb9"), false, 1)
	center_label(button.get_center(), "CALIBRAR / F2", 15)
	if not game.presentation_open: return
	var panel: Rect2 = game.presentation_panel()
	draw_rect(panel, Color("17212b"))
	draw_rect(panel, Color("9eabb9"), false, 2)
	center_label(panel.position + Vector2(290, 24), "LASER GAMEFEEL LAB" if game.presentation_laser_tab else "CONTROLES E CAMERA", 23)
	var tab: Rect2 = game.laser_cal_tab_rect()
	draw_rect(tab,Color("684435") if game.presentation_laser_tab else Color("35424e"))
	draw_rect(tab,Color("9eabb9"),false,1)
	center_label(tab.get_center(),"CONTROLES" if game.presentation_laser_tab else "AJUSTAR LASER",15)
	if game.presentation_laser_tab:
		draw_laser_calibration(panel)
		return
	var rows := ["CAMERA", "MAO ESQUERDA", "MAO DIREITA"]
	var names := [["AMPLA", "DESKTOP", "MOBILE"], ["INTERNO", "EXTERNO", "ALTO"]]
	for row in range(3):
		var first: Rect2 = game.presentation_choice_rect(row, 0)
		label(first.position + Vector2(0, -9), rows[row], 16, Color("aebdca"))
		for k in range(3):
			var r: Rect2 = game.presentation_choice_rect(row, k)
			var active: bool = k == (game.presentation_camera if row == 0 else game.presentation_hands[row - 1])
			draw_rect(r, Color("304e45") if active else Color("253340"))
			draw_rect(r, Color("b4dbcd") if active else Color("566674"), false, 2)
			center_label(r.get_center(), names[0 if row == 0 else 1][k], 20)
	var cancel: Rect2 = game.presentation_cancel_rect()
	var done: Rect2 = game.presentation_done_rect()
	draw_rect(cancel, Color("35424e"))
	draw_rect(done, Color("375448"))
	center_label(cancel.get_center(), "CANCELAR", 19)
	center_label(done.get_center(), "SALVAR E VOLTAR", 19)

func draw_laser_calibration(panel: Rect2) -> void:
	var names: Array[String] = ["ZONA MORTA", "DISTANCIA DO SWEEP", "TEMPO DO SWEEP", "CONE DE TRAVA"]
	var values: Array = game.laser_cal_values()
	var lows: Array = [2.0,8.0,100.0,3.0]
	var highs: Array = [20.0,50.0,600.0,35.0]
	var suffix: Array[String] = [" u"," u"," ms"," graus"]
	for row in range(4):
		var r: Rect2 = game.laser_cal_slider(row)
		var color: Color = Color("ffc079") if row != 3 or game.laser_assist else Color("77818c")
		label(panel.position+Vector2(24,85+row*55),names[row],17,Color("c3d1dd"))
		label(panel.position+Vector2(220,85+row*55),str(roundi(float(values[row])))+suffix[row],17,color)
		draw_rect(r,Color("253340"))
		var t: float = (float(values[row])-float(lows[row]))/(float(highs[row])-float(lows[row]))
		draw_line(r.position+Vector2(0,r.size.y*0.5),Vector2(r.end.x,r.get_center().y),Color("596776"),3.0)
		draw_line(Vector2(r.position.x,r.get_center().y),Vector2(r.position.x+r.size.x*t,r.get_center().y),color,4.0)
		draw_circle(Vector2(r.position.x+r.size.x*t,r.get_center().y),12,color)
	var assist: Rect2 = game.laser_cal_assist_rect()
	var restore: Rect2 = game.laser_cal_reset_rect()
	draw_rect(assist,Color("375448") if game.laser_assist else Color("35424e"))
	draw_rect(restore,Color("35424e"))
	center_label(assist.get_center(),"ASSISTENCIA: ON" if game.laser_assist else "ASSISTENCIA: OFF",18)
	center_label(restore.get_center(),"RESTAURAR LASER",18)
	var cancel: Rect2 = game.presentation_cancel_rect()
	var done: Rect2 = game.presentation_done_rect()
	draw_rect(cancel,Color("35424e"))
	draw_rect(done,Color("375448"))
	center_label(cancel.get_center(),"CANCELAR",19)
	center_label(done.get_center(),"SALVAR E TESTAR",19)
