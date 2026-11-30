extends Node2D

@onready var underwater_line: Line2D = $UnderwaterLine
@onready var hook_and_bait: Area2D = $HookAndBait
@onready var worm_sprite: AnimatedSprite2D = $HookAndBait/AnimatedSprite2D

const BAIT_ANIMATIONS := {
	"glista": "hookWorm",
	"kukuruz": "kukuruzhook",
	"sir": "sir",
	"ribica": "ribica"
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

func trigger_bite(fish_node: Node) -> void:
	if fish_hooked:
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

func refresh_bait_visual() -> void:
	var active_bait: String = GameManager.get_active_bait()
	var anim_name: String = BAIT_ANIMATIONS.get(active_bait, "")

	if anim_name != "" and worm_sprite and worm_sprite.sprite_frames and worm_sprite.sprite_frames.has_animation(anim_name):
		worm_sprite.visible = true
		worm_sprite.animation = anim_name
		worm_sprite.play(anim_name)
