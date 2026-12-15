extends "res://scripts/hud.gd"

func _draw() -> void:
	if not is_instance_valid(game): return
	if game.sd_state == 2:
		draw_super_dash()
		return
	var s: Vector2 = get_viewport_rect().size
	draw_rect(Rect2(12, 12, 410, 124), Color(0.04, 0.06, 0.09, 0.9))
	label(Vector2(24, 34), "CHARLIE KILLING ROBOTS / FASE 01", 19)
	label(Vector2(24, 56), game.objective_text(), 15, Color("cad3de"))
	var health_ratio: float = clampf(game.health / game.HEALTH_MAX, 0.0, 1.0)
	draw_rect(Rect2(24, 67, 260, 13), Color("313944"))
	draw_rect(Rect2(24, 67, 260 * health_ratio, 13), Color("e36d65") if health_ratio < 0.3 else Color("b4dbcd"))
	label(Vector2(294, 79), "VIDA %d" % ceili(game.health), 14)
	var sub: String = game.objective_detail()
	label(Vector2(24, 100), sub, 14, Color("9eabb9"))
	var hint: String=game.objective_hint()
	if hint!="": label(Vector2(24, 120),hint,13,Color("ffc079"))
	var boss_guide: Dictionary={}
	if game.has_method("boss_cue"): boss_guide=game.boss_cue()
	if not boss_guide.is_empty() and boss_guide.get("show_power",true):
		game.draw_boss_glyph(self,Vector2(386,100),int(boss_guide.layer),0.72,boss_guide.color)
	draw_rect(Rect2(s.x - 122, 12, 110, 44), Color(0.14, 0.18, 0.23, 0.95))
	center_label(Vector2(s.x - 67, 34), "REINICIAR")
	var map := Rect2(s.x - 252, 66, 240, 59)
	draw_rect(map, Color(0.04, 0.06, 0.09, 0.9))
	draw_rect(map, Color("52616e"), false, 1)
	var region: Rect2=game.map_region() if game.has_method("map_region") else Rect2(Vector2.ZERO,game.world_size)
	if game.has_method("map_region"):
		for w in game.walls:
			if not w.alive or not w.fixed or not region.intersects(w.rect): continue
			var part: Rect2=region.intersection(w.rect)
			draw_rect(Rect2(map.position+(part.position-region.position)/region.size*map.size,part.size/region.size*map.size),Color("485764"))
	var player_uv: Vector2=((game.pos-region.position)/region.size).clamp(Vector2.ZERO,Vector2.ONE)
	draw_circle(map.position+player_uv*map.size,3.0,Color.WHITE)
	for e in game.enemies:
		if e.alive and e.encounter<1000 and region.has_point(e.pos): draw_circle(map.position+(e.pos-region.position)/region.size*map.size,2.0,Color("ff7569"))
	var objective: Vector2=game.objective_target()
	if region.has_point(objective):
		var map_target: Vector2=map.position+(objective-region.position)/region.size*map.size
		draw_arc(map_target,5.0,0.0,TAU,16,Color("ffc079"),2.0)
	if game.touch_mode:
		draw_joystick(game.left_center(), game.left_id, "LEVITAR", Color("b7d9e6"))
		draw_joystick(game.right_center(), game.right_id, "DASH %d" % roundi(game.instant_dash_speed) if game.instant_dash else "METEORO", Color("ff6c62"))
		draw_power(game.button_center(0), "LASER", game.laser, Color("ff6c62"))
		center_label(game.button_center(0) + Vector2(0, 55), "SWIPE RAPIDO: 3 TIROS", 11, Color("ffc079"))
		draw_power(game.button_center(1), "RAIO", game.lightning, Color("87dfff"))
		draw_power(game.button_center(2), "PRESO" if game.sf.holding() else ("CAPTURAR" if game.sf.armed() else "AGARRAR"), game.sf.holding() or game.sf.armed(), Color("ffc079"))
	else:
		draw_rect(Rect2(12, s.y - 43, s.x - 24, 31), Color(0.04, 0.06, 0.09, 0.9))
		center_label(Vector2(s.x * 0.5, s.y - 27), "WASD: levitar  |  SHIFT: meteoro  |  MOUSE E: laser / swipe: rajada | D: raio  |  E: agarrar/largar; E + mover mouse: lancar  |  R: reiniciar", 14)
	if not boss_guide.is_empty() and boss_guide.get("show_power",true) and game.touch_mode and boss_guide.open and game.death_timer<0.0:
		var control: int=int(boss_guide.control)
		var center: Vector2=game.right_center() if control==3 else game.button_center(control)
		var radius: float=(82.0 if control==3 else 49.0)*game.presentation_controls
		var c: Color=boss_guide.color
		draw_arc(center,radius+6.0,0,TAU,48,c,4)
		game.draw_boss_glyph(self,center+Vector2(0,-radius-24),control,0.72,c)
	if game.sf.message_left > 0.0 and game.death_timer < 0.0 and not game.finished:
		center_label(Vector2(s.x / 2, 118), game.sf.message, 15, Color("ffc079"))
	if game.notice_time > 0.0 and game.death_timer < 0.0 and not game.finished:
		center_label(Vector2(s.x * 0.5, 145), game.notice, 21, Color("ffc079"))
	if game.damage_flash > 0.0:
		draw_rect(Rect2(3,3,s.x-6,s.y-6),Color(1.0,0.18,0.20,game.damage_flash*0.6),false,5.0)
	if game.damage_cue_left>0.0 and not game.damage_cue.is_empty():
		var direction: Vector2=game.damage_cue.direction
		if direction!=Vector2.ZERO:
			var p: Vector2=s*0.5-direction*minf(s.x,s.y)*0.30
			var n: Vector2=direction.orthogonal()
			var hue: Color=game.damage_color(str(game.damage_cue.kind))
			hue.a=clampf(game.damage_cue_left/0.3,0.0,1.0)
			draw_colored_polygon(PackedVector2Array([p+direction*16,p-direction*12+n*12,p-direction*12-n*12]),hue)
	if game.death_timer >= 0.0:
		draw_rect(Rect2(Vector2.ZERO, s), Color(0.12, 0.02, 0.04, 0.28))
		center_label(s * 0.5 - Vector2(0, 20), "CHARLIE DERROTADO", 34)
		center_label(s * 0.5 + Vector2(0, 22), "Retornando ao checkpoint", 18)
	elif game.finished:
		draw_rect(Rect2(Vector2.ZERO, s), Color(0.03, 0.06, 0.08, 0.84))
		center_label(s * 0.5 - Vector2(0, 52), "FASE CONCLUIDA", 42, Color("a6e4c1"))
		if game.get("product_ready")==true:
			center_label(s * 0.5 - Vector2(0, 87), "CHARLIE ESCAPOU DA INSTALACAO", 18, Color("d4e4eb"))
		center_label(s * 0.5, "%d derrotados  |  %d mortes  |  %d segundos" % [game.kills, game.deaths, roundi(game.level_seconds)], 23)
		if game.has_method("discovery_count") and game.discovery_count()>0:
			center_label(s * 0.5 + Vector2(0, 30), "%d descobertas" % game.discovery_count(), 18, Color("ffe19a"))
		center_label(s * 0.5 + Vector2(0, 62), "R / REINICIAR para jogar novamente", 18)
		draw_rect(Rect2(s.x - 122, 12, 110, 44), Color("35424e"))
		center_label(Vector2(s.x - 67, 34), "REINICIAR")
	# Draw last so the control is accessible even on victory or defeat overlays.
	draw_fullscreen_control()
	draw_dash_option()
	draw_super_dash()
	draw_presentation()
