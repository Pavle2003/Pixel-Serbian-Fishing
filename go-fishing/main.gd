extends Node2D

const FISH_SCENE = preload("res://fish.tscn")

@onready var spawn_point: Marker2D = $FishSpawnPoint
@onready var bandar_spawn_point: Marker2D = $BandarSpawnPoint
@onready var spawn_timer: Timer = $FishSpawnTimer
@onready var oprema_ui: Control = $CanvasLayer/OpremaUI
@onready var oprema_button: TextureButton = $CanvasLayer/OpremaButton
@onready var ranac_button: TextureButton = $CanvasLayer/RanacButton

const MAX_FISH = 4

var pulsing_time: float = 0.0

func _ready() -> void:
	spawn_timer.timeout.connect(_on_spawn_timer_timeout)

func _get_fish_body(node: Node) -> Node:
	if node is CharacterBody2D:
		return node
	for child in node.find_children("*", "CharacterBody2D", true, false):
		return child
	return node

func _on_spawn_timer_timeout() -> void:
	var current_fish_count = get_tree().get_nodes_in_group("fish").size()
	
	if current_fish_count < MAX_FISH:
		var new_fish = FISH_SCENE.instantiate()
		var fish_body = _get_fish_body(new_fish)
		var spawn_bandar: bool = randf() > 0.5
		var chosen_type: String = "bandar" if spawn_bandar else "saran"

		if fish_body.has_method("apply_fish_species"):
			fish_body.apply_fish_species(chosen_type)
		elif "fish_type" in fish_body:
			fish_body.fish_type = chosen_type

		if spawn_bandar and bandar_spawn_point:
			new_fish.global_position = bandar_spawn_point.global_position
		elif spawn_point:
			new_fish.global_position = spawn_point.global_position

		add_child(new_fish)
		print("Nova riba (%s) je stvorena! Trenutno u jezeru: %d" % [chosen_type, current_fish_count + 1])

func _on_ok_button_pressed() -> void:
	pass

func _on_ranac_button_pressed() -> void:
	$CanvasLayer/CuvarkaUI.otvori_cuvarku()

func _process(delta: float) -> void:
	if GameManager.cuvarka.size() >= GameManager.maksimalni_kapacitet:
		pulsing_time += delta * 6.0
		var scale_factor = 1.0 + sin(pulsing_time) * 0.15
		if ranac_button:
			ranac_button.scale = Vector2(scale_factor, scale_factor)
			ranac_button.pivot_offset = ranac_button.size / 2
	else:
		if ranac_button:
			ranac_button.scale = Vector2(1, 1)
			
func _on_oprema_button_pressed() -> void:
	oprema_ui.open_menu()
	oprema_button.visible = false
