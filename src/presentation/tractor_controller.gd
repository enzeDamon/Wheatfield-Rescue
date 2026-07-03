extends Node3D

const TractorView = preload("res://src/render/tractor_view.gd")
const GridMeshTools = preload("res://src/engine/rendering/grid_mesh_tools.gd")

@export var cell_size: float = 2.0
@export var drive_speed: float = 6.0
@export var reverse_speed: float = 3.4
@export var turn_speed: float = 2.2
@export var boost_multiplier: float = 1.45

var _camera: Camera3D
var _play_bounds := Vector2.ZERO
var _controls_enabled := true


func _ready() -> void:
	_ensure_visual()
	_ensure_camera()


func _physics_process(delta: float) -> void:
	if not _controls_enabled:
		return

	var throttle := Input.get_action_strength("drive_forward") - Input.get_action_strength("drive_backward")
	var steering := Input.get_action_strength("steer_right") - Input.get_action_strength("steer_left")

	var speed := drive_speed if throttle >= 0.0 else reverse_speed
	if Input.is_action_pressed("boost") and throttle > 0.0:
		speed *= boost_multiplier
	if Input.is_action_pressed("handbrake"):
		speed *= 0.35

	var steering_strength = max(0.35, abs(throttle))
	if not is_zero_approx(steering):
		rotate_y(-steering * turn_speed * steering_strength * delta)

	if not is_zero_approx(throttle):
		var forward := -global_transform.basis.z
		global_position += forward * speed * throttle * delta
		global_position.y = 0.0
		_clamp_to_play_bounds()


func _process(_delta: float) -> void:
	if _camera == null:
		return

	var behind := global_transform.basis.z * 8.0
	var above := Vector3.UP * 5.2
	_camera.global_position = global_position + behind + above
	_camera.look_at(global_position + Vector3(0.0, 0.9, 0.0), Vector3.UP)


func get_current_cell() -> Vector2i:
	return GridMeshTools.world_to_cell(_current_world_position(), cell_size)


func set_play_bounds(bounds: Vector2) -> void:
	_play_bounds = bounds
	_clamp_to_play_bounds()


func set_controls_enabled(enabled: bool) -> void:
	_controls_enabled = enabled


func _clamp_to_play_bounds() -> void:
	if _play_bounds == Vector2.ZERO:
		return
	var margin := cell_size * 0.35
	var next_position := _current_world_position()
	next_position.x = clamp(next_position.x, margin, max(margin, _play_bounds.x - margin))
	next_position.z = clamp(next_position.z, margin, max(margin, _play_bounds.y - margin))
	next_position.y = 0.0
	if is_inside_tree():
		global_position = next_position
	else:
		position = next_position


func _current_world_position() -> Vector3:
	return global_position if is_inside_tree() else position


func _ensure_visual() -> void:
	var has_view := false
	for child in get_children():
		if child is TractorView:
			has_view = true
	if has_view:
		return

	var view = TractorView.new()
	view.name = "TractorView"
	add_child(view)


func _ensure_camera() -> void:
	if _camera != null:
		return

	_camera = Camera3D.new()
	_camera.name = "FollowCamera"
	_camera.current = true
	_camera.fov = 58.0
	_camera.top_level = true
	add_child(_camera)
