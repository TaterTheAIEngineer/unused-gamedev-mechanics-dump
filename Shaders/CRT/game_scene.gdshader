shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_nearest;

// Your game's logical resolution (NOT the window size)
uniform vec2 game_resolution = vec2(640.0, 360.0);

group_uniforms sharpness;
// Slight horizontal softness; 0 = razor sharp
uniform float blur_px : hint_range(0.0, 1.5) = 0.35;
// Tiny colour fringing toward the screen edges
uniform float edge_aberration : hint_range(0.0, 3.0) = 0.5;

group_uniforms scanlines;
uniform float scanline_intensity : hint_range(0.0, 1.0) = 0.22;
// Bright pixels fill in their scanline, like a real beam
uniform float scanline_bright_fade : hint_range(0.0, 1.0) = 0.6;
uniform float mask_strength : hint_range(0.0, 0.6) = 0.1;

group_uniforms glow;
uniform float bloom_strength : hint_range(0.0, 2.0) = 0.55;
uniform float bloom_threshold : hint_range(0.0, 1.0) = 0.4;

group_uniforms screen_shape;
uniform float curvature : hint_range(0.0, 0.5) = 0.05;
uniform float vignette_strength : hint_range(0.0, 1.0) = 0.3;
uniform float corner_roundness : hint_range(0.0, 0.2) = 0.03;

group_uniforms tone;
uniform float flicker : hint_range(0.0, 0.1) = 0.008;
uniform float black_level : hint_range(0.0, 0.1) = 0.01;
uniform float contrast : hint_range(0.5, 1.5) = 1.05;
uniform float brightness : hint_range(0.5, 2.0) = 1.15;

vec3 fetch(vec2 uv) {
	return texture(screen_texture, uv).rgb;
}

void fragment() {
	// Gentle barrel curvature
	vec2 edge = SCREEN_UV * 2.0 - 1.0;
	edge *= 1.0 + curvature * 0.25 * dot(edge, edge);
	vec2 uv = edge * 0.5 + 0.5;

	// Rounded-rect screen mask with a soft edge
	vec2 d = abs(edge) - (vec2(1.0) - corner_roundness);
	float outside = length(max(d, 0.0)) - corner_roundness;
	float screen_mask = 1.0 - smoothstep(-0.01, 0.01, outside);

	if (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0 || screen_mask <= 0.0) {
		COLOR = vec4(0.0, 0.0, 0.0, 1.0);
	} else {
		vec2 px = 1.0 / game_resolution;

		// Slight horizontal softening (3 taps)
		vec2 bx = vec2(px.x * blur_px, 0.0);
		vec3 col = fetch(uv) * 0.5 + fetch(uv + bx) * 0.25 + fetch(uv - bx) * 0.25;

		// Edge-weighted chromatic aberration
		float ab = edge_aberration * px.x * dot(edge, edge);
		col.r = mix(col.r, fetch(uv - vec2(ab, 0.0)).r, 0.6);
		col.b = mix(col.b, fetch(uv + vec2(ab, 0.0)).b, 0.6);

		// Bloom: bright pixels spill onto neighbours
		vec3 glow = (fetch(uv + vec2(px.x * 2.0, 0.0))
				   + fetch(uv - vec2(px.x * 2.0, 0.0))
				   + fetch(uv + vec2(0.0, px.y * 2.0))
				   + fetch(uv - vec2(0.0, px.y * 2.0))) * 0.25;
		col += max(glow - bloom_threshold, 0.0) * bloom_strength;

		// Scanlines: one per game-pixel row, thinner on bright pixels
		float lum = clamp(dot(col, vec3(0.299, 0.587, 0.114)), 0.0, 1.0);
		float row = abs(fract(uv.y * game_resolution.y) - 0.5) * 2.0;
		col *= 1.0 - scanline_intensity * row * row * (1.0 - lum * scanline_bright_fade);

		// RGB phosphor triad mask (averages to 1.0 so it doesn't darken)
		float m = mod(FRAGCOORD.x, 3.0);
		vec3 mask = vec3(float(m < 1.0), float(m >= 1.0 && m < 2.0), float(m >= 2.0)) * 3.0;
		col *= mix(vec3(1.0), mask, mask_strength);

		// Tone + faint flicker
		col *= 1.0 + sin(TIME * 60.0) * flicker;
		col = (col - 0.5) * contrast + 0.5;
		col = max(col, 0.0) * brightness + black_level;

		// Vignette
		vec2 v = SCREEN_UV * (1.0 - SCREEN_UV);
		float vig = pow(clamp(v.x * v.y * 16.0, 0.0, 1.0), 0.3);
		col *= mix(1.0, vig, vignette_strength);

		COLOR = vec4(col * screen_mask, 1.0);
	}
}