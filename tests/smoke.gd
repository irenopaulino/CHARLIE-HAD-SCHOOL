extends SceneTree

var failures: int = 0

func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		printerr("FAIL: ", message)
	else:
		print("OK: ", message)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var scene: PackedScene = load("res://scenes/laboratorio.tscn")
	var game = scene.instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	check(game.enemies.size() == 11, "initial wave")
	check(game.walls.size() == 37, "modular obstacles")
	check(is_equal_approx(game.segment_distance(Vector2.ZERO, Vector2(100, 0), Vector2(50, 10)), 10), "segment collision")
	check(is_equal_approx(game.ray_rect(Vector2.ZERO, Vector2.RIGHT, Rect2(50, -10, 20, 20), 100), 50), "laser ray intersection")
	var target = game.enemies[0]
	var original: float = target.hp
	game.hurt(target, 10, Vector2(100, 0))
	check(target.hp < original and target.vel.x > 0, "damage and impulse")
	game.hurt(target, 10000)
	check(not target.alive and game.kills == 1, "enemy defeat")
	var wall: Dictionary = game.walls[0]
	game.break_wall(wall, Vector2.RIGHT, 900)
	check(not wall.alive and not game.debris.is_empty(), "persistent wall destruction")
	game.reset()
	check(game.kills == 0 and game.walls[0].alive, "reset")
	game.queue_free()
	await process_frame
	quit(failures)
