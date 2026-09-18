extends Node

# 全局场景路由单例 (SceneRouter)
# 统一管理场景平滑过渡、黑屏淡入淡出与场景异步加载

var overlay_layer: CanvasLayer
var fade_color_rect: ColorRect
var is_transitioning: bool = false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	overlay_layer = CanvasLayer.new()
	overlay_layer.layer = 128
	add_child(overlay_layer)
	
	fade_color_rect = ColorRect.new()
	fade_color_rect.color = Color(0, 0, 0, 0)
	fade_color_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade_color_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay_layer.add_child(fade_color_rect)

func go(scene_path: String, fade_time: float = 0.35) -> void:
	goto_scene(scene_path, fade_time)

func goto_scene(scene_path: String, fade_time: float = 0.35) -> void:
	if is_transitioning:
		return
	is_transitioning = true
	
	if fade_time <= 0.0:
		get_tree().change_scene_to_file(scene_path)
		is_transitioning = false
		if EventBus:
			EventBus.scene_loaded.emit(scene_path)
		return
	
	var tween := create_tween()
	fade_color_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	tween.tween_property(fade_color_rect, "color:a", 1.0, fade_time)
	tween.tween_callback(func():
		get_tree().change_scene_to_file(scene_path)
		var fade_in_tween := create_tween()
		fade_in_tween.tween_property(fade_color_rect, "color:a", 0.0, fade_time)
		fade_in_tween.tween_callback(func():
			fade_color_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
			is_transitioning = false
			if EventBus:
				EventBus.scene_loaded.emit(scene_path)
		)
	)
