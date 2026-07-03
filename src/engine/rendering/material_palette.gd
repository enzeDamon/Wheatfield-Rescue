extends RefCounted


static func wheat() -> StandardMaterial3D:
	return _material(Color(0.94, 0.72, 0.23), 0.85)


static func burning() -> StandardMaterial3D:
	var material := _material(Color(1.0, 0.22, 0.06), 0.35)
	material.emission_enabled = true
	material.emission = Color(1.0, 0.16, 0.03)
	material.emission_energy_multiplier = 1.2
	return material


static func burned() -> StandardMaterial3D:
	return _material(Color(0.08, 0.07, 0.055), 0.95)


static func firebreak() -> StandardMaterial3D:
	return _material(Color(0.46, 0.30, 0.16), 0.95)


static func road() -> StandardMaterial3D:
	return _material(Color(0.36, 0.32, 0.27), 0.9)


static func water() -> StandardMaterial3D:
	var material := _material(Color(0.08, 0.35, 0.58), 0.25)
	material.metallic = 0.0
	return material


static func tractor_body() -> StandardMaterial3D:
	return _material(Color(0.18, 0.44, 0.18), 0.7)


static func tractor_cabin() -> StandardMaterial3D:
	return _material(Color(0.12, 0.18, 0.22), 0.45)


static func tractor_wheel() -> StandardMaterial3D:
	return _material(Color(0.035, 0.035, 0.032), 0.8)


static func ui_panel() -> Color:
	return Color(0.02, 0.03, 0.028, 0.78)


static func _material(color: Color, roughness: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	return material
