extends Node2D

# 很轻量的环境动效：漂浮叶片 + 池塘闪光。
# 不影响玩法，只让静态地图看起来更有生命力。
var leaves: Array[Dictionary] = []
var rng := RandomNumberGenerator.new()

func _ready() -> void:
	rng.seed = 20260908
	for i in range(28):
		leaves.append({
			"pos": Vector2(rng.randf_range(40, 1640), rng.randf_range(80, 1180)),
			"speed": rng.randf_range(10.0, 25.0),
			"phase": rng.randf_range(0.0, 6.28)
		})

func _process(delta: float) -> void:
	for leaf in leaves:
		leaf["pos"].y += leaf["speed"] * delta
		leaf["pos"].x += sin(Time.get_ticks_msec() * 0.001 + leaf["phase"]) * 8.0 * delta
		if leaf["pos"].y > 1240:
			leaf["pos"] = Vector2(rng.randf_range(40, 1640), 20)
	queue_redraw()

func _draw() -> void:
	for leaf in leaves:
		var p: Vector2 = leaf["pos"]
		draw_line(p, p + Vector2(5, 2), Color(0.69, 0.56, 0.25, 0.55), 2.0)
	# 池塘区域的微小反光
	for i in range(8):
		var x := 190.0 + i * 58.0
		var y := 1005.0 + sin(Time.get_ticks_msec() * 0.002 + i) * 10.0
		draw_line(Vector2(x, y), Vector2(x + 18, y), Color(0.85, 0.96, 1.0, 0.35), 2.0)
