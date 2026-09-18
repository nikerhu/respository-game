class_name FarmingHotbar
extends Control

signal tool_selected(tool_id: int)
signal backpack_toggle_requested()

const SLOT_COUNT: int = 6
const SLOT_SIZE := Vector2(56, 56)

var active_slot: int = 1 # 1-indexed (1..6)
var slot_panels: Array[PanelContainer] = []
var highlight_rects: Array[ReferenceRect] = []
var tooltip_card: PanelContainer
var tooltip_title: Label
var tooltip_role: Label
var tooltip_purpose: Label
var hovered_slot: int = -1
var hotbar_frame: PanelContainer
var backpack_btn: Button

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_ui()
	_select_slot(1)

func _build_ui() -> void:
	# 居中放置在屏幕底部 (总宽约 6 * 56 + 5 * 8 + 24 + 104 = 484 px, 屏幕宽 1280, 高 720)
	var bar_width: float = SLOT_COUNT * SLOT_SIZE.x + (SLOT_COUNT - 1) * 8.0 + 24.0 + 104.0
	var bar_height: float = SLOT_SIZE.y + 16.0
	
	hotbar_frame = PanelContainer.new()
	hotbar_frame.name = "HotbarFrame"
	hotbar_frame.custom_minimum_size = Vector2(bar_width, bar_height)
	hotbar_frame.position = Vector2((1280.0 - bar_width) / 2.0, 720.0 - bar_height - 12.0)
	hotbar_frame.mouse_filter = Control.MOUSE_FILTER_STOP
	
	var frame_style := StyleBoxFlat.new()
	frame_style.bg_color = Color(0.12, 0.08, 0.05, 0.88)
	frame_style.border_color = Color("#8c6239")
	frame_style.set_border_width_all(3)
	frame_style.set_corner_radius_all(6)
	frame_style.content_margin_left = 10
	frame_style.content_margin_right = 10
	frame_style.content_margin_top = 8
	frame_style.content_margin_bottom = 8
	hotbar_frame.add_theme_stylebox_override("panel", frame_style)
	add_child(hotbar_frame)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 8)
	hotbar_frame.add_child(hbox)

	slot_panels.clear()
	highlight_rects.clear()

	for i in range(1, SLOT_COUNT + 1):
		var tool_cfg: Dictionary = ToolManager.TOOLS_CONFIG.get(i, {})
		var slot := PanelContainer.new()
		slot.custom_minimum_size = SLOT_SIZE
		slot.mouse_filter = Control.MOUSE_FILTER_STOP
		
		# 木质槽位底板
		var slot_style := StyleBoxFlat.new()
		slot_style.bg_color = Color(0.24, 0.17, 0.12, 0.95)
		slot_style.border_color = Color(0.38, 0.28, 0.20, 1.0)
		slot_style.set_border_width_all(2)
		slot_style.set_corner_radius_all(4)
		slot.add_theme_stylebox_override("panel", slot_style)

		# 内部控件：数字标号 + 图标 + 高亮红框
		var slot_inner := Control.new()
		slot_inner.custom_minimum_size = SLOT_SIZE
		slot_inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(slot_inner)

		# 1. 数字标号 (左上角)
		var num_lbl := Label.new()
		num_lbl.text = str(i)
		num_lbl.position = Vector2(4, 2)
		num_lbl.add_theme_font_size_override("font_size", 12)
		num_lbl.add_theme_color_override("font_color", Color("#f5ecd7"))
		slot_inner.add_child(num_lbl)

		# 2. 农具像素图标 (居中 32x32，放大至 36x36 保持近邻插值)
		var icon_rect := TextureRect.new()
		var tex_path: String = tool_cfg.get("icon_path", "")
		if ResourceLoader.exists(tex_path):
			icon_rect.texture = load(tex_path)
		icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon_rect.custom_minimum_size = Vector2(36, 36)
		icon_rect.size = Vector2(36, 36)
		icon_rect.position = Vector2((SLOT_SIZE.x - 36) / 2.0, (SLOT_SIZE.y - 36) / 2.0 + 2)
		icon_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		slot_inner.add_child(icon_rect)

		# 3. 经典星露谷红色高亮外框 (Selected Box)
		var sel_rect := ReferenceRect.new()
		sel_rect.position = Vector2(-1, -1)
		sel_rect.size = SLOT_SIZE + Vector2(2, 2)
		sel_rect.border_color = Color("#ff3333") # 鲜明红框
		sel_rect.border_width = 3.5
		sel_rect.editor_only = false
		sel_rect.visible = (i == active_slot)
		slot_inner.add_child(sel_rect)
		highlight_rects.append(sel_rect)

		# 鼠标交互绑定
		var slot_idx: int = i
		slot.gui_input.connect(func(event: InputEvent):
			if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
				_select_slot(slot_idx)
				get_viewport().set_input_as_handled()
		)
		slot.mouse_entered.connect(func():
			_show_tooltip(slot_idx, slot.global_position)
		)
		slot.mouse_exited.connect(func():
			_hide_tooltip(slot_idx)
		)

		hbox.add_child(slot)
		slot_panels.append(slot)

	# 右侧增加背包按钮
	backpack_btn = Button.new()
	backpack_btn.name = "BackpackBtn"
	backpack_btn.text = "🎒 行囊 [B]"
	backpack_btn.custom_minimum_size = Vector2(96, SLOT_SIZE.y)
	backpack_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	var bp_style := StyleBoxFlat.new()
	bp_style.bg_color = Color(0.24, 0.17, 0.12, 0.95)
	bp_style.border_color = Color("#d4af37")
	bp_style.set_border_width_all(2)
	bp_style.set_corner_radius_all(4)
	backpack_btn.add_theme_stylebox_override("normal", bp_style)
	backpack_btn.add_theme_font_size_override("font_size", 14)
	backpack_btn.add_theme_color_override("font_color", Color("#ffd700"))
	backpack_btn.pressed.connect(func():
		backpack_toggle_requested.emit()
	)
	hbox.add_child(backpack_btn)

	_build_tooltip_card()

func _build_tooltip_card() -> void:
	tooltip_card = PanelContainer.new()
	tooltip_card.visible = false
	tooltip_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	var tip_style := StyleBoxFlat.new()
	tip_style.bg_color = Color(0.10, 0.07, 0.04, 0.95)
	tip_style.border_color = Color("#d4af37") # 典雅金边
	tip_style.set_border_width_all(2)
	tip_style.set_corner_radius_all(4)
	tip_style.content_margin_left = 12
	tip_style.content_margin_right = 12
	tip_style.content_margin_top = 8
	tip_style.content_margin_bottom = 8
	tooltip_card.add_theme_stylebox_override("panel", tip_style)
	
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 3)
	tooltip_card.add_child(vbox)

	tooltip_title = Label.new()
	tooltip_title.add_theme_font_size_override("font_size", 14)
	tooltip_title.add_theme_color_override("font_color", Color("#ffd700"))
	vbox.add_child(tooltip_title)

	tooltip_role = Label.new()
	tooltip_role.add_theme_font_size_override("font_size", 12)
	tooltip_role.add_theme_color_override("font_color", Color("#e8dfd8"))
	vbox.add_child(tooltip_role)

	tooltip_purpose = Label.new()
	tooltip_purpose.add_theme_font_size_override("font_size", 12)
	tooltip_purpose.add_theme_color_override("font_color", Color("#98d878"))
	vbox.add_child(tooltip_purpose)

	add_child(tooltip_card)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		match event.keycode:
			KEY_1: _select_slot(1)
			KEY_2: _select_slot(2)
			KEY_3: _select_slot(3)
			KEY_4: _select_slot(4)
			KEY_5: _select_slot(5)
			KEY_6: _select_slot(6)
			KEY_B, KEY_TAB:
				backpack_toggle_requested.emit()
				get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			var next_s = active_slot - 1
			if next_s < 1: next_s = SLOT_COUNT
			_select_slot(next_s)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			var next_s = active_slot + 1
			if next_s > SLOT_COUNT: next_s = 1
			_select_slot(next_s)

func _select_slot(idx: int) -> void:
	if idx < 1 or idx > SLOT_COUNT:
		return
	active_slot = idx
	for i in range(highlight_rects.size()):
		highlight_rects[i].visible = (i + 1 == active_slot)
	
	# 如果悬停在此处，同步刷新
	if hovered_slot == active_slot and tooltip_card.visible:
		_update_tooltip_content(active_slot)

	tool_selected.emit(active_slot)

func get_current_tool_id() -> int:
	return active_slot

func _show_tooltip(idx: int, slot_pos: Vector2) -> void:
	hovered_slot = idx
	_update_tooltip_content(idx)
	tooltip_card.visible = true
	# 摆在槽位正上方
	tooltip_card.reset_size()
	tooltip_card.position = Vector2(slot_pos.x - 30, slot_pos.y - tooltip_card.size.y - 10)

func _update_tooltip_content(idx: int) -> void:
	var cfg: Dictionary = ToolManager.TOOLS_CONFIG.get(idx, {})
	var prefix: String = ""
	match idx:
		1: prefix = "🪓 "
		2: prefix = "⛏️ "
		3: prefix = "💧 "
		4: prefix = "⚔️ "
		5: prefix = "🔨 "
		6: prefix = "🌾 "
	tooltip_title.text = "[%d] %s%s" % [idx, prefix, cfg.get("name", "")]
	tooltip_role.text = "作用：%s" % cfg.get("role", "")
	tooltip_purpose.text = "用途：%s" % cfg.get("purpose", "")

func _hide_tooltip(idx: int) -> void:
	if hovered_slot == idx:
		hovered_slot = -1
		tooltip_card.visible = false

func is_mouse_over_hotbar(screen_pos: Vector2) -> bool:
	if not hotbar_frame or not is_instance_valid(hotbar_frame):
		return false
	var rect := Rect2(hotbar_frame.global_position, hotbar_frame.size)
	return rect.has_point(screen_pos)
