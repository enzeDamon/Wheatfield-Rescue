extends RefCounted

var _failures: Array[String] = []


func before_each() -> void:
	_failures.clear()


func consume_failures() -> Array[String]:
	var copy := _failures.duplicate()
	_failures.clear()
	return copy


func test_main_scene_instantiates() -> void:
	var packed_scene = load("res://scenes/main/Main.tscn")
	if packed_scene == null:
		_failures.append("main scene should load")
		return

	var instance = packed_scene.instantiate()
	if instance == null:
		_failures.append("main scene should instantiate")
		return

	if instance.name != "Main":
		_failures.append("main scene root should be named Main")

	instance.free()
