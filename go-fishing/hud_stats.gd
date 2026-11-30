extends Control

var _gold_label: Label
var _meat_label: Label

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var gold_box := get_node_or_null("../UkupnoGold")
	if not gold_box:
		gold_box = get_tree().current_scene.find_child("UkupnoGold", true, false) if get_tree().current_scene else null
	if gold_box:
		_gold_label = gold_box.find_child("Label", true, false) as Label

	var meat_box := get_node_or_null("../UkupnoMeso")
	if not meat_box:
		meat_box = get_tree().current_scene.find_child("UkupnoMeso", true, false) if get_tree().current_scene else null
	if meat_box:
		_meat_label = meat_box.find_child("Label", true, false) as Label

func _process(_delta: float) -> void:
	if _gold_label:
		var g: int = int(GameManager.get("gold")) if ("gold" in GameManager) else 0
		_gold_label.text = str(g)

	if _meat_label:
		var m: int = int(GameManager.get("meat")) if ("meat" in GameManager) else 0
		_meat_label.text = str(m)
