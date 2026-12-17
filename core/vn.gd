class_name VN
## Thư viện vật liệu và đồ đạc Việt Nam. Model dựng bằng CongCu/do_dac.py, vật liệu gán theo tên vn_<tên>.
const T := "res://vn/tex/"
## tên -> [texture, cỡ một lần lặp (m), màu nhân, độ nhám, kim loại, phát sáng]
const M := {
	"go": ["go", .9, Color(.56, .46, .42), .62], "go_cu": ["go_cu", .9, Color(1.25, 1.15, 1.05), .85], "go_nau": ["go_nau", .8, Color(1.5, 1.3, 1.15), .7], "go_tap": ["go_tap", .7, Color(1, 1, 1), .85],
	"go_son": ["go_son", .8, Color(1, 1, 1), .8], "go_son2": ["go_son2", .8, Color(1, 1, 1), .8], "tre": ["la_co", .5, Color(.9, .86, .7), .7], "son_den": ["", 1, Color(.018, .014, .014), .22], "son_son": ["", 1, Color(.36, .035, .025), .34],
	"thep_vang": ["", 1, Color(.7, .47, .15), .36, .45], "dong": ["", 1, Color(.55, .38, .16), .36, .6], "dong_co": ["", 1, Color(.3, .2, .09), .42, .55], "inox": ["", 1, Color(.5, .53, .54), .34, .55], "nhom": ["", 1, Color(.56, .57, .57), .45, .5],
	"sat": ["", 1, Color(.16, .14, .13), .6, .4], "gang": ["", 1, Color(.06, .06, .06), .65, .5], "sat_xanh": ["sat_son", .7, Color(.8, 1, .95), .9], "sat_son": ["sat_son", 1.2, Color(1, 1, 1), .9], "tole_xanh": ["tole_xanh", 1.2, Color(1, 1, 1), .8], "tole_xam": ["tole_xam", 1.2, Color(1, 1, 1), .8], "tole_trang": ["tole_trang", 1.2, Color(1, 1, 1), .8],
	"son_xe": ["", 1, Color(.06, .16, .12), .3, .2], "xi_mang": ["xi_mang", 1.2, Color(1.35, 1.3, 1.2), 1.0], "xi_mang_reu": ["tuong_reu", 1.4, Color(.72, .72, .66), 1.0], "tuong_vang": ["tuong_reu", 2.2, Color(1.0, .82, .46), 1.0], "gach_the": ["gach_nem", .5, Color(.8, .7, .66), 1.0], "da_mai": ["da_mai", 1.0, Color(1, 1, 1), 1.0], "da_bia": ["xi_mang", .9, Color(.75, .75, .78), .6], "co_dat": ["reu", 1.2, Color(.62, .52, .4), 1.0], "vo_cay": ["vo_cay", .9, Color(1.0, .95, .88), 1.0],
	"men": ["gach_men", 1.2, Color(1, 1, 1), 1.0], "men_xanh": ["", 1, Color(.2, .38, .38), .24], "su": ["", 1, Color(.82, .81, .76), .16], "su_o": ["", 1, Color(.74, .72, .62), .2], "su_lam": ["su_lam", 0, Color(1, 1, 1), .16], "sanh": ["", 1, Color(.16, .08, .045), .28],
	"nhua_xanh": ["", 1, Color(.07, .22, .36), .42], "nhua_do": ["", 1, Color(.55, .07, .05), .4], "nhua_do2": ["", 1, Color(.5, .04, .035), .22], "nhua_o": ["", 1, Color(.62, .6, .5), .42], "nhua_trang": ["", 1, Color(.74, .74, .7), .4], "nhua_dep": ["", 1, Color(.5, .42, .28), .7], "cao_su": ["", 1, Color(.035, .035, .035), .8], "da_den": ["", 1, Color(.04, .032, .028), .5], "day": ["", 1, Color(.03, .03, .032), .6], "day_thung": ["", 1, Color(.36, .28, .17), .95], "den": ["", 1, Color(.02, .02, .02), .5], "do": ["", 1, Color(.5, .03, .03), .6], "nga": ["", 1, Color(.8, .76, .62), .26],
	"nen_do": ["", 1, Color(.5, .04, .03), .45], "nen": ["", 1, Color(.8, .74, .6), .5], "chan_huong": ["", 1, Color(.5, .09, .08), .9], "huong": ["", 1, Color(.36, .22, .12), .95], "than_hong": ["", 1, Color(1, .28, .06), .9, 0, 4.0], "tro": ["", 1, Color(.36, .34, .31), 1], "la": ["", 1, Color(.1, .17, .05), .7], "cuc": ["", 1, Color(.72, .46, .05), .8], "la_non": ["la_co", .2, Color(1.25, 1.2, 1.1), .8], "com": ["", 1, Color(.85, .83, .76), .8], "muoi": ["", 1, Color(.8, .8, .78), .9],
	"giay": ["", 1, Color(.76, .71, .58), .95], "bia1": ["", 1, Color(.36, .1, .08), .8], "bia2": ["", 1, Color(.12, .22, .3), .8], "bia3": ["", 1, Color(.42, .36, .2), .8], "bia4": ["", 1, Color(.16, .26, .17), .8], "phan": ["", 1, Color(.85, .85, .82), 1], "muc": ["", 1, Color(.04, .05, .22), .2], "xa_phong": ["", 1, Color(.5, .6, .4), .4],
	"vai_hoa": ["vai_hoa", .5, Color(.95, .9, .85), .95], "vai_trang": ["vai", .3, Color(.72, .7, .62), .95, 0, 0, true], "vai_xanh": ["vai", .3, Color(.2, .27, .36), .95, 0, 0, true], "vai_hong": ["vai", .3, Color(.55, .25, .28), .95, 0, 0, true], "vai_do": ["vai", .3, Color(.5, .04, .05), .85, 0, 0, true], "tua_vang": ["", 1, Color(.75, .52, .16), .6], "long_gau": ["vai", .16, Color(.66, .4, .13), 1.0, 0, 0, true], "long_sang": ["vai", .16, Color(.78, .6, .34), 1.0, 0, 0, true], "nem_xanh": ["", 1, Color(.06, .14, .11), .5],
	"chieu": ["chieu_coi", 0, Color(1, 1, 1), .85], "ni_long": ["", 1, Color(.028, .03, .034), .34], "quai": ["", 1, Color(.1, .1, .09), .9], "khoa_keo": ["", 1, Color(.2, .2, .2), .4, .6], "do_son": ["", 1, Color(.42, .05, .03), .4], "da_trong": ["vua2", .6, Color(1.0, .82, .58), .8], "hoa_trang": ["", 1, Color(.78, .77, .7), .85], "hoa_tim": ["", 1, Color(.26, .12, .34), .85], "bang_tang": ["", 1, Color(.24, .05, .3), .6],
	"kinh_mo": ["", 1, Color(.2, .25, .26, .62), .22], "kinh": ["", 1, Color(.5, .56, .56, .16), .04], "nuoc": ["", 1, Color(.05, .07, .07, .9), .03], "guong": ["", 1, Color(.5, .55, .55), .05, 1.0],
	"sang": ["", 1, Color(.82, 1, .93), .4, 0, 5.0], "sang_vang": ["", 1, Color(1, .78, .45), .4, 0, 7.0]}
static var _c := {}
static var _tx := {}          # giữ ảnh sống: _draw() chỉ ghi lại RID
static func tx(n: String) -> Texture2D:
	if not _tx.has(n): _tx[n] = load(T + n)
	return _tx[n]

static func dirt(m: StandardMaterial3D, sc := .9) -> void:
	m.detail_enabled = true; m.detail_blend_mode = BaseMaterial3D.BLEND_MODE_MUL; m.detail_albedo = tx("ban.jpg"); m.detail_uv_layer = BaseMaterial3D.DETAIL_UV_2; m.uv2_triplanar = true; m.uv2_world_triplanar = true; m.uv2_scale = Vector3.ONE * sc

static func mat(n: String) -> Material:
	if _c.has(n): return _c[n]
	var m := StandardMaterial3D.new(); _c[n] = m; m.resource_name = n; m.cull_mode = BaseMaterial3D.CULL_DISABLED
	if n.begins_with("anh_"):
		var f := n.substr(4) + ("_d.jpg" if ResourceLoader.exists(T + n.substr(4) + "_d.jpg") else ".jpg"); m.albedo_texture = tx(f); m.roughness = .85; m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		if ResourceLoader.exists(T + n.substr(4) + "_n.jpg"): m.normal_enabled = true; m.normal_texture = tx(n.substr(4) + "_n.jpg")
		if n.contains("hoanh_phi") or n.contains("cau_doi") or n.contains("bai_vi") or n.contains("cham_tho"): m.roughness = .36; dirt(m)
		return m
	if n.begins_with("trong_"):
		m.albedo_texture = tx(n.substr(6) + ".png"); m.roughness = .9; m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		if n == "trong_man_tuyn": m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.albedo_color = Color(.85, .84, .76, .5)
		else: m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR; m.alpha_scissor_threshold = .35; m.alpha_antialiasing_mode = BaseMaterial3D.ALPHA_ANTIALIASING_ALPHA_TO_COVERAGE
		if n.contains("phuong"): m.backlight_enabled = true; m.backlight = Color(.12, .16, .05)
		return m
	var d: Array = M.get(n, ["", 1, Color(1, 0, 1), .8])
	if not M.has(n): push_warning("thiếu vật liệu " + n)
	m.albedo_color = d[2]; m.roughness = d[3]; m.metallic = d[4] if d.size() > 4 else 0.0
	if d[0] != "":
		m.albedo_texture = tx(d[0] + "_d.jpg"); m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		if ResourceLoader.exists(T + d[0] + "_n.jpg"): m.normal_enabled = true; m.normal_texture = tx(d[0] + "_n.jpg")
		if ResourceLoader.exists(T + d[0] + "_r.jpg"): m.roughness_texture = tx(d[0] + "_r.jpg")
		if d[1] > 0: m.uv1_scale = Vector3.ONE / d[1]
	if d.size() > 6: m.albedo_texture = tx("ban.jpg")      # vải trơn: chỉ lấy vân dệt, màu do mình đặt
	if d[2].a < 1: m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; return m
	if d.size() > 5 and d[5] > 0: m.emission_enabled = true; m.emission = d[2]; m.emission_energy_multiplier = d[5]; return m
	dirt(m); return m

static func prop(n: String) -> Node3D:
	var s: Node3D = (load("res://vn/mo_hinh/%s.glb" % n) as PackedScene).instantiate()
	for q in s.find_children("*", "MeshInstance3D", true, false):
		for i in q.mesh.get_surface_count():
			var k: String = q.mesh.surface_get_material(i).resource_name; q.set_surface_override_material(i, mat(k.trim_prefix("vn_")))
			if k in ["vn_sang", "vn_sang_vang"] or k.begins_with("vn_trong_man"): q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return s

## Tường vôi ve hai màu.
static func tuong(tren: Color, duoi := Color.BLACK, cao := 0.0, troc := .4, am := .5, tran := 2.9) -> ShaderMaterial:
	var k := "t%s%s%s%s%s%s" % [tren, duoi, cao, troc, am, tran]
	if _c.has(k): return _c[k]
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/tuong.gdshader"); _c[k] = m
	for q in [["tren", tren], ["duoi", duoi], ["cao", cao], ["troc", troc], ["am", am], ["tran", tran], ["nhieu", tx("nhieu.png")], ["vua_d", tx("vua_d.jpg")], ["vua_n", tx("vua_n.jpg")]]: m.set_shader_parameter(q[0], q[1])
	return m
## Nền/mặt phẳng trải texture theo toạ độ thế giới; co = kích thước một lần lặp (m).
static func nen(n: String, co: float, tint := Color.WHITE, rough := 1.0) -> StandardMaterial3D:
	var k := "n%s%s%s%s" % [n, co, tint, rough]
	if _c.has(k): return _c[k]
	var m := StandardMaterial3D.new(); _c[k] = m; m.albedo_texture = tx(n + "_d.jpg"); m.albedo_color = tint; m.roughness = rough; m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	if ResourceLoader.exists(T + n + "_n.jpg"): m.normal_enabled = true; m.normal_texture = tx(n + "_n.jpg")
	if ResourceLoader.exists(T + n + "_r.jpg"): m.roughness_texture = tx(n + "_r.jpg")
	m.uv1_triplanar = true; m.uv1_world_triplanar = true; m.uv1_triplanar_sharpness = 8; m.uv1_scale = Vector3.ONE / co; dirt(m, .37); return m
