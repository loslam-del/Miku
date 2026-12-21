extends CharacterBody3D
class_name DrivableVehicle

@export var acceleration: float = 12.0
@export var max_speed: float = 14.0
@export var steering_speed: float = 1.5
var current_speed: float = 0.0
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

func _ready() -> void:
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(2.0, 1.0, 3.6)
	shape.shape = box
	shape.position.y = 0.65
	add_child(shape)

	var body := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(2.0, 1.0, 3.6)
	body.mesh = mesh
	body.position.y = 0.65
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.72, 0.22, 0.12)
	body.material_override = mat
	add_child(body)

	var roof := MeshInstance3D.new()
	var roof_mesh := BoxMesh.new()
	roof_mesh.size = Vector3(1.65, 0.65, 1.7)
	roof.mesh = roof_mesh
	roof.position = Vector3(0, 1.35, -0.15)
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.12, 0.2, 0.25, 0.8)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	roof.material_override = glass
	add_child(roof)

func interact(player: PlayerController) -> void:
	if player.driving_vehicle == self:
		player.exit_vehicle()
	else:
		player.enter_vehicle(self)

func drive(throttle: float, steering: float, delta: float) -> void:
	current_speed = move_toward(current_speed, throttle * max_speed, acceleration * delta)
	if absf(current_speed) > 0.2:
		rotate_y(-steering * steering_speed * delta * signf(current_speed))
	velocity.x = -global_basis.z.x * current_speed
	velocity.z = -global_basis.z.z * current_speed
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0
	move_and_slide()
