extends Control

const W: int = 384
const H: int = 216

const FX: int = 14
const FY: int = 58
const FW: int = 356
const FH: int = 148
const IX: int = FX + 6
const IY: int = FY + 6
const IW: int = FW - 12
const IH: int = FH - 12

const NAMES := ["MAMCI", "UDICE", "STRUNE", "ŠTAPOVI", "RIBARNICA"]

const TAB_TO_CATALOG_CAT := {
	0: "mamac",
	1: "udice",
	2: "struna",
	3: "stap"
}

const SPEC := [
	{"t": "MAMCI", "w": 46, "v": 0, "ang": -4.5, "fish": false},
	{"t": "UDICE", "w": 46, "v": 1, "ang": 3.5, "fish": false},
	{"t": "STRUNE", "w": 54, "v": 2, "ang": 0.8, "fish": false},
	{"t": "ŠTAPOVI", "w": 60, "v": 3, "ang": -3.0, "fish": false},
	{"t": "RIBARNICA", "w": 84, "v": 0, "ang": 2.5, "fish": true}
]

const SP := [
	[[198,152,94],[178,130,74],[152,106,60],[120,80,44]],
	[[220,178,108],[200,156,88],[176,132,70],[146,104,52]],
	[[112,76,46],[94,62,36],[76,48,28],[58,36,20]],
	[[152,128,102],[134,110,84],[114,90,66],[90,68,48]]
]

const FONT_5X7 := {
	"M": ["10001","11011","10101","10101","10001","10001","10001"],
	"A": ["01110","10001","10001","11111","10001","10001","10001"],
	"C": ["01110","10001","10000","10000","10000","10001","01110"],
	"I": ["01110","00100","00100","00100","00100","00100","01110"],
	"U": ["10001","10001","10001","10001","10001","10001","01110"],
	"D": ["11110","10001","10001","10001","10001","10001","11110"],
	"E": ["11111","10000","10000","11110","10000","10000","11111"],
	"S": ["01111","10000","10000","01110","00001","00001","11110"],
	"T": ["11111","00100","00100","00100","00100","00100","00100"],
	"R": ["11110","10001","10001","11110","10100","10010","10001"],
	"N": ["10001","11001","10101","10101","10011","10001","10001"],
	"P": ["11110","10001","10001","11110","10000","10000","10000"],
	"O": ["01110","10001","10001","10001","10001","10001","01110"],
	"V": ["10001","10001","10001","10001","10001","01010","00100"],
	"B": ["11110","10001","10001","11110","10001","10001","11110"],
	"Š": ["01010","00100","01111","10000","10000","01110","00001","00001","11110"],
	" ": ["00000","00000","00000","00000","00000","00000","00000"]
}

const SLOT_W: int = 72
const SLOT_H: int = 50
const SLOT_GAP_X: int = 13
const SLOT_GAP_Y: int = 8
const SLOT_COLS: int = 4
const SLOT_START_X: int = 28
const SLOT_START_Y: int = 88
const SCROLL_STEP: float = 58.0

var _bg_img: Image
var _bg_tex: ImageTexture
var _canvas_img: Image
var _canvas_tex: ImageTexture
var _sign_sprites: Array = []
var _swing: Array = []
var _loaded_tex_cache: Dictionary = {}

var _tab: int = 0
var _sel_item: int = -1
var _hover_sign: int = -1
var _hover_slot: int = -1
var _time_sec: float = 0.0
var _buy_feedback_timer: float = 0.0
var _buy_feedback_text: String = ""
var _scroll_offset: float = 0.0

var _board_rect: Rect2 = Rect2(0, 0, W, H)
var _board_tex_rect: TextureRect
var _name_lbl: Label
var _desc_lbl: Label
var _price_lbl: Label
var _buy_btn: Button
var _sell_all_btn: Button
var _close_btn: Button

func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_preset(Control.PRESET_FULL_RECT)
	offset_left = 0
	offset_top = 0
	offset_right = 0
	offset_bottom = 0
	_init_swing()
	_build_background()
	_build_sign_sprites()
	_canvas_img = Image.create(W, H, false, Image.FORMAT_RGBA8)
	_canvas_tex = ImageTexture.create_from_image(_canvas_img)
	_build_ui_overlay()
	_sync_info_bar()

func _load_tex(path: String) -> Texture2D:
	if path == "":
		return null
	if _loaded_tex_cache.has(path):
		return _loaded_tex_cache[path]
	if ResourceLoader.exists(path):
		var res := ResourceLoader.load(path)
		if res is Texture2D:
			_loaded_tex_cache[path] = res
			return res
	_loaded_tex_cache[path] = null
	return null

func _init_swing() -> void:
	_swing.clear()
	for i in range(SPEC.size()):
		_swing.append({"a": 0.0, "t": 0.0})

func _build_items_from_catalog(tab_idx: int) -> Array:
	var cat: String = TAB_TO_CATALOG_CAT.get(tab_idx, "")
	if cat == "" or not ("ITEMS_CATALOG" in GameManager):
		return []

	var cat_dict: Dictionary = GameManager.ITEMS_CATALOG.get(cat, {})
	var result: Array = []

	for item_id in cat_dict.keys():
		var data: Dictionary = cat_dict[item_id]
		var item_name: String = str(data.get("name", item_id))
		var item_desc: String = str(data.get("desc", ""))
		var item_price: int = int(data.get("price", 0))
		var item_icon: String = str(data.get("icon", ""))
		var req_lv: int = int(data.get("req_level", 1))
		result.append([item_name, item_desc, item_price, req_lv, item_icon, cat, str(item_id)])

	return result

func _get_fish_sell_price(entry: Dictionary) -> int:
	if entry.has("zlato") and int(entry["zlato"]) > 0:
		return int(entry["zlato"])
	var w_kg: float = float(entry.get("tezina", 1.0))
	return maxi(1, int(round(w_kg * 15.0)))

func _get_current_tab_items() -> Array:
	if _tab == 4:
		var list: Array = []
		if "cuvarka" in GameManager and GameManager.cuvarka is Array:
			for idx in range(GameManager.cuvarka.size()):
				var raw = GameManager.cuvarka[idx]
				if raw is Dictionary:
					var f_name: String = str(raw.get("naziv", "Riba"))
					var f_weight: float = float(raw.get("tezina", 0.0))
					var f_price: int = _get_fish_sell_price(raw)
					var f_desc: String = "Težina: %.2f kg (u čuvarki)" % f_weight
					var f_tex: Texture2D = raw.get("tekstura", null) if raw.get("tekstura", null) is Texture2D else null
					list.append([f_name, f_desc, f_price, "fish_tex", f_tex, "", "", idx])
		return list
	return _build_items_from_catalog(_tab)

func _clamp_scroll(item_count: int) -> void:
	var total_rows: int = ceili(float(item_count) / float(SLOT_COLS))
	var row_h: float = float(SLOT_H + SLOT_GAP_Y)
	var max_scroll: float = maxf(0.0, float(maxi(0, total_rows - 2)) * row_h)
	_scroll_offset = clampf(_scroll_offset, 0.0, max_scroll)

func _slot_rect(index: int) -> Rect2:
	var r: int = index / SLOT_COLS
	var c: int = index % SLOT_COLS
	var x: float = float(SLOT_START_X + c * (SLOT_W + SLOT_GAP_X))
	var y: float = float(SLOT_START_Y + r * (SLOT_H + SLOT_GAP_Y)) - _scroll_offset
	return Rect2(x, y, float(SLOT_W), float(SLOT_H))

func _build_ui_overlay() -> void:
	z_index = 50

	for child in get_children():
		if child is CanvasItem:
			child.visible = false

	var bg_dim := ColorRect.new()
	bg_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg_dim.color = Color(0.05, 0.03, 0.02, 0.98)
	bg_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	bg_dim.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(bg_dim)

	var root_vbox := VBoxContainer.new()
	root_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	root_vbox.offset_left = 8
	root_vbox.offset_top = 6
	root_vbox.offset_right = -8
	root_vbox.offset_bottom = -6
	root_vbox.add_theme_constant_override("separation", 6)
	root_vbox.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(root_vbox)

	_close_btn = null

	_board_tex_rect = TextureRect.new()
	_board_tex_rect.name = "ShopBoard"
	_board_tex_rect.texture = _canvas_tex
	_board_tex_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_board_tex_rect.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_board_tex_rect.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_board_tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_board_tex_rect.stretch_mode = TextureRect.STRETCH_SCALE
	_board_tex_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	_board_tex_rect.gui_input.connect(_on_board_gui_input)
	_board_tex_rect.mouse_exited.connect(func():
		_hover_sign = -1
		_hover_slot = -1
	)
	root_vbox.add_child(_board_tex_rect)

	var cap_panel := PanelContainer.new()
	cap_panel.custom_minimum_size = Vector2(0, 44)
	var cap_sb := StyleBoxFlat.new()
	cap_sb.bg_color = Color("2a1a0e")
	cap_sb.border_color = Color("7b5233")
	cap_sb.set_border_width_all(2)
	cap_sb.set_corner_radius_all(6)
	cap_sb.content_margin_left = 10
	cap_sb.content_margin_right = 10
	cap_sb.content_margin_top = 6
	cap_sb.content_margin_bottom = 6
	cap_panel.add_theme_stylebox_override("panel", cap_sb)
	root_vbox.add_child(cap_panel)

	var cap_hbox := HBoxContainer.new()
	cap_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	cap_hbox.add_theme_constant_override("separation", 12)
	cap_panel.add_child(cap_hbox)

	_name_lbl = Label.new()
	_name_lbl.add_theme_color_override("font_color", Color("f6cf64"))
	_name_lbl.add_theme_font_size_override("font_size", 13)
	cap_hbox.add_child(_name_lbl)

	_desc_lbl = Label.new()
	_desc_lbl.add_theme_color_override("font_color", Color("d6c7a4"))
	_desc_lbl.add_theme_font_size_override("font_size", 12)
	_desc_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cap_hbox.add_child(_desc_lbl)

	_price_lbl = Label.new()
	_price_lbl.add_theme_color_override("font_color", Color("f4ecd6"))
	_price_lbl.add_theme_font_size_override("font_size", 12)
	cap_hbox.add_child(_price_lbl)

	_buy_btn = Button.new()
	_buy_btn.text = "Kupi"
	_buy_btn.add_theme_font_size_override("font_size", 12)
	_buy_btn.pressed.connect(_on_buy_pressed)
	cap_hbox.add_child(_buy_btn)

	_sell_all_btn = Button.new()
	_sell_all_btn.text = "Prodaj sve"
	_sell_all_btn.visible = false
	_sell_all_btn.add_theme_font_size_override("font_size", 12)
	_sell_all_btn.pressed.connect(_on_sell_all_pressed)
	cap_hbox.add_child(_sell_all_btn)

	await get_tree().process_frame
	_update_board_rect()
	_board_tex_rect.resized.connect(_update_board_rect)
	resized.connect(_update_board_rect)

func _update_board_rect() -> void:
	if not _board_tex_rect:
		return
	var r: Rect2 = _board_tex_rect.get_rect()
	var aspect_target: float = float(W) / float(H)
	var aspect_box: float = r.size.x / maxf(1.0, r.size.y)
	var draw_size: Vector2 = r.size
	if aspect_box > aspect_target:
		draw_size.x = r.size.y * aspect_target
	else:
		draw_size.y = r.size.x / aspect_target
	var offset: Vector2 = (r.size - draw_size) * 0.5
	_board_rect = Rect2(offset, draw_size)

func open_shop() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	offset_left = 0
	offset_top = 0
	offset_right = 0
	offset_bottom = 0
	visible = true
	get_tree().paused = true
	_update_board_rect()
	_sel_item = -1
	_hover_sign = -1
	_hover_slot = -1
	_scroll_offset = 0.0
	_buy_feedback_timer = 0.0
	_buy_feedback_text = ""
	for i in range(_swing.size()):
		_swing[i]["t"] = _time_sec
	_sync_info_bar()
	_render_shop_frame()

func close_shop() -> void:
	visible = false
	get_tree().paused = false

func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			close_shop()
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_RIGHT:
			_set_tab((_tab + 1) % 5, true)
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_LEFT:
			_set_tab((_tab + 4) % 5, true)
			get_viewport().set_input_as_handled()

func _screen_to_virtual(local_pos: Vector2) -> Vector2:
	if _board_rect.size.x <= 0.0 or _board_rect.size.y <= 0.0:
		return Vector2(-1, -1)
	var nx: float = (local_pos.x - _board_rect.position.x) / _board_rect.size.x * float(W)
	var ny: float = (local_pos.y - _board_rect.position.y) / _board_rect.size.y * float(H)
	return Vector2(nx, ny)

func _on_board_gui_input(event: InputEvent) -> void:
	var cat_items: Array = _get_current_tab_items()
	_clamp_scroll(cat_items.size())

	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_scroll_offset += SCROLL_STEP
			_clamp_scroll(cat_items.size())
			_render_shop_frame()
			return
		elif event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_scroll_offset -= SCROLL_STEP
			_clamp_scroll(cat_items.size())
			_render_shop_frame()
			return

	if event is InputEventMouseMotion:
		var vpos: Vector2 = _screen_to_virtual(event.position)
		_hover_sign = _hit_sign(vpos.x, vpos.y)
		var k: int = _hit_slot(vpos.x, vpos.y, cat_items.size())
		_hover_slot = k if (k >= 0 and k < cat_items.size()) else -1
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var vpos: Vector2 = _screen_to_virtual(event.position)
		var s_idx: int = _hit_sign(vpos.x, vpos.y)
		if s_idx >= 0:
			_set_tab(s_idx, true)
			return
		var k: int = _hit_slot(vpos.x, vpos.y, cat_items.size())
		if k >= 0 and k < cat_items.size():
			_sel_item = k
			_buy_feedback_timer = 0.0
			_sync_info_bar()

func _set_tab(i: int, trigger_swing: bool) -> void:
	if i == _tab and not trigger_swing:
		return
	_tab = i
	_sel_item = -1
	_scroll_offset = 0.0
	_buy_feedback_timer = 0.0
	if trigger_swing:
		_swing[i] = {"a": 5.0, "t": _time_sec}
		if i > 0:
			_swing[i - 1] = {"a": 1.6, "t": _time_sec}
		if i < 4:
			_swing[i + 1] = {"a": 1.6, "t": _time_sec}
	_sync_info_bar()

func _ang_of(i: int) -> float:
	var s: Dictionary = _swing[i]
	var dt: float = maxf(0.0, _time_sec - float(s["t"]))
	var base_deg: float = float(SPEC[i]["ang"])
	var amp_deg: float = float(s["a"])
	return deg_to_rad(base_deg + amp_deg * exp(-dt * 2.2) * cos(dt * 10.0))

func _y_off(i: int) -> float:
	if i == _tab:
		return 2.0
	if i == _hover_sign:
		return 1.0
	return 0.0

func _hit_sign(mx: float, my: float) -> int:
	for i in range(_sign_sprites.size()):
		var sp: Dictionary = _sign_sprites[i]
		var cx: float = float(sp["cx"])
		var cy: float = float(sp["cy"]) + _y_off(i)
		var a: float = -_ang_of(i)
		var dx: float = mx - cx
		var dy: float = my - cy
		var lx: float = dx * cos(a) - dy * sin(a)
		var ly: float = dx * sin(a) + dy * cos(a)
		if absf(lx) <= float(sp["w"]) * 0.5 and absf(ly) <= float(sp["h"]) * 0.5:
			return i
	return -1

func _hit_slot(mx: float, my: float, item_count: int) -> int:
	if mx < float(IX) or mx > float(IX + IW) or my < float(IY + 24) or my > float(IY + IH):
		return -1
	for k in range(item_count):
		var r: Rect2 = _slot_rect(k)
		if mx >= r.position.x and mx < r.position.x + r.size.x and my >= r.position.y and my < r.position.y + r.size.y:
			return k
	return -1

func _sync_info_bar() -> void:
	if not _name_lbl:
		return
	var is_fish_tab: bool = (_tab == 4)
	var cat_items: Array = _get_current_tab_items()

	if _sell_all_btn:
		_sell_all_btn.visible = is_fish_tab and not cat_items.is_empty()
		if _sell_all_btn.visible:
			var total_all_gold: int = 0
			for f_item in cat_items:
				total_all_gold += int(f_item[2])
			_sell_all_btn.disabled = _buy_feedback_timer > 0.0
			_sell_all_btn.text = "Prodaj sve (%d)" % total_all_gold

	if _sel_item < 0 or _sel_item >= cat_items.size():
		_name_lbl.text = ""
		_desc_lbl.text = ""
		_price_lbl.text = ""
		_buy_btn.visible = false
		return

	var it: Array = cat_items[_sel_item]
	var price: int = int(it[2])
	var req_lv: int = _get_item_req_level(it)
	var player_lv: int = _get_player_level()
	var unlocked: bool = _can_buy_item(it)

	_name_lbl.text = str(it[0])
	if not is_fish_tab and not unlocked:
		_desc_lbl.text = "%s (Potreban level %d, tvoj level: %d)" % [str(it[1]), req_lv, player_lv]
	else:
		_desc_lbl.text = str(it[1])

	_price_lbl.text = "%d zlatnika" % price
	_buy_btn.visible = true

	if _buy_feedback_timer > 0.0:
		_buy_btn.text = _buy_feedback_text
		_buy_btn.disabled = true
	elif is_fish_tab:
		_buy_btn.text = "Prodaj"
		_buy_btn.disabled = false
	elif not unlocked:
		_buy_btn.text = "Lv. %d" % req_lv
		_buy_btn.disabled = true
	else:
		_buy_btn.text = "Kupi"
		_buy_btn.disabled = false

func _on_buy_pressed() -> void:
	var cat_items: Array = _get_current_tab_items()
	if _sel_item < 0 or _sel_item >= cat_items.size():
		return
	var it: Array = cat_items[_sel_item]
	var price: int = int(it[2])

	if _tab == 4:
		var cuv_idx: int = int(it[7]) if it.size() > 7 else _sel_item
		if "cuvarka" in GameManager and GameManager.cuvarka is Array and cuv_idx >= 0 and cuv_idx < GameManager.cuvarka.size():
			GameManager.cuvarka.remove_at(cuv_idx)
			GameManager.gold = int(GameManager.gold) + price
			_sel_item = -1
			_buy_feedback_text = "Prodato!"
			_buy_feedback_timer = 0.9
			_sync_info_bar()
	else:
		if not _can_buy_item(it):
			_desc_lbl.text = "Potreban je level %d za kupovinu ovog predmeta!" % _get_item_req_level(it)
			_sync_info_bar()
			return
		if int(GameManager.gold) < price:
			_desc_lbl.text = "Nemaš dovoljno zlatnika!"
			return

		var cat: String = str(it[5])
		var item_id: String = str(it[6])
		var icon_path: String = str(it[4]) if it.size() > 4 else ""
		var fallback: Dictionary = {
			"name": str(it[0]),
			"desc": str(it[1]),
			"icon": icon_path,
			"stats": ""
		}

		if not GameManager.add_catalog_item(cat, item_id, 1, fallback):
			_desc_lbl.text = "Predmet nije definisan u katalogu!"
			return

		GameManager.gold = int(GameManager.gold) - price
		_buy_feedback_text = "Kupljeno!"
		_buy_feedback_timer = 0.9
		_sync_info_bar()

func _on_sell_all_pressed() -> void:
	if _tab != 4:
		return
	var cat_items: Array = _get_current_tab_items()
	if cat_items.is_empty():
		return
	var total_earned: int = 0
	for it in cat_items:
		total_earned += int(it[2])
	if "cuvarka" in GameManager and GameManager.cuvarka is Array:
		GameManager.cuvarka.clear()
	GameManager.gold = int(GameManager.gold) + total_earned
	_sel_item = -1
	_buy_feedback_text = "Sve prodato! (+%d)" % total_earned
	_buy_feedback_timer = 0.9
	_sync_info_bar()

func _process(delta: float) -> void:
	if not visible:
		return
	_time_sec += delta
	if _buy_feedback_timer > 0.0:
		_buy_feedback_timer -= delta
		if _buy_feedback_timer <= 0.0:
			_buy_feedback_text = ""
			_sync_info_bar()
	_render_shop_frame()

# ---------- Pixel crtanje ----------
func _rnd(a: float, b: float) -> float:
	var x: float = sin(a * 127.1 + b * 311.7) * 43758.5453
	return x - floorf(x)

func _add_col(c: Array, k: int) -> Array:
	return [
		clampi(int(c[0]) + k, 0, 255),
		clampi(int(c[1]) + k, 0, 255),
		clampi(int(c[2]) + k, 0, 255)
	]

func _rgb(r: int, g: int, b: int, a: float = 1.0) -> Color:
	return Color(float(r) / 255.0, float(g) / 255.0, float(b) / 255.0, a)

func _px(img: Image, x: int, y: int, c: Array, w: int = 1, h: int = 1) -> void:
	var col_v := _rgb(int(c[0]), int(c[1]), int(c[2]))
	for yy in range(y, y + h):
		if yy < 0 or yy >= img.get_height():
			continue
		for xx in range(x, x + w):
			if xx < 0 or xx >= img.get_width():
				continue
			img.set_pixel(xx, yy, col_v)

func _wood(img: Image, x0: int, y0: int, w: int, h: int, seed: float, T: Array) -> void:
	for j in range(h):
		for i in range(w):
			var gg: float = sin(float(j) * 0.9 + 1.5 * sin(float(x0 + i) * 0.05 + seed) + seed)
			var c: Array = T[0] if gg > 0.55 else (T[1] if gg > -0.1 else (T[2] if gg > -0.7 else T[3]))
			if _rnd(float(x0 + i), float(y0 + j)) > 0.95:
				c = _add_col(c, -14)
			_px(img, x0 + i, y0 + j, c)

func _text_w(s: String) -> int:
	return s.length() * 6 - 1

func _draw_glyph_text(img: Image, s: String, x: int, y: int, c: Array) -> void:
	var cx: int = x
	for ch_i in range(s.length()):
		var ch: String = s.substr(ch_i, 1)
		if FONT_5X7.has(ch):
			var G: Array = FONT_5X7[ch]
			var off: int = 2 if G.size() == 9 else 0
			for r_i in range(G.size()):
				var row_str: String = G[r_i]
				for k in range(5):
					if row_str.substr(k, 1) == "1":
						_px(img, cx + k, y + r_i - off, c)
		cx += 6

func _draw_text2(img: Image, s: String, x: int, y: int, c: Array, sh: Array, mode: int) -> void:
	if mode == 1:
		for d in [[1,0],[0,1],[1,1],[-1,0],[0,-1]]:
			_draw_glyph_text(img, s, x + d[0], y + d[1], sh)
	elif mode == 2:
		_draw_glyph_text(img, s, x, y + 1, sh)
	else:
		_draw_glyph_text(img, s, x + 1, y + 1, sh)
	_draw_glyph_text(img, s, x, y, c)

func _build_background() -> void:
	_bg_img = Image.create(W, H, false, Image.FORMAT_RGBA8)
	_bg_img.fill(Color(0, 0, 0, 1))
	var PT := [
		[[160,112,66],[142,96,56],[122,82,46],[102,66,36]],
		[[150,104,60],[132,90,52],[114,76,42],[96,60,32]],
		[[168,120,72],[148,102,60],[128,88,50],[106,70,38]]
	]
	var r: int = 0
	while r * 18 < H:
		var y0: int = r * 18
		var s0: int = (r * 53) % 110 + 30
		var cuts: Array = [0]
		var x: int = s0
		while x < W:
			cuts.append(x)
			x += 130 + (r % 3) * 20
		cuts.append(W)
		for k in range(cuts.size() - 1):
			var x0: int = cuts[k]
			var x1: int = cuts[k + 1]
			var T: Array = PT[int(floorf(_rnd(float(r), float(k)) * 3.0)) % 3]
			_wood(_bg_img, x0, y0, x1 - x0, 18, float(r * 7 + k), T)
			_px(_bg_img, x0, y0, [54,32,16], x1 - x0, 1)
			_px(_bg_img, x0, y0 + 1, [184,136,84], x1 - x0, 1)
			_px(_bg_img, x0, y0 + 17, [70,42,22], x1 - x0, 1)
			_px(_bg_img, x0, y0, [54,32,16], 1, 18)
			_px(_bg_img, x0 + 4, y0 + 8, [60,60,68], 2, 2)
			_px(_bg_img, x0 + 4, y0 + 8, [170,170,182])
			_px(_bg_img, x1 - 6, y0 + 8, [60,60,68], 2, 2)
			_px(_bg_img, x1 - 6, y0 + 8, [170,170,182])
		r += 1

	_wood(_bg_img, 0, 0, W, 9, 2.0, [[120,80,46],[98,62,34],[80,50,28],[62,38,20]])
	_px(_bg_img, 0, 0, [150,104,60], W, 1)
	_px(_bg_img, 0, 8, [34,20,10], W, 1)
	for bx in [10, W - 16]:
		_px(_bg_img, bx, 0, [70,72,84], 6, 10)
		_px(_bg_img, bx + 1, 1, [130,134,150], 4, 8)
		_px(_bg_img, bx + 2, 4, [40,40,50], 2, 2)

	_wood(_bg_img, FX, FY, FW, FH, 5.0, [[150,104,60],[128,86,48],[108,70,38],[88,54,28]])
	_px(_bg_img, FX, FY, [40,24,12], FW, 1)
	_px(_bg_img, FX, FY + FH - 1, [40,24,12], FW, 1)
	_px(_bg_img, FX, FY, [40,24,12], 1, FH)
	_px(_bg_img, FX + FW - 1, FY, [40,24,12], 1, FH)
	_px(_bg_img, FX + 1, FY + 1, [196,148,92], FW - 2, 1)
	_px(_bg_img, FX + 1, FY + 1, [196,148,92], 1, FH - 2)

	_px(_bg_img, IX, IY, [22,48,56], IW, IH)
	var yy: int = IY
	while yy < IY + IH:
		_px(_bg_img, IX, yy, [28,58,66], IW, 1)
		yy += 4
	_px(_bg_img, IX, IY, [10,26,32], IW, 2)
	_px(_bg_img, IX, IY, [10,26,32], 2, IH)
	_px(_bg_img, IX, IY + IH - 1, [44,82,92], IW, 1)
	_px(_bg_img, IX + IW - 1, IY, [44,82,92], 1, IH)

	for s_pt in [[FX + 3, FY + 3], [FX + FW - 4, FY + 3], [FX + 3, FY + FH - 4], [FX + FW - 4, FY + FH - 4]]:
		_px(_bg_img, s_pt[0] - 1, s_pt[1] - 1, [90,60,18], 4, 4)
		_px(_bg_img, s_pt[0], s_pt[1], [214,168,66], 2, 2)
		_px(_bg_img, s_pt[0], s_pt[1], [255,232,150])

	_bg_tex = ImageTexture.create_from_image(_bg_img)

func _in_shape(v: int, w: int, h: int, x: int, y: int) -> bool:
	if x < 0 or y < 0 or x >= w or y >= h:
		return false
	if v == 0:
		var rad: float = 3.0
		var cx: float = clampf(float(x), rad, float(w - 1) - rad)
		var cy: float = clampf(float(y), rad, float(h - 1) - rad)
		return (float(x) - cx) * (float(x) - cx) + (float(y) - cy) * (float(y) - cy) <= rad * rad + 1.0
	if v == 1:
		if x < w - 10:
			return true
		return absf(float(y) - float(h - 1) * 0.5) <= float(w - x) * (float(h) * 0.5) / 10.0
	if v == 2:
		var rad2: float = float(h) * 0.5
		var cy2: float = rad2 - 0.5
		if float(x) < rad2:
			return (float(x) - rad2) * (float(x) - rad2) + (float(y) - cy2) * (float(y) - cy2) <= rad2 * rad2
		if float(x) > float(w - 1) - rad2:
			return (float(x) - (float(w - 1) - rad2)) * (float(x) - (float(w - 1) - rad2)) + (float(y) - cy2) * (float(y) - cy2) <= rad2 * rad2
		return true
	return not (x + y < 5 or (w - 1 - x) + y < 5 or x + (h - 1 - y) < 5 or (w - 1 - x) + (h - 1 - y) < 5)

func _in_fish(x: int, y: int) -> bool:
	var fw: int = 84
	var fh: int = 38
	if x < 0 or y < 0 or x >= fw or y >= fh:
		return false
	var dx: float = (float(x) - 38.0) / 31.0
	var dy: float = (float(y) - 19.0) / 14.0
	if dx * dx + dy * dy <= 1.0:
		return true
	if x >= 62 and x <= 82 and absf(float(y) - 19.0) <= float(x - 62) * 0.78 + 3.0 and not (x > 73 and absf(float(y) - 19.0) < float(x - 73) * 0.9):
		return true
	var top_y: float = 19.0 - 14.0 * sqrt(maxf(0.0, 1.0 - dx * dx))
	if x >= 26 and x <= 50 and float(y) <= top_y + 1.0 and float(y) >= 2.0 + absf(float(x) - 36.0) * 0.5:
		return true
	var bot_y: float = 19.0 + 14.0 * sqrt(maxf(0.0, 1.0 - dx * dx))
	if x >= 40 and x <= 54 and float(y) >= bot_y - 1.0 and float(y) <= bot_y + 5.0 - absf(float(x) - 47.0) * 0.6:
		return true
	return false

func _build_sign_sprites() -> void:
	_sign_sprites.clear()
	var total_w: int = 0
	for s in SPEC:
		total_w += int(s["w"])
	var gap: int = int(floorf(float(W - total_w - 20) / 4.0))
	var gx: float = round(float(W - (total_w + gap * 4)) * 0.5)

	for i in range(SPEC.size()):
		var sp: Dictionary = SPEC[i]
		var is_fish: bool = bool(sp["fish"])
		var w: int = int(sp["w"])
		var h: int = 38 if is_fish else 26
		var pad: int = 2
		var img: Image = Image.create(w + pad * 2, h + pad * 2, false, Image.FORMAT_RGBA8)
		img.fill(Color(0, 0, 0, 0))
		var glow_img: Image = Image.create(w + pad * 2, h + pad * 2, false, Image.FORMAT_RGBA8)
		glow_img.fill(Color(0, 0, 0, 0))
		var P: Array = SP[int(sp["v"]) % SP.size()]

		for y in range(h):
			for x in range(w):
				var inside: bool = _in_fish(x, y) if is_fish else _in_shape(int(sp["v"]), w, h, x, y)
				if not inside:
					continue
				var edge: bool = not (
					(_in_fish(x - 1, y) if is_fish else _in_shape(int(sp["v"]), w, h, x - 1, y)) and
					(_in_fish(x + 1, y) if is_fish else _in_shape(int(sp["v"]), w, h, x + 1, y)) and
					(_in_fish(x, y - 1) if is_fish else _in_shape(int(sp["v"]), w, h, x, y - 1)) and
					(_in_fish(x, y + 1) if is_fish else _in_shape(int(sp["v"]), w, h, x, y + 1))
				)
				var cl: Array
				if is_fish:
					var v_n: float = (float(y) - 19.0) / 14.0
					var dx_n: float = (float(x) - 38.0) / 31.0
					var body: bool = dx_n * dx_n + v_n * v_n <= 1.0
					if body:
						cl = [58,100,72] if v_n < -0.55 else ([92,150,94] if v_n < -0.15 else ([122,176,104] if v_n < 0.35 else [214,226,164]))
					elif x >= 62:
						cl = [240,110,50] if ((x + y) & 3) < 1 else [214,78,38]
					elif y < 19:
						cl = [48,84,60]
					else:
						cl = [226,84,40]
					if body and absf(float(x) - 19.0) < 1.0 and absf(v_n) < 0.8:
						cl = [48,90,56]
				else:
					var gg: float = sin(float(y) * 1.1 + 1.5 * sin(float(x) * 0.09 + float(sp["v"]) * 3.0))
					cl = P[0] if gg > 0.5 else (P[1] if gg > -0.1 else (P[2] if gg > -0.7 else P[3]))
					if int(sp["v"]) == 2:
						var near_e: bool = not (_in_shape(2, w, h, x - 2, y) and _in_shape(2, w, h, x + 2, y) and _in_shape(2, w, h, x, y - 2) and _in_shape(2, w, h, x, y + 2))
						if near_e:
							cl = [222,192,128] if ((x + y) & 2) != 0 else [168,134,84]
					if int(sp["v"]) == 3 and x % 15 == 0:
						cl = _add_col(P[3], -18)
					if not edge:
						if not _in_shape(int(sp["v"]), w, h, x, y - 2):
							cl = _add_col(cl, 22)
						if not _in_shape(int(sp["v"]), w, h, x, y + 2):
							cl = _add_col(cl, -26)
				_px(img, x + pad, y + pad, [24,40,26] if (edge and is_fish) else ([40,24,12] if edge else cl))

		for y in range(-1, h + 1):
			for x in range(-1, w + 1):
				var inside: bool = _in_fish(x, y) if is_fish else _in_shape(int(sp["v"]), w, h, x, y)
				if inside:
					continue
				var near_s: bool = false
				for a in range(-1, 2):
					for b in range(-1, 2):
						if _in_fish(x + a, y + b) if is_fish else _in_shape(int(sp["v"]), w, h, x + a, y + b):
							near_s = true
							break
					if near_s:
						break
				if near_s:
					_px(glow_img, x + pad, y + pad, [126,240,100])

		var label_str: String = str(sp["t"])
		if is_fish:
			for ey in range(-3, 4):
				for ex in range(-3, 4):
					var d: float = sqrt(float(ex * ex + ey * ey))
					if d <= 3.0:
						_px(img, 12 + ex + pad, 14 + ey + pad, [24,40,26] if d > 2.4 else ([255,255,240] if d > 1.4 else [16,16,20]))
			_draw_text2(img, label_str, 17 + pad, 15 + pad, [255,246,214], [22,44,28], 1)
		else:
			var tx: int = int(round(float(w - _text_w(label_str)) * 0.5)) - (3 if int(sp["v"]) == 1 else 0) + pad
			var ty: int = int(floorf(float(h - 7) * 0.5)) + pad
			if int(sp["v"]) == 0:
				_draw_text2(img, label_str, tx, ty, [250,240,214], [70,40,18], 0)
			elif int(sp["v"]) == 1:
				_draw_text2(img, label_str, tx, ty, [74,40,16], [246,208,148], 2)
			elif int(sp["v"]) == 2:
				_draw_text2(img, label_str, tx, ty, [250,240,214], [30,18,8], 0)
			else:
				_draw_text2(img, label_str, tx, ty, [248,206,92], [34,22,10], 0)

			var nl: Array = [[4, 4], [4, h - 6]] if int(sp["v"]) == 1 else ([] if int(sp["v"]) == 2 else [[4, 4], [w - 6, 4], [4, h - 6], [w - 6, h - 6]])
			for n_pt in nl:
				_px(img, n_pt[0] + pad, n_pt[1] + pad, [70,70,80], 2, 2)
				_px(img, n_pt[0] + pad, n_pt[1] + pad, [200,200,214])

		var cx: float = gx + float(w) * 0.5
		gx += float(w + gap)
		var cy: float = 31.0 if is_fish else 28.0
		var anc: Array = [[-20.0, -12.0], [14.0, -12.5]] if is_fish else [[-float(w) * 0.5 + 7.0, -float(h) * 0.5 + 2.0], [float(w) * 0.5 - 7.0, -float(h) * 0.5 + 2.0]]
		var h_len: float = cy - 9.0
		_sign_sprites.append({
			"tex": ImageTexture.create_from_image(img),
			"glow_tex": ImageTexture.create_from_image(glow_img),
			"cx": cx,
			"cy": cy,
			"w": w,
			"h": h,
			"pad": pad,
			"anc": anc,
			"h_len": h_len
		})

func _draw_lines(img: Image, x0: int, y0: int, x1: int, y1: int, c: Array) -> void:
	var dx: int = absi(x1 - x0)
	var dy: int = absi(y1 - y0)
	var sx: int = 1 if x0 < x1 else -1
	var sy: int = 1 if y0 < y1 else -1
	var err: int = dx - dy
	while true:
		_px(img, x0, y0, c)
		if x0 == x1 and y0 == y1:
			break
		var e2: int = 2 * err
		if e2 > -dy:
			err -= dy
			x0 += sx
		if e2 < dx:
			err += dx
			y0 += sy

func _blit_tex_in_rect(img: Image, tex: Texture2D, rx: int, ry: int, rw: int, rh: int, clip_top: int, clip_bot: int) -> void:
	if not tex:
		return
	var src_img: Image = tex.get_image()
	if not src_img or src_img.is_empty():
		return
	var tw: int = src_img.get_width()
	var th: int = src_img.get_height()
	if tw <= 0 or th <= 0:
		return
	var scale_f: float = minf(float(rw) / float(tw), float(rh) / float(th))
	var dw: int = maxi(1, int(round(float(tw) * scale_f)))
	var dh: int = maxi(1, int(round(float(th) * scale_f)))
	var ox: int = rx + int(floorf(float(rw - dw) * 0.5))
	var oy: int = ry + int(floorf(float(rh - dh) * 0.5))

	for dy in range(dh):
		var py: int = oy + dy
		if py < clip_top or py >= clip_bot or py < 0 or py >= img.get_height():
			continue
		var sy: int = clampi(int(floorf(float(dy) * float(th) / float(dh))), 0, th - 1)
		for dx in range(dw):
			var px: int = ox + dx
			if px < 0 or px >= img.get_width():
				continue
			var sx: int = clampi(int(floorf(float(dx) * float(tw) / float(dw))), 0, tw - 1)
			var col: Color = src_img.get_pixel(sx, sy)
			if col.a > 0.05:
				img.set_pixel(px, py, col)

func _render_shop_frame() -> void:
	if not _canvas_img or not _bg_img or not _canvas_tex:
		return
	_canvas_img.copy_from(_bg_img)

	for i in range(_sign_sprites.size()):
		var sp: Dictionary = _sign_sprites[i]
		var ang: float = _ang_of(i)
		var cx: float = float(sp["cx"])
		var cy: float = float(sp["cy"]) + _y_off(i)
		var anc: Array = sp["anc"]
		var h_len: float = float(sp["h_len"])
		for a_pt in anc:
			var ax: float = float(a_pt[0])
			var ay: float = float(a_pt[1])
			var wx: float = cx + ax * cos(ang) - ay * sin(ang)
			var wy: float = cy + ax * sin(ang) + ay * cos(ang)
			var tx: float = cx + ax
			var ty: float = wy - h_len
			_draw_lines(_canvas_img, int(round(tx)), int(round(ty)), int(round(wx)), int(round(wy)), [24,14,8])
			_draw_lines(_canvas_img, int(round(tx)) + 1, int(round(ty)), int(round(wx)) + 1, int(round(wy)), [132,126,118])
			_px(_canvas_img, int(round(tx)) - 1, int(round(ty)) - 1, [40,24,12], 3, 2)
			_px(_canvas_img, int(round(tx)), int(round(ty)) - 1, [160,162,174])
			_px(_canvas_img, int(round(wx)) - 1, int(round(wy)) - 1, [30,18,8], 3, 3)
			_px(_canvas_img, int(round(wx)), int(round(wy)) - 1, [220,174,68])

	var tab_name: String = NAMES[_tab]
	_draw_text2(_canvas_img, tab_name, IX + 8, IY + 6, [252,216,104], [14,30,36], 0)
	_px(_canvas_img, IX + 8, IY + 16, [212,168,58], IW - 16, 1)

	var cat_items: Array = _get_current_tab_items()
	_clamp_scroll(cat_items.size())

	var clip_top: int = IY + 22
	var clip_bot: int = IY + IH - 4

	for k in range(cat_items.size()):
		var r: Rect2 = _slot_rect(k)
		var sx: int = int(round(r.position.x))
		var sy: int = int(round(r.position.y))
		var sw: int = int(round(r.size.x))
		var sh: int = int(round(r.size.y))

		if sy + sh < clip_top or sy > clip_bot:
			continue

		var sel: bool = (k == _sel_item)
		var hov: bool = (k == _hover_slot)
		var bg_c: Array = [36,88,74] if sel else ([26,68,78] if hov else [16,38,46])
		var bd_c: Array = [126,240,100] if sel else ([94,196,130] if hov else [56,104,116])

		for yy in range(sy, sy + sh):
			if yy < clip_top or yy >= clip_bot:
				continue
			for xx in range(sx, sx + sw):
				if xx < IX + 4 or xx >= IX + IW - 4:
					continue
				var is_border: bool = (xx == sx or xx == sx + sw - 1 or yy == sy or yy == sy + sh - 1)
				_px(_canvas_img, xx, yy, bd_c if is_border else bg_c)

		var it: Array = cat_items[k]
		var tex: Texture2D = null
		if it.size() > 4:
			if it[4] is Texture2D:
				tex = it[4]
			elif it[4] is String:
				tex = _load_tex(str(it[4]))
		_blit_tex_in_rect(_canvas_img, tex, sx + 6, sy + 5, sw - 12, sh - 10, clip_top, clip_bot)

	_canvas_tex.update(_canvas_img)

	if not _board_tex_rect:
		return
	for old_c in _board_tex_rect.get_children():
		old_c.queue_free()

	for i in range(_sign_sprites.size()):
		var sp: Dictionary = _sign_sprites[i]
		var pad: int = int(sp["pad"])
		var tex_w: float = float(sp["w"] + pad * 2)
		var tex_h: float = float(sp["h"] + pad * 2)
		var scale_x: float = _board_rect.size.x / float(W)
		var scale_y: float = _board_rect.size.y / float(H)

		if i == _tab or i == _hover_sign:
			var g_rect := TextureRect.new()
			g_rect.texture = sp["glow_tex"]
			g_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			g_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
			g_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			g_rect.stretch_mode = TextureRect.STRETCH_SCALE
			g_rect.size = Vector2(tex_w * scale_x, tex_h * scale_y)
			g_rect.pivot_offset = g_rect.size * 0.5
			g_rect.rotation = _ang_of(i)
			g_rect.position = Vector2(
				_board_rect.position.x + (float(sp["cx"]) - tex_w * 0.5) * scale_x,
				_board_rect.position.y + (float(sp["cy"]) + _y_off(i) - tex_h * 0.5) * scale_y
			)
			if i == _hover_sign and i != _tab:
				g_rect.modulate = Color(1, 1, 1, 0.55)
			_board_tex_rect.add_child(g_rect)

		var s_rect := TextureRect.new()
		s_rect.texture = sp["tex"]
		s_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		s_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		s_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		s_rect.stretch_mode = TextureRect.STRETCH_SCALE
		s_rect.size = Vector2(tex_w * scale_x, tex_h * scale_y)
		s_rect.pivot_offset = s_rect.size * 0.5
		s_rect.rotation = _ang_of(i)
		s_rect.position = Vector2(
			_board_rect.position.x + (float(sp["cx"]) - tex_w * 0.5) * scale_x,
			_board_rect.position.y + (float(sp["cy"]) + _y_off(i) - tex_h * 0.5) * scale_y
		)
		_board_tex_rect.add_child(s_rect)
		
func _get_player_level() -> int:
	var detected_lv: int = 1

	if GameManager:
		for prop_name in ["level", "current_level", "player_level"]:
			if prop_name in GameManager:
				var val = GameManager.get(prop_name)
				if val is int or val is float:
					detected_lv = maxi(detected_lv, int(val))

	var root := get_tree().current_scene
	if root:
		var level_ui := root.find_child("LevelUI", true, false)
		if level_ui:
			for prop_name in ["level", "current_level", "player_level"]:
				if prop_name in level_ui:
					var val = level_ui.get(prop_name)
					if val is int or val is float:
						detected_lv = maxi(detected_lv, int(val))

	return detected_lv

func _get_item_req_level(it: Array) -> int:
	if it.size() > 3:
		return maxi(1, int(it[3]))
	return 1

func _can_buy_item(it: Array) -> bool:
	if _tab == 4:
		return true
	return _get_player_level() >= _get_item_req_level(it)
