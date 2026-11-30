extends CharacterBody2D

@export var fish_type: String = "saran" # "saran" ili "bandar"
@export var allowed_baits: Array[String] = ["kukuruz"]

var fish_name: String = "Šaran"
var weight_kg: float = 5.0
var reward_gold: int = 35
var reward_xp: int = 50
var reward_meat: int = 3

var speed: float = 20.0
var direction: int = 1
var time_passed: float = 0.0
var vertical_speed: float = 2.0

var change_dir_timer: float = 0.0
var next_dir_change: float = 3.0

@onready var animated_sprite: AnimatedSprite2D = $Swim

func _ready() -> void:
	add_to_group("fish")
	apply_fish_species(fish_type)

	speed = randf_range(20.0, 45.0)
	vertical_speed = randf_range(1.0, 2.5)

	direction = 1 if randf() > 0.5 else -1
	next_dir_change = randf_range(3.0, 6.0)

func apply_fish_species(species: String) -> void:
	fish_type = species.to_lower()
	if fish_type == "bandar":
		fish_name = "Bandar"
		allowed_baits = ["glista"]
		if animated_sprite and animated_sprite.sprite_frames and animated_sprite.sprite_frames.has_animation("BandarAnimated"):
			animated_sprite.play("BandarAnimated")
	else:
		fish_type = "saran"
		fish_name = "Šaran"
		allowed_baits = ["kukuruz"]
		if animated_sprite and animated_sprite.sprite_frames and animated_sprite.sprite_frames.has_animation("SaranAnimated"):
			animated_sprite.play("SaranAnimated")

	_roll_weight_and_rewards()

func _roll_weight_and_rewards() -> void:
	if fish_type == "bandar":
		# Bandar: 0.25 kg do 2.50 kg
		weight_kg = snappedf(randf_range(0.25, 2.50), 0.01)
		var t_bandar: float = clampf((weight_kg - 0.25) / (2.50 - 0.25), 0.0, 1.0)
		var bandar_scale: float = lerpf(0.45, 0.72, t_bandar)
		scale = Vector2(bandar_scale, bandar_scale)

		reward_gold = maxi(4, int(round(4.0 + weight_kg * 10.0)))
		reward_xp = maxi(8, int(round(8.0 + weight_kg * 16.0)))
		reward_meat = 1 if weight_kg < 1.3 else 2
	else:
		# Šaran: 1.00 kg do 15.00 kg
		weight_kg = snappedf(randf_range(1.00, 15.00), 0.01)
		var t_saran: float = clampf((weight_kg - 1.00) / (15.00 - 1.00), 0.0, 1.0)
		var saran_scale: float = lerpf(0.18, 0.34, t_saran)
		scale = Vector2(saran_scale, saran_scale)

		# Smanjene nagrade po kg da ekonomija bude sporija i balansirana
		reward_gold = maxi(10, int(round(8.0 + weight_kg * 7.5)))
		reward_xp = maxi(15, int(round(12.0 + weight_kg * 11.0)))
		reward_meat = maxi(1, int(round(weight_kg * 0.8)))

func can_bite_current_bait() -> bool:
	var active_bait: String = GameManager.get_active_bait()
	if active_bait == "":
		return false
	return active_bait in allowed_baits

func get_catch_data() -> Dictionary:
	return {
		"type": fish_type,
		"name": fish_name,
		"weight_kg": weight_kg,
		"gold": reward_gold,
		"xp": reward_xp,
		"meat": reward_meat
	}

func _physics_process(delta: float) -> void:
	time_passed += delta * vertical_speed
	change_dir_timer += delta

	if change_dir_timer >= next_dir_change:
		change_dir_timer = 0.0
		next_dir_change = randf_range(3.0, 6.0)

		if randf() > 0.4:
			direction *= -1

	velocity.x = direction * speed
	velocity.y = sin(time_passed) * 6.0

	if velocity.x > 0:
		animated_sprite.flip_h = true
	elif velocity.x < 0:
		animated_sprite.flip_h = false

	move_and_slide()

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()
