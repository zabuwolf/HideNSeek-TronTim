extends Level
## Soi nhân vật: --bot=viewer
func build() -> void:
	env.ambient_light_energy = .6; floor_(-8, -4, 8, 4, col(Color(.2, .2, .22)))
	lamp(Vector3(-2, 2.4, 2.5), Color(1, .93, .85), 2, 9); lamp(Vector3(3, 2.4, 2.5), Color(.85, .93, 1), 2, 9); lamp(Vector3(0, 2.4, -2.5), Color.WHITE, 1.5, 9)
func start() -> void:
	ui.visible = false
	if G.bot == "anh_do":
		var v := VN.prop("bat_huong"); add_child(v); v.position.y = 1; env.background_color = Color(0, 1, 0); env.volumetric_fog_enabled = false; env.glow_enabled = false; env.ssr_enabled = false; ui.post.set_shader_parameter("grain", 0.0); get_window().size = Vector2i(700, 900); ccam.fov = 20; shot(Vector3(0, 1.36, 1.45), Vector3(0, 1.17, 0)); await wait(1); await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(G.shots + "/bat_huong.png"); get_tree().quit(); return
	if G.bot == "chandung":
		for q in [["cd_ba", Body.new({"who": "duc", "top": Color(.75, .75, .72)})], ["cd_lien", Body.lien(false)], ["cd_duc", Body.doctor()], ["cd_duc_ma", Body.new({"who": "duc", "ghost": true, "top": Color(.5, .5, .48)})], ["cd_duong", Body.dad()], ["cd_duong_ma", Body.new({"who": "duong", "ghost": true, "top": Color(.2, .2, .2)})]]:
			var b: Body = q[1]; b.blinks = false; b.gape = 1.0 if q[0].ends_with("_ma") else 0.0; pop(b, Vector3(0, 0, 0), Vector3(0, 0, 5)); env.background_color = Color(.4, .4, .38); env.volumetric_fog_enabled = false; env.ambient_light_energy = 2; get_window().size = Vector2i(600, 800); ccam.fov = 30; await wait(.2); var h: Vector3 = b._hold.global_position; shot(h + Vector3(0, .05, 1.0), h + Vector3(0, .02, 0)); await wait(.5); await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg(G.shots + "/" + q[0] + ".jpg"); b.queue_free()
		get_tree().quit(); return
	var l := [Body.lien(), Body.lien(false), Body.minh(), Body.guard(), Body.kid(), Body.teacher(), Body.nurse(), Body.doctor(), Body.trang(), Body.dad(), Body.doll(), Body.kid(true)]
	var ps := ["reach", "idle", "idle", "blind", "sit", "point", "idle", "behind", "reach", "idle", "idle", "hands"]
	for i in l.size(): pop(l[i], Vector3(-3.3 + (i % 6) * 1.3, 0, 0), Vector3(-3.3 + (i % 6) * 1.3, 0, 5), ps[i]); l[i].visible = false
	l[10].scale = Vector3.ONE * .7; l[0].gape = 1; l[8].gape = .7
	for k in 2:
		for i in l.size(): l[i].visible = i / 6 == k
		shot(Vector3(0, 1.1, 3.9), Vector3(0, .85, 0)); await wait(.5); await Bot.snap(self, "all%d" % k)
		for i in range(k * 6, k * 6 + 6): var p: Vector3 = l[i]._hold.global_position; shot(p + Vector3(.16, .1, .55), p + Vector3(0, .05, 0)); await wait(.25); await Bot.snap(self, "face%02d" % i)
	for i in l.size(): l[i].visible = i / 6 == 0; l[i].set_pose(["crawl", "cry", "kneel", "point", "lie", "sit"][i % 6], true); l[i].rotation.y += .9
	shot(Vector3(0, 1.3, 3.9), Vector3(0, .5, 0)); await wait(.4); await Bot.snap(self, "pose0")
	for i in 6: l[i].set_pose("idle", true); l[i].walking = true
	await wait(.35); await Bot.snap(self, "walk")
	await wait(.5); get_tree().quit()
