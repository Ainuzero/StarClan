shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear, repeat_disable;
uniform float blur_strength : hint_range(0.0, 4.0) = 1.5;
uniform float focus_center : hint_range(0.0, 1.0) = 0.55;
uniform float focus_half_height : hint_range(0.0, 0.5) = 0.22;
uniform float vignette_strength : hint_range(0.0, 1.0) = 0.25;
uniform float saturation : hint_range(0.5, 1.5) = 1.08;
uniform float grade_amount : hint_range(0.0, 1.0) = 0.6;
uniform vec3 shadow_tint : source_color = vec3(0.86, 0.92, 1.05);
uniform vec3 highlight_tint : source_color = vec3(1.06, 1.0, 0.92);

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 px = SCREEN_PIXEL_SIZE;
	float d = max(abs(uv.y - focus_center) - focus_half_height, 0.0) / max(0.5 - focus_half_height, 0.0001);
	float r = clamp(d, 0.0, 1.0) * blur_strength;
	vec3 c = texture(screen_tex, uv).rgb * 0.2270270270;
	c += texture(screen_tex, uv + vec2(0.0, 1.3846153846) * px * r).rgb * 0.3162162162;
	c += texture(screen_tex, uv - vec2(0.0, 1.3846153846) * px * r).rgb * 0.3162162162;
	c += texture(screen_tex, uv + vec2(0.0, 3.2307692308) * px * r).rgb * 0.0702702703;
	c += texture(screen_tex, uv - vec2(0.0, 3.2307692308) * px * r).rgb * 0.0702702703;
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	c = mix(c, c * mix(shadow_tint, highlight_tint, smoothstep(0.25, 0.75, l)), grade_amount);
	c = mix(vec3(l), c, saturation);
	c *= mix(1.0, smoothstep(0.9, 0.35, distance(uv, vec2(0.5))), vignette_strength);
	COLOR = vec4(c, 1.0);
}
