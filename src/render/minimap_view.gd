extends Control

const FarmGrid = preload("res://src/engine/simulation/farm_grid.gd")

var grid: FarmGrid
var tractor_cell := Vector2i.ZERO
var target_ratio := 0.7


func set_state(next_grid: FarmGrid, next_tractor_cell: Vector2i, next_target_ratio: float) -> void:
	grid = next_grid
	tractor_cell = next_tractor_cell
	target_ratio = next_target_ratio
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.03, 0.03, 0.78), true)
	if grid == null:
		return

	var cell_width := size.x / float(max(1, grid.width))
	var cell_height := size.y / float(max(1, grid.height))
	for cell in grid.get_all_cells():
		var rect := Rect2(Vector2(float(cell.x) * cell_width, float(cell.y) * cell_height), Vector2(cell_width, cell_height))
		draw_rect(rect.grow(-0.4), _color_for_state(grid.get_cell(cell)), true)

	var tractor_rect := Rect2(
		Vector2(float(tractor_cell.x) * cell_width, float(tractor_cell.y) * cell_height),
		Vector2(cell_width, cell_height)
	)
	draw_rect(tractor_rect.grow(-1.0), Color.WHITE, true)


func _color_for_state(state: int) -> Color:
	match state:
		FarmGrid.CELL_WHEAT:
			return Color(0.95, 0.72, 0.18, 0.95)
		FarmGrid.CELL_BURNING:
			return Color(1.0, 0.12, 0.02, 1.0)
		FarmGrid.CELL_BURNED:
			return Color(0.06, 0.05, 0.04, 1.0)
		FarmGrid.CELL_FIREBREAK:
			return Color(0.48, 0.31, 0.17, 1.0)
		FarmGrid.CELL_ROAD:
			return Color(0.34, 0.32, 0.28, 1.0)
		FarmGrid.CELL_WATER:
			return Color(0.05, 0.32, 0.62, 1.0)
		_:
			return Color.MAGENTA
