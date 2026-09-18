class_name ShippingBinUI
extends Control

signal closed()

var panel: PanelContainer
var items_list_vbox: VBoxContainer
var log_label: RichTextLabel
var money_label: Label
var session_earned: int = 0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_ui()
	visible = false

func _build_ui() -> void:
	var dimmer := ColorRect.new()
	dimmer.color = Color(0, 0, 0, 0.45)
	dimmer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dimmer.mouse_filter = Control.MOUSE_FILTER_STOP
	dimmer.gui_input.connect(func(ev):
		if ev is InputEventMouseButton and ev.pressed:
			close()
	)
	add_child(dimmer)

	panel = PanelContainer.new()
	panel.custom_minimum_size = Vector2(780, 480)
	panel.position = Vector2((1280 - 780) / 2.0, (720 - 480) / 2.0)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.13, 0.09, 0.06, 0.97)
	style.border_color = Color("#d4af37")
	style.set_border_width_all(3)
	style.set_corner_radius_all(8)
	style.content_margin_left = 20
	style.content_margin_right = 20
	style.content_margin_top = 16
	style.content_margin_bottom = 16
	panel.add_theme_stylebox_override("panel", style)
	add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	panel.add_child(vbox)

	# 顶部标题行
	var top_row := HBoxContainer.new()
	vbox.add_child(top_row)

	var title := Label.new()
	title.text = "🪵 出货大木桶 (物资交易售卖)"
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color("#ffd700"))
	top_row.add_child(title)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_row.add_child(spacer)

	var close_btn := Button.new()
	close_btn.text = " ✕ "
	close_btn.add_theme_font_size_override("font_size", 16)
	close_btn.pressed.connect(close)
	top_row.add_child(close_btn)

	var sub := Label.new()
	sub.text = "将整理农场获得的木材、石头、纤维以及后续收获的农作物投入大木桶，换取开荒铜钱！"
	sub.add_theme_font_size_override("font_size", 12)
	sub.add_theme_color_override("font_color", Color("#c7b8a5"))
	vbox.add_child(sub)

	var sep := HSeparator.new()
	vbox.add_child(sep)

	# 中间左右双栏布局
	var split := HBoxContainer.new()
	split.add_theme_constant_override("separation", 16)
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(split)

	# 左栏：背包物资出货列表
	var left_box := VBoxContainer.new()
	left_box.custom_minimum_size = Vector2(460, 310)
	split.add_child(left_box)

	var l_head := Label.new()
	l_head.text = "【背包可出货物资】"
	l_head.add_theme_font_size_override("font_size", 15)
	l_head.add_theme_color_override("font_color", Color("#ffd700"))
	left_box.add_child(l_head)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_box.add_child(scroll)

	items_list_vbox = VBoxContainer.new()
	items_list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	items_list_vbox.add_theme_constant_override("separation", 6)
	scroll.add_child(items_list_vbox)

	# 右栏：结算清单与铜钱统计
	var right_box := VBoxContainer.new()
	right_box.custom_minimum_size = Vector2(260, 310)
	split.add_child(right_box)

	var r_head := Label.new()
	r_head.text = "【出货结算清单】"
	r_head.add_theme_font_size_override("font_size", 15)
	r_head.add_theme_color_override("font_color", Color("#ffd700"))
	right_box.add_child(r_head)

	log_label = RichTextLabel.new()
	log_label.bbcode_enabled = true
	log_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	log_label.add_theme_font_size_override("normal_font_size", 12)
	right_box.add_child(log_label)

	var bsep := HSeparator.new()
	right_box.add_child(bsep)

	money_label = Label.new()
	money_label.add_theme_font_size_override("font_size", 16)
	money_label.add_theme_color_override("font_color", Color("#ffdd55"))
	right_box.add_child(money_label)

	_refresh_all()

func open() -> void:
	visible = true
	session_earned = 0
	_log("[color=#ffd700]木桶已开启，请选择要售卖的物品。[/color]\n")
	_refresh_all()

func close() -> void:
	visible = false
	closed.emit()

func _refresh_all() -> void:
	_refresh_money()
	_refresh_items_list()

func _refresh_money() -> void:
	if money_label:
		money_label.text = "💰 拥有铜钱：%d 文" % GameState.money

func _log(text: String) -> void:
	if log_label:
		log_label.append_text(text)

func _refresh_items_list() -> void:
	if not items_list_vbox:
		return
	for c in items_list_vbox.get_children():
		c.queue_free()

	if not GameState.inventory:
		return
	var inv: InventoryManager = GameState.inventory

	# 汇总结算当前背包中的所有可售卖物品 (过滤空槽和工具)
	var item_totals: Dictionary = {}
	for i in range(inv.capacity):
		var slot: Dictionary = inv.slots[i]
		if slot.is_empty():
			continue
		var i_id: String = slot.get("id", "")
		var count: int = slot.get("count", 1)
		item_totals[i_id] = item_totals.get(i_id, 0) + count

	if item_totals.is_empty():
		var empty_lbl := Label.new()
		empty_lbl.text = "背包中暂无可出货物品。"
		empty_lbl.add_theme_font_size_override("font_size", 13)
		empty_lbl.add_theme_color_override("font_color", Color("#888888"))
		items_list_vbox.add_child(empty_lbl)
		return

	for item_id in item_totals.keys():
		var info: Dictionary = InventoryManager.ITEM_REGISTRY.get(item_id, {})
		var total_cnt: int = item_totals[item_id]
		var price: int = info.get("sell_price", 0)
		var is_tool: bool = (info.get("type", "") == "tool" or price <= 0)

		var row := PanelContainer.new()
		var r_style := StyleBoxFlat.new()
		r_style.bg_color = Color(0.18, 0.13, 0.09, 0.9)
		r_style.border_color = Color("#8c6239")
		r_style.set_border_width_all(1)
		r_style.set_corner_radius_all(4)
		r_style.content_margin_left = 10
		r_style.content_margin_right = 10
		r_style.content_margin_top = 6
		r_style.content_margin_bottom = 6
		row.add_theme_stylebox_override("panel", r_style)
		items_list_vbox.add_child(row)

		var hbox := HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 10)
		row.add_child(hbox)

		# 物品图标
		var icon_rect := TextureRect.new()
		var p: String = info.get("icon_path", "")
		if ResourceLoader.exists(p):
			icon_rect.texture = load(p)
		icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon_rect.custom_minimum_size = Vector2(32, 32)
		icon_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		hbox.add_child(icon_rect)

		# 名字与单价
		var desc_lbl := Label.new()
		if is_tool:
			desc_lbl.text = "%s (工具，不可售卖)" % info.get("name", item_id)
			desc_lbl.add_theme_color_override("font_color", Color("#888888"))
		else:
			desc_lbl.text = "%s (余量: %d) 单价: %d文" % [info.get("name", item_id), total_cnt, price]
			desc_lbl.add_theme_color_override("font_color", Color("#fffae8"))
		desc_lbl.add_theme_font_size_override("font_size", 13)
		desc_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hbox.add_child(desc_lbl)

		if not is_tool:
			var btn_sell_1 := Button.new()
			btn_sell_1.text = "售出 1"
			btn_sell_1.custom_minimum_size = Vector2(60, 28)
			btn_sell_1.pressed.connect(func(): _sell_item(item_id, 1, price, info.get("name", item_id)))
			hbox.add_child(btn_sell_1)

			var btn_sell_all := Button.new()
			btn_sell_all.text = "售出全部"
			btn_sell_all.custom_minimum_size = Vector2(75, 28)
			btn_sell_all.pressed.connect(func(): _sell_item(item_id, total_cnt, price, info.get("name", item_id)))
			hbox.add_child(btn_sell_all)

func _sell_item(item_id: String, amount: int, unit_price: int, item_name: String) -> void:
	var inv: InventoryManager = GameState.inventory
	if not inv:
		return
	if inv.remove_item(item_id, amount):
		var revenue: int = amount * unit_price
		GameState.add_money(revenue)
		session_earned += revenue
		_log("[color=#85e085]售出 %s x%d，获得 +%d 文[/color]\n" % [item_name, amount, revenue])
		_refresh_all()
