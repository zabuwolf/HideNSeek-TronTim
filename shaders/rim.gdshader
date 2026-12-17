shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never;
void fragment(){
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	ALBEDO = vec3(1.0, 0.78, 0.45) * (0.004 + f * 0.08) * (0.75 + 0.25 * sin(TIME * 4.0));
}
