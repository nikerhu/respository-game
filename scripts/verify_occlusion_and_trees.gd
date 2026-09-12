extends Node2D

func _ready() -> void:
	print("=== Running Occlusion, Doorstep & Weed Sorting Verification ===")
	var village_scene: PackedScene = load("res://scenes/world/VillageMap.tscn")
	var village = village_scene.instantiate()
	add_child(village)
	print("VillageMap instantiated successfully.")

	await get_tree().process_frame
	await get_tree().process_frame

	var player: CharacterBody2D = village.player
	var house_sprite: Sprite2D = village.get_node_or_null("HouseSprite")
	var oak_tree = village.get_node_or_null("GiantTree_370_540")
	var ancient_oak = village.get_node_or_null("AncientTree_200_360")

	var cam := Camera2D.new()
	add_child(cam)
	cam.make_current()

	var out_dir := "C:/Users/16979/.gemini/antigravity/brain/a462c0b4-54ab-4581-ad5a-b26da1fefede/"

	# -------------------------------------------------------------
	# 1. Doorstep Standing Test (Player NEVER runs under the house)
	# -------------------------------------------------------------
	print("\n--- Testing Doorstep Front Collision & Sorting ---")
	player.position = Vector2(584, 410)
	player.velocity = Vector2(0, -150)
	for i in range(25):
		player.move_and_slide()
		await get_tree().physics_frame

	print("Player final position after walking up to doorstep: ", player.position)
	print("HouseSprite position: ", house_sprite.position)
	print("Is player Y > house Y-sort pivot? ", player.position.y > house_sprite.position.y)

	cam.position = Vector2(584, 370)
	cam.zoom = Vector2(2.5, 2.5)
	await get_tree().process_frame
	await get_tree().process_frame
	var img_door = get_viewport().get_texture().get_image()
	if img_door:
		img_door.save_png(out_dir + "verified_doorstep_sorting.png")
		print("Saved doorstep sorting screenshot to: verified_doorstep_sorting.png")

	# -------------------------------------------------------------
	# 2. Weed Ground Layer Test (Player stepping on grass tuft)
	# -------------------------------------------------------------
	print("\n--- Testing Weed Ground Layer Sorting ---")
	# Step directly on the weed tuft in the tilled soil at (385, 515)
	player.position = Vector2(385, 515)
	player.velocity = Vector2.ZERO
	await get_tree().process_frame
	await get_tree().process_frame

	cam.position = Vector2(385, 515)
	cam.zoom = Vector2(3.0, 3.0)
	await get_tree().process_frame
	await get_tree().process_frame
	var img_weed = get_viewport().get_texture().get_image()
	if img_weed:
		img_weed.save_png(out_dir + "verified_weed_ground_sorting.png")
		print("Saved weed ground sorting screenshot to: verified_weed_ground_sorting.png")

	# -------------------------------------------------------------
	# 3. Farmhouse Occlusion Transparency (Player walks behind roof)
	# -------------------------------------------------------------
	print("\n--- Testing House Occlusion Transparency ---")
	player.position = Vector2(580, 150)
	player.velocity = Vector2.ZERO
	await get_tree().create_timer(0.35).timeout

	if house_sprite:
		print("HouseSprite modulate.a = ", house_sprite.modulate.a)

	cam.position = Vector2(580, 230)
	cam.zoom = Vector2(1.5, 1.5)
	await get_tree().process_frame
	await get_tree().process_frame
	var img_house = get_viewport().get_texture().get_image()
	if img_house:
		img_house.save_png(out_dir + "verified_house_transparency.png")
		print("Saved house transparency screenshot to: verified_house_transparency.png")

	# -------------------------------------------------------------
	# 4. Farm Overview Screenshot (Clean without fences)
	# -------------------------------------------------------------
	player.position = Vector2(584, 420)
	cam.position = Vector2(640, 416)
	cam.zoom = Vector2(1.0, 720.0 / 832.0)
	await get_tree().process_frame
	await get_tree().process_frame
	var img_overview = get_viewport().get_texture().get_image()
	if img_overview:
		img_overview.save_png(out_dir + "verified_farm_overview.png")
		print("Saved farm overview to: verified_farm_overview.png")

	print("\n=== All Occlusion, Doorstep & Weed Tests Finished Successfully! ===")
	get_tree().quit(0)
