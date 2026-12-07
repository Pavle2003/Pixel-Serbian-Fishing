extends Control

const TOTAL_SLOTS: int = 9

var current_tab: String = "mamac"
var selected_index: int = -1

@onready var color_rect: ColorRect = $ColorRect
@onready var panel: Control = $Panel
@onready var vbox: VBoxContainer = $Panel/VBoxContainer
@onready var top_bar: HBoxContainer = $Panel/VBoxContainer/TopBar
@onready var body: HBoxContainer = $Panel/VBoxContainer/Body
@onready var footer: HBoxContainer = $Panel/VBoxContainer/Footer

@onready var mamac_tab: Button = $Panel/VBoxContainer/TopBar/MamacTab
@onready var udice_tab: Button = $Panel/VBoxContainer/TopBar/UdiceTab
@onready var struna_tab: Button = $Panel/VBoxContainer/TopBar/StrunaTab
@onready var stap_tab: Button = $Panel/VBoxContainer/TopBar/StapTab
@onready var close_btn: Button = $Panel/VBoxContainer/TopBar/CloseBtn

@onready var grid: GridContainer = $Panel/VBoxContainer/Body/GridContainer
@onready var detail_panel: Control = $Panel/VBoxContainer/Body/DetailPanel
@onready var item_icon: TextureRect = $Panel/VBoxContainer/Body/DetailPanel/ItemIcon
@onready var item_name: Label = $Panel/VBoxContainer/Body/DetailPanel/ItemName
@onready var item_desc: Label = $Panel/VBoxContainer/Body/DetailPanel/ItemDesc
@onready var item_stats: Label = $Panel/VBoxContainer/Body/DetailPanel/ItemStats
@onready var equip_btn: Button = $Panel/VBoxContainer/Body/DetailPanel/EquipBtn

@onready var count_label: Label = $Panel/VBoxContainer/Footer/CountLabel
@onready var equipped_label: Label = $Panel/VBoxContainer/Footer/EquippedLabel

var detail_layout: VBoxContainer

const COL_PAPER := Color("e9dcc0")
const COL_PAPER_DARK := Color("d7c6a0")
const COL_PAPER_LIGHT := Color("f6ecd3")
const COL_HOVER_BG := Color("c9b386")
const COL_EQUIPPED_BG := Color("b89f72")
const COL_SELECTED_BORDER := Color("c79a3b")
const COL_WOOD := Color("5a3a22")
const COL_WOOD_DARK := Color("3b2414")
const COL_BRASS := Color("c79a3b")
const COL_INK := Color("2a1a0e")
const COL_REED := Color("8fae6b")

func _ready() -> void:
	visible = false
	_setup_layout()
	_setup_styles()

	mamac_tab.pressed.connect(func(): _on_tab_selected("mamac"))
	udice_tab.pressed.connect(func(): _on_tab_selected("udice"))
	struna_tab.pressed.connect(func(): _on_tab_selected("struna"))
	stap_tab.pressed.connect(func(): _on_tab_selected("stap"))
	close_btn.pressed.connect(close_menu)
	equip_btn.pressed.connect(_on_equip_pressed)

func _make_box(bg_color: Color, border_color: Color, border_width: int = 2, radius: int = 8, pad: int = 8) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_color
	sb.border_color = border_color
	sb.set_border_width_all(border_width)
	sb.set_corner_radius_all(radius)
	sb.set_content_margin_all(pad)
	return sb

func _load_icon(path: String) -> Texture2D:
	if path != "" and ResourceLoader.exists(path):
		var res = ResourceLoader.load(path)
		if res is Texture2D:
			return res
	return null

func _setup_layout() -> void:
	if color_rect:
		color_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
		color_rect.offset_left = 0
		color_rect.offset_top = 0
		color_rect.offset_right = 0
		color_rect.offset_bottom = 0
		color_rect.color = Color(0.02, 0.06, 0.08, 0.75)

	if panel:
		panel.set_anchors_preset(Control.PRESET_FULL_RECT)
		panel.offset_left = 0
		panel.offset_top = 0
		panel.offset_right = 0
		panel.offset_bottom = 0

	if vbox:
		vbox.clip_contents = true
		vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
		vbox.offset_left = 20
		vbox.offset_top = 14
		vbox.offset_right = -32
		vbox.offset_bottom = -14
		vbox.add_theme_constant_override("separation", 8)

	if body:
		body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		body.size_flags_vertical = Control.SIZE_EXPAND_FILL
		body.add_theme_constant_override("separation", 24)

	# 3x3 mreža slotova levo, uvek iste veličine
	if grid:
		grid.columns = 3
		grid.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		grid.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		grid.add_theme_constant_override("h_separation", 8)
		grid.add_theme_constant_override("v_separation", 8)

	if detail_panel:
		detail_panel.clip_contents = true
		detail_panel.custom_minimum_size = Vector2(310, 0)
		detail_panel.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		detail_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL

	if detail_panel and detail_layout == null:
		detail_layout = VBoxContainer.new()
		detail_layout.name = "DetailLayout"
		detail_layout.set_anchors_preset(Control.PRESET_FULL_RECT)
		detail_layout.offset_left = 12
		detail_layout.offset_top = 10
		detail_layout.offset_right = -12
		detail_layout.offset_bottom = -10
		detail_layout.add_theme_constant_override("separation", 4)
		detail_panel.add_child(detail_layout)

		for node in [item_icon, item_name, item_stats, item_desc]:
			if node and node.get_parent() != detail_layout:
				if node.get_parent():
					node.get_parent().remove_child(node)
				detail_layout.add_child(node)

		var bottom_spacer := Control.new()
		bottom_spacer.name = "BottomSpacer"
		bottom_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bottom_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
		bottom_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		detail_layout.add_child(bottom_spacer)

		if equip_btn:
			if equip_btn.get_parent():
				equip_btn.get_parent().remove_child(equip_btn)
			detail_layout.add_child(equip_btn)

	if item_icon:
		item_icon.custom_minimum_size = Vector2(72, 72)
		item_icon.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		item_icon.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		item_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		item_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED

	for lbl in [item_name, item_stats, item_desc]:
		if lbl:
			lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			lbl.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
			lbl.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY

	if item_desc:
		item_desc.max_lines_visible = 3

	if equip_btn:
		equip_btn.custom_minimum_size = Vector2(0, 36)
		equip_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		equip_btn.size_flags_vertical = Control.SIZE_SHRINK_END

	if equipped_label:
		equipped_label.visible = false

func _setup_styles() -> void:
	if panel is Panel or panel is PanelContainer:
		panel.add_theme_stylebox_override("panel", _make_box(COL_PAPER, COL_WOOD, 4, 0, 8))

	if detail_panel is Panel or detail_panel is PanelContainer:
		detail_panel.add_theme_stylebox_override("panel", _make_box(COL_PAPER_LIGHT, COL_WOOD, 2, 8, 6))

	for lbl in [item_name, item_desc, item_stats, count_label]:
		if lbl:
			lbl.add_theme_color_override("font_color", COL_INK)

	if item_name:
		item_name.add_theme_font_size_override("font_size", 18)
	if item_stats:
		item_stats.add_theme_font_size_override("font_size", 13)
	if item_desc:
		item_desc.add_theme_font_size_override("font_size", 14)

	if equip_btn:
		equip_btn.add_theme_stylebox_override("normal", _make_box(COL_REED, COL_WOOD_DARK, 2, 8, 6))
		equip_btn.add_theme_stylebox_override("hover", _make_box(COL_REED.lightened(0.12), COL_BRASS, 2, 8, 6))
		equip_btn.add_theme_stylebox_override("pressed", _make_box(COL_REED.darkened(0.1), COL_WOOD_DARK, 2, 8, 6))
		equip_btn.add_theme_stylebox_override("disabled", _make_box(COL_PAPER_DARK, COL_WOOD, 2, 8, 6))
		equip_btn.add_theme_color_override("font_color", Color("12240a"))
		equip_btn.add_theme_color_override("font_disabled_color", Color("5c4a38"))

	if close_btn:
		close_btn.add_theme_stylebox_override("normal", _make_box(COL_WOOD_DARK, COL_BRASS, 2, 8, 6))
		close_btn.add_theme_stylebox_override("hover", _make_box(COL_WOOD, COL_BRASS, 2, 8, 6))
		close_btn.add_theme_stylebox_override("pressed", _make_box(COL_WOOD_DARK.darkened(0.15), COL_BRASS, 2, 8, 6))
		close_btn.add_theme_color_override("font_color", COL_PAPER)

func _style_tab_button(btn: Button, active: bool) -> void:
	if not btn:
		return
	if active:
		btn.add_theme_stylebox_override("normal", _make_box(COL_PAPER, COL_WOOD_DARK, 2, 8, 6))
		btn.add_theme_stylebox_override("hover", _make_box(COL_PAPER_LIGHT, COL_BRASS, 2, 8, 6))
		btn.add_theme_color_override("font_color", COL_INK)
	else:
		btn.add_theme_stylebox_override("normal", _make_box(COL_WOOD_DARK, COL_WOOD, 2, 8, 6))
		btn.add_theme_stylebox_override("hover", _make_box(COL_WOOD, COL_BRASS, 2, 8, 6))
		btn.add_theme_color_override("font_color", Color("e6d5b3"))

var _hidden_hud_nodes: Array[CanvasItem] = []

func _set_hud_visible(show_hud: bool) -> void:
	if not show_hud:
		_hidden_hud_nodes.clear()
		var root := get_tree().current_scene
		if root:
			for hud_name in ["LevelUI", "UkupnoGold", "UkupnoMeso"]:
				var n := root.find_child(hud_name, true, false) as CanvasItem
				if n and n.visible:
					n.visible = false
					_hidden_hud_nodes.append(n)
	else:
		for n in _hidden_hud_nodes:
			if is_instance_valid(n):
				n.visible = true
		_hidden_hud_nodes.clear()

func open_menu() -> void:
	visible = true
	selected_index = -1
	_set_hud_visible(false)
	_setup_layout()
	_render_all()

func close_menu() -> void:
	visible = false
	_set_hud_visible(true)
	var btn := get_parent().get_node_or_null("OpremaButton")
	if btn:
		btn.visible = true

func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			close_menu()
			get_viewport().set_input_as_handled()

func _on_tab_selected(tab_name: String) -> void:
	current_tab = tab_name
	selected_index = -1
	_render_all()

func _render_all() -> void:
	_style_tab_button(mamac_tab, current_tab == "mamac")
	_style_tab_button(udice_tab, current_tab == "udice")
	_style_tab_button(struna_tab, current_tab == "struna")
	_style_tab_button(stap_tab, current_tab == "stap")
	_render_grid()
	_render_detail()
	_render_footer()

func _render_grid() -> void:
	for child in grid.get_children():
		child.queue_free()

	var items: Array = GameManager.inventory_data.get(current_tab, [])

	for i in range(TOTAL_SLOTS):
		var slot_btn := Button.new()
		slot_btn.custom_minimum_size = Vector2(84, 84)
		slot_btn.pivot_offset = Vector2(42, 42)
		slot_btn.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		slot_btn.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		slot_btn.text = ""

		slot_btn.add_theme_stylebox_override("hover", _make_box(COL_HOVER_BG, COL_BRASS, 2, 8, 4))
		slot_btn.add_theme_stylebox_override("pressed", _make_box(COL_EQUIPPED_BG, COL_WOOD_DARK, 2, 8, 4))

		if i < items.size():
			var item: Dictionary = items[i]
			var is_selected: bool = (i == selected_index)
			var is_equipped: bool = (GameManager.equipped_items.get(current_tab, "") == item["id"])
			var tex: Texture2D = _load_icon(item.get("icon", ""))

			# Sličica u sredini slota (uvek iste veličine)
			var icon_rect := TextureRect.new()
			icon_rect.texture = tex
			icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
			icon_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
			icon_rect.offset_left = 10
			icon_rect.offset_top = 10
			icon_rect.offset_right = -10
			icon_rect.offset_bottom = -16
			slot_btn.add_child(icon_rect)

			# Količina x24 u donjem desnom uglu
			var qty_lbl := Label.new()
			qty_lbl.text = "x%d" % int(item.get("qty", 0))
			qty_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			qty_lbl.add_theme_color_override("font_color", COL_INK)
			qty_lbl.add_theme_font_size_override("font_size", 12)
			qty_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			qty_lbl.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
			qty_lbl.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
			qty_lbl.offset_left = -36
			qty_lbl.offset_top = -18
			qty_lbl.offset_right = -5
			qty_lbl.offset_bottom = -2
			slot_btn.add_child(qty_lbl)

			# Ako je opremljen, malo tamniji izgled kao hover + zlatni okvir ako je i selektovan
			if is_equipped:
				var eq_border := COL_SELECTED_BORDER if is_selected else COL_WOOD_DARK
				var eq_width := 3 if is_selected else 2
				slot_btn.add_theme_stylebox_override("normal", _make_box(COL_EQUIPPED_BG, eq_border, eq_width, 8, 4))
				slot_btn.scale = Vector2(1.04, 1.04) if is_selected else Vector2(1.0, 1.0)
			elif is_selected:
				slot_btn.add_theme_stylebox_override("normal", _make_box(COL_HOVER_BG, COL_SELECTED_BORDER, 3, 8, 4))
				slot_btn.scale = Vector2(1.05, 1.05)
			else:
				slot_btn.add_theme_stylebox_override("normal", _make_box(COL_PAPER_DARK, COL_WOOD, 2, 8, 4))
				slot_btn.scale = Vector2(1.0, 1.0)

			slot_btn.pressed.connect(func(): _on_slot_selected(i))
		else:
			slot_btn.disabled = true
			var empty_sb := _make_box(COL_PAPER_DARK.darkened(0.06), COL_WOOD.lightened(0.2), 1, 8, 4)
			slot_btn.add_theme_stylebox_override("disabled", empty_sb)

		grid.add_child(slot_btn)

func _on_slot_selected(index: int) -> void:
	selected_index = index
	_render_grid()
	_render_detail()

func _render_detail() -> void:
	var items: Array = GameManager.inventory_data.get(current_tab, [])

	if selected_index < 0 or selected_index >= items.size():
		if item_icon:
			item_icon.texture = null
			item_icon.visible = false
		item_name.visible = true
		item_stats.visible = false
		item_desc.visible = true
		item_name.text = current_tab.capitalize()
		item_stats.text = ""
		item_desc.text = "Izaberi predmet da vidiš detalje."
		equip_btn.visible = false
		return

	var item: Dictionary = items[selected_index]
	var tex: Texture2D = _load_icon(item.get("icon", ""))

	if item_icon:
		item_icon.texture = tex
		item_icon.visible = (tex != null)

	item_name.visible = true
	item_stats.visible = true
	item_desc.visible = true
	item_name.text = item["name"]
	item_stats.text = "Količina: %d\n%s" % [item["qty"], item["stats"]]
	item_desc.text = item["desc"]
	equip_btn.visible = true

	var already_equipped: bool = (GameManager.equipped_items.get(current_tab, "") == item["id"])
	if already_equipped:
		equip_btn.text = "Opremljeno"
		equip_btn.disabled = true
	elif item["qty"] <= 0:
		equip_btn.text = "Nema na stanju"
		equip_btn.disabled = true
	else:
		equip_btn.text = "Opremi"
		equip_btn.disabled = false

func _on_equip_pressed() -> void:
	var items: Array = GameManager.inventory_data.get(current_tab, [])
	if selected_index < 0 or selected_index >= items.size():
		return

	var item: Dictionary = items[selected_index]
	if item["qty"] <= 0:
		return

	GameManager.equipped_items[current_tab] = item["id"]
	_render_all()

func _render_footer() -> void:
	var items: Array = GameManager.inventory_data.get(current_tab, [])
	if count_label:
		count_label.text = "%d / %d mesta" % [items.size(), TOTAL_SLOTS]
		
	if footer:
		footer.visible = true
		footer.size_flags_vertical = Control.SIZE_SHRINK_END
