extends SceneTree

const TEST_SCRIPTS := [
	"res://tests/test_farm_simulation.gd",
	"res://tests/test_project_load.gd",
	"res://tests/test_mvp_flow.gd",
]

var _failures: int = 0
var _tests_run: int = 0


func _init() -> void:
	call_deferred("_run_all")


func _run_all() -> void:
	print("Running Tractor Firebreak tests")
	for test_script_path in TEST_SCRIPTS:
		_run_script_tests(test_script_path)

	print("%d tests run, %d failures" % [_tests_run, _failures])
	quit(1 if _failures > 0 else 0)


func _run_script_tests(test_script_path: String) -> void:
	var script := load(test_script_path)
	if script == null:
		_failures += 1
		push_error("FAIL could not load %s" % test_script_path)
		return
	if script is GDScript and not script.can_instantiate():
		_failures += 1
		push_error("FAIL could not instantiate %s" % test_script_path)
		return

	var test_instance = script.new()
	var methods: Array = test_instance.get_method_list()
	for method in methods:
		var method_name: String = method.name
		if not method_name.begins_with("test_"):
			continue

		_tests_run += 1
		if test_instance.has_method("before_each"):
			test_instance.before_each()

		test_instance.call(method_name)

		var method_failures: Array = []
		if test_instance.has_method("consume_failures"):
			method_failures = test_instance.consume_failures()

		if method_failures.is_empty():
			print("PASS %s.%s" % [test_script_path, method_name])
		else:
			_failures += method_failures.size()
			for failure in method_failures:
				push_error("FAIL %s.%s: %s" % [test_script_path, method_name, failure])
