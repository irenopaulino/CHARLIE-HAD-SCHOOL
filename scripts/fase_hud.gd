extends "res://scripts/hud.gd"

func _draw() -> void:
	if not is_instance_valid(game): return
	if game.sd_state == 2:
		draw_super_dash()
		return
	var s: Vector2 = get_viewport_rect().size
	draw_rect(Rect2(12, 12, 410, 104), Color(0.04, 0.06, 0.09, 0.9))
	label(Vector2(24, 34), "CHARLIE HAD SCHOOL / FASE 01", 19)
	label(Vector2(24, 56), game.objective_text(), 15, Color("cad3de"))
	var health_ratio: float = clampf(game.health / game.HEALTH_MAX, 0.0, 1.0)
	draw_rect(Rect2(24, 67, 260, 13), Color("313944"))
	draw_rect(Rect2(24, 67, 260 * health_ratio, 13), Color("e36d65") if health_ratio < 0.3 else Color("b4dbcd"))
	label(Vector2(294, 79), "VIDA %d" % ceili(game.health), 14)
	var sub: String = "DERROTADOS %d    MORTES %d" % [game.kills, game.deaths]
	if game.stage == 2: sub = "SEGREDOS %d/%d" % [game.secrets_found.size(), game.SECRET_LOCATIONS.size()]
	elif game.stage in [1, 3, 8, 10]: sub = "ONDA %d/%d   RESTAM %d" % [game.encounter_wave + 1, game.arena_wave_count(), game.remaining(game.stage)]
	elif game.stage == 4: sub = "RELES RESTANTES %d/2" % game.relays_remaining()
	elif game.stage == 9: sub = "CONTROLES DE MANUTENCAO"
	elif game.stage == 5:
		sub = "ALVOS RESTANTES %d" % game.remaining(5)
		for actor in game.enemies:
			if actor.alive and actor.role == "colossus":
				var ratio: float = clampf(actor.hp / actor.max_hp, 0.0, 1.0)
				var bar := Rect2(s.x * 0.5 - 150, 116, 300, 9)
				draw_rect(bar, Color("303843"))
				draw_rect(Rect2(bar.position, Vector2(bar.size.x * ratio, bar.size.y)), Color("ffb16e"))
				break
	label(Vector2(24, 100), sub, 14, Color("9eabb9"))
	draw_rect(Rect2(s.x - 122, 12, 110, 44), Color(0.14, 0.18, 0.23, 0.95))
	center_label(Vector2(s.x - 67, 34), "REINICIAR")
	var map := Rect2(s.x - 252, 66, 240, 59)
	draw_rect(map, Color(0.04, 0.06, 0.09, 0.9))
	draw_rect(map, Color("52616e"), false, 1)
	draw_circle(map.position + game.pos / game.world_size * map.size, 3.0, Color.WHITE)
	for e in game.enemies:
		if e.alive: draw_circle(map.position + e.pos / game.world_size * map.size, 2.0, Color("ff7569"))
	if game.touch_mode:
		draw_joystick(game.left_center(), game.left_id, "LEVITAR", Color("b7d9e6"))
		draw_joystick(game.right_center(), game.right_id, "DASH %d" % roundi(game.instant_dash_speed) if game.instant_dash else "METEORO", Color("ff6c62"))
		draw_power(game.button_center(0), "LASER", game.laser, Color("ff6c62"))
		draw_power(game.button_center(1), "RAIO", game.lightning, Color("87dfff"))
		draw_power(game.button_center(2), "LANCAR" if game.held != null or game.held_wall >= 0 else "AGARRAR", game.held != null or game.held_wall >= 0, Color("ffc079"))
	else:
		draw_rect(Rect2(12, s.y - 43, s.x - 24, 31), Color(0.04, 0.06, 0.09, 0.9))
		center_label(Vector2(s.x * 0.5, s.y - 27), "WASD: levitar  |  SHIFT: meteoro  |  MOUSE E/D: laser/raio  |  E: agarrar  |  R: reiniciar", 14)
	if game.notice_time > 0.0 and game.death_timer < 0.0 and not game.finished:
		center_label(Vector2(s.x * 0.5, 145), game.notice, 21, Color("ffc079"))
	if game.damage_flash > 0.0:
		draw_rect(Rect2(3, 3, s.x - 6, s.y - 6), Color(1.0, 0.18, 0.20, game.damage_flash), false, 7.0)
	if game.death_timer >= 0.0:
		draw_rect(Rect2(Vector2.ZERO, s), Color(0.12, 0.02, 0.04, 0.72))
		center_label(s * 0.5 - Vector2(0, 20), "CHARLIE DERROTADO", 34)
		center_label(s * 0.5 + Vector2(0, 22), "Retornando ao checkpoint", 18)
	elif game.finished:
		draw_rect(Rect2(Vector2.ZERO, s), Color(0.03, 0.06, 0.08, 0.84))
		center_label(s * 0.5 - Vector2(0, 52), "FASE CONCLUIDA", 42, Color("a6e4c1"))
		center_label(s * 0.5, "%d derrotados  |  %d mortes  |  %d segundos" % [game.kills, game.deaths, roundi(game.level_seconds)], 23)
		center_label(s * 0.5 + Vector2(0, 45), "R / REINICIAR para jogar novamente", 18)
		draw_rect(Rect2(s.x - 122, 12, 110, 44), Color("35424e"))
		center_label(Vector2(s.x - 67, 34), "REINICIAR")
	# Draw last so the control is accessible even on victory or defeat overlays.
	draw_fullscreen_control()
	draw_dash_option()
	draw_super_dash()
	draw_presentation()
