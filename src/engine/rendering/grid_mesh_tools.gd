extends RefCounted


static func cell_to_world_center(cell: Vector2i, cell_size: float) -> Vector3:
	var safe_cell_size = max(0.001, cell_size)
	return Vector3(
		(float(cell.x) + 0.5) * safe_cell_size,
		0.0,
		(float(cell.y) + 0.5) * safe_cell_size
	)


static func world_to_cell(world_position: Vector3, cell_size: float) -> Vector2i:
	var safe_cell_size = max(0.001, cell_size)
	return Vector2i(
		int(floor(world_position.x / safe_cell_size)),
		int(floor(world_position.z / safe_cell_size))
	)


static func grid_center(width: int, height: int, cell_size: float) -> Vector3:
	return Vector3(float(width) * cell_size * 0.5, 0.0, float(height) * cell_size * 0.5)


static func grid_world_size(width: int, height: int, cell_size: float) -> Vector2:
	return Vector2(float(width) * cell_size, float(height) * cell_size)
