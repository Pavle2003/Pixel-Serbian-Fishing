extends Control

@onready var grid_container: GridContainer = $Panel/ScrollContainer/GridContainer
@onready var brojac_label: Label = $Panel/Label
@onready var close_button: TextureButton = _resolve_close_button()

var item_scene = preload("res://cuvarka_item.tscn")

func _resolve_close_button() -> TextureButton:
	var btn := get_node_or_null("Panel/TextureButton") as TextureButton
	if btn:
		return btn
	var found := find_child("TextureButton", true, false)
	if found is TextureButton:
		return found as TextureButton
	return null

func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP

	if close_button:
		close_button.process_mode = Node.PROCESS_MODE_ALWAYS
		close_button.mouse_filter = Control.MOUSE_FILTER_STOP
		if not close_button.pressed.is_connected(_on_close_pressed):
			close_button.pressed.connect(_on_close_pressed)

func _input(event: InputEvent) -> void:
	if not visible:
		return

	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			_on_close_pressed()
			get_viewport().set_input_as_handled()
			return

	# Klik mišem direktno na zonu crvenog dugmeta (čak i ako ga pokriva drugi UI čvor)
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if close_button and close_button.is_visible_in_tree():
			var btn_rect: Rect2 = close_button.get_global_rect().grow(4.0)
			if btn_rect.has_point(event.global_position):
				_on_close_pressed()
				get_viewport().set_input_as_handled()

func otvori_cuvarku() -> void:
	osvezi_prikaz()
	visible = true
	get_tree().paused = true

func _on_close_pressed() -> void:
	visible = false
	get_tree().paused = false

func osvezi_prikaz() -> void:
	if not grid_container:
		return

	for child in grid_container.get_children():
		child.queue_free()

	var max_cap: int = GameManager.maksimalni_kapacitet if "maksimalni_kapacitet" in GameManager else 5
	var cuvarski_niz: Array = GameManager.cuvarka if "cuvarka" in GameManager else []

	if brojac_label:
		brojac_label.text = "%d / %d" % [cuvarski_niz.size(), max_cap]

	for i in range(cuvarski_niz.size()):
		var riba: Dictionary = cuvarski_niz[i]
		var item = item_scene.instantiate()
		grid_container.add_child(item)

		var img_rect = item.find_child("TextureRect", true, false)
		var lbl = item.find_child("Podaci_Kilaza", true, false)
		var gold_lbl = item.find_child("Gold", true, false)
		var meat_lbl = item.find_child("Meet", true, false)
		var obrisi_btn = item.find_child("Button", true, false)

		var tex: Texture2D = riba.get("tekstura", null)
		if img_rect and tex != null:
			img_rect.texture = tex
			img_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			img_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED

		if lbl:
			var naziv_str: String = str(riba.get("naziv", "Riba"))
			var tezina_val: float = float(riba.get("tezina", 0.0))
			lbl.text = "%s\n%.2f kg" % [naziv_str, tezina_val]

		if gold_lbl:
			gold_lbl.text = str(riba.get("zlato", 0))

		if meat_lbl:
			meat_lbl.text = str(riba.get("meso", 0))

		if obrisi_btn:
			obrisi_btn.pressed.connect(func():
				if GameManager.has_method("izbaci_ribu_iz_cuvarke"):
					GameManager.izbaci_ribu_iz_cuvarke(i)
				osvezi_prikaz()
			)
