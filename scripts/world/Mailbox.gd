class_name Mailbox
extends StaticBody2D

signal mailbox_opened()

var sprite: Sprite2D
var flag_icon: Label
var has_unread: bool = true

func _ready() -> void:
	name = "Mailbox"
	y_sort_enabled = false
	collision_layer = 1
	collision_mask = 1
	add_to_group("farm_interactables")

	# 地面投影
	var shadow := Sprite2D.new()
	var s_img := Image.create(20, 8, false, Image.FORMAT_RGBA8)
	for y in range(8):
		for x in range(20):
			var dx = (x - 10.0) / 9.0
			var dy = (y - 4.0) / 3.5
			if dx * dx + dy * dy <= 1.0:
				s_img.set_pixel(x, y, Color(0, 0, 0, 0.28))
	shadow.texture = ImageTexture.create_from_image(s_img)
	shadow.position = Vector2(0, 2)
	shadow.z_index = -1
	add_child(shadow)

	# 邮筒贴图
	sprite = Sprite2D.new()
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var tex = load("res://assets/tiles/decor_village/mailbox.png")
	if tex:
		sprite.texture = tex
	sprite.position = Vector2(0, -22) # 底部锚定地面 (0, 0)
	add_child(sprite)

	# 物理碰撞盒 (阻挡角色走入立柱)
	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(16, 10)
	col.shape = shape
	col.position = Vector2(0, -4)
	add_child(col)

	# 未读提示小红标
	flag_icon = Label.new()
	flag_icon.text = "✉"
	flag_icon.position = Vector2(6, -46)
	flag_icon.add_theme_font_size_override("font_size", 14)
	flag_icon.add_theme_color_override("font_color", Color("#ffff66"))
	flag_icon.add_theme_color_override("font_outline_color", Color("#990000"))
	flag_icon.add_theme_constant_override("outline_size", 4)
	add_child(flag_icon)

func mark_read() -> void:
	has_unread = false
	if flag_icon:
		flag_icon.visible = false

func interact() -> void:
	mailbox_opened.emit()
