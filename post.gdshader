shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear;
uniform float vignette = 0.42;
uniform float aberr = 0.0;
uniform float flash = 0.0;
uniform float bloom = 0.55;
uniform float grain = 0.018;
uniform float time = 0.0;

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 px = SCREEN_PIXEL_SIZE;
	vec3 col;
	if (aberr > 0.001) {
		vec2 d = (uv - 0.5) * aberr * 0.012;
		col = vec3(texture(screen_tex, uv + d).r, texture(screen_tex, uv).g, texture(screen_tex, uv - d).b);
	} else {
		col = texture(screen_tex, uv).rgb;
	}
	vec3 b = vec3(0.0);
	for (int i = 0; i < 12; i++) {
		float a = float(i) * 0.5236;
		vec2 dir = vec2(cos(a), sin(a)) * px;
		b += max(texture(screen_tex, uv + dir * 4.0).rgb - vec3(0.6), vec3(0.0));
		b += max(texture(screen_tex, uv + dir * 9.0).rgb - vec3(0.6), vec3(0.0)) * 0.6;
	}
	col += b / 19.2 * bloom * 2.5;
	float v = smoothstep(0.98, 0.38, length((uv - 0.5) * vec2(1.2, 1.0)));
	col *= mix(1.0 - vignette, 1.0, v);
	float n = fract(sin(dot(uv * 1000.0 + vec2(time * 7.0, time * 3.0), vec2(12.9898, 78.233))) * 43758.5453);
	col += (n - 0.5) * grain;
	col = mix(col, vec3(1.0), flash);
	COLOR = vec4(col, 1.0);
}
