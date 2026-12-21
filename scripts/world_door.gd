extends StaticBody3D

func interact(player: PlayerController) -> void:
	var world := get_parent() as WorldBuilder
	if world != null:
		world.enter_building(player)
