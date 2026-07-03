extends RefCounted

const LevelCatalog = preload("res://src/presentation/config/level_catalog.gd")
const MainGame = preload("res://src/presentation/main_game.gd")

var _failures: Array[String] = []


func before_each() -> void:
	_failures.clear()


func consume_failures() -> Array[String]:
	var copy := _failures.duplicate()
	_failures.clear()
	return copy


func test_level_catalog_provides_three_mvp_levels() -> void:
	if not _script_has_method(LevelCatalog, "all_levels"):
		_failures.append("LevelCatalog should define all_levels()")
		return

	var levels: Array = LevelCatalog.all_levels()
	_expect_true(levels.size() >= 3, "MVP should provide at least three levels")
	_expect_eq(levels[0].title, "小麦试验田", "first level should remain the tutorial farm")
	_expect_true(levels[1].initial_fires.size() >= 2, "second level should introduce multiple fires")
	_expect_true(levels[2].target_saved_ratio > levels[0].target_saved_ratio, "later level should raise target pressure")


func test_main_game_menu_start_win_and_advance_flow() -> void:
	var game = MainGame.new()
	if not _game_has_mvp_methods(game):
		game.free()
		return
	game.setup_for_test()

	_expect_eq(game.get_game_state(), game.STATE_MENU, "game should boot to menu")
	_expect_eq(game.get_level_index(), 0, "menu should point at the first level")

	game.start_game()
	_expect_eq(game.get_game_state(), game.STATE_PLAYING, "start_game should enter play")
	_expect_eq(game.get_current_level_title(), "小麦试验田", "first playable level should load")

	game.complete_level_for_test(true)
	_expect_eq(game.get_game_state(), game.STATE_WON, "winning should enter won state")

	game.advance_after_win()
	_expect_eq(game.get_game_state(), game.STATE_PLAYING, "advancing after a win should start the next level")
	_expect_eq(game.get_level_index(), 1, "next level should be selected after a win")
	game.free()


func test_main_game_restart_resets_failed_level() -> void:
	var game = MainGame.new()
	if not _game_has_mvp_methods(game):
		game.free()
		return
	game.setup_for_test()
	game.start_game()
	game.complete_level_for_test(false)

	_expect_eq(game.get_game_state(), game.STATE_LOST, "failing should enter lost state")
	game.restart_level()
	_expect_eq(game.get_game_state(), game.STATE_PLAYING, "restart should return to play")
	_expect_eq(game.get_level_index(), 0, "restart should keep the same level")
	game.free()


func _script_has_method(script: Script, method_name: String) -> bool:
	for method in script.get_script_method_list():
		if method.name == method_name:
			return true
	return false


func _game_has_mvp_methods(game) -> bool:
	var required_methods := [
		"setup_for_test",
		"get_game_state",
		"get_level_index",
		"get_current_level_title",
		"start_game",
		"complete_level_for_test",
		"advance_after_win",
		"restart_level",
	]
	for method_name in required_methods:
		if not game.has_method(method_name):
			_failures.append("MainGame should define %s()" % method_name)
			return false
	return true


func _expect_eq(actual, expected, message: String) -> void:
	if actual != expected:
		_failures.append("%s; expected %s, got %s" % [message, str(expected), str(actual)])


func _expect_true(value: bool, message: String) -> void:
	if not value:
		_failures.append("%s; expected true, got false" % message)
