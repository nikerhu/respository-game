extends RefCounted
class_name InputSetup

# 在启动时自动创建按键映射，导入项目后不需要再进入 Project Settings 手工配置。
static func setup() -> void:
	_add("move_up", KEY_W)
	_add("move_up", KEY_UP)
	_add("move_down", KEY_S)
	_add("move_down", KEY_DOWN)
	_add("move_left", KEY_A)
	_add("move_left", KEY_LEFT)
	_add("move_right", KEY_D)
	_add("move_right", KEY_RIGHT)
	_add("interact", KEY_E)
	_add("confirm", KEY_ENTER)
	_add("skip_story", KEY_SPACE)

static func _add(action: StringName, keycode: Key) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	for old_event in InputMap.action_get_events(action):
		if old_event is InputEventKey and old_event.physical_keycode == keycode:
			return
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	InputMap.action_add_event(action, event)
