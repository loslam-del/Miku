extends Node3D
class_name WorldBuilder

signal npc_spoken(npc_id: String)

var door_inside := false
var lamp_light: OmniLight3D
var anomaly_marker: MeshInstance3D

func _ready() -> void:
	_build_ground()
	_build_roads()
	_build_buildings()
	_build_lamppost()
	_build_people()
	_build_vehicle()

func _material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	return mat

func _add_box(parent: Node3D, box_size: Vector3, pos: Vector3, color: Color, solid: bool = true) -> Node3D:
	var root: Node3D
	if solid:
		var body := StaticBody3D.new()
		root = body
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = box_size
		collision.shape = shape
		collision.position = pos
		body.add_child(collision)
		parent.add_child(body)
	else:
		root = parent
	var visual := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = box_size
	visual.mesh = mesh
	visual.position = pos
	visual.material_override = _material(color)
	root.add_child(visual)
	return root

func _build_ground() -> void:
	_add_box(self, Vector3(100, 1, 100), Vector3(0, -0.55, 0), Color(0.19, 0.25, 0.2))
	for x in range(-2, 3):
		for z in range(-2, 3):
			if (x + z) % 2 == 0:
				_add_box(self, Vector3(18, 0.08, 18), Vector3(x * 20.0, 0.02, z * 20.0), Color(0.23, 0.29, 0.25), false)

func _build_roads() -> void:
	_add_box(self, Vector3(100, 0.12, 9), Vector3(0, 0.03, 0), Color(0.10, 0.11, 0.13), false)
	_add_box(self, Vector3(9, 0.12, 100), Vector3(0, 0.04, 0), Color(0.10, 0.11, 0.13), false)
	for i in range(-4, 5):
		_add_box(self, Vector3(3.0, 0.025, 0.16), Vector3(i * 9.0, 0.11, 0), Color(0.85, 0.78, 0.48), false)

func _build_buildings() -> void:
	# The clinic is built from separate walls so its doorway and interior are actually traversable.
	_add_box(self, Vector3(12, 0.3, 10), Vector3(-16, 0.15, -15), Color(0.30, 0.34, 0.38))
	_add_box(self, Vector3(12, 8, 0.35), Vector3(-16, 4, -20), Color(0.42, 0.46, 0.52))
	_add_box(self, Vector3(0.35, 8, 10), Vector3(-22, 4, -15), Color(0.42, 0.46, 0.52))
	_add_box(self, Vector3(0.35, 8, 10), Vector3(-10, 4, -15), Color(0.42, 0.46, 0.52))
	_add_box(self, Vector3(4.8, 8, 0.35), Vector3(-19.6, 4, -10), Color(0.42, 0.46, 0.52))
	_add_box(self, Vector3(4.8, 8, 0.35), Vector3(-12.4, 4, -10), Color(0.42, 0.46, 0.52))
	_add_box(self, Vector3(12, 0.35, 10), Vector3(-16, 8, -15), Color(0.32, 0.37, 0.42))

	_add_box(self, Vector3(10, 6, 12), Vector3(18, 3, -18), Color(0.48, 0.39, 0.31))
	_add_box(self, Vector3(13, 9, 10), Vector3(-18, 4.5, 19), Color(0.34, 0.42, 0.48))

	var door := StaticBody3D.new()
	door.name = "ClinicEntrance"
	door.position = Vector3(-16, 0, -9.85)
	var door_shape := CollisionShape3D.new()
	var door_box := BoxShape3D.new()
	door_box.size = Vector3(2.0, 2.6, 0.35)
	door_shape.shape = door_box
	door_shape.position.y = 1.3
	door.add_child(door_shape)
	var door_mesh := MeshInstance3D.new()
	var panel := BoxMesh.new()
	panel.size = Vector3(2.0, 2.6, 0.35)
	door_mesh.mesh = panel
	door_mesh.position.y = 1.3
	door_mesh.material_override = _material(Color(0.12, 0.22, 0.3))
	door.add_child(door_mesh)
	add_child(door)
	door.set_script(load("res://scripts/world_door.gd"))
func _build_lamppost() -> void:
	_add_box(self, Vector3(0.18, 4.5, 0.18), Vector3(5, 2.25, -5), Color(0.18, 0.19, 0.2))
	lamp_light = OmniLight3D.new()
	lamp_light.position = Vector3(5, 4.7, -5)
	lamp_light.light_color = Color(0.72, 0.82, 1.0)
	lamp_light.light_energy = 1.2
	lamp_light.omni_range = 12
	add_child(lamp_light)

func _build_people() -> void:
	var first := CityNPC.new()
	first.npc_id = "ilya"
	first.npc_name = "Илья"
	first.greeting = "Я работаю в клинике. Ночью возле старой подстанции видели странный свет."
	first.position = Vector3(-5, 0, 5)
	first.npc_spoken.connect(_on_npc_spoken)
	add_child(first)

	var second := CityNPC.new()
	second.npc_id = "marina"
	second.npc_name = "Марина"
	second.greeting = "Если услышишь гул у фонаря — лучше посмотри на него днём."
	second.position = Vector3(9, 0, 8)
	second.npc_spoken.connect(_on_npc_spoken)
	add_child(second)

func _on_npc_spoken(npc_id: String) -> void:
	npc_spoken.emit(npc_id)

func _build_vehicle() -> void:
	var car := DrivableVehicle.new()
	car.name = "OldSedan"
	car.position = Vector3(4, 0.6, 7)
	add_child(car)

func enter_building(player: PlayerController) -> void:
	if not door_inside:
		door_inside = true
		player.global_position = Vector3(-16, 0.2, -15)
		player.show_feedback("Вы вошли в небольшую клинику. Нажмите E у выхода, чтобы вернуться.")
	else:
		door_inside = false
		player.global_position = Vector3(-16, 0.2, -7.5)
		player.show_feedback("Вы вышли на улицу.")

func create_anomaly_trace() -> void:
	if is_instance_valid(anomaly_marker):
		return
	anomaly_marker = MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.28
	sphere.height = 0.56
	anomaly_marker.mesh = sphere
	anomaly_marker.position = Vector3(5, 1.0, -5)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.1, 0.85, 1.0)
	mat.emission_enabled = true
	mat.emission = Color(0.1, 0.85, 1.0)
	anomaly_marker.material_override = mat
	add_child(anomaly_marker)
