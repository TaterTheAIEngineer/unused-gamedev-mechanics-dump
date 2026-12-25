shader_type canvas_item;

uniform vec4 glow_color : source_color = vec4(0.3, 1.0, 0.6, 1.0);

// Extra drawing room around the sprite so the outline/glow aren't clipped
uniform float padding_px : hint_range(0.0, 16.0) = 4.0;

group_uniforms outline;
uniform float outline_strength : hint_range(0.0, 1.0) = 1.0;
uniform float glow_strength : hint_range(0.0, 1.0) = 0.6;
uniform float rim_strength : hint_range(0.0, 1.0) = 0.8;

group_uniforms pulse;
// Pulses per second
uniform float pulse_speed : hint_range(0.0, 4.0) = 1.2;
uniform float pulse_amount : hint_range(0.0, 0.6) = 0.35;
// Whole-sprite colour wash that breathes with the pulse
uniform float wash_strength : hint_range(0.0, 0.5) = 0.15;

group_uniforms sweep;
// Sweeps per second (includes a pause between sweeps)
uniform float sweep_speed : hint_range(0.0, 2.0) = 0.5;
uniform float sweep_width_px : hint_range(1.0, 10.0) = 3.0;
uniform float sweep_strength : hint_range(0.0, 1.0) = 0.8;

group_uniforms color;
uniform float saturation : hint_range(0.5, 2.0) = 1.25;
uniform float brightness : hint_range(0.5, 2.0) = 1.15;

// Set to 1.0 from code for a hit/pickup flash, then tween back to 0.0
uniform float flash : hint_range(0.0, 1.0) = 0.0;

float alpha_at(sampler2D tex, vec2 uv) {
	if (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0) {
		return 0.0;
	}
	return texture(tex, uv).a;
}

void vertex() {
	// Grow the quad outward, then remap UVs so the sprite itself stays the same size
	VERTEX += (UV * 2.0 - 1.0) * padding_px;
	UV = (UV - 0.5) * (1.0 + 2.0 * padding_px * TEXTURE_PIXEL_SIZE) + 0.5;
}

void fragment() {
	vec2 ps = TEXTURE_PIXEL_SIZE;
	vec4 tex = vec4(0.0);
	if (UV.x >= 0.0 && UV.x <= 1.0 && UV.y >= 0.0 && UV.y <= 1.0) {
		tex = texture(TEXTURE, UV);
	}

	float pulse = 1.0 + sin(TIME * pulse_speed * 6.28318) * pulse_amount;

	// Look at the surrounding pixels: ring 1 for the outline, ring 2 for the glow
	float near = 0.0;
	float far = 0.0;
	float min_near = 1.0;
	for (int x = -2; x <= 2; x++) {
		for (int y = -2; y <= 2; y++) {
			if (x == 0 && y == 0) {
				continue;
			}
			float s = alpha_at(TEXTURE, UV + vec2(float(x), float(y)) * ps);
			if (max(abs(x), abs(y)) == 1) {
				near = max(near, s);
				min_near = min(min_near, s);
			} else {
				far = max(far, s);
			}
		}
	}

	float outline = (1.0 - tex.a) * near;
	float glow = (1.0 - tex.a) * (1.0 - near) * far;
	float rim = tex.a * (1.0 - min_near);

	// Clean, vivid colours + a breathing wash
	vec3 col = tex.rgb;
	float lum = dot(col, vec3(0.299, 0.587, 0.114));
	col = mix(vec3(lum), col, saturation) * brightness;
	col = mix(col, glow_color.rgb, wash_strength * (pulse - 1.0 + pulse_amount) / (2.0 * pulse_amount + 0.0001));
	col += glow_color.rgb * rim * rim_strength * pulse;

	// Sweep line, top to bottom, then a pause
	float p = fract(TIME * sweep_speed) * 1.6 - 0.3;
	float d = abs(UV.y - p) / (sweep_width_px * ps.y);
	float sweep = smoothstep(1.0, 0.0, d) * sweep_strength * tex.a;
	col += mix(glow_color.rgb, vec3(1.0), 0.5) * sweep;

	col = mix(col, vec3(1.0), flash);

	// Composite the outline/glow behind the sprite
	float edge_a = clamp((outline * outline_strength + glow * glow_strength) * pulse, 0.0, 1.0);
	float out_a = tex.a + edge_a * (1.0 - tex.a);
	vec3 out_col = (col * tex.a + glow_color.rgb * edge_a * (1.0 - tex.a)) / max(out_a, 0.0001);

	COLOR = vec4(out_col, out_a) * COLOR;
}