extends StaticBody3D
class_name CityNPC

signal npc_spoken(npc_id: String)

@export var npc_id: String = "resident_unknown"

@export var npc_name: String = "Местный житель"
@export_multiline var greeting: String = "В последнее время в городе происходят странные вещи."

func _ready() -> void:
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.35
	capsule.height = 1.7
	collision.shape = capsule
	collision.position.y = 0.85
	add_child(collision)

	var visual := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.35
	mesh.height = 1.7
	visual.mesh = mesh
	visual.position.y = 0.85
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.78, 0.62, 0.38)
	visual.material_override = mat
	add_child(visual)

func interact(player: PlayerController) -> void:
	npc_spoken.emit(npc_id)
	player.show_feedback("%s: %s" % [npc_name, greeting])
