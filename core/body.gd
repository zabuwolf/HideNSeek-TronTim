class_name Body extends Node3D
## Nhân vật: mesh + khung xương dựng từ MakeHuman (xem CongCu/nguoi.py), điều khiển bằng bộ khớp ảo J.
## Mỗi khớp trong J xoay theo trục của cơ thể (chi buông thẳng xuống = 0), sau đó được chép sang khung xương thật.
const POSES := {
	"idle": {},
	"point": {"armR": Vector3(118, 0, 14), "foreR": Vector3(4, 0, 0), "head": Vector3(8, 0, 0)},
	"reach": {"armR": Vector3(88, 0, 4), "armL": Vector3(80, 0, -4), "foreR": Vector3(12, 0, 0), "foreL": Vector3(18, 0, 0), "spine": Vector3(-14, 0, 0), "head": Vector3(14, 0, 9)},
	"cry": {"y": .14, "legR": Vector3(118, 0, 5), "legL": Vector3(118, 0, -5), "shinR": Vector3(-125, 0, 0), "shinL": Vector3(-125, 0, 0), "spine": Vector3(-24, 0, 0), "head": Vector3(-34, 0, 0), "armR": Vector3(84, 0, -16), "armL": Vector3(84, 0, 16), "foreR": Vector3(62, 0, 0), "foreL": Vector3(62, 0, 0)},
	"kneel": {"y": .46, "legR": Vector3(8, 0, 4), "legL": Vector3(8, 0, -4), "shinR": Vector3(-98, 0, 0), "shinL": Vector3(-98, 0, 0), "spine": Vector3(-18, 0, 0), "head": Vector3(-24, 0, 0), "armR": Vector3(52, 0, -18), "armL": Vector3(52, 0, 18), "foreR": Vector3(70, 0, 0), "foreL": Vector3(70, 0, 0)},
	"crawl": {"y": .42, "pitch": -76.0, "head": Vector3(66, 0, 0), "legR": Vector3(80, 0, 8), "legL": Vector3(60, 0, -8), "shinR": Vector3(-88, 0, 0), "shinL": Vector3(-70, 0, 0), "armR": Vector3(92, 0, 12), "armL": Vector3(62, 0, -12)},
	"lie": {"y": .13, "pitch": 90.0},
	"hands": {"armR": Vector3(0, 0, 38), "armL": Vector3(0, 0, -38)},
	"blind": {"armR": Vector3(62, 0, 10), "armL": Vector3(30, 0, -10), "foreR": Vector3(8, 0, 0), "foreL": Vector3(40, 0, 0), "spine": Vector3(-9, 0, 0)},
	"sit": {"y": .46, "legR": Vector3(90, 0, 3), "legL": Vector3(90, 0, -3), "shinR": Vector3(-90, 0, 0), "shinL": Vector3(-90, 0, 0), "armR": Vector3(38, 0, 0), "armL": Vector3(38, 0, 0), "foreR": Vector3(45, 0, 0), "foreL": Vector3(45, 0, 0)},
	"behind": {"armR": Vector3(-32, 0, -12), "armL": Vector3(-32, 0, 12), "foreR": Vector3(20, 0, -40), "foreL": Vector3(20, 0, 40)},
}

const DIR := "res://vn/nguoi/"
## khớp ảo -> [xương thật, khớp ảo cha, xương kế tiếp để nắn thẳng chi]
const MAP := {"hips": ["pelvis", "", ""], "spine": ["spine_03", "hips", ""], "head": ["head", "spine", ""],
	"armL": ["upperarm_l", "spine", "lowerarm_l"], "foreL": ["lowerarm_l", "armL", "hand_l"], "armR": ["upperarm_r", "spine", "lowerarm_r"], "foreR": ["lowerarm_r", "armR", "hand_r"],
	"legL": ["thigh_l", "hips", "calf_l"], "shinL": ["calf_l", "legL", "foot_l"], "legR": ["thigh_r", "hips", "calf_r"], "shinR": ["calf_r", "legR", "foot_r"]}
static var _grime: NoiseTexture2D
static var _fold: NoiseTexture2D
static var _mc := {}
var J := {}
var pose := "idle"
var walking := false
var gait := 6.5
var blend := 6.0
var twitch := 0.0
var gape := 0.0
var t := 0.0
var eyes_shut := false
var blinks := true
var _y0 := .86
var _sk: Skeleton3D
var _S := Basis()             # khung xương -> cơ thể
var _rest: Array[Basis] = []  # tư thế nghỉ của từng xương, theo trục cơ thể
var _loc: Array[Basis] = []
var _par: PackedInt32Array = []
var _who := {}                # chỉ số xương -> khớp ảo
var _al := {}                 # khớp ảo -> phép nắn thẳng chi
var _fing: Array = []         # [xương, trục cong cục bộ, bên, ngón trỏ?]
var _face: Array = []         # [mesh, chỉ số shape há miệng, chỉ số shape nhắm mắt]
var _hold: Node3D
var _curl := [.28, .28]

static func mk(c: Color, rough := .85) -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.albedo_color = c; m.roughness = rough; m.cull_mode = BaseMaterial3D.CULL_DISABLED
	if rough > .8:
		if _grime == null:
			var n := FastNoiseLite.new(); n.frequency = .012; n.fractal_octaves = 5
			_grime = NoiseTexture2D.new(); _grime.noise = n; _grime.seamless = true
			var g := Gradient.new(); g.set_color(0, Color(.5, .47, .44)); g.set_color(1, Color.WHITE); _grime.color_ramp = g
			_fold = NoiseTexture2D.new(); _fold.noise = n; _fold.seamless = true; _fold.as_normal_map = true; _fold.bump_strength = 14
		m.albedo_texture = _grime; m.uv1_triplanar = true; m.uv1_scale = Vector3.ONE * 2.2
		m.normal_enabled = true; m.normal_texture = _fold; m.normal_scale = .8
	return m

## Mặt tròn xoay (hoặc một phần) từ biên dạng (bán kính, cao độ).
static func lathe(pr: Array, m: Material, a0 := 0.0, a1 := TAU, sz := 1.0, wave := 0.0, seg := 28) -> MeshInstance3D:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); st.set_smooth_group(0)
	for i in pr.size():
		for j in seg + 1:
			var a := lerpf(a0, a1, j / float(seg)); var r: float = pr[i].x
			r *= 1.0 + wave * sin(a * 9.0 + i) * i / pr.size()
			st.set_uv(Vector2(j / float(seg), i / float(pr.size())))
			st.add_vertex(Vector3(cos(a) * r, pr[i].y, sin(a) * r * sz))
	for i in pr.size() - 1:
		for j in seg:
			var a := i * (seg + 1) + j; var b := a + seg + 1
			for k in [a, b, a + 1, a + 1, b, b + 1]: st.add_index(k)
	st.generate_normals()
	var mi := MeshInstance3D.new(); mi.mesh = st.commit(); mi.material_override = m; return mi

## Dải tóc: đi qua các điểm, mảnh dần về ngọn.
static func ribbon(pts: Array, side: Vector3, w: float, m: Material) -> MeshInstance3D:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in pts.size():
		var q: float = w * (.45 if i == 0 else (1.0 - .8 * pow(i / float(pts.size() - 1), 3)))
		for s in [-1, 1]: st.set_uv(Vector2(.5 + .5 * s, i / float(pts.size() - 1))); st.set_tangent(Plane(side.x, side.y, side.z, 1)); st.set_normal((pts[i] * Vector3(1, .2, 1) + side * .03 * s).normalized()); st.add_vertex(pts[i] + side * q * s)
	var mi := MeshInstance3D.new(); mi.mesh = st.commit(); mi.material_override = m; return mi

static func ball(r: Vector3, p: Vector3, m: Material) -> MeshInstance3D:
	var s := SphereMesh.new(); s.radius = 1; s.height = 2; s.radial_segments = 24; s.rings = 14
	var mi := MeshInstance3D.new(); mi.mesh = s; mi.scale = r; mi.position = p; mi.material_override = m; return mi


static func _tx(f: String) -> Texture2D: return load(DIR + f)
static func cloth(c: Color, rough := .92, dirty := .0) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/vai.gdshader")
	m.set_shader_parameter("mau", c); m.set_shader_parameter("nham", rough); m.set_shader_parameter("ban", dirty); m.set_shader_parameter("soi", load("res://vn/tex/vai_n.png")); return m

func _mat(n: String, o: Dictionary) -> Material:
	var who: String = o.who; var gh: bool = o.get("ghost", false); var m := StandardMaterial3D.new()
	if o.get("shadow", false):
		if n == "mat_": m.albedo_color = Color(.01, .01, .01); m.emission_enabled = true; m.emission = o.get("eyec", Color(1, .45, .12)); m.emission_energy_multiplier = .0 if o.get("eyes", "") == "shadow" else 2.2; return m
		if n in ["toc", "mi", "may"]: m.albedo_texture = _tx("toc_%s.png" % o.hair) if n == "toc" else _tx("mi.png" if n == "mi" else o.brow + ".png"); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR; m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.albedo_color = Color(.012, .011, .014); m.roughness = .82; return m
	match n:
		"da":
			m.albedo_texture = _tx(who + ("_ma.jpg" if gh else "_da.jpg")); m.roughness = .48 if not o.get("porcelain", false) else .16; m.albedo_color = o.get("tint", Color(.72, .74, .74) if gh else Color.WHITE)
			m.subsurf_scatter_enabled = not o.get("porcelain", false); m.subsurf_scatter_strength = .22 if not gh else .08; m.subsurf_scatter_skin_mode = true
			m.detail_enabled = true; m.detail_blend_mode = BaseMaterial3D.BLEND_MODE_MUL; m.detail_normal = load("res://vn/tex/da_n.png"); m.detail_uv_layer = BaseMaterial3D.DETAIL_UV_2; m.uv2_triplanar = true; m.uv2_scale = Vector3.ONE * 14
			if o.get("glow", false): m.emission_enabled = true; m.emission_texture = m.albedo_texture; m.emission_energy_multiplier = .12
		"mat_": m.albedo_texture = _tx("mat_ma.png" if gh else "mat.png"); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR; m.roughness = .08; m.emission_enabled = gh; m.emission_texture = m.albedo_texture; m.emission_energy_multiplier = .09
		"rang": m.albedo_texture = _tx("rang.jpg"); m.albedo_color = Color(.62, .55, .42) if gh else Color(.92, .88, .8); m.roughness = .3
		"luoi_": m.albedo_texture = _tx("luoi.jpg"); m.albedo_color = Color(.35, .2, .22) if gh else Color.WHITE; m.roughness = .35
		"toc", "mi", "may":
			m.albedo_texture = _tx("toc_%s.png" % o.hair) if n == "toc" else _tx("mi.png" if n == "mi" else o.brow + ".png"); m.cull_mode = BaseMaterial3D.CULL_DISABLED
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS if n == "toc" else BaseMaterial3D.TRANSPARENCY_ALPHA
			m.albedo_color = o.get("hairc", Color(.11, .09, .08)) if n == "toc" else Color(.16, .13, .12); m.roughness = .62 if not gh else .48; m.metallic_specular = .32
		"giay": m.albedo_texture = _tx(o.shoe + ".jpg"); m.albedo_color = o.get("shoec", Color(.4, .36, .34)); m.roughness = .6
		"ao": return cloth(o.get("top", Color(.8, .8, .78)), .9, o.get("dirt", .25))
		"quan": return cloth(o.get("bottom", Color(.05, .05, .06)), o.get("brough", .85), o.get("dirt", .25))
		"khan": return cloth(o.get("scarf", Color(.72, .03, .03)), .8, .1)
		"mu": return cloth(o.get("cap", Color(.1, .15, .3)), .85, .2)
		"vanh_mu": m.albedo_color = Color(.015, .015, .02); m.roughness = .28
		"huy_hieu": m.albedo_color = Color(.85, .62, .2); m.metallic = .9; m.roughness = .3
		"cuc_ao": m.albedo_color = o.get("button", Color(.85, .84, .8)); m.roughness = .35
		"but": m.albedo_color = Color(.05, .1, .4); m.roughness = .3
	return m

func _init(o := {}) -> void:
	if not o.has("who"): return
	var inf: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DIR + o.who + ".json")); o.merge(inf)
	var root: Node3D = (load(DIR + o.who + ".glb") as PackedScene).instantiate(); add_child(root); root.rotation.y = PI
	_sk = root.find_children("*", "Skeleton3D", true, false)[0]
	var xf := Transform3D(); var p: Node = _sk
	while p != self: xf = p.transform * xf; p = p.get_parent()
	_S = xf.basis.orthonormalized()
	var pos := {}
	for i in _sk.get_bone_count():
		var g := _sk.get_bone_global_rest(i); _rest.append(_S * g.basis.orthonormalized()); _loc.append(_sk.get_bone_rest(i).basis.orthonormalized()); _par.append(_sk.get_bone_parent(i)); pos[_sk.get_bone_name(i)] = xf * g.origin
	for k in MAP:
		var b: Array = MAP[k]; _who[_sk.find_bone(b[0])] = k
		if b[2] != "": _al[k] = Basis(Quaternion((pos[b[2]] - pos[b[0]]).normalized(), Vector3.DOWN))
		var n := Node3D.new(); var at: Vector3 = pos[{"spine": "spine_01", "head": "neck_01"}.get(k, b[0])]
		if b[1] == "": add_child(n); n.position = at
		else: J[b[1]].add_child(n); n.position = at - _abs(J[b[1]])
		J[k] = n
	_y0 = J.hips.position.y
	for s in ["l", "r"]:
		var ax: Vector3 = (pos["index_01_" + s] - pos["pinky_01_" + s]).normalized()
		for f in ["index", "middle", "ring", "pinky", "thumb"]:
			var d1: Vector3 = (pos["%s_02_%s" % [f, s]] - pos["%s_01_%s" % [f, s]]).normalized(); var d2: Vector3 = (pos["%s_03_%s" % [f, s]] - pos["%s_02_%s" % [f, s]]).normalized()
			for k in 3:
				var i := _sk.find_bone("%s_0%d_%s" % [f, k + 1, s]); var sg := signf(d1.cross(d2).dot(ax)) if f != "thumb" else 1.0
				_fing.append([i, (_rest[i].inverse() * (ax * sg)).normalized(), s, f == "index", .25 if f == "thumb" else 1.0])
	for m in root.find_children("*", "MeshInstance3D", true, false):
		m.extra_cull_margin = 1.0
		for i in m.mesh.get_surface_count():
			var nm: String = m.mesh.surface_get_material(i).resource_name.trim_prefix("vn_"); m.set_surface_override_material(i, _mat(nm, o))
			if nm == "may" and o.get("ghost", false): m.visible = false
		var a: int = m.find_blend_shape_by_name("ha_mieng"); var b2: int = m.find_blend_shape_by_name("nham_mat")
		if a >= 0 or b2 >= 0: _face.append([m, a, b2])
	_hold = Node3D.new(); add_child(_hold); _hold.position = pos["head"]
	if o.get("veil", false):
		var hm := StandardMaterial3D.new(); hm.albedo_texture = _tx("toc_ru.png"); hm.albedo_color = Color(.075, .062, .06); hm.roughness = .5; hm.metallic_specular = .3; hm.cull_mode = BaseMaterial3D.CULL_DISABLED; hm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA;
		var sd := RandomNumberGenerator.new(); sd.seed = 7
		for k in 26:
			var an := deg_to_rad(-78 + k * 156.0 / 25) + sd.randf_range(-.05, .05); var gap := an > -.28 and an < .78
			if gap and k % 4 != 0: continue
			an += .0
			var le := sd.randf_range(-.36, -.16) if not gap else sd.randf_range(-.1, .0); var d := Vector3(sin(an) * .86, 0, -cos(an) * 1.08); var c := Vector3(0, .03, -.012)
			_hold.add_child(ribbon([c + Vector3(0, .178, -.01), c + d * .06 + Vector3(0, .168, 0), c + d * .1 + Vector3(0, .12, 0), c + d * .115 + Vector3(0, .05, 0), c + d * .12 + Vector3(0, -.03, 0), c + d * .116 + Vector3(0, -.14, 0), c + d * sd.randf_range(.09, .125) + Vector3(0, le, 0)], Vector3(cos(an), 0, sin(an)), .007 if gap else sd.randf_range(.022, .036), hm))
	eyes_shut = o.get("eyes", "") == "closed"; blinks = not (o.get("ghost", false) or o.get("shadow", false) or o.get("porcelain", false))
	scale = Vector3.ONE * o.get("s", 1.0); t = randf() * 10; snap()

func _abs(n: Node3D) -> Vector3:
	var r := Vector3.ZERO; var q: Node = n
	while q != self: r += q.position; q = q.get_parent()
	return r
func snap() -> void: _apply(1.0)
func set_pose(p: String, now := false) -> void:
	if has_meta("tui"):      # túi thi thể: nằm hoặc dựng đứng
		var dung := p != "lie"; get_child(0).rotation.x = -PI / 2 if dung else 0.0; get_child(0).position.y = .97 if dung else 0.0; return
	pose = p
	if now: snap()
func _process(d: float) -> void:
	t += d
	if is_visible_in_tree(): _apply(1.0 - exp(-blend * d))

func _apply(k: float) -> void:
	if J.is_empty(): return
	var P: Dictionary = POSES[pose]; var b := sin(t * 1.7)
	var w := sin(t * gait) if walking else 0.0
	for n in J:
		var r: Vector3 = P.get(n, Vector3.ZERO)
		if walking:
			match n:
				"legL": r.x += 26 * w
				"legR": r.x -= 26 * w
				"shinL": r.x -= 34 * maxf(0, cos(t * gait))
				"shinR": r.x -= 34 * maxf(0, -cos(t * gait))
				"armL": r.x -= 20 * w
				"armR": r.x += 20 * w
				"spine": r.z += 2 * w; r.y += 4 * w
		match n:
			"spine": r.x += b * 1.1
			"head": r += Vector3(b * 1.2, sin(t * .7) * 4, 0)
			"hips": r.x += P.get("pitch", 0.0)
			"armL": r.z -= 7
			"armR": r.z += 7
			"foreL", "foreR": r.x += 11
			"legL": r.z -= 2
			"legR": r.z += 2
		if pose == "cry" and n in ["spine", "head"]: r.x += sin(t * 11) * 2.2 * (.5 + .5 * sin(t * 1.9))
		if twitch > 0: r += Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * twitch * (14 if n == "head" else 5)
		J[n].quaternion = J[n].quaternion.slerp(Quaternion.from_euler(r * PI / 180.0), k)
	var y: float = P.get("y", .86); y = _y0 * y / .86 if y > .2 else y
	J.hips.position.y = lerpf(J.hips.position.y, y + (absf(w) * .016 if walking else 0.0), k)
	_curl[0] = lerpf(_curl[0], .62 if pose in ["reach", "crawl"] and twitch + gape > 0 else (.1 if pose == "hands" else .3), k); _curl[1] = lerpf(_curl[1], 1.25 if pose == "point" else _curl[0], k)
	_skel()
	var bl := 1.0 if eyes_shut else (1.0 if blinks and fmod(t, 4.3) < .13 else 0.0)
	for f in _face:
		if f[1] >= 0: f[0].set_blend_shape_value(f[1], gape * 1.35)
		if f[2] >= 0: f[0].set_blend_shape_value(f[2], bl)

## Chép khớp ảo sang khung xương thật.
func _skel() -> void:
	var V := {}; var G: Array[Basis] = []; G.resize(_rest.size())
	for n in MAP: V[n] = (V[MAP[n][1]] if MAP[n][1] != "" else Basis()) * Basis(J[n].quaternion)
	var sq: Quaternion = J.spine.quaternion; var hq: Quaternion = J.head.quaternion
	for i in _rest.size():
		var nm := _sk.get_bone_name(i); var g: Basis
		if _who.has(i): var n: String = _who[i]; g = V[n] * _al.get(n, Basis()) * _rest[i]
		elif nm == "spine_01": g = V.hips * Basis(Quaternion().slerp(sq, .35)) * _rest[i]
		elif nm == "spine_02": g = V.hips * Basis(Quaternion().slerp(sq, .7)) * _rest[i]
		elif nm == "neck_01": g = V.spine * Basis(Quaternion().slerp(hq, .45)) * _rest[i]
		elif _par[i] < 0: g = _rest[i]
		else: g = G[_par[i]] * _loc[i]
		G[i] = g
	for f in _fing:
		var i: int = f[0]; var c: float = _curl[1 if f[2] == "r" else 0] * f[4]
		if pose == "point" and f[2] == "r" and f[3]: c = .05
		G[i] = G[_par[i]] * _loc[i] * Basis(f[1], c)
	for i in _rest.size():
		var pb: Basis = G[_par[i]] if _par[i] >= 0 else _S
		_sk.set_bone_pose_rotation(i, (pb.inverse() * G[i]).get_rotation_quaternion())
	var hp := _sk.find_bone("pelvis"); var tp := _sk.get_parent() as Node3D; var xf := _sk.transform
	while tp != self: xf = tp.transform * xf; tp = tp.get_parent()
	var rp := _sk.get_bone_parent(hp); var inv := (_sk.get_bone_global_rest(rp) if rp >= 0 else Transform3D()).affine_inverse()
	_sk.set_bone_pose_position(hp, inv * (xf.affine_inverse() * J.hips.position))
	var hb := _sk.find_bone("head"); var hx := xf * _sk.get_bone_global_pose(hb); _hold.transform = Transform3D(V.head, hx.origin)

func face(p: Vector3) -> void:
	p.y = global_position.y
	if p.distance_to(global_position) > .02: look_at(p)

func go(p: Vector3, spd := 1.2) -> void:
	walking = true; face(p); var tw := create_tween(); tw.tween_property(self, "global_position", p, maxf(.05, global_position.distance_to(p) / spd)); await tw.finished; walking = false

# --- các nhân vật trong cốt truyện
const MAN := Color(.23, .075, .12)      # áo bà ba màu mận chín
const TRANG_ := Color(.84, .84, .8)
static func lien(ghost := true) -> Body:
	return Body.new({"who": "lien", "ghost": ghost, "veil": ghost, "top": MAN, "bottom": Color(.025, .025, .03), "brough": .45, "button": Color(.1, .04, .05), "dirt": .7 if ghost else .15, "s": .93})
static func lien_angel() -> Body: return Body.new({"who": "lien", "glow": true, "top": Color(.5, .22, .32), "bottom": Color(.1, .1, .12), "eyes": "closed", "dirt": .0, "s": .93})
static func neighbor() -> Body: return Body.new({"who": "lien", "ghost": false, "veil": true, "tint": Color(.8, .78, .74), "top": MAN, "bottom": Color(.025, .025, .03), "button": Color(.1, .04, .05), "dirt": .5, "s": .95})
static func dad(shadow := false) -> Body: return Body.new({"who": "duong", "shadow": shadow, "eyes": "shadow" if shadow else "", "top": Color(.42, .44, .4), "bottom": Color(.1, .09, .08), "dirt": .8, "s": 1.08})
static func minh() -> Body: return Body.new({"who": "minh", "top": TRANG_, "bottom": Color(.03, .05, .14), "shoec": Color(.35, .25, .2), "dirt": .2, "s": .84})
static func guard() -> Body: return Body.new({"who": "tho", "top": Color(.2, .29, .42), "bottom": Color(.035, .045, .075), "cap": Color(.06, .09, .18), "hairc": Color(.5, .49, .47), "dirt": .45, "s": 1.02})
static func kid(glow := false) -> Body:
	var g := randi() % 2 == 0; var o := {"who": "be_gai" if g else "minh", "s": randf_range(.76, .84)}
	o.merge({"glow": true, "top": Color(.9, .9, .86), "bottom": Color(.04, .07, .2), "eyes": "closed", "dirt": .0} if glow else {"shadow": true, "eyec": Color(1, .45, .12)}); return Body.new(o)
static func teacher() -> Body: return Body.new({"who": "co_giao", "ghost": true, "top": Color(.62, .6, .52), "bottom": Color(.6, .6, .56), "dirt": .8, "s": .98})
static func nurse() -> Body: return Body.new({"who": "yta", "top": Color(.78, .84, .85), "bottom": Color(.76, .82, .83), "cap": Color(.85, .88, .88), "shoec": Color(.9, .9, .9), "dirt": .12, "s": .97})
static func doctor() -> Body: return Body.new({"who": "duc", "top": Color(.82, .84, .83), "bottom": Color(.07, .07, .085), "dirt": .4, "s": 1.05})
static func trang(angel := false) -> Body: return Body.new({"who": "trang", "ghost": not angel, "veil": not angel, "glow": angel, "top": Color(.7, .7, .66) if not angel else Color(.95, .92, .85), "bottom": Color(.68, .68, .65), "eyes": "closed" if angel else "", "dirt": .85 if not angel else 0.0, "s": .98})
static func doll() -> Body: return Body.new({"who": "bup_be", "porcelain": true, "top": Color(.6, .04, .04), "bottom": Color(.65, .45, .1), "shadoweye": true, "dirt": .5, "s": .34})
## Túi đựng thi thể: model riêng, không có khung xương.
static func bodybag() -> Body:
	var b := Body.new({}); b.set_meta("tui", true); b.add_child(VN.prop("tui_xac")); return b
