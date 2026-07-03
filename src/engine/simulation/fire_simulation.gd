extends RefCounted

const FarmGrid = preload("res://src/engine/simulation/farm_grid.gd")

const NEIGHBORS := [
	Vector2i(1, 0),
	Vector2i(-1, 0),
	Vector2i(0, 1),
	Vector2i(0, -1),
]


func step(grid: FarmGrid, wind_direction: Vector2i = Vector2i.ZERO) -> void:
	var burning_cells := _find_cells(grid, FarmGrid.CELL_BURNING)
	var cells_to_ignite := {}

	for cell in burning_cells:
		for direction in _ordered_neighbors(wind_direction):
			var neighbor: Vector2i = cell + direction
			if grid.is_flammable(neighbor):
				cells_to_ignite[neighbor] = true

	for cell in burning_cells:
		grid.set_cell(cell, FarmGrid.CELL_BURNED)

	for cell in cells_to_ignite.keys():
		if grid.get_cell(cell) == FarmGrid.CELL_WHEAT:
			grid.set_cell(cell, FarmGrid.CELL_BURNING)


func is_fire_contained(grid: FarmGrid) -> bool:
	for cell in _find_cells(grid, FarmGrid.CELL_BURNING):
		for direction in NEIGHBORS:
			if grid.is_flammable(cell + direction):
				return false
	return true


func _find_cells(grid: FarmGrid, state: int) -> Array:
	var result: Array = []
	for cell in grid.get_all_cells():
		if grid.get_cell(cell) == state:
			result.append(cell)
	return result


func _ordered_neighbors(wind_direction: Vector2i) -> Array:
	var ordered := NEIGHBORS.duplicate()
	if wind_direction == Vector2i.ZERO:
		return ordered

	var normalized := Vector2i(sign(wind_direction.x), sign(wind_direction.y))
	if ordered.has(normalized):
		ordered.erase(normalized)
		ordered.push_front(normalized)
	return ordered
