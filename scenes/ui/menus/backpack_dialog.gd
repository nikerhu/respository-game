class_name BackpackDialog
extends Control

signal closed()

var panel: PanelContainer
var grid_container: GridContainer
var slot_buttons: Array[Button] = []
var money_label: Label
var upgrade_btn: Button
var item_info_label: Label

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_ui()
	visible = false

	if GameState.inventory:
		GameState.inventory.inventory_changed.connect(_refresh_slots)
		GameState.inventory.backpack_upgraded.connect(func(_cap): _refresh_all())
	GameState.money_changed.connect(func(_m): _refresh_money())

func _build_ui() -> void:
	# 模态半透明背景遮罩 (阻挡底层世界点击)
	var dimmer := ColorRect.new()
	dimmer.color = Color(0, 0, 0, 0.45)
	dimmer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dimmer.mouse_filter = Control.MOUSE_FILTER_STOP
	dimmer.gui_input.connect(func(ev):
		if ev is InputEventMouseButton and ev.pressed:
			close()
	)
	add_child(dimmer)

	# 主面板
	panel = PanelContainer.new()
	panel.custom_minimum_size = Vector2(760, 440)
	panel.position = Vector2((1280 - 760) / 2.0, (720 - 440) / 2.0)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.13, 0.09, 0.06, 0.96)
	style.border_color = Color("#d4af37") # 雅致金边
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

	# 标题栏
	var title_row := HBoxContainer.new()
	vbox.add_child(title_row)

	var title := Label.new()
	title.text = "🎒 随身行囊 (背包)"
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color("#ffd700"))
	title_row.add_child(title)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_row.add_child(spacer)

	var close_btn := Button.new()
	close_btn.text = " ✕ "
	close_btn.add_theme_font_size_override("font_size", 16)
	close_btn.pressed.connect(close)
	title_row.add_child(close_btn)

	# 分割线
	var hsep := HSeparator.new()
	vbox.add_child(hsep)

	# 36 格网格 (3 行 x 12 列)
	grid_container = GridContainer.new()
	grid_container.columns = 12
	grid_container.add_theme_constant_override("h_separation", 6)
	grid_container.add_theme_constant_override("v_separation", 6)
	vbox.add_child(grid_container)

	slot_buttons.clear()
	for i in range(InventoryManager.MAX_CAPACITY):
		var slot_btn := Button.new()
		slot_btn.custom_minimum_size = Vector2(54, 54)
		slot_btn.mouse_filter = Control.MOUSE_FILTER_STOP
		
		# 自定义槽位样式
		var b_style := StyleBoxFlat.new()
		b_style.bg_color = Color(0.22, 0.16, 0.11, 0.9)
		b_style.border_color = Color(0.38, 0.28, 0.20, 1.0)
		b_style.set_border_width_all(2)
		b_style.set_corner_radius_all(4)
		slot_btn.add_theme_stylebox_override("normal", b_style)
		slot_btn.add_theme_stylebox_override("hover", b_style)
		slot_btn.add_theme_stylebox_override("pressed", b_style)

		var slot_idx: int = i
		slot_btn.mouse_entered.connect(func(): _on_slot_hover(slot_idx))
		slot_btn.mouse_exited.connect(func(): _on_slot_unhover())

		grid_container.add_child(slot_btn)
		slot_buttons.append(slot_btn)

	# 物品信息展示区
	item_info_label = Label.new()
	item_info_label.text = "鼠标悬停在物品上方查看详细信息。"
	item_info_label.add_theme_font_size_override("font_size", 13)
	item_info_label.add_theme_color_override("font_color", Color("#e8dfd8"))
	item_info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	item_info_label.custom_minimum_size = Vector2(720, 42)
	vbox.add_child(item_info_label)

	# 底部状态行：金钱 + 扩容按钮
	var bottom_row := HBoxContainer.new()
	bottom_row.add_theme_constant_override("separation", 16)
	vbox.add_child(bottom_row)

	money_label = Label.new()
	money_label.add_theme_font_size_override("font_size", 16)
	money_label.add_theme_color_override("font_color", Color("#ffdd66"))
	bottom_row.add_child(money_label)

	var bot_spacer := Control.new()
	bot_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bottom_row.add_child(bot_spacer)

	upgrade_btn = Button.new()
	upgrade_btn.custom_minimum_size = Vector2(260, 38)
	upgrade_btn.add_theme_font_size_override("font_size", 14)
	upgrade_btn.pressed.connect(_on_upgrade_pressed)
	bottom_row.add_child(upgrade_btn)

	_refresh_all()

func open() -> void:
	visible = true
	_refresh_all()

func close() -> void:
	visible = false
	closed.emit()

func toggle() -> void:
	if visible:
		close()
	else:
		open()

func _refresh_all() -> void:
	_refresh_money()
	_refresh_slots()
	_refresh_upgrade_button()

func _refresh_money() -> void:
	if money_label:
		money_label.text = "💰 拥有铜钱：%d 文" % GameState.money

func _refresh_slots() -> void:
	if not GameState.inventory:
		return
	var inv: InventoryManager = GameState.inventory
	var cap: int = inv.capacity

	for i in range(slot_buttons.size()):
		var btn: Button = slot_buttons[i]
		# 清空子控件
		for c in btn.get_children():
			c.queue_free()

		if i < cap:
			# 解锁槽位
			var slot_data: Dictionary = inv.slots[i] if i < inv.slots.size() else {}
			var b_style := StyleBoxFlat.new()
			b_style.bg_color = Color(0.24, 0.17, 0.12, 0.95)
			b_style.border_color = Color("#8c6239")
			b_style.set_border_width_all(2)
			b_style.set_corner_radius_all(4)
			btn.add_theme_stylebox_override("normal", b_style)
			btn.text = ""

			if not slot_data.is_empty():
				# 物品图标
				var icon_rect := TextureRect.new()
				var p: String = slot_data.get("icon_path", "")
				if ResourceLoader.exists(p):
					icon_rect.texture = load(p)
				icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				icon_rect.custom_minimum_size = Vector2(36, 36)
				icon_rect.size = Vector2(36, 36)
				icon_rect.position = Vector2(9, 7)
				icon_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
				btn.add_child(icon_rect)

				# 堆叠数量 (右下角)
				var cnt: int = slot_data.get("count", 1)
				if cnt > 1:
					var cnt_lbl := Label.new()
					cnt_lbl.text = str(cnt)
					cnt_lbl.add_theme_font_size_override("font_size", 11)
					cnt_lbl.add_theme_color_override("font_color", Color("#ffffff"))
					cnt_lbl.add_theme_color_override("font_outline_color", Color("#000000"))
					cnt_lbl.add_theme_constant_override("outline_size", 3)
					cnt_lbl.position = Vector2(28, 34)
					cnt_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
					btn.add_child(cnt_lbl)
		else:
			# 未扩容锁定槽位
			var lock_style := StyleBoxFlat.new()
			lock_style.bg_color = Color(0.10, 0.08, 0.07, 0.8)
			lock_style.border_color = Color(0.25, 0.20, 0.18, 0.6)
			lock_style.set_border_width_all(1)
			lock_style.set_corner_radius_all(4)
			btn.add_theme_stylebox_override("normal", lock_style)
			
			var lock_lbl := Label.new()
			lock_lbl.text = "🔒"
			lock_lbl.add_theme_font_size_override("font_size", 14)
			lock_lbl.add_theme_color_override("font_color", Color(0.5, 0.45, 0.4))
			lock_lbl.position = Vector2(17, 16)
			lock_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			btn.add_child(lock_lbl)

func _refresh_upgrade_button() -> void:
	if not GameState.inventory or not upgrade_btn:
		return
	var inv: InventoryManager = GameState.inventory
	var cap: int = inv.capacity
	var cost: int = inv.get_upgrade_cost()
	var next_cap: int = inv.get_next_capacity()

	if cap >= InventoryManager.MAX_CAPACITY:
		upgrade_btn.text = "✔ 背包已扩容至最大容量 (36格)"
		upgrade_btn.disabled = true
	else:
		upgrade_btn.text = "【扩容背包至 %d 格】 消耗 %d 文" % [next_cap, cost]
		upgrade_btn.disabled = (GameState.money < cost)

func _on_upgrade_pressed() -> void:
	if not GameState.inventory:
		return
	var inv: InventoryManager = GameState.inventory
	var cost: int = inv.get_upgrade_cost()
	if GameState.spend_money(cost):
		inv.upgrade_backpack()
		_refresh_all()

func _on_slot_hover(idx: int) -> void:
	if not GameState.inventory or not item_info_label:
		return
	var inv: InventoryManager = GameState.inventory
	if idx >= inv.capacity:
		item_info_label.text = "【未扩容槽位】需花费铜钱扩容背包后解锁使用。"
		return
	var slot: Dictionary = inv.slots[idx]
	if slot.is_empty():
		item_info_label.text = "【空槽位】可存放工具、收集材料或农作物。"
	else:
		var n: String = slot.get("name", "")
		var c: int = slot.get("count", 1)
		var d: String = slot.get("desc", "")
		var p: int = slot.get("sell_price", 0)
		var price_str := "不可售卖" if p == 0 else "出货收购价：%d 文/个" % p
		item_info_label.text = "【%s】x%d | %s\n%s" % [n, c, price_str, d]

func _on_slot_unhover() -> void:
	if item_info_label:
		item_info_label.text = "鼠标悬停在物品上方查看详细信息。"
