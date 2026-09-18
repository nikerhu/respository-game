extends Node

func _ready() -> void:
	print("=== TESTING MAP LOADER SCRIPT ===")
	var loader_script = load("res://scratch_test_map_loader.gd")
	var loader = loader_script.new()
	loader.map_json_path = "res://data/test_exported_map.json"
	loader.asset_base_path = "res://"
	add_child(loader)
	var ok = loader.load_map()
	print("Map build result: ", ok)
	print("Child nodes created: ", loader.get_child_count())
	for c in loader.get_children():
		print("  Layer: ", c.name, " with children: ", c.get_child_count())
	get_tree().quit(0 if ok else 1)
