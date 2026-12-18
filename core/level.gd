class_name Level extends Node3D
## Khung chung của một phòng chơi: dựng cảnh, tương tác, đạo cụ, đạo diễn doạ ma/cutscene.
signal finished(win: bool)
const H := 2.9
var ui: UI
var pl: Player
var flags := {}
var items := {}
var busy := 0
var time_left := 3600.0
var running := false
var hints: Array = []
var hint_i := 0
var hints_used := 0
var acts := {}
var lamps: Array = []          # [Light3D, năng lượng gốc, nhấp nháy]
var dimv := 1.0
var env: Environment
var ccam := Camera3D.new()
var flash := DirectionalLight3D.new()
var steps: Array = []          # kịch bản bot kiểm thử
var chapter := ""
var _mats := {}
var bot: Bot
var zones: Array = []          # [AABB, Callable] chạy một lần khi người chơi bước vào

var demo := false             # làm nền cho màn hình tiêu đề
var goc: Array = []           # các góc máy nền [từ, tới, nhìn]
func build() -> void: pass
func start() -> void: pass

func _ready() -> void:
	env = Environment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = Color(.004, .005, .009)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color(.45, .52, .7); env.ambient_light_energy = .34
	env.tonemap_mode = Environment.TONE_MAPPER_AGX; env.tonemap_exposure = 1.5; env.glow_enabled = true; env.glow_intensity = .5; env.glow_bloom = .03
	env.adjustment_enabled = true; env.adjustment_contrast = 1.12; env.adjustment_saturation = 1.12
	env.ssao_enabled = true; env.ssao_intensity = 2.2; env.ssao_radius = .7; env.ssao_power = 1.4; env.ssil_enabled = G.gi; env.ssil_intensity = .7; env.ssr_enabled = G.gi; env.ssr_max_steps = 48
	env.volumetric_fog_enabled = true; env.volumetric_fog_density = .018; env.volumetric_fog_albedo = Color(.7, .75, .85); env.volumetric_fog_length = 22; env.volumetric_fog_ambient_inject = .2
	var we := WorldEnvironment.new(); we.environment = env; add_child(we)
	flash.light_energy = 0; flash.light_color = Color(.75, .85, 1); flash.rotation_degrees = Vector3(-48, 35, 0); flash.shadow_enabled = false; add_child(flash)
	add_child(ccam); ccam.fov = 60; ccam.near = .03
	ui = UI.new(); ui.lv = self; add_child(ui)
	pl = Player.new(); pl.lv = self; add_child(pl)
	build()
	_gi()
	for l in lamps: l[1] = l[0].light_energy
	if demo: _nen(); return
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	busy += 1
	await wait(.3)
	await start()
	busy -= 1; running = true
	if G.bot != "": bot = Bot.new(); bot.run(self)

func _nen() -> void:
	ui.visible = false; pl.lock = 99; pl.process_mode = PROCESS_MODE_DISABLED; var i := 0
	while is_inside_tree():
		var g: Array = goc[i % goc.size()]; i += 1; shot(g[0], g[2]); var tr := Transform3D(Basis(), g[1]).looking_at(g[2]); var t := create_tween(); t.tween_property(ccam, "global_transform", tr, 15.0); await t.finished

## Ánh sáng gián tiếp: nướng một lần lúc vào phòng.
var gi_box := AABB()
func _gi() -> void:
	if RenderingServer.get_current_rendering_method() != "forward_plus": return      # bản web không có VoxelGI: giữ nguyên ánh sáng nền
	if not G.gi or DisplayServer.get_name() == "headless" or gi_box.size == Vector3.ZERO: return
	for b in find_children("*", "Node3D", true, false):
		if b is Body:
			for m in b.find_children("*", "GeometryInstance3D", true, false): m.gi_mode = GeometryInstance3D.GI_MODE_DYNAMIC
	var v := VoxelGI.new(); v.subdiv = VoxelGI.SUBDIV_256; v.size = gi_box.size; v.position = gi_box.get_center(); add_child(v); v.bake(self, false)
	if v.data: v.data.energy = 1.3; v.data.propagation = .75; v.data.interior = true; v.data.bias = 1.2; v.data.normal_bias = 1.0; v.data.use_two_bounces = true
	env.ambient_light_energy *= .55

func _process(d: float) -> void:
	var tt := Time.get_ticks_msec() / 1000.0
	for l in lamps:
		var f: float = 1.0 if not l[2] else (.82 + .18 * sin(tt * 11 + l[0].position.x * 9) * sin(tt * 5.3))
		if l[2] and sin(tt * 1.7 + l[0].position.z * 5) > .985: f *= .25
		l[0].light_energy = l[1] * dimv * f
	if running and not ui.paused:
		time_left -= d; ui.clock(time_left)
		if time_left <= 0: running = false; lose("Hết giờ. Cánh cửa phòng chơi đã đóng lại.")
	if running and busy == 0 and pl.lock == 0:
		for z in zones:
			if z[0].has_point(pl.global_position + Vector3(0, .5, 0)):
				zones.erase(z); busy += 1; await z[1].call(); busy -= 1
				break
	if G.bot != "" and Engine.get_process_frames() % 600 == 0: print("  [t] ", G.fmt(time_left), " busy=", busy)

# ---------- vật liệu & dựng cảnh
func tex(n: String, sc := .5, tint := Color.WHITE, local := false) -> StandardMaterial3D:
	var k := "%s%s%s%s" % [n, sc, tint, local]
	if _mats.has(k): return _mats[k]
	var m := StandardMaterial3D.new(); m.albedo_texture = load("res://textures/%s_d.jpg" % n); m.albedo_color = tint
	m.normal_enabled = true; m.normal_texture = load("res://textures/%s_n.jpg" % n)
	if ResourceLoader.exists("res://textures/%s_r.jpg" % n): m.roughness_texture = load("res://textures/%s_r.jpg" % n)
	m.uv1_triplanar = true; m.uv1_world_triplanar = not local; m.uv1_scale = Vector3.ONE * sc; _mats[k] = m; return m
func col(c: Color, rough := .7, metal := 0.0, glow := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.albedo_color = c; m.roughness = rough; m.metallic = metal
	if c.a < 1: m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if glow > 0: m.emission_enabled = true; m.emission = c; m.emission_energy_multiplier = glow
	return m
func empty(p: Vector3, par: Node = self) -> Node3D: var n := Node3D.new(); n.position = p; par.add_child(n); return n
func box(sz: Vector3, p: Vector3, m: Material, par: Node = self, solid := true) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = sz; mi.mesh = b; mi.material_override = m; mi.position = p; par.add_child(mi)
	if solid: _solid(mi, sz, Vector3.ZERO)
	return mi
func cyl(r: float, h: float, p: Vector3, m: Material, par: Node = self, r2 := -1.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); var b := CylinderMesh.new(); b.bottom_radius = r; b.top_radius = r if r2 < 0 else r2; b.height = h; mi.mesh = b; mi.material_override = m; mi.position = p; par.add_child(mi); return mi
func ball(r: Vector3, p: Vector3, m: Material, par: Node = self) -> MeshInstance3D: var b := Body.ball(r, p, m); par.add_child(b); return b
func _solid(n: Node3D, sz: Vector3, c: Vector3) -> StaticBody3D:
	var s := StaticBody3D.new(); s.collision_layer = 1; s.collision_mask = 0; var cs := CollisionShape3D.new(); var bs := BoxShape3D.new(); bs.size = sz; cs.shape = bs; cs.position = c; s.add_child(cs); n.add_child(s); return s
func aabb_of(n: Node3D) -> AABB:
	var r := AABB(); var first := true; var inv_t := n.global_transform.affine_inverse()
	var ms: Array = n.find_children("*", "MeshInstance3D", true, false)
	if n is MeshInstance3D: ms.append(n)
	for m in ms:
		var a: AABB = (inv_t * m.global_transform) * m.get_aabb()
		r = a if first else r.merge(a); first = false
	return r

## Tường từ a tới b, có các lỗ mở [đầu, cuối, đáy, đỉnh] theo chiều dài.
func wall(a: Vector2, b: Vector2, m: Material, ops := [], h := H, y0 := 0.0, th := .12) -> void:
	var l := a.distance_to(b); var n := empty(Vector3(a.x, y0, a.y)); n.rotation.y = -atan2(b.y - a.y, b.x - a.x); var x := 0.0
	var seg := func(x0: float, x1: float, y: float, y1: float):
		if x1 - x0 > .005 and y1 - y > .005: box(Vector3(x1 - x0, y1 - y, th), Vector3((x0 + x1) / 2, (y + y1) / 2, 0), m, n)
	for o in ops:
		seg.call(x, o[0], 0, h); seg.call(o[0], o[1], 0, o[2]); seg.call(o[0], o[1], o[3], h); x = o[1]
	seg.call(x, l, 0, h)
func floor_(x0: float, z0: float, x1: float, z1: float, m: Material, y := 0.0) -> void: box(Vector3(x1 - x0, .1, z1 - z0), Vector3((x0 + x1) / 2, y - .05, (z0 + z1) / 2), m)
func ceil_(x0: float, z0: float, x1: float, z1: float, m: Material, y := H) -> void: box(Vector3(x1 - x0, .1, z1 - z0), Vector3((x0 + x1) / 2, y + .05, (z0 + z1) / 2), m)

## Model CC0; h = chiều cao mong muốn. only = chỉ giữ các node con có tên này.
func model(n: String, p: Vector3, yaw := 0.0, h := 0.0, solid = true, only := [], par: Node = self) -> Node3D:
	var w := empty(p, par); w.rotation_degrees.y = yaw
	var s: Node3D = load("res://models/%s/%s.gltf" % [n, n]).instantiate(); w.add_child(s)
	if only.size():
		var keep := []
		for k in only: keep.append(s.find_child(k, true, false))
		for m in s.find_children("*", "MeshInstance3D", true, false):
			if not m in keep: m.free()
	var a := aabb_of(w)
	if only.size(): s.position -= Vector3(a.get_center().x, a.position.y, a.get_center().z); a = aabb_of(w)
	if h > 0: s.scale *= h / a.size.y; s.position *= h / a.size.y; a = aabb_of(w)
	w.set_meta("aabb", a); w.set_meta("inst", s)
	if solid is float: _solid(w, Vector3(a.size.x, solid, a.size.z), Vector3(a.get_center().x, solid / 2, a.get_center().z))
	elif solid: _solid(w, a.size, a.get_center())
	return w
## Đồ đạc Việt Nam (vn/mo_hinh). solid: true = hộp bao, số = chiều cao hộp chặn.
func vn(n: String, p: Vector3, yaw := 0.0, solid = true, par: Node = self, sc := Vector3.ONE) -> Node3D:
	var w := empty(p, par); w.rotation_degrees.y = yaw; var s := VN.prop(n); s.scale = sc; w.add_child(s)
	var a := aabb_of(w); w.set_meta("aabb", a); w.set_meta("inst", s)
	if solid is float: _solid(w, Vector3(a.size.x, solid, a.size.z), Vector3(a.get_center().x, solid / 2, a.get_center().z))
	elif solid: _solid(w, a.size, a.get_center())
	return w
## Cửa có bản lề tại p, cánh nằm về +X; kèm khuôn gỗ.
func cua(n: String, p: Vector3, yaw: float, khuon := true) -> Node3D:
	var g := empty(p); g.rotation_degrees.y = yaw; var s := VN.prop(n); g.add_child(s); var w: float = {"cua_nho": .8, "cua_wc": .8, "cua_lua": .8, "cua_go": .9}.get(n, 1.0); var h: float = {"cua_go": 2.1, "cua_sat": 2.15, "cua_lanh": 2.15}.get(n, 2.05)
	_solid(g, Vector3(w, h, .05), Vector3(w / 2, h / 2, 0))
	for m in s.find_children("*", "MeshInstance3D", true, false): m.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	if khuon: var k := vn("khuon_cua", p + Vector3(w / 2, 0, 0).rotated(Vector3.UP, deg_to_rad(yaw)), yaw, false); k.scale = Vector3(w / .9, h / 2.1, 1)
	return g
## Tấm ảnh/giấy phẳng dùng hoạ tiết vn/tex (mặt quay +Z; rot theo độ).
func tam(n: String, sz: Vector2, p: Vector3, rot := Vector3.ZERO, par: Node = self) -> MeshInstance3D:
	var m := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = sz; m.mesh = q; m.material_override = VN.mat(n); m.position = p; m.rotation_degrees = rot; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; par.add_child(m); return m
## Đèn tuýp gắn trần: thân đèn + nguồn sáng mặt.
func tuyp(p: Vector3, yaw := 0.0, c := Color(.82, 1, .93), e := 1.6, r := 6.0, flick := false) -> Light3D:
	var t := vn("den_tuyp", p, yaw, false); t.get_meta("inst").rotation_degrees.x = 90
	var l := AreaLight3D.new(); l.area_size = Vector2(1.15, .08); l.area_range = r; l.light_color = c; l.light_energy = e; l.shadow_enabled = true; l.position = p + Vector3(0, -.1, 0); l.rotation_degrees = Vector3(-90, yaw, 0); add_child(l); lamps.append([l, e, flick])
	var f := OmniLight3D.new(); f.light_color = c; f.light_energy = e * .22; f.omni_range = r * .8; f.position = p + Vector3(0, -.35, 0); add_child(f); lamps.append([f, e * .22, flick]); return l
## Bóng tròn chụp sắt treo trần.
func den(p: Vector3, c := Color(1, .8, .52), e := 2.0, r := 7.0, flick := false) -> OmniLight3D:
	vn("den_chup", p, 0, false); var l := lamp(p + Vector3(0, -.43, 0), c, e, r, flick); l.omni_attenuation = 1.0; return l
func part(m: Node3D, n: String) -> Node3D: return m.get_meta("inst").find_child(n, true, false)

func act(id: String, label: String, n: Node3D, fn: Callable, sz := Vector3.ZERO, off := Vector3.ZERO) -> Act:
	var a := Act.new(); a.id = id; a.label = label; a.fn = fn; a.vis = n; a.collision_layer = 2; a.collision_mask = 0
	var cs := CollisionShape3D.new(); var bs := BoxShape3D.new()
	if sz == Vector3.ZERO:
		var b := aabb_of(n); sz = (b.size + Vector3.ONE * .04).max(Vector3.ONE * .09); off = b.get_center()
	bs.size = sz; cs.shape = bs; cs.position = off; a.add_child(cs); n.add_child(a); acts[id] = a; return a
func off(id: String) -> void: if acts.has(id) and is_instance_valid(acts[id]): acts[id].on = false
func on(id: String) -> void: acts[id].on = true
func run(a: Act) -> void:
	busy += 1; await a.fn.call(); busy -= 1

## Cửa bản lề: trả về Node3D bản lề, cánh nằm về +X cục bộ.
func zone(a: Vector3, b: Vector3, fn: Callable) -> void: zones.append([AABB(a, b - a), fn])
func door(p: Vector3, yaw: float, w: float, h: float, m: Material, knob := true) -> Node3D:
	var g := empty(p); g.rotation_degrees.y = yaw
	box(Vector3(w, h, .05), Vector3(w / 2, h / 2, 0), m, g)
	if h > 1.5:
		for y in [.28, .72]: box(Vector3(w * .7, h * .36, .062), Vector3(w / 2, h * y, 0), m, g, false)
	if knob:
		for z in [-.06, .06]: ball(Vector3.ONE * .032, Vector3(w - .08, h * .47, z), col(Color(.6, .5, .3), .3, .9), g)
	return g
func swing(n: Node3D, deg: float, time := 1.3, snd := "door_open") -> void:
	if snd in ["door_slam", "sap_sat"]: get_tree().create_timer(maxf(time * .85 - .05, .01), false).timeout.connect(G.sfx.bind(snd, 0.0))      # tiếng sập rơi đúng lúc cánh cửa chạm khung
	elif snd != "": G.sfx(snd, -4)
	var t := create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT); t.tween_property(n, "rotation_degrees:y", n.rotation_degrees.y + deg, time); await t.finished
func slide(n: Node3D, by: Vector3, time := 1.0, snd := "drag") -> void:
	if snd != "": G.sfx(snd, -6)
	var t := create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT); t.tween_property(n, "position", n.position + by, time); await t.finished

func lamp(p: Vector3, c: Color, e: float, r: float, flick := false, shadow := true) -> OmniLight3D:
	var l := OmniLight3D.new(); l.position = p; l.light_color = c; l.light_energy = e; l.omni_range = r; l.shadow_enabled = shadow; l.omni_attenuation = 1.2; add_child(l); lamps.append([l, e, flick]); return l
func bulb(p: Vector3, c := Color(1, .85, .6), r := .06) -> void: ball(Vector3.ONE * r, p, col(c, .4, 0, 3)).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
func flame(p: Vector3, s := .12, c := Color(1, .55, .15), par: Node = self) -> MeshInstance3D:
	var m := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(s * .6, s); q.center_offset = Vector3(0, s / 2, 0); m.mesh = q
	var sm := ShaderMaterial.new(); sm.shader = load("res://shaders/flame.gdshader"); sm.set_shader_parameter("tint", c); m.material_override = sm; m.position = p; par.add_child(m); return m
func text3(s: String, p: Vector3, yaw: float, px := 48, c := Color.BLACK, f: Font = null, pitch := 0.0, par: Node = self) -> Label3D:
	var l := Label3D.new(); l.text = s; l.font = f if f else G.f_body; l.font_size = px; l.pixel_size = .001; l.modulate = c; l.outline_size = 0; l.position = p; l.rotation_degrees = Vector3(pitch, yaw, 0); l.shaded = true; l.double_sided = false; par.add_child(l); return l
func sheet(p: Vector3, yaw := 0.0, sz := Vector2(.21, .29), s := "", c := Color(.86, .82, .7), par: Node = self) -> Node3D:
	var n := empty(p, par); n.rotation_degrees.y = yaw; box(Vector3(sz.x, .004, sz.y), Vector3.ZERO, col(c, .95), n, false)
	if s != "": text3(s, Vector3(0, .004, 0), 0, 26, Color(.15, .1, .1), G.f_hand, -90, n)
	return n

# ---------- đồ đạc & nhật ký
func give(id: String, nm: String, desc: String, doc := "") -> void:
	items[id] = {"name": nm, "desc": desc, "doc": doc}; G.sfx("pickup"); ui.toast("Nhặt được: " + nm); ui.bag()
func take(id: String) -> void: items.erase(id); ui.bag()
func has(id: String) -> bool: return items.has(id)
func goal(s: String, h := []) -> void: ui.goal(s); hints = h; hint_i = 0
func hint() -> void:
	if hints.is_empty(): ui.toast("Chưa có gợi ý cho lúc này."); return
	if hint_i < hints.size(): hint_i += 1; hints_used += 1; time_left -= 60
	ui.toast("Gợi ý %d/%d: %s" % [hint_i, hints.size(), hints[hint_i - 1]], 9)

# ---------- thoại, đọc giấy, câu đố
func wait(s: float) -> void: await get_tree().create_timer(s, false).timeout
func say(who: String, s: String) -> void: pl.lock += 1; await ui.say(who, s); pl.lock -= 1
func talk(lines: Array) -> void:
	for l in lines: await say(l[0], l[1])
func think(s: String) -> void: await say("", s)
func ask(who: String, q: String, ops: Array, best := 0) -> int: pl.lock += 1; var r: int = await ui.ask(who, q, ops, best); pl.lock -= 1; return r
func read(title: String, s: String, style := "paper") -> void: pl.lock += 1; await ui.read(title, s, style); pl.lock -= 1
func puzzle(p: Puz) -> bool: pl.lock += 1; var r: bool = await ui.open(p); pl.lock -= 1; return r

func mk(p: Puz, t := "") -> Puz:
	if t != "": p.title = t
	return p

# ---------- ánh sáng, doạ ma, cutscene
func dim(v: float, time := .4) -> void:
	var t := create_tween(); t.tween_property(self, "dimv", v, time); await t.finished
func strobe(time := 2.0) -> void:
	if G.soft: flash.light_energy = .25; await wait(time); flash.light_energy = 0; return
	var e := time
	while e > 0:
		var d := randf_range(.05, .13); flash.light_energy = randf_range(.25, .7); await wait(d); flash.light_energy = 0; var d2 := randf_range(.06, .2); await wait(d2); e -= d + d2
func thunder() -> void: G.sfx("thunder", 2); strobe(.5)
func shp(mt: ShaderMaterial, n: String, v: float, time: float) -> void: create_tween().tween_method(func(x): mt.set_shader_parameter(n, x), mt.get_shader_parameter(n) if mt.get_shader_parameter(n) != null else 0.0, v, time)
func fx(n: String, v: float, time := .5) -> void: create_tween().tween_method(func(x): ui.post.set_shader_parameter(n, x), ui.post.get_shader_parameter(n), v, time)
func cut_in(red := true) -> void:
	pl.lock += 1; ui.bars(true)
	if red: fx("red", .62, .8)
func cut_out() -> void: pl.lock -= 1; ui.bars(false); fx("red", 0.0, .8)
func shot(p: Vector3, look: Vector3, time := 0.0) -> void:
	if not ccam.current: ccam.global_transform = pl.cam.global_transform; ccam.current = true
	var tr := Transform3D(Basis(), p).looking_at(look)
	if time <= 0: ccam.global_transform = tr
	else: var t := create_tween().set_trans(Tween.TRANS_SINE); t.tween_property(ccam, "global_transform", tr, time); await t.finished
func shot_end() -> void: pl.cam.current = true
func fade(to: float, time := .5) -> void: await ui.fade(to, time)
func pop(b: Body, p: Vector3, look_at_p = null, pose := "idle") -> Body:
	if b.get_parent() == null: add_child(b)
	b.global_position = p; b.set_pose(pose, true)
	if look_at_p != null: b.face(look_at_p)
	return b
## Ma lao vào mặt người chơi.
func jumpscare(b: Body, time := 1.1) -> void:
	pl.lock += 1; var fwd := -pl.cam.global_basis.z; fwd.y = 0; fwd = fwd.normalized()
	var eye := pl.cam.global_position; var hy: float = 1.46 * b.scale.y
	var at := func(d: float): return Vector3(eye.x, eye.y - hy, eye.z) + fwd * d
	pop(b, at.call(1.9), eye, "reach"); b.twitch = .5; b.visible = true; G.sfx("scare", 0)
	var l := OmniLight3D.new(); l.light_energy = .34; l.light_color = Color(.8, .9, 1); l.omni_range = 2.5; add_child(l); l.global_position = eye + Vector3(0, -.3, 0) + fwd * .25
	create_tween().tween_property(pl.head, "rotation:x", 0.0, .1)
	if not G.soft:
		create_tween().tween_property(b, "global_position", at.call(.62), .22); pl.shake = 1.2; fx("fear", 1.0, .1)
	create_tween().tween_property(b, "gape", 1.0, .15); strobe(time); shot_hook("jump"); await wait(time)
	b.visible = false; b.twitch = 0; b.gape = 0; l.queue_free(); fx("fear", 0.0, 1.2); pl.lock -= 1
func shot_hook(n: String) -> void: if G.bot != "": Bot.snap(self, n)

func lose(s: String) -> void: running = false; pl.lock += 99; await fade(1, 1.5); finished.emit(false); ui.ending(false, s)
func win(s: String) -> void:
	running = false; pl.lock += 99; var used := 3600.0 - time_left
	if not G.best.has(chapter) or used < G.best[chapter]: G.best[chapter] = used
	G.save(); finished.emit(true); ui.ending(true, s)
