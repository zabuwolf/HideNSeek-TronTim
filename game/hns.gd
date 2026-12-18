extends Level
## TRỐN TÌM – trường tiểu học Vĩnh Ninh, lớp 5A.
const M := "Lớp trưởng Minh"
const T := "Bác bảo vệ Thọ"
var minh: Body
var tho: Body
var kids: Array = []
var d_class: Node3D
var d_fin: Node3D
var d_um: Node3D
var hatch: Node3D
var podium: Node3D
var curtain: Node3D
var cabinet: Node3D
var hollow: Node3D
var desks: Array = []
var screws := 0
var beads: Node3D
var spot_l: SpotLight3D
var table: Node3D
var petals: Array = []
var lm_class: Light3D
var um_l: OmniLight3D
const TREE := Vector3(6.25, 0, 4)

func build() -> void:
	gi_box = AABB(Vector3(-1.2, -.3, -7.4), Vector3(18.4, 5.4, 19.2))
	env.ambient_light_energy = .5
	env.background_color = Color(.014, .022, .045)
	var ng := VN.tuong(Color(.8, .6, .24), Color(.34, .24, .17), .75, .45, .85, 3.4)       # tường vàng trường học
	var lop := VN.tuong(Color(.78, .76, .64), Color(.2, .36, .3), 1.15, .38, .6)
	var tv := VN.tuong(Color(.6, .66, .58), Color(.24, .33, .3), 1.15, .5, .7)
	var bv := VN.tuong(Color(.7, .66, .5), Color(.3, .36, .34), 1.0, .6, .8, 2.6)
	var rao := VN.tuong(Color(.62, .52, .3), Color.BLACK, 0, .9, 1.0, 2.4)
	var chay_ := VN.tuong(Color(.085, .07, .062), Color.BLACK, 0, .1, .9)
	var cl := VN.tuong(Color(.7, .69, .62), Color.BLACK, 0, .35, .8, 9.0)
	var xm := VN.nen("xi_mang", 1.8, Color(1.05, 1.0, .9))
	var go := VN.mat("go_cu")
	var moon := DirectionalLight3D.new()
	moon.light_color = Color(.55, .68, 1)
	moon.light_energy = .42
	moon.rotation_degrees = Vector3(-46, -150, 0)
	moon.shadow_enabled = true
	moon.light_volumetric_fog_energy = .5
	add_child(moon)
	ball(Vector3.ONE * 1.1, Vector3(11, 17, 34), col(Color(.9, .93, 1), 1, 0, 1.2))
	# nền, trần
	floor_(-1, 1.45, 16, 11.5, VN.nen("xi_mang", 2.6, Color(.92, .86, .78)))
	floor_(-1, 0, 16, 1.45, xm, .002)
	floor_(0, -5.6, 8, 0, VN.nen("gach_bong2", .8, Color(.86, .82, .76)), .001)
	floor_(8, -5.6, 11, 0, VN.nen("xi_mang", 1.5, Color(.2, .17, .15)), .001)
	floor_(11, -7, 17, 0, VN.nen("reu", 1.6, Color(.36, .34, .34)), .001)
	ceil_(0, -5.6, 8, 0, cl)
	ceil_(8, -5.6, 11, 0, chay_)
	ceil_(11, -7, 17, 0, col(Color(.01, .01, .02), 1), 4.5)
	# dãy nhà
	wall(Vector2(0, 0), Vector2(11, 0), ng, [[1.1, 2.0, 0, 2.1], [2.35, 3.4, 1.0, 1.95], [3.6, 4.4, 0, .85], [6, 7.0, 0, 2.15]], 3.4)
	wall(Vector2(11, 0), Vector2(16, 0), ng, [], 3.4)
	wall(Vector2(.06, -.07), Vector2(4.94, -.07), lop, [[1.04, 1.94, 0, 2.1], [2.29, 3.34, 1.0, 1.95], [3.54, 4.34, 0, .85]], H, 0, .02)
	wall(Vector2(5.06, -.07), Vector2(7.94, -.07), tv, [[.94, 1.94, 0, 2.15]], H, 0, .02)
	wall(Vector2(0, -5.5), Vector2(0, 0), lop, [[1.2, 2.6, 1, 2.2], [3.2, 4.6, 1, 2.2]])
	wall(Vector2(0, -5.5), Vector2(5, -5.5), lop)
	wall(Vector2(5, -5.5), Vector2(8, -5.5), tv)
	wall(Vector2(4.97, -5.5), Vector2(4.97, 0), lop, [], H, 0, .06)
	wall(Vector2(5.03, -5.5), Vector2(5.03, 0), tv, [], H, 0, .06)
	wall(Vector2(8, -5.5), Vector2(8, 0), tv, [[2.5, 3.4, 0, 1.0]])
	wall(Vector2(8, -5.5), Vector2(11, -5.5), chay_)
	wall(Vector2(8.07, -5.5), Vector2(8.07, 0), chay_, [[2.5, 3.4, 0, 1.0]], H, 0, .02)
	wall(Vector2(8, -.07), Vector2(11, -.07), chay_, [], H, 0, .02)
	wall(Vector2(11, -5.5), Vector2(11, 0), chay_, [[2.1, 3.4, 0, 2.2]])
	# hiên lợp ngói, cột, vì kèo
	var mai := box(Vector3(17.2, .07, 5.0), Vector3(7.6, 4.05, -.65), VN.nen("ngoi_ta", 1.1, Color(.82, .72, .68)), self, false)
	mai.rotation_degrees.x = 24
	for x in [.3, 2.9, 5.3, 7.5, 10.6, 13.2]:
		vn("cot_hien", Vector3(x, 0, 1.22), 0, true, self, Vector3(.9, .97, .9))
		vn("vi_keo", Vector3(x, 3.42, .55), 0, false).rotation_degrees.x = 24
	for z in [.35, .95]: box(Vector3(16.4, .05, .06), Vector3(7.6, 3.62 - z * .44, z), go, self, false)
	box(Vector3(17, .06, .1), Vector3(7.5, .03, 1.45), VN.mat("xi_mang"), self, false)
	for z in [-3.6, -1.6]: vn("cua_so_lop", Vector3(0, 1.6, z), 90, false)
	vn("cua_so_lop", Vector3(2.875, 1.475, 0), 0, false, self, Vector3(.72, .75, 1))
	# tường rào cắm mảnh chai
	wall(Vector2(-.5, 0), Vector2(-.5, 8), rao, [], 2.4)
	wall(Vector2(15.5, 0), Vector2(15.5, 8), rao, [], 2.4)
	wall(Vector2(-.5, 8), Vector2(15.5, 8), rao, [[3, 5.4, 0, 2.4]], 2.4)
	wall(Vector2(-.5, 11), Vector2(8, 11), rao, [], 3)
	for x in [-.5, 8]: wall(Vector2(x, 8), Vector2(x, 11), rao, [], 3)
	_manh_chai()
	_phia_xa()
	var gate := empty(Vector3(3.7, 0, 8))
	gate.add_child(VN.prop("cong_truong"))
	_solid(gate, Vector3(2.4, 2.3, .03), Vector3(0, 1.15, 0))
	act("gate", "Trèo qua cổng trường", gate, _climb)
	for x in [2.2, 5.2]: vn("tru_cong", Vector3(x, 0, 8), 0)
	box(Vector3(3.2, .62, .09), Vector3(3.7, 2.85, 8), VN.mat("sat_xanh"), self, false)
	vn("treo_bien_truong", Vector3(3.7, 2.85, 8.05), 0, false)
	vn("treo_khau_hieu2", Vector3(3.7, 2.85, 7.95), 180, false)
	# cột điện đầu ngõ
	cyl(.13, 6, Vector3(6.6, 3, 10.4), VN.mat("xi_mang"), self, .1)
	var can := cyl(.025, 1.1, Vector3(6.3, 3.7, 9.95), VN.mat("sat"))
	can.rotation_degrees = Vector3(70, 35, 0)
	vn("den_chup", Vector3(6.0, 3.95, 9.5), 0, false)
	vn("day_dien", Vector3(6.6, 4.6, 10.3), 0, false, self, Vector3(6, 1, 1))
	vn("xe_dap", Vector3(1.0, 0, 8.45), 4, .9)
	tam("trong_phun1", Vector2(.8, .5), Vector3(1.0, 1.6, 10.93), Vector3(0, 180, 2))
	tam("trong_phun3", Vector2(.9, .31), Vector3(6.5, 1.2, 8.07), Vector3(0, 0, -2))
	# đèn
	lamp(Vector3(6.0, 3.45, 9.5), Color(1, .75, .45), 2.4, 8, true)
	lm_class = tuyp(Vector3(2.5, H, -3.3), 0, Color(.86, 1, .9), 1.7, 7, true)
	tuyp(Vector3(2.5, H, -1.2), 0, Color(.86, 1, .9), .8, 5)
	den(Vector3(6.5, H, -2.7), Color(1, .78, .5), 1.7, 5.5, true)
	den(Vector3(2.4, 3.42, .7), Color(1, .78, .46), 1.9, 6.5, true)
	den(Vector3(9.2, 3.42, .7), Color(1, .74, .42), 1.8, 6.5, true)
	den(Vector3(12.05, 2.62, 4.0), Color(1, .7, .35), 1.5, 5, true)
	box(Vector3(.5, .04, .06), Vector3(12.25, 2.62, 4.0), VN.mat("sat"), self, false)
	# cửa
	d_class = cua("cua_go", Vector3(1.1, 0, 0), 0)
	d_class.rotation_degrees.y = 100
	act("classdoor", "Cửa lớp 5A", d_class, func(): await think("Cửa bị chốt từ bên ngoài.")).on = false
	_bien("LỚP 5A", Vector3(1.55, 2.42, .07), 0, .5)
	d_fin = cua("cua_sat", Vector3(6, 0, 0), 0, false)
	act("findoor", "Mở cửa phòng tài vụ", d_fin, _fin_door)
	_bien("PHÒNG TÀI VỤ", Vector3(6.5, 2.42, .07), 0, .84)
	vn("trong_truong", Vector3(8.45, 0, .55), 0)
	vn("treo_noi_quy", Vector3(5.35, 1.6, .065), 0, false)

	# lớp 5A
	var bd := empty(Vector3(2.5, 1.55, -5.4))
	bd.add_child(VN.prop("bang_lop"))
	text3("Thứ Sáu ngày 13\nĐêm nay chơi trốn tìm nhé!", Vector3(-.3, .1, .04), 0, 130, Color(.85, .9, .85), G.f_hand, 0, bd)
	act("board", "Úp mặt vào bảng, đếm đến 5", bd, _count, Vector3(3.2, 1.2, .1)).on = false
	vn("treo_khau_hieu1", Vector3(2.5, 2.55, -5.43), 0, false)
	box(Vector3(3.8, .14, 1.0), Vector3(2.5, .07, -4.95), VN.mat("go_tap"))
	vn("ban_sat", Vector3(4.15, 0, -3.95), 90)
	vn("lo_hoa", Vector3(4.6, .81, -4.05), 0, false)
	vn("ghe_dau", Vector3(4.3, .14, -4.75), 8)
	var sm := empty(Vector3(3.85, .818, -3.9))
	sm.rotation_degrees.y = 80
	tam("anh_giay_o_ly", Vector2(.3, .22), Vector3.ZERO, Vector3(-90, 0, 0), sm)
	text3("Sơ đồ lớp", Vector3(0, .004, -.06), 0, 34, Color(.1, .1, .4), G.f_hand, -90, sm)
	act("seatmap", "Xem sơ đồ lớp trên bàn giáo viên", sm, _seats, Vector3(.4, .14, .4)).on = false
	var mess := [[.85, -3.4, 24], [2.2, -3.1, 100], [1.0, -2.2, -50], [2.2, -1.75, 12], [.85, -1.0, 80], [3.5, -2.5, 38]]
	for i in 6:
		var dk := empty(Vector3(mess[i][0], 0, mess[i][1]))
		dk.rotation_degrees.y = mess[i][2]
		vn("ban_hs", Vector3.ZERO, 0, true, dk)
		if i % 2 == 0: tam("anh_vo", Vector2(.17, .24), Vector3(.2, .775, -.02), Vector3(-90, 0, 12), dk)
		desks.append(dk)
	vn("quat_tran", Vector3(2.5, H, -2.3), 20, false)
	vn("treo_giay_khen3", Vector3(4.93, 1.75, -3.4), -90, false)
	vn("treo_noi_quy", Vector3(4.93, 1.6, -2.2), -90, false)
	vn("ke_sach", Vector3(4.78, 0, -1.2), -90)
	vn("xo_gao", Vector3(.3, 0, -.4), 40, false)
	model("plastic_broom", Vector3(.2, 0, -5.2), 45, 1.15, false)
	tam("trong_phun2", Vector2(.7, .16), Vector3(1.1, 1.0, -5.435))
	var co := cyl(.03, .006, Vector3(1.05, 2.22, -5.33), col(Color(.85, .87, .9), .2, 1))
	co.rotation_degrees.x = 90
	act("silver", "Lấy đồng xu bạc kẹt trên mép bảng", co, _coin.bind("silver", co), Vector3(.14, .14, .14))
	var cg := cyl(.03, .006, Vector3(2.95, 1.015, -.08), col(Color(1, .78, .25), .25, 1))
	act("gold", "Lấy đồng xu vàng ở khe cửa sổ", cg, _coin.bind("gold", cg), Vector3(.14, .12, .16))
	hatch = empty(Vector3(4.0, .43, -.05))
	box(Vector3(.8, .82, .04), Vector3.ZERO, VN.mat("tole_xam"), hatch)
	for i in 4:
		var s := empty(Vector3([-.33, .33, -.33, .33][i], [.34, .34, -.34, -.34][i], -.04), hatch)
		var c := cyl(.028, .02, Vector3.ZERO, VN.mat("inox"), s)
		c.rotation_degrees.x = 90
		box(Vector3(.045, .008, .006), Vector3(0, 0, -.011), col(Color(.02, .02, .02)), s, false)
		act("s%d" % i, "Vặn ốc vít", s, _screw.bind(i, s), Vector3(.15, .15, .1))
	act("crawl", "Chui ra ngoài", empty(Vector3(4.0, .45, 0)), _crawl_out, Vector3(.8, .8, .3)).on = false

	# sân trường
	_tree()
	vn("cot_co", Vector3(10.0, 0, 4.1), 0)
	vn("ghe_da", Vector3(11.2, 0, 7.5), 180)
	vn("ghe_da", Vector3(1.0, 0, 7.5), 180)
	vn("ghe_da", Vector3(6.9, 0, 7.5), 180)
	_lo_co(Vector3(2.0, .006, 4.2))
	vn("xe_dap", Vector3(14.4, 0, 2.2), 4, .9)
	vn("thung_rac", Vector3(.15, 0, .9), 0)
	model("trashbag", Vector3(14.6, 0, 7.3), 30)
	model("exterior_aircon_unit", Vector3(13, 1.9, .28), 0, 0, false, ["exterior_aircon_unit_rusted"])
	for p in [[-.1, 5.5], [8.2, 7.75], [13.4, 1.6], [15.1, 6], [5.35, 5.2], [-.2, 2.4], [9.2, 3.5], [15.2, 2.0], [12.2, 7.8], [.3, 7.85], [7.2, 2.8]]: model("weed_plant_02", Vector3(p[0], 0, p[1]), p[0] * 50, .13 + fmod(p[0] * 7.3, 1.0) * .1, false)
	var pb := empty(Vector3(8.6, 1.5, 7.9))
	box(Vector3(1.6, 1.1, .05), Vector3.ZERO, VN.mat("giay"), pb, false)
	for y in [-.57, .57]: box(Vector3(1.76, .07, .09), Vector3(0, y, 0), VN.mat("go_son2"), pb, false)
	for x in [-.85, .85]: box(Vector3(.07, 1.2, .09), Vector3(x, 0, 0), VN.mat("go_son2"), pb, false)
	text3("BẢNG QUY HOẠCH TRƯỜNG", Vector3(0, .46, -.03), 180, 70, Color(.6, .1, .1), G.f_bold, 0, pb)
	for x in 7: box(Vector3(.006, .84, .004), Vector3(-.7 + x * .233, -.06, -.027), col(Color(.5, .15, .1)), pb, false)
	for y in 5: box(Vector3(1.4, .006, .004), Vector3(0, -.48 + y * .21, -.027), col(Color(.5, .15, .1)), pb, false)
	for q in [[.35, .25, .4, .14, "Lớp học"], [-.35, .25, .5, .14, "Phòng lễ"], [0, -.16, .13, .13, "Cây"], [-.5, -.1, .2, .2, "Bảo vệ"], [.3, -.42, .3, .06, "Cổng"]]:
		box(Vector3(q[2], q[3], .004), Vector3(q[0], q[1], -.026), col(Color(.5, .62, .5) if q[4] == "Cây" else Color(.72, .56, .34)), pb, false)
		text3(q[4], Vector3(q[0], q[1], -.031), 180, 34, Color(.15, .1, .08), G.f_hand, 0, pb)
	act("plan", "Xem bảng quy hoạch", pb, _plan)
	var yp := model("power_box_01", Vector3(9.75, 1.5, .14), 0, .7, false)
	act("ypanel", "Xem bảng điện ngoài sân", yp, _ypanel)
	for x in [1.0, 3.0, 5.0, 7.0, 9.0, 11.0]: vn("day_dien", Vector3(x, 2.9, .08), 0, false)
	# phòng bảo vệ
	wall(Vector2(12.5, 2.7), Vector2(15.5, 2.7), bv, [], 2.6)
	wall(Vector2(12.5, 5.4), Vector2(15.5, 5.4), bv, [], 2.6)
	wall(Vector2(12.5, 2.7), Vector2(12.5, 5.4), bv, [[.3, 1.1, 0, 2.05], [1.7, 2.3, .55, 1.0]], 2.6)
	box(Vector3(3.5, .06, 3.3), Vector3(13.9, 2.68, 4.05), VN.nen("tole_xam", 1.2), self, false).rotation_degrees.z = 3
	box(Vector3(3.1, .05, 2.8), Vector3(14, 2.6, 4.05), VN.nen("go_tap", 1.0, Color(.7, .66, .6)), self, false).name = "tran_bv"
	cua("cua_nho", Vector3(12.5, 0, 3.8), 90)
	_bien("BẢO VỆ", Vector3(12.43, 2.28, 3.4), -90, .56)
	vn("giuong_don", Vector3(14.9, 0, 4.1), 0, .58)
	vn("ban_hoc", Vector3(13.6, 0, 5.05), 180)
	vn("noi_nhom", Vector3(13.7, .765, 5.0), 0, false)
	vn("quat_coc", Vector3(13.35, .765, 5.1), 200, false)
	var gl := empty(Vector3(12.46, .78, 4.7))
	for i in 5: box(Vector3(.03, .03, .6), Vector3(0, -.18 + i * .09, 0), VN.mat("sat"), gl, false)
	act("vent", "Nhìn qua khe thông gió", gl, _vent, Vector3(.16, .5, .64))
	var vl := OmniLight3D.new()
	vl.position = Vector3(13.2, 1.5, 4.3)
	vl.light_color = Color(1, .75, .4)
	vl.omni_range = 3
	vl.light_energy = 1.2
	add_child(vl)
	for q in [[0, Vector3(.35, .05, 6.6), 25], [1, Vector3(10.0, .05, .5), 5], [2, Vector3(14.3, .05, 6.4), -50]]:
		var pp := empty(q[1])
		pp.rotation_degrees.y = q[2]
		var pc := cyl(.028, .7, Vector3.ZERO, VN.mat("inox"), pp)
		pc.rotation_degrees.z = 90
		act("pipe%d" % q[0], "Nhặt đoạn ống nước", pp, _pipe.bind(pp), Vector3(.75, .16, .2)).on = false

	# phòng tài vụ
	cabinet = vn("tu_ho_so", Vector3(5.8, 0, -5.12))
	vn("tu_ho_so", Vector3(5.32, 0, -5.12))
	var lg := empty(Vector3(5.8, 1.35, -5.1))
	lg.rotation_degrees.y = 12
	box(Vector3(.26, .045, .34), Vector3.ZERO, VN.mat("bia1"), lg, false)
	box(Vector3(.25, .035, .345), Vector3(.008, 0, 0), VN.mat("giay"), lg, false)
	text3("SỔ TÀI VỤ", Vector3(0, .024, -.05), 0, 40, Color(.85, .7, .35), G.f_bold, -90, lg)
	act("ledger", "Đọc sổ tài vụ", lg, _ledger, Vector3(.34, .2, .4))
	var nw := empty(Vector3(6.95, 1.5, -5.42))
	for i in 5:
		var s := empty(Vector3(-.3 + (i % 3) * .3, .25 - (i / 3) * .42, .01 + i * .002), nw)
		s.rotation_degrees.z = [4, -3, 6, -5, 3][i]
		tam("anh_bao_cu", Vector2(.27, .37), Vector3.ZERO, Vector3.ZERO, s)
		box(Vector3(.235, .07, .002), Vector3(0, .13, .001), col(Color(.66, .61, .48), .95), s, false)
		text3(["MẤT TÍCH", "TÌM TRẺ LẠC", "SONG SINH", "LỚP 5A", "BÍ ẨN"][i], Vector3(0, .13, .003), 0, 40, Color(.1, .08, .07), G.f_bold, 0, s)
	for x in [-.15, .12]: tam("anh_bua%d" % (0 if x < 0 else 1), Vector2(.07, .17), Vector3(x, -.28, .022), Vector3(0, 0, x * 40), nw)
	act("news", "Đọc những bài báo trên tường", nw, _news, Vector3(.95, .9, .1))
	act("drawer", "Ngăn tủ khoá số", empty(Vector3(5.8, .5, -4.82)), _drawer, Vector3(.6, .6, .12))
	vn("ban_sat", Vector3(5.36, 0, -2.6), 0)
	vn("dien_thoai", Vector3(5.34, .81, -2.95), 80, false)
	vn("am_tra", Vector3(5.3, .81, -2.2), 40, false)
	vn("ghe_dau", Vector3(5.8, 0, -2.5), 90, false)
	vn("treo_giay_khen3", Vector3(7.935, 1.95, -2.6), -90, false)
	var fp := model("power_box_01", Vector3(7.46, 1.45, -.14), 180, .75, false)
	fp.visible = false
	flags.fp = fp
	act("panel", "Bảng điện", fp, _panel).on = false
	curtain = empty(Vector3(7.46, 0, -.3))
	for i in 15:
		var c := cyl(.036, 2.0, Vector3(-.36 + i * .0514, 1.15, .018 * (i % 2)), VN.mat("vai_do"), curtain)
		c.scale.z = .7
	var tc := cyl(.012, 1.0, Vector3(7.46, 2.17, -.3), VN.mat("thep_vang"))
	tc.rotation_degrees.z = 90
	act("curtain", "Kéo tấm rèm", curtain, _curtain, Vector3(.85, 2, .16), Vector3(0, 1.15, 0))
	podium = empty(Vector3(7.6, 0, -2.55))
	vn("buc", Vector3.ZERO, 0, true, podium)
	act("podium", "Đẩy bục phát biểu", podium, _podium)
	act("hole", "Chui vào căn phòng bí mật", empty(Vector3(8, .5, -2.55)), _hole.bind(true), Vector3(.3, 1, .9)).on = false
	act("holeb", "Chui ra phòng tài vụ", empty(Vector3(8.16, .5, -2.55)), _hole.bind(false), Vector3(.1, 1, .9)).on = false

	# phòng lễ cháy đen
	spot_l = SpotLight3D.new()
	spot_l.position = Vector3(9.5, 2.8, -2.6)
	spot_l.rotation_degrees.x = -90
	spot_l.spot_range = 4
	spot_l.spot_angle = 32
	spot_l.light_energy = 5
	spot_l.light_color = Color(1, .85, .65)
	spot_l.shadow_enabled = true
	add_child(spot_l)
	var bn := empty(Vector3(9.5, .03, -2.6))
	var vc := tam("anh_vo", Vector2(.2, .28), Vector3(-.1, .012, 0), Vector3(-90, 14, 0), bn)
	vc.material_override = VN.mat("anh_vo").duplicate()
	vc.material_override.albedo_color = Color(.3, .22, .16)
	box(Vector3(.2, .02, .28), Vector3(-.1, 0, 0), col(Color(.05, .04, .035), 1), bn, false).rotation_degrees.y = 14
	var tr := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = .035
	tm.outer_radius = .048
	tr.mesh = tm
	tr.position = Vector3(.2, .01, .05)
	tr.material_override = col(Color(.07, .05, .04), 1)
	bn.add_child(tr)
	act("burnt", "Nhặt quyển vở cháy và chiếc vòng", bn, _burnt.bind(bn), Vector3(.6, .2, .45)).on = false
	var than := VN.nen("go_cu", .6, Color(.1, .085, .075))
	for q in [[8.75, -.75, 62, 0, 0], [10.35, -.62, 8, 0, 0]]:
		var b := vn("ban_hs", Vector3(q[0], 0, q[1]), q[2], true)
		for m in b.find_children("*", "MeshInstance3D", true, false): for i in m.mesh.get_surface_count(): m.set_surface_override_material(i, than)
	for q in [[10.5, -1.5, 70], [8.5, -1.7, -30], [10.2, -3.4, 15], [9.0, -1.4, 120], [10.6, -4.3, 60]]:
		var b := box(Vector3(.5 + fmod(q[2] * .13, .6), .04, .09), Vector3(q[0], .06, q[1]), than, self, false)
		b.rotation_degrees = Vector3(12, q[2], 5)
	table = empty(Vector3(9.6, 0, -4.9))
	vn("ban_le", Vector3.ZERO, 0, true, table)
	vn("bat_huong", Vector3(0, .82, -.1), 0, false, table)
	act("altar", "Bày bàn lễ cầu siêu", table, _altar).on = false
	d_um = empty(Vector3(11, 0, -3.4))
	box(Vector3(.1, 2.2, 1.3), Vector3(0, 1.1, .65), chay_, d_um)
	act("kneel", "Quỳ lạy trước bàn lễ", empty(Vector3(9.6, .3, -4.2)), _kneel, Vector3(.9, .6, .5)).on = false

	# U Minh
	for s in [[Vector3(6, 4.5, .1), Vector3(14, 2.2, -7)], [Vector3(6, 4.5, .1), Vector3(14, 2.2, -.2)], [Vector3(.1, 4.5, 7), Vector3(17, 2.2, -3.5)], [Vector3(.1, 4.5, 1.6), Vector3(11.06, 2.2, -6.2)]]: box(s[0], s[1], col(Color(.012, .014, .025), 1))
	var g := empty(Vector3(14, 0, -3.4))
	vn("mo", Vector3.ZERO, 0, .5, g)
	text3("TẬP THỂ LỚP 5A\nTrường Vĩnh Ninh\n\nAn · Bình · Chi\nDũng · Hà · Long", Vector3(0, .86, -.672), 0, 56, Color(.8, .64, .3), G.f_bold, 0, g)
	cyl(.012, .4, Vector3(0, .74, .1), col(Color(.15, .35, .15)), g)
	for r in 2:
		for i in 8:
			var ph := empty(Vector3(0, .93, .1), g)
			ph.rotation.y = i * TAU / 8 + r * .39
			var pv := empty(Vector3.ZERO, ph)
			var pt := ball(Vector3(.035, .1, .012), Vector3(0, .09, 0), col(Color(1, .75, .82), .5, 0, .5), pv)
			pt.position.y = .085
			pv.rotation_degrees.x = 4
			petals.append([pv, 78.0 if r == 0 else 42.0])
	for i in 14:
		var p := Vector3(14, 0, -3.4) + Vector3(cos(i * TAU / 14) * 1.5, 0, sin(i * TAU / 14) * 1.4)
		var hn := .07 + .07 * fmod(i * .37, 1.0)
		cyl(.022, hn, p + Vector3(0, hn / 2, 0), VN.mat("nen_do" if i % 2 else "nen"))
		flame(p + Vector3(0, hn, 0), .09)
	for s in [-1, 1]: vn("vong_hoa", Vector3(14 + s * 1.5, 0, -5.4), s * -14, false)
	um_l = lamp(Vector3(14, 1.4, -2.0), Color(1, .65, .3), 1.7, 6, true)
	zone(Vector3(11.4, 0, -6), Vector3(16.8, 2, -.4), _uminh)

	goc = [[Vector3(9.4, 1.5, 6.9), Vector3(8.6, 1.6, 6.6), Vector3(4.0, 1.9, 1.0)], [Vector3(4.5, 1.5, -.6), Vector3(4.1, 1.5, -1.3), Vector3(1.5, 1.2, -5)], [Vector3(4.6, 1.3, 10.7), Vector3(4.2, 1.4, 10.2), Vector3(3.5, 2.2, 6)]]
	minh = Body.minh()
	tho = Body.guard()
	for b in [minh, tho]:
		add_child(b)
		b.visible = false
	for i in 6:
		var k := Body.kid()
		add_child(k)
		k.visible = false
		kids.append(k)
	zone(Vector3(.3, 0, -5), Vector3(4.7, 2, -.5), _class_in)
	pl.has_lamp = true
	pl.lamp.light_energy = 2.2
	steps = ["gate", func(): pl.place(Vector3(2.9, 0, -1), Vector3(2.5, 1.5, -5)), .5, "board", "silver", "gold", "s0", "s1", "s2", "s3", "crawl", "minh", "beads", "pipe0", "pipe1", "pipe2", "vent", "findoor",
		"ledger", "news", "drawer", "curtain", "ypanel", "panel", "podium", "hole", "burnt", "holeb", func(): pl.place(Vector3(3.2, 0, -1), Vector3(2.5, 1.5, -5)), .5, "seatmap",
		func(): pl.place(Vector3(6.5, 0, -1.5), Vector3(6.6, 1, -5)), .5, "paper", "plan", "hollow", "hole", "bag", "altar", "kneel", func(): pl.place(Vector3(12.2, 0, -2.7), Vector3(14, 1, -3.4))]

## Chụp phòng bảo vệ làm nền cho câu đố móc chìa: --bot=hns_chup
func chup() -> void:
	ui.visible = false; get_window().size = Vector2i(1000, 510); env.volumetric_fog_enabled = false; ccam.fov = 62
	vn("ghe_dau", Vector3(14.1, 0, 3.4), 90, false); tho.visible = true; pop(tho, Vector3(14.1, .0, 3.4), Vector3(12, 0, 3.5), "sit"); tho.blinks = false
	box(Vector3(.02, .3, .5), Vector3(15.42, 1.62, 4.55), VN.mat("go_nau"), self, false)
	for i in 5: cyl(.006, .05, Vector3(15.39, 1.68, 4.37 + i * .09), VN.mat("inox")).rotation_degrees.z = 90
	lamp(Vector3(13.6, 2.1, 4.2), Color(1, .75, .45), 1.6, 4.5); shot(Vector3(12.6, 1.15, 4.15), Vector3(15.4, 1.12, 4.1)); await wait(1.5); await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg(G.shots + "/phong_bv.jpg", .93); get_tree().quit()

## Biển phòng tráng men xanh.
func _bien(s: String, p: Vector3, yaw: float, w: float) -> void:
	var n := empty(p)
	n.rotation_degrees.y = yaw
	box(Vector3(w, .19, .012), Vector3.ZERO, VN.mat("men_xanh"), n, false)
	box(Vector3(w - .03, .16, .003), Vector3(0, 0, .006), col(Color(.78, .78, .72), .35), n, false)
	box(Vector3(w - .045, .145, .003), Vector3(0, 0, .0075), VN.mat("men_xanh"), n, false)
	text3(s, Vector3(0, 0, .011), 0, 92, Color(.95, .95, .9), G.f_bold, 0, n)

## Mảnh chai cắm trên đầu tường rào.
func _manh_chai() -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	var pm := PrismMesh.new()
	pm.size = Vector3(.05, .11, .008)
	pm.left_to_right = .25
	mm.mesh = pm
	var l: Array = []
	for q in [[Vector3(-.5, 2.4, 0), Vector3(-.5, 2.4, 8)], [Vector3(15.5, 2.4, 0), Vector3(15.5, 2.4, 8)], [Vector3(-.5, 2.4, 8), Vector3(1.9, 2.4, 8)], [Vector3(5.5, 2.4, 8), Vector3(15.5, 2.4, 8)], [Vector3(-.5, 3, 11), Vector3(8, 3, 11)]]:
		var n := int(q[0].distance_to(q[1]) / .07)
		for i in n: l.append(q[0].lerp(q[1], (i + randf()) / n) + Vector3(randf_range(-.035, .035), .03, randf_range(-.035, .035)))
	mm.instance_count = l.size()
	for i in l.size():
		mm.set_instance_transform(i, Transform3D(Basis.from_euler(Vector3(randf_range(-.3, .3), randf() * TAU, randf_range(-.3, .3))).scaled(Vector3.ONE * randf_range(.5, 1.2)), l[i]))
		mm.set_instance_color(i, [Color(.1, .35, .16), Color(.35, .2, .06), Color(.55, .65, .62)][randi() % 3])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	var m := col(Color.WHITE, .08)
	m.vertex_color_use_as_albedo = true
	m.metallic_specular = .9
	mi.material_override = m
	add_child(mi)

## Ô lò cò kẻ phấn trên sân.
func _lo_co(p: Vector3) -> void:
	var m := col(Color(.72, .7, .64), 1)
	var o := [[0, 0], [0, 1], [-.5, 2], [.5, 2], [0, 3], [-.5, 4], [.5, 4]]
	for i in o.size():
		var c := p + Vector3(o[i][0] * .42, 0, -o[i][1] * .42)
		for k in 4:
			var v := Vector3([0, 0, -.21, .21][k], 0, [-.21, .21, 0, 0][k])
			var b := box(Vector3(.42, .002, .016) if k < 2 else Vector3(.016, .002, .42), c + v, m, self, false)
			b.rotation.y = randf_range(-.02, .02)
		text3(str(i + 1), c + Vector3(0, .002, 0), 0, 230, Color(.72, .7, .64), G.f_hand, -90)

## Phố xá bên ngoài tường rào.
func _phia_xa() -> void:
	seed(11)
	for i in 16:
		var a := i * TAU / 16
		var p := Vector3(7.5 + cos(a) * 27, 0, 3 + sin(a) * 25)
		var h := randf_range(4, 9)
		var w := randf_range(4, 8)
		box(Vector3(w, h, 3), Vector3(p.x, h / 2, p.z), col(Color(.03, .033, .045), 1), self, false).rotation.y = -a + PI / 2
		if i % 3 == 0:
			var q := p.lerp(Vector3(7.5, 0, 3), .075)
			box(Vector3(.6, .8, .05), Vector3(q.x, h * .6, q.z), col(Color(1, .68, .3), 1, 0, 1.1), self, false).rotation.y = -a + PI / 2
	for p in [Vector3(-4.5, 0, -3), Vector3(19, 0, 6), Vector3(12, 0, 13)]: vn("cay_phuong", p, p.x * 40, false, self, Vector3(1.1, 1.05, 1.1))
	randomize()

func _tree() -> void:
	vn("bon_cay", TREE, 0, .3)
	var t := vn("cay_phuong", TREE, 35, false)
	_solid(t, Vector3(.6, 3, .6), Vector3(0, 1.5, 0))
	for m in t.find_children("*", "MeshInstance3D", true, false): m.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	seed(4)
	for i in 46:
		var a := randf() * TAU
		var r := 1.2 + randf() * 2.8
		var p := TREE + Vector3(cos(a) * r, .007 + i * .0002, sin(a) * r)
		if p.z > 1.6 and p.z < 7.8: tam("trong_hoa_phuong", Vector2.ONE * randf_range(.16, .4), p, Vector3(-90, randf() * 360, 0))
	randomize()
	hollow = empty(TREE + Vector3(-.14, .95, .345))
	box(Vector3(.28, .42, .04), Vector3(.14, 0, 0), VN.mat("vo_cay"), hollow, false)
	act("hollow", "Nói chuyện với hốc cây", hollow, _hollow, Vector3(.36, .5, .14), Vector3(.14, 0, 0)).on = false

# ------------------------------------------------------------ mở đầu, lớp 5A
func start() -> void:
	if G.bot == "hns_chup": await chup(); return
	G.music("bg1", -15)
	G.loop_on("night", -16)
	pl.place(Vector3(3.7, 0, 10), Vector3(3.7, 1.4, 8))
	fade(0, 2)
	await talk([["", "Nửa đêm, trước cổng trường Vĩnh Ninh. Cả nhóm 5A hẹn nhau chơi trốn tìm."], ["", "Minh tới trước rồi. Phải vào thật khẽ, bác bảo vệ Thọ khó tính lắm."]])
	goal("Trèo qua cổng trường gặp lớp trưởng Minh.")

func _climb() -> void:
	off("gate")
	pop(minh, Vector3(4.1, 0, 5.6), Vector3(3.7, 0, 8))
	minh.visible = true
	G.sfx("giggle", -4)
	await say(M, "Hùuuuu! Trèo vào trường đi, nhanh lên!")
	cut_in(false)
	G.sfx("drag", -8)
	await shot(Vector3(3.7, 2.75, 8.25), Vector3(3.8, 1.2, 6), 1.5)
	await shot(Vector3(3.7, 1.5, 7.2), Vector3(4.1, 1.2, 5.6), .7)
	G.sfx("step0", 0)
	pl.place(Vector3(3.7, 0, 7.0), minh.global_position + Vector3(0, 1.1, 0))
	shot_end()
	cut_out()
	shot_hook("minh")
	await talk([[M, "Eeee sao các cậu đến muộn thế? Tớ đợi ở đây muỗi chích hết cả người rồi."], [M, "Tớ dỗi rồi. Phải khao kem thì tớ mới hết giận!"]])
	await ask("", "Trả lời Minh", ["Ừ ừ, mai khao cậu hai que.", "Cậu lúc nào cũng đòi kem."])
	await talk([[M, "Hihi. Các cậu vào lớp 5A, úp mặt lên bảng đếm đi nhé. Cấm ti hí!"], [M, "À mà... buổi đêm trường mình có ma đấyyy. Ai sợ thì đi về!"]])
	goal("Vào lớp 5A và úp mặt lên bảng đếm.", ["Lớp 5A là cánh cửa đang mở, bên trái dãy nhà."])
	minh.go(Vector3(1.6, 0, 1.4), 2.4)

func _class_in() -> void:
	on("board")
	await say(M, "Úp mặt lên bảng đếm đi đấy nhé. Đếm chậm thôi!")
	goal("Úp mặt vào bảng, đếm đến 5.")

func _count() -> void:
	off("board")
	pl.lock += 1
	await pl.turn_to(Vector3(pl.global_position.x, 1.5, -5.4), .5)
	await fade(1, .4)
	for s in ["Năm...", "Bốn...", "Ba..."]: await say("Bạn", s)
	G.sfx("run_slam", -2)
	d_class.rotation_degrees.y = 0
	on("classdoor")
	minh.visible = false
	for s in ["Hai...", "Một..."]: await say("Bạn", s)
	await fade(0, .4)
	pl.lock -= 1
	await say(M, "Đố các cậu tìm được tớ đấy, lêu lêu! Cửa tớ chốt rồi nhé, hahaha!")
	await think("Cửa bị chốt ngoài. Phải tìm đường khác.")
	goal("Tìm cách ra khỏi lớp 5A.", ["Dưới chân tường cạnh cửa có tấm sắt bắt bốn con ốc.", "Cần thứ gì mỏng, tròn và cứng để vặn ốc. Nhìn kỹ mép trên của bảng.", "Đồng xu bạc ở góc trái bảng. Xu vàng ở khe cửa sổ, sau này sẽ cần."])

func _coin(id: String, n: Node3D) -> void:
	n.queue_free()
	if id == "silver": give("silver", "Đồng xu bạc", "Hình tròn, cứng, cạnh mỏng. Tượng trưng cho trời.")
	else: give("gold", "Đồng xu vàng", "Ở giữa có lỗ vuông. Tượng trưng cho đất. Mềm, dễ cong.")
	if id == "silver": await _class_ghosts()

func _class_ghosts() -> void:
	pl.lock += 1
	G.sfx("laugh")
	for i in 6: pop(kids[i], desks[i].global_position + Vector3(.1, 0, .35), pl.global_position, "idle")
	await pl.turn_to(Vector3(1.4, 1, -2.2), .7)
	for i in (1 if G.soft else 6):
		await dim(.03, .06)
		for k in kids: k.visible = i % 2 == 1
		await dim(.5 if i % 2 else 1.0, .05)
		if i == 3: shot_hook("ma_lop")
		await wait(.22)
	for k in kids: k.visible = true
	await dim(.35, .2)
	await wait(1.0)
	G.sfx("stinger", -4)
	await dim(0, .05)
	for k in kids: k.visible = false
	await wait(.5)
	await dim(1, .6)
	pl.lock -= 1
	await think("Những cái bóng đen... vừa ngồi trong lớp. Đúng bằng số đứa trong nhóm mình.")

func _screw(i: int, n: Node3D) -> void:
	if not has("silver"):
		await think("Ốc chặt quá, không vặn được bằng tay." if not has("gold") else "Xu vàng mềm quá, vặn là cong mất.")
		return
	off("s%d" % i)
	G.sfx("tick")
	var t := create_tween().set_parallel()
	t.tween_property(n, "rotation:z", -TAU * 2, 1.0)
	t.tween_property(n, "position:z", -.09, 1.0)
	for k in 4:
		await wait(.22)
		G.sfx("tick", -4, .8)
	var f := create_tween()
	f.tween_property(n, "position:y", -.42, .25)
	await wait(.3)
	G.sfx("beads", -18, 1.8)
	screws += 1
	if screws < 4: return
	G.sfx("tu_sam", -3)
	var h := create_tween().set_parallel().set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	h.tween_property(hatch, "rotation_degrees:x", 88.0, .7)
	h.tween_property(hatch, "position", Vector3(4.0, .04, .5), .7)
	on("crawl")
	goal("Chui ra sân trường.")

func _crawl_out() -> void:
	off("crawl")
	G.sfx("drag", -6)
	await fade(1, .4)
	pl.place(Vector3(4.0, 0, 1.4), Vector3(6, 1.2, 4))
	await fade(0, .5)
	pop(minh, TREE + Vector3(1.4, 0, .8), TREE, "kneel")
	minh.visible = true
	act("minh", "Tìm thấy Minh!", minh, _found, Vector3(.6, 1.2, .6), Vector3(0, .6, 0))
	await say(M, "Tớ ở đây này, giỏi ra đây mà tìm! Lâu thế, tớ về bây giờ.")
	goal("Tìm Minh ở sân trường.", ["Tiếng nói vọng ra từ phía sau gốc cây."])

# ------------------------------------------------------------ sân trường
func _found() -> void:
	off("minh")
	minh.set_pose("idle")
	minh.face(pl.global_position)
	await talk([[M, "Mãi mới tìm ra tớ, kém thế! Giờ đến lượt tớ đi tìm, các cậu trốn nhé."], [M, "Suỵt... bác Thọ ra kìa! Bác ấy không nhìn thấy đâu, nhưng tai thính lắm."]])
	minh.visible = false
	await _patrol()
	minh.visible = true
	pop(minh, pl.global_position + (TREE - pl.global_position).normalized() * 1.5 if pl.global_position.distance_to(TREE) > 3 else Vector3(8.4, 0, 4.5), pl.global_position)
	await pl.turn_to(minh.global_position + Vector3(0, 1.1, 0))
	await talk([[M, "Tìm thấy rồi nhaaa! Các cậu trốn kém thế, thua thì mua kem cho tớ đi la là lá la."]])
	await _yard_ghost()

func _patrol() -> void:
	tho.visible = true
	pop(tho, Vector3(11.8, 0, 2.2), Vector3(9, 0, 2), "blind")
	tho.walking = true
	tho.gait = 4.5
	goal("Bảo vệ đi tuần! Đứng yên, hoặc cúi người [%s] khi ông ấy ở gần." % ("C" if G.web else "Ctrl"))
	ui.toast("♪ “Đêm nay ai đưa em về...” ♪", 5)
	for q in [Vector3(9, 0, 1.6), Vector3(5.2, 0, 2.0), Vector3(2.4, 0, 3.0), Vector3(2.6, 0, 5.6), Vector3(5.6, 0, 6.5), Vector3(9.4, 0, 6.0), Vector3(11.8, 0, 3.4)]:
		tho.face(q)
		while tho.global_position.distance_to(q) > .1:
			await get_tree().process_frame
			if ui.paused: continue
			var d := get_process_delta_time()
			tho.global_position = tho.global_position.move_toward(q, 1.5 * d)
			var ds := tho.global_position.distance_to(pl.global_position)
			if int(tho.t * 1.4) != int((tho.t - d) * 1.4): G.sfx("step0", -6 - ds, .7)
			if Engine.get_process_frames() % 12 == 0: fx("fear", clampf(.5 - ds * .12, 0, .5), .1)
			if (ds < 3.0 and pl.moving and not pl.crouch) or ds < .55:
				tho.walking = false
				tho.face(pl.global_position)
				pl.lock += 1
				G.sfx("stinger")
				pl.turn_to(tho.global_position + Vector3(0, 1.5, 0), .3)
				await say(T, "Lại là chúng mày! Tại sao đêm nào chúng mày cũng đến đây làm phiền tao?")
				time_left -= 120
				ui.toast("Bị bảo vệ tóm! Trừ 2 phút.")
				await fade(1, .3)
				pl.place(Vector3(13.8, 0, 7) if q.x < 8 else Vector3(1, 0, 4.6), tho.global_position + Vector3(0, 1.2, 0))
				await fade(0, .3)
				pl.lock -= 1
				tho.walking = true
				tho.face(q)
	shot_hook("baove")
	tho.visible = false
	tho.walking = false
	fx("fear", 0, .5)
	G.sfx("door_slam", -12)

func _yard_ghost() -> void:
	thunder()
	await wait(.8)
	G.sfx("beads", 2)
	await dim(.12, .2)
	await talk([[M, "Ơ, cái vòng của tớ... nó rơi đâu rồi?"], [M, "Các cậu đâu rồi? Sao tớ không nhìn thấy các cậu nữa? Tìm giúp tớ vòng với, huhu..."]])
	pl.lock += 1
	var c := pl.global_position
	var fwd := -pl.global_basis.z
	for i in 6:
		var a := fwd.rotated(Vector3.UP, -.9 + i * .36) * 4.0
		pop(kids[i], c + a, c, "idle")
		kids[i].visible = true
	minh.visible = false
	G.sfx("scream", -6)
	strobe(2.2)
	await wait(1.0)
	shot_hook("ma_san")
	for k in kids: k.go(c + (k.global_position - c).normalized() * 1.7, 2.0)
	await wait(1.3)
	for i in range(1, 6): kids[i].visible = false
	await jumpscare(kids[0], .9)
	pl.lock -= 1
	var bp: Vector3 = [Vector3(4.9, .03, 5.2), Vector3(8.6, .03, 3.2), Vector3(2.4, .03, 2.6)][randi() % 3]
	beads = empty(bp)
	for i in 18: ball(Vector3.ONE * .012, Vector3(cos(i * TAU / 18) * .06, 0, sin(i * TAU / 18) * .06), col(Color(.5, .25, .1), .25), beads)
	var gl := OmniLight3D.new()
	gl.light_color = Color(1, .7, .3)
	gl.light_energy = .8
	gl.omni_range = .9
	gl.position.y = .2
	beads.add_child(gl)
	act("beads", "Nhặt chuỗi niệm châu", beads, _beads, Vector3(.3, .16, .3))
	goal("Tìm chuỗi niệm châu cho Minh. [F] bật đèn pin.", ["Chuỗi hạt phát ánh sáng vàng nhạt trên nền sân, quanh gốc cây."])

func _beads() -> void:
	beads.queue_free()
	G.sfx("pickup")
	dim(1, 1.5)
	pop(minh, pl.global_position + pl.global_basis.z * 1.5, pl.global_position)
	minh.visible = true
	minh.face(pl.global_position)
	await pl.turn_to(minh.global_position + Vector3(0, 1.1, 0))
	await talk([[M, "Ôi may quá, vòng đây rồi! À... các cậu đây rồi. Sao các cậu hét ầm lên thế? Làm tớ giật cả mình."], [M, "Nhớ nhé, vòng này quý lắm. Có nó tớ mới..."], [T, "Đứa nào đấy?!"]])
	cut_in(false)
	pop(tho, minh.global_position + Vector3(2.2, 0, -.6), minh.global_position, "blind")
	tho.visible = true
	shot(minh.global_position + Vector3(-.6, 1.5, 2.8), minh.global_position + Vector3(.6, 1.0, 0), .8)
	await tho.go(minh.global_position + Vector3(.55, 0, -.1), 2.0)
	tho.set_pose("reach")
	minh.set_pose("cry")
	G.sfx("stinger", -6)
	shot_hook("bat_minh")
	await talk([[T, "Con nhà ai? Đêm hôm vào phá phách trường lớp! Mày còn đi với ai nữa không?"], [M, "Cháu đi một mình thôi ạ! Bác tha cho cháu, cháu đến lấy đồ để quên thôi mà..."], [T, "Vào phòng tài vụ ngồi đấy. Sáng mai tao báo bố mẹ mày."]])
	await fade(1, .6)
	minh.visible = false
	tho.visible = false
	G.sfx("door_slam")
	shot_end()
	cut_out()
	await fade(0, .6)
	await say(M, "(từ trong phòng tài vụ) Các cậu cứu tớ với! Chìa khoá treo trong phòng bác ấy đấy!")
	flags.jailed = true
	for i in 3: on("pipe%d" % i)
	goal("Lấy trộm chìa khoá phòng tài vụ.", ["Nhìn qua khe thông gió thấp trên tường phòng bảo vệ.", "Cần thứ gì dài để móc chìa: ba đoạn ống nước quanh sân.", "Ống: góc trái sân gần ghế, sát tường dưới bảng điện, góc phải sau phòng bảo vệ."])

func _pipe(n: Node3D) -> void:
	n.queue_free()
	flags.pipes = flags.get("pipes", 0) + 1
	G.sfx("beads", -14, .5)
	if flags.pipes == 3: give("pipe", "Ống nước dài", "Ba đoạn ghép lại thành một cây sào hơn hai mét.")
	else: ui.toast("Đoạn ống nước (%d/3)" % flags.pipes)

func _vent() -> void:
	if flags.has("finkey"): return
	if flags.get("pipes", 0) < 3:
		await think("Chùm chìa khoá treo trên tường, xa tầm tay. Bác bảo vệ đang ngủ gật. Cần thứ gì thật dài... ghép ống nước được không?" if flags.has("jailed") else "Phòng bảo vệ. Mùi rượu nồng nặc.")
		return
	if not await puzzle(mk(PHns.Fish.new(), "Móc chùm chìa khoá")): return
	flags.finkey = true
	off("vent")
	take("pipe")
	give("finkey", "Chìa khoá phòng tài vụ", "Lấy từ phòng bảo vệ.")
	goal("Mở cửa phòng tài vụ cứu Minh.")

# ------------------------------------------------------------ phòng tài vụ
func _fin_door() -> void:
	if not has("finkey"):
		G.sfx("locked")
		await think("Phòng tài vụ. Cửa khoá.")
		return
	take("finkey")
	off("findoor")
	G.sfx("unlock")
	pop(minh, Vector3(6.5, 0, -.9), Vector3(6.5, 0, 3), "reach")
	minh.visible = true
	await swing(d_fin, 110, .5)
	G.sfx("scream", -10)
	minh.go(Vector3(6.5, 0, -.45), 2)
	pl.shake = .5
	await say(M, "HÙ! Ta là ma đây! ...Hihi, ai bảo các cậu lâu quá.")
	minh.set_pose("idle")
	await minh.go(Vector3(7.2, 0, -4.2), 2.2)
	minh.face(Vector3(6, 0, -2))
	await talk([[M, "Nãy bị nhốt trong này tớ thấy cái tủ kia bí ẩn lắm. Xem có gì bên trong nào?"]])
	goal("Khám xét phòng tài vụ.", ["Đọc sổ tài vụ trên nóc tủ. Trang cuối có vết hằn.", "Tô chì lên trang cuối để thấy mã ngăn tủ: 4751."])

func _ledger() -> void:
	if not has("ledger"):
		await read("SỔ TÀI VỤ", "Tháng 9: sửa chữa hệ thống điện phòng học: [b]chưa duyệt chi[/b].\nTháng 10: sửa chữa hệ thống điện: [b]chưa duyệt chi[/b].\nTháng 11: sửa chữa hệ thống điện: [b]chưa duyệt chi[/b].\n\nTháng 12: chi “giữ im lặng” cho báo chí: đã duyệt.\nChi bồi dưỡng bảo vệ Thọ để không nói gì: [b]ông Thọ trả lại tiền[/b].\n\n[i]Trang cuối bị xé mất một mẩu, trang sau còn hằn nét bút.[/i]")
		give("ledger", "Sổ tài vụ", "Trang cuối bị xé, còn hằn nét bút.", "Ba tháng liền không duyệt tiền sửa điện. Tháng 12 chi tiền “giữ im lặng”. Ông Thọ trả lại tiền.")
	if not flags.has("rub") and await puzzle(mk(PHns.Rub.new(), "Trang cuối sổ tài vụ")):
		flags.rub = true
		items.ledger.doc += "\n\nVết hằn trên trang cuối: 4751"

func _news() -> void:
	await read("BÁO CŨ", "[b]KỲ 1:[/b] Nữ sinh L. mất tích bí ẩn tại khu tập thể Khâm Thiên.\n\n[b]KỲ 2:[/b] Cặp song sinh Mai Linh, Mai Lan biến mất sau giờ tan học.\n\n[b]KỲ 4 (kỳ cuối):[/b] Một nhóm học sinh lớp 5A trường tiểu học Vĩnh Ninh mất tích. Nhà trường khẳng định: “Không có chuyện gì xảy ra.”\n\n[i]Kỳ 3 bị cắt mất. Sau tờ báo dán hai lá bùa.[/i]", "news")
	if not has("bua"):
		give("bua", "Hai lá bùa siêu thoát", "Dán sau tờ báo về nhóm học sinh lớp 5A.")
		await say(M, "Mấy bài báo này á? Tớ chỉ biết hồi trước có một nhóm học sinh mất tích thôi...")

func _drawer() -> void:
	if not await puzzle(PC.dial("4751", "Ngăn tủ tài vụ", true)): return
	off("drawer")
	var dr := part(cabinet, "ngan3")
	if dr:
		G.sfx("drag", -4)
		create_tween().set_trans(Tween.TRANS_CUBIC).tween_property(dr, "position:z", dr.position.z + .3, .9)
	await wait(1)
	give("pkey", "Chìa khoá bảng điện", "Nằm trên hộp dụng cụ.")
	give("wires", "Mười sợi dây điện", "Đủ màu, đầu đã tuốt vỏ.")
	G.music("bg2", -13)
	await talk([[M, "Chìa khoá này để làm gì nhỉ? Phòng này chắc có cái bảng điện ở đâu đó."]])
	goal("Tìm bảng điện trong phòng tài vụ.", ["Sau tấm rèm đỏ cạnh cửa ra vào.", "Ngoài sân có bảng điện y hệt, ghi tổng của từng lượt: 12, 15, 21."])

func _curtain() -> void:
	off("curtain")
	flags.fp.visible = true
	G.sfx("whoosh")
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC)
	t.tween_property(curtain, "scale:x", .2, .7)
	t.tween_property(curtain, "position:x", 7.82, .7)
	await wait(.7)
	on("panel")

func _ypanel() -> void:
	flags.yp = true
	await read("BẢNG ĐIỆN SÂN TRƯỜNG", "[center][font_size=30]LƯỢT 1   →   12\n\nLƯỢT 2   →   15\n\nLƯỢT 3   →   21[/font_size]\n\nMỗi dây nối hai cọc. Hai số cộng lại phải bằng số của lượt.[/center]", "type")
	if not has("yp"): give("yp", "Ghi chép bảng điện ngoài sân", "Hai số cộng lại bằng số của lượt.", "Lượt 1: 12 · Lượt 2: 15 · Lượt 3: 21")

func _panel() -> void:
	if not has("wires"):
		await think("Bảng điện có ổ khoá và các cọc nối trống.")
		return
	if not flags.has("wire_on"):
		flags.wire_on = true
		flags.wire_t = 180.0
		G.sfx("unlock")
		await say(M, "Uầy, nó đếm giây kìa! Hết ba phút liệu có nổ không nhỉ? Hình như ngoài sân có cái bảng y hệt!")
	if not await puzzle(mk(PHns.Wires.new(), "Bảng điện")): return
	flags.erase("wire_on")
	off("panel")
	take("wires")
	take("pkey")
	G.sfx("unlock")
	G.sfx("door_open")
	pl.shake = .3
	flags.power = true
	await say(M, "Ủa tiếng gì thế? Hình như phát ra từ sau cái bục phát biểu kia.")
	goal("Đẩy bục phát biểu ra.")

func _process(d: float) -> void:
	super(d)
	if flags.has("wire_on") and not ui.paused and pl.lock <= (1 if ui.puz is PHns.Wires else 0):
		flags.wire_t -= d
		if flags.wire_t <= 0:
			flags.wire_t = 180.0
			flags.round = 0
			G.sfx("electric", 4)
			G.sfx("stinger", -6)
			ui.toast("Hết ba phút! Bảng điện chập, phải làm lại từ lượt 1.")
			strobe(.6)

func _podium() -> void:
	if not flags.has("power"):
		await think("Bục phát biểu kẹt cứng, như bị hút vào tường.")
		return
	off("podium")
	await slide(podium, Vector3(0, 0, -1.25), 1.6)
	on("hole")
	await say(M, "Có cái cửa bí mật này. Các cậu vào trước đi rồi tớ vào sau.")

func _hole(inward: bool) -> void:
	G.sfx("drag", -6)
	await fade(1, .35)
	if inward: pl.place(Vector3(8.6, 0, -2.6), Vector3(9.5, .3, -2.6))
	else: pl.place(Vector3(7.0, 0, -2.55), Vector3(6, 1.3, -1))
	await fade(0, .4)
	if inward and not flags.has("rit1"):
		flags.rit1 = true
		on("burnt")
		on("holeb")
		goal("Xem thứ nằm dưới ánh đèn rọi.")
	if inward and flags.has("guardbag") and not flags.has("rit2"):
		flags.rit2 = true
		G.music("bg3", -9)
		pop(minh, Vector3(10.4, 0, -1.8), Vector3(9.4, 0, -3))
		minh.visible = true
		await say(M, "Bác ấy để lại đồ lễ... Các cậu xếp lại bàn thờ theo sách hướng dẫn đi.")
		goal("Đọc sách cầu siêu trong túi đồ lễ.")

# ------------------------------------------------------------ phòng cháy, lớp 5A lần hai
func _burnt(n: Node3D) -> void:
	off("burnt")
	await read("", "Vở của: ......  lớp 5A\n\nCó mùi khói. Dây điện kêu tách tách.\nBác Thọ đập cửa bên ngoài. Cửa kẹt rồi.\n\nBạn nào cũng nắm tay nhau.\nTớ không sợ đâu, vì có cả l...", "burn")
	n.visible = false
	give("ring1", "Vòng tay cháy", "Giống hệt chiếc vòng tình bạn trên tay mình.")
	pop(minh, Vector3(9.7, 0, -1.2), Vector3(9.2, 0, -2.6))
	minh.visible = true
	cut_in()
	await shot(Vector3(8.5, 1.6, -4.4), Vector3(9.7, .8, -1.6), 1.2)
	G.loop_on("fire", -4)
	await talk([["Tiếng trẻ con", "Cứu với! Bác ơi! Mở cửa cho bọn cháu!"], ["Giọng người đàn ông", "Lùi ra! Lùi ra để bác phá cửa! Trời ơi... sao nó không mở..."]])
	G.sfx("bang")
	pl.shake = .5
	minh.set_pose("kneel")
	shot_hook("chay")
	await wait(1.5)
	G.loop_off("fire")
	await talk([[M, "Căn phòng này... Sao chiếc vòng bị cháy lại giống vòng của bọn mình vậy?"], [M, "Chẳng lẽ... một người trong số chúng ta đã..."]])
	shot_end()
	cut_out()
	G.sfx("drum")
	await wait(2.5)
	await say(M, "Tiếng trống trường? Giờ này? Quay về lớp xem sao.")
	minh.visible = false
	for i in 6:
		desks[i].position = Vector3(.72 + (i % 3) * 1.22, 0, -3.15 + (i / 3) * 1.35)
		desks[i].rotation_degrees.y = 0
	d_class.rotation_degrees.y = 100
	off("classdoor")
	zone(Vector3(.3, 0, -5), Vector3(4.7, 2, -.4), _class2)
	goal("Quay lại lớp 5A.", ["Chui ra phòng tài vụ, đi vòng qua sân."])

func _class2() -> void:
	cut_in()
	G.sfx("door_slam", -8)
	pop(minh, Vector3(4.4, 0, -2.2), Vector3(2, 0, -4))
	minh.visible = true
	await shot(Vector3(4.4, 1.7, -.6), Vector3(1.8, .8, -3.8), 1.0)
	await talk([["Cô giáo", "Cả lớp trật tự. Hôm nay cô xếp lại chỗ ngồi."], ["Cô giáo", "Ai ngồi sai chỗ, cô phạt đứng ngoài hành lang... mãi mãi."]])
	shot_hook("lop2")
	shot_end()
	cut_out()
	await say(M, "Bàn ghế... ngay ngắn lại rồi. Trên bàn cô có tờ sơ đồ lớp kìa.")
	on("seatmap")
	goal("Xếp chỗ ngồi theo sơ đồ trên bàn giáo viên.", ["Chi bàn đầu sát cửa sổ. Long ngồi ngay sau Chi.", "Hàng trên: Chi, An, Hà. Hàng dưới: Long, Bình, Dũng."])

func _seats() -> void:
	if not await puzzle(mk(PHns.Seats.new(), "Xếp chỗ lớp 5A")): return
	off("seatmap")
	for i in 6: pop(kids[i], desks[i].global_position + Vector3(0, .27, .45), desks[i].global_position + Vector3(0, 0, -2), "sit")
	cut_in()
	for k in kids: k.visible = true
	await shot(Vector3(1.9, 1.9, -5.0), Vector3(1.9, .7, -2), 1.0)
	shot_hook("sau_dua_tre")
	await talk([["An", "Tối nay trốn tìm không? Trong trường ấy!"], ["Hà", "Minh ốm rồi, không đi được đâu."], ["Long", "Thì sáu đứa mình đi. Hẹn ở chỗ cũ nhé!"], ["Cô giáo", "Ai nói chuyện trong giờ? Sang phòng tài vụ lấy bản kiểm điểm cho cô!"]])
	for k in kids: k.visible = false
	shot_end()
	cut_out()
	await say(M, "Cô bảo cậu ra lấy bản kiểm điểm đi. Thôi cậu đi đi, cô chờ lâu cô phạt thêm bây giờ.")
	zone(Vector3(5.3, 0, -5), Vector3(7.8, 2, -.6), _teacher)
	goal("Một mình sang phòng tài vụ lấy bản kiểm điểm.")

func _teacher() -> void:
	pl.lock += 1
	thunder()
	await dim(0, .1)
	var tc := pop(Body.teacher(), Vector3(6.6, 0, -4.6), pl.global_position, "behind")
	await pl.turn_to(Vector3(6.6, 1.4, -4.6), .5)
	strobe(2.4)
	await wait(.7)
	shot_hook("co_giao")
	tc.set_pose("point")
	await wait(1.3)
	await jumpscare(tc, .9)
	var pp := sheet(Vector3(6.6, .02, -3.6), 20, Vector2(.24, .32), "Bản kiểm điểm")
	act("paper", "Nhặt bản kiểm điểm", pp, _paper.bind(pp), Vector3(.4, .14, .45))
	await dim(1, 1)
	pl.lock -= 1
	tc.queue_free()
	goal("Nhặt bản kiểm điểm.")

func _paper(n: Node3D) -> void:
	n.queue_free()
	await read("BẢN KIỂM ĐIỂM", "Em tên là: [i](nhoè)[/i]   Lớp: 5A\n\nEm xin nhận lỗi vì đã rủ các bạn trốn vào trường ban đêm.\nChúng em hứa sẽ không chơi trốn tìm ở trường nữa.\n\n[i]Mặt sau, viết bằng bút chì:[/i]\n\nChỗ giấu kho báu: [b]3 – C[/b]\nKhẩu hiệu: [b]TẮC KÈ[/b] (phải hô to nó mới mở)")
	give("kd", "Bản kiểm điểm", "Của cả nhóm 5A.", "Mặt sau: chỗ giấu kho báu 3 – C. Khẩu hiệu TẮC KÈ, phải hô to nó mới mở.")
	minh.visible = false
	goal("Tìm điểm hẹn 3 – C.", ["Bảng quy hoạch trường treo trên tường rào, cạnh cổng.", "Cột 3, hàng C là gốc cây giữa sân.", "Hô “tắc kè” với hốc cây."])

# ------------------------------------------------------------ gốc cây
func _plan() -> void:
	if not has("kd"):
		await think("Bản đồ trường, chia ô theo toạ độ số và chữ.")
		return
	if flags.has("plan"): return
	if not await puzzle(mk(PHns.Plan.new(), "Bảng quy hoạch trường Vĩnh Ninh")): return
	flags.plan = true
	on("hollow")
	pop(minh, TREE + Vector3(1.45, 0, 1.1), TREE)
	minh.visible = true
	await think("3 – C... là gốc cây giữa sân.")
	goal("Đến gốc cây, hô khẩu hiệu của nhóm.", ["Mặt sau bản kiểm điểm: TẮC KÈ."])

func _hollow() -> void:
	if not await puzzle(PC.word(["tacke"], "Gốc cây 3 – C", "Trên vỏ cây khắc sáu cái tên, nét chữ trẻ con.\nChính giữa là một hốc gỗ đóng kín.\n\nKhẩu hiệu của nhóm mình là gì nhỉ?", true)): return
	off("hollow")
	G.sfx("shimmer")
	await swing(hollow, -115, 1.2)
	await read("BÁO CÁO ĐIỀU TRA (không công bố)", "Nguyên nhân: chập điện tại phòng tài vụ, một cháu vấp phải dây điện.\nCửa bị kẹt. Bảo vệ Nguyễn Văn Thọ phá cửa không thành, bỏng hai tay.\n\nThiệt mạng: [b]sáu học sinh lớp 5A[/b].\nAn. Bình. Chi. Dũng. Hà. Long.\n\nHọc sinh duy nhất không có mặt: [b]Minh[/b] (bị ốm), con trai ông Thọ.", "type")
	give("ring2", "Vòng tay cháy thứ hai", "Buộc quanh tập ảnh ngôi trường trong lửa.")
	give("report", "Báo cáo điều tra", "Giấu trong hốc cây.", "Chập điện ở phòng tài vụ. Sáu học sinh lớp 5A thiệt mạng: An, Bình, Chi, Dũng, Hà, Long. Minh bị ốm nên không có mặt. Minh là con ông Thọ.")
	G.music("", 0, 2)
	await pl.turn_to(minh.global_position + Vector3(0, 1.1, 0))
	await talk([[M, "Vậy là... không chỉ một người."], [M, "Toàn bộ các cậu. Đã..."], ["Bạn", "Những cái bóng đen đó... chính là bọn mình?"]])
	await _guard_cry()

func _guard_cry() -> void:
	cut_in()
	pop(tho, Vector3(11.6, 0, 3.3), Vector3(6.5, 0, .6), "blind")
	tho.visible = true
	var khoc := G.sfx("cry_man")
	shot(Vector3(8.4, 1.5, 4.4), Vector3(10.6, 1.1, 2.4), 1.5)
	tho.go(Vector3(8.6, 0, 1.2), .8)
	await wait(1.0)
	shot_hook("tho_khoc")
	await wait(1.9)
	G.im(khoc, .7)
	await talk([[T, "Các con ơi... Bác xin lỗi. Cánh cửa đó, bác đập mãi mà nó không mở."], [T, "Đêm nào các con cũng về. Bác chọc mù mắt mình rồi mà vẫn thấy các con."]])
	khoc = G.sfx("cry_man", -8)
	tho.go(Vector3(6.6, 0, .5), 1.4)
	await wait(1.6)
	G.im(khoc, 1.6)
	tho.visible = false
	shot_end()
	cut_out()
	minh.visible = false
	flags.guardbag = true
	_make_bag()
	G.music("bg3", -10)
	await say(M, "Bác ấy mang đồ lễ vào phòng bí mật rồi. Đi thôi. Không còn nhiều thời gian nữa.")
	goal("Vào lại căn phòng bí mật sau bục phát biểu.")

func _make_bag() -> void:
	var b := empty(Vector3(8.8, 0, -3.8))
	vn("hop_go", Vector3.ZERO, 0, false, b, Vector3(1.4, 1.3, 1.2))
	box(Vector3(.3, .05, .22), Vector3(0, .31, 0), VN.mat("vai_trang"), b, false).rotation_degrees.y = 8
	act("bag", "Mở túi đồ lễ", b, _bag.bind(b))

# ------------------------------------------------------------ lễ cầu siêu
func _bag(n: Node3D) -> void:
	n.queue_free()
	give("shirt", "Áo sơ mi trắng", "Đồng phục lớp 5A.")
	give("lotus", "Tấm gỗ khắc hoa sen", "Đặt chính giữa bàn lễ.")
	var s := "[b]Bên tả[/b] (trái): di vật của người đã khuất.\nÁo, vòng tay cháy, giấy tờ mang tên.\n\n[b]Bên hữu[/b] (phải): pháp khí và trời đất.\nNiệm châu, xu tròn là trời, xu lỗ vuông là đất.\n\n[b]Chính giữa[/b]: tấm gỗ khắc hoa sen.\n[b]Phía dưới[/b]: hai lá bùa siêu thoát.\n\nBày xong, quỳ lạy. Ba bước: chấp nhận, buông bỏ, siêu thoát."
	await read("SÁCH CẦU SIÊU", s)
	give("book", "Sách cầu siêu", "Hướng dẫn bày bàn lễ.", s)
	give("beads", "Chuỗi niệm châu của Minh", "Minh đặt nó vào tay bạn.")
	await say(M, "Cầm lấy vòng của tớ. Nhờ nó mà tối nay tớ mới nhìn thấy các cậu.")
	on("altar")
	goal("Bày bàn lễ theo sách cầu siêu.", ["Tả: áo trắng, hai vòng cháy, bản kiểm điểm.", "Hữu: niệm châu, xu bạc, xu vàng. Giữa: gỗ hoa sen. Dưới: hai lá bùa."])

func _altar() -> void:
	var need := {"gold": "đồng xu vàng (khe cửa sổ lớp 5A)", "bua": "hai lá bùa (sau các bài báo trong phòng tài vụ)"}
	for k in need:
		if not has(k):
			await think("Còn thiếu " + need[k] + ".")
			return
	if not await puzzle(mk(PHns.Altar.new(), "Bàn lễ cầu siêu")): return
	off("altar")
	for k in ["shirt", "lotus", "beads", "silver", "gold", "ring1", "ring2", "kd", "bua"]: take(k)
	var y := .835
	box(Vector3(.26, .05, .2), Vector3(-.52, y + .01, .04), VN.mat("vai_trang"), table, false)
	tam("anh_giay_o_ly", Vector2(.16, .22), Vector3(-.27, y - .008, .08), Vector3(-90, 10, 0), table)
	for i in 14: ball(Vector3.ONE * .011, Vector3(.35 + cos(i * .45) * .05, y, sin(i * .45) * .05), col(Color(.5, .25, .1), .25), table)
	cyl(.03, .006, Vector3(.5, y - .005, .08), col(Color(.85, .87, .9), .2, 1), table)
	cyl(.03, .006, Vector3(.6, y - .005, .05), col(Color(1, .78, .25), .25, 1), table)
	var lo := empty(Vector3(0, 1.03, -.23), table)
	box(Vector3(.4, .4, .03), Vector3.ZERO, VN.mat("go"), lo, false)
	for i in 8:
		var v := Vector2.from_angle(i * TAU / 8) * .09
		ball(Vector3(.05, .05, .012), Vector3(v.x, v.y, .018), col(Color(.9, .65, .3), .4, .3, .3), lo)
	for x in [-.07, .07]: tam("anh_bua%d" % (0 if x < 0 else 1), Vector2(.09, .21), Vector3(x, y - .006, .16), Vector3(-90, 0, 0), table)
	for x in [-.66, .66]:
		vn("chan_nen", Vector3(x, .82, -.1), 0, false, table)
		flame(Vector3(x, 1.09, -.1), .08, Color(1, .55, .15), table)
	lamp(Vector3(9.6, 1.6, -4.3), Color(1, .6, .25), 1.4, 4, true)
	G.loop_on("chant", -14)
	on("kneel")
	await say(M, "Đúng rồi... Giờ thì quỳ xuống đi. Cả tớ nữa.")
	goal("Quỳ lạy trước bàn lễ.")

func _kneel() -> void:
	off("kneel")
	cut_in(false)
	pl.place(Vector3(9.6, 0, -3.4), Vector3(9.6, 1, -4.9))
	minh.global_position = Vector3(10.35, 0, -3.5)
	minh.face(Vector3(10.2, 0, -5))
	minh.set_pose("kneel")
	await shot(Vector3(9.6, .95, -3.3), Vector3(9.6, 1.0, -4.9), 1.2)
	for i in 3:
		await shot(Vector3(9.6, .5, -3.6), Vector3(9.6, .1, -4.6), .9)
		G.sfx("knock", -14, .6)
		await shot(Vector3(9.6, .95, -3.3), Vector3(9.6, 1.0, -4.9), .9)
	shot_hook("quy_lay")
	pl.shake = .5
	G.sfx("drag")
	shot(Vector3(9.0, 1.4, -3.6), Vector3(11, 1.1, -2.8), 1.0)
	env.volumetric_fog_density = .06
	await slide(d_um, Vector3(.14, 0, 0), .4, "unlock")
	await slide(d_um, Vector3(0, 0, 1.32), 2.0)
	shot_end()
	cut_out()
	minh.visible = false
	goal("Bước vào U Minh.")

func _uminh() -> void:
	G.music("", 0, 2)
	cut_in(false)
	var c := Vector3(14, 0, -3.4)
	pop(minh, c + Vector3(-1.5, 0, 1.6), c)
	minh.visible = true
	tho.visible = false
	await shot(Vector3(11.8, 1.7, -2.4), c + Vector3(0, .7, 0), 2.5)
	shot_hook("uminh")
	minh.face(Vector3(11.8, 0, -2.4))
	await talk([[M, "Các cậu nhớ ra chưa? Đêm đó tớ bị ốm nên không đi được."], [M, "Từ đó, đêm nào các cậu cũng quay lại, chơi đúng một ván trốn tìm chưa bao giờ kết thúc."], [M, "Tớ làm lễ này để nói với các cậu... tìm thấy rồi. Ván này xong rồi."]])
	pop(tho, c + Vector3(-2.2, 0, .3), c, "crawl")
	tho.visible = true
	var khoc := G.sfx("cry_man", -2)
	await shot(Vector3(13.0, 1.2, -.9), c + Vector3(-1.5, .6, .2), 1.6)
	await tho.go(c + Vector3(-1.55, 0, .25), .5)
	tho.set_pose("kneel")
	G.im(khoc, .7)
	await talk([[T, "Minh ơi, bố xin lỗi con. Các con ơi, bác xin lỗi..."], [M, "Bố ơi, các bạn ấy không giận bố đâu. Bố đã cố hết sức rồi mà."], ["An", "Bác Thọ ơi, bọn cháu không đau nữa. Bác về ngủ đi nhé."]])
	var gk := []
	for i in 6:
		var a := -PI * .05 + i * PI * 1.1 / 5 - PI * .55
		var k := Body.kid(true)
		pop(k, c + Vector3(sin(a) * 1.75, 0, -cos(a) * 1.5), c, "hands")
		k.visible = false
		gk.append(k)
	G.sfx("shimmer")
	G.sfx("lullaby_piano", 0)
	shot(c + Vector3(-.2, 1.9, 3.1), c + Vector3(0, .8, -.4), 3)
	var gl := OmniLight3D.new()
	gl.light_color = Color(1, .92, .8)
	gl.omni_range = 6
	gl.light_energy = 0
	add_child(gl)
	gl.global_position = c + Vector3(0, 2.6, .4)
	create_tween().tween_property(gl, "light_energy", 1.8, 3)
	for k in gk:
		k.visible = true
		await wait(.35)
	await say(M, "Bỏ lại chiếc vòng, nắm tay nhau nào. Tạm biệt các cậu nhé.")
	for p in petals: create_tween().set_trans(Tween.TRANS_SINE).tween_property(p[0], "rotation_degrees:x", p[1], 4.0)
	shot(c + Vector3(0, 1.5, 2.3), c + Vector3(0, .8, -.2), 4)
	await wait(4.0)
	shot_hook("hoa_no")
	for i in 6: create_tween().set_trans(Tween.TRANS_SINE).tween_property(gk[i], "position:y", 4.0 + i * .3, 6.0)
	shot(c + Vector3(0, 1.0, 3.3), c + Vector3(0, 2.2, -.4), 5)
	create_tween().tween_property(gl, "light_energy", 6.0, 6)
	await wait(1.6)
	shot_hook("sieu_thoat")
	await say(M, "Lần sau... mình chơi trò khác nhé.")
	await wait(2.2)
	ui._fade.color = Color(1, 1, 1, 0)
	await fade(1, 2)
	G.loop_off("chant")
	win("Ván trốn tìm cuối cùng của lớp 5A đã khép lại. Chấp nhận, buông bỏ, siêu thoát.\nVụ cháy năm xưa được đưa ra ánh sáng, và ông Thọ lần đầu tiên ngủ một đêm không mộng mị.\n\nMinh vẫn mua bảy que kem vào mỗi dịp hè.")
