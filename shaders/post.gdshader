shader_type canvas_item;
uniform sampler2D scr : hint_screen_texture, filter_linear_mipmap;
uniform float red = 0.0;
uniform float fear = 0.0;
uniform float grain = 0.05;
float h(vec2 p){ return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void fragment(){
	vec2 d = UV - 0.5;
	float r = dot(d, d);
	vec2 u = SCREEN_UV + d * r * fear * 0.12 * sin(TIME * 9.0);
	float ca = 0.0004 + r * 0.0022 + fear * 0.006;
	vec3 c = vec3(texture(scr, u + d * ca).r, texture(scr, u).g, texture(scr, u - d * ca).b);
	float l = dot(c, vec3(0.3, 0.59, 0.11));
	c = mix(c, vec3(l * 1.55 + 0.01, l * 0.2, l * 0.17), red * 0.85);
	c += (h(UV + fract(TIME)) - 0.5) * grain;
	c *= 1.0 - 0.55 * smoothstep(0.1, 0.62, r * (1.0 + fear * 1.6));
	COLOR = vec4(c, 1.0);
}
