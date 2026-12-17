shader_type spatial;
render_mode cull_disabled;
// Vải: sợi dệt, vết bẩn loang, lông tơ ở rìa.
uniform vec3 mau : source_color = vec3(0.8);
uniform float nham = 0.9;
uniform float ban = 0.3;
uniform sampler2D soi : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
varying vec3 op;
float h(vec3 p){ return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453); }
float n3(vec3 p){
	vec3 i = floor(p); vec3 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(h(i), h(i + vec3(1,0,0)), f.x), mix(h(i + vec3(0,1,0)), h(i + vec3(1,1,0)), f.x), f.y),
		mix(mix(h(i + vec3(0,0,1)), h(i + vec3(1,0,1)), f.x), mix(h(i + vec3(0,1,1)), h(i + vec3(1,1,1)), f.x), f.y), f.z);
}
void vertex(){ op = VERTEX; }
void fragment(){
	float a = n3(op * 7.0) * 0.55 + n3(op * 17.0) * 0.3 + n3(op * 41.0) * 0.15;
	float b = smoothstep(0.42, 0.75, a) * ban;
	vec3 c = mau * (0.82 + 0.3 * a);
	c = mix(c, c * vec3(0.5, 0.42, 0.33), b);
	c *= mix(1.0, smoothstep(-0.1, 0.5, op.y), ban * 0.45);
	ALBEDO = c;
	ROUGHNESS = nham;
	SPECULAR = 0.35;
	NORMAL_MAP = texture(soi, UV * 9.0).rgb;
	NORMAL_MAP_DEPTH = 0.5 * clamp(1.5 + VERTEX.z * 0.75, 0.0, 1.0);   // xa thì tắt sợi dệt, tránh lấm tấm
	RIM = 0.25; RIM_TINT = 0.6;
	if (!FRONT_FACING) ALBEDO *= 0.6;
}
