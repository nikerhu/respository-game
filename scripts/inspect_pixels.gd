extends SceneTree

func _init() -> void:
	var img = Image.new()
	img.load("res://assets/sprites/player/idle/idle_down.png")
	print("Size: ", img.get_width(), "x", img.get_height())
	for y in range(img.get_height()):
		var line = "%02d: " % y
		for x in range(img.get_width()):
			var c = img.get_pixel(x, y)
			if c.a < 0.1:
				line += "  "
			elif c.r > 0.6 and c.g > 0.4:
				line += "口" # Skin
			elif c.b > c.r and c.b > 0.3:
				line += "衣" # Shirt
			elif c.g > 0.25 and c.r > 0.25 and c.b < 0.3:
				line += "裤" # Pants
			elif y < 14:
				line += "帽" # Hat
			else:
				line += "■"
		print(line)
	quit(0)
