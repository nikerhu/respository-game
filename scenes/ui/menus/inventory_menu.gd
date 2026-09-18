class_name InventoryMenu
extends Control

# 行囊背篓菜单

@onready var close_btn: Button = $PanelContainer/VBoxContainer/Header/CloseBtn
@onready var item_grid: GridContainer = $PanelContainer/VBoxContainer/ItemGrid

func _ready() -> void:
	visible = false
	if close_btn:
		close_btn.pressed.connect(hide_menu)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("open_backpack") or (event is InputEventKey and event.pressed and event.keycode == KEY_B):
		toggle_menu()
	elif visible and (event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE)):
		hide_menu()

func toggle_menu() -> void:
	if visible:
		hide_menu()
	else:
		show_menu()

func show_menu() -> void:
	visible = true
	refresh_items()

func hide_menu() -> void:
	visible = false

func refresh_items() -> void:
	pass
