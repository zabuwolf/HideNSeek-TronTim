extends Level
## Soi đồ đạc: --bot=xem_do
func build() -> void:
	env.ambient_light_energy = .5; floor_(-9, -3, 9, 6, VN.nen("gach_bong", .8)); wall(Vector2(-9, -1.2), Vector2(9, -1.2), VN.tuong(Color(.78, .7, .46), Color(.24, .36, .31), 1.2, .5, .5))
	lamp(Vector3(-1.5, 2.5, 2.2), Color(1, .9, .78), 2.2, 9); lamp(Vector3(2, 2.2, 2.6), Color(.85, .93, 1), 1.6, 9)
func start() -> void:
	ui.visible = false; var l := []
	for f in DirAccess.get_files_at("res://vn/mo_hinh"):
		f = f.trim_suffix(".import").trim_suffix(".remap")
		if f.ends_with(".glb") and not l.has(f.trim_suffix(".glb")): l.append(f.trim_suffix(".glb"))
	for n in l:
		var p := VN.prop(n); add_child(p); var a := aabb_of(p); var s := a.size.length(); p.position = -Vector3(a.get_center().x, a.position.y, a.get_center().z)
		if n.begins_with("treo_") or n in ["den_tuyp", "cong_to", "day_dien", "dong_ho", "hoanh_phi", "cau_doi", "phong_bi_tuong", "bang_lop", "cua_so", "cua_so_lop", "den_chup", "quat_tran", "ao_phoi", "o_tu", "lavabo"]: p.position.y += 1.5 - a.size.y / 2
		var c := p.position + a.get_center(); shot(c + Vector3(.5, .38, 1).normalized() * maxf(s * 1.15, .42), c); await wait(.12); await Bot.snap(self, n); p.queue_free(); await wait(.05)
	get_tree().quit()
