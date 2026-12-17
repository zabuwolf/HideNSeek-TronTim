class_name Act extends StaticBody3D
## Vùng tương tác: nhìn vào + bấm E.
var id := ""
var label := ""
var fn: Callable
var vis: Node3D
var on := true:
	set(v): on = v; collision_layer = 2 if v else 0
static var rim: ShaderMaterial
func hover(v: bool) -> void:
	if not is_instance_valid(vis): return
	if rim == null:
		rim = ShaderMaterial.new(); rim.shader = load("res://shaders/rim.gdshader")
	for m in vis.find_children("*", "MeshInstance3D", true, false): m.material_overlay = rim if v else null
	if vis is MeshInstance3D: vis.material_overlay = rim if v else null
