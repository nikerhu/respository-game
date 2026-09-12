extends CharacterBody2D

# 角色使用用户提供的标准 Sprite Sheet
# 单帧 32×32，透明背景，横向排列
const FRAME_SIZE := Vector2(32, 32)
@export var move_speed: float = 150.0
@export var character_scale: Vector2 = Vector2(2.0, 2.0)

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var camera: Camera2D = $Camera2D

# 兼容属性别名：若其他代码或调试访问 player.sprite，返回 animated_sprite
var sprite:
	get:
		return _get_animated_sprite()

var facing := Vector2.DOWN
var current_direction: String = "down"
var can_move: bool = true

func _get_animated_sprite() -> AnimatedSprite2D:
	if animated_sprite == null and has_node("AnimatedSprite2D"):
		animated_sprite = get_node("AnimatedSprite2D")
	return animated_sprite

func _ready() -> void:
	_setup_inputs()
	var s := _get_animated_sprite()
	if s == null:
		return
	if GameState:
		s.sprite_frames = GameState.get_custom_player_frames()
	elif s.sprite_frames == null:
		var res = load("res://assets/sprites/player/player_sprite_frames.tres")
		if res is SpriteFrames:
			s.sprite_frames = res
	s.scale = character_scale
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.material = null
	if camera:
		camera.zoom = Vector2(1.65, 1.65)
		camera.position_smoothing_enabled = true
		camera.position_smoothing_speed = 6.0
		camera.offset.y = -100.0 if position.y < 380.0 else 0.0
	_update_direction()
	_play_animation("idle")

func _setup_inputs() -> void:
	var mappings: Dictionary = {
		"move_left": [KEY_A, KEY_LEFT],
		"move_right": [KEY_D, KEY_RIGHT],
		"move_up": [KEY_W, KEY_UP],
		"move_down": [KEY_S, KEY_DOWN],
		"interact": [KEY_E],
		"confirm": [KEY_ENTER, KEY_SPACE]
	}
	for action in mappings.keys():
		if not InputMap.has_action(action):
			InputMap.add_action(action)
			for key in mappings[action]:
				var ev := InputEventKey.new()
				ev.physical_keycode = key
				InputMap.action_add_event(action, ev)

func _physics_process(_delta: float) -> void:
	if not can_move:
		velocity = Vector2.ZERO
		_play_animation("idle")
		move_and_slide()
		return

	var move_input := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if move_input.length() > 1.0:
		move_input = move_input.normalized()

	if move_input != Vector2.ZERO:
		velocity = move_input * move_speed
		facing = move_input
		_update_direction()
		_play_animation("walk")
	else:
		velocity = Vector2.ZERO
		_play_animation("idle")

	move_and_slide()

	if camera:
		var target_offset_y := -100.0 if position.y < 380.0 else 0.0
		camera.offset.y = lerp(camera.offset.y, target_offset_y, _delta * 3.5)

func _update_direction() -> void:
	if abs(facing.x) > abs(facing.y):
		current_direction = "left" if facing.x < 0 else "right"
	else:
		current_direction = "up" if facing.y < 0 else "down"

func _play_animation(anim_type: String) -> void:
	var s := _get_animated_sprite()
	if s == null:
		return
	var anim_name := "%s_%s" % [anim_type, current_direction]
	if s.sprite_frames and s.sprite_frames.has_animation(anim_name):
		if s.animation != anim_name or not s.is_playing():
			s.play(anim_name)

# 预留农具动作调用接口（hoe / watering / fishing）
func use_tool(tool_name: String) -> void:
	var s := _get_animated_sprite()
	if s and s.sprite_frames and s.sprite_frames.has_animation(tool_name):
		s.play(tool_name)
