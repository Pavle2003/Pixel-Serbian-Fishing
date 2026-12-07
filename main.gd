extends Node2D

const FISH_SCENE = preload("res://fish.tscn")

@onready var spawn_point: Marker2D = $FishSpawnPoint
@onready var bandar_spawn_point: Marker2D = $BandarSpawnPoint
@onready var spawn_timer: Timer = $FishSpawnTimer
@onready var oprema_ui: Control = $CanvasLayer/OpremaUI
@onready var oprema_button: TextureButton = $CanvasLayer/OpremaButton
@onready var ranac_button: TextureButton = $CanvasLayer/RanacButton
@onready var deverika_spawn_point: Marker2D = $DeverikaSpawnPoint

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
	var current_fish_count: int = get_tree().get_nodes_in_group("fish").size()

	if current_fish_count < MAX_FISH:
		var new_fish = FISH_SCENE.instantiate()
		var fish_body = _get_fish_body(new_fish)

		var roll: float = randf()
		var chosen_type: String = "saran"
		var chosen_spawn: Marker2D = spawn_point

		if roll < 0.34:
			chosen_type = "saran"
			chosen_spawn = spawn_point
		elif roll < 0.67:
			chosen_type = "bandar"
			chosen_spawn = bandar_spawn_point if bandar_spawn_point else spawn_point
		else:
			chosen_type = "deverika"
			chosen_spawn = deverika_spawn_point if deverika_spawn_point else spawn_point

		if fish_body.has_method("apply_fish_species"):
			fish_body.apply_fish_species(chosen_type)
		elif "fish_type" in fish_body:
			fish_body.fish_type = chosen_type

		if chosen_spawn:
			new_fish.global_position = chosen_spawn.global_position

		add_child(new_fish)
		print("Nova riba (%s) je stvorena! Trenutno u jezeru: %d" % [chosen_type, current_fish_count + 1])

func _on_ok_button_pressed() -> void:
	pass

func _on_ranac_button_pressed() -> void:
	var shop_ui := find_child("ShopUI", true, false)
	if shop_ui and shop_ui.visible:
		return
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
	var shop_ui := find_child("ShopUI", true, false)
	if shop_ui and shop_ui.visible:
		return
	oprema_ui.open_menu()
	oprema_button.visible = false
