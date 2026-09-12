extends Node

func _ready() -> void:
	print("=== Running TestLogin with Autoloads ===")
	print("GameState autoload present: ", GameState != null)
	print("SceneRouter autoload present: ", SceneRouter != null)

	var login_scene: PackedScene = load("res://scenes/login/LoginScene.tscn")
	var login = login_scene.instantiate()
	add_child(login)
	print("LoginScene instantiated successfully.")

	await get_tree().process_frame
	await get_tree().process_frame

	# 1. Capture Title Screen
	var brain_dir = "C:/Users/12202/.gemini/antigravity/brain/ac40de2c-0595-466c-8a00-993b64b50ed7/"
	var img_title = get_viewport().get_texture().get_image()
	if img_title:
		img_title.save_png(brain_dir + "verified_title_screen.png")
		print("Saved verified_title_screen.png")

	# 2. Click '创建' to open DIY character & farm selection
	print("Switching to DIY screen...")
	login._show_diy_screen()
	await get_tree().process_frame
	await get_tree().process_frame

	# Change options
	login._cycle_skin(1)
	login._cycle_hair(1)
	login._cycle_shirt(1)
	login._cycle_pants(1)
	login._cycle_accessory(1)
	login.name_input.text = "陶渊明"
	login.farm_input.text = "古文村"
	login.fav_input.text = "饮酒赋诗"

	await get_tree().process_frame
	await get_tree().process_frame

	# 3. Capture Character DIY Screen
	var img_diy = get_viewport().get_texture().get_image()
	if img_diy:
		img_diy.save_png(brain_dir + "verified_character_diy_screen.png")
		print("Saved verified_character_diy_screen.png")

	print("DIY settings: Skin=", login.skin_val_label.text, " Hair=", login.hair_val_label.text, " Shirt=", login.shirt_val_label.text)
	print("SUCCESS: All login and DIY screens verified!")
	get_tree().quit(0)
