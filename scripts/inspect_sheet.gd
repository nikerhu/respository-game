extends SceneTree

func _init() -> void:
	var img = Image.new()
	img.load("res://assets/sprites/player/player_sprite_sheet.png")
	print("Sheet size: ", img.get_width(), "x", img.get_height())
	quit(0)
