extends Node

var cuvarka: Array = []
var maksimalni_kapacitet: int = 5
var gold: int = 0
var meat: int = 0
var xp: int = 0
var level: int = 1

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
			"qty": 24,
			"icon": "res://assets/hooks/glista_64.png",
			"desc": "Klasičan mamac za šarana i deverike.",
			"stats": "Privlačnost: 3\nTežina: 1 g"
		},
		{
			"id": "kukuruz",
			"name": "Kukuruz",
			"qty": 40,
			"icon": "res://assets/hooks/kukuruz.png",
			"desc": "Slatki kukuruz, odličan za mirnu vodu.",
			"stats": "Privlačnost: 4\nTežina: 1 g"
		},
		{
			"id": "sir",
			"name": "Sir",
			"qty": 12,
			"icon": "res://assets/hooks/Cheese.png",
			"desc": "Mirisni mamac za rečne ribe.",
			"stats": "Privlačnost: 5\nTežina: 3 g"
		},
		{
			"id": "ribica",
			"name": "Mala ribica",
			"qty": 3,
			"icon": "res://assets/hooks/keder-mali.png",
			"desc": "Mamac za štuku i grabljivice.",
			"stats": "Privlačnost: 5\nTežina: 12 g"
		}
	],
	"udice": [
		{
			"id": "udica_6",
			"name": "Udica br. 6",
			"qty": 30,
			"icon": "res://assets/hooks/hook - item.png",
			"desc": "Sitna udica za manje ribe.",
			"stats": "Jačina: 2\nVeličina: 6"
		},
		{
			"id": "udica_2",
			"name": "Udica br. 2",
			"qty": 15,
			"icon": "res://assets/hooks/hook-item.png",
			"desc": "Univerzalna udica za šarana.",
			"stats": "Jačina: 4\nVeličina: 2"
		}
	],
	"struna": [
		{
			"id": "najlon_20",
			"name": "Najlon 0.20 mm",
			"qty": 1,
			"icon": "res://assets/hooks/Line.png",
			"desc": "Tanka struna za lakše izvlačenje.",
			"stats": "Nosivost: 4 kg\nDužina: 150 m"
		}
	],
	"stap": [
		{
			"id": "teleskop_3m",
			"name": "Teleskopski štap 3m",
			"qty": 1,
			"icon": "res://assets/hooks/baisic-rod.png",
			"desc": "Osnovni štap za početak pecanja.",
			"stats": "Akcija: Meka\nTežina: 250 g"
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
	return equipped_items.get("mamac", "")

func consume_active_bait() -> bool:
	var bait_id: String = get_active_bait()
	if bait_id == "":
		return false
	for item in inventory_data.get("mamac", []):
		if item["id"] == bait_id and item["qty"] > 0:
			item["qty"] -= 1
			return true
	return false
