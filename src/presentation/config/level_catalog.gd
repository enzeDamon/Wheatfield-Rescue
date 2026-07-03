extends RefCounted

const LevelDefinition = preload("res://src/presentation/config/level_definition.gd")


static func all_levels() -> Array:
	return [
		tutorial_farm(),
		double_fire_farm(),
		windmill_gully(),
	]


static func tutorial_farm() -> LevelDefinition:
	var level = LevelDefinition.new()
	level.title = "小麦试验田"
	level.width = 20
	level.height = 14
	level.cell_size = 2.0
	level.target_saved_ratio = 0.70
	level.fire_tick_seconds = 1.1
	level.firebreak_radius_cells = 0
	level.wind_direction = Vector2i.RIGHT
	level.tractor_spawn_cell = Vector2i(3, 10)
	level.initial_fires = [Vector2i(12, 6)]

	for x in range(level.width):
		level.roads.append(Vector2i(x, 0))
		level.roads.append(Vector2i(x, level.height - 1))
		if x >= 2 and x <= 17:
			level.roads.append(Vector2i(x, 10))

	for y in range(level.height):
		level.roads.append(Vector2i(0, y))
		level.roads.append(Vector2i(level.width - 1, y))
		if y >= 2 and y <= 11:
			level.roads.append(Vector2i(5, y))

	for y in range(3, 9):
		level.water.append(Vector2i(16, y))

	return level


static func double_fire_farm() -> LevelDefinition:
	var level = LevelDefinition.new()
	level.title = "双田埂农场"
	level.width = 24
	level.height = 16
	level.cell_size = 2.0
	level.target_saved_ratio = 0.72
	level.fire_tick_seconds = 1.0
	level.firebreak_radius_cells = 0
	level.wind_direction = Vector2i(0, -1)
	level.tractor_spawn_cell = Vector2i(4, 13)
	level.initial_fires = [Vector2i(15, 5), Vector2i(18, 11)]

	for x in range(level.width):
		level.roads.append(Vector2i(x, 0))
		level.roads.append(Vector2i(x, level.height - 1))
		if x >= 1 and x < level.width - 1:
			level.roads.append(Vector2i(x, 8))

	for y in range(level.height):
		level.roads.append(Vector2i(0, y))
		level.roads.append(Vector2i(level.width - 1, y))
		if y >= 2 and y <= 13:
			level.roads.append(Vector2i(8, y))

	for x in range(3, 7):
		level.water.append(Vector2i(x, 4))

	return level


static func windmill_gully() -> LevelDefinition:
	var level = LevelDefinition.new()
	level.title = "大风谷仓"
	level.width = 26
	level.height = 18
	level.cell_size = 2.0
	level.target_saved_ratio = 0.78
	level.fire_tick_seconds = 0.9
	level.firebreak_radius_cells = 0
	level.wind_direction = Vector2i.RIGHT
	level.tractor_spawn_cell = Vector2i(3, 15)
	level.initial_fires = [Vector2i(8, 4), Vector2i(19, 7), Vector2i(12, 13)]

	for x in range(level.width):
		level.roads.append(Vector2i(x, 0))
		level.roads.append(Vector2i(x, level.height - 1))
		if x >= 4 and x <= 22:
			level.roads.append(Vector2i(x, 14))

	for y in range(level.height):
		level.roads.append(Vector2i(0, y))
		level.roads.append(Vector2i(level.width - 1, y))
		if y >= 3 and y <= 14:
			level.roads.append(Vector2i(21, y))

	for y in range(5, 13):
		level.water.append(Vector2i(5, y))
		level.water.append(Vector2i(6, y))

	return level
