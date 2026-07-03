extends RefCounted


static func ensure_default_actions() -> void:
	_ensure_key_action("drive_forward", [KEY_W, KEY_UP])
	_ensure_key_action("drive_backward", [KEY_S, KEY_DOWN])
	_ensure_key_action("steer_left", [KEY_A, KEY_LEFT])
	_ensure_key_action("steer_right", [KEY_D, KEY_RIGHT])
	_ensure_key_action("handbrake", [KEY_SPACE])
	_ensure_key_action("boost", [KEY_SHIFT])
	_ensure_key_action("toggle_map", [KEY_TAB, KEY_M])
	_ensure_key_action("start_game", [KEY_ENTER])
	_ensure_key_action("restart_level", [KEY_R])
	_ensure_key_action("next_level", [KEY_N])
	_ensure_key_action("pause_game", [KEY_ESCAPE, KEY_P])


static func _ensure_key_action(action_name: String, keycodes: Array) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)

	if not InputMap.action_get_events(action_name).is_empty():
		return

	for keycode in keycodes:
		var event := InputEventKey.new()
		event.physical_keycode = keycode
		InputMap.action_add_event(action_name, event)
