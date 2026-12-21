extends Node
class_name EventDirector

signal event_message(message: String)
signal anomaly_resolved(event_id: String)

var world: WorldBuilder
var active_event_id: String = ""
var event_stage: int = 0
var elapsed: float = 0.0
var event_seed: int = 2408
var resolved_events: Array[String] = []

func setup(world_builder: WorldBuilder) -> void:
	world = world_builder

func _process(delta: float) -> void:
	elapsed += delta
	if Input.is_key_pressed(KEY_F6) and active_event_id.is_empty() and not resolved_events.has("blue_lamp_01"):
		start_event("blue_lamp_01")
	if active_event_id == "blue_lamp_01":
		if event_stage == 1 and elapsed >= 8.0:
			event_stage = 2
			if is_instance_valid(world) and is_instance_valid(world.lamp_light):
				world.lamp_light.light_color = Color(0.1, 0.8, 1.0)
				world.lamp_light.light_energy = 2.4
			world.create_anomaly_trace()
			event_message.emit("Этап 2/2: у фонаря появился светящийся след. Подойдите и нажмите E.")
		if event_stage == 2 and is_instance_valid(world) and is_instance_valid(world.anomaly_marker):
			if Input.is_action_just_pressed("interact"):
				var player := get_tree().get_first_node_in_group("player") as PlayerController
				if player != null and player.global_position.distance_to(world.anomaly_marker.global_position) < 3.0:
					resolve_event()

func start_event(event_id: String) -> void:
	if not active_event_id.is_empty() or resolved_events.has(event_id):
		return
	active_event_id = event_id
	event_stage = 1
	elapsed = 0.0
	event_seed = 2408
	event_message.emit("Этап 1/2: фонарь у перекрёстка начал мерцать. Осмотрите его.")
	if is_instance_valid(world) and is_instance_valid(world.lamp_light):
		world.lamp_light.light_energy = 0.15

func resolve_event() -> void:
	if active_event_id.is_empty():
		return
	var finished_id := active_event_id
	active_event_id = ""
	event_stage = 0
	resolved_events.append(finished_id)
	if is_instance_valid(world) and is_instance_valid(world.lamp_light):
		world.lamp_light.light_color = Color(0.55, 0.7, 0.85)
		world.lamp_light.light_energy = 0.8
	event_message.emit("Событие завершено. След остался на месте — город это запомнит.")
	anomaly_resolved.emit(finished_id)

func get_save_data() -> Dictionary:
	return {
		"active_event_id": active_event_id,
		"event_stage": event_stage,
		"elapsed": elapsed,
		"event_seed": event_seed,
		"resolved_events": resolved_events
	}

func load_save_data(data: Dictionary) -> void:
	active_event_id = str(data.get("active_event_id", ""))
	event_stage = int(data.get("event_stage", 0))
	elapsed = float(data.get("elapsed", 0.0))
	event_seed = int(data.get("event_seed", 2408))
	resolved_events.clear()
	for item in data.get("resolved_events", []):
		resolved_events.append(str(item))
	if is_instance_valid(world):
		if active_event_id == "blue_lamp_01":
			if event_stage >= 2:
				world.lamp_light.light_color = Color(0.1, 0.8, 1.0)
				world.lamp_light.light_energy = 2.4
				world.create_anomaly_trace()
			else:
				world.lamp_light.light_energy = 0.15
		elif resolved_events.has("blue_lamp_01"):
			world.lamp_light.light_color = Color(0.55, 0.7, 0.85)
			world.lamp_light.light_energy = 0.8
			world.create_anomaly_trace()
