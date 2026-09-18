class_name DoorTeleporter
extends Area2D

# 门传送触发器
# 负责农舍内外、建筑内外的平滑传送

@export var target_scene_path: String = ""
@export var target_position: Vector2 = Vector2.ZERO
@export var prompt_text: String = "按 E 进屋"

var player_in_range: bool = false
var player_ref: Node2D = null

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1 # 检测玩家层
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node2D) -> void:
	if body is Player or body.name == "Player":
		player_in_range = true
		player_ref = body
		if EventBus:
			EventBus.interact_prompt_shown.emit(prompt_text, global_position)

func _on_body_exited(body: Node2D) -> void:
	if body == player_ref:
		player_in_range = false
		player_ref = null
		if EventBus:
			EventBus.interact_prompt_hidden.emit()

func _unhandled_input(event: InputEvent) -> void:
	if player_in_range and event.is_action_pressed("interact"):
		teleport()

func teleport() -> void:
	if target_scene_path != "":
		if SceneRouter:
			SceneRouter.goto_scene(target_scene_path)
	elif target_position != Vector2.ZERO and player_ref:
		player_ref.global_position = target_position
