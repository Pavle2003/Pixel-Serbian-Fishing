extends CharacterBody2D

@export var fish_type: String = "saran" # "saran", "bandar" ili "deverika"
@export var allowed_baits: Array[String] = ["kukuruz", "glista", "crvic", "sir", "boila"]

const BAIT_CHANCES_BY_SPECIES := {
	"saran": {
		"kukuruz": 70.0,
		"glista": 10.0,
		"boila": 90.0,
		"boila_kikiriki": 90.0,
		"boila_jagoda": 90.0,
		"crvic": 20.0,
		"sir": 5.0
	},
	"bandar": {
		"glista": 90.0,
		"kukuruz": 90.0,
		"crvic": 90.0,
		"sir": 10.0
	},
	"deverika": {
		"crvic": 95.0,
		"glista": 80.0,
		"sir": 30.0,
		"boila": 30.0,
		"boila_kikiriki": 30.0,
		"boila_jagoda": 30.0
	}
}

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

# Da riba ne radi provere svaki frame dok prolazi pored mamca
var _bite_roll_cooldown: float = 0.0
const BITE_ROLL_INTERVAL: float = 0.75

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
		allowed_baits = ["glista", "kukuruz", "crvic", "sir"]
		if animated_sprite and animated_sprite.sprite_frames and animated_sprite.sprite_frames.has_animation("BandarAnimated"):
			animated_sprite.play("BandarAnimated")
	elif fish_type == "deverika":
		fish_name = "Deverika"
		allowed_baits = ["crvic", "glista", "sir", "boila", "boila_kikiriki", "boila_jagoda"]
		if animated_sprite and animated_sprite.sprite_frames and animated_sprite.sprite_frames.has_animation("DeverikaAnimated"):
			animated_sprite.play("DeverikaAnimated")
	else:
		fish_type = "saran"
		fish_name = "Šaran"
		allowed_baits = ["kukuruz", "glista", "boila", "boila_kikiriki", "boila_jagoda", "crvic", "sir"]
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
	elif fish_type == "deverika":
		# Deverika: 0.50 kg do 5.00 kg (srazmerno veličini i kilaži)
		weight_kg = snappedf(randf_range(0.50, 5.00), 0.01)
		var t_deverika: float = clampf((weight_kg - 0.50) / (5.00 - 0.50), 0.0, 1.0)
		var deverika_scale: float = lerpf(0.75, 1.35, t_deverika)
		scale = Vector2(deverika_scale, deverika_scale)

		reward_gold = maxi(6, int(round(5.0 + weight_kg * 9.0)))
		reward_xp = maxi(10, int(round(10.0 + weight_kg * 14.0)))
		reward_meat = maxi(1, int(round(weight_kg * 0.7)))
	else:
		# Šaran: 1.00 kg do 15.00 kg
		weight_kg = snappedf(randf_range(1.00, 15.00), 0.01)
		var t_saran: float = clampf((weight_kg - 1.00) / (15.00 - 1.00), 0.0, 1.0)
		var saran_scale: float = lerpf(0.18, 0.34, t_saran)
		scale = Vector2(saran_scale, saran_scale)

		reward_gold = maxi(10, int(round(8.0 + weight_kg * 7.5)))
		reward_xp = maxi(15, int(round(12.0 + weight_kg * 11.0)))
		reward_meat = maxi(1, int(round(weight_kg * 0.8)))

func get_bait_chance(bait_id: String) -> float:
	var clean_bait: String = bait_id.strip_edges().to_lower()
	if clean_bait == "":
		return 0.0

	var species_map: Dictionary = BAIT_CHANCES_BY_SPECIES.get(fish_type, {})
	if species_map.has(clean_bait):
		return float(species_map[clean_bait])

	# Ako koristiš bilo koju boilu (npr. "boila_nesto"), mapiraj je na "boila" ako postoji
	if "boila" in clean_bait and species_map.has("boila"):
		return float(species_map["boila"])

	return 0.0

func can_bite_current_bait() -> bool:
	var active_bait: String = GameManager.get_active_bait()
	if active_bait == "":
		return false

	if _bite_roll_cooldown > 0.0:
		return false

	var chance: float = get_bait_chance(active_bait)
	if chance <= 0.0:
		return false

	_bite_roll_cooldown = BITE_ROLL_INTERVAL
	var rolled: float = randf() * 100.0
	var success: bool = rolled <= chance
	print("[%s] Mamac '%s' -> šansa %.0f%%, kocka %.1f -> %s" % [
		fish_name, active_bait, chance, rolled, "ZAGRIZ!" if success else "prošao"
	])
	return success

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
	if _bite_roll_cooldown > 0.0:
		_bite_roll_cooldown = maxf(0.0, _bite_roll_cooldown - delta)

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

	if is_on_wall():
		direction *= -1
		change_dir_timer = 0.0

	var water_surface_y: float = 252.0
	if global_position.y < water_surface_y:
		global_position.y = water_surface_y
		if velocity.y < 0.0:
			velocity.y = 0.0
		time_passed += delta * 2.0

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()
