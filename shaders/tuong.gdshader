shader_type spatial;
// Tường vôi ve: hai màu, tróc lở lộ vữa, ẩm chân tường, vệt nước, rêu mốc.
uniform vec3 tren : source_color = vec3(0.75, 0.68, 0.45);
uniform vec3 duoi : source_color = vec3(0.25, 0.38, 0.33);
uniform float cao = 1.2;      // ranh giới sơn chân tường, 0 = không có
uniform float troc = 0.4;     // mức tróc
uniform float am = 0.5;       // ẩm mốc
uniform float tran = 2.9;
uniform sampler2D nhieu : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D vua_d : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D vua_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
varying vec3 wp; varying vec3 wn;
void vertex(){ wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); }
float mask(vec2 u, float y){
	float a = texture(nhieu, u * 0.23).r * 0.62 + texture(nhieu, u * 0.9 + 0.3).g * 0.38;
	float low = smoothstep(0.9, 0.0, y) * 0.13 + smoothstep(tran - 0.5, tran, y) * 0.07;
	return a + low - (0.83 - troc * 0.22);
}
void fragment(){
	vec3 an = abs(wn); vec2 u; vec3 T; vec3 B;
	if (an.y > 0.7) { u = wp.xz; T = vec3(1,0,0); B = vec3(0,0,1); }
	else if (an.x > an.z) { u = vec2(wp.z, wp.y); T = vec3(0,0,1); B = vec3(0,1,0); }
	else { u = vec2(wp.x, wp.y); T = vec3(1,0,0); B = vec3(0,1,0); }
	float off = floor(wn.x * 2.0 + 2.5) * 3.7 + floor(wn.z * 2.0 + 2.5) * 5.3; u.x += off;
	float y = an.y > 0.7 ? 1.6 : wp.y;
	vec3 n1 = texture(nhieu, u * 0.31).rgb; vec3 n2 = texture(nhieu, u * 1.3).rgb;
	float g = texture(vua_d, u * 0.7).g / 0.56;
	float ln = cao + (n2.g - 0.5) * 0.02;
	float d = (cao > 0.0 && an.y < 0.7) ? smoothstep(0.004, -0.004, y - ln) : 0.0;
	vec3 c = mix(tren * (0.8 + 0.36 * n1.r), duoi * (0.82 + 0.3 * n2.g), d) * mix(1.0, g, 0.6);
	float band = (cao > 0.0 && an.y < 0.7) ? smoothstep(0.016, 0.010, abs(y - ln - 0.012)) : 0.0; c = mix(c, duoi * 0.45, band * 0.8);
	float m = mask(u, y); float p = smoothstep(0.0, 0.012, m); float p2 = smoothstep(0.018, 0.03, m);
	vec3 lop = mix(mix(tren, duoi, d * 0.5) * vec3(0.8, 0.82, 0.86), vec3(0.45, 0.47, 0.44), 0.45);        // lớp vôi cũ bên dưới
	vec3 xi = texture(vua_d, u * 0.9).rgb * vec3(0.52, 0.47, 0.41);
	c = mix(c, lop * (0.7 + 0.4 * n2.r), p); c = mix(c, xi, p2);
	c *= 1.0 - 0.45 * smoothstep(0.02, 0.0, abs(m - 0.002)) * step(0.02, troc);
	c *= 1.0 - n1.b * 0.55;
	float st = texture(nhieu, vec2(u.x * 1.7, u.y * 0.09)).g; float stain = smoothstep(0.56, 0.8, st) * smoothstep(0.35, 0.75, n1.r);
	float damp = smoothstep(0.75, 0.0, y + (n1.r - 0.5) * 0.9) + smoothstep(tran - 0.45, tran, y + (n1.g - 0.5) * 0.7) * 0.8;
	if (an.y > 0.7) damp = smoothstep(0.55, 0.8, n1.r);
	float dk = clamp(stain * 0.5 + damp * 0.55, 0.0, 1.0) * am;
	c = mix(c, c * vec3(0.42, 0.4, 0.33), dk);
	float moc = smoothstep(0.55, 0.72, n2.g) * clamp(damp, 0.0, 1.0) * am; c = mix(c, vec3(0.06, 0.075, 0.05), moc * 0.55);
	ALBEDO = c; ROUGHNESS = mix(mix(0.92, 0.5 + 0.25 * n2.r, d), 0.96, p) - dk * 0.15; SPECULAR = 0.35;
	vec3 q = texture(vua_n, u * 0.7).rgb * 2.0 - 1.0; vec2 e = vec2(0.006, 0.0);
	vec2 gr = vec2(smoothstep(0.0, 0.03, mask(u + e.xy, y)) - smoothstep(0.0, 0.03, mask(u - e.xy, y)), smoothstep(0.0, 0.03, mask(u + e.yx, y + e.x)) - smoothstep(0.0, 0.03, mask(u - e.yx, y - e.x)));
	vec3 w = normalize(wn + (T * (q.x * 0.5 + gr.x * 0.5) + B * (q.y * 0.5 + gr.y * 0.5)));
	NORMAL = normalize((VIEW_MATRIX * vec4(w, 0.0)).xyz);
	AO = 1.0 - 0.25 * smoothstep(0.12, 0.0, y); AO_LIGHT_AFFECT = 0.6;
}
