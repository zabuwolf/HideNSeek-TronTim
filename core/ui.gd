class_name UI extends CanvasLayer
var lv: Level
var post: ShaderMaterial
var root := Control.new()
var paused := false
var puz: Puz
var _prompt := Label.new(); var _goal := Label.new(); var _clock := Label.new(); var _toast := Label.new()
var _dot := Panel.new(); var _who := Label.new(); var _line := Label.new(); var _sub := PanelContainer.new()
var _bagbox := HBoxContainer.new(); var _fade := ColorRect.new(); var _b1 := ColorRect.new(); var _b2 := ColorRect.new()
var _layer := Control.new()     # puzzle / giấy tờ
var _notes: Control
var _next := false
var _tt: Tween
const GOLD := Color(.93, .78, .5)

static func sb(c: Color, r := 6, bc := Color.TRANSPARENT, bw := 0, pad := 12) -> StyleBoxFlat:
	var s := StyleBoxFlat.new(); s.bg_color = c; s.set_corner_radius_all(r); s.border_color = bc; s.set_border_width_all(bw); s.set_content_margin_all(pad); return s
static func lab(l: Label, sz: int, c := Color.WHITE, f: Font = null) -> Label:
	l.add_theme_font_size_override("font_size", sz); l.add_theme_color_override("font_color", c); l.add_theme_font_override("font", f if f else G.f_body)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, .8)); l.add_theme_constant_override("shadow_offset_y", 2); l.mouse_filter = Control.MOUSE_FILTER_IGNORE; return l
static func btn(s: String, fn: Callable, sz := 20, w := 0) -> Button:
	var b := Button.new(); b.text = s; b.add_theme_font_override("font", G.f_bold); b.add_theme_font_size_override("font_size", sz); b.custom_minimum_size.x = w
	b.add_theme_stylebox_override("normal", sb(Color(.12, .1, .1, .92), 5, Color(.45, .34, .24), 1)); b.add_theme_stylebox_override("hover", sb(Color(.34, .09, .1, .95), 5, GOLD, 1)); b.add_theme_stylebox_override("pressed", sb(Color(.5, .12, .13), 5, GOLD, 1)); b.add_theme_stylebox_override("focus", sb(Color(0, 0, 0, 0), 5, GOLD, 2))
	b.add_theme_color_override("font_color", Color(.93, .89, .82)); b.pressed.connect(func(): G.sfx("tick")); b.pressed.connect(fn); return b

func _ready() -> void:
	layer = 5; process_mode = PROCESS_MODE_ALWAYS
	var pr := ColorRect.new(); pr.set_anchors_and_offsets_preset(15); pr.mouse_filter = 2; post = ShaderMaterial.new(); post.shader = load("res://shaders/post.gdshader")
	for k in [["red", 0.0], ["fear", 0.0], ["grain", .045]]: post.set_shader_parameter(k[0], k[1])
	pr.material = post; add_child(pr)
	root.set_anchors_and_offsets_preset(15); root.mouse_filter = 2; add_child(root)
	for b in [[_b1, 0.0], [_b2, 1.0]]:
		b[0].color = Color.BLACK; b[0].mouse_filter = 2; b[0].anchor_right = 1; b[0].anchor_top = b[1]; b[0].anchor_bottom = b[1]; root.add_child(b[0])
	_dot.add_theme_stylebox_override("panel", sb(Color(1, 1, 1, .65), 4, Color.TRANSPARENT, 0, 0)); _dot.set_anchors_and_offsets_preset(8); _dot.offset_left = -2; _dot.offset_right = 2; _dot.offset_top = -2; _dot.offset_bottom = 2; _dot.mouse_filter = 2; root.add_child(_dot)
	_place(lab(_prompt, 20, GOLD, G.f_bold), .5, .5, -320, 74, 640, 34); _prompt.horizontal_alignment = 1
	_place(lab(_goal, 18, Color(.92, .9, .86)), 0, 0, 24, 20, 620, 60); _goal.autowrap_mode = TextServer.AUTOWRAP_WORD
	_place(lab(_clock, 24, Color(.9, .3, .25), G.f_bold), 1, 0, -150, 18, 126, 34); _clock.horizontal_alignment = 2
	_place(lab(_toast, 19, GOLD, G.f_bold), .5, 0, -400, 96, 800, 70); _toast.horizontal_alignment = 1; _toast.modulate.a = 0; _toast.autowrap_mode = TextServer.AUTOWRAP_WORD
	_bagbox.add_theme_constant_override("separation", 6); _place(_bagbox, 0, 1, 24, -52, 1200, 34)
	_sub.add_theme_stylebox_override("panel", sb(Color(.02, .02, .03, .82), 6, Color(.5, .38, .25, .5), 1, 16)); var vb := VBoxContainer.new(); _sub.add_child(vb); vb.add_child(lab(_who, 18, GOLD, G.f_bold)); vb.add_child(lab(_line, 22)); _line.autowrap_mode = TextServer.AUTOWRAP_WORD; _line.custom_minimum_size = Vector2(780, 62)
	_place(_sub, .5, 1, -410, -190, 820, 120); _sub.visible = false
	_layer.set_anchors_and_offsets_preset(15); _layer.mouse_filter = 2; root.add_child(_layer)
	root.move_child(_sub, -1); root.move_child(_toast, -1)
	_fade.color = Color.BLACK; _fade.set_anchors_and_offsets_preset(15); _fade.mouse_filter = 2; add_child(_fade)

func _place(c: Control, ax: float, ay: float, x: float, y: float, w: float, h: float) -> void:
	c.anchor_left = ax; c.anchor_right = ax; c.anchor_top = ay; c.anchor_bottom = ay; c.offset_left = x; c.offset_top = y; c.offset_right = x + w; c.offset_bottom = y + h; root.add_child(c)
func modal() -> bool: return puz != null or _notes != null or paused
func mouse(v: bool) -> void: Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if v else Input.MOUSE_MODE_CAPTURED
## Trình duyệt tự nhả chuột khi bấm Esc mà không báo phím cho game: thấy chuột vừa bị nhả thì tạm dừng.
var _khoa := false
func _process(_d: float) -> void:
	if not G.web: return
	var k := Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
	if _khoa and not k and lv.running and lv.busy == 0 and not modal(): pause(true)
	_khoa = k
func prompt(s: String) -> void:
	if G.web and lv.running and lv.pl.free_move() and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED: _prompt.text = "Bấm chuột vào màn hình để điều khiển"; return
	_prompt.text = ("[E]  " + s) if s != "" else ""; _dot.modulate = GOLD if s != "" else Color.WHITE
func goal(s: String) -> void: _goal.text = "▸ " + s + "\n[H] gợi ý (-1 phút)   [Tab] túi đồ" if s != "" else ""; _goal.modulate.a = 0; create_tween().tween_property(_goal, "modulate:a", 1.0, .8)
func clock(t: float) -> void: _clock.text = G.fmt(maxf(t, 0))
func toast(s: String, time := 3.0) -> void:
	_toast.text = s
	if _tt: _tt.kill()
	_tt = create_tween(); _tt.tween_property(_toast, "modulate:a", 1.0, .2); _tt.tween_interval(time); _tt.tween_property(_toast, "modulate:a", 0.0, .6)
func bars(v: bool) -> void:
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_SINE); t.tween_property(_b1, "offset_bottom", 74.0 if v else 0.0, .6); t.tween_property(_b2, "offset_top", -74.0 if v else 0.0, .6)
	for n in [_goal, _bagbox, _dot, _clock]: n.visible = not v
func fade(to: float, time: float) -> void: var t := create_tween(); t.tween_property(_fade, "color:a", to, time); await t.finished
func bag() -> void:
	for c in _bagbox.get_children(): c.queue_free()
	for k in lv.items:
		if lv.items[k].doc != "" : continue
		var l := Label.new(); lab(l, 15, Color(.9, .86, .78)); l.text = lv.items[k].name; var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", sb(Color(.05, .05, .06, .75), 5, Color(.5, .4, .26, .6), 1, 6)); p.add_child(l); _bagbox.add_child(p)

func _input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		match e.physical_keycode:
			KEY_ESCAPE:
				if paused: pause(false)
				elif _notes: notes(false)
				elif puz: puz.close(false)
				elif not _sub.visible: pause(true)
				get_viewport().set_input_as_handled()
			KEY_TAB:
				if not paused and not _sub.visible: notes(_notes == null); get_viewport().set_input_as_handled()
			KEY_H: if not paused and lv.running and not (puz and puz.typing): lv.hint()
			KEY_E, KEY_SPACE, KEY_ENTER: if _sub.visible and not paused: _next = true; get_viewport().set_input_as_handled()
	if e is InputEventMouseButton and e.pressed and e.button_index == 1 and _sub.visible and not paused and not _layer.get_child_count(): _next = true; get_viewport().set_input_as_handled()

func say(who: String, s: String) -> void:
	_who.text = who; _who.visible = who != ""; _line.text = s; _line.visible_ratio = 0; _sub.visible = true; _next = false
	_line.add_theme_font_override("font", G.f_body); _line.modulate = Color(.8, .82, .88) if who == "" else Color.WHITE
	var t := 0.0; var v := G.noi(who, s); var full := s.length() / 42.0 if v <= 0 else v * .82
	while t < full and not _next:
		await get_tree().process_frame
		if not paused: t += get_process_delta_time(); _line.visible_ratio = t / full
	_line.visible_ratio = 1; _next = false; t = 0
	var hold := 1.4 + s.length() * .042 if v <= 0 else v * .18 + .45
	while t < hold and not _next:
		await get_tree().process_frame
		if not paused: t += get_process_delta_time()
	G.thoi_noi(); _sub.visible = false; _next = false

func ask(who: String, q: String, ops: Array, best: int) -> int:
	if who != "": G.noi(who, q)
	mouse(true); var pick := [-1]; var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 8); v.set_anchors_and_offsets_preset(8); v.grow_horizontal = 2; v.grow_vertical = 2
	var l := Label.new(); lab(l, 22, GOLD, G.f_bold); l.text = who + ": " + q if who != "" else q; l.horizontal_alignment = 1; l.autowrap_mode = TextServer.AUTOWRAP_WORD; l.custom_minimum_size.x = 720; v.add_child(l)
	for i in ops.size(): v.add_child(btn(ops[i], func(): pick[0] = i, 20, 720))
	_layer.add_child(v)
	if G.bot != "": await lv.wait(.3); Bot.snap(lv, "ask"); pick[0] = best
	while pick[0] < 0: await get_tree().process_frame
	v.queue_free(); await get_tree().process_frame; mouse(puz != null); G.thoi_noi()
	if ResourceLoader.exists(G.co_tieng("Bạn", ops[pick[0]])): await say("Bạn", ops[pick[0]])
	return pick[0]

func read(title: String, s: String, style := "paper") -> void:
	var p := PC.Reader.new(); p.title = title; p.body = s; p.style = style; G.sfx("paper"); await open(p)
func open(p: Puz) -> bool:
	if _tt: _tt.kill()
	_toast.modulate.a = 0
	puz = p; p.lv = lv; p.set_anchors_and_offsets_preset(15); _layer.add_child(p); mouse(true); p.modulate.a = 0; create_tween().tween_property(p, "modulate:a", 1.0, .25); _dot.visible = false; _prompt.visible = false
	if G.bot != "": p.bot_run()
	var ok: bool = await p.done
	p.queue_free(); puz = null; mouse(false); _dot.visible = true; _prompt.visible = true
	if _notes: notes(false)
	return ok

func notes(v: bool) -> void:
	if _notes: _notes.queue_free(); _notes = null; G.sfx("paper"); mouse(puz != null)
	if not v: return
	mouse(true); G.sfx("paper"); _notes = ColorRect.new(); _notes.color = Color(0, 0, 0, .86); _notes.set_anchors_and_offsets_preset(15); root.add_child(_notes)
	var h := HBoxContainer.new(); h.set_anchors_and_offsets_preset(15); h.offset_left = 60; h.offset_top = 50; h.offset_right = -60; h.offset_bottom = -50; h.add_theme_constant_override("separation", 30); _notes.add_child(h)
	var sc := ScrollContainer.new(); sc.custom_minimum_size.x = 360; h.add_child(sc); var left := VBoxContainer.new(); left.size_flags_horizontal = 3; sc.add_child(left)
	var t := Label.new(); lab(t, 28, GOLD, G.f_title); t.text = "Túi đồ & manh mối"; left.add_child(t)
	var bd := RichTextLabel.new(); bd.bbcode_enabled = true; bd.size_flags_horizontal = 3; bd.add_theme_font_override("normal_font", G.f_hand); bd.add_theme_font_override("bold_font", G.f_bold); bd.add_theme_font_size_override("normal_font_size", 25); bd.add_theme_font_size_override("bold_font_size", 22); bd.add_theme_color_override("default_color", Color(.16, .11, .09)); bd.add_theme_stylebox_override("normal", PC.to_giay("giay_tay", 60)); h.add_child(bd)
	bd.text = "Chọn một món bên trái để xem lại.\n\n[Tab] hoặc [Esc] để đóng." if lv.items.size() else "Túi đang trống."
	for k in lv.items:
		var it: Dictionary = lv.items[k]; left.add_child(btn(("✎ " if it.doc != "" else "") + it.name, func(): bd.text = "[b]%s[/b]\n\n%s%s" % [it.name, it.desc, ("\n\n" + it.doc) if it.doc != "" else ""], 18))

func pause(v: bool) -> void:
	paused = v; get_tree().paused = v
	if not v: root.get_node("Pause").free(); mouse(puz != null or _notes != null); return
	mouse(true); var c := ColorRect.new(); c.name = "Pause"; c.color = Color(0, 0, 0, .8); c.set_anchors_and_offsets_preset(15); root.add_child(c)
	var b := VBoxContainer.new(); b.set_anchors_and_offsets_preset(8); b.grow_horizontal = 2; b.grow_vertical = 2; b.add_theme_constant_override("separation", 12); c.add_child(b)
	var t := Label.new(); lab(t, 40, GOLD, G.f_title); t.text = "Tạm dừng"; t.horizontal_alignment = 1; b.add_child(t)
	b.add_child(btn("Tiếp tục", func(): pause(false), 22, 340)); settings(b); b.add_child(btn("Về màn hình chính", func(): get_tree().paused = false; lv.get_parent().menu(), 22, 340))
static func settings(b: VBoxContainer) -> void:
	for s in [["Âm lượng", "vol", 0.0, 1.0], ["Lồng tiếng", "voc", 0.0, 1.5], ["Độ nhạy chuột", "sens", .3, 2.5]]:
		var h := HBoxContainer.new(); var l := Label.new(); lab(l, 18); l.text = s[0]; l.custom_minimum_size.x = 150; h.add_child(l); var sl := HSlider.new(); sl.min_value = s[2]; sl.max_value = s[3]; sl.step = .05; sl.value = G.get(s[1]); sl.custom_minimum_size.x = 190; sl.size_flags_vertical = 4
		sl.value_changed.connect(func(x): G.set(s[1], x); G.apply_vol(); G.save()); h.add_child(sl); b.add_child(h)
	var c := btn("", func(): pass, 17, 250); var cap := func(): c.text = "Giảm hù doạ, chớp sáng: " + ("BẬT" if G.soft else "TẮT")
	cap.call(); c.pressed.connect(func(): G.soft = not G.soft; G.save(); cap.call()); b.add_child(c)
	if G.web: return
	var c2 := btn("", func(): pass, 17, 250); var cap2 := func(): c2.text = "Đồ hoạ: " + ("CAO" if G.gi else "NHẸ MÁY") + "  (từ lần vào phòng sau)"
	cap2.call(); c2.pressed.connect(func(): G.gi = not G.gi; G.save(); cap2.call()); b.add_child(c2)

func ending(ok: bool, s: String) -> void:
	mouse(true); G.music("", 0); bars(false); for n in [_goal, _bagbox, _dot, _clock]: n.visible = false
	var b := VBoxContainer.new(); b.set_anchors_and_offsets_preset(8); b.grow_horizontal = 2; b.grow_vertical = 2; b.add_theme_constant_override("separation", 18); b.modulate.a = 0
	var c := ColorRect.new(); c.color = Color(.01, .008, .012, .93); c.set_anchors_and_offsets_preset(15); add_child(c); c.add_child(b)
	var t := Label.new(); lab(t, 52, GOLD if ok else Color(.8, .15, .15), G.f_title); t.text = "CHIẾN THẮNG" if ok else "THUA CUỘC"; t.horizontal_alignment = 1; b.add_child(t)
	var l := Label.new(); lab(l, 21); l.text = s; l.autowrap_mode = TextServer.AUTOWRAP_WORD; l.custom_minimum_size.x = 980; l.horizontal_alignment = 1; b.add_child(l)
	if ok: var q := Label.new(); lab(q, 18, Color(.7, .68, .62)); q.text = "Thời gian %s   ·   %d gợi ý   ·   Đã ghi kỷ lục" % [G.fmt(3600 - lv.time_left), lv.hints_used]; q.horizontal_alignment = 1; b.add_child(q)
	if not ok: b.add_child(btn("Chơi lại", func(): lv.get_parent().play(lv.chapter), 22, 340))
	b.add_child(btn("Về màn hình chính", func(): lv.get_parent().menu(), 22, 340)); create_tween().tween_property(b, "modulate:a", 1.0, 1.5)
