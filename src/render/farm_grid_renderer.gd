extends Node3D

const FarmGrid = preload("res://src/engine/simulation/farm_grid.gd")
const GridMeshTools = preload("res://src/engine/rendering/grid_mesh_tools.gd")
const MaterialPalette = preload("res://src/engine/rendering/material_palette.gd")

@export var cell_size: float = 2.0

var _grid: FarmGrid


func set_grid(grid: FarmGrid) -> void:
	_grid = grid
	refresh()


func refresh() -> void:
	_clear_cells()
	if _grid == null:
		return
	if _is_headless():
		return

	for cell in _grid.get_all_cells():
		_add_cell_mesh(cell, _grid.get_cell(cell))


func _clear_cells() -> void:
	for child in get_children():
		child.queue_free()


func _add_cell_mesh(cell: Vector2i, state: int) -> void:
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	var height := _height_for_state(state)
	mesh.size = Vector3(cell_size * 0.96, height, cell_size * 0.96)
	mesh_instance.mesh = mesh
	mesh_instance.material_override = _material_for_state(state)

	var world_position: Vector3 = GridMeshTools.cell_to_world_center(cell, cell_size)
	world_position.y = height * 0.5
	mesh_instance.position = world_position
	mesh_instance.name = "Cell_%d_%d" % [cell.x, cell.y]
	add_child(mesh_instance)

	if state == FarmGrid.CELL_BURNING:
		_add_fire_marker(cell, world_position)


func _height_for_state(state: int) -> float:
	match state:
		FarmGrid.CELL_WHEAT:
			return 0.36
		FarmGrid.CELL_BURNING:
			return 0.8
		FarmGrid.CELL_BURNED:
			return 0.08
		FarmGrid.CELL_FIREBREAK:
			return 0.12
		FarmGrid.CELL_ROAD:
			return 0.10
		FarmGrid.CELL_WATER:
			return 0.06
		_:
			return 0.05


func _material_for_state(state: int) -> StandardMaterial3D:
	match state:
		FarmGrid.CELL_WHEAT:
			return MaterialPalette.wheat()
		FarmGrid.CELL_BURNING:
			return MaterialPalette.burning()
		FarmGrid.CELL_BURNED:
			return MaterialPalette.burned()
		FarmGrid.CELL_FIREBREAK:
			return MaterialPalette.firebreak()
		FarmGrid.CELL_ROAD:
			return MaterialPalette.road()
		FarmGrid.CELL_WATER:
			return MaterialPalette.water()
		_:
			return MaterialPalette.firebreak()


func _add_fire_marker(cell: Vector2i, cell_world_position: Vector3) -> void:
	var flame := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = cell_size * 0.22
	mesh.height = cell_size * 0.9
	flame.mesh = mesh
	flame.material_override = MaterialPalette.burning()
	flame.position = Vector3(cell_world_position.x, cell_size * 0.52, cell_world_position.z)
	flame.name = "Fire_%d_%d" % [cell.x, cell.y]
	add_child(flame)


func _is_headless() -> bool:
	return DisplayServer.get_name() == "headless"
