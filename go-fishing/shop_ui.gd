extends Control

const W: int = 384
const H: int = 216
const TAU_F: float = PI * 2.0

const FX: int = 14
const FY: int = 58
const FW: int = 356
const FH: int = 148
const IX: int = FX + 6
const IY: int = FY + 6
const IW: int = FW - 12
const IH: int = FH - 12

const NAMES := ["MAMCI", "UDICE", "STRUNE", "ŠTAPOVI", "RIBARNICA"]

# [naziv, opis, cena, tip_ikone, arg_ikone, inv_kategorija, inv_id]
const ITEMS := [
	[
		["Crv glista", "Klasičan mamac za šarana i deverike.", 5, "worm", "red", "mamac", "glista"],
		["Kukuruz", "Slatko zrno, odlično za mirnu vodu.", 3, "corn", null, "mamac", "kukuruz"],
		["Boila jagoda", "Mirisna kuglica za velike šarane.", 12, "boila", "pink", "mamac", "boila_jagoda"],
		["Boila kikiriki", "Jak miris, privlači krupnu ribu.", 12, "boila", "brown", "mamac", "boila_kikiriki"],
		["Larva", "Mekana larva za bandara i klena.", 6, "worm", "larva", "mamac", "larva"],
		["Varalica crvena", "Veštačka ribica za grabljivice.", 25, "lure", "red", "mamac", "varalica_crvena"],
		["Varalica srebrna", "Blešti u bistroj vodi.", 28, "lure", "silver", "mamac", "varalica_srebrna"],
		["Pelet", "Zeleni pelet za prihranu.", 4, "boila", "green", "mamac", "pelet"]
	],
	[
		["Udica br. 8", "Sitna udica za male ribe.", 2, "hook", [4.0, false], "udice", "udica_8"],
		["Udica br. 6", "Za deverike i bandare.", 3, "hook", [4.5, false], "udice", "udica_6"],
		["Udica br. 4", "Univerzalna udica.", 4, "hook", [5.0, false], "udice", "udica_4"],
		["Udica br. 2", "Jača, za šarana.", 5, "hook", [5.5, false], "udice", "udica_2"],
		["Udica br. 1/0", "Za krupniju ribu.", 7, "hook", [6.5, false], "udice", "udica_1_0"],
		["Dvokraka udica", "Za varalice, drži čvrsto.", 9, "hook", [4.5, true], "udice", "udica_dvokraka"]
	],
	[
		["Najlon 0.20", "Tanka, skoro nevidljiva. 150 m.", 8, "spool", [[170,214,230],[130,184,206]], "struna", "najlon_20"],
		["Najlon 0.25", "Za sitniju ribu. 150 m.", 9, "spool", [[160,206,150],[120,170,110]], "struna", "najlon_25"],
		["Najlon 0.35", "Jak najlon, 200 m.", 12, "spool", [[236,210,110],[196,168,70]], "struna", "najlon_35"],
		["Upredenica 0.18", "Bez rastezanja. 150 m.", 22, "spool", [[210,90,80],[160,56,50]], "struna", "upredenica_18"],
		["Fluorokarbon", "Nevidljiv pod vodom. 50 m.", 18, "spool", [[210,230,240],[170,196,214]], "struna", "fluorokarbon"],
		["Čelični predvez", "Protiv štuke.", 10, "spool", [[190,196,206],[140,148,164]], "struna", "celicni_predvez"]
	],
	[
		["Teleskopski 3 m", "Lagan, za početnike.", 30, "rod", [34.0, [150,150,164]], "stap", "teleskop_3m"],
		["Feeder 3.6 m", "Za dno i struju.", 55, "rod", [40.0, [70,100,140]], "stap", "feeder_36m"],
		["Karp štap 3.9 m", "Težak, za velikog šarana.", 80, "rod", [44.0, [40,40,48]], "stap", "karp_39m"],
		["Spining 2.4 m", "Za varalice.", 60, "rod", [30.0, [170,60,50]], "stap", "spining_24m"],
		["Plovak štap 4 m", "Lagan, za plovak.", 40, "rod", [46.0, [200,170,60]], "stap", "plovak_4m"]
	],
	[
		["Bandar", "Grgeč, prugasti grabljivac.", 15, "fish", "perch", "", ""],
		["Šaran", "Krupna riba, vredan plen.", 45, "fish", "carp", "", ""],
		["Štuka", "Brza grabljivica.", 60, "fish", "pike", "", ""],
		["Deverika", "Srebrna riba iz mirne vode.", 12, "fish", "bream", "", ""],
		["Som", "Veliki mrka riba.", 90, "fish", "cat", "", ""],
		["Smuđ", "Cenjena riba, fino meso.", 50, "fish", "zan", "", ""]
	]
]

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

const PL := {
	"corn": [[122,60,10],[214,120,12],[250,178,34],[255,214,90],[255,246,190]],
	"pink": [[96,30,50],[176,66,96],[220,100,130],[244,140,166],[255,220,230]],
	"brown": [[50,28,14],[100,60,30],[140,88,46],[176,120,66],[236,200,150]],
	"green": [[24,56,28],[52,112,52],[84,160,70],[130,204,100],[220,250,200]],
	"perch": [[24,40,26],[70,112,70],[110,164,96],[200,220,150],[240,250,210]],
	"carp": [[60,40,10],[150,108,30],[196,150,50],[232,200,100],[255,240,180]],
	"pike": [[24,48,34],[60,104,70],[96,148,86],[170,196,120],[230,246,190]],
	"bream": [[44,54,66],[120,134,150],[170,184,200],[214,224,236],[250,252,255]],
	"cat": [[20,24,24],[52,58,54],[84,92,84],[130,140,126],[200,210,196]],
	"zan": [[36,44,40],[88,100,84],[132,146,120],[186,198,150],[236,244,210]],
	"red": [[60,20,16],[170,40,36],[220,70,50],[250,130,100],[255,230,220]],
	"silver": [[40,44,56],[120,130,150],[176,186,206],[220,228,240],[255,255,255]]
}

const WP := {
	"red": [[56,24,14],[178,84,48],[226,140,90]],
	"larva": [[70,56,30],[236,222,150],[255,246,200]]
}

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

var _bg_img: Image
var _bg_tex: ImageTexture
var _canvas_img: Image
var _canvas_tex: ImageTexture
var _sign_sprites: Array = []
var _slots: Array = []
var _swing: Array = []

var _tab: int = 0
var _sel_item: int = -1
var _hover_sign: int = -1
var _hover_slot: int = -1
var _time_sec: float = 0.0
var _buy_feedback_timer: float = 0.0
var _buy_feedback_text: String = ""

var _board_rect: Rect2 = Rect2(0, 0, W, H)
var _name_lbl: Label
var _desc_lbl: Label
var _price_lbl: Label
var _buy_btn: Button
var _close_btn: Button

func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	_init_slots_and_swing()
	_build_background()
	_build_sign_sprites()
	_canvas_img = Image.create(W, H, false, Image.FORMAT_RGBA8)
	_canvas_tex = ImageTexture.create_from_image(_canvas_img)
	_build_ui_overlay()
	_sync_info_bar()

func _init_slots_and_swing() -> void:
	_slots.clear()
	for r in range(2):
		for c in range(4):
			_slots.append(Rect2(28 + c * (72 + 13), 88 + r * (50 + 8), 72, 50))
	_swing.clear()
	for i in range(SPEC.size()):
		_swing.append({"a": 0.0, "t": 0.0})

func _build_ui_overlay() -> void:
	# Razvuci sam ShopUI preko celog ekrana
	set_anchors_preset(Control.PRESET_FULL_RECT)
	offset_left = 0
	offset_top = 0
	offset_right = 0
	offset_bottom = 0
	z_index = 20

	# Sakrij stare placeholder čvorove ako postoje, da se ne preklapaju
	for child in get_children():
		if child is CanvasItem:
			child.visible = false

	# Tamna pozadina preko celog ekrana da sakrije HUD ispod dok je shop otvoren
	var bg_dim := ColorRect.new()
	bg_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg_dim.color = Color(0.08, 0.05, 0.03, 0.96)
	add_child(bg_dim)

	var root_vbox := VBoxContainer.new()
	root_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	root_vbox.offset_left = 8
	root_vbox.offset_top = 6
	root_vbox.offset_right = -8
	root_vbox.offset_bottom = -6
	root_vbox.add_theme_constant_override("separation", 4)
	add_child(root_vbox)

	var top_row := HBoxContainer.new()
	top_row.alignment = BoxContainer.ALIGNMENT_END
	root_vbox.add_child(top_row)

	_close_btn = Button.new()
	_close_btn.text = "X Zatvori (ESC)"
	_close_btn.add_theme_font_size_override("font_size", 10)
	_close_btn.pressed.connect(close_shop)
	top_row.add_child(_close_btn)

	var board_tex_rect := TextureRect.new()
	board_tex_rect.name = "ShopBoard"
	board_tex_rect.texture = _canvas_tex
	board_tex_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	board_tex_rect.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	board_tex_rect.size_flags_vertical = Control.SIZE_EXPAND_FILL
	board_tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	board_tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	board_tex_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	board_tex_rect.gui_input.connect(_on_board_gui_input)
	board_tex_rect.mouse_exited.connect(func():
		_hover_sign = -1
		_hover_slot = -1
	)
	root_vbox.add_child(board_tex_rect)

	var cap_panel := PanelContainer.new()
	var cap_sb := StyleBoxFlat.new()
	cap_sb.bg_color = Color("2a1a0e")
	cap_sb.border_color = Color("7b5233")
	cap_sb.set_border_width_all(2)
	cap_sb.set_corner_radius_all(6)
	cap_sb.set_content_margin_all(6)
	cap_panel.add_theme_stylebox_override("panel", cap_sb)
	root_vbox.add_child(cap_panel)

	var cap_hbox := HBoxContainer.new()
	cap_hbox.add_theme_constant_override("separation", 10)
	cap_panel.add_child(cap_hbox)

	_name_lbl = Label.new()
	_name_lbl.add_theme_color_override("font_color", Color("f6cf64"))
	_name_lbl.add_theme_font_size_override("font_size", 11)
	cap_hbox.add_child(_name_lbl)

	_desc_lbl = Label.new()
	_desc_lbl.add_theme_color_override("font_color", Color("d6c7a4"))
	_desc_lbl.add_theme_font_size_override("font_size", 10)
	_desc_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cap_hbox.add_child(_desc_lbl)

	_price_lbl = Label.new()
	_price_lbl.add_theme_color_override("font_color", Color("f4ecd6"))
	_price_lbl.add_theme_font_size_override("font_size", 10)
	cap_hbox.add_child(_price_lbl)

	_buy_btn = Button.new()
	_buy_btn.text = "Kupi"
	_buy_btn.add_theme_font_size_override("font_size", 11)
	_buy_btn.pressed.connect(_on_buy_pressed)
	cap_hbox.add_child(_buy_btn)

	await get_tree().process_frame
	_update_board_rect(board_tex_rect)
	board_tex_rect.resized.connect(func(): _update_board_rect(board_tex_rect))

func _update_board_rect(tr: TextureRect) -> void:
	var r: Rect2 = tr.get_rect()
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
	visible = true
	get_tree().paused = true
	_sel_item = -1
	_hover_sign = -1
	_hover_slot = -1
	_buy_feedback_timer = 0.0
	_buy_feedback_text = ""
	for i in range(_swing.size()):
		_swing[i]["t"] = _time_sec
	_sync_info_bar()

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
	if event is InputEventMouseMotion:
		var vpos: Vector2 = _screen_to_virtual(event.position)
		_hover_sign = _hit_sign(vpos.x, vpos.y)
		var k: int = _hit_slot(vpos.x, vpos.y)
		_hover_slot = k if (k >= 0 and k < ITEMS[_tab].size()) else -1
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var vpos: Vector2 = _screen_to_virtual(event.position)
		var s_idx: int = _hit_sign(vpos.x, vpos.y)
		if s_idx >= 0:
			_set_tab(s_idx, true)
			return
		var k: int = _hit_slot(vpos.x, vpos.y)
		if k >= 0 and k < ITEMS[_tab].size():
			_sel_item = k
			_buy_feedback_timer = 0.0
			_sync_info_bar()

func _set_tab(i: int, trigger_swing: bool) -> void:
	if i == _tab and not trigger_swing:
		return
	_tab = i
	_sel_item = -1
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

func _hit_slot(mx: float, my: float) -> int:
	for k in range(_slots.size()):
		var r: Rect2 = _slots[k]
		if mx >= r.position.x and mx < r.position.x + r.size.x and my >= r.position.y and my < r.position.y + r.size.y:
			return k
	return -1

func _sync_info_bar() -> void:
	if not _name_lbl:
		return
	var cat_items: Array = ITEMS[_tab]
	if _sel_item < 0 or _sel_item >= cat_items.size():
		_name_lbl.text = "Izaberi predmet"
		_desc_lbl.text = "Klikni na tablu iznad pa na predmet u polici."
		_price_lbl.text = ""
		_buy_btn.disabled = true
		_buy_btn.text = "Prodaj" if _tab == 4 else "Kupi"
		return

	var it: Array = cat_items[_sel_item]
	_name_lbl.text = str(it[0])
	_desc_lbl.text = str(it[1])
	_price_lbl.text = str(it[2]) + " zlatnika"
	_buy_btn.text = _buy_feedback_text if _buy_feedback_timer > 0.0 else ("Prodaj" if _tab == 4 else "Kupi")
	_buy_btn.disabled = _buy_feedback_timer > 0.0

func _on_buy_pressed() -> void:
	var cat_items: Array = ITEMS[_tab]
	if _sel_item < 0 or _sel_item >= cat_items.size():
		return
	var it: Array = cat_items[_sel_item]
	var price: int = int(it[2])

	if _tab == 4:
		# Prodaja ribe iz čuvarke (ako postoji odgovarajuća riba u čuvarki, uklanja je i dodaje zlato)
		var fish_name: String = str(it[0]).to_lower()
		var removed_from_cuvarka: bool = false
		if "cuvarka" in GameManager and GameManager.cuvarka is Array:
			for idx in range(GameManager.cuvarka.size()):
				var entry = GameManager.cuvarka[idx]
				if entry is Dictionary and str(entry.get("naziv", "")).to_lower().begins_with(fish_name):
					GameManager.cuvarka.remove_at(idx)
					removed_from_cuvarka = true
					break
		if not removed_from_cuvarka:
			_desc_lbl.text = "Nemaš tu ribu u čuvarki za prodaju."
			return
		GameManager.gold = int(GameManager.gold) + price
		_buy_feedback_text = "Prodato!"
	else:
		# Kupovina predmeta u GameManager.inventory_data
		if int(GameManager.gold) < price:
			_desc_lbl.text = "Nemaš dovoljno zlatnika!"
			return
		GameManager.gold = int(GameManager.gold) - price
		_add_item_to_inventory(str(it[5]), str(it[6]), str(it[0]), str(it[1]))
		_buy_feedback_text = "Kupljeno!"

	_buy_feedback_timer = 0.9
	_sync_info_bar()

func _add_item_to_inventory(cat: String, item_id: String, item_name: String, item_desc: String) -> void:
	if not ("inventory_data" in GameManager) or not (GameManager.inventory_data is Dictionary):
		return
	if not GameManager.inventory_data.has(cat):
		GameManager.inventory_data[cat] = []
	var arr: Array = GameManager.inventory_data[cat]
	for entry in arr:
		if entry is Dictionary and str(entry.get("id", "")) == item_id:
			entry["qty"] = int(entry.get("qty", 0)) + 1
			return
	arr.append({
		"id": item_id,
		"name": item_name,
		"qty": 1,
		"icon": "",
		"desc": item_desc,
		"stats": ""
	})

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
	_px(_bg_img, 0, 0, [150, 104, 60], W, 1)
	_px(_bg_img, 0, 8, [34, 20, 10], W, 1)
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

		_sign_sprites.append({
			"tex": ImageTexture.create_from_image(img),
			"glow_tex": ImageTexture.create_from_image(glow_img),
			"w": w,
			"h": h,
			"pad": pad,
			"cx": cx,
			"cy": cy,
			"anc": anc
		})

func _draw_rope_on_img(img: Image, x0: float, y0: float, x1: float, y1: float) -> void:
	var n: int = int(maxf(absf(x1 - x0), absf(y1 - y0)))
	for i in range(n + 1):
		var t: float = float(i) / float(n) if n > 0 else 0.0
		var x: int = int(round(x0 + (x1 - x0) * t))
		var y: int = int(round(y0 + (y1 - y0) * t))
		_px(img, x, y, [214,184,120] if (i & 1) != 0 else [150,116,66])
		_px(img, x + 1, y, [60,40,20])

func _blit_image(dst: Image, src: Image, dx: int, dy: int, angle: float = 0.0) -> void:
	var sw: int = src.get_width()
	var sh: int = src.get_height()
	if absf(angle) < 0.0001:
		dst.blit_rect(src, Rect2i(0, 0, sw, sh), Vector2i(dx, dy))
		return
	var cx: float = float(sw) * 0.5
	var cy: float = float(sh) * 0.5
	var ca: float = cos(-angle)
	var sa: float = sin(-angle)
	for py in range(sh):
		for px_i in range(sw):
			var ox: float = float(px_i) - cx
			var oy: float = float(py) - cy
			var sx: int = int(round(ox * ca - oy * sa + cx))
			var sy: int = int(round(ox * sa + oy * ca + cy))
			if sx >= 0 and sx < sw and sy >= 0 and sy < sh:
				var c: Color = src.get_pixel(sx, sy)
				if c.a > 0.01:
					var tx: int = dx + px_i
					var ty: int = dy + py
					if tx >= 0 and tx < dst.get_width() and ty >= 0 and ty < dst.get_height():
						dst.set_pixel(tx, ty, c)

func _draw_blob(img: Image, cx: int, cy: int, rx: int, ry: int, pal: Array, taper: float = 0.0) -> void:
	for dy in range(-ry - 1, ry + 2):
		for dx in range(-rx - 1, rx + 2):
			var v: float = float(dy) / float(ry)
			var u: float = float(dx) / (float(rx) * (1.0 - taper * maxf(0.0, v)))
			if u * u + v * v > 1.0:
				continue
			var v_l: float = float(dy) / float(ry)
			var u_l: float = float(dx - 1) / (float(rx) * (1.0 - taper * maxf(0.0, v_l)))
			var v_r: float = float(dy) / float(ry)
			var u_r: float = float(dx + 1) / (float(rx) * (1.0 - taper * maxf(0.0, v_r)))
			var v_u: float = float(dy - 1) / float(ry)
			var u_u: float = float(dx) / (float(rx) * (1.0 - taper * maxf(0.0, v_u)))
			var v_d: float = float(dy + 1) / float(ry)
			var u_d: float = float(dx) / (float(rx) * (1.0 - taper * maxf(0.0, v_d)))
			var edge: bool = (u_l * u_l + v_l * v_l > 1.0) or (u_r * u_r + v_r * v_r > 1.0) or (u_u * u_u + v_u * v_u > 1.0) or (u_d * u_d + v_d * v_d > 1.0)
			var k: float = -(u * 0.6 + v * 0.7) * 0.6 + 0.5 - 0.3 * (u * u + v * v)
			var c: Array = pal[0] if edge else pal[clampi(int(round(k * 3.4 + 0.2)), 1, 3)]
			if not edge and ((u + 0.4) * (u + 0.4) + (v + 0.45) * (v + 0.45)) < 0.06:
				c = pal[4]
			_px(img, cx + dx, cy + dy, c)

func _draw_icon(img: Image, kind: String, arg: Variant, cx: int, cy: int) -> void:
	if kind == "worm":
		var p: Array = WP.get(str(arg), WP["red"])
		for i in range(22):
			var x: int = cx - 11 + i
			var y: int = cy + int(round(4.0 * sin(float(i) * 0.55)))
			_px(img, x, y - 2, p[0], 1, 5)
			_px(img, x, y - 1, p[1], 1, 3)
			_px(img, x, y - 1, p[2])
			_px(img, x, y + 1, _add_col(p[1], -34))
	elif kind == "corn":
		_draw_blob(img, cx, cy, 7, 8, PL["corn"], 0.35)
	elif kind == "boila":
		_draw_blob(img, cx, cy, 7, 7, PL.get(str(arg), PL["pink"]), 0.0)
	elif kind == "lure":
		var pl_l: Array = PL.get(str(arg), PL["red"])
		_draw_blob(img, cx, cy, 10, 5, pl_l, 0.2)
		_px(img, cx + 10, cy - 3, pl_l[0], 4, 7)
		_px(img, cx + 11, cy - 2, pl_l[2], 2, 5)
		_px(img, cx - 6, cy - 2, [255,255,255], 2, 2)
		_px(img, cx - 5, cy - 1, [16,16,20])
		_px(img, cx - 2, cy + 6, [176,186,206], 2, 3)
	elif kind == "fish":
		var pl_f: Array = PL.get(str(arg), PL["carp"])
		_draw_blob(img, cx, cy, 11, 6, pl_f, 0.15)
		_px(img, cx + 10, cy - 4, pl_f[0], 5, 9)
		_px(img, cx + 11, cy - 3, pl_f[2], 3, 7)
		_px(img, cx - 7, cy - 2, [255,255,255], 2, 2)
		_px(img, cx - 6, cy - 1, [16,16,20])
	elif kind == "hook":
		var a_arr: Array = arg if arg is Array else [4.5, false]
		var R: float = float(a_arr[0])
		var twin: bool = bool(a_arr[1])
		var pts: Array = []
		for y in range(-12, 3):
			pts.append([3.0, float(y)])
		var t_val: float = 0.0
		while t_val <= PI + 0.01:
			pts.append([3.0 - R + R * cos(t_val), 2.0 + R * sin(t_val)])
			t_val += 0.2
		for y in range(2, -7, -1):
			pts.append([3.0 - 2.0 * R, float(y)])
		pts.append([3.0 - 2.0 * R + 1.0, -4.0])
		pts.append([3.0 - 2.0 * R + 2.0, -3.0])
		var all_pts: Array = pts.duplicate()
		if twin:
			for p_pt in pts:
				all_pts.append([6.0 - float(p_pt[0]), float(p_pt[1])])
		for p_pt in all_pts:
			_px(img, cx + int(round(float(p_pt[0]) - 5.0)) - 1, cy + int(round(float(p_pt[1]) + 1.0)) - 1, [36,40,56], 4, 4)
		for p_pt in all_pts:
			var hx: int = cx + int(round(float(p_pt[0]) - 5.0))
			var hy: int = cy + int(round(float(p_pt[1]) + 1.0))
			_px(img, hx, hy, [176,186,206], 2, 2)
			_px(img, hx, hy, [236,240,250])
	elif kind == "spool":
		var c_arr: Array = arg if arg is Array else [[170,214,230],[130,184,206]]
		for y in range(-7, 8):
			for x in range(-9, 10):
				var rim: bool = y <= -5 or y >= 5
				var lim: int = 9 if rim else 7
				if abs(x) > lim:
					continue
				var e: bool = abs(x) == lim or y == -7 or y == 7
				var col_s: Array = [44,26,12] if e else ([110,72,38] if (rim and (y == -5 or y == 5)) else ([160,112,64] if rim else (c_arr[0] if (y & 1) != 0 else c_arr[1])))
				_px(img, cx + x, cy + y, col_s)
		_px(img, cx + 8, cy + 2, c_arr[0], 6, 1)
		_px(img, cx + 13, cy + 3, c_arr[1], 3, 1)
	elif kind == "rod":
		var r_arr: Array = arg if arg is Array else [34.0, [150,150,164]]
		var r_len: float = float(r_arr[0])
		var r_col: Array = r_arr[1]
		var n_steps: int = int(r_len * 2.0)
		for pass_i in range(2):
			for i in range(n_steps + 1):
				var t_f: float = float(i) / float(n_steps)
				var rx_p: float = float(cx) - r_len * 0.5 + r_len * t_f
				var ry_p: float = float(cy) + r_len * 0.45 - r_len * t_f
				var th: int = 3 if t_f < 0.28 else (1 if t_f > 0.85 else 2)
				if pass_i == 0:
					_px(img, int(round(rx_p)) - 1, int(round(ry_p)) - 1, [40,24,12], th + 2, th + 2)
				else:
					var seg_c: Array = ([200,150,96] if (i & 2) != 0 else [160,110,64]) if t_f < 0.28 else r_col
					_px(img, int(round(rx_p)), int(round(ry_p)), seg_c, th, th)
		_px(img, int(round(float(cx) - r_len * 0.5 + r_len * 0.3)) - 2, int(round(float(cy) + r_len * 0.45 - r_len * 0.3)) + 3, [90,60,18], 5, 5)
		_px(img, int(round(float(cx) - r_len * 0.5 + r_len * 0.3)) - 1, int(round(float(cy) + r_len * 0.45 - r_len * 0.3)) + 4, [214,168,66], 3, 3)

func _render_shop_frame() -> void:
	_canvas_img.copy_from(_bg_img)

	for i in range(_sign_sprites.size()):
		var sp: Dictionary = _sign_sprites[i]
		var a: float = _ang_of(i)
		var oy: float = _y_off(i)
		var cx: float = float(sp["cx"])
		var cy: float = float(sp["cy"]) + oy
		var ca: float = cos(a)
		var sa: float = sin(a)

		for anc_pt in sp["anc"]:
			var ax: float = float(anc_pt[0])
			var ay: float = float(anc_pt[1])
			var wx: float = cx + ax * ca - ay * sa
			var wy: float = cy + ax * sa + ay * ca
			_draw_rope_on_img(_canvas_img, cx + ax, 9.0, wx, wy)

		var tex: Texture2D = sp["tex"]
		var glow_tex: Texture2D = sp["glow_tex"]
		var sw: int = tex.get_width()
		var sh: int = tex.get_height()
		var dx: int = int(round(cx - float(sw) * 0.5))
		var dy: int = int(round(cy - float(sh) * 0.5))

		if i == _tab and glow_tex:
			_blit_image(_canvas_img, glow_tex.get_image(), dx, dy, a)
		if tex:
			_blit_image(_canvas_img, tex.get_image(), dx, dy, a)

	_draw_text2(_canvas_img, NAMES[_tab], IX + 10, IY + 7, [248,206,92], [10,26,32], 0)
	_px(_canvas_img, IX + 8, IY + 19, [214,168,66], IW - 16, 1)
	_px(_canvas_img, IX + 8, IY + 20, [10,26,32], IW - 16, 1)

	var cat_items: Array = ITEMS[_tab]
	for k in range(_slots.size()):
		var r: Rect2 = _slots[k]
		var sx: int = int(r.position.x)
		var sy: int = int(r.position.y)
		var sw: int = int(r.size.x)
		var sh: int = int(r.size.y)
		var has_it: bool = k < cat_items.size()
		var on: bool = (_sel_item == k) and has_it
		var hv: bool = (_hover_slot == k) and has_it

		_px(_canvas_img, sx, sy, [110,230,90] if on else ([236,208,120] if hv else [18,12,6]), sw, sh)
		_px(_canvas_img, sx + 2, sy + 2, [36,78,70] if on else [22,54,62], sw - 4, sh - 4)
		_px(_canvas_img, sx + 2, sy + 2, [8,22,28], sw - 4, 2)
		_px(_canvas_img, sx + 2, sy + 2, [8,22,28], 2, sh - 4)

		if not has_it:
			var line_y: int = 0
			while line_y < sh - 6:
				_px(_canvas_img, sx + 3, sy + 3 + line_y, [18,44,52], sw - 6, 1)
				line_y += 4
			continue

		var it: Array = cat_items[k]
		var bob: int = int(round(sin(_time_sec * 1000.0 / 220.0))) if on else 0
		_draw_icon(_canvas_img, str(it[3]), it[4], sx + int(sw * 0.5), sy + int(sh * 0.5) + bob)

	if _canvas_tex:
		_canvas_tex.update(_canvas_img)
