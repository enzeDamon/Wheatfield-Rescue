extends CanvasLayer

const MinimapView = preload("res://src/render/minimap_view.gd")

var _saved_label: Label
var _target_label: Label
var _status_label: Label
var _level_label: Label
var _fire_label: Label
var _prompt_label: Label
var _minimap: MinimapView
var _large_map := false


func _ready() -> void:
	_build()


func update_state(
	game_state: int,
	level_number: int,
	level_count: int,
	saved_ratio: float,
	target_ratio: float,
	status_text: String,
	grid,
	tractor_cell: Vector2i,
	burning_count: int
) -> void:
	if _saved_label == null:
		return

	_level_label.text = "关卡：%d / %d" % [level_number, max(1, level_count)]
	_saved_label.text = "麦田保留：%d%%" % int(round(saved_ratio * 100.0))
	_target_label.text = "目标：%d%%" % int(round(target_ratio * 100.0))
	_fire_label.text = "燃烧火点：%d" % burning_count
	_status_label.text = status_text
	_prompt_label.text = _prompt_for_state(game_state)
	if grid != null:
		_minimap.set_state(grid, tractor_cell, target_ratio)
	else:
		_minimap.set_state(null, tractor_cell, target_ratio)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_map"):
		_large_map = not _large_map
		_apply_map_size()


func _build() -> void:
	_level_label = _make_label(Vector2(24.0, 18.0), 18)
	_saved_label = _make_label(Vector2(24.0, 48.0), 22)
	_target_label = _make_label(Vector2(24.0, 82.0), 18)
	_fire_label = _make_label(Vector2(24.0, 110.0), 18)
	_status_label = _make_label(Vector2(24.0, 146.0), 20)
	_prompt_label = _make_label(Vector2(24.0, 610.0), 17)

	_minimap = MinimapView.new()
	_minimap.name = "Minimap"
	add_child(_minimap)
	_apply_map_size()


func _make_label(label_position: Vector2, font_size: int) -> Label:
	var label := Label.new()
	label.position = label_position
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color(0.96, 0.94, 0.82))
	add_child(label)
	return label


func _apply_map_size() -> void:
	if _minimap == null:
		return

	if _large_map:
		_minimap.position = Vector2(260.0, 80.0)
		_minimap.size = Vector2(720.0, 500.0)
	else:
		_minimap.position = Vector2(1040.0, 24.0)
		_minimap.size = Vector2(210.0, 150.0)


func _prompt_for_state(game_state: int) -> String:
	match game_state:
		0:
			return "Enter 开始  |  Tab/M 地图"
		1:
			return "W/S 油门  A/D 转向  Shift 加速  Space 手刹  R 重开  Esc 暂停"
		2:
			return "Enter/N 下一关  |  R 重玩本关"
		3:
			return "R 重开本关"
		4:
			return "Enter 从第一关重新开始"
		5:
			return "Esc/P 继续  |  R 重开"
		_:
			return ""
