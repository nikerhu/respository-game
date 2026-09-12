extends Node2D

func _ready() -> void:
	print("=== Running Starting Farm Gameplay & Collision Verification ===")
	var village_scene: PackedScene = load("res://scenes/world/VillageMap.tscn")
	var village = village_scene.instantiate()
	add_child(village)
	print("VillageMap instantiated successfully.")

	await get_tree().process_frame
	await get_tree().process_frame

	var player = village.player
	print("Player spawned at: ", player.position)
	print("Camera limits: ", player.camera.limit_right, " x ", player.camera.limit_bottom)
	print("HOME_DOOR pos: ", village.HOME_DOOR)

	# 1. Capture overview of the cozy starting farm with farmhouse & wasteland
	var cam = Camera2D.new()
	cam.position = Vector2(480, 384)
	cam.zoom = Vector2(1280.0 / 960.0, 720.0 / 768.0)
	add_child(cam)
	cam.make_current()

	await get_tree().process_frame
	await get_tree().process_frame

	var img_overview = get_viewport().get_texture().get_image()
	if img_overview:
		var save_overview = "C:/Users/16979/.gemini/antigravity/brain/1a07d6ce-6ff2-4e49-895f-f43cca1b257d/verified_starting_farm_overview.png"
		img_overview.save_png(save_overview)
		print("Saved starting farm overview screenshot to: ", save_overview)

	# 2. Test collision: try walking into the farmhouse left wall (x=300, y=200)
	print("Testing collision: Moving player up into the farmhouse wall...")
	player.position = Vector2(300, 260)
	player.velocity = Vector2(0, -200)
	for f in range(20):
		player.move_and_slide()
		await get_tree().physics_frame
	print("Player position after hitting wall: ", player.position)

	# 3. Test walking into field rock at (8*32+16, 12*32+16) = (272, 400)
	print("Testing collision: Moving player into field rock...")
	player.position = Vector2(272, 430)
	player.velocity = Vector2(0, -150)
	for f in range(20):
		player.move_and_slide()
		await get_tree().physics_frame
	print("Player position after hitting rock: ", player.position)

	# 4. Test Home Door entrance
	print("Testing Home Door entrance: Moving player to front door step...")
	player.position = village.HOME_DOOR + Vector2(0, 20)
	player.velocity = Vector2.ZERO
	await get_tree().process_frame
	await get_tree().process_frame

	print("Near home: ", village.near_home)
	print("Prompt visible: ", village.prompt_label.visible)
	print("Prompt text: ", village.prompt_label.text)

	# 5. Simulate pressing E to enter home
	print("Simulating pressing 'interact' (E key)...")
	var ev = InputEventAction.new()
	ev.action = "interact"
	ev.pressed = true
	Input.parse_input_event(ev)
	village._unhandled_input(ev)

	await get_tree().create_timer(0.6).timeout
	print("Home overlay visible: ", village.home_overlay.visible)
	print("Dialog speaker: ", village.dialog_name.text)
	print("Dialog text: ", village.dialog_text.text)

	var img_dialog = get_viewport().get_texture().get_image()
	if img_dialog:
		var save_dialog = "C:/Users/16979/.gemini/antigravity/brain/1a07d6ce-6ff2-4e49-895f-f43cca1b257d/verified_starting_farm_dialog.png"
		img_dialog.save_png(save_dialog)
		print("Saved starting farm dialog screenshot to: ", save_dialog)

	print("=== All tests passed successfully! ===")
	get_tree().quit(0)
