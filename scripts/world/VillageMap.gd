extends Node2D

const PLAYER_SCENE := preload("res://scenes/player/Player.tscn")
const FX_SCRIPT := preload("res://scripts/world/EnvironmentFX.gd")
const MailboxScript := preload("res://scripts/world/Mailbox.gd")
const ShippingBinScript := preload("res://scripts/world/ShippingBin.gd")
const BackpackDialogScript := preload("res://scripts/ui/BackpackDialog.gd")
const MailboxDialogScript := preload("res://scripts/ui/MailboxDialog.gd")
const ShippingBinUIScript := preload("res://scripts/ui/ShippingBinUI.gd")

var HOME_DOOR := Vector2(580, 250)
var east_exit_pos := Vector2(1250, 275)

var player
var prompt_label: Label
var objective_label: Label
var direction_label: Label
var home_overlay: Control
var dialog_panel: PanelContainer
var dialog_name: Label
var dialog_text: Label
var return_button: Button
var fade_rect: ColorRect

var hud_dialog_panel: PanelContainer
var hud_dialog_name: Label
var hud_dialog_text: Label
var hud_dialog_hint: Label
var hud_dialog_active: bool = false
var is_traveling: bool = false

var near_home: bool = false
var dialog_lines: Array = []
var dialog_index: int = 0
var in_dialog: bool = false

var soil_layer: TileMapLayer
var hotbar: FarmingHotbar
var target_reticle: Node2D

var mailbox: Node2D
var shipping_bin: Node2D
var mailbox_pos: Vector2 = Vector2(745, 248)
var shipping_bin_pos: Vector2 = Vector2(810, 248)
var near_mailbox: bool = false
var near_shipping_bin: bool = false

var backpack_dialog: Control
var mailbox_dialog: Control
var shipping_bin_ui: Control

class ReticleDrawer extends Node2D:
	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, Vector2(32, 32)), Color(1.0, 1.0, 1.0, 0.38), false, 1.8)
		var c_gold := Color(1.0, 0.85, 0.25, 0.85)
		draw_line(Vector2(0, 0), Vector2(6, 0), c_gold, 2.0)
		draw_line(Vector2(0, 0), Vector2(0, 6), c_gold, 2.0)
		draw_line(Vector2(32, 0), Vector2(26, 0), c_gold, 2.0)
		draw_line(Vector2(32, 0), Vector2(32, 6), c_gold, 2.0)
		draw_line(Vector2(0, 32), Vector2(6, 32), c_gold, 2.0)
		draw_line(Vector2(0, 32), Vector2(0, 26), c_gold, 2.0)
		draw_line(Vector2(32, 32), Vector2(26, 32), c_gold, 2.0)
		draw_line(Vector2(32, 32), Vector2(32, 26), c_gold, 2.0)

func _ready() -> void:
	y_sort_enabled = true
	_add_map()
	_add_environment_fx()
	_add_collisions()
	_add_player()
	_add_reticle()
	_add_ui()
	GameState.objective_changed.connect(_update_objective)
	_update_objective(GameState.objective)

func _add_map() -> void:
	var tileset: TileSet = load("res://resources/tilesets/world_tileset.tres")
	if not tileset:
		printerr("Failed to load world_tileset.tres")
		return
		
	var ground := TileMapLayer.new()
	ground.name = "GroundLayer"
	ground.z_index = -100
	add_child(ground)

	var soil := TileMapLayer.new()
	soil.name = "SoilLayer"
	soil.z_index = -50
	soil.y_sort_enabled = false
	soil.tile_set = StartingFarmBuilder.create_soil_tileset()
	add_child(soil)
	soil_layer = soil
	
	var obstacles := TileMapLayer.new()
	obstacles.name = "ObstacleLayer"
	obstacles.z_index = 0
	obstacles.y_sort_enabled = true
	add_child(obstacles)
	
	var farm_info: Dictionary = StartingFarmBuilder.build_starting_farm(self, ground, obstacles, tileset)
	HOME_DOOR = farm_info.get("door_pos", Vector2(580, 250))
	east_exit_pos = farm_info.get("road_exit_pos", Vector2(1250, 275))
	mailbox = farm_info.get("mailbox", null)
	shipping_bin = farm_info.get("shipping_bin", null)
	mailbox_pos = farm_info.get("mailbox_pos", Vector2(745, 248))
	shipping_bin_pos = farm_info.get("shipping_bin_pos", Vector2(810, 248))
	if mailbox:
		mailbox.mailbox_opened.connect(_open_mailbox)
	if shipping_bin:
		shipping_bin.shipping_bin_opened.connect(_open_shipping_bin)

func _add_reticle() -> void:
	target_reticle = ReticleDrawer.new()
	target_reticle.name = "TargetReticle"
	target_reticle.z_index = 25
	target_reticle.y_sort_enabled = false
	add_child(target_reticle)

func _add_environment_fx() -> void:
	var fx := FX_SCRIPT.new()
	fx.z_index = -10
	add_child(fx)

func _add_player() -> void:
	player = PLAYER_SCENE.instantiate()
	# Spawn on the cozy lawn in front of the farmhouse front door
	player.position = Vector2(580, 285)
	player.z_index = 0
	player.y_sort_enabled = false # 铁律一：实体内部严禁开启y_sort_enabled，必须以脚底全局Y整体排序
	add_child(player)
	player.camera.limit_left = 0
	player.camera.limit_top = 0
	player.camera.limit_right = 1280
	player.camera.limit_bottom = 2048 # Map height 2048 (1/8 house, 7/8 wasteland)

func _add_ui() -> void:
	var canvas := CanvasLayer.new()
	canvas.layer = 20
	add_child(canvas)
	var ui := Control.new()
	ui.theme = UITheme.create_theme()
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(ui)

	var top := PanelContainer.new()
	top.position = Vector2(12, 12)
	top.size = Vector2(720, 64)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(top)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	top.add_child(row)
	var who := Label.new()
	who.text = "主角：%s" % GameState.player_name
	who.custom_minimum_size = Vector2(180, 36)
	who.add_theme_color_override("font_color", Color("#24160c"))
	who.add_theme_font_size_override("font_size", 20)
	row.add_child(who)
	objective_label = Label.new()
	objective_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	objective_label.add_theme_color_override("font_color", Color("#24160c"))
	objective_label.add_theme_font_size_override("font_size", 19)
	row.add_child(objective_label)

	var wenkai_font: Font = load("res://assets/fonts/fusion_pixel.woff2")

	# 右上角家的方向：纯黑清晰粗描边
	direction_label = Label.new()
	direction_label.position = Vector2(920, 24)
	direction_label.size = Vector2(340, 38)
	direction_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	if wenkai_font:
		direction_label.add_theme_font_override("font", wenkai_font)
	direction_label.add_theme_font_size_override("font_size", 22)
	direction_label.add_theme_color_override("font_color", Color("#ffffff"))
	direction_label.add_theme_color_override("font_outline_color", Color("#000000"))
	direction_label.add_theme_constant_override("outline_size", 8)
	direction_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(direction_label)

	prompt_label = Label.new()
	prompt_label.position = Vector2(280, 575)
	prompt_label.size = Vector2(720, 46)
	prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt_label.add_theme_font_size_override("font_size", 24)
	prompt_label.add_theme_color_override("font_color", Color("#fffae8"))
	prompt_label.add_theme_color_override("font_outline_color", Color("#281608"))
	prompt_label.add_theme_constant_override("outline_size", 6)
	prompt_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prompt_label.visible = false
	ui.add_child(prompt_label)

	# 底部 6 大星露谷经典快捷工具栏
	hotbar = FarmingHotbar.new()
	hotbar.name = "FarmingHotbar"
	ui.add_child(hotbar)
	hotbar.backpack_toggle_requested.connect(_toggle_backpack)

	# 背包界面
	backpack_dialog = BackpackDialogScript.new()
	ui.add_child(backpack_dialog)

	# 信箱与任务界面
	mailbox_dialog = MailboxDialogScript.new()
	ui.add_child(mailbox_dialog)

	# 出货大木桶界面
	shipping_bin_ui = ShippingBinUIScript.new()
	ui.add_child(shipping_bin_ui)

	fade_rect = ColorRect.new()
	fade_rect.color = Color(0,0,0,0)
	fade_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(fade_rect)

	# HUD Dialog Panel (placed after fade_rect so it's always readable)
	hud_dialog_panel = PanelContainer.new()
	hud_dialog_panel.position = Vector2(220, 440)
	hud_dialog_panel.size = Vector2(840, 190)
	hud_dialog_panel.visible = false
	
	var dlg_style := StyleBoxFlat.new()
	dlg_style.bg_color = Color("#fffdf5")
	dlg_style.border_color = Color("#5b412f")
	dlg_style.border_width_left = 3
	dlg_style.border_width_top = 3
	dlg_style.border_width_right = 3
	dlg_style.border_width_bottom = 3
	dlg_style.corner_radius_top_left = 10
	dlg_style.corner_radius_top_right = 10
	dlg_style.corner_radius_bottom_left = 10
	dlg_style.corner_radius_bottom_right = 10
	dlg_style.content_margin_left = 24
	dlg_style.content_margin_right = 24
	dlg_style.content_margin_top = 16
	dlg_style.content_margin_bottom = 16
	hud_dialog_panel.add_theme_stylebox_override("panel", dlg_style)
	ui.add_child(hud_dialog_panel)
	
	var hud_vbox := VBoxContainer.new()
	hud_vbox.add_theme_constant_override("separation", 8)
	hud_dialog_panel.add_child(hud_vbox)
	
	hud_dialog_name = Label.new()
	hud_dialog_name.add_theme_font_size_override("font_size", 26)
	hud_dialog_name.add_theme_color_override("font_color", Color("#5c2808"))
	hud_vbox.add_child(hud_dialog_name)
	
	hud_dialog_text = Label.new()
	hud_dialog_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hud_dialog_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hud_dialog_text.add_theme_font_size_override("font_size", 21)
	hud_dialog_text.add_theme_color_override("font_color", Color("#24160c"))
	hud_vbox.add_child(hud_dialog_text)
	
	hud_dialog_hint = Label.new()
	hud_dialog_hint.text = "按 E / 回车继续"
	hud_dialog_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hud_dialog_hint.add_theme_color_override("font_color", Color("#7c5234"))
	hud_vbox.add_child(hud_dialog_hint)

	_build_home_overlay(ui)

func _build_home_overlay(ui: Control) -> void:
	home_overlay = Control.new()
	home_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	home_overlay.visible = false
	ui.add_child(home_overlay)

	var interior := TextureRect.new()
	interior.texture = load("res://assets/interior/home_interior.png")
	interior.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	interior.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	interior.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	home_overlay.add_child(interior)

	var shade := ColorRect.new()
	shade.color = Color(0.04, 0.02, 0.01, 0.14)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	home_overlay.add_child(shade)

	var title := Label.new()
	title.text = "家"
	title.position = Vector2(40, 24)
	title.size = Vector2(180, 44)
	title.add_theme_font_size_override("font_size", 34)
	home_overlay.add_child(title)

	var portrait_panel := PanelContainer.new()
	portrait_panel.position = Vector2(55, 170)
	portrait_panel.size = Vector2(300, 360)
	home_overlay.add_child(portrait_panel)
	var portrait := TextureRect.new()
	portrait.texture = load("res://assets/ui/father_portrait.png")
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait_panel.add_child(portrait)

	dialog_panel = PanelContainer.new()
	dialog_panel.position = Vector2(380, 410)
	dialog_panel.size = Vector2(840, 235)
	home_overlay.add_child(dialog_panel)
	var dialog_box := VBoxContainer.new()
	dialog_box.add_theme_constant_override("separation", 8)
	dialog_panel.add_child(dialog_box)
	dialog_name = Label.new()
	dialog_name.add_theme_font_size_override("font_size", 27)
	dialog_name.add_theme_color_override("font_color", Color("#5c2808"))
	dialog_box.add_child(dialog_name)
	dialog_text = Label.new()
	dialog_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialog_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	dialog_text.add_theme_font_size_override("font_size", 22)
	dialog_text.add_theme_color_override("font_color", Color("#24160c"))
	dialog_box.add_child(dialog_text)
	var hint := Label.new()
	hint.text = "按 E / 回车继续"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hint.add_theme_color_override("font_color", Color("#7c5234"))
	dialog_box.add_child(hint)

	return_button = Button.new()
	return_button.text = "返回院子"
	return_button.position = Vector2(1010, 660)
	return_button.size = Vector2(190, 44)
	return_button.visible = false
	return_button.pressed.connect(_leave_home)
	home_overlay.add_child(return_button)

func _toggle_backpack() -> void:
	if mailbox_dialog and mailbox_dialog.visible:
		mailbox_dialog.close()
	if shipping_bin_ui and shipping_bin_ui.visible:
		shipping_bin_ui.close()
	if backpack_dialog:
		backpack_dialog.toggle()

func _open_mailbox() -> void:
	if backpack_dialog and backpack_dialog.visible:
		backpack_dialog.close()
	if shipping_bin_ui and shipping_bin_ui.visible:
		shipping_bin_ui.close()
	if mailbox:
		mailbox.mark_read()
	if mailbox_dialog:
		mailbox_dialog.open()

func _open_shipping_bin() -> void:
	if backpack_dialog and backpack_dialog.visible:
		backpack_dialog.close()
	if mailbox_dialog and mailbox_dialog.visible:
		mailbox_dialog.close()
	if shipping_bin_ui:
		shipping_bin_ui.open()

func _is_any_overlay_open() -> bool:
	return in_dialog or (home_overlay and home_overlay.visible) or hud_dialog_active or is_traveling or (backpack_dialog and backpack_dialog.visible) or (mailbox_dialog and mailbox_dialog.visible) or (shipping_bin_ui and shipping_bin_ui.visible)

func _process(_delta: float) -> void:
	if player == null:
		return
	near_home = player.position.distance_to(HOME_DOOR) < 55.0
	near_mailbox = player.position.distance_to(mailbox_pos) < 45.0
	near_shipping_bin = player.position.distance_to(shipping_bin_pos) < 45.0

	if not _is_any_overlay_open():
		if near_mailbox:
			prompt_label.visible = true
			prompt_label.text = "【信箱与任务】按 E 查看"
		elif near_shipping_bin:
			prompt_label.visible = true
			prompt_label.text = "【出货大木桶】按 E 售卖物资"
		elif near_home:
			prompt_label.visible = true
			prompt_label.text = "【自己的家】按 E 进入"
		else:
			prompt_label.visible = false
	else:
		prompt_label.visible = false

	# If player walks out east road (x > 1245): trigger module travel!
	if not is_traveling and not _is_any_overlay_open() and player.position.x > 1245 and abs(player.position.y - east_exit_pos.y) < 45.0:
		_travel_to_village()

	if not GameState.father_talk_finished:
		direction_label.text = "家的方向：%s" % _direction_arrow(HOME_DOOR - player.position)
	else:
		direction_label.text = "已经回到家了，可以继续熟悉村子。"

	# 更新农具瞄准瓦片选框 (鼠标优先，若鼠标在近身120px内则吸附鼠标所在瓦片，否则吸附身前瓦片)
	if target_reticle and player:
		var p_pos: Vector2 = player.position
		var mouse_world: Vector2 = get_global_mouse_position()
		var d: float = p_pos.distance_to(mouse_world)
		var target_tile: Vector2i
		if d <= 120.0:
			target_tile = Vector2i(floor(mouse_world.x / 32.0), floor(mouse_world.y / 32.0))
		else:
			var f: Vector2 = player.facing if "facing" in player else Vector2.DOWN
			var forward_offset := Vector2.ZERO
			if abs(f.x) > abs(f.y):
				forward_offset = Vector2(sign(f.x) * 32.0, 0)
			else:
				forward_offset = Vector2(0, sign(f.y) * 32.0)
			var aim_world_pos: Vector2 = p_pos + forward_offset
			target_tile = Vector2i(floor(aim_world_pos.x / 32.0), floor(aim_world_pos.y / 32.0))
		target_reticle.position = Vector2(target_tile.x * 32.0, target_tile.y * 32.0)

func _direction_arrow(v: Vector2) -> String:
	if v.length() < 100.0:
		return "就在附近"
	var angle := atan2(v.y, v.x)
	var sector := int(round(angle / (PI / 4.0)))
	match sector:
		-4, 4:
			return "←"
		-3:
			return "↖"
		-2:
			return "↑"
		-1:
			return "↗"
		0:
			return "→"
		1:
			return "↘"
		2:
			return "↓"
		3:
			return "↙"
	return "·"

# 顶层直接捕获鼠标左键与快捷农具键，绝不被任何 Control 节点拦截
func _input(event: InputEvent) -> void:
	# ESC 键关闭任意打开的 UI 弹窗
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		if backpack_dialog and backpack_dialog.visible:
			backpack_dialog.close()
			get_viewport().set_input_as_handled()
			return
		if mailbox_dialog and mailbox_dialog.visible:
			mailbox_dialog.close()
			get_viewport().set_input_as_handled()
			return
		if shipping_bin_ui and shipping_bin_ui.visible:
			shipping_bin_ui.close()
			get_viewport().set_input_as_handled()
			return

	if _is_any_overlay_open():
		return

	# 快捷键 B 键与 Tab 键开启/关闭背包
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_B or event.keycode == KEY_TAB:
			_toggle_backpack()
			get_viewport().set_input_as_handled()
			return

	# 鼠标左键使用当前工具
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		# 若点击在底部工具栏自身矩形上，放行给工具栏选槽
		if hotbar and hotbar.is_mouse_over_hotbar(event.position):
			return
		# 若点击在左上角人物 HUD 面板上，忽略
		if event.position.y < 80.0 and event.position.x < 740.0:
			return

		var click_world: Vector2 = get_canvas_transform().affine_inverse() * event.position

		# 鼠标靠近直接点击邮筒或出货大木桶交互
		if player and player.position.distance_to(click_world) <= 120.0:
			if click_world.distance_to(mailbox_pos) <= 32.0:
				_open_mailbox()
				get_viewport().set_input_as_handled()
				return
			elif click_world.distance_to(shipping_bin_pos) <= 36.0:
				_open_shipping_bin()
				get_viewport().set_input_as_handled()
				return

		_trigger_tool_at(click_world, true)
		get_viewport().set_input_as_handled()
		return

	# 键盘空格键、F 键使用当前工具
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_SPACE or event.keycode == KEY_F:
			_trigger_tool_at(Vector2.ZERO, false)
			get_viewport().set_input_as_handled()
			return

func _unhandled_input(event: InputEvent) -> void:
	if in_dialog and (event.is_action_pressed("interact") or event.is_action_pressed("confirm")):
		_next_dialog()
		get_viewport().set_input_as_handled()
		return
	if not _is_any_overlay_open() and event.is_action_pressed("interact"):
		if near_mailbox:
			_open_mailbox()
			get_viewport().set_input_as_handled()
			return
		elif near_shipping_bin:
			_open_shipping_bin()
			get_viewport().set_input_as_handled()
			return
		elif near_home:
			_enter_home()
			get_viewport().set_input_as_handled()
			return

func _trigger_tool_at(click_world_pos: Vector2, is_mouse: bool = true) -> void:
	if not player or not hotbar or not soil_layer:
		return

	var current_tool: int = hotbar.get_current_tool_id()
	var target_tile: Vector2i
	var hit_pos: Vector2

	if is_mouse:
		var p_pos: Vector2 = player.position
		var d: float = p_pos.distance_to(click_world_pos)
		if d <= 120.0:
			target_tile = Vector2i(floor(click_world_pos.x / 32.0), floor(click_world_pos.y / 32.0))
			hit_pos = click_world_pos
			# 角色自动朝向鼠标所点击的目标点
			var diff: Vector2 = click_world_pos - p_pos
			if diff.length() > 0.1:
				player.facing = diff.normalized()
				if player.has_method("_update_direction"):
					player._update_direction()
		else:
			# 点击距离较远时：角色转向该方向，击打身前 1 格
			var diff: Vector2 = click_world_pos - p_pos
			if diff.length() > 0.1:
				player.facing = diff.normalized()
				if player.has_method("_update_direction"):
					player._update_direction()
			var f: Vector2 = player.facing
			var forward_offset := Vector2(sign(f.x) * 32.0 if abs(f.x) > abs(f.y) else 0.0, sign(f.y) * 32.0 if abs(f.y) >= abs(f.x) else 0.0)
			var aim_pos: Vector2 = p_pos + forward_offset
			target_tile = Vector2i(floor(aim_pos.x / 32.0), floor(aim_pos.y / 32.0))
			hit_pos = Vector2(target_tile.x * 32.0 + 16.0, target_tile.y * 32.0 + 16.0)
	else:
		# 键盘使用：击打角色面朝前方 1 格
		var f: Vector2 = player.facing if "facing" in player else Vector2.DOWN
		var forward_offset := Vector2(sign(f.x) * 32.0 if abs(f.x) > abs(f.y) else 0.0, sign(f.y) * 32.0 if abs(f.y) >= abs(f.x) else 0.0)
		var aim_pos: Vector2 = player.position + forward_offset
		target_tile = Vector2i(floor(aim_pos.x / 32.0), floor(aim_pos.y / 32.0))
		hit_pos = Vector2(target_tile.x * 32.0 + 16.0, target_tile.y * 32.0 + 16.0)

	var target_center := Vector2(target_tile.x * 32.0 + 16.0, target_tile.y * 32.0 + 16.0)

	# 角色挥舞动作反馈
	_play_tool_swing_fx(player, hit_pos, current_tool)

	# 执行底层工具状态机
	var res: Dictionary = ToolManager.execute_tool(current_tool, target_tile, target_center, hit_pos, soil_layer, self, player)

	var msg: String = res.get("message", "")
	var success: bool = res.get("success", false)
	var col := Color("#ffd700") if success else Color("#e0c8b0")
	if res.get("type", "") == "soil_watered":
		col = Color("#55aaff")
	elif res.get("type", "") == "soil_tilled":
		col = Color("#e6a15c")
	elif res.get("type", "") == "item_gained":
		col = Color("#a3e635")

	if msg != "":
		_show_floating_text(target_center + Vector2(0, -14), msg, col)

# 工具挥舞动效：角色微冲刺与农具动画
func _play_tool_swing_fx(p: CharacterBody2D, target_world: Vector2, tool_id: int) -> void:
	if not p:
		return
	var s: Node2D = p.get_node_or_null("AnimatedSprite2D")
	if s:
		var dir := (target_world - p.position).normalized()
		var tw := p.create_tween()
		tw.tween_property(s, "offset", dir * 6.0, 0.07)
		tw.tween_property(s, "offset", Vector2.ZERO, 0.07)
	if tool_id == ToolManager.ToolType.HOE:
		p.use_tool("hoe")
	elif tool_id == ToolManager.ToolType.WATERING_CAN:
		p.use_tool("watering")

func _show_floating_text(world_pos: Vector2, text: String, color: Color) -> void:
	var lbl := Label.new()
	lbl.text = text
	lbl.position = world_pos - Vector2(120, 10)
	lbl.custom_minimum_size = Vector2(240, 26)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 16)
	lbl.add_theme_color_override("font_color", color)
	lbl.add_theme_color_override("font_outline_color", Color("#1a1008"))
	lbl.add_theme_constant_override("outline_size", 5)
	lbl.z_index = 30
	lbl.y_sort_enabled = false
	add_child(lbl)

	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(lbl, "position:y", lbl.position.y - 30.0, 0.85).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.85).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(lbl.queue_free)

func _travel_to_village() -> void:
	is_traveling = true
	if player and "can_move" in player:
		player.can_move = false
	await _fade_to_black(0.20)
	player.position = Vector2(1200, 275)
	
	dialog_lines = [
		{"speaker": "系统", "text": "你沿着东侧乡间小路信步前行。前方微风拂面，桃花芳菲，古文村的集市与桃园近在眼前！"},
		{"speaker": GameState.player_name, "text": "沿着这条东路走，就能去往村子中心了。等把荒地开垦完毕，我就去村里拜访邻里乡亲。"},
		{"speaker": "系统提示", "text": "【下一地图模块接口】东侧道路畅通无阻，已打通农场与村庄桃园的地图连接机制！"}
	]
	dialog_index = 0
	in_dialog = true
	hud_dialog_active = true
	hud_dialog_panel.visible = true
	_show_hud_dialog()
	
	var tw := create_tween()
	tw.tween_property(fade_rect, "color", Color(0, 0, 0, 0), 0.20)
	await tw.finished

func _enter_home() -> void:
	if player and "can_move" in player:
		player.can_move = false
	await _fade_to_black()
	home_overlay.visible = true
	fade_rect.color = Color(0,0,0,0)
	_start_father_dialog()

func _start_father_dialog() -> void:
	dialog_lines = [
		{"speaker": "旁白", "text": "你推开家门。熟悉的泥墙、木桌和饭香，让一路上的疲惫一下松了下来。"},
		{"speaker": "爸爸", "text": "%s，回来啦。路上累不累？先把东西放下。" % GameState.player_name},
		{"speaker": GameState.player_name, "text": "爸，我回来了。"},
		{"speaker": "爸爸", "text": "回来就好。工作的事情先不急，家里永远有你的地方。"},
		{"speaker": "系统", "text": "爸爸的详细沟通内容将在后续继续补充；当前“找到家 → 进入 → 对话”的流程已经完成。"}
	]
	dialog_index = 0
	in_dialog = true
	hud_dialog_active = false
	return_button.visible = false
	_show_home_dialog()

func _show_home_dialog() -> void:
	var line: Dictionary = dialog_lines[dialog_index]
	dialog_name.text = str(line.get("speaker", ""))
	dialog_text.text = str(line.get("text", ""))

func _show_hud_dialog() -> void:
	var line: Dictionary = dialog_lines[dialog_index]
	hud_dialog_name.text = str(line.get("speaker", ""))
	hud_dialog_text.text = str(line.get("text", ""))

func _next_dialog() -> void:
	dialog_index += 1
	if dialog_index >= dialog_lines.size():
		in_dialog = false
		if hud_dialog_active:
			hud_dialog_active = false
			hud_dialog_panel.visible = false
			if player and "can_move" in player:
				player.can_move = true
			is_traveling = false
			return
			
		GameState.father_talk_finished = true
		GameState.set_objective("已完成：找到自己的家，并和爸爸进行了第一次沟通。")
		dialog_name.text = "剧情完成"
		dialog_text.text = "第一段归乡流程已经结束。下一步可以继续增加爸爸的正式对话和农村生活玩法。"
		return_button.visible = true
		return
		
	if hud_dialog_active:
		_show_hud_dialog()
	else:
		_show_home_dialog()

func _leave_home() -> void:
	home_overlay.visible = false
	player.can_move = true

func _fade_to_black(duration: float = 0.30) -> void:
	fade_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	var tween := create_tween()
	tween.tween_property(fade_rect, "color", Color(0,0,0,1), duration)
	await tween.finished
	await get_tree().create_timer(0.08).timeout
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE

func _update_objective(text: String) -> void:
	if objective_label != null:
		objective_label.text = "当前目标：" + text

func _add_rect_block(center: Vector2, size: Vector2) -> void:
	var body := StaticBody2D.new()
	body.position = center
	body.collision_layer = 1
	body.collision_mask = 0
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	add_child(body)

func _add_circle_block(center: Vector2, radius: float) -> void:
	var body := StaticBody2D.new()
	body.position = center
	body.collision_layer = 1
	body.collision_mask = 0
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = radius
	collision.shape = shape
	body.add_child(collision)
	add_child(body)

func _add_collisions() -> void:
	# 地图外围四边界碰撞（开局农场地图规格 1280 x 2048 像素，1/8房屋 + 7/8荒地）
	# 顶部边界 (Y: -16)
	_add_rect_block(Vector2(640, -16), Vector2(1280, 32))
	# 底部边界 (Y: 2064)
	_add_rect_block(Vector2(640, 2064), Vector2(1280, 32))
	# 左侧边界 (X: -16)
	_add_rect_block(Vector2(-16, 1024), Vector2(32, 2048))
	# 右侧边界 (X: 1296) - 避开东路通道 (Y: 238..312)
	# 上段 (Y: 0..238)
	_add_rect_block(Vector2(1296, 119), Vector2(32, 238))
	# 下段 (Y: 312..2048)
	_add_rect_block(Vector2(1296, 1180), Vector2(32, 1736))
