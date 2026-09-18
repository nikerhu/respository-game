class_name Villager
extends CharacterBody2D

# 村民 NPC 脚本
# 支持闲置待机、靠近交互触发对话

@export var villager_id: String = "village_elder"
@export var villager_name: String = "村长伯伯"
@export var avatar_texture: Texture2D

var can_interact: bool = false
var dialogue_data: Dictionary = {}

@onready var interaction_area: Area2D = $InteractionArea
@onready var sprite: Sprite2D = $Sprite2D

func _ready() -> void:
	_load_dialogue()
	if interaction_area:
		interaction_area.body_entered.connect(_on_body_entered)
		interaction_area.body_exited.connect(_on_body_exited)

func _load_dialogue() -> void:
	var path := "res://scenes/characters/npcs/villager/dialogue/dialogue_default.json"
	if FileAccess.file_exists(path):
		var f = FileAccess.open(path, FileAccess.READ)
		var json_str := f.get_as_text()
		var p = JSON.parse_string(json_str)
		if p is Dictionary and p.has(villager_id):
			dialogue_data = p[villager_id]
			villager_name = dialogue_data.get("name", villager_name)

func _unhandled_input(event: InputEvent) -> void:
	if can_interact and event.is_action_pressed("interact"):
		trigger_dialogue()

func _on_body_entered(body: Node2D) -> void:
	if body is Player or body.name == "Player":
		can_interact = true
		if EventBus:
			EventBus.interact_prompt_shown.emit("按 E 与 " + villager_name + " 对话", global_position)

func _on_body_exited(body: Node2D) -> void:
	if body is Player or body.name == "Player":
		can_interact = false
		if EventBus:
			EventBus.interact_prompt_hidden.emit()

func trigger_dialogue() -> void:
	var lines: Array = dialogue_data.get("lines", ["今天天气真不错啊！"])
	if EventBus:
		EventBus.dialogue_started.emit(villager_name, lines)
