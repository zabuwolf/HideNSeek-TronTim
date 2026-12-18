class_name Player extends CharacterBody3D
var lv: Level
var head := Node3D.new()
var cam := Camera3D.new()
var lamp := SpotLight3D.new()
var fill := OmniLight3D.new()
var ray := RayCast3D.new()
var shape := CapsuleShape3D.new()
var cs := CollisionShape3D.new()
var lock := 0
var has_lamp := false
var crouch := false
var target: Act
var bob := 0.0
var shake := 0.0
var moving := false

func _ready() -> void:
	collision_layer = 4; collision_mask = 1; floor_snap_length = .3
	shape.radius = .22; shape.height = 1.65; cs.shape = shape; cs.position.y = .825; add_child(cs)
	head.position.y = 1.52; add_child(head); head.add_child(cam); cam.fov = 72; cam.near = .03; cam.current = true
	ray.target_position = Vector3(0, 0, -2.4); ray.collision_mask = 3; cam.add_child(ray)
	lamp.spot_range = 13; lamp.spot_angle = 33; lamp.spot_angle_attenuation = .7; lamp.light_energy = 3.2; lamp.light_color = Color(1, .93, .8); lamp.shadow_enabled = true; lamp.position = Vector3(.18, -.16, .05); lamp.visible = false; cam.add_child(lamp)
	fill.omni_range = 3.2; fill.light_energy = .16; fill.light_color = Color(.75, .82, 1); cam.add_child(fill)

func free_move() -> bool: return lock <= 0 and not lv.ui.modal()

func _unhandled_input(e: InputEvent) -> void:
	if not free_move(): return
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-e.relative.x * .0022 * G.sens)
		head.rotation.x = clampf(head.rotation.x - e.relative.y * .0022 * G.sens, -1.45, 1.45)
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED: Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		else: use()
	if e is InputEventKey and e.pressed and not e.echo:
		match e.physical_keycode:
			KEY_E: use()
			KEY_F: toggle_lamp()
			KEY_CTRL: if not G.web: crouch = not crouch      # trên web Ctrl+W sẽ đóng tab
			KEY_C: crouch = not crouch

func toggle_lamp() -> void:
	if has_lamp: lamp.visible = not lamp.visible; G.sfx("tick")

func use() -> void:
	if is_instance_valid(target) and target.on and lv.busy == 0: lv.run(target)

func _physics_process(d: float) -> void:
	var v := Vector2.ZERO
	if free_move():
		for k in [[KEY_W, Vector2.UP], [KEY_UP, Vector2.UP], [KEY_S, Vector2.DOWN], [KEY_DOWN, Vector2.DOWN], [KEY_A, Vector2.LEFT], [KEY_LEFT, Vector2.LEFT], [KEY_D, Vector2.RIGHT], [KEY_RIGHT, Vector2.RIGHT]]:
			if Input.is_physical_key_pressed(k[0]): v += k[1]
	v = v.limit_length(1)
	var spd := 1.1 if crouch else (3.3 if Input.is_physical_key_pressed(KEY_SHIFT) else 2.1)
	var w := global_basis * Vector3(v.x, 0, v.y) * spd
	velocity.x = move_toward(velocity.x, w.x, 14 * d); velocity.z = move_toward(velocity.z, w.z, 14 * d)
	velocity.y = 0.0 if is_on_floor() else velocity.y - 12 * d
	move_and_slide()
	moving = Vector2(velocity.x, velocity.z).length() > .3
	var h := 1.0 if crouch else 1.65
	shape.height = move_toward(shape.height, h, 3 * d); cs.position.y = shape.height / 2
	if moving:
		var o := bob; bob += d * spd * 3.4
		if int(o / PI) != int(bob / PI): G.sfx("step%d" % (randi() % 3), -22 if crouch else -13, randf_range(.9, 1.1))
	head.position.y = lerpf(head.position.y, shape.height - .13 + sin(bob * 2) * .018, 10 * d)
	shake = maxf(0, shake - d * 1.3)
	cam.h_offset = randf_range(-1, 1) * shake * .06; cam.v_offset = randf_range(-1, 1) * shake * .06
	cam.rotation.z = sin(bob) * .004 + randf_range(-1, 1) * shake * .03
	var a: Act = null
	if free_move() and lv.busy == 0 and ray.is_colliding() and ray.get_collider() is Act and ray.get_collider().on: a = ray.get_collider()
	if a != target:
		if is_instance_valid(target): target.hover(false)
		target = a
		if a: a.hover(true)
	lv.ui.prompt(a.label if a else "")

func look(p: Vector3) -> void:
	var d := p - cam.global_position; rotation.y = atan2(-d.x, -d.z); head.rotation.x = atan2(d.y, Vector2(d.x, d.z).length())
func turn_to(p: Vector3, time := .6) -> void:
	var d := p - cam.global_position; var tw := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	tw.tween_property(self, "rotation:y", lerp_angle(rotation.y, atan2(-d.x, -d.z), 1), time); tw.tween_property(head, "rotation:x", atan2(d.y, Vector2(d.x, d.z).length()), time); await tw.finished
func place(p: Vector3, look_p = null) -> void:
	global_position = p; velocity = Vector3.ZERO
	if look_p != null: head.position.y = shape.height - .13; look(look_p)
