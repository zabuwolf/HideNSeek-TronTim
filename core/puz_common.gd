class_name PC
## Câu đố dùng chung: đọc giấy, khoá số xoay (ngang/dọc), bàn phím số, nhập chữ.

static func to_giay(n: String, pad := 60) -> StyleBoxTexture:
	var s := StyleBoxTexture.new(); s.texture = VN.tx(n + ".png"); s.set_texture_margin_all(70); s.set_content_margin_all(pad); s.set_expand_margin_all(14); return s
class Reader extends Puz:
	var body := ""
	var style := "paper"
	func setup() -> void:
		var c: Array = {"paper": [Color(.86, .81, .68), Color(.16, .1, .08), G.f_hand, 26], "type": [Color(.9, .9, .87), Color(.1, .1, .12), G.f_body, 19], "news": [Color(.74, .72, .66), Color(.08, .08, .08), G.f_body, 19], "blood": [Color(.72, .66, .56), Color(.5, .02, .02), G.f_hand, 34], "burn": [Color(.4, .31, .22), Color(.08, .04, .02), G.f_hand, 27]}[style]
		var r := RichTextLabel.new()
		r.bbcode_enabled = true
		r.fit_content = true
		r.custom_minimum_size = Vector2(700, 0)
		r.mouse_filter = MOUSE_FILTER_IGNORE
		r.text = ("[font_size=%d][center][b]%s[/b][/center][/font_size]\n\n" % [c[3] + 6, title] if title != "" else "") + body
		for k in ["normal_font", "italics_font"]: r.add_theme_font_override(k, c[2])
		r.add_theme_font_override("bold_font", G.f_title if style != "paper" else G.f_hand)
		for k in ["normal", "bold", "italics"]: r.add_theme_font_size_override(k + "_font_size", c[3])
		r.add_theme_color_override("default_color", c[1])
		var p := PanelContainer.new()
		var s := PC.to_giay({"paper": "giay_tay", "type": "giay_may", "news": "giay_bao", "blood": "giay_mau", "burn": "giay_chay"}[style], 58)
		p.add_theme_stylebox_override("panel", s)
		p.add_child(r)
		p.set_anchors_and_offsets_preset(8)
		p.grow_horizontal = 2
		p.grow_vertical = 2
		p.mouse_filter = MOUSE_FILTER_IGNORE
		p.rotation = -.008
		add_child(p)
		title = ""
		note = "Bấm chuột hoặc [E] để cất đi"
	func press() -> void:
		if t > .3: close(true)
	func key(c: int) -> void:
		if t > .3 and c in [KEY_E, KEY_SPACE, KEY_ENTER]: close(true)
	func bot_run() -> void:
		await lv.wait(.7)
		Bot.snap(lv, "doc")
		await lv.wait(.2)
		close(true)

class Dial extends Puz:
	var code := ""
	var val := []
	var sh := []
	var vert := false
	var lift := 0.0
	func setup() -> void:
		for i in code.length():
			val.append(randi() % 10 if G.bot == "" else 0)
			sh.append(float(val[i]))
		note = "Bấm hai nửa con lăn (hoặc lăn chuột) để xoay · Bấm vào còng khoá để nhấc"
	func tick(d: float) -> void:
		for i in val.size(): sh[i] = lerpf(sh[i], val[i], 1 - exp(-14 * d))
	func spin(i: int, d: int) -> void:
		val[i] += d
		G.sfx("tick")
	func wsz() -> Vector2: return Vector2(170, 58) if vert else Vector2(76, 140)
	func wp(i: int) -> Vector2: return Vector2(0, -10 + i * 70) if vert else Vector2((i - (val.size() - 1) / 2.0) * 92, 80)
	func wheel(d: int) -> void:
		for i in val.size():
			if cr(wp(i), wsz()).has_point(m): spin(i, d)
	func test() -> void:
		var s := ""
		for v in val: s += str(posmod(v, 10))
		var tw := create_tween()
		if s == code:
			G.sfx("unlock")
			tw.tween_property(self, "lift", 46.0, .35)
			win(1.1)
		else:
			bad()
			G.sfx("locked")
			tw.tween_property(self, "lift", 7.0, .07)
			tw.tween_property(self, "lift", 0.0, .2)
	func paint() -> void:
		var w := 250.0 if vert else val.size() * 92 + 50.0
		var top := -70.0 if vert else -10.0
		hot(Rect2(-95, top - 170 - lift, 190, 168), test)
		var sc := Vector2(0, top - 78 - lift)
		draw_rect(Rect2(-87, sc.y, 26, 82 + lift), Color(.62, .64, .68))
		draw_rect(Rect2(61, sc.y, 26, 82), Color(.62, .64, .68))
		draw_arc(sc, 74, PI, TAU, 40, Color(.62, .64, .68), 26, true)
		draw_arc(sc, 79, PI, TAU, 40, Color(.9, .92, .95), 5, true)
		var b := Rect2(-w / 2.0, top, w, 340 if vert else 190)
		kl(b, Color(.5, .37, .16), 20)
		for q in [Vector2(b.position.x + 16, b.position.y + 16), Vector2(b.end.x - 16, b.position.y + 16), Vector2(b.position.x + 16, b.end.y - 16), b.end - Vector2(16, 16)]: draw_circle(q, 5, Color(.25, .18, .08)); draw_circle(q - Vector2(1, 1), 3.4, Color(.75, .6, .32))
		for i in val.size():
			var p := wp(i)
			var r := cr(p, wsz())
			rc(r, Color(.07, .07, .08), 8)
			for k in range(-2, 3):
				var n: float = roundf(sh[i]) + k
				var of: float = n - sh[i]
				var q := p + (Vector2(of * 52, 0) if vert else Vector2(0, -of * 46))
				if r.has_point(q): tx(q, str(posmod(int(n), 10)), int(40 * (1 - absf(of) * .25)), Color(.95, .93, .86, clampf(1 - absf(of) * .62, 0, 1)), G.f_bold)
			draw_rect(r, Color(.75, .6, .35, .5), false, 2)
			if vert:
				hot(Rect2(r.position, r.size / Vector2(2, 1)), spin.bind(i, -1))
				hot(Rect2(r.position + Vector2(r.size.x / 2, 0), r.size / Vector2(2, 1)), spin.bind(i, 1))
			else:
				hot(Rect2(r.position, r.size / Vector2(1, 2)), spin.bind(i, 1))
				hot(Rect2(r.position + Vector2(0, r.size.y / 2), r.size / Vector2(1, 2)), spin.bind(i, -1))
		if vert:
			draw_rect(Rect2(-18, top + 24, 36, 290), Color(1, .85, .5, .1))
			tx(Vector2(0, top + 14), "▼", 15, GOLD)
		else:
			draw_rect(Rect2(-w / 2.0 + 8, 56, w - 16, 48), Color(1, .85, .5, .08))
			for s in [-1, 1]: draw_colored_polygon([Vector2(w / 2 * s - 18 * s, 80), Vector2(w / 2 * s - 3 * s, 70), Vector2(w / 2 * s - 3 * s, 90)], GOLD)
	func solve() -> void:
		for i in code.length():
			for k in int(code[i]):
				spin(i, 1)
				await lv.wait(.05)
		await lv.wait(.4)
		Bot.snap(lv, "dial")
		test()

class Pad extends Puz:
	var code := ""
	var buf := ""
	var lines: Array = []
	var okk := false
	func setup() -> void: note = "Nhập mã rồi bấm #"
	func put(c: String) -> void:
		if over: return
		G.sfx("beep", 0, 1.0 if c in "*#" else .9 + int(c) * .03)
		if c == "*": buf = ""
		elif c == "#":
			if buf == code:
				okk = true
				win()
			else:
				buf = ""
				bad()
		elif buf.length() < code.length() + 2: buf += c
	func key(c: int) -> void:
		if c >= KEY_0 and c <= KEY_9: put(str(c - KEY_0))
		elif c >= KEY_KP_0 and c <= KEY_KP_9: put(str(c - KEY_KP_0))
		elif c in [KEY_ENTER, KEY_KP_ENTER]: put("#")
		elif c == KEY_BACKSPACE: put("*")
	func paint() -> void:
		var r := Rect2(-165, -220, 330, 520)
		kl(r, Color(.3, .32, .33), 16)
		rc(Rect2(-140, -195, 280, 84), Color(.02, .09, .07) if not okk else Color(.05, .3, .1), 6, Color(.1, .25, .2), 2)
		tx(Vector2(0, -153), buf if buf != "" else "_ ".repeat(code.length()).strip_edges(), 42, Color(.35, 1, .7) if shk <= 0 else Color(1, .3, .25), G.f_bold)
		for i in lines.size(): tx(Vector2(0, -282 + i * 26), lines[i], 19, Color(.8, .85, .88))
		for i in 12:
			var ch: String = "123456789*0#"[i]
			var p := Vector2(-92 + (i % 3) * 92, -58 + (i / 3) * 88)
			var q := cr(p, Vector2(80, 74))
			var h := hot(q, put.bind(ch))
			rc(q, Color(.3, .32, .35) if h else Color(.2, .21, .23), 9, Color(.45, .47, .5), 1)
			tx(p, ch, 34, Color(.95, .95, .95), G.f_bold)
	func solve() -> void:
		for c in code + "#":
			put(c)
			await lv.wait(.12)

class Word extends Puz:
	var ans: Array = []
	var body := ""
	var le := LineEdit.new()
	var voice := false
	func setup() -> void:
		typing = true
		le.set_anchors_and_offsets_preset(8)
		le.offset_left = -280
		le.offset_right = 280
		le.offset_top = 130
		le.offset_bottom = 186
		le.alignment = HORIZONTAL_ALIGNMENT_CENTER
		le.add_theme_font_override("font", G.f_bold)
		le.add_theme_font_size_override("font_size", 26)
		le.add_theme_stylebox_override("normal", UI.sb(Color(.06, .05, .05), 5, GOLD, 1))
		le.placeholder_text = "gõ ở đây, có dấu hay không đều được"
		add_child(le)
		le.grab_focus.call_deferred()
		le.text_submitted.connect(func(_s): check())
		note = "[Enter] để " + ("hô to" if voice else "trả lời")
	func check() -> void:
		if over: return
		if G.plain(le.text) in ans:
			le.editable = false
			win()
		else: bad()
	func paint() -> void:
		var ls := body.split("\n")
		for i in ls.size(): tx(Vector2(0, -230 + i * 38), ls[i], 25, Color(.9, .87, .8), G.f_hand)
		bt(Vector2(0, 232), "Hô to" if voice else "Trả lời", check)
	func solve() -> void:
		le.text = ans[0]
		await lv.wait(.4)
		check()

static func dial(code: String, title: String, vert := false) -> Puz:
	var p := Dial.new()
	p.code = code
	p.title = title
	p.vert = vert
	return p
static func pad(code: String, title: String, lines := []) -> Puz:
	var p := Pad.new()
	p.code = code
	p.title = title
	p.lines = lines
	return p
static func word(ans: Array, title: String, body: String, voice := false) -> Puz:
	var p := Word.new()
	p.ans = ans
	p.title = title
	p.body = body
	p.voice = voice
	return p
