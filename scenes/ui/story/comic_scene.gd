extends Control

# 漫画页采用“单画面播放”，不会把六格同时显示在屏幕上。
var step: int = 0
var image_rect: TextureRect
var caption_label: Label
var progress_label: Label
var prev_button: Button
var next_button: Button
var top_skip_button: Button

func _ready() -> void:
	theme = UITheme.create_theme()
	_build_ui()
	_refresh_step()

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color("#1a1917")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var frame := PanelContainer.new()
	frame.position = Vector2(105, 28)
	frame.size = Vector2(1070, 535)
	add_child(frame)

	image_rect = TextureRect.new()
	image_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	frame.add_child(image_rect)

	var wenkai_font: Font = load("res://assets/fonts/fusion_pixel.woff2")

	# 右上角常驻轻量跳过按钮（支持快捷键 Esc）
	top_skip_button = Button.new()
	top_skip_button.text = "跳过 ⏭ (Esc)"
	top_skip_button.custom_minimum_size = Vector2(130, 34)
	top_skip_button.position = Vector2(1030, 38)
	if wenkai_font:
		top_skip_button.add_theme_font_override("font", wenkai_font)
	top_skip_button.add_theme_font_size_override("font_size", 16)
	
	var top_style := StyleBoxFlat.new()
	top_style.bg_color = Color(0.12, 0.1, 0.08, 0.78)
	top_style.border_color = Color(0.82, 0.72, 0.55, 0.6)
	top_style.border_width_left = 1
	top_style.border_width_top = 1
	top_style.border_width_right = 1
	top_style.border_width_bottom = 1
	top_style.corner_radius_top_left = 17
	top_style.corner_radius_top_right = 17
	top_style.corner_radius_bottom_left = 17
	top_style.corner_radius_bottom_right = 17
	top_skip_button.add_theme_stylebox_override("normal", top_style)

	var top_style_hover := top_style.duplicate()
	top_style_hover.bg_color = Color(0.25, 0.2, 0.15, 0.92)
	top_style_hover.border_color = Color(1.0, 0.88, 0.65, 0.9)
	top_skip_button.add_theme_stylebox_override("hover", top_style_hover)

	var top_style_pressed := top_style.duplicate()
	top_style_pressed.bg_color = Color(0.08, 0.06, 0.05, 0.95)
	top_skip_button.add_theme_stylebox_override("pressed", top_style_pressed)

	top_skip_button.add_theme_color_override("font_color", Color(0.92, 0.88, 0.82, 0.92))
	top_skip_button.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 1.0, 1.0))
	top_skip_button.pressed.connect(_skip)
	add_child(top_skip_button)

	var bottom := PanelContainer.new()
	bottom.position = Vector2(105, 575)
	bottom.size = Vector2(1070, 125)
	add_child(bottom)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_bottom", 10)
	bottom.add_child(margin)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	margin.add_child(vb)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	vb.add_child(row)

	progress_label = Label.new()
	progress_label.custom_minimum_size = Vector2(70, 38)
	if wenkai_font:
		progress_label.add_theme_font_override("font", wenkai_font)
	progress_label.add_theme_font_size_override("font_size", 22)
	progress_label.add_theme_color_override("font_color", Color(0.2, 0.2, 0.2, 1.0))
	row.add_child(progress_label)

	caption_label = Label.new()
	caption_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	caption_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if wenkai_font:
		caption_label.add_theme_font_override("font", wenkai_font)
	caption_label.add_theme_font_size_override("font_size", 20)
	caption_label.add_theme_color_override("font_color", Color(0.08, 0.08, 0.08, 1.0))
	row.add_child(caption_label)

	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 20)
	vb.add_child(buttons)

	prev_button = Button.new()
	prev_button.text = "上一步"
	prev_button.custom_minimum_size = Vector2(160, 36)
	if wenkai_font:
		prev_button.add_theme_font_override("font", wenkai_font)
	prev_button.add_theme_color_override("font_color", Color(0.12, 0.1, 0.08, 1.0))
	prev_button.add_theme_color_override("font_hover_color", Color(0.0, 0.0, 0.0, 1.0))
	prev_button.add_theme_color_override("font_pressed_color", Color(0.2, 0.15, 0.1, 1.0))
	prev_button.add_theme_color_override("font_disabled_color", Color(0.6, 0.55, 0.5, 0.8))
	prev_button.pressed.connect(_previous)
	buttons.add_child(prev_button)

	next_button = Button.new()
	next_button.text = "下一步"
	next_button.custom_minimum_size = Vector2(180, 36)
	if wenkai_font:
		next_button.add_theme_font_override("font", wenkai_font)
	next_button.add_theme_color_override("font_color", Color(0.12, 0.1, 0.08, 1.0))
	next_button.add_theme_color_override("font_hover_color", Color(0.0, 0.0, 0.0, 1.0))
	next_button.add_theme_color_override("font_pressed_color", Color(0.2, 0.15, 0.1, 1.0))
	next_button.add_theme_color_override("font_disabled_color", Color(0.6, 0.55, 0.5, 0.8))
	next_button.pressed.connect(_next)
	buttons.add_child(next_button)

func _get_story_lines() -> Array[String]:
	return [
		"因为就业压力，他已经失业大半年了。这天他躺在床上看着投递出去的简历，突然手机弹出了招聘消息。",
		"他心中升起一丝希望，急切而期待地点开消息，以为终于有公司愿意给他一个机会。",
		"然而对方回复：‘不好意思，您不满足我们的招聘要求，祝您早日找到工作。’ 满怀的期待瞬间化为泡影。",
		"一次又一次的碰壁让他陷入深深的自我怀疑：‘好像我什么都做不好……我是不是真的很没用……’",
		"又过了几天，他接到了远在老家爸爸打来的电话：‘最近在做什么啊，工作找到了吗？’ 他忍不住委屈，声音哽咽：‘老爸，找工作大半年了，根本没人要我。’",
		"电话那头传来了爸爸坚定而温暖的声音：‘没有人要你，爸爸要你！明天买张车票回老家，爸爸养你！’ 听到这句话，他的泪水终于忍不住夺眶而出。",
		"第二天，他收拾好行李坐上了回老家的高铁。列车飞驰，窗外喧嚣的城市渐渐远去，而内心却多了一份久违的平静与期待。",
		"走出车站，清新湿润的微风拂面而来，阳光照耀着青山、溪流与村落。他深吸了一口气——从此，新的农村生活开始了！"
	]

func _panel_path() -> String:
	return "res://assets/comics/intro_panels/panel_%d.png" % [step + 1]

func _refresh_step() -> void:
	image_rect.texture = load(_panel_path())
	progress_label.text = "%d / 8" % (step + 1)
	caption_label.text = _get_story_lines()[step]
	prev_button.disabled = step == 0
	next_button.text = "进入乡村" if step == 7 else "下一步"
	if top_skip_button:
		top_skip_button.visible = (step < 7)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_ESCAPE:
			_skip()
			get_viewport().set_input_as_handled()
			return
	if event.is_action_pressed("confirm") or event.is_action_pressed("skip_story"):
		_next()
		get_viewport().set_input_as_handled()

func _previous() -> void:
	step = max(0, step - 1)
	_refresh_step()

func _next() -> void:
	if step >= 7:
		_skip()
		return
	step += 1
	_refresh_step()

func _skip() -> void:
	GameState.set_objective("沿着村路找到自己的家，靠近门口按 E 进入。")
	SceneRouter.go("res://scenes/maps/farm_main_map.tscn")
