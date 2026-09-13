extends Node

func _ready() -> void:
	print("TestCapture: Starting visual verification...")
	var login_scene = load("res://scenes/login/LoginScene.tscn").instantiate()
	add_child(login_scene)

	# Frame 1-10: Mountain opening
	for i in range(10):
		await get_tree().process_frame

	var vp = get_viewport()
	var img1 = vp.get_texture().get_image()
	if img1:
		img1.save_png("res://scenes/login/opening_captured.png")
		print("Saved opening_captured.png (", img1.get_width(), "x", img1.get_height(), ")")

	# Skip to title screen
	login_scene._skip_pan_to_title()
	for i in range(10):
		await get_tree().process_frame

	var img2 = vp.get_texture().get_image()
	if img2:
		img2.save_png("res://scenes/login/title_captured.png")
		print("Saved title_captured.png (", img2.get_width(), "x", img2.get_height(), ")")

	# Go to DIY screen
	login_scene._show_diy_screen()
	for i in range(10):
		await get_tree().process_frame

	print("DIY container visible: ", login_scene.diy_container.visible)

	var img3 = vp.get_texture().get_image()
	if img3:
		img3.save_png("res://scenes/login/diy_captured.png")
		print("Saved diy_captured.png (", img3.get_width(), "x", img3.get_height(), ")")

	# Test Female gender switch
	login_scene._set_gender("female")
	for i in range(5):
		await get_tree().process_frame

	var img4 = vp.get_texture().get_image()
	if img4:
		img4.save_png("res://scenes/login/diy_female_captured.png")
		print("Saved diy_female_captured.png")

	print("TestCapture: Completed all captures!")
	get_tree().quit(0)
