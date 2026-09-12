extends Node

# 所有页面切换统一走这里，后续要增加加载动画时只需修改这一处。
func go(scene_path: String) -> void:
	get_tree().change_scene_to_file(scene_path)
