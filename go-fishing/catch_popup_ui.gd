extends Control

@onready var texture_rect: TextureRect = $Panel/TextureRect
@onready var fish_name_label: Label = $Panel/FishNameLabel
@onready var weight_label: Label = $Panel/WeightLabel
@onready var gold_label: Label = $Panel/GoldLabel
@onready var xp_label: Label = $Panel/XpLabel
@onready var meat_label: Label = $Panel/MeatLabel
@onready var ok_button: TextureButton = $Panel/OkButton

var trenutna_riba_podatci: Dictionary = {}

func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	if ok_button and not ok_button.pressed.is_connected(_on_ok_button_pressed):
		ok_button.pressed.connect(_on_ok_button_pressed)

func _on_ok_button_pressed() -> void:
	visible = false
	get_tree().paused = false
	
	var player = get_tree().get_first_node_in_group("player")
	if player and player.has_method("pull_rod"):
		player.pull_rod()

func _extract_fish_texture(fish_body: Node) -> Texture2D:
	var fish_anim_sprite = fish_body.find_child("AnimatedSprite2D", true, false)
	if not fish_anim_sprite:
		fish_anim_sprite = fish_body.find_child("Swim", true, false)

	if fish_anim_sprite and fish_anim_sprite.sprite_frames:
		var current_anim = fish_anim_sprite.animation
		if current_anim and fish_anim_sprite.sprite_frames.has_animation(current_anim):
			return fish_anim_sprite.sprite_frames.get_frame_texture(current_anim, 0)
	return null

func _store_catch_in_cuvarka(entry: Dictionary) -> void:
	if not ("cuvarka" in GameManager):
		return
	if "maksimalni_kapacitet" in GameManager and GameManager.cuvarka.size() >= GameManager.maksimalni_kapacitet:
		return
	GameManager.cuvarka.append(entry)

func prikazi_ulov(fish_node: Node) -> void:
	if not is_instance_valid(fish_node):
		print("Greška: Riba ne postoji!")
		return

	var fish_body: Node = fish_node
	if not fish_body.has_method("get_catch_data"):
		for child in fish_node.find_children("*", "CharacterBody2D", true, false):
			if child.has_method("get_catch_data"):
				fish_body = child
				break

	var tex: Texture2D = _extract_fish_texture(fish_body)

	if fish_body.has_method("get_catch_data"):
		var cdata: Dictionary = fish_body.get_catch_data()
		trenutna_riba_podatci = {
			"naziv": cdata["name"],
			"tezina": cdata["weight_kg"],
			"zlato": cdata["gold"],
			"xp": cdata["xp"],
			"meso": cdata["meat"],
			"tekstura": tex
		}

		_store_catch_in_cuvarka(trenutna_riba_podatci)
	else:
		trenutna_riba_podatci = GameManager.dodaj_ribu_u_cuvarku(fish_node)
		if trenutna_riba_podatci.is_empty():
			print("Greška: Podaci o ribi su prazni!")
			return
		if not trenutna_riba_podatci.has("tekstura") or trenutna_riba_podatci["tekstura"] == null:
			trenutna_riba_podatci["tekstura"] = tex

	var earned_gold: int = int(trenutna_riba_podatci.get("zlato", 0))
	var earned_meat: int = int(trenutna_riba_podatci.get("meso", 0))
	var earned_xp: int = int(trenutna_riba_podatci.get("xp", 0))

	GameManager.gold = int(GameManager.gold) + earned_gold
	GameManager.meat = int(GameManager.meat) + earned_meat
	GameManager.xp = int(GameManager.xp) + earned_xp

	if earned_xp > 0:
		var lvl_ui := get_tree().get_first_node_in_group("level_ui")
		if not lvl_ui:
			lvl_ui = get_node_or_null("../LevelUI")
		if lvl_ui and lvl_ui.has_method("add_xp"):
			lvl_ui.add_xp(earned_xp)

	if GameManager.has_method("consume_active_bait"):
		GameManager.consume_active_bait()

	if fish_name_label and trenutna_riba_podatci.has("naziv"):
		fish_name_label.text = str(trenutna_riba_podatci["naziv"])

	if weight_label:
		weight_label.text = "%.2f kg" % float(trenutna_riba_podatci["tezina"])
	if gold_label:
		gold_label.text = str(trenutna_riba_podatci["zlato"])
	if xp_label:
		xp_label.text = str(trenutna_riba_podatci["xp"])
	if meat_label:
		meat_label.text = str(trenutna_riba_podatci["meso"])

	if texture_rect and trenutna_riba_podatci.get("tekstura") != null:
		texture_rect.texture = trenutna_riba_podatci["tekstura"]
		texture_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		texture_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED

	visible = true
	get_tree().paused = true
