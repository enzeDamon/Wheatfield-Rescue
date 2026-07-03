extends RefCounted

const FarmGrid = preload("res://src/engine/simulation/farm_grid.gd")


func cut_at_world_position(
	grid: FarmGrid,
	world_position: Vector3,
	cell_size: float,
	radius_cells: int = 0
) -> int:
	var center := world_to_cell(world_position, cell_size)
	var radius = max(0, radius_cells)
	var changed := 0

	for y in range(center.y - radius, center.y + radius + 1):
		for x in range(center.x - radius, center.x + radius + 1):
			var cell := Vector2i(x, y)
			var offset := cell - center
			var distance := sqrt(float(offset.x * offset.x + offset.y * offset.y))
			if distance > float(radius) + 0.01:
				continue
			if grid.get_cell(cell) == FarmGrid.CELL_WHEAT:
				grid.set_cell(cell, FarmGrid.CELL_FIREBREAK)
				changed += 1

	return changed


func world_to_cell(world_position: Vector3, cell_size: float) -> Vector2i:
	var safe_cell_size = max(0.001, cell_size)
	return Vector2i(
		int(floor(world_position.x / safe_cell_size)),
		int(floor(world_position.z / safe_cell_size))
	)
