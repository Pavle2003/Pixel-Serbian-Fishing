extends Control

const N: int = 128
const CX: float = 64.0
const CY: float = 64.0
const R_OUT: float = 62.0
const R_WOOD_IN: float = 46.0
const TR_IN: float = 36.0
const TR_OUT: float = 44.0
const R_DISC: float = 34.0
const PLANKS: int = 8
const TAU: float = PI * 2.0

@export var base_xp_for_level_1: int = 200
@export var smooth_speed: float = 8.0

const FONT_5X7 := {
	"L": ["10000","10000","10000","10000","10000","10000","11111"],
	"E": ["11111","10000","10000","11110","10000","10000","11111"],
	"V": ["10001","10001","10001","10001","10001","01010","00100"],
	"0": ["01110","10001","10011","10101","11001","10001","01110"],
	"1": ["00100","01100","00100","00100","00100","00100","01110"],
	"2": ["01110","10001","00001","00010","00100","01000","11111"],
	"3": ["11110","00001","00001","01110","00001","00001","11110"],
	"4": ["00010","00110","01010","10010","11111","00010","00010"],
	"5": ["11111","10000","11110","00001","00001","10001","01110"],
	"6": ["00110","01000","10000","11110","10001","10001","01110"],
	"7": ["11111","00001","00010","00100","01000","01000","01000"],
	"8": ["01110","10001","10001","01110","10001","10001","01110"],
	"9": ["01110","10001","10001","01111","00001","00010","01100"],
	"%": ["11001","11010","00010","00100","01000","01011","10011"],
	" ": ["00000","00000","00000","00000","00000","00000","00000"]
}

var _base_img: Image
var _frame_img: Image
var _tex: ImageTexture
var _track_pixels: Array = []

var level: int = 1
var current_xp: int = 0
var _target_pct: float = 0.0
var _shown_pct: float = 0.0
var _time_sec: float = 0.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group("level_ui")
	_build_static_badge()
	_tex = ImageTexture.create_from_image(_frame_img)
	_recalculate_target(true)
	_render_frame()

func _needed_xp_for_level(lv: int) -> int:
	# Level 1 -> 200, Level 2 -> 400, Level 3 -> 800, Level 4 -> 1600...
	var shift: int = mini(maxi(0, lv - 1), 30)
	return maxi(1, base_xp_for_level_1 * (1 << shift))

func add_xp(amount: int) -> void:
	if amount <= 0:
		return

	current_xp += amount
	var req_xp: int = _needed_xp_for_level(level)

	while current_xp >= req_xp and level < 99:
		current_xp -= req_xp
		level += 1
		req_xp = _needed_xp_for_level(level)
		_shown_pct = 0.0

	_recalculate_target(false)

func _recalculate_target(snap_shown: bool) -> void:
	var req_xp: int = _needed_xp_for_level(level)
	_target_pct = clampf((float(current_xp) / float(req_xp)) * 100.0, 0.0, 100.0)
	if snap_shown:
		_shown_pct = _target_pct

func _process(delta: float) -> void:
	_time_sec += delta

	var diff: float = _target_pct - _shown_pct
	if absf(diff) > 0.05:
		var step: float = maxf(0.15, absf(diff) * smooth_speed * delta)
		_shown_pct += signf(diff) * minf(absf(diff), step)
	else:
		_shown_pct = _target_pct

	_render_frame()
	queue_redraw()

func _draw() -> void:
	if _tex:
		draw_texture_rect(_tex, Rect2(Vector2.ZERO, size), false)

func _rnd(a: float, b: float) -> float:
	var x: float = sin(a * 127.1 + b * 311.7) * 43758.5453
	return x - floorf(x)

func _set_px(img: Image, x: int, y: int, col: Color) -> void:
	if x >= 0 and x < N and y >= 0 and y < N:
		img.set_pixel(x, y, col)

func _rgb(r: int, g: int, b: int, a: float = 1.0) -> Color:
	return Color(
		clampf(float(r) / 255.0, 0.0, 1.0),
		clampf(float(g) / 255.0, 0.0, 1.0),
		clampf(float(b) / 255.0, 0.0, 1.0),
		a
	)

func _build_static_badge() -> void:
	_base_img = Image.create(N, N, false, Image.FORMAT_RGBA8)
	_base_img.fill(Color(0, 0, 0, 0))
	_track_pixels.clear()

	const LIGHT: float = -2.356
	for y in range(N):
		for x in range(N):
			var dx: float = float(x) + 0.5 - CX
			var dy: float = float(y) + 0.5 - CY
			var r: float = sqrt(dx * dx + dy * dy)
			var ang: float = atan2(dx, -dy)
			if ang < 0.0:
				ang += TAU
			var pol: float = atan2(dy, dx)
			var lit: float = cos(pol - LIGHT)

			if r > R_OUT:
				continue
			if r > R_OUT - 1.0:
				_set_px(_base_img, x, y, _rgb(34, 20, 10))
				continue
			if r > R_WOOD_IN:
				var pw: float = TAU / float(PLANKS)
				var pi: int = int(floorf(ang / pw))
				var arc_d: float = minf(ang - float(pi) * pw, float(pi + 1) * pw - ang) * r
				if arc_d < 0.7:
					_set_px(_base_img, x, y, _rgb(58, 34, 16))
					continue
				var plank_seed: float = float(pi) * 7.3
				var g: float = sin(r * 0.95 + plank_seed + 1.8 * sin(ang * float(3 + (pi % 3)) + plank_seed))
				var c_arr: Array
				if g > 0.55:
					c_arr = [170, 120, 70]
				elif g > -0.15:
					c_arr = [145, 98, 56]
				elif g > -0.75:
					c_arr = [118, 76, 42]
				else:
					c_arr = [96, 60, 32]
				if _rnd(float(x), float(y)) > 0.93:
					c_arr = [c_arr[0] - 18, c_arr[1] - 14, c_arr[2] - 10]
				if r > R_OUT - 3.2:
					var k_out: int = 24 if lit > 0.2 else (-26 if lit < -0.2 else 0)
					c_arr = [c_arr[0] + k_out, c_arr[1] + k_out, c_arr[2] + k_out]
				elif r < R_WOOD_IN + 3.0:
					var k_in: int = -26 if lit > 0.2 else (22 if lit < -0.2 else 0)
					c_arr = [c_arr[0] + k_in, c_arr[1] + k_in, c_arr[2] + k_in]
				if r < R_WOOD_IN + 1.0:
					c_arr = [44, 26, 12]
				_set_px(_base_img, x, y, _rgb(c_arr[0], c_arr[1], c_arr[2]))
				continue
			if r >= TR_OUT + 2.0:
				_set_px(_base_img, x, y, _rgb(40, 24, 12))
				continue
			if r >= TR_IN:
				var f: float = (r - TR_IN) / (TR_OUT - TR_IN)
				_track_pixels.append([x, y, r, ang, f])
				var tr_c: Array = [26, 16, 10] if f < 0.2 else ([38, 24, 14] if f < 0.8 else [48, 30, 18])
				_set_px(_base_img, x, y, _rgb(tr_c[0], tr_c[1], tr_c[2]))
				continue
			if r >= R_DISC + 1.0:
				_set_px(_base_img, x, y, _rgb(40, 24, 12))
				continue

			var v: float = r / R_DISC
			var disc_c: Array = [74, 48, 28] if v < 0.5 else ([64, 40, 23] if v < 0.8 else [52, 32, 18])
			if _rnd(float(x) * 2.0, float(y)) > 0.9:
				disc_c = [disc_c[0] - 8, disc_c[1] - 8, disc_c[2] - 8]
			if r > R_DISC - 2.0:
				disc_c = [34, 20, 10] if lit > 0.0 else [78, 52, 30]
			_set_px(_base_img, x, y, _rgb(disc_c[0], disc_c[1], disc_c[2]))

	for k in range(PLANKS):
		var a: float = float(k) * TAU / float(PLANKS)
		var rc: float = (R_OUT + R_WOOD_IN) * 0.5 + 0.5
		var px: float = CX + sin(a) * rc
		var py: float = CY - cos(a) * rc
		for ry in range(-3, 4):
			for rx in range(-3, 4):
				var d: float = sqrt(float(rx * rx + ry * ry))
				if d > 2.7:
					continue
				var X: int = int(round(px)) + rx
				var Y: int = int(round(py)) + ry
				var riv_c: Array
				if d > 2.0:
					riv_c = [84, 56, 18]
				elif rx + ry < -1:
					riv_c = [255, 232, 150]
				elif rx + ry > 1:
					riv_c = [148, 104, 34]
				else:
					riv_c = [214, 168, 66]
				_set_px(_base_img, X, Y, _rgb(riv_c[0], riv_c[1], riv_c[2]))

	_frame_img = _base_img.duplicate()

func _green_at(f: float, glow: float) -> Color:
	var c: Array
	if f < 0.13:
		c = [18, 80, 34]
	elif f < 0.3:
		c = [38, 138, 52]
	elif f < 0.45:
		c = [96, 210, 76]
	elif f < 0.58:
		c = [170, 240, 120]
	elif f < 0.78:
		c = [70, 176, 62]
	elif f < 0.9:
		c = [40, 128, 50]
	else:
		c = [18, 80, 34]
	var g_int: int = int(round(glow))
	if g_int > 0:
		c = [mini(255, c[0] + g_int), mini(255, c[1] + g_int), mini(255, c[2] + g_int)]
	return _rgb(c[0], c[1], c[2])

func _draw_bitmap_text(img: Image, text: String, x0: int, y0: int, px_scale: int, col: Color, shadow: Color) -> void:
	var w_char: int = 6 * px_scale
	var total_w: int = text.length() * w_char - px_scale
	var start_x: int = int(round(float(x0) - float(total_w) * 0.5))

	for pass_idx in range(2):
		var is_shadow: bool = pass_idx == 0
		var active_col: Color = shadow if is_shadow else col
		var ox: int = px_scale if is_shadow else 0
		var cx: int = start_x

		for ch_i in range(text.length()):
			var ch: String = text[ch_i]
			var glyph: Array = FONT_5X7.get(ch, FONT_5X7[" "])
			for gy in range(7):
				var row_str: String = glyph[gy]
				for gx in range(5):
					if row_str[gx] == "1":
						for sy in range(px_scale):
							for sx in range(px_scale):
								var X: int = cx + gx * px_scale + sx + ox
								var Y: int = y0 + gy * px_scale + sy + ox
								_set_px(img, X, Y, active_col)
			cx += w_char

func _render_frame() -> void:
	_frame_img.copy_from(_base_img)

	var frac: float = clampf(_shown_pct / 100.0, 0.0, 1.0)
	var end_a: float = frac * TAU
	var shimmer: float = fmod(_time_sec / 1.4, 1.4) * TAU
	var seg: float = TAU / 10.0

	for item in _track_pixels:
		var x: int = item[0]
		var y: int = item[1]
		var r: float = item[2]
		var ang: float = item[3]
		var f: float = item[4]

		if ang <= end_a and frac > 0.0:
			var seg_mod: float = fmod(ang, seg)
			var gap_d: float = minf(seg_mod, seg - seg_mod) * r
			if gap_d < 0.55:
				_set_px(_frame_img, x, y, _rgb(16, 60, 26))
				continue

			var glow: float = 0.0
			var sd: float = absf(ang - shimmer)
			if sd < 0.16:
				glow = 34.0 * (1.0 - sd / 0.16)
			if end_a - ang < 1.6 / r:
				glow = maxf(glow, 60.0)

			_set_px(_frame_img, x, y, _green_at(f, glow))

	if frac > 0.0 and frac < 1.0:
		var rc: float = (TR_IN + TR_OUT) * 0.5
		var px: int = int(round(CX + sin(end_a) * rc - 0.5))
		var py: int = int(round(CY - cos(end_a) * rc - 0.5))
		for oy in range(-1, 2):
			for ox in range(-1, 2):
				if abs(ox) + abs(oy) < 2:
					_set_px(_frame_img, px + ox, py + oy, _rgb(225, 255, 190))

	var pct_int: int = int(round(_shown_pct))
	_draw_bitmap_text(_frame_img, "LEVEL " + str(level), int(CX), 45, 1, _rgb(250, 208, 96), _rgb(26, 14, 6))

	for lx in range(-14, 15):
		var line_col: Color = _rgb(110, 72, 28) if abs(lx) > 11 else _rgb(214, 168, 66)
		_set_px(_frame_img, int(CX) + lx, 57, line_col)
	_set_px(_frame_img, int(CX) - 16, 57, _rgb(214, 168, 66))
	_set_px(_frame_img, int(CX) + 16, 57, _rgb(214, 168, 66))

	_draw_bitmap_text(_frame_img, str(pct_int) + "%", int(CX), 63, 2, _rgb(252, 246, 224), _rgb(26, 14, 6))

	if _tex:
		_tex.update(_frame_img)
