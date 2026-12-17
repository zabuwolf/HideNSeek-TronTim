shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, depth_draw_never;
uniform vec4 tint : source_color = vec4(1.0, 0.55, 0.15, 1.0);
uniform float power = 1.0;
void vertex(){
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], MODEL_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}
void fragment(){
	vec2 p = vec2((UV.x - 0.5) * 2.0, 1.0 - UV.y);
	p.x += sin(TIME * 7.0 + p.y * 5.0 + NODE_POSITION_WORLD.x * 20.0) * 0.18 * p.y;
	float w = 0.5 * sqrt(max(p.y, 0.0)) * (1.0 - p.y) * 2.0;
	float f = smoothstep(w, w * 0.2, abs(p.x)) * smoothstep(0.0, 0.08, p.y);
	ALBEDO = mix(tint.rgb, vec3(1.0, 0.95, 0.8), f * (1.0 - p.y) * 0.8) * f * 2.2 * power;
}
