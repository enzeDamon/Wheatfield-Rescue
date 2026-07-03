extends SceneTree

const MAIN_SCENE := "res://scenes/main/Main.tscn"
const FRAMES_TO_RUN := 120


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed_scene = load(MAIN_SCENE)
	if packed_scene == null:
		push_error("Could not load %s" % MAIN_SCENE)
		quit(1)
		return

	var instance = packed_scene.instantiate()
	if instance == null:
		push_error("Could not instantiate %s" % MAIN_SCENE)
		quit(1)
		return

	root.add_child(instance)
	for _frame in range(FRAMES_TO_RUN):
		await process_frame

	print("Smoke run completed for %s over %d frames" % [MAIN_SCENE, FRAMES_TO_RUN])
	quit(0)
