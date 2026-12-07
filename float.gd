extends Node2D

@onready var underwater_line: Line2D = $UnderwaterLine
@onready var hook_and_bait: Area2D = $HookAndBait
@onready var worm_sprite: AnimatedSprite2D = $HookAndBait/AnimatedSprite2D

const BAIT_ANIMATIONS := {
	"glista": "hookWorm",
	"kukuruz": "kukuruzhook",
	"crvic": "crvicHook",
	"sir": "sirHook",
	"boila": "boilaHook",
	"boila_kikiriki": "boilaHook",
	"boila_jagoda": "boilaHook",
	"ribica": "hookWorm"
}

var target_depth: float = 1.0 
var fish_hooked: bool = false

func _ready() -> void:
	refresh_bait_visual()
	update_depth(target_depth)
	
	if hook_and_bait:
		hook_and_bait.body_entered.connect(_on_hook_body_entered)
		hook_and_bait.area_entered.connect(_on_hook_area_entered)

func update_depth(new_depth: float) -> void:
	target_depth = new_depth
	var visual_pixels = target_depth * 14.0  
	var end_point = Vector2(0, visual_pixels)
	
	if hook_and_bait:
		hook_and_bait.position = end_point
		
	if underwater_line:
		underwater_line.clear_points()
		underwater_line.add_point(Vector2(0, 0))
		underwater_line.add_point(hook_and_bait.position)

func _is_valid_bait_for_fish(fish_node: Node) -> bool:
	if fish_node.has_method("can_bite_current_bait"):
		return fish_node.can_bite_current_bait()
	var parent_fish := fish_node.get_parent()
	if parent_fish and parent_fish.has_method("can_bite_current_bait"):
		return parent_fish.can_bite_current_bait()
	return true

func _on_hook_body_entered(body: Node2D) -> void:
	if fish_hooked:
		return
		
	if body.is_in_group("fish") or "fish" in body.name.to_lower():
		if not _is_valid_bait_for_fish(body):
			return
		trigger_bite(body)

func _on_hook_area_entered(area: Area2D) -> void:
	if fish_hooked:
		return
		
	if area.is_in_group("fish") or "fish" in area.name.to_lower():
		if not _is_valid_bait_for_fish(area):
			return
		trigger_bite(area)

func _get_fish_weight(fish_node: Node) -> float:
	if not is_instance_valid(fish_node):
		return 1.0
	if fish_node.has_method("get_catch_data"):
		var cdata: Dictionary = fish_node.get_catch_data()
		return float(cdata.get("weight_kg", 1.0))
	if "weight_kg" in fish_node:
		return float(fish_node.weight_kg)
	var parent_fish := fish_node.get_parent()
	if parent_fish and parent_fish.has_method("get_catch_data"):
		var pdata: Dictionary = parent_fish.get_catch_data()
		return float(pdata.get("weight_kg", 1.0))
	return 1.0

func trigger_bite(fish_node: Node) -> void:
	if fish_hooked:
		return

	var fish_kg: float = _get_fish_weight(fish_node)
	var line_max: float = GameManager.get_active_line_max_kg() if GameManager.has_method("get_active_line_max_kg") else 999.0
	var hook_max: float = GameManager.get_active_hook_max_kg() if GameManager.has_method("get_active_hook_max_kg") else 999.0
	var hook_min: float = GameManager.get_active_hook_min_kg() if GameManager.has_method("get_active_hook_min_kg") else 0.0

	var line_broke: bool = fish_kg > line_max
	var small_hook_broke: bool = fish_kg > hook_max
	var big_hook_slip: bool = (not small_hook_broke) and hook_min > 0.0 and fish_kg < hook_min

	if line_broke or small_hook_broke:
		fish_hooked = true

		if line_broke and GameManager.has_method("shorten_active_line"):
			var cut_res: Dictionary = GameManager.shorten_active_line(10)
			if bool(cut_res.get("removed", false)):
				print("Struna se skroz potrošila (0 m) i nestala iz inventara.")

		if small_hook_broke and GameManager.has_method("consume_hooks_for_catch"):
			GameManager.consume_hooks_for_catch(fish_kg)

		var msg_fail: String = ""
		if line_broke and small_hook_broke:
			msg_fail = "Riba je spala sa udice i pokidala strunu"
		elif line_broke:
			msg_fail = "Riba je pokidala strunu"
		else:
			msg_fail = "Riba je spala sa male udice"

		print(msg_fail)
		if GameManager.has_method("notify"):
			GameManager.notify(msg_fail, 6.5)

		var player = get_tree().get_first_node_in_group("player")
		if player and player.has_method("pull_rod"):
			player.pull_rod()
		return

	if big_hook_slip:
		fish_hooked = true
		var msg_big: String = "Riba je spala sa velike udice"
		print(msg_big)
		if GameManager.has_method("notify"):
			GameManager.notify(msg_big, 6.5)

		var player_big = get_tree().get_first_node_in_group("player")
		if player_big and player_big.has_method("pull_rod"):
			player_big.pull_rod()
		return

	fish_hooked = true
	print("Riba je udarila u mamac i zakačena je!")
	_attach_fish_deferred.call_deferred(fish_node)

func _attach_fish_deferred(fish_node: Node) -> void:
	if not is_instance_valid(fish_node):
		return
		
	if fish_node.has_method("set_physics_process"):
		fish_node.set_physics_process(false)
		
	for child in fish_node.find_children("*", "CollisionShape2D"):
		child.disabled = true
		
	var saved_scale = fish_node.scale
	
	if fish_node.get_parent():
		fish_node.get_parent().remove_child(fish_node)
	
	hook_and_bait.add_child(fish_node)
	fish_node.global_position = hook_and_bait.global_position + Vector2(0, 10)
	fish_node.scale = saved_scale
	
	var player = get_tree().get_first_node_in_group("player")
	if player and player.has_method("start_fishing_minigame"):
		player.start_fishing_minigame(fish_node)

func pull_float_towards_player(delta: float) -> void:
	global_position.x += 40.0 * delta

func _resolve_bait_animation(bait_id: String) -> String:
	var clean_id: String = bait_id.strip_edges().to_lower()
	if clean_id == "":
		return ""
	if BAIT_ANIMATIONS.has(clean_id):
		return BAIT_ANIMATIONS[clean_id]
	if "boila" in clean_id:
		return "boilaHook"
	if "sir" in clean_id:
		return "sirHook"
	return ""

func refresh_bait_visual() -> void:
	if not worm_sprite:
		return

	var active_bait: String = ""
	if "GameManager" in get_tree().root or Engine.has_singleton("GameManager") or GameManager != null:
		if GameManager.has_method("get_active_bait"):
			active_bait = GameManager.get_active_bait()

	var anim_name: String = _resolve_bait_animation(active_bait)
	if anim_name != "" and worm_sprite.sprite_frames and worm_sprite.sprite_frames.has_animation(anim_name):
		worm_sprite.visible = true
		if worm_sprite.animation != anim_name:
			worm_sprite.animation = anim_name
		worm_sprite.play(anim_name)
	else:
		worm_sprite.visible = false
		worm_sprite.stop()
