extends Control

func _ready() -> void:
	if SceneRouter:
		SceneRouter.goto_scene("res://scenes/ui/menus/login_menu.tscn")
	else:
		get_tree().change_scene_to_file("res://scenes/ui/menus/login_menu.tscn")
