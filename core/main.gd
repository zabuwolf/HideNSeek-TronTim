extends Node
## Màn hình chính của một game. Thông tin riêng từng game nằm ở res://game/info.gd.
const I := preload("res://game/info.gd")
var cur: Node
var nen: Level          # căn phòng thật chạy phía sau màn hình chính

func _ready() -> void:
	if G.bot != "": get_tree().root.set_disable_input(true)      # máy tự chơi: bỏ qua chuột, phím thật
	if G.bot == "check":
		for d in ["core", "game"]:
			for f in DirAccess.get_files_at("res://" + d):
				if f.ends_with(".gd"): load("res://%s/%s" % [d, f])
		get_tree().quit()
		return
	if G.bot.begins_with(I.MA): play(I.MA)
	elif G.bot in ["viewer", "xem_do", "chandung", "anh_do"]: play("viewer" if G.bot in ["chandung", "anh_do"] else G.bot)
	else: menu()

func clear() -> void:
	get_tree().paused = false
	Engine.time_scale = 1
	G.stop_all()
	for n in [cur, nen]:
		if n and is_instance_valid(n):
			remove_child(n)
			n.queue_free()
	cur = null
	nen = null

func play(k: String) -> void:
	clear()
	var cho := ColorRect.new()      # màn chờ trong lúc dựng phòng và tính ánh sáng
	cho.color = Color.BLACK
	cho.set_anchors_and_offsets_preset(15)
	var lb := UI.lab(Label.new(), 22, Color(.8, .7, .55), G.f_hand)
	lb.text = "Đang mở cửa…"
	lb.set_anchors_and_offsets_preset(15)
	lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lb.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cho.add_child(lb)
	add_child(cho)
	for i in 3: await get_tree().process_frame
	cho.queue_free()
	var l: Level = load("res://%s/%s.gd" % ["core" if k in ["viewer", "xem_do"] else "game", k]).new()
	l.chapter = k
	cur = l
	if G.bot != "": l.finished.connect(_bot_end.bind(l))
	add_child(l)

func _bot_end(w: bool, l: Level) -> void:
	print("BOT_RESULT ", l.chapter, " win=", w, " time=", G.fmt(3600 - l.time_left))
	await get_tree().create_timer(14).timeout
	Bot.snap(l, "ending")
	await get_tree().create_timer(2).timeout
	get_tree().quit(0 if w else 1)

func menu() -> void:
	clear()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	G.music("bg1", -12)
	nen = load("res://game/%s.gd" % I.MA).new()
	nen.demo = true
	add_child(nen)
	cur = CanvasLayer.new()
	cur.layer = 20
	cur.add_child(Bia.new())
	add_child(cur)
	if G.bot == "menu":
		for i in 3:
			await get_tree().create_timer(4.0 if i == 0 else 15.2).timeout
			get_viewport().get_texture().get_image().save_jpg(G.shots + "/menu%d.jpg" % i)
		get_tree().quit()

class Bia extends Control:
	func _ready() -> void:
		set_anchors_and_offsets_preset(15)
		var g := Gradient.new()
		g.colors = [Color(0, 0, 0, .93), Color(0, 0, 0, .62), Color(0, 0, 0, 0)]
		g.offsets = [0, .34, .72]
		var gt := GradientTexture2D.new()
		gt.gradient = g
		var bg := TextureRect.new()
		bg.texture = gt
		bg.set_anchors_and_offsets_preset(15)
		bg.mouse_filter = 2
		add_child(bg)
		var v := VBoxContainer.new()
		v.set_anchors_and_offsets_preset(9)
		v.offset_left = 72
		v.offset_right = 552
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		v.add_theme_constant_override("separation", 12)
		add_child(v)
		for s in [[I.DIA, 18, UI.GOLD, G.f_bold], [I.TEN, 78, Color(.95, .9, .8), G.f_title], [I.MO_TA, 19, Color(.84, .81, .76), null], [I.KHO + ("     Kỷ lục " + G.fmt(G.best[I.MA]) if G.best.has(I.MA) else ""), 17, UI.GOLD, null]]:
			var l := UI.lab(Label.new(), s[1], s[2], s[3])
			l.text = s[0]
			if s[0] != I.TEN: l.autowrap_mode = TextServer.AUTOWRAP_WORD
			v.add_child(l)
		var kc := Control.new()
		kc.custom_minimum_size.y = 10
		v.add_child(kc)
		var main := get_parent().get_parent()
		var b := UI.btn("Vào phòng", func(): G.sfx("door_open"); main.play(I.MA), 25, 320)
		v.add_child(b)
		for q in [["Cách chơi", help], ["Cài đặt", opts], ["Ghi công", nguon], ["Thoát", func(): get_tree().quit()]]:
			if not (G.web and q[0] == "Thoát"): v.add_child(UI.btn(q[0], q[1], 19, 320))
		for c in v.get_children():
			if c is Button: c.size_flags_horizontal = SIZE_SHRINK_BEGIN
		b.grab_focus()
		var w := UI.lab(Label.new(), 15, Color(.72, .69, .65))
		w.autowrap_mode = TextServer.AUTOWRAP_WORD
		w.text = I.CANH_BAO
		v.add_child(w)
		modulate.a = 0
		create_tween().tween_property(self, "modulate:a", 1.0, 1.2)
	func tam_che() -> VBoxContainer:
		var c := ColorRect.new()
		c.color = Color(.01, .01, .015, .94)
		c.set_anchors_and_offsets_preset(15)
		add_child(c)
		var v := VBoxContainer.new()
		v.set_anchors_and_offsets_preset(8)
		v.grow_horizontal = 2
		v.grow_vertical = 2
		v.add_theme_constant_override("separation", 14)
		c.add_child(v)
		return v
	func opts() -> void:
		var v := tam_che()
		var t := UI.lab(Label.new(), 40, UI.GOLD, G.f_title)
		t.text = "Cài đặt"
		v.add_child(t)
		UI.settings(v)
		v.add_child(UI.btn("Xong", func(): v.get_parent().queue_free(), 20, 340))
	func nguon() -> void:
		var v := tam_che()
		var t := UI.lab(Label.new(), 40, UI.GOLD, G.f_title)
		t.text = "Ghi công"
		v.add_child(t)
		var l := UI.lab(Label.new(), 18, Color(.84, .81, .76))
		l.custom_minimum_size.x = 760
		l.autowrap_mode = TextServer.AUTOWRAP_WORD
		l.text = I.GHI_CONG
		v.add_child(l)
		v.add_child(UI.btn("Xong", func(): v.get_parent().queue_free(), 20, 340))
	func help() -> void:
		var v := tam_che()
		var t := UI.lab(Label.new(), 40, UI.GOLD, G.f_title)
		t.text = "Cách chơi"
		v.add_child(t)
		var gr := GridContainer.new()
		gr.columns = 2
		gr.add_theme_constant_override("h_separation", 34)
		gr.add_theme_constant_override("v_separation", 9)
		v.add_child(gr)
		for s in [["W A S D", "di chuyển"], ["Shift", "đi nhanh"], ["C" if G.web else "Ctrl", "cúi người"], ["E / chuột trái", "tương tác"], ["F", "đèn pin"], ["Tab", "túi đồ và giấy tờ đã nhặt"], ["H", "gợi ý, mỗi lần trừ 1 phút"], ["Esc", "tạm dừng"]]:
			for k in 2:
				var l := UI.lab(Label.new(), 20, UI.GOLD if k == 0 else Color(.9, .88, .84), G.f_bold if k == 0 else null)
				l.text = s[k]
				gr.add_child(l)
		var n := UI.lab(Label.new(), 19, Color(.84, .81, .76))
		n.custom_minimum_size.x = 620
		n.autowrap_mode = TextServer.AUTOWRAP_WORD
		n.text = "Bạn có 60 phút để thoát ra. Đọc kỹ mọi thứ nhặt được, câu trả lời luôn nằm trong phòng.\nKhoá số: xoay con lăn rồi bấm vào còng để nhấc."
		v.add_child(n)
		v.add_child(UI.btn("Đã hiểu", func(): v.get_parent().queue_free(), 20, 340))
