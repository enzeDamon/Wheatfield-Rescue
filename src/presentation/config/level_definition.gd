extends RefCounted

var title: String = "Unnamed Farm"
var width: int = 20
var height: int = 14
var cell_size: float = 2.0
var target_saved_ratio: float = 0.7
var fire_tick_seconds: float = 1.2
var firebreak_radius_cells: int = 0
var wind_direction := Vector2i.RIGHT
var tractor_spawn_cell := Vector2i(2, 2)
var roads: Array = []
var water: Array = []
var initial_fires: Array = []


func tractor_spawn_world() -> Vector3:
	return Vector3(
		(float(tractor_spawn_cell.x) + 0.5) * cell_size,
		0.0,
		(float(tractor_spawn_cell.y) + 0.5) * cell_size
	)
