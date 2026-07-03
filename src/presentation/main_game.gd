extends Node3D

const FarmGrid = preload("res://src/engine/simulation/farm_grid.gd")
const FireSimulation = preload("res://src/engine/simulation/fire_simulation.gd")
const TractorFieldCutter = preload("res://src/engine/simulation/tractor_field_cutter.gd")
const GridMeshTools = preload("res://src/engine/rendering/grid_mesh_tools.gd")
const FarmGridRenderer = preload("res://src/render/farm_grid_renderer.gd")
const TractorController = preload("res://src/presentation/tractor_controller.gd")
const HudController = preload("res://src/presentation/hud_controller.gd")
const InputActions = preload("res://src/presentation/input/input_actions.gd")
const LevelCatalog = preload("res://src/presentation/config/level_catalog.gd")

const STATE_MENU := 0
const STATE_PLAYING := 1
const STATE_WON := 2
const STATE_LOST := 3
const STATE_COMPLETE := 4
const STATE_PAUSED := 5

var _level
var _levels: Array = []
var _level_index := 0
var _grid: FarmGrid
var _simulation := FireSimulation.new()
var _cutter := TractorFieldCutter.new()
var _renderer: FarmGridRenderer
var _tractor: TractorController
var _hud: HudController
var _menu_camera: Camera3D
var _fire_timer := 0.0
var _status_text := "按 Enter 开始救火"
var _game_state := STATE_MENU
var _was_playing_before_pause := false


func _ready() -> void:
	InputActions.ensure_default_actions()
	_add_lighting()
	_add_menu_camera()
	_setup_game()


func setup_for_test() -> void:
	InputActions.ensure_default_actions()
	_setup_game()


func _physics_process(delta: float) -> void:
	if _grid == null or _tractor == null:
		return

	if _game_state == STATE_PLAYING:
		var cut_cells: int = _cutter.cut_at_world_position(
			_grid,
			_tractor.global_position,
			_level.cell_size,
			_level.firebreak_radius_cells
		)
		if cut_cells > 0:
			_renderer.refresh()

		_fire_timer += delta
		if _fire_timer >= _level.fire_tick_seconds:
			_fire_timer = 0.0
			_simulation.step(_grid, _level.wind_direction)
			_renderer.refresh()
			_evaluate_goal()

	_update_hud()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("start_game"):
		if _game_state == STATE_MENU:
			start_game()
		elif _game_state == STATE_WON:
			advance_after_win()
		elif _game_state == STATE_COMPLETE:
			_level_index = 0
			start_game()
		get_viewport().set_input_as_handled()

	if event.is_action_pressed("restart_level"):
		if _game_state == STATE_PLAYING or _game_state == STATE_LOST or _game_state == STATE_WON:
			restart_level()
		get_viewport().set_input_as_handled()

	if event.is_action_pressed("next_level"):
		if _game_state == STATE_WON:
			advance_after_win()
		get_viewport().set_input_as_handled()

	if event.is_action_pressed("pause_game"):
		_toggle_pause()
		get_viewport().set_input_as_handled()


func get_game_state() -> int:
	return _game_state


func get_level_index() -> int:
	return _level_index


func get_current_level_title() -> String:
	if _level == null:
		return ""
	return _level.title


func start_game() -> void:
	if _levels.is_empty():
		_levels = LevelCatalog.all_levels()
	_level_index = clamp(_level_index, 0, max(0, _levels.size() - 1))
	_start_level_index(_level_index)


func restart_level() -> void:
	_start_level_index(_level_index)


func advance_after_win() -> void:
	if _game_state != STATE_WON:
		return

	_level_index += 1
	if _level_index >= _levels.size():
		_game_state = STATE_COMPLETE
		_status_text = "全部农场已守住！按 Enter 从第一关重新开始"
		_update_hud()
		return

	_start_level_index(_level_index)


func complete_level_for_test(won: bool) -> void:
	if won:
		_game_state = STATE_WON
		_status_text = "成功：火势已被隔离"
	else:
		_game_state = STATE_LOST
		_status_text = "失败：麦田保留低于目标"
	_update_hud()


func _setup_game() -> void:
	_levels = LevelCatalog.all_levels()
	_level_index = 0
	_game_state = STATE_MENU
	_status_text = "拖拉机救火：按 Enter 开始"
	_set_tractor_controls(false)
	_set_menu_camera_active(true)
	_ensure_hud()
	_update_hud()


func _start_level_index(index: int) -> void:
	if _levels.is_empty():
		_levels = LevelCatalog.all_levels()
	_level_index = clamp(index, 0, max(0, _levels.size() - 1))
	_start_level(_levels[_level_index])


func _start_level(level) -> void:
	_clear_current_level()
	_level = level
	_grid = FarmGrid.new(level.width, level.height)
	_grid.fill(FarmGrid.CELL_WHEAT)

	for cell in level.roads:
		_grid.set_cell(cell, FarmGrid.CELL_ROAD)
	for cell in level.water:
		_grid.set_cell(cell, FarmGrid.CELL_WATER)

	_grid.mark_current_wheat_as_baseline()

	for cell in level.initial_fires:
		_grid.set_cell(cell, FarmGrid.CELL_BURNING)

	_renderer = FarmGridRenderer.new()
	_renderer.name = "FarmGridRenderer"
	_renderer.cell_size = level.cell_size
	add_child(_renderer)
	_renderer.set_grid(_grid)

	_tractor = TractorController.new()
	_tractor.name = "Tractor"
	_tractor.cell_size = level.cell_size
	add_child(_tractor)
	_tractor.position = level.tractor_spawn_world()
	_tractor.set_play_bounds(Vector2(float(level.width) * level.cell_size, float(level.height) * level.cell_size))

	_ensure_hud()

	_game_state = STATE_PLAYING
	_set_menu_camera_active(false)
	_set_tractor_controls(true)
	_fire_timer = 0.0
	_status_text = "%s：保住 %d%% 麦田" % [level.title, int(round(level.target_saved_ratio * 100.0))]
	_update_hud()


func _evaluate_goal() -> void:
	var saved_ratio := _grid.get_saved_wheat_ratio()
	if saved_ratio < _level.target_saved_ratio:
		_game_state = STATE_LOST
		_set_tractor_controls(false)
		_status_text = "失败：麦田保留低于目标。按 R 重开"
		return

	if _simulation.is_fire_contained(_grid):
		_game_state = STATE_WON
		_set_tractor_controls(false)
		if _level_index >= _levels.size() - 1:
			_status_text = "成功：最后一片农场守住了。按 Enter 完成"
		else:
			_status_text = "成功：火势已被隔离。按 Enter 或 N 下一关"


func _update_hud() -> void:
	if _hud == null:
		return
	var saved_ratio: float = 1.0 if _grid == null else _grid.get_saved_wheat_ratio()
	var target_ratio: float = 0.0 if _level == null else _level.target_saved_ratio
	var tractor_cell: Vector2i = Vector2i.ZERO if _tractor == null else _tractor.get_current_cell()
	var burning_count: int = 0 if _grid == null else _grid.count_state(FarmGrid.CELL_BURNING)
	_hud.update_state(
		_game_state,
		_level_index + 1,
		_levels.size(),
		saved_ratio,
		target_ratio,
		_status_text,
		_grid,
		tractor_cell,
		burning_count
	)


func _ensure_hud() -> void:
	if _hud != null:
		return
	_hud = HudController.new()
	_hud.name = "HUD"
	add_child(_hud)


func _clear_current_level() -> void:
	if _renderer != null:
		_renderer.queue_free()
		_renderer = null
	if _tractor != null:
		_tractor.set_controls_enabled(false)
		_tractor.queue_free()
		_tractor = null
	_grid = null
	_level = null


func _toggle_pause() -> void:
	if _game_state == STATE_PLAYING:
		_was_playing_before_pause = true
		_game_state = STATE_PAUSED
		_set_tractor_controls(false)
		_status_text = "暂停：按 Esc/P 继续，按 R 重开"
	elif _game_state == STATE_PAUSED and _was_playing_before_pause:
		_game_state = STATE_PLAYING
		_set_tractor_controls(true)
		_status_text = "%s：继续开隔离带" % _level.title
	_update_hud()


func _set_tractor_controls(enabled: bool) -> void:
	if _tractor != null:
		_tractor.set_controls_enabled(enabled)


func _set_menu_camera_active(active: bool) -> void:
	if _menu_camera != null:
		_menu_camera.current = active


func _add_menu_camera() -> void:
	if _menu_camera != null:
		return
	_menu_camera = Camera3D.new()
	_menu_camera.name = "MenuCamera"
	_menu_camera.look_at_from_position(Vector3(22.0, 22.0, 28.0), Vector3(18.0, 0.0, 12.0), Vector3.UP)
	_menu_camera.fov = 55.0
	_menu_camera.current = true
	add_child(_menu_camera)


func _add_lighting() -> void:
	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.light_energy = 2.2
	sun.rotation_degrees = Vector3(-48.0, -35.0, 0.0)
	add_child(sun)

	var environment := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.52, 0.68, 0.82)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.75, 0.78, 0.72)
	env.ambient_light_energy = 0.9
	environment.environment = env
	add_child(environment)
