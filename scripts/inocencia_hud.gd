extends "res://scripts/fase_hud.gd"

func _draw() -> void:
	super._draw()
	if not is_instance_valid(game) or not game.finished: return
	var s: Vector2=get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO,s),Color(0.025,0.04,0.06,0.97))
	center_label(s*0.5-Vector2(0,110),"FASE 01 | A INOCENCIA",23,Color("c4d2d8"))
	center_label(s*0.5-Vector2(0,58),"Mas eu nem tinha nascido...",29,Color("ecdfbf"))
	center_label(s*0.5,"FASE 02 — A INVESTIGACAO",36,Color("b4d9c8"))
	center_label(s*0.5+Vector2(0,45),"Destino identificado: instalacao 02",19,Color("c4d2d8"))
	center_label(s*0.5+Vector2(0,82),"R / REINICIAR para revisitar a fase",18)
	draw_rect(Rect2(s.x-122,12,110,44),Color("35424e"))
	center_label(Vector2(s.x-67,34),"REINICIAR")
	draw_fullscreen_control()
