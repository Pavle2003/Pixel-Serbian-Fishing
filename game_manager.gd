extends Node

var _toast_layer: CanvasLayer = null
var _toast_panel: PanelContainer = null
var _toast_label: Label = null
var _toast_tween: Tween = null
var _toast_timer: SceneTreeTimer = null

func notify(message: String, duration: float = 6.5) -> void:
	if message.strip_edges() == "":
		return

	_ensure_toast_ui()
	if not _toast_label or not _toast_panel:
		return

	_toast_label.text = message

	if _toast_tween and _toast_tween.is_valid():
		_toast_tween.kill()

	_toast_panel.visible = true
	_toast_panel.modulate.a = 0.0

	var fade_in_time: float = 0.25
	var fade_out_time: float = 0.6
	var hold_time: float = maxf(1.0, duration - fade_in_time - fade_out_time)

	_toast_tween = create_tween()
	_toast_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_toast_tween.tween_property(_toast_panel, "modulate:a", 1.0, fade_in_time)
	_toast_tween.tween_interval(hold_time)
	_toast_tween.tween_property(_toast_panel, "modulate:a", 0.0, fade_out_time)
	_toast_tween.finished.connect(func():
		if is_instance_valid(_toast_panel):
			_toast_panel.visible = false
	)

func _ensure_toast_ui() -> void:
	if is_instance_valid(_toast_panel) and is_instance_valid(_toast_label):
		return

	var tree := get_tree()
	if not tree or not tree.root:
		return

	_toast_layer = CanvasLayer.new()
	_toast_layer.name = "ToastNotificationLayer"
	_toast_layer.layer = 100
	_toast_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	tree.root.add_child(_toast_layer)

	var anchor := Control.new()
	anchor.set_anchors_preset(Control.PRESET_FULL_RECT)
	anchor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	anchor.process_mode = Node.PROCESS_MODE_ALWAYS
	_toast_layer.add_child(anchor)

	_toast_panel = PanelContainer.new()
	_toast_panel.name = "ToastPanel"
	_toast_panel.visible = false
	_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_panel.process_mode = Node.PROCESS_MODE_ALWAYS
	_toast_panel.anchor_left = 0.5
	_toast_panel.anchor_right = 0.5
	_toast_panel.anchor_top = 0.0
	_toast_panel.anchor_bottom = 0.0
	_toast_panel.offset_top = 24.0
	_toast_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_toast_panel.custom_minimum_size = Vector2(360, 0)

	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("3b2414").lerp(Color(0.05, 0.05, 0.05, 0.94), 0.35)
	sb.border_color = Color("c79a3b")
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.set_content_margin_all(12)
	_toast_panel.add_theme_stylebox_override("panel", sb)

	_toast_label = Label.new()
	_toast_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_toast_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_toast_label.custom_minimum_size = Vector2(330, 0)
	_toast_label.add_theme_color_override("font_color", Color("f6ecd3"))
	_toast_label.add_theme_font_size_override("font_size", 16)

	_toast_panel.add_child(_toast_label)
	anchor.add_child(_toast_panel)

var cuvarka: Array = []
var maksimalni_kapacitet: int = 5
var gold: int = 0
var meat: int = 0
var xp: int = 0
var level: int = 1

const ITEMS_CATALOG: Dictionary = {
	"mamac": {
		"glista": {
			"name": "Crv glista",
			"icon": "res://assets/hooks/glista_64.png",
			"desc": "Klasičan mamac za šarana i deverike.",
			"stats": "Težina: 1 g",
			"price": 5,
			"req_level": 1
		},
		"kukuruz": {
			"name": "Kukuruz",
			"icon": "res://assets/hooks/kukuruz.png",
			"desc": "Slatki kukuruz, odličan za mirnu vodu.",
			"stats": "Težina: 1 g",
			"price": 6,
			"req_level": 1
		},
		"crvic": {
			"name": "Crvić",
			"icon": "res://assets/hooks/crvic.png",
			"desc": "Mekana larva za sitnu ribu.",
			"stats": "Težina: 0.5 g",
			"price": 4,
			"req_level": 1
		},
		"sir": {
			"name": "Sir",
			"icon": "res://assets/hooks/Cheese.png",
			"desc": "Mirisni mamac za rečne ribe.",
			"stats": "Težina: 3 g",
			"price": 12,
			"req_level": 2
		},
		"boila": {
			"name": "Boila",
			"icon": "res://assets/hooks/boila_kikiriki.png",
			"desc": "Za krupne sarane i drugu ribu.",
			"stats": "Težina: 5 g",
			"price": 20,
			"req_level": 5
		},
		"ribica": {
			"name": "Mala ribica",
			"icon": "res://assets/hooks/keder-mali.png",
			"desc": "Mamac za štuku i grabljivice.",
			"stats": "Težina: 50 g",
			"price": 30,
			"req_level": 7
		},
		"Frog": {
			"name": "Žaba",
			"icon": "res://assets/hooks/Frog.png",
			"desc": "Za krupne grabljivice.",
			"stats": "Težina: 50 g",
			"price": 30,
			"req_level": 7
		}
	},
	"udice": {
		"udica_10": {
			"name": "Udica br. 10",
			"icon": "res://assets/hooks/udica_basic.png",
			"desc": "Vrlo sitna udica za najmanju ribu i oprezne zagrize.",
			"stats": "Veličina: 10",
			"price": 5,
			"req_level": 1
		},
		"udica_8": {
			"name": "Udica br. 8",
			"icon": "res://assets/hooks/udica_basic.png",
			"desc": "Lagana udica za deveriku i manjeg bandara.",
			"stats": "Veličina: 8",
			"price": 8,
			"req_level": 1
		},
		"udica_02": {
			"name": "Udica br. 2",
			"icon": "res://assets/hooks/hook-item.png",
			"desc": "Velika udica za krupne ribe.",
			"stats": "Veličina: 10",
			"price": 20,
			"req_level": 1
		},
		"udica_6": {
			"name": "Udica br. 6",
			"icon": "res://assets/hooks/udica_crvena.png",
			"desc": "Klasična udica srednje veličine za mirne vode.",
			"stats": "Veličina: 6",
			"price": 12,
			"req_level": 1
		},
		"udica_4": {
			"name": "Udica br. 4",
			"icon": "res://assets/hooks/udica_crvena.png",
			"desc": "Čvršća udica za krupniju deveriku i šarana.",
			"stats": "Veličina: 4",
			"price": 18,
			"req_level": 2
		},
		"udica_2": {
			"name": "Udica br. 2",
			"icon": "res://assets/hooks/udica_crna.png",
			"desc": "Robusna udica za veće šarane i teže borbe.",
			"stats": "Veličina: 2",
			"price": 26,
			"req_level": 2
		},
		"udica_1_0": {
			"name": "Udica br. 1/0",
			"icon": "res://assets/hooks/Udica_zlatna.png",
			"desc": "Velika udica za krupne primerke i jače mamce.",
			"stats": "Veličina: 1/0",
			"price": 35,
			"req_level": 3
		},
		"trokraka_6": {
			"name": "Trokraka udica br. 6",
			"icon": "res://assets/hooks/trokraka.png",
			"desc": "Trokraka udica za varalice i keder mamce.",
			"stats": "Veličina: 6",
			"price": 50,
			"req_level": 4
		},
		"trokraka_2": {
			"name": "Trokraka udica br. 2",
			"icon": "res://assets/hooks/trokraka.png",
			"desc": " Velika Trokraka udica.",
			"stats": "Veličina: 6",
			"price": 75,
			"req_level": 8
		},
		"trokraka_1": {
			"name": "Trokraka udica br. 1",
			"icon": "res://assets/hooks/trokraka.png",
			"desc": " Najveća Trokraka udica.",
			"stats": "Veličina: 6",
			"price": 125,
			"req_level": 10
		},
		"zlatna_12": {
			"name": "Zlatna udica br. 12",
			"icon": "res://assets/hooks/zlatna.png",
			"desc": "Pozlaćena udica visoke izdržljivosti za manje trofejne.",
			"stats": "Veličina: 12",
			"price": 50,
			"req_level": 3
		},
		"zlatna_8": {
			"name": "Zlatna udica br. 8",
			"icon": "res://assets/hooks/zlatna.png",
			"desc": "Pozlaćena udica visoke izdržljivosti za trofejne ribe.",
			"stats": "Veličina: 8",
			"price": 50,
			"req_level": 3
		},
		"zlatna_4": {
			"name": "Zlatna udica br. 4",
			"icon": "res://assets/hooks/zlatna.png",
			"desc": "Pozlaćena udica visoke izdržljivosti za trofejne ribe.",
			"stats": "Veličina: 4",
			"price": 50,
			"req_level": 3
		},
	},
	"struna": {
		"najlon_20": {
			"name": "Najlon 0.20 mm",
			"icon": "res://assets/line/basic_line.png",
			"desc": "Tanka struna za lakše izvlačenje.",
			"stats": "Nosivost: 5 kg - Dužina: 150 m",
			"price": 15,
			"req_level": 1
		},
		"najlon_25": {
			"name": "Najlon 0.30 mm",
			"icon": "res://assets/line/basic_line.png",
			"desc": "Jača struna za krupnije primerke.",
			"stats": "Nosivost: 12 kg - Dužina: 200 m",
			"price": 120,
			"req_level": 3
		},
		"najlon_28": {
			"name": "Najlon 0.28 mm",
			"icon": "res://assets/line/green_line.png",
			"desc": "Hvalitetna zelena struna.",
			"stats": "Nosivost: 10 kg - Dužina: 150 m",
			"price": 10,
			"req_level": 1
		},
		"najlon_32": {
			"name": "Najlon 0.32 mm",
			"icon": "res://assets/line/green_line.png",
			"desc": "Čvrsta zelena struna.",
			"stats": "Nosivost: 14 kg - Dužina: 100 m",
			"price": 180,
			"req_level": 5
		},
		"najlon_35": {
			"name": "Najlon 0.32 mm",
			"icon": "res://assets/line/red_line.png",
			"desc": "Snažna fluorocarbon struna.",
			"stats": "Nosivost: 15 kg - Dužina: 150 m",
			"price": 300,
			"req_level": 6
		},
		"najlon_40": {
			"name": "Najlon 0.40 mm",
			"icon": "res://assets/line/red_line.png",
			"desc": "Za najveće ribe.",
			"stats": "Nosivost: 30 kg - Dužina: 300 m",
			"price": 700,
			"req_level": 7
		},
	},
	"stap": {
		"teleskop_3m": {
			"name": "Teleskopski štap 3m",
			"icon": "res://assets/hooks/baisic-rod.png",
			"desc": "Osnovni štap za početak pecanja.",
			"stats": "Akcija: Meka-Težina: 250 g",
			"price": 30,
			"req_level": 1
		},
		"teleskop_3.2m": {
			"name": "Teleskopski štap 3.2m",
			"icon": "res://assets/hooks/rod2.png",
			"desc": "Stabilan štap.",
			"stats": "Akcija: Srednja-Težina: 300 g",
			"price": 1000,
			"req_level": 5
		},
		"teleskop_3.4m": {
			"name": "Fluorokarbon štap 3.4m",
			"icon": "res://assets/hooks/rod3.png",
			"desc": "Jak štap za veliku rubu.",
			"stats": "Akcija: Srednja-Težina: 350 g",
			"price": 3000,
			"req_level": 7
		},
	}
}

func get_item_template(cat: String, item_id: String) -> Dictionary:
	if ITEMS_CATALOG.has(cat) and ITEMS_CATALOG[cat].has(item_id):
		return (ITEMS_CATALOG[cat][item_id] as Dictionary).duplicate(true)
	return {}
	
func add_catalog_item(cat: String, item_id: String, amount: int = 1, fallback_data: Dictionary = {}) -> bool:
	var tpl: Dictionary = get_item_template(cat, item_id)

	var item_name: String = str(tpl.get("name", fallback_data.get("name", item_id)))
	var item_icon: String = str(tpl.get("icon", fallback_data.get("icon", "")))
	var item_desc: String = str(tpl.get("desc", fallback_data.get("desc", "")))
	var item_stats: String = str(tpl.get("stats", fallback_data.get("stats", "")))

	if not inventory_data.has(cat):
		inventory_data[cat] = []

	var arr: Array = inventory_data[cat]
	for entry in arr:
		if entry is Dictionary and str(entry.get("id", "")) == item_id:
			entry["qty"] = int(entry.get("qty", 0)) + amount
			if str(entry.get("stats", "")) == "" and item_stats != "":
				entry["stats"] = item_stats
			if str(entry.get("desc", "")) == "" and item_desc != "":
				entry["desc"] = item_desc
			if str(entry.get("icon", "")) == "" and item_icon != "":
				entry["icon"] = item_icon
			if str(entry.get("name", "")) == "" and item_name != "":
				entry["name"] = item_name
			return true

	arr.append({
		"id": item_id,
		"name": item_name,
		"qty": amount,
		"icon": item_icon,
		"desc": item_desc,
		"stats": item_stats
	})
	return true

func izbaci_ribu_iz_cuvarke(index: int) -> void:
	if index >= 0 and index < cuvarka.size():
		cuvarka.remove_at(index)
		print("Riba uklonjena iz čuvarke na indeksu: ", index)

func dodaj_ribu_u_cuvarku(fish_node: Node) -> Dictionary:
	if not is_instance_valid(fish_node):
		return {}
		
	# Proveravamo da li je čuvarka puna
	if cuvarka.size() >= maksimalni_kapacitet:
		print("Čuvarka je puna! Maksimalno može " + str(maksimalni_kapacitet) + " riba.")
		return {"puna": true}
		
	var scale_x = fish_node.scale.x
	var tezina_kg = snappedf(remap(scale_x, 0.1, 0.3, 1.0, 12.0), 0.01)
	
	var zlato = int(tezina_kg * 15)
	var xp = int(tezina_kg * 25)
	var meso = int(tezina_kg * 2)
	
	# Treba nam i tekstura/slika ribe da bismo je kasnije prikazali u rancu!
	var fish_texture = null
	var fish_anim_sprite = fish_node.find_child("AnimatedSprite2D", true, false)
	if not fish_anim_sprite:
		fish_anim_sprite = fish_node.find_child("Swim", true, false)
		
	if fish_anim_sprite and fish_anim_sprite.sprite_frames:
		var current_anim = fish_anim_sprite.animation
		if current_anim:
			fish_texture = fish_anim_sprite.sprite_frames.get_frame_texture(current_anim, 0)

	var ulovljeni_podatci = {
		"naziv": "Šaran",
		"tezina": tezina_kg,
		"zlato": zlato,
		"xp": xp,
		"meso": meso,
		"scale": scale_x,
		"tekstura": fish_texture
	}
	
	cuvarka.append(ulovljeni_podatci)
	print("Uspešno sačuvano u čuvarku! Ukupno riba: ", cuvarka.size(), "/", maksimalni_kapacitet)
	
	return ulovljeni_podatci
	
var inventory_data: Dictionary = {
	"mamac": [
		{
			"id": "glista",
			"name": "Crv glista",
			"qty": 5,
			"icon": "res://assets/hooks/glista_64.png",
			"desc": "Klasičan mamac za šarana i deverike.",
			"stats": "Težina: 1 g"
		},
		{
			"id": "kukuruz",
			"name": "Kukuruz",
			"qty": 2,
			"icon": "res://assets/hooks/kukuruz.png",
			"desc": "Slatki kukuruz, odličan za mirnu vodu.",
			"stats": "Težina: 1 g"
		}
	],
	"udice": [
		{
			"id": "udica_2",
			"name": "Udica br. 10",
			"qty": 1,
			"icon": "res://assets/hooks/udica_basic.png",
			"desc": "Vrlo sitna udica za malu ribu",
			"stats": "Veličina: 10",
			"req_level": 1
		}
	],
	"struna": [
		{
			"id": "najlon_20",
			"name": "Najlon 0.20 mm",
			"qty": 1,
			"icon": "res://assets/line/basic_line.png",
			"desc": "Tanka struna za lakše izvlačenje.",
			"stats": "Nosivost: 4 kg-Dužina: 150 m"
		}
	],
	"stap": [
		{
			"id": "teleskop_3m",
			"name": "Teleskopski štap 3m",
			"qty": 1,
			"icon": "res://assets/hooks/baisic-rod.png",
			"desc": "Osnovni štap za početak pecanja.",
			"stats": "Akcija: Meka-Težina: 250 g"
		}
	]
}

var equipped_items: Dictionary = {
	"mamac": "glista",
	"udice": "udica_6",
	"struna": "najlon_20",
	"stap": "teleskop_3m"
}

func get_active_bait() -> String:
	var bait_id: String = str(equipped_items.get("mamac", ""))
	if bait_id == "":
		return ""
	for item in inventory_data.get("mamac", []):
		if str(item.get("id", "")) == bait_id and int(item.get("qty", 0)) > 0:
			return bait_id
	# Ako mamca više nema u inventaru, skini ga sa opremljenog mesta
	equipped_items["mamac"] = ""
	return ""

func has_active_bait() -> bool:
	return get_active_bait() != ""

func consume_active_bait() -> bool:
	var bait_id: String = str(equipped_items.get("mamac", ""))
	if bait_id == "":
		return false

	var mamci_list: Array = inventory_data.get("mamac", [])
	for i in range(mamci_list.size() - 1, -1, -1):
		var item: Dictionary = mamci_list[i]
		if str(item.get("id", "")) == bait_id:
			var new_qty: int = int(item.get("qty", 0)) - 1
			if new_qty > 0:
				item["qty"] = new_qty
			else:
				# Izbriši mamac iz inventara kad nestane
				mamci_list.remove_at(i)
				if str(equipped_items.get("mamac", "")) == bait_id:
					equipped_items["mamac"] = ""
			return true

	equipped_items["mamac"] = ""
	return false

const LINE_SPECS := {
	"najlon_20": {"max_kg": 5.0, "length_m": 150},
	"najlon_25": {"max_kg": 12.0, "length_m": 200},
	"najlon_28": {"max_kg": 10.0, "length_m": 150},
	"najlon_32": {"max_kg": 14.0, "length_m": 100},
	"najlon_35": {"max_kg": 15.0, "length_m": 150},
	"najlon_40": {"max_kg": 30.0, "length_m": 300}
}

const HOOK_MAX_KG := {
	"udica_10": 5.0,
	"zlatna_12": 5.0,
	"udica_8": 7.0,
	"zlatna_8": 7.0,
	"udica_6": 9.0,
	"trokraka_6": 9.0,
	"udica_4": 12.0,
	"zlatna_4": 12.0,
	"udica_2": 15.0,
	"udica_02": 15.0,
	"trokraka_2": 15.0,
	"udica_1_0": 20.0,
	"trokraka_1": 20.0
}

const HOOK_MIN_KG := {
	"udica_4": 1.2,
	"udica_2": 2.0,
	"udica_02": 2.0,
	"udica_1_0": 3.0,
	"trokraka_6": 2.0,
	"trokraka_2": 3.5,
	"trokraka_1": 5.0,
	"zlatna_4": 2.5
}

func get_active_hook_min_kg() -> float:
	var hook_item: Dictionary = get_equipped_entry("udice")
	if hook_item.is_empty():
		return 0.0
	if hook_item.has("min_fish_kg"):
		return float(hook_item["min_fish_kg"])
	var hid: String = str(hook_item.get("id", "")).to_lower()
	if HOOK_MIN_KG.has(hid):
		return float(HOOK_MIN_KG[hid])
	return 0.0

const ROD_MAX_KG := {
	"teleskop_3m": 5.0,
	"teleskop_3.2m": 14.0,
	"teleskop_3.4m": 30.0
}

func get_equipped_entry(cat: String) -> Dictionary:
	var eq_id: String = str(equipped_items.get(cat, ""))
	if eq_id == "":
		return {}
	for item in inventory_data.get(cat, []):
		if item is Dictionary and str(item.get("id", "")) == eq_id:
			return item
	return {}

func get_active_line_max_kg() -> float:
	var line_item: Dictionary = get_equipped_entry("struna")
	if line_item.is_empty():
		return 3.0
	if line_item.has("max_kg"):
		return float(line_item["max_kg"])
	var lid: String = str(line_item.get("id", ""))
	return float(LINE_SPECS.get(lid, {}).get("max_kg", 5.0))

func get_active_hook_max_kg() -> float:
	var hook_item: Dictionary = get_equipped_entry("udice")
	if hook_item.is_empty():
		return 5.0
	if hook_item.has("max_fish_kg"):
		return float(hook_item["max_fish_kg"])
	var hid: String = str(hook_item.get("id", "")).to_lower()
	if HOOK_MAX_KG.has(hid):
		return float(HOOK_MAX_KG[hid])
	if "10" in hid or "12" in hid:
		return 5.0
	if "8" in hid:
		return 7.0
	if "6" in hid:
		return 9.0
	if "4" in hid:
		return 12.0
	if "2" in hid:
		return 15.0
	if "1" in hid:
		return 20.0
	return 5.0

func get_active_rod_max_kg() -> float:
	var rod_item: Dictionary = get_equipped_entry("stap")
	if rod_item.is_empty():
		return 4.0
	if rod_item.has("max_fish_kg"):
		return float(rod_item["max_fish_kg"])
	var rid: String = str(rod_item.get("id", ""))
	return float(ROD_MAX_KG.get(rid, 5.0))

func get_required_hooks_for_weight(weight_kg: float) -> int:
	if weight_kg >= 10.0:
		return 3
	elif weight_kg >= 5.0:
		return 2
	return 1

func consume_hooks_for_catch(weight_kg: float) -> bool:
	var req_count: int = get_required_hooks_for_weight(weight_kg)
	var hook_item: Dictionary = get_equipped_entry("udice")
	if hook_item.is_empty():
		return false
	var current_qty: int = int(hook_item.get("qty", 0))
	if current_qty < req_count:
		return false

	var hid: String = str(hook_item.get("id", ""))
	var hooks_arr: Array = inventory_data.get("udice", [])
	for i in range(hooks_arr.size() - 1, -1, -1):
		var entry: Dictionary = hooks_arr[i]
		if str(entry.get("id", "")) == hid:
			var left_qty: int = int(entry.get("qty", 0)) - req_count
			if left_qty > 0:
				entry["qty"] = left_qty
			else:
				hooks_arr.remove_at(i)
				if str(equipped_items.get("udice", "")) == hid:
					equipped_items["udice"] = ""
			return true
	return false

func shorten_active_line(cut_meters: int = 10) -> Dictionary:
	var line_item: Dictionary = get_equipped_entry("struna")
	if line_item.is_empty():
		return {"broke": true, "cut_m": 0, "remaining_m": 0, "removed": true}

	var lid: String = str(line_item.get("id", ""))
	var current_len: int = int(line_item.get("length_m", LINE_SPECS.get(lid, {}).get("length_m", 150)))
	var step_m: int = 10
	var actual_cut: int = mini(current_len, step_m)
	var new_len: int = maxi(0, current_len - actual_cut)
	line_item["length_m"] = new_len

	var max_kg_val: float = get_active_line_max_kg()
	line_item["stats"] = "Nosivost: %.0f kg - Dužina: %d m" % [max_kg_val, new_len]

	var removed: bool = false
	if new_len <= 0:
		removed = true
		var lines_arr: Array = inventory_data.get("struna", [])
		for i in range(lines_arr.size() - 1, -1, -1):
			if str(lines_arr[i].get("id", "")) == lid:
				lines_arr.remove_at(i)
				break
		if str(equipped_items.get("struna", "")) == lid:
			equipped_items["struna"] = ""

	return {"broke": true, "cut_m": actual_cut, "remaining_m": new_len, "removed": removed}
