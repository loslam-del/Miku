extends Node3D

var player: PlayerController
var world: WorldBuilder
var events: EventDirector
var saves: SaveSystem
var status_label: Label
var mission_state: String = "not_started"

func _ready() -> void:
	_setup_input()
	_build_environment()
	world = WorldBuilder.new()
	world.name = "CityDistrict"
	add_child(world)

	player = PlayerController.new()
	player.name = "Player"
	player.add_to_group("player")
	player.position = Vector3(0, 0.2, 12)
	add_child(player)
	player.feedback_requested.connect(_show_message)
	world.npc_spoken.connect(_on_npc_spoken)

	events = EventDirector.new()
	events.name = "EventDirector"
	add_child(events)
	events.setup(world)
	events.event_message.connect(_show_message)
	events.anomaly_resolved.connect(_on_anomaly_resolved)

	saves = SaveSystem.new()
	saves.name = "SaveSystem"
	add_child(saves)

	_build_ui()
	_show_message("Добро пожаловать в район Сосновый. Найдите Илью у перекрёстка. F6 — тест аномалии.")
	if saves.load_game(player, events, world):
		mission_state = saves.loaded_mission_state
		_show_message("Сохранение загружено.")

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("save_game"):
		_show_message("Сохранение: " + ("успешно." if saves.save_game(player, events, world, mission_state) else "ошибка."))
	if Input.is_action_just_pressed("load_game"):
		var loaded := saves.load_game(player, events, world)
		if loaded:
			mission_state = saves.loaded_mission_state
		_show_message("Загрузка: " + ("успешно." if loaded else "сохранение не найдено или повреждено."))

func _setup_input() -> void:
	_add_key_action("move_forward", KEY_W)
	_add_key_action("move_backward", KEY_S)
	_add_key_action("move_left", KEY_A)
	_add_key_action("move_right", KEY_D)
	_add_key_action("jump", KEY_SPACE)
	_add_key_action("interact", KEY_E)
	_add_key_action("save_game", KEY_F5)
	_add_key_action("load_game", KEY_F9)

func _add_key_action(action: String, key: int) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	var event := InputEventKey.new()
	event.physical_keycode = key
	InputMap.action_add_event(action, event)

func _build_environment() -> void:
	var environment_node := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.55, 0.62, 0.72)
	environment.ambient_light_energy = 0.65
	environment_node.environment = environment
	add_child(environment_node)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -28, 0)
	sun.light_energy = 1.15
	add_child(sun)

func _build_ui() -> void:
	var canvas := CanvasLayer.new()
	add_child(canvas)
	status_label = Label.new()
	status_label.position = Vector2(24, 24)
	status_label.size = Vector2(850, 130)
	status_label.add_theme_font_size_override("font_size", 18)
	status_label.add_theme_color_override("font_color", Color(0.92, 0.96, 1.0))
	status_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	status_label.add_theme_constant_override("shadow_offset_x", 2)
	status_label.add_theme_constant_override("shadow_offset_y", 2)
	canvas.add_child(status_label)

	var help := Label.new()
	help.text = "WASD — движение | Space — прыжок | E — взаимодействие / транспорт | F5 — сохранить | F9 — загрузить | F6 — тест события | Esc — курсор"
	help.position = Vector2(24, 680)
	help.add_theme_font_size_override("font_size", 13)
	canvas.add_child(help)

func _on_npc_spoken(npc_id: String) -> void:
	if npc_id == "ilya" and mission_state == "not_started":
		mission_state = "investigate_lamp"
		_show_message("Задание: проверьте фонарь у перекрёстка. Илья рассказал о странном свете.")
		events.start_event("blue_lamp_01")

func _on_anomaly_resolved(_event_id: String) -> void:
	if mission_state == "investigate_lamp":
		mission_state = "completed"
		_show_message("Задание выполнено: вы исследовали странный след. Награда: 50 кредитов (прототип).")

func _show_message(message: String) -> void:
	if is_instance_valid(status_label):
		status_label.text = message
