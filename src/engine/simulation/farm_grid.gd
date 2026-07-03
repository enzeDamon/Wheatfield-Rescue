extends RefCounted

const CELL_OUT_OF_BOUNDS := -1
const CELL_WHEAT := 0
const CELL_BURNING := 1
const CELL_BURNED := 2
const CELL_FIREBREAK := 3
const CELL_ROAD := 4
const CELL_WATER := 5

var width: int
var height: int

var _cells: Array = []
var _original_wheat_cells: int = 0


func _init(grid_width: int = 1, grid_height: int = 1) -> void:
	width = max(1, grid_width)
	height = max(1, grid_height)
	_cells.resize(width * height)
	fill(CELL_WHEAT)


func fill(state: int) -> void:
	for index in range(_cells.size()):
		_cells[index] = state
	_original_wheat_cells = count_state(CELL_WHEAT)


func is_inside(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < width and cell.y < height


func get_cell(cell: Vector2i) -> int:
	if not is_inside(cell):
		return CELL_OUT_OF_BOUNDS
	return _cells[_to_index(cell)]


func set_cell(cell: Vector2i, state: int) -> void:
	if not is_inside(cell):
		return
	_cells[_to_index(cell)] = state


func count_state(state: int) -> int:
	var total := 0
	for value in _cells:
		if value == state:
			total += 1
	return total


func mark_current_wheat_as_baseline() -> void:
	_original_wheat_cells = count_state(CELL_WHEAT)


func get_original_wheat_cells() -> int:
	return _original_wheat_cells


func get_saved_wheat_ratio() -> float:
	if _original_wheat_cells <= 0:
		return 1.0
	return float(count_state(CELL_WHEAT)) / float(_original_wheat_cells)


func is_flammable(cell: Vector2i) -> bool:
	return get_cell(cell) == CELL_WHEAT


func get_all_cells() -> Array:
	var cells: Array = []
	for y in range(height):
		for x in range(width):
			cells.append(Vector2i(x, y))
	return cells


func _to_index(cell: Vector2i) -> int:
	return cell.y * width + cell.x
