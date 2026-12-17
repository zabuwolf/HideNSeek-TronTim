class_name PHns
## Câu đố riêng của phòng Trốn Tìm.

# Tô bút chì tìm vết hằn 4751
class Rub extends Puz:
	const S := 14.0
	var g := {}
	var lastm := Vector2.ZERO
	func setup() -> void: note = "Giữ chuột và tô bút chì lên trang giấy"
	func rub(p: Vector2) -> void:
		for x in range(-1, 2):
			for y in range(-1, 2):
				var c := Vector2i(((p + Vector2(x, y) * S) / S).floor())
				if absi(c.x) <= 16 and c.y >= -5 and c.y <= 6: g[c] = true
		if g.size() > 270: win(2.2)
	func tick(_d: float) -> void:
		if down and not over:
			var n := int(lastm.distance_to(m) / S) + 1
			for i in n: rub(lastm.lerp(m, i / float(n)))
			if lastm.distance_to(m) > 4 and randf() < .3: G.sfx("paper", -16, 1.6)
		lastm = m
	func paint() -> void:
		var pc := Color(.87, .84, .74)
		rc(Rect2(-330, -270, 660, 560), pc, 2)
		for i in 18: draw_line(Vector2(-300, -220 + i * 28), Vector2(300, -220 + i * 28), Color(.4, .5, .7, .25), 1)
		tx(Vector2(0, -225), "SỔ TÀI VỤ – trang cuối", 25, Color(.2, .15, .2), G.f_hand)
		tx(Vector2(0, -165), "(trang phía trên đã bị xé mất một mẩu)", 20, Color(.45, .3, .3), G.f_hand)
		for c in g:
			var h := fmod(absf(sin(c.x * 12.9 + c.y * 78.2) * 43758.5), 1.0)
			draw_rect(Rect2(Vector2(c) * S, Vector2(S, S)), Color(.38, .38, .4).lerp(pc, .12 + h * .22))
		# chữ cùng màu giấy: chỉ lộ ra khi nền xung quanh đã được tô
		for i in 4: tx(Vector2(-135 + i * 90, 8 + [4, -5, 3, -2][i]), "4751"[i], 104, pc, G.f_hand)
		draw_set_transform(size / 2 + m, -.6)
		draw_rect(Rect2(14, -6, 100, 12), Color(.85, .6, .15))
		draw_colored_polygon([Vector2.ZERO, Vector2(14, -6), Vector2(14, 6)], Color(.12, .1, .1))
		home()
	func solve() -> void:
		for y in range(-5, 7):
			for x in range(-16, 17): rub(Vector2(x + .5, y + .5) * S)
		await lv.wait(.4)
		Bot.snap(lv, "rubbed")

# Móc chìa qua khe gió
class Fish extends Puz:
	var tip := Vector2(-380, 0)
	var v := Vector2.ZERO
	var hook := false
	var kp := Vector2(330, -60)
	var drops := 0
	var fall := -1.0
	var auto := false
	func setup() -> void: note = "Đưa đầu ống chạm móc chìa, rồi kéo về khe gió bên trái. Chậm thôi, giật mạnh là rơi!"
	func tick(d: float) -> void:
		if over: return
		if auto: m = m.move_toward(Vector2(-470, 0), 300 * d) if hook else Vector2(330, -60)
		var to := Vector2(clampf(m.x, -490, 420), clampf(m.y, -200, 200)) + Vector2(sin(t * 2.1), cos(t * 2.9)) * 10
		v = v.lerp((to - tip) * 3.2, 1 - exp(-5 * d))
		tip += v * d
		if fall >= 0:
			fall += d
			kp.y += fall * 900 * d
			if fall > .7:
				fall = -1
				kp = Vector2(330, -60)
		elif hook:
			kp = tip + Vector2(6, 12)
			if v.length() > 620:
				hook = false
				fall = 0
				drops += 1
				G.sfx("beads", -8, 1.7)
				bad()
			elif tip.x < -400: win(.6)
		elif tip.distance_to(kp) < 22:
			hook = true
			G.sfx("tick")
		if drops >= 5:
			note = "Bảo vệ lẩm bẩm, đá chùm chìa văng về phía khe gió..."
			win(1.8)
	func paint() -> void:
		rc(Rect2(-530, -260, 1020, 530), Color(.08, .065, .05), 6)
		anh("phong_bv_d.jpg", Rect2(-520, -250, 1000, 510))
		rc(Rect2(270, -112, 120, 44), Color(.3, .19, .11), 3)
		draw_circle(Vector2(330, -60), 70, Color(1, .85, .5, .1 + .06 * sin(t * 3)))
		for q in 5: draw_line(Vector2(286 + q * 22, -92), Vector2(286 + q * 22, -80), Color(.7, .7, .68), 4)
		tx(Vector2(-190 + sin(t) * 6, -60 - fmod(t * 14, 40)), "z", 26, Color(.6, .6, .7, .7))
		rc(Rect2(-545, -90, 60, 190), Color(.16, .16, .17), 4, Color(.4, .4, .4), 2)
		for i in 6: draw_line(Vector2(-540, -74 + i * 32), Vector2(-490, -74 + i * 32), Color(.4, .4, .4), 4)
		var a := Vector2(-520, 20)
		draw_line(a, tip, Color(.35, .4, .42), 15, true)
		draw_line(a + Vector2(0, -3), tip + Vector2(0, -3), Color(.65, .7, .72), 4, true)
		draw_arc(tip, 12, -.6, 2.4, 14, Color(.7, .7, .7), 4, true)
		var kc := Color(.9, .72, .3)
		draw_arc(kp, 11, 0, TAU, 20, kc, 3, true)
		draw_line(kp + Vector2(0, 11), kp + Vector2(0, 48), kc, 5)
		for y in [40, 47]: draw_line(kp + Vector2(0, y), kp + Vector2(11, y), kc, 5)
		if hook:
			var q := clampf(v.length() / 620, 0, 1)
			rc(Rect2(-120, 215, 240, 14), Color(.1, .1, .1), 4)
			rc(Rect2(-120, 215, maxf(8, 240 * q), 14), Color(.3, .8, .3).lerp(Color(.9, .1, .1), q), 4)
			tx(Vector2(-165, 222), "Lực giật", 16)
	func solve() -> void:
		auto = true
		while not hook: await lv.get_tree().process_frame
		await lv.wait(.6)
		Bot.snap(lv, "fish")

# Bảng điện: nối cặp có tổng đúng, 3 lượt trong 3 phút
class Wires extends Puz:
	const R := [[12, [3, 7, 5], [5, 9, 7]], [15, [8, 6, 11], [4, 7, 9]], [21, [12, 4, 16, 9], [5, 17, 12, 9]]]
	const CO := [Color(.85, .2, .15), Color(.2, .5, .9), Color(.95, .8, .2), Color(.3, .75, .35)]
	var w := {}
	func setup() -> void: note = "Nối mỗi cọc trái với một cọc phải. Tổng của từng lượt ghi trên bảng điện ngoài sân · [Esc] rời bảng"
	func rd() -> int: return lv.flags.get("round", 0)
	func lp(i: int) -> Vector2: return Vector2(-210, -110 + i * 95)
	func rp(i: int) -> Vector2: return Vector2(210, -110 + i * 95)
	func pickl(i: int) -> void:
		w.erase(i)
		sel = i
		G.sfx("tick")
	func pickr(j: int) -> void:
		if sel == null: return
		for k in w.keys():
			if w[k] == j: w.erase(k)
		w[sel] = j
		sel = null
		G.sfx("unlock", -6)
		var r: Array = R[rd()]
		if w.size() < r[1].size(): return
		G.sfx("electric")
		for k in w:
			if r[1][k] + r[2][w[k]] != r[0]:
				bad()
				w.clear()
				lv.flags.wire_t -= 15
				return
		if rd() == 2:
			win(1.2)
			return
		lv.flags.round = rd() + 1
		w.clear()
		G.sfx("success")
	func release() -> void:
		if sel == null: return
		for j in R[rd()][2].size():
			if m.distance_to(rp(j)) < 40:
				pickr(j)
				return
	func paint() -> void:
		var r: Array = R[rd()]
		var T: float = lv.flags.get("wire_t", 180.0)
		rc(Rect2(-400, -285, 800, 580), Color(.2, .23, .22), 8, Color(.42, .45, .42), 4)
		rc(Rect2(-110, -268, 220, 56), Color(.05, .02, .02), 5)
		tx(Vector2(0, -240), G.fmt(maxf(T, 0)), 36, Color(1, .25, .15) if T < 30 and fmod(t, .6) < .3 else Color(1, .5, .25), G.f_bold)
		for i in 3: draw_circle(Vector2(-30 + i * 30, -188), 9, Color(.3, 1, .4) if i < rd() or over else Color(.12, .2, .14))
		tx(Vector2(-300, -240), "LƯỢT %d/3" % (rd() + 1), 24, GOLD, G.f_bold)
		for s in 2:
			for i in r[1].size():
				var p := lp(i) if s == 0 else rp(i)
				var q := p + Vector2(-75 if s == 0 else 75, 0)
				rc(cr(q, Vector2(68, 54)), Color(.85, .83, .75), 4)
				tx(q, str(r[s + 1][i]), 30, Color(.1, .1, .1), G.f_bold)
				draw_circle(p, 24, Color(.5, .42, .2))
				draw_circle(p, 13, Color(.05, .05, .05))
				hot(cr(p + Vector2(-30 if s == 0 else 30, 0), Vector2(150, 70)), pickl.bind(i) if s == 0 else pickr.bind(i))
		for k in w: wire(lp(k), rp(w[k]), CO[k])
		if sel != null: wire(lp(sel), m, CO[sel])
	func wire(a: Vector2, b: Vector2, c: Color) -> void:
		var pts: PackedVector2Array = []
		for i in 25:
			var q := i / 24.0
			pts.append(a.lerp(b, q) + Vector2(0, sin(q * PI) * (46 + sin(t * 2) * 3)))
		draw_polyline(pts, c.darkened(.5), 13, true)
		draw_polyline(pts, c, 8, true)
		for e in [a, b]: draw_circle(e, 11, c)
	func solve() -> void:
		for k in 3:
			var r: Array = R[rd()]
			for i in r[1].size():
				for j in r[2].size():
					if r[1][i] + r[2][j] == r[0] and not j in w.values() and not over:
						pickl(i)
						pickr(j)
						await lv.wait(.3)
						if k == 2 and i == 1: Bot.snap(lv, "wires")
						break

# Xếp chỗ lớp 5A theo lời cô dặn
class Seats extends Puz:
	const N := ["An", "Bình", "Chi", "Dũng", "Hà", "Long"]
	const A := [2, 0, 4, 5, 1, 3]
	const CL := ["· Chi cận thị, ngồi bàn đầu sát cửa sổ.", "· An ngồi ngay phía trên Bình.", "· Hà ngồi ngay phía trên Dũng.", "· Long không được ngồi cạnh Dũng,", "   hai bạn hay nói chuyện riêng."]
	var at := [-1, -1, -1, -1, -1, -1]
	func setup() -> void: note = "Chọn tên rồi bấm vào chỗ ngồi"
	func sp(i: int) -> Vector2: return Vector2(-380 + (i % 3) * 165, -50 + (i / 3) * 150)
	func pick(i: int) -> void:
		sel = i
		G.sfx("tick")
	func drop(i: int) -> void:
		if sel == null:
			at[i] = -1
			return
		at[i] = sel
		sel = null
		G.sfx("knock", -16)
		if at == A: win()
		elif not -1 in at: bad()
	func paint() -> void:
		rc(Rect2(-490, -260, 560, 90), Color(.08, .2, .14), 4, Color(.4, .28, .16), 6)
		tx(Vector2(-210, -215), "BẢNG", 30, Color(.85, .9, .85), G.f_hand)
		rc(Rect2(-520, -130, 16, 310), Color(.35, .5, .65), 2)
		draw_set_transform(size / 2 + Vector2(-545, 20), -PI / 2)
		tx(Vector2.ZERO, "cửa sổ", 18, Color(.7, .8, .9))
		home()
		for i in 6:
			var r := cr(sp(i), Vector2(140, 100))
			var h := hot(r, drop.bind(i))
			rc(r, Color(.55, .38, .22) if h else Color(.45, .3, .17), 5, Color(.25, .16, .1), 3)
			if at[i] >= 0: tx(sp(i), N[at[i]], 32, Color(1, .95, .85), G.f_hand)
		rc(Rect2(120, -260, 440, 300), Color(.88, .85, .75), 3)
		tx(Vector2(340, -226), "Sơ đồ lớp 5A – cô dặn:", 25, RED, G.f_hand)
		for i in 5: draw_string(G.f_hand, Vector2(140, -172 + i * 40), CL[i], 0, -1, 25, Color(.15, .12, .25))
		for i in 6:
			if i in at: continue
			var p := Vector2(220 + (i % 3) * 120, 100 + (i / 3) * 60)
			bt(p, N[i], pick.bind(i), 108)
			if sel == i: draw_rect(cr(p, Vector2(108, 44)), GOLD, false, 3)
	func solve() -> void:
		for i in 6:
			pick(A[i])
			drop(i)
			await lv.wait(.2)

# Bảng quy hoạch trường: tìm toạ độ 3-C
class Plan extends Puz:
	const ROOMS := [["LỚP 5A", Rect2(0, 0, 250, 125)], ["TÀI VỤ", Rect2(250, 0, 125, 125)], ["KHO CŨ", Rect2(375, 0, 125, 125)], ["BẢO VỆ", Rect2(625, 250, 125, 125)], ["CỔNG", Rect2(125, 470, 250, 30)], ["GHẾ ĐÁ", Rect2(530, 400, 80, 34)]]
	var okc := Vector2i(2, 2)
	var last := Vector2i(-1, -1)
	func setup() -> void: note = "Chọn ô toạ độ của điểm hẹn"
	func pick(c: Vector2i) -> void:
		last = c
		if c == okc: win()
		else: bad()
	func paint() -> void:
		var o := Vector2(-375, -225)
		var s := 125.0
		rc(Rect2(o - Vector2(50, 50), Vector2(850, 575)), Color(.82, .8, .7), 4, Color(.35, .25, .15), 6)
		for r in ROOMS:
			var q := Rect2(o + r[1].position, r[1].size)
			draw_rect(q, Color(.62, .68, .72))
			draw_rect(q, Color(.2, .2, .3), false, 3)
			tx(q.get_center(), r[0], 17, Color(.15, .15, .3), G.f_bold)
		draw_circle(o + Vector2(312, 312), 44, Color(.35, .55, .3))
		draw_circle(o + Vector2(312, 312), 12, Color(.35, .22, .12))
		for x in 6: tx(o + Vector2(x * s + s / 2, -24), str(x + 1), 24, RED, G.f_bold)
		for y in 4: tx(o + Vector2(-24, y * s + s / 2), "ABCD"[y], 24, RED, G.f_bold)
		for x in 6:
			for y in 4:
				var q := Rect2(o + Vector2(x, y) * s, Vector2(s, s))
				var h := hot(q, pick.bind(Vector2i(x, y)))
				draw_rect(q, Color(.7, .1, .1, .35), false, 1)
				if h or last == Vector2i(x, y): draw_rect(q, Color(.9, .6, .1, .3))
	func solve() -> void: pick(okc)

# Bày bàn lễ cầu siêu
class Altar extends Puz:
	const I := [["Áo sơ mi trắng", 0], ["Niệm châu", 1], ["Vòng cháy", 0], ["Gỗ khắc hoa sen", 2], ["Xu bạc (trời)", 1], ["Lá bùa", 3], ["Bản kiểm điểm", 0], ["Xu vàng (đất)", 1], ["Vòng cháy", 0], ["Lá bùa", 3]]
	const Z := [["BÊN TẢ", Vector2(-350, -50)], ["BÊN HỮU", Vector2(350, -50)], ["CHÍNH GIỮA", Vector2(0, -130)], ["PHÍA DƯỚI", Vector2(0, 30)]]
	var at := []
	func setup() -> void:
		at.resize(I.size())
		at.fill(-1)
		note = "Chọn món đồ rồi đặt lên bàn, theo lời dặn trong sách cầu siêu ([Tab] để đọc lại)"
	func pick(i: int) -> void:
		sel = i
		G.sfx("tick")
	func drop(z: int) -> void:
		if sel == null: return
		at[sel] = z
		sel = null
		G.sfx("knock", -14)
		if -1 in at: return
		var wrong := 0
		for i in I.size():
			if at[i] != I[i][1]:
				at[i] = -1
				wrong += 1
		if wrong: bad()
		else: win()
	func paint() -> void:
		rc(Rect2(-570, -280, 1140, 420), Color(.3, .035, .03), 6); draw_texture_rect_region(VN.tx("ban.jpg"), Rect2(-566, -276, 1132, 412), Rect2(0, 0, 1024, 372), Color(.62, .07, .06))
		draw_rect(Rect2(-566, 122, 1132, 12), Color(.75, .52, .18))
		for z in 4:
			var r := cr(Z[z][1], Vector2(330, 270) if z < 2 else Vector2(310, 130))
			var h := hot(r, drop.bind(z))
			rc(r, Color(.4, .1, .08) if h and sel != null else Color(.27, .07, .06), 6, Color(.7, .5, .2), 2)
			tx(Vector2(r.get_center().x, r.position.y + 20), Z[z][0], 18, GOLD, G.f_bold)
			var k := 0
			for i in I.size():
				if at[i] == z:
					tx(Vector2(r.get_center().x, r.position.y + 54 + k * 34), I[i][0], 24, Color(.95, .9, .8), G.f_hand)
					k += 1
		for s in [-1, 1]:
			draw_rect(Rect2(172 * s - 6, -250, 12, 60), Color(.7, .08, .06))
			draw_circle(Vector2(172 * s, -258 + sin(t * 9 + s) * 2), 8, Color(1, .75, .35))
			draw_circle(Vector2(172 * s, -258), 24, Color(1, .6, .2, .16))
		var n := 0
		for i in I.size():
			if at[i] >= 0: continue
			var p := Vector2(-448 + (n % 5) * 224, 190 + (n / 5) * 56)
			bt(p, I[i][0], pick.bind(i), 210)
			if sel == i: draw_rect(cr(p, Vector2(210, 44)), GOLD, false, 3)
			n += 1
	func solve() -> void:
		for i in I.size():
			pick(i)
			drop(I[i][1])
			await lv.wait(.12)
