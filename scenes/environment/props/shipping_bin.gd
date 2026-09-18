class_name ShippingBin
extends StaticBody2D

signal shipping_bin_opened()

var sprite: Sprite2D

func _ready() -> void:
	name = "ShippingBin"
	y_sort_enabled = false
	collision_layer = 1
	collision_mask = 1
	add_to_group("farm_interactables")

	# 地面投影
	var shadow := Sprite2D.new()
	var s_img := Image.create(36, 14, false, Image.FORMAT_RGBA8)
	for y in range(14):
		for x in range(36):
			var dx = (x - 18.0) / 17.0
			var dy = (y - 7.0) / 6.0
			if dx * dx + dy * dy <= 1.0:
				s_img.set_pixel(x, y, Color(0, 0, 0, 0.32))
	shadow.texture = ImageTexture.create_from_image(s_img)
	shadow.position = Vector2(0, 3)
	shadow.z_index = -1
	add_child(shadow)

	# 大木桶贴图
	sprite = Sprite2D.new()
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var tex = load("res://assets/tiles/decor_village/shipping_bin.png")
	if tex:
		sprite.texture = tex
	sprite.position = Vector2(0, -22)
	add_child(sprite)

	# 物理碰撞盒 (阻挡角色穿入大木桶)
	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(32, 14)
	col.shape = shape
	col.position = Vector2(0, -5)
	add_child(col)

func interact() -> void:
	shipping_bin_opened.emit()
