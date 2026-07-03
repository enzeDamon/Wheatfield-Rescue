extends Node3D

const MaterialPalette = preload("res://src/engine/rendering/material_palette.gd")


func _ready() -> void:
	if _is_headless():
		return
	if get_child_count() == 0:
		build()


func build() -> void:
	_add_box("Body", Vector3(1.8, 0.75, 2.6), Vector3(0.0, 0.65, 0.0), MaterialPalette.tractor_body())
	_add_box("Engine", Vector3(1.35, 0.65, 1.05), Vector3(0.0, 0.95, -0.85), MaterialPalette.tractor_body())
	_add_box("Cabin", Vector3(1.15, 1.0, 1.0), Vector3(0.0, 1.45, 0.55), MaterialPalette.tractor_cabin())
	_add_box("FrontBlade", Vector3(2.2, 0.24, 0.22), Vector3(0.0, 0.22, -1.55), MaterialPalette.firebreak())

	_add_wheel("Wheel_FL", Vector3(-0.95, 0.42, -0.82), 0.38)
	_add_wheel("Wheel_FR", Vector3(0.95, 0.42, -0.82), 0.38)
	_add_wheel("Wheel_RL", Vector3(-1.05, 0.52, 0.9), 0.5)
	_add_wheel("Wheel_RR", Vector3(1.05, 0.52, 0.9), 0.5)


func _add_box(name: String, size: Vector3, local_position: Vector3, material: Material) -> void:
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	mesh_instance.material_override = material
	mesh_instance.position = local_position
	mesh_instance.name = name
	add_child(mesh_instance)


func _add_wheel(name: String, local_position: Vector3, radius: float) -> void:
	var mesh_instance := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = 0.42
	mesh.radial_segments = 18
	mesh_instance.mesh = mesh
	mesh_instance.material_override = MaterialPalette.tractor_wheel()
	mesh_instance.position = local_position
	mesh_instance.rotation_degrees = Vector3(0.0, 0.0, 90.0)
	mesh_instance.name = name
	add_child(mesh_instance)


func _is_headless() -> bool:
	return DisplayServer.get_name() == "headless"
