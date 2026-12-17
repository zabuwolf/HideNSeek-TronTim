class_name Puz extends Control
## Câu đố 2D toàn màn hình. Vẽ kiểu immediate-mode quanh tâm màn hình; hot() đăng ký vùng bấm.
## Các câu đố cụ thể nằm ở puz_gone.gd, puz_hns.gd, puz_gum.gd và puz_common.gd.
signal done(ok: bool)
const GOLD := Color(.93, .78, .5)
const RED := Color(.75, .12, .12)
var lv: Level
var typing := false
var over := false
var title := ""
var note := ""
var t := 0.0
var sel = null
var m := Vector2.ZERO        # chuột, tính từ tâm
var down := false
var shk := 0.0
var _hot: Array = []

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_STOP
	setup()

func setup() -> void: pass
func paint() -> void: pass
func press() -> void: pass
func release() -> void: pass
func wheel(_d: int) -> void: pass
func key(_c: int) -> void: pass
func solve() -> void: pass
func tick(_d: float) -> void: pass

func close(ok: bool) -> void:
	if not is_queued_for_deletion(): done.emit(ok)

func win(time := .9) -> void:
	if over: return
	over = true
	G.sfx("success")
	await get_tree().create_timer(time, false).timeout
	close(true)

func bad() -> void:
	shk = 1
	G.sfx("error")

func bot_run() -> void:
	var nm := title
	await lv.wait(.5)
	Bot.snap(lv, nm)
	await solve()

func _process(d: float) -> void:
	t += d
	shk = maxf(0, shk - d * 3)
	tick(d)
	queue_redraw()

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouse: m = e.position - size / 2
	if over: return
	if e is InputEventMouseButton:
		if e.button_index == 1:
			down = e.pressed
			if e.pressed:
				for i in range(_hot.size() - 1, -1, -1):
					if _hot[i][0].has_point(m):
						_hot[i][1].call()
						return
				press()
			else: release()
		elif e.pressed and e.button_index in [4, 5]: wheel(1 if e.button_index == 4 else -1)

func _unhandled_key_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not over and not lv.ui.paused: key(e.keycode)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, .7))
	var tb := VN.tx("go_d.jpg"); draw_texture_rect_region(tb, Rect2(Vector2.ZERO, size), Rect2(0, 0, 1024, 1024 * size.y / size.x), Color(.2, .16, .15, .95))
	draw_texture_rect(VN.tx("den_ban.png"), Rect2(-size * .1, size * 1.2), false)
	_hot.clear()
	home()
	if title != "": tx(Vector2(0, -326), title, 30, GOLD, G.f_title)
	if note != "": tx(Vector2(0, 334), note, 17, Color(.78, .76, .72))
	paint()

func home() -> void: draw_set_transform(size / 2 + Vector2(sin(t * 60) * shk * 9, 0))

# --- tiện ích vẽ
func tx(p: Vector2, s: String, px := 20, c := Color.WHITE, f: Font = null) -> void:
	if f == null: f = G.f_body
	var w := f.get_string_size(s, 0, -1, px).x
	draw_string(f, p + Vector2(-w / 2, px * .36), s, 0, -1, px, c)
func rc(r: Rect2, c: Color, rad := 6, bc := Color.TRANSPARENT, bw := 0) -> void:
	if r.size.x > 120 and r.size.y > 90:      # bóng đổ dưới tấm lớn
		for k in 4: draw_style_box(UI.sb(Color(0, 0, 0, .1), rad + k * 4, Color.TRANSPARENT, 0, 0), r.grow(k * 4).grow_individual(0, -6, 6, 10))
	draw_style_box(UI.sb(c, rad, bc, bw, 0), r)
	if c.a < .9 or minf(r.size.x, r.size.y) < 26: return
	var giay := c.get_luminance() > .42; var q := r.grow(-maxf(1, rad * .3))
	draw_texture_rect_region(VN.tx("o_giay.png" if giay else "xuoc.png"), q, Rect2(Vector2(posmod(int(r.position.x * 3), 400), posmod(int(r.position.y * 5), 400)), q.size), Color(1, 1, 1, .9 if giay else .5), false)
## Tấm kim loại có ánh.
func kl(r: Rect2, c: Color, rad := 14) -> void:
	rc(r.grow(3), c.darkened(.75), rad + 3); rc(r, c, rad, c.lightened(.25), 1)
	var g: GradientTexture2D = get_meta("kl") if has_meta("kl") else GradientTexture2D.new()
	if not has_meta("kl"):
		var gr := Gradient.new(); gr.offsets = [0, .18, .4, .55, .8, 1]; gr.colors = [Color(1, 1, 1, .34), Color(1, 1, 1, .05), Color(0, 0, 0, .12), Color(1, 1, 1, .13), Color(0, 0, 0, .18), Color(0, 0, 0, .5)]; g.gradient = gr; g.fill_to = Vector2(.12, 1); g.width = 64; g.height = 256; set_meta("kl", g)
	draw_texture_rect(g, r.grow(-rad * .3), false)
## Ảnh trong vn/tex.
func anh(n: String, r: Rect2, c := Color.WHITE) -> void: draw_texture_rect(VN.tx(n), r, false, c)
func cr(p: Vector2, sz: Vector2) -> Rect2: return Rect2(p - sz / 2, sz)
func el(c: Vector2, r: Vector2, cl: Color) -> void:
	var a: PackedVector2Array = []
	for k in 28: a.append(c + Vector2(cos(k * TAU / 28) * r.x, sin(k * TAU / 28) * r.y))
	draw_colored_polygon(a, cl)
func hot(r: Rect2, fn: Callable) -> bool:
	_hot.append([r, fn])
	return r.has_point(m) and not over
func bt(p: Vector2, s: String, fn: Callable, w := 170.0, h := 44.0) -> void:
	var r := cr(p, Vector2(w, h))
	var hv := hot(r, fn)
	rc(r, Color(.36, .09, .1) if hv else Color(.13, .11, .11), 5, GOLD if hv else Color(.45, .34, .24), 1)
	tx(p, s, 18, Color(.95, .9, .83), G.f_bold)
