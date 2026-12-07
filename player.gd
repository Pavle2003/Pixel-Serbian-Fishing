extends CharacterBody2D

const SPEED = 50.0
const GRAVITY = 900.0

# X koordinata obale / ivice gde riba stiže kod igrača (podesi u Inspector-u po potrebi)
@export var shore_x: float = 280.0
@export var catch_popup_ui: Control

@onready var shop_ui: Control = get_node("../CanvasLayer/ShopUI")
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var fishing_line: Line2D = $FishingLine 
@onready var rod_tip: Marker2D = $AnimatedSprite2D/RodTip 
@onready var depth_label: Label = get_node_or_null("../CanvasLayer/DepthUI/DepthLabel") 

# UI elementi za mini-igru pecanja
@onready var fishing_minigame_ui: Control = get_node_or_null("../CanvasLayer/FishingMinigameUI")
@onready var bar_background: ColorRect = get_node_or_null("../CanvasLayer/FishingMinigameUI/BarBackground")
@onready var cursor_line: ColorRect = get_node_or_null("../CanvasLayer/FishingMinigameUI/BarBackground/CursorLine")

var target_depth: float = 1.0 
var in_shop_area = false
var is_fishing: bool = false
var current_float = null

# Varijable za mini-igru i borbu sa ribom
var minigame_active: bool = false
var cursor_position: float = 50.0
var cursor_dir: float = 1.0       
var cursor_speed: float = 65.0    

var catch_progress: float = 0.0
var active_fish = null            
var float_start_x: float = 0.0
var float_target_x: float = 0.0   

var active_fish_weight: float = 1.0
var _line_stress_timer: float = 0.0
var last_fishing_status: String = ""

const FLOAT_SCENE = preload("res://float.tscn")

func _ready() -> void:
	fishing_line.visible = false
	add_to_group("player") 
	
	if fishing_minigame_ui:
		fishing_minigame_ui.visible = false
		
	update_depth_display()

@onready var ranac_button: TextureButton = get_node_or_null("../CanvasLayer/RanacButton")
var pulsing_time: float = 0.0

func _physics_process(delta: float) -> void:
	if GameManager.cuvarka.size() >= GameManager.maksimalni_kapacitet:
		pulsing_time += delta * 6.0
		var scale_factor = 1.0 + sin(pulsing_time) * 0.15
		if ranac_button:
			ranac_button.scale = Vector2(scale_factor, scale_factor)
			ranac_button.pivot_offset = ranac_button.size / 2
	else:
		if ranac_button:
			ranac_button.scale = Vector2(1, 1)

	if is_fishing:
		velocity.x = 0
		velocity.y = 0
		
		if current_float and is_instance_valid(current_float):
			fishing_line.clear_points()
			fishing_line.add_point(fishing_line.to_local(rod_tip.global_position))
			fishing_line.add_point(fishing_line.to_local(current_float.global_position))
			
		return

	if not is_on_floor():
		velocity.y += GRAVITY * delta

	var direction := Input.get_axis("ui_left", "ui_right")
	
	if direction:
		velocity.x = direction * SPEED
		animated_sprite.flip_h = direction > 0
		animated_sprite.play("walk")
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		animated_sprite.play("idle")

	move_and_slide()

func _on_shop_area_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		in_shop_area = true
		print("Usao si u shop! Pritisni E.")

func _on_shop_area_body_exited(body: Node2D) -> void:
	if body.name == "Player":
		in_shop_area = false
		print("Izasao si iz shopa.")

func _input(event: InputEvent) -> void:
	if minigame_active and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if cursor_position >= 20.0 and cursor_position <= 80.0:
			catch_progress += 9.0
		else:
			catch_progress -= 10.0

		catch_progress = clamp(catch_progress, 0.0, 100.0)
		return

	if in_shop_area and event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_E:
			shop_ui.visible = !shop_ui.visible
			print("Shop je uspesno otvoren!")

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if minigame_active:
			return
			
		if not is_fishing:
			print("Trenutna X pozicija igrača je: ", global_position.x)
			
			if global_position.x >= -120.0 and global_position.x <= -70.0:
				cast_rod(event.position)
			else:
				print("Moraš da priđeš bliže obali!")
		else:
			pull_rod()

func cast_rod(click_pos: Vector2) -> void:
	if GameManager.cuvarka.size() >= GameManager.maksimalni_kapacitet:
		print("Čuvarka je puna! Ne možeš više da pecaš dok je ne isprazniš.")
		return

	if GameManager.has_method("has_active_bait") and not GameManager.has_active_bait():
		print("Nemaš opremljen mamac! Otvori inventar i opremi mamac pre zabacivanja.")
		return
	
	var min_x = 10.0
	var max_x = 270.0
	var min_y = 250.0
	var max_y = 260.0
	
	if click_pos.x >= min_x and click_pos.x <= max_x and click_pos.y >= min_y and click_pos.y <= max_y:
		is_fishing = true
		animated_sprite.play("cast")
		print("Igrač je zamahnuo štapom...")
		
		await get_tree().create_timer(0.9).timeout
		
		if not is_fishing:
			return
		
		current_float = FLOAT_SCENE.instantiate()
		current_float.global_position = click_pos
		current_float.target_depth = target_depth
		get_tree().current_scene.add_child(current_float)
		
		fishing_line.visible = true
		print("Plovak je zabačen na površinu vode nakon animacije: ", click_pos)
	else:
		print("Ciljaj samo površinu vode!")

func pull_rod() -> void:
	minigame_active = false
	if fishing_minigame_ui:
		fishing_minigame_ui.visible = false
		
	is_fishing = false
	
	if active_fish and is_instance_valid(active_fish):
		active_fish.queue_free()
		active_fish = null
		
	if current_float and is_instance_valid(current_float):
		current_float.queue_free()
		current_float = null
	
	fishing_line.visible = false
	animated_sprite.play("idle")
	print("Štap je vraćen.")

# --- UPRAVLJANJE DUBINOM ---
func increase_depth() -> void:
	target_depth = min(5.0, target_depth + 1.0)
	update_depth_display()

func decrease_depth() -> void:
	target_depth = max(1.0, target_depth - 1.0)
	update_depth_display()

func update_depth_display() -> void:
	if depth_label:
		depth_label.text = "Dubina: " + str(int(target_depth)) + "m"
	
	if current_float and current_float.has_method("update_depth"):
		current_float.update_depth(target_depth)

# --- LOGIKA MINI-IGRE ---
func start_fishing_minigame(fish_node = null) -> void:
	minigame_active = true
	cursor_position = 50.0
	cursor_dir = 1.0
	catch_progress = 15.0
	active_fish = fish_node
	active_fish_weight = 1.0
	_line_stress_timer = 0.0
	last_fishing_status = ""

	if current_float and is_instance_valid(current_float):
		float_start_x = current_float.global_position.x
		float_target_x = maxf(float_start_x + 20.0, shore_x)

	if active_fish and is_instance_valid(active_fish):
		if active_fish.has_method("get_catch_data"):
			var cdata: Dictionary = active_fish.get_catch_data()
			active_fish_weight = float(cdata.get("weight_kg", 1.0))
		elif "weight_kg" in active_fish:
			active_fish_weight = float(active_fish.weight_kg)

		var req_hooks: int = 1
		if GameManager.has_method("get_required_hooks_for_weight"):
			req_hooks = GameManager.get_required_hooks_for_weight(active_fish_weight)

		var hook_max: float = GameManager.get_active_hook_max_kg() if GameManager.has_method("get_active_hook_max_kg") else 99.0
		if active_fish_weight > hook_max * 1.6:
			print("Upozorenje: Riba (%.2f kg) je preteška za trenutnu udicu (max %.1f kg)!" % [active_fish_weight, hook_max])

		var weight_factor: float = clampf(active_fish_weight / 15.0, 0.0, 1.0)
		cursor_speed = lerpf(42.0, 105.0, weight_factor)
	else:
		cursor_speed = 60.0

	if fishing_minigame_ui:
		fishing_minigame_ui.visible = true
	print("Borba je počela! Riba: %.2f kg | Potrebno udica: %d" % [
		active_fish_weight,
		GameManager.get_required_hooks_for_weight(active_fish_weight) if GameManager.has_method("get_required_hooks_for_weight") else 1
	])

func _process(delta: float) -> void:
	if minigame_active:
		# 1. Glatko kretanje plave crtice levo-desno
		cursor_position += cursor_dir * cursor_speed * delta
		
		# Provera opterećenja strune i udice tokom borbe
		var line_max: float = GameManager.get_active_line_max_kg() if GameManager.has_method("get_active_line_max_kg") else 999.0
		var rod_max: float = GameManager.get_active_rod_max_kg() if GameManager.has_method("get_active_rod_max_kg") else 999.0
		var effective_line_limit: float = line_max + (rod_max - 5.0) * 0.25
		
		if cursor_position <= 0.0:
			cursor_position = 0.0
			cursor_dir = 1.0
		elif cursor_position >= 100.0:
			cursor_position = 100.0
			cursor_dir = -1.0
		
		if bar_background and cursor_line:
			var max_x = bar_background.size.x - cursor_line.size.x
			cursor_line.position.x = (cursor_position / 100.0) * max_x
		
		# 2. Riba vuče nazad ako ne klikćeš
		catch_progress -= 7.5 * delta
		
		# 3. Kretanje plovka od mesta zagriza do obale (float_target_x)
		var reached_shore: bool = false
		if current_float and is_instance_valid(current_float):
			var progress_ratio = clampf(catch_progress / 100.0, 0.0, 1.0)
			var new_x = clampf(lerp(float_start_x, float_target_x, progress_ratio), float_start_x, float_target_x)
			current_float.global_position.x = new_x
			
			if current_float.has_method("update_depth"):
				var current_visual_depth = lerp(target_depth, 0.2, progress_ratio)
				current_float.update_depth(current_visual_depth)

			reached_shore = current_float.global_position.x >= float_target_x - 3.0

		# Vizuelno praćakanje ribe na udici
		if active_fish and is_instance_valid(active_fish):
			var wiggle = sin(Time.get_ticks_msec() * 0.03) * 2.5
			active_fish.position = Vector2(0, maxf(6.0, 10.0 + wiggle))

		# 4. Uspeh čim stigne do obale (ili 100%), a neuspeh ako se pusti skroz nazad do 0%
		if reached_shore or catch_progress >= 100.0:
			succeed_fishing()
		elif catch_progress <= 0.0:
			catch_progress = 0.0
			fail_fishing()

func succeed_fishing() -> void:
	minigame_active = false
	if fishing_minigame_ui:
		fishing_minigame_ui.visible = false

	var caught_fish = active_fish
	active_fish = null

	if catch_popup_ui and catch_popup_ui.has_method("prikazi_ulov"):
		catch_popup_ui.prikazi_ulov(caught_fish)

	if caught_fish and is_instance_valid(caught_fish):
		caught_fish.queue_free()

func fail_fishing() -> void:
	minigame_active = false
	if fishing_minigame_ui:
		fishing_minigame_ui.visible = false
		
	if active_fish and is_instance_valid(active_fish):
		active_fish.queue_free()
		active_fish = null
		
	print("Šteta, riba se otela i pobegla!")
	pull_rod()

func show_catch_popup() -> void:
	if catch_popup_ui and catch_popup_ui.has_method("prikazi_ulov"):
		catch_popup_ui.prikazi_ulov(active_fish)
	else:
		print("GREŠKA: CatchPopupUI nije povezan ili nema funkciju prikazi_ulov!")
