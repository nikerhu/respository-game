class_name StateWalk
extends RefCounted

# 玩家行走状态逻辑

static func physics_update(player: CharacterBody2D, delta: float) -> String:
	if not player.can_move:
		return "idle"
		
	var move_input := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if move_input == Vector2.ZERO:
		player.velocity = player.velocity.move_toward(Vector2.ZERO, player.move_deceleration * delta)
		player.move_and_slide()
		if player.velocity.length() <= 4.0:
			return "idle"
		return ""
		
	if move_input.length() > 1.0:
		move_input = move_input.normalized()
		
	var target_velocity: Vector2 = move_input * player.move_speed
	player.velocity = player.velocity.move_toward(target_velocity, player.move_acceleration * delta)
	player.facing = move_input
	player.update_direction()
	player.play_animation("walk")
	player.move_and_slide()
	return ""
