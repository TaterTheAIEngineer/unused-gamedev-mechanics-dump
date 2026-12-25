shader_type canvas_item;

uniform float intensity : hint_range(0.0, 1.0) = 1.0;
uniform float glitch_fps : hint_range(1.0, 60.0) = 14.0;
uniform float burst_chance : hint_range(0.0, 1.0) = 0.4;
uniform float idle_strength : hint_range(0.0, 1.0) = 0.3;

uniform float slice_height_px : hint_range(1.0, 16.0) = 3.0;
uniform float slice_chance : hint_range(0.0, 1.0) = 0.45;
uniform float max_shift_px : hint_range(0.0, 16.0) = 5.0;

uniform float color_split_px : hint_range(0.0, 6.0) = 2.0;

float hash11(float p) {
	p = fract(p * 0.1031);
	p *= p + 33.33;
	p *= p + p;
	return fract(p);
}

float hash21(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

vec4 sample_clipped(sampler2D tex, vec2 uv) {
	if (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0) {
		return vec4(0.0);
	}
	return texture(tex, uv);
}

void fragment() {
	float t = floor(TIME * glitch_fps);

	float burst = step(1.0 - burst_chance, hash11(t * 1.37));
	float strength = mix(idle_strength, 1.0, burst) * intensity;

	// Horizontal slices, shifted by whole pixels
	float row = floor(UV.y / (slice_height_px * TEXTURE_PIXEL_SIZE.y));
	float slice_on = step(1.0 - slice_chance, hash21(vec2(row, t)));
	float dir = hash21(vec2(row, t + 7.0)) * 2.0 - 1.0;
	float shift_px = round(dir * max_shift_px * slice_on * strength);
	vec2 uv = vec2(UV.x - shift_px * TEXTURE_PIXEL_SIZE.x, UV.y);

	// RGB split, stronger on shifted slices
	float split = round(color_split_px * strength * (0.5 + slice_on)) * TEXTURE_PIXEL_SIZE.x;
	vec4 cr = sample_clipped(TEXTURE, uv + vec2(split, 0.0));
	vec4 cg = sample_clipped(TEXTURE, uv);
	vec4 cb = sample_clipped(TEXTURE, uv - vec2(split, 0.0));

	float alpha = max(cr.a, max(cg.a, cb.a));
	vec3 col = vec3(cr.r, cg.g, cb.b);

	COLOR = vec4(col, alpha) * COLOR;
}