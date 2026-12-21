extends CharacterBody3D
class_name PlayerController

signal feedback_requested(message: String)

@export var walk_speed: float = 6.0
@export var jump_velocity: float = 4.8
@export var mouse_sensitivity: float = 0.0022

var camera: Camera3D
var driving_vehicle: Node3D
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

func _ready() -> void:
	var collider := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.38
	capsule.height = 1.8
	collider.shape = capsule
	collider.position.y = 0.9
	add_child(collider)

	camera = Camera3D.new()
	camera.name = "PlayerCamera"
	camera.position = Vector3(0, 1.62, 0)
	camera.current = true
	camera.fov = 78.0
	add_child(camera)

	var body_mesh := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.38
	mesh.height = 1.8
	body_mesh.mesh = mesh
	body_mesh.position.y = 0.9
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.18, 0.42, 0.72)
	body_mesh.material_override = material
	add_child(body_mesh)

func _unhandled_input(event: InputEvent) -> void:
	if driving_vehicle != null:
		if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			rotate_y(-event.relative.x * mouse_sensitivity)
			camera.rotate_x(-event.relative.y * mouse_sensitivity)
			camera.rotation.x = clamp(camera.rotation.x, deg_to_rad(-85), deg_to_rad(85))
		return

	if event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
		camera.rotate_x(-event.relative.y * mouse_sensitivity)
		camera.rotation.x = clamp(camera.rotation.x, deg_to_rad(-85), deg_to_rad(85))

func _physics_process(delta: float) -> void:
	if driving_vehicle != null:
		var drive_input := Input.get_axis("move_backward", "move_forward")
		var steer_input := Input.get_axis("move_left", "move_right")
		if driving_vehicle.has_method("drive"):
			driving_vehicle.drive(drive_input, steer_input, delta)
		if Input.is_action_just_pressed("interact"):
			exit_vehicle()
		return

	if not is_on_floor():
		velocity.y -= gravity * delta
	elif Input.is_action_just_pressed("jump"):
		velocity.y = jump_velocity

	var input_vector := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var direction := (transform.basis * Vector3(input_vector.x, 0, input_vector.y)).normalized()
	if direction:
		velocity.x = direction.x * walk_speed
		velocity.z = direction.z * walk_speed
	else:
		velocity.x = move_toward(velocity.x, 0.0, walk_speed * 7.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, walk_speed * 7.0 * delta)
	move_and_slide()

	if Input.is_action_just_pressed("interact"):
		_try_interact()

func _try_interact() -> void:
	var origin := camera.global_position
	var target := origin + (-camera.global_basis.z * 3.2)
	var query := PhysicsRayQueryParameters3D.create(origin, target)
	query.exclude = [get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		feedback_requested.emit("Здесь нечего использовать.")
		return
	var collider: Object = hit.get("collider")
	if collider != null and collider.has_method("interact"):
		collider.interact(self)
	else:
		feedback_requested.emit("Объект не реагирует.")

func enter_vehicle(vehicle: Node3D) -> void:
	if driving_vehicle != null:
		return
	driving_vehicle = vehicle
	if get_parent() != null:
		reparent(vehicle)
		position = Vector3(0, 1.25, 0)
	feedback_requested.emit("Транспорт: WASD — движение, E — выйти.")

func exit_vehicle() -> void:
	if driving_vehicle == null:
		return
	var vehicle := driving_vehicle
	driving_vehicle = null
	reparent(get_tree().current_scene)
	global_position = vehicle.global_position + vehicle.global_basis.x * 2.0 + Vector3.UP * 0.2
	feedback_requested.emit("Вы вышли из транспорта.")

func show_feedback(message: String) -> void:
	feedback_requested.emit(message)
