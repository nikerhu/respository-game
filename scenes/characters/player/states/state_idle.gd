class_name StateIdle
extends RefCounted

# 玩家待机状态逻辑

static func enter(player: CharacterBody2D) -> void:
	player.velocity = Vector2.ZERO
	player.play_animation("idle")

static func physics_update(player: CharacterBody2D, _delta: float) -> String:
	var move_input := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if move_input != Vector2.ZERO and player.can_move:
		return "walk"
	return ""
