extends Control

func _ready() -> void:
	InputSetup.setup()
	theme = UITheme.create_theme()
	SceneRouter.go("res://scenes/login/LoginScene.tscn")
