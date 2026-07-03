extends RefCounted

const FarmGrid = preload("res://src/engine/simulation/farm_grid.gd")
const FireSimulation = preload("res://src/engine/simulation/fire_simulation.gd")
const TractorFieldCutter = preload("res://src/engine/simulation/tractor_field_cutter.gd")

var _failures: Array[String] = []


func before_each() -> void:
	_failures.clear()


func consume_failures() -> Array[String]:
	var copy := _failures.duplicate()
	_failures.clear()
	return copy


func test_fire_spreads_to_adjacent_wheat() -> void:
	var grid = FarmGrid.new(3, 3)
	grid.fill(FarmGrid.CELL_WHEAT)
	grid.set_cell(Vector2i(1, 1), FarmGrid.CELL_BURNING)

	var simulation = FireSimulation.new()
	simulation.step(grid, Vector2i.RIGHT)

	_expect_eq(grid.get_cell(Vector2i(2, 1)), FarmGrid.CELL_BURNING, "fire should spread into adjacent wheat")
	_expect_eq(grid.get_cell(Vector2i(1, 1)), FarmGrid.CELL_BURNED, "source fire should burn out after a step")


func test_firebreak_blocks_spread() -> void:
	var grid = FarmGrid.new(3, 1)
	grid.fill(FarmGrid.CELL_WHEAT)
	grid.set_cell(Vector2i(0, 0), FarmGrid.CELL_BURNING)
	grid.set_cell(Vector2i(1, 0), FarmGrid.CELL_FIREBREAK)

	var simulation = FireSimulation.new()
	simulation.step(grid, Vector2i.RIGHT)

	_expect_eq(grid.get_cell(Vector2i(2, 0)), FarmGrid.CELL_WHEAT, "fire should not cross a firebreak")


func test_containment_reports_true_when_fire_has_no_wheat_neighbor() -> void:
	var grid = FarmGrid.new(3, 3)
	grid.fill(FarmGrid.CELL_WHEAT)
	grid.set_cell(Vector2i(1, 1), FarmGrid.CELL_BURNING)
	grid.set_cell(Vector2i(0, 1), FarmGrid.CELL_FIREBREAK)
	grid.set_cell(Vector2i(2, 1), FarmGrid.CELL_FIREBREAK)
	grid.set_cell(Vector2i(1, 0), FarmGrid.CELL_FIREBREAK)
	grid.set_cell(Vector2i(1, 2), FarmGrid.CELL_FIREBREAK)

	var simulation = FireSimulation.new()

	_expect_true(simulation.is_fire_contained(grid), "contained fire should have no flammable neighbor")


func test_containment_reports_false_when_fire_can_reach_wheat() -> void:
	var grid = FarmGrid.new(3, 3)
	grid.fill(FarmGrid.CELL_WHEAT)
	grid.set_cell(Vector2i(1, 1), FarmGrid.CELL_BURNING)

	var simulation = FireSimulation.new()

	_expect_false(simulation.is_fire_contained(grid), "uncontained fire should see nearby wheat")


func test_tractor_cutting_creates_firebreak_and_reduces_saved_ratio() -> void:
	var grid = FarmGrid.new(4, 1)
	grid.fill(FarmGrid.CELL_WHEAT)

	var cutter = TractorFieldCutter.new()
	var changed_cells: int = cutter.cut_at_world_position(grid, Vector3(1.2, 0.0, 0.2), 1.0, 0)

	_expect_eq(changed_cells, 1, "tractor should cut one wheat cell")
	_expect_eq(grid.get_cell(Vector2i(1, 0)), FarmGrid.CELL_FIREBREAK, "cut wheat should become firebreak")
	_expect_approx(grid.get_saved_wheat_ratio(), 0.75, "firebreak wheat should no longer count as saved")


func _expect_eq(actual, expected, message: String) -> void:
	if actual != expected:
		_failures.append("%s; expected %s, got %s" % [message, str(expected), str(actual)])


func _expect_true(value: bool, message: String) -> void:
	if not value:
		_failures.append("%s; expected true, got false" % message)


func _expect_false(value: bool, message: String) -> void:
	if value:
		_failures.append("%s; expected false, got true" % message)


func _expect_approx(actual: float, expected: float, message: String) -> void:
	if not is_equal_approx(actual, expected):
		_failures.append("%s; expected %.4f, got %.4f" % [message, expected, actual])
