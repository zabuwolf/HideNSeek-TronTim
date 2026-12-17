class_name Bot extends RefCounted
## Tự chơi để kiểm thử: tìm chỗ đứng có đường đi thật (BFS trên sàn), ngắm bằng raycast rồi bấm như người chơi.
## Chạy: godot --path . -- --bot=gone --shots=<thư mục>
static var n := 0

static func snap(lv: Level, nm: String) -> void:
	if G.bot == "" or G.shots == "" or DisplayServer.get_name() == "headless": return
	n += 1
	var i := n
	await RenderingServer.frame_post_draw
	if is_instance_valid(lv): lv.get_viewport().get_texture().get_image().save_jpg("%s/%s_%03d_%s.jpg" % [G.shots, lv.chapter, i, G.plain(nm).left(24)], .85)

func free_at(lv: Level, p: Vector3, crouch: bool) -> bool:
	var q := PhysicsShapeQueryParameters3D.new()
	var s := CapsuleShape3D.new()
	s.radius = .22
	s.height = 1.0 if crouch else 1.6
	q.shape = s
	q.collision_mask = 1
	q.transform.origin = p + Vector3(0, s.height / 2 + .06, 0)
	return lv.get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()

func spot(lv: Level, a: Act) -> bool:
	var pl := lv.pl
	var start := pl.global_position
	var sp := lv.get_world_3d().direct_space_state
	var cr := pl.crouch
	var seen := {Vector2i.ZERO: true}
	var q := [Vector2i.ZERO]
	var c: Vector3 = a.get_child(0).global_position
	var best = null
	var bd := 99.0
	while q.size() and seen.size() < 12000:
		var k: Vector2i = q.pop_front()
		var p := start + Vector3(k.x * .15, 0, k.y * .15)
		var eye := p + Vector3(0, .87 if cr else 1.52, 0)
		var d := eye.distance_to(c)
		if d < 2.6 and d > .45 and absf(d - 1.5) < bd:
			for of in [Vector3.ZERO, Vector3(.05, .05, .05), Vector3(-.05, .05, -.05), Vector3(0, .25, 0), Vector3(0, -.25, 0)]:
				var r := PhysicsRayQueryParameters3D.create(eye, eye + (c + of - eye).normalized() * 2.36, 3)
				var h := sp.intersect_ray(r)
				if h and h.collider == a:
					bd = absf(d - 1.5)
					best = [p, h.position]
					break
		if bd < .12: break
		for dd in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var j: Vector2i = k + dd
			if not seen.has(j) and free_at(lv, start + Vector3(j.x * .15, 0, j.y * .15), cr):
				seen[j] = true
				q.append(j)
	if best == null: return false
	pl.place(best[0], best[1])
	return true

func die(lv: Level, s: String) -> void:
	print("BOT_FAIL ", s)
	snap(lv, "fail")
	await lv.wait(1)
	lv.get_tree().quit(1)

func run(lv: Level) -> void:
	Engine.time_scale = 6.0
	for s in lv.steps:
		var g := 0
		while lv.busy > 0 or lv.pl.lock > 0:
			await lv.get_tree().process_frame
			g += 1
			if g > 12000:
				await die(lv, "treo trước bước %s" % s)
				return
		if s is float:
			await lv.wait(s)
			continue
		if s is Callable:
			await s.call()
			continue
		await lv.wait(.15)
		if not lv.acts.has(s) or not is_instance_valid(lv.acts[s]) or not lv.acts[s].on:
			await die(lv, "không có hoặc đang khoá: " + s)
			return
		if not spot(lv, lv.acts[s]):
			await die(lv, "không tới/không nhìn được %s từ %s" % [s, lv.pl.global_position])
			return
		for i in 3: await lv.get_tree().physics_frame
		await lv.wait(.3)
		snap(lv, s)
		await lv.get_tree().process_frame
		if lv.pl.target != lv.acts[s]:
			print("  cảnh báo nhắm lệch: ", s, " -> ", lv.pl.target.id if lv.pl.target else "null")
			lv.pl.target = lv.acts[s]
		print("BOT ", s)
		lv.pl.use()
		await lv.get_tree().process_frame
	print("BOT_STEPS_DONE")
