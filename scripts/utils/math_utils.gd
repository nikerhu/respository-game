class_name MathUtils
extends RefCounted

# 通用几何、网格与数学计算工具库

const TILE_SIZE := Vector2(32, 32)

static func world_to_grid(world_pos: Vector2, tile_size: Vector2 = TILE_SIZE) -> Vector2i:
	return Vector2i(int(floor(world_pos.x / tile_size.x)), int(floor(world_pos.y / tile_size.y)))

static func grid_to_world(grid_pos: Vector2i, tile_size: Vector2 = TILE_SIZE) -> Vector2:
	return Vector2(grid_pos.x * tile_size.x, grid_pos.y * tile_size.y)

static func snap_to_grid(pos: Vector2, tile_size: Vector2 = TILE_SIZE) -> Vector2:
	return grid_to_world(world_to_grid(pos, tile_size), tile_size)

static func get_direction_string(dir: Vector2) -> String:
	if abs(dir.x) > abs(dir.y):
		return "left" if dir.x < 0 else "right"
	else:
		return "up" if dir.y < 0 else "down"

static func is_in_rect(pos: Vector2, rect: Rect2) -> bool:
	return rect.has_point(pos)
