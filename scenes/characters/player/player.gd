class_name Player
extends CharacterBody2D

# 主角核心实体脚本
# 负责角色移动、状态机切换、相机跟随及与场景/道具交互

const FRAME_SIZE := Vector2(32, 32)
@export var move_speed: float = 118.0
@export var move_acceleration: float = 920.0
@export var move_deceleration: float = 1120.0
@export var male_sprite_scale: float = 1.75
@export var female_sprite_scale: float = 1.75

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var camera: Camera2D = $Camera2D

var sprite:
	get:
		return _get_animated_sprite()

var facing := Vector2.DOWN
var current_direction: String = "down"
var can_move: bool = true
var current_state: String = "idle"

func _get_animated_sprite() -> AnimatedSprite2D:
	if animated_sprite == null and has_node("AnimatedSprite2D"):
		animated_sprite = get_node("AnimatedSprite2D")
	return animated_sprite

func _ready() -> void:
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	_setup_inputs()
	var s := _get_animated_sprite()
	if s != null:
		var gm = null
		var is_female: bool = false
		var gs = get_node_or_null("/root/GameState")
		var g_man = get_node_or_null("/root/GameManager")
		if gs and (gs.gender == "female" or gs.selected_preset_index == 1):
			gm = gs
			is_female = true
		elif g_man and (g_man.gender == "female" or g_man.selected_preset_index == 1):
			gm = g_man
			is_female = true
		elif gs:
			gm = gs
		elif g_man:
			gm = g_man

		if gm:
			s.sprite_frames = gm.get_custom_player_frames()
			if gm.gender == "female" or gm.selected_preset_index == 1:
				is_female = true
		elif s.sprite_frames == null:
			var res = load("res://assets/sprites/player/presets/male_1/player_sprite_frames.tres")
			if res is SpriteFrames:
				s.sprite_frames = res

		# 男女新帧已统一为约30px有效高度，使用同一倍率，并把贴图底边锚定在脚底。
		var visual_scale := female_sprite_scale if is_female else male_sprite_scale
		s.scale = Vector2.ONE * visual_scale
		s.position = Vector2(0.0, -FRAME_SIZE.y * visual_scale * 0.5)

		s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		s.material = null
		
	if camera:
		camera.zoom = Vector2(1.65, 1.65)
		camera.position_smoothing_enabled = true
		camera.position_smoothing_speed = 6.0
		camera.offset.y = -100.0 if position.y < 380.0 else 0.0
		
	update_direction()
	play_animation("idle")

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

func _physics_process(delta: float) -> void:
	if not can_move:
		velocity = Vector2.ZERO
		play_animation("idle")
		move_and_slide()
		return

	var next_state: String = ""
	if current_state == "idle":
		next_state = StateIdle.physics_update(self, delta)
	elif current_state == "walk":
		next_state = StateWalk.physics_update(self, delta)

	if next_state != "" and next_state != current_state:
		current_state = next_state
		if current_state == "idle":
			StateIdle.enter(self)

	if camera:
		var target_offset_y := -100.0 if position.y < 380.0 else 0.0
		camera.offset.y = lerp(camera.offset.y, target_offset_y, delta * 3.5)

func update_direction() -> void:
	if abs(facing.x) > abs(facing.y):
		current_direction = "left" if facing.x < 0 else "right"
	else:
		current_direction = "up" if facing.y < 0 else "down"

func play_animation(anim_type: String) -> void:
	var s := _get_animated_sprite()
	if s == null or s.sprite_frames == null:
		return
	if anim_type == "walk":
		s.speed_scale = clampf(velocity.length() / move_speed, 0.86, 1.08)
	else:
		s.speed_scale = 1.0
	var anim_name := anim_type + "_" + current_direction
	if s.sprite_frames.has_animation(anim_name):
		s.play(anim_name)
	elif s.sprite_frames.has_animation("idle_down"):
		s.play("idle_down")
