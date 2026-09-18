extends RefCounted
class_name UITheme

# 统一创建中文主题。
# 不把字体文件打进项目，优先调用 Windows 自带中文字体，避免乱码和额外字体依赖。
static func create_theme() -> Theme:
	var theme := Theme.new()
	var font = load("res://assets/fonts/fusion_pixel.woff2")
	if font:
		theme.default_font = font
	else:
		var sys_font := SystemFont.new()
		sys_font.font_names = PackedStringArray([
			"Microsoft YaHei UI",
			"Microsoft YaHei",
			"SimHei",
			"Noto Sans CJK SC",
			"Arial Unicode MS"
		])
		theme.default_font = sys_font
	theme.default_font_size = 19

	# High contrast dark text color for cream/wood panels
	var text_dark := Color("#24160c")
	theme.set_color("font_color", "Label", text_dark)
	theme.set_color("font_color", "Button", text_dark)
	theme.set_color("font_hover_color", "Button", Color("#110a05"))
	theme.set_color("font_pressed_color", "Button", Color("#3a2414"))

	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("#f5ead3")
	panel_style.border_color = Color("#5b412f")
	panel_style.border_width_left = 3
	panel_style.border_width_top = 3
	panel_style.border_width_right = 3
	panel_style.border_width_bottom = 3
	panel_style.corner_radius_top_left = 12
	panel_style.corner_radius_top_right = 12
	panel_style.corner_radius_bottom_left = 12
	panel_style.corner_radius_bottom_right = 12
	theme.set_stylebox("panel", "PanelContainer", panel_style)

	var button_normal := StyleBoxFlat.new()
	button_normal.bg_color = Color("#d9c39d")
	button_normal.border_color = Color("#75573c")
	button_normal.border_width_left = 2
	button_normal.border_width_top = 2
	button_normal.border_width_right = 2
	button_normal.border_width_bottom = 2
	button_normal.corner_radius_top_left = 8
	button_normal.corner_radius_top_right = 8
	button_normal.corner_radius_bottom_left = 8
	button_normal.corner_radius_bottom_right = 8
	var button_hover := button_normal.duplicate()
	button_hover.bg_color = Color("#ead8b4")
	var button_pressed := button_normal.duplicate()
	button_pressed.bg_color = Color("#bda47d")
	theme.set_stylebox("normal", "Button", button_normal)
	theme.set_stylebox("hover", "Button", button_hover)
	theme.set_stylebox("pressed", "Button", button_pressed)
	return theme
