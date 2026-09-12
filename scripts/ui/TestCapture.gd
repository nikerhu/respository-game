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

	# Test real mouse click on btn_create
	var btn = login_scene.btn_create
	var click_pos = btn.global_position + btn.size / 2.0
	print("Simulating real mouse click on btn_create at: ", click_pos)

	var ev_press = InputEventMouseButton.new()
	ev_press.button_index = MOUSE_BUTTON_LEFT
	ev_press.pressed = true
	ev_press.position = click_pos
	ev_press.global_position = click_pos
	get_viewport().push_input(ev_press)

	await get_tree().process_frame

	var ev_release = InputEventMouseButton.new()
	ev_release.button_index = MOUSE_BUTTON_LEFT
	ev_release.pressed = false
	ev_release.position = click_pos
	ev_release.global_position = click_pos
	get_viewport().push_input(ev_release)

	for i in range(10):
		await get_tree().process_frame

	print("DIY container visible after click: ", login_scene.diy_container.visible)
	assert(login_scene.diy_container.visible, "btn_create MUST be clickable!")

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
