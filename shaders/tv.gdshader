shader_type spatial;
render_mode unshaded;
// Tivi đèn hình: nhiễu, sọc quét, chân dung lấy từ model thật.
uniform float on = 0.0;
uniform float face = 0.0;
uniform float evil = 0.0;
uniform sampler2D mat : source_color, hint_default_black;
uniform sampler2D ma : source_color, hint_default_black;
float h(vec2 p){ return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void fragment(){
	vec2 u = UV; float t = TIME;
	vec2 q = (u - 0.5); u = 0.5 + q * (1.0 + dot(q, q) * 0.16);
	u.x += (h(vec2(floor(u.y * 70.0), floor(t * 14.0))) - 0.5) * (0.01 + evil * 0.09);
	u.y += step(0.985, h(vec2(floor(t * 3.0), 1.0))) * 0.25 * fract(t * 2.0);
	float n = h(floor(u * vec2(200.0, 150.0)) + floor(t * 24.0));
	float talk = abs(sin(t * 9.0)) * step(0.3, fract(t * 0.37));
	vec2 f = (u - 0.5) / (1.0 + evil * 0.8) + vec2(0.5, 0.5 - evil * 0.03); f.x += sin(t * 1.3) * 0.01; f.y += step(0.62, f.y) * step(f.y, 0.8) * talk * 0.012;
	float e = 0.004;
	vec3 a = vec3(texture(mat, f + vec2(e, 0)).r, texture(mat, f).g, texture(mat, f - vec2(e, 0)).b);
	vec3 b = vec3(texture(ma, f + vec2(e * 3.0, 0)).r, texture(ma, f).g, texture(ma, f - vec2(e * 3.0, 0)).b);
	vec3 c = mix(a, b, evil); float g = dot(c, vec3(0.3, 0.59, 0.11)); c = mix(vec3(g), c, 0.35);
	c = mix(vec3(n), c + (n - 0.5) * 0.22, face * 0.92);
	c *= 0.78 + 0.22 * sin(UV.y * 420.0);
	float bar = smoothstep(0.06, 0.0, abs(fract(UV.y + t * 0.11) - 0.5)); c += bar * 0.07;
	c *= 1.0 - 1.3 * dot(q, q);
	ALBEDO = mix(vec3(0.01, 0.012, 0.012), c * vec3(0.78, 0.92, 1.12) * 1.5, on);
}
