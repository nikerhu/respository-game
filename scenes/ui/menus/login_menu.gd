extends Control

# 星露谷物语开场与角色创建系统
var font_wenkai: Font

# 开场与标题场景节点
var panorama_rect: TextureRect
var bg_clouds_container: Control
var bg_clouds: Array[TextureRect] = []

# 主标题界面节点
var title_container: Control
var title_board: TextureRect
var btn_create: TextureButton
var btn_exit: TextureButton

var pan_tween: Tween
var pan_state: String = "panning" # "panning", "title", "diy"

# 角色选择与创建界面节点
var diy_container: Control
var cur_preset_idx: int = 0 # 0: 男主角(阿山), 1: 女主角(小禾)
var card_male_panel: PanelContainer
var card_female_panel: PanelContainer
var card_male_btn: Button
var card_female_btn: Button

# 表单控件
var name_input: LineEdit
var farm_input: LineEdit
var fav_input: LineEdit
var cur_animal_idx: int = 0
var animal_btn: Button
var skip_intro_check: CheckBox

var cur_gender: String = "male"

const ANIMALS = [
	{"name": "小花猫 🐱", "id": "cat"},
	{"name": "大黄狗 🐶", "id": "dog"}
]

func _ready() -> void:
	InputSetup.setup()
	theme = UITheme.create_theme()
	font_wenkai = load("res://assets/fonts/fusion_pixel.woff2")
	# 确保系统标准鼠标指针完全可见，避免自定义指针在部分平台或移动时消失的问题
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	Input.set_custom_mouse_cursor(null)
	_build_ui()
	_show_diy_screen()

func _build_ui() -> void:
	# 1. 星露谷风格双层纵向平移全景画卷 (1280x1440: 上半部分星空流云, 下半部分纯净田园草原河流)
	panorama_rect = TextureRect.new()
	var pano_tex = load("res://assets/ui/title/opening_panorama_grassland_1280x1440.png")
	if not pano_tex:
		pano_tex = load("res://assets/ui/title/opening_panorama_1280x1440.png")
	if pano_tex:
		panorama_rect.texture = pano_tex
	panorama_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	panorama_rect.stretch_mode = TextureRect.STRETCH_SCALE
	panorama_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	panorama_rect.size = Vector2(1280, 1440)
	panorama_rect.position = Vector2.ZERO # 直接对齐上半部分天空背景
	panorama_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(panorama_rect)

	# 2. 后面悠然飘动的半透明背景云朵容器 (位于全景画卷之上，标题文字层之下，绝不遮挡文字)
	_build_background_drifting_clouds()

	# 3. 主标题界面层容器
	title_container = Control.new()
	title_container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	title_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(title_container)

	# 4. 角色创建层容器
	diy_container = Control.new()
	diy_container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	diy_container.visible = false
	add_child(diy_container)

	_build_title_screen()
	_build_diy_screen()

func _build_background_drifting_clouds() -> void:
	bg_clouds_container = Control.new()
	bg_clouds_container.size = Vector2(1280, 720) # 位于全景图上半部天空区域 (y: 0..720)
	bg_clouds_container.position = Vector2.ZERO
	bg_clouds_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panorama_rect.add_child(bg_clouds_container)

	var cloud_tex_small = load("res://assets/ui/title/cloud_btn_create.png")
	var cloud_tex_big = load("res://assets/ui/title/cloud_title_guwenzhen.png")

	# 生成 5 朵不同层次、不同大小与速度的半透明背景流云
	var cloud_configs = [
		{"tex": cloud_tex_small, "scale": Vector2(1.5, 1.5), "alpha": 0.40, "pos": Vector2(80, 70),   "speed": 16.0},
		{"tex": cloud_tex_big,   "scale": Vector2(0.85, 0.85), "alpha": 0.32, "pos": Vector2(620, 110), "speed": 12.0},
		{"tex": cloud_tex_small, "scale": Vector2(1.8, 1.8), "alpha": 0.45, "pos": Vector2(1050, 240), "speed": 20.0},
		{"tex": cloud_tex_big,   "scale": Vector2(0.7, 0.7),  "alpha": 0.35, "pos": Vector2(-180, 320), "speed": 14.0},
		{"tex": cloud_tex_small, "scale": Vector2(2.1, 1.9), "alpha": 0.38, "pos": Vector2(350, 480),  "speed": 18.0}
	]

	for cfg in cloud_configs:
		var c := TextureRect.new()
		c.texture = cfg["tex"]
		c.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		c.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		c.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		c.size = cfg["tex"].get_size() if cfg["tex"] else Vector2(200, 100)
		c.scale = cfg["scale"]
		c.modulate = Color(1.0, 1.0, 1.0, cfg["alpha"])
		c.position = cfg["pos"]
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.set_meta("speed", cfg["speed"])
		bg_clouds_container.add_child(c)
		bg_clouds.append(c)

func _process(delta: float) -> void:
	if bg_clouds.size() > 0 and pan_state != "diy":
		for c in bg_clouds:
			var spd: float = c.get_meta("speed", 15.0)
			c.position.x += spd * delta
			var full_w = c.size.x * c.scale.x
			if c.position.x > 1280 + 100:
				c.position.x = -full_w - 80

# =============================================================================
# PHASE 1: 主标题画面（大云朵【古文镇】+ 依次飘出的双小云朵【创建】【退出】）
# =============================================================================
var title_label: Label
var btn_create_label: Label
var btn_exit_label: Label
var bob_tweens: Array[Tween] = []

func _build_title_screen() -> void:
	# 1. 悬浮大云朵“古文镇” (640 x 225)
	title_board = TextureRect.new()
	var board_tex = load("res://assets/ui/title/cloud_title_guwenzhen.png")
	if board_tex:
		title_board.texture = board_tex
	title_board.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	title_board.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	title_board.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	title_board.size = Vector2(640, 225)
	title_board.position = Vector2(-750, 80) # 初始处于屏幕左外侧
	title_board.pivot_offset = Vector2(320, 112)
	title_board.mouse_filter = Control.MOUSE_FILTER_IGNORE

	# 标题文字：浅蓝色艺术字体系（优雅外轮廓 + 纯净浅蓝渐变，在白云衬托下极为醒目清爽）
	# Layer 1: 纯白外发光柔和底衬
	var title_halo = Label.new()
	title_halo.text = "古 文 镇"
	if font_wenkai:
		title_halo.add_theme_font_override("font", font_wenkai)
	title_halo.add_theme_font_size_override("font_size", 84)
	title_halo.add_theme_color_override("font_color", Color.WHITE)
	title_halo.add_theme_color_override("font_outline_color", Color.WHITE)
	title_halo.add_theme_constant_override("outline_size", 16)
	title_halo.add_theme_color_override("font_shadow_color", Color(0.04, 0.12, 0.3, 0.45))
	title_halo.add_theme_constant_override("shadow_offset_x", 3)
	title_halo.add_theme_constant_override("shadow_offset_y", 4)
	title_halo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_halo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title_halo.size = Vector2(640, 225)
	title_halo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_board.add_child(title_halo)

	# Layer 2: 深藏青精细轮廓
	var title_navy = Label.new()
	title_navy.text = "古 文 镇"
	if font_wenkai:
		title_navy.add_theme_font_override("font", font_wenkai)
	title_navy.add_theme_font_size_override("font_size", 84)
	title_navy.add_theme_color_override("font_color", Color("#061b3d"))
	title_navy.add_theme_color_override("font_outline_color", Color("#061b3d"))
	title_navy.add_theme_constant_override("outline_size", 10)
	title_navy.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_navy.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title_navy.size = Vector2(640, 225)
	title_navy.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_board.add_child(title_navy)

	# Layer 3: 浅蓝色渐变填充 (清透冰蓝至纯净明亮天蓝)
	title_label = Label.new()
	title_label.text = "古 文 镇"
	if font_wenkai:
		title_label.add_theme_font_override("font", font_wenkai)
	title_label.add_theme_font_size_override("font_size", 84)
	title_label.add_theme_color_override("font_color", Color.WHITE)
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title_label.size = Vector2(640, 225)
	title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var shader = Shader.new()
	shader.code = """
shader_type canvas_item;

uniform vec4 top_color : source_color = vec4(0.72, 0.92, 1.0, 1.0);  // 清澈冰蓝 / 浅亮蓝 (#b8ebff)
uniform vec4 bot_color : source_color = vec4(0.32, 0.68, 0.98, 1.0); // 纯净天蓝 (#52aefa)

varying vec2 v_pos;

void vertex() {
	v_pos = VERTEX;
}

void fragment() {
	float t = clamp((v_pos.y - 65.0) / 95.0, 0.0, 1.0);
	vec4 grad = mix(top_color, bot_color, t);
	COLOR = vec4(grad.rgb, COLOR.a);
}
"""
	var mat = ShaderMaterial.new()
	mat.shader = shader
	title_label.material = mat
	title_board.add_child(title_label)
	title_container.add_child(title_board)

	# 2. 小云朵【创建】按钮 (207 x 97)
	btn_create = TextureButton.new()
	btn_create.texture_normal = load("res://assets/ui/title/cloud_btn_create.png")
	btn_create.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn_create.size = Vector2(207, 97)
	btn_create.position = Vector2(-300, 420) # 初始处于屏幕左外侧
	btn_create.mouse_filter = Control.MOUSE_FILTER_STOP
	btn_create.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn_create.pressed.connect(_show_diy_screen)
	_setup_button_hover(btn_create)

	btn_create_label = Label.new()
	btn_create_label.text = "创 建 🌱"
	if font_wenkai:
		btn_create_label.add_theme_font_override("font", font_wenkai)
	btn_create_label.add_theme_font_size_override("font_size", 28)
	btn_create_label.add_theme_color_override("font_color", Color("#42b0f8")) # 浅蓝
	btn_create_label.add_theme_color_override("font_outline_color", Color("#061b3d")) # 深海蓝描边
	btn_create_label.add_theme_constant_override("outline_size", 7)
	btn_create_label.add_theme_color_override("font_shadow_color", Color(0.04, 0.12, 0.3, 0.4))
	btn_create_label.add_theme_constant_override("shadow_offset_x", 2)
	btn_create_label.add_theme_constant_override("shadow_offset_y", 2)
	btn_create_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	btn_create_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	btn_create_label.size = Vector2(207, 97)
	btn_create_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn_create.add_child(btn_create_label)
	title_container.add_child(btn_create)

	# 3. 小云朵【退出】按钮 (207 x 97)
	btn_exit = TextureButton.new()
	btn_exit.texture_normal = load("res://assets/ui/title/cloud_btn_exit.png")
	btn_exit.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn_exit.size = Vector2(207, 97)
	btn_exit.position = Vector2(-300, 420) # 初始处于屏幕左外侧
	btn_exit.mouse_filter = Control.MOUSE_FILTER_STOP
	btn_exit.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn_exit.pressed.connect(func(): get_tree().quit())
	_setup_button_hover(btn_exit)

	btn_exit_label = Label.new()
	btn_exit_label.text = "退 出 🚪"
	if font_wenkai:
		btn_exit_label.add_theme_font_override("font", font_wenkai)
	btn_exit_label.add_theme_font_size_override("font_size", 28)
	btn_exit_label.add_theme_color_override("font_color", Color("#42b0f8")) # 浅蓝
	btn_exit_label.add_theme_color_override("font_outline_color", Color("#061b3d")) # 深海蓝描边
	btn_exit_label.add_theme_constant_override("outline_size", 7)
	btn_exit_label.add_theme_color_override("font_shadow_color", Color(0.04, 0.12, 0.3, 0.4))
	btn_exit_label.add_theme_constant_override("shadow_offset_x", 2)
	btn_exit_label.add_theme_constant_override("shadow_offset_y", 2)
	btn_exit_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	btn_exit_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	btn_exit_label.size = Vector2(207, 97)
	btn_exit_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn_exit.add_child(btn_exit_label)
	title_container.add_child(btn_exit)

func _setup_button_hover(btn: Control) -> void:
	btn.pivot_offset = btn.size / 2.0
	btn.mouse_entered.connect(func():
		var tw = create_tween()
		tw.tween_property(btn, "scale", Vector2(1.06, 1.06), 0.12).set_trans(Tween.TRANS_QUAD)
	)
	btn.mouse_exited.connect(func():
		var tw = create_tween()
		tw.tween_property(btn, "scale", Vector2(1.0, 1.0), 0.12).set_trans(Tween.TRANS_QUAD)
	)

func _clear_bob_tweens() -> void:
	for tw in bob_tweens:
		if tw and tw.is_valid():
			tw.kill()
	bob_tweens.clear()

func _start_opening_sequence() -> void:
	pan_state = "panning"
	diy_container.visible = false
	title_container.visible = true
	_clear_bob_tweens()

	# 初始镜头精确停留在田园草原风景 (y = -720)
	panorama_rect.position = Vector2(0, -720)
	title_board.position = Vector2(-750, 80)
	btn_create.position = Vector2(-300, 420)
	btn_exit.position = Vector2(-300, 420)

	# 宁静静置 1.2s，让玩家静心领略草原河流之美，然后缓缓平滑上移至天空云海 (6.5s 超平滑平移)
	await get_tree().create_timer(1.2).timeout
	if pan_state != "panning":
		return

	pan_tween = create_tween()
	pan_tween.tween_property(panorama_rect, "position:y", 0.0, 6.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	pan_tween.tween_callback(func():
		_on_pan_finished(false)
	)

func _skip_pan_to_title() -> void:
	if pan_state != "panning":
		return
	if pan_tween and pan_tween.is_valid():
		pan_tween.kill()
	_on_pan_finished(true)

func _on_pan_finished(instant: bool = false) -> void:
	pan_state = "title"
	panorama_rect.position.y = 0.0
	_clear_bob_tweens()

	if instant:
		title_board.position = Vector2(320, 80)
		btn_create.position = Vector2(408, 420)
		btn_exit.position = Vector2(665, 420)
		_start_floating_idle()
	else:
		# 1. 大云朵【古文镇】从左往右飘入居中停下
		var tw_big = create_tween()
		tw_big.tween_property(title_board, "position:x", 320.0, 1.4).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

		# 2. 依次飘出两朵小云朵：第一朵【创建】
		var tw_btn1 = create_tween()
		tw_btn1.tween_interval(0.4)
		tw_btn1.tween_property(btn_create, "position:x", 408.0, 1.0).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

		# 3. 第二朵【退出】紧随其后飘出
		var tw_btn2 = create_tween()
		tw_btn2.tween_interval(0.7)
		tw_btn2.tween_property(btn_exit, "position:x", 665.0, 1.0).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw_btn2.tween_callback(func():
			_start_floating_idle()
		)

func _start_floating_idle() -> void:
	_clear_bob_tweens()
	# 大云朵微风轻盈上下起伏
	var tw_b = create_tween().set_loops()
	tw_b.tween_property(title_board, "position:y", 86.0, 2.4).set_trans(Tween.TRANS_SINE)
	tw_b.tween_property(title_board, "position:y", 78.0, 2.4).set_trans(Tween.TRANS_SINE)
	bob_tweens.append(tw_b)

	# 小云朵【创建】浮动
	var tw_c1 = create_tween().set_loops()
	tw_c1.tween_property(btn_create, "position:y", 425.0, 2.1).set_trans(Tween.TRANS_SINE)
	tw_c1.tween_property(btn_create, "position:y", 417.0, 2.1).set_trans(Tween.TRANS_SINE)
	bob_tweens.append(tw_c1)

	# 小云朵【退出】浮动（相位微错开）
	var tw_c2 = create_tween().set_loops()
	tw_c2.tween_property(btn_exit, "position:y", 417.0, 2.3).set_trans(Tween.TRANS_SINE)
	tw_c2.tween_property(btn_exit, "position:y", 425.0, 2.3).set_trans(Tween.TRANS_SINE)
	bob_tweens.append(tw_c2)

func _input(event: InputEvent) -> void:
	if pan_state == "panning":
		if event is InputEventKey and event.pressed and (event.keycode == KEY_SPACE or event.keycode == KEY_ENTER or event.keycode == KEY_ESCAPE):
			_skip_pan_to_title()
			get_viewport().set_input_as_handled()

func _show_title_screen() -> void:
	pan_state = "title"
	diy_container.visible = false
	title_container.visible = true
	panorama_rect.position.y = 0.0
	title_board.position = Vector2(320, 80)
	btn_create.position = Vector2(408, 420)
	btn_exit.position = Vector2(665, 420)
	_start_floating_idle()



func _show_diy_screen() -> void:
	pan_state = "diy"
	_clear_bob_tweens()
	if pan_tween and pan_tween.is_valid():
		pan_tween.kill()
	if title_container:
		title_container.visible = false
	if diy_container:
		diy_container.visible = true
	if panorama_rect:
		panorama_rect.position.y = 0.0
	_select_preset(cur_preset_idx)

# =============================================================================
# PHASE 2: 角色形象选择与建档画面（独立双主角手绘设定）
# =============================================================================
func _build_diy_screen() -> void:
	# -------------------------------------------------------------------------
	# 1. 左侧大木板：角色形象选择与建档面板 (670x650)
	# -------------------------------------------------------------------------
	var left_panel := PanelContainer.new()
	left_panel.position = Vector2(40, 35)
	left_panel.size = Vector2(670, 650)
	left_panel.add_theme_stylebox_override("panel", _make_wood_stylebox(Color("#fcedce"), Color("#5c3719"), 6, 14))
	diy_container.add_child(left_panel)

	var left_margin := MarginContainer.new()
	left_margin.add_theme_constant_override("margin_left", 20)
	left_margin.add_theme_constant_override("margin_right", 20)
	left_margin.add_theme_constant_override("margin_top", 16)
	left_margin.add_theme_constant_override("margin_bottom", 16)
	left_panel.add_child(left_margin)

	var left_vb := VBoxContainer.new()
	left_vb.add_theme_constant_override("separation", 10)
	left_margin.add_child(left_vb)

	# 标题栏
	var header_vb := VBoxContainer.new()
	header_vb.add_theme_constant_override("separation", 2)
	left_vb.add_child(header_vb)

	var title_lbl := Label.new()
	title_lbl.text = "角 色 形 象 选 择"
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_lbl.add_theme_color_override("font_color", Color("#422511"))
	if font_wenkai:
		title_lbl.add_theme_font_override("font", font_wenkai)
	title_lbl.add_theme_font_size_override("font_size", 22)
	header_vb.add_child(title_lbl)

	var subtitle_lbl := Label.new()
	subtitle_lbl.text = "独立精绘手绘主角 · 流畅自然行走农作"
	subtitle_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle_lbl.add_theme_color_override("font_color", Color("#7a4a22"))
	if font_wenkai:
		subtitle_lbl.add_theme_font_override("font", font_wenkai)
	subtitle_lbl.add_theme_font_size_override("font_size", 14)
	header_vb.add_child(subtitle_lbl)

	# A. 核心形象选择双卡片 (男主角 · 阳光青年 VS 女主角 · 田园少女)
	var cards_hb := HBoxContainer.new()
	cards_hb.add_theme_constant_override("separation", 14)
	cards_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	left_vb.add_child(cards_hb)

	# 卡片 1: 男主角 · 阳光青年
	card_male_panel = _build_character_card(
		0,
		"男主角 · 阳光青年",
		"【阿山】棕发条纹衫",
		"失业归乡青年，踏实坚毅，\n重振桃源老农庄。",
		"res://assets/sprites/player/presets/male_1/avatar.png"
	)
	cards_hb.add_child(card_male_panel)

	# 卡片 2: 女主角 · 田园少女
	card_female_panel = _build_character_card(
		1,
		"女主角 · 田园少女",
		"【小禾】双马尾黑裙",
		"返乡创业少女，敏锐坚韧，\n善于打理田园庄稼。",
		"res://assets/sprites/player/presets/female_1/avatar.png"
	)
	cards_hb.add_child(card_female_panel)

	# 分割金木纹理线
	var hline := ColorRect.new()
	hline.custom_minimum_size = Vector2(0, 3)
	hline.color = Color("#a67543")
	left_vb.add_child(hline)

	# B. 基础信息表单 (主角名字、农场名字、最爱事物、动物偏好)
	var form_grid := GridContainer.new()
	form_grid.columns = 2
	form_grid.add_theme_constant_override("h_separation", 14)
	form_grid.add_theme_constant_override("v_separation", 8)
	form_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_vb.add_child(form_grid)

	# 名字
	form_grid.add_child(_make_form_label("主角名字："))
	name_input = _make_form_line_edit("阿山", "请输入名字")
	form_grid.add_child(name_input)

	# 农场名字
	form_grid.add_child(_make_form_label("农场名字："))
	var farm_row := HBoxContainer.new()
	farm_row.add_theme_constant_override("separation", 6)
	farm_input = _make_form_line_edit("古文村", "农场名")
	farm_row.add_child(farm_input)
	var farm_suffix := Label.new()
	farm_suffix.text = "农场"
	farm_suffix.add_theme_color_override("font_color", Color("#422511"))
	if font_wenkai:
		farm_suffix.add_theme_font_override("font", font_wenkai)
	farm_suffix.add_theme_font_size_override("font_size", 18)
	farm_row.add_child(farm_suffix)
	form_grid.add_child(farm_row)

	# 最喜欢的东西
	form_grid.add_child(_make_form_label("最爱事物："))
	fav_input = _make_form_line_edit("田园生活", "例如：种田、钓鱼")
	form_grid.add_child(fav_input)

	# 动物偏好 (左选择键 + 当前显示 + 右选择键)
	form_grid.add_child(_make_form_label("动物偏好："))
	var animal_ctrl = _create_stepper_row(func(d): _cycle_animal(d))
	animal_btn = animal_ctrl["button"]
	form_grid.add_child(animal_ctrl["container"])

	# C. 底部选项与 OK 按钮
	var bot_hb := HBoxContainer.new()
	bot_hb.add_theme_constant_override("separation", 36)
	bot_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	left_vb.add_child(bot_hb)

	skip_intro_check = CheckBox.new()
	skip_intro_check.text = "跳过开场动画"
	skip_intro_check.button_pressed = true
	skip_intro_check.add_theme_color_override("font_color", Color("#422511"))
	if font_wenkai:
		skip_intro_check.add_theme_font_override("font", font_wenkai)
	skip_intro_check.add_theme_font_size_override("font_size", 18)
	bot_hb.add_child(skip_intro_check)

	var ok_btn := Button.new()
	ok_btn.text = "开启新旅程 (OK)"
	ok_btn.custom_minimum_size = Vector2(170, 44)
	ok_btn.add_theme_stylebox_override("normal", _make_wood_stylebox(Color("#e5af6b"), Color("#4f290d"), 3, 8))
	ok_btn.add_theme_stylebox_override("hover", _make_wood_stylebox(Color("#f5c485"), Color("#683713"), 3, 8))
	ok_btn.add_theme_color_override("font_color", Color("#3b1e0a"))
	if font_wenkai:
		ok_btn.add_theme_font_override("font", font_wenkai)
	ok_btn.add_theme_font_size_override("font_size", 20)
	ok_btn.pressed.connect(_confirm_and_start_game)
	bot_hb.add_child(ok_btn)

	# -------------------------------------------------------------------------
	# 2. 右侧面板：农场选择面板 (古文村农场)
	# -------------------------------------------------------------------------
	var right_panel := PanelContainer.new()
	right_panel.position = Vector2(740, 35)
	right_panel.size = Vector2(500, 580)
	right_panel.add_theme_stylebox_override("panel", _make_wood_stylebox(Color("#fcedce"), Color("#5c3719"), 6, 14))
	diy_container.add_child(right_panel)

	var right_margin := MarginContainer.new()
	right_margin.add_theme_constant_override("margin_left", 20)
	right_margin.add_theme_constant_override("margin_right", 20)
	right_margin.add_theme_constant_override("margin_top", 18)
	right_margin.add_theme_constant_override("margin_bottom", 18)
	right_panel.add_child(right_margin)

	var right_vb := VBoxContainer.new()
	right_vb.add_theme_constant_override("separation", 14)
	right_margin.add_child(right_vb)

	var right_title := Label.new()
	right_title.text = "农场选择"
	right_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	right_title.add_theme_color_override("font_color", Color("#422511"))
	if font_wenkai:
		right_title.add_theme_font_override("font", font_wenkai)
	right_title.add_theme_font_size_override("font_size", 24)
	right_vb.add_child(right_title)

	# 唯一农场卡片：古文村农场
	var farm_card := PanelContainer.new()
	var card_sb := StyleBoxFlat.new()
	card_sb.bg_color = Color("#fff7e6")
	card_sb.border_color = Color("#d8922c") # 金色边框表示选中
	card_sb.border_width_left = 4
	card_sb.border_width_top = 4
	card_sb.border_width_right = 4
	card_sb.border_width_bottom = 4
	card_sb.corner_radius_top_left = 10
	card_sb.corner_radius_top_right = 10
	card_sb.corner_radius_bottom_left = 10
	card_sb.corner_radius_bottom_right = 10
	farm_card.add_theme_stylebox_override("panel", card_sb)
	right_vb.add_child(farm_card)

	var card_margin := MarginContainer.new()
	card_margin.add_theme_constant_override("margin_left", 14)
	card_margin.add_theme_constant_override("margin_right", 14)
	card_margin.add_theme_constant_override("margin_top", 14)
	card_margin.add_theme_constant_override("margin_bottom", 14)
	farm_card.add_child(card_margin)

	var card_vb := VBoxContainer.new()
	card_vb.add_theme_constant_override("separation", 12)
	card_margin.add_child(card_vb)

	# 农场缩略图
	var farm_img := TextureRect.new()
	var farm_tex = load("res://assets/ui/guwen_farm_thumb.png")
	if farm_tex:
		farm_img.texture = farm_tex
	farm_img.custom_minimum_size = Vector2(240, 160)
	farm_img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	farm_img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	farm_img.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	card_vb.add_child(farm_img)

	var farm_card_name := Label.new()
	farm_card_name.text = "【古文村农场】(默认专属)"
	farm_card_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	farm_card_name.add_theme_color_override("font_color", Color("#b36314"))
	if font_wenkai:
		farm_card_name.add_theme_font_override("font", font_wenkai)
	farm_card_name.add_theme_font_size_override("font_size", 21)
	card_vb.add_child(farm_card_name)

	var farm_desc := Label.new()
	farm_desc.text = "青山绿水环绕下的江南古村农场。\n拥有肥沃的开垦农田、百年参天橡松古树、前院老水井与温暖的农舍老家，是归乡开始新田园生活的最佳起点。"
	farm_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	farm_desc.add_theme_color_override("font_color", Color("#422511"))
	if font_wenkai:
		farm_desc.add_theme_font_override("font", font_wenkai)
	farm_desc.add_theme_font_size_override("font_size", 16)
	card_vb.add_child(farm_desc)

	# 3. 屏幕右下角【退出游戏】按钮
	var back_btn := Button.new()
	back_btn.text = "退出游戏"
	back_btn.position = Vector2(1110, 630)
	back_btn.size = Vector2(130, 46)
	back_btn.add_theme_stylebox_override("normal", _make_wood_stylebox(Color("#e0b985"), Color("#5c3719"), 3, 8))
	back_btn.add_theme_stylebox_override("hover", _make_wood_stylebox(Color("#f0c88c"), Color("#6f4120"), 3, 8))
	back_btn.add_theme_color_override("font_color", Color("#3b210e"))
	if font_wenkai:
		back_btn.add_theme_font_override("font", font_wenkai)
	back_btn.add_theme_font_size_override("font_size", 20)
	back_btn.pressed.connect(func(): get_tree().quit())
	diy_container.add_child(back_btn)

	_select_preset(0)
	if animal_btn:
		animal_btn.text = "%s" % ANIMALS[cur_animal_idx]["name"]

# =============================================================================
# UI 样式与构建辅助函数
# =============================================================================
func _make_wood_stylebox(bg_col: Color, border_col: Color, border_w: int, radius: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_col
	sb.border_color = border_col
	sb.border_width_left = border_w
	sb.border_width_top = border_w
	sb.border_width_right = border_w
	sb.border_width_bottom = border_w
	sb.corner_radius_top_left = radius
	sb.corner_radius_top_right = radius
	sb.corner_radius_bottom_left = radius
	sb.corner_radius_bottom_right = radius
	return sb

func _make_form_label(text_val: String) -> Label:
	var lbl := Label.new()
	lbl.text = text_val
	lbl.custom_minimum_size = Vector2(100, 32)
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_color_override("font_color", Color("#422511"))
	if font_wenkai:
		lbl.add_theme_font_override("font", font_wenkai)
	lbl.add_theme_font_size_override("font_size", 18)
	return lbl

func _make_form_line_edit(default_val: String, placeholder: String) -> LineEdit:
	var le := LineEdit.new()
	le.text = default_val
	le.placeholder_text = placeholder
	le.custom_minimum_size = Vector2(200, 32)
	var le_sb := _make_wood_stylebox(Color("#fdf7ea"), Color("#825a36"), 2, 6)
	le.add_theme_stylebox_override("normal", le_sb)
	le.add_theme_color_override("font_color", Color("#2a160a"))
	if font_wenkai:
		le.add_theme_font_override("font", font_wenkai)
	le.add_theme_font_size_override("font_size", 17)
	return le

func _make_wood_toggle_button(text_val: String, is_selected: bool) -> Button:
	var btn := Button.new()
	btn.text = text_val
	btn.custom_minimum_size = Vector2(80, 32)
	_update_toggle_button_style(btn, is_selected)
	return btn

func _update_toggle_button_style(btn: Button, is_selected: bool) -> void:
	var bg = Color("#e5af6b") if is_selected else Color("#d4c0a5")
	var border = Color("#b36314") if is_selected else Color("#8c7258")
	var bw = 3 if is_selected else 1
	btn.add_theme_stylebox_override("normal", _make_wood_stylebox(bg, border, bw, 6))
	btn.add_theme_color_override("font_color", Color("#2b1607") if is_selected else Color("#554433"))
	if font_wenkai:
		btn.add_theme_font_override("font", font_wenkai)
	btn.add_theme_font_size_override("font_size", 18)

func _create_stepper_row(callback: Callable) -> Dictionary:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 3)
	row.alignment = BoxContainer.ALIGNMENT_CENTER

	# 左侧向左选择按钮 [ ◀ ]
	var prev_btn := Button.new()
	prev_btn.text = "◀"
	prev_btn.custom_minimum_size = Vector2(28, 32)
	prev_btn.add_theme_stylebox_override("normal", _make_wood_stylebox(Color("#faeccd"), Color("#7a4a22"), 2, 5))
	prev_btn.add_theme_stylebox_override("hover", _make_wood_stylebox(Color("#fff5e0"), Color("#9e5f2a"), 2, 5))
	prev_btn.add_theme_stylebox_override("pressed", _make_wood_stylebox(Color("#edd1a6"), Color("#5e3415"), 2, 5))
	prev_btn.add_theme_color_override("font_color", Color("#3b1e0a"))
	prev_btn.add_theme_color_override("font_hover_color", Color("#1b0c04"))
	if font_wenkai:
		prev_btn.add_theme_font_override("font", font_wenkai)
	prev_btn.add_theme_font_size_override("font_size", 14)
	prev_btn.pressed.connect(func(): callback.call(-1))

	# 中间选项值按钮 [ 选项文本 ] (点击顺向向右切换，右键逆向向左切换)
	var val_btn := Button.new()
	val_btn.custom_minimum_size = Vector2(116, 32)
	var val_normal := _make_wood_stylebox(Color("#fffdf5"), Color("#8a5a2e"), 2, 5)
	val_normal.content_margin_left = 4
	val_normal.content_margin_right = 4
	val_normal.content_margin_top = 2
	val_normal.content_margin_bottom = 2
	val_btn.add_theme_stylebox_override("normal", val_normal)
	
	var val_hover := _make_wood_stylebox(Color("#ffffff"), Color("#a66d38"), 2, 5)
	val_hover.content_margin_left = 4
	val_hover.content_margin_right = 4
	val_hover.content_margin_top = 2
	val_hover.content_margin_bottom = 2
	val_btn.add_theme_stylebox_override("hover", val_hover)
	
	var val_press := _make_wood_stylebox(Color("#faeccd"), Color("#6e421d"), 2, 5)
	val_press.content_margin_left = 4
	val_press.content_margin_right = 4
	val_press.content_margin_top = 2
	val_press.content_margin_bottom = 2
	val_btn.add_theme_stylebox_override("pressed", val_press)

	val_btn.add_theme_color_override("font_color", Color("#331a08"))
	val_btn.add_theme_color_override("font_hover_color", Color("#110702"))
	if font_wenkai:
		val_btn.add_theme_font_override("font", font_wenkai)
	val_btn.add_theme_font_size_override("font_size", 15)
	val_btn.pressed.connect(func(): callback.call(1))
	val_btn.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
			callback.call(-1)
	)

	# 右侧向右选择按钮 [ ▶ ]
	var next_btn := Button.new()
	next_btn.text = "▶"
	next_btn.custom_minimum_size = Vector2(28, 32)
	next_btn.add_theme_stylebox_override("normal", _make_wood_stylebox(Color("#faeccd"), Color("#7a4a22"), 2, 5))
	next_btn.add_theme_stylebox_override("hover", _make_wood_stylebox(Color("#fff5e0"), Color("#9e5f2a"), 2, 5))
	next_btn.add_theme_stylebox_override("pressed", _make_wood_stylebox(Color("#edd1a6"), Color("#5e3415"), 2, 5))
	next_btn.add_theme_color_override("font_color", Color("#3b1e0a"))
	next_btn.add_theme_color_override("font_hover_color", Color("#1b0c04"))
	if font_wenkai:
		next_btn.add_theme_font_override("font", font_wenkai)
	next_btn.add_theme_font_size_override("font_size", 14)
	next_btn.pressed.connect(func(): callback.call(1))

	row.add_child(prev_btn)
	row.add_child(val_btn)
	row.add_child(next_btn)

	return {"container": row, "button": val_btn}

# =============================================================================
# 形象选择与交互逻辑
# =============================================================================

func _build_character_card(preset_idx: int, title_str: String, tag_str: String, desc_str: String, avatar_path: String) -> PanelContainer:
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(306, 275)
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	card.set_meta("preset_idx", preset_idx)
	card.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			_select_preset(preset_idx)
	)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 12)
	margin.add_theme_constant_override("margin_right", 12)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_bottom", 12)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(margin)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(vb)

	# 头像框 (96x96)
	var avatar_box := CenterContainer.new()
	avatar_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(avatar_box)

	var frame := PanelContainer.new()
	frame.custom_minimum_size = Vector2(96, 96)
	frame.add_theme_stylebox_override("panel", _make_wood_stylebox(Color("#5a8f42"), Color("#422511"), 3, 8))
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	avatar_box.add_child(frame)

	var av_rect := TextureRect.new()
	var tex = load(avatar_path)
	if tex:
		av_rect.texture = tex
	av_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	av_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	av_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	av_rect.custom_minimum_size = Vector2(90, 90)
	av_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(av_rect)

	# 称号
	var title_lbl := Label.new()
	title_lbl.text = title_str
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_lbl.add_theme_color_override("font_color", Color("#2d1708"))
	if font_wenkai:
		title_lbl.add_theme_font_override("font", font_wenkai)
	title_lbl.add_theme_font_size_override("font_size", 18)
	title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(title_lbl)

	# 标签
	var tag_lbl := Label.new()
	tag_lbl.text = tag_str
	tag_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tag_lbl.add_theme_color_override("font_color", Color("#824915"))
	if font_wenkai:
		tag_lbl.add_theme_font_override("font", font_wenkai)
	tag_lbl.add_theme_font_size_override("font_size", 14)
	tag_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(tag_lbl)

	# 简介
	var desc_lbl := Label.new()
	desc_lbl.text = desc_str
	desc_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc_lbl.add_theme_color_override("font_color", Color("#593617"))
	if font_wenkai:
		desc_lbl.add_theme_font_override("font", font_wenkai)
	desc_lbl.add_theme_font_size_override("font_size", 12)
	desc_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(desc_lbl)

	# 交互按钮
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(160, 32)
	btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.pressed.connect(func(): _select_preset(preset_idx))
	if font_wenkai:
		btn.add_theme_font_override("font", font_wenkai)
	btn.add_theme_font_size_override("font_size", 15)
	vb.add_child(btn)

	card.set_meta("btn", btn)
	if preset_idx == 0:
		card_male_btn = btn
	else:
		card_female_btn = btn

	return card

func _select_preset(preset_idx: int) -> void:
	cur_preset_idx = preset_idx
	cur_gender = "male" if cur_preset_idx == 0 else "female"
	if GameState:
		GameState.set_preset(cur_preset_idx)
	if GameManager and GameManager != GameState:
		GameManager.set_preset(cur_preset_idx)

	var other_default = "小禾" if cur_preset_idx == 0 else "阿山"
	var cur_default = "阿山" if cur_preset_idx == 0 else "小禾"
	if name_input and (name_input.text.strip_edges() == other_default or name_input.text.strip_edges().is_empty()):
		name_input.text = cur_default

	_update_preset_card_styles()

func _update_preset_card_styles() -> void:
	_update_single_card_style(card_male_panel, card_male_btn, cur_preset_idx == 0)
	_update_single_card_style(card_female_panel, card_female_btn, cur_preset_idx == 1)

func _update_single_card_style(card: PanelContainer, btn: Button, is_selected: bool) -> void:
	if card == null or btn == null:
		return
	if is_selected:
		# 高亮选中态：饱满金黄边框 + 温暖浅底
		var sb_card := StyleBoxFlat.new()
		sb_card.bg_color = Color("#fffbf2")
		sb_card.border_color = Color("#d8922c") # 金色边框
		sb_card.border_width_left = 4
		sb_card.border_width_top = 4
		sb_card.border_width_right = 4
		sb_card.border_width_bottom = 4
		sb_card.corner_radius_top_left = 10
		sb_card.corner_radius_top_right = 10
		sb_card.corner_radius_bottom_left = 10
		sb_card.corner_radius_bottom_right = 10
		sb_card.shadow_color = Color(0.85, 0.57, 0.17, 0.35)
		sb_card.shadow_size = 6
		card.add_theme_stylebox_override("panel", sb_card)

		btn.text = "✔ 当前已选"
		var btn_sb := _make_wood_stylebox(Color("#e5af6b"), Color("#b36314"), 3, 6)
		btn.add_theme_stylebox_override("normal", btn_sb)
		btn.add_theme_stylebox_override("hover", btn_sb)
		btn.add_theme_color_override("font_color", Color("#2b1607"))
	else:
		# 未选中态：复古柔和木色边框
		var sb_card := StyleBoxFlat.new()
		sb_card.bg_color = Color("#f5ebd9")
		sb_card.border_color = Color("#b59372")
		sb_card.border_width_left = 2
		sb_card.border_width_top = 2
		sb_card.border_width_right = 2
		sb_card.border_width_bottom = 2
		sb_card.corner_radius_top_left = 10
		sb_card.corner_radius_top_right = 10
		sb_card.corner_radius_bottom_left = 10
		sb_card.corner_radius_bottom_right = 10
		sb_card.shadow_size = 0
		card.add_theme_stylebox_override("panel", sb_card)

		btn.text = "点击选择形象"
		var btn_sb := _make_wood_stylebox(Color("#dfc7ad"), Color("#8c7258"), 2, 6)
		btn.add_theme_stylebox_override("normal", btn_sb)
		btn.add_theme_stylebox_override("hover", _make_wood_stylebox(Color("#eddac4"), Color("#a18366"), 2, 6))
		btn.add_theme_color_override("font_color", Color("#554433"))

func _cycle_animal(delta: int) -> void:
	cur_animal_idx = (cur_animal_idx + delta + ANIMALS.size()) % ANIMALS.size()
	if animal_btn:
		animal_btn.text = "%s" % ANIMALS[cur_animal_idx]["name"]

func _confirm_and_start_game() -> void:
	var default_name = "阿山" if cur_preset_idx == 0 else "小禾"
	var final_name = name_input.text.strip_edges()
	if final_name.is_empty():
		final_name = default_name
	var final_farm = farm_input.text.strip_edges() + "农场"
	var final_fav = fav_input.text.strip_edges()
	var final_animal = ANIMALS[cur_animal_idx]["id"]
	var skip = skip_intro_check.button_pressed

	var chosen_gender = "male" if cur_preset_idx == 0 else "female"
	if GameState:
		GameState.set_preset(cur_preset_idx)
		GameState.start_custom_session(
			final_name,
			chosen_gender,
			final_farm,
			final_fav,
			final_animal,
			0, 0, 0, 0, 0, 0, 0, 0,
			skip
		)
	if GameManager and GameManager != GameState:
		GameManager.set_preset(cur_preset_idx)
		GameManager.start_custom_session(
			final_name,
			chosen_gender,
			final_farm,
			final_fav,
			final_animal,
			0, 0, 0, 0, 0, 0, 0, 0,
			skip
		)

	if skip:
		SceneRouter.go("res://scenes/maps/farm_main_map.tscn")
	else:
		SceneRouter.go("res://scenes/ui/story/ComicScene.tscn")

