shader_type canvas_item;
// Single-pass Mali-G31 optimized 5-tone armor palette swap + trim/optic accent + hit flash + EMP glitch.

uniform vec4 ramp_0 : source_color = vec4(0.102, 0.133, 0.188, 1.0);
uniform vec4 ramp_1 : source_color = vec4(0.231, 0.294, 0.380, 1.0);
uniform vec4 ramp_2 : source_color = vec4(0.478, 0.557, 0.639, 1.0);
uniform vec4 ramp_3 : source_color = vec4(0.796, 0.835, 0.882, 1.0);
uniform vec4 ramp_4 : source_color = vec4(0.973, 0.980, 0.988, 1.0);
uniform vec4 trim_color : source_color = vec4(0.902, 0.722, 0.298, 1.0);
uniform vec4 optic_color : source_color = vec4(0.298, 0.878, 0.824, 1.0);
uniform float hit_flash : hint_range(0.0, 1.0) = 0.0;
uniform float emp_glitch : hint_range(0.0, 1.0) = 0.0;
uniform float dim_factor : hint_range(0.25, 1.0) = 1.0;

void fragment() {
	vec2 uv = UV;
	if (emp_glitch > 0.01) {
		float line_band = floor(uv.y * 24.0);
		float jitter = sin(line_band * 17.3 + TIME * 28.0) * 0.03 * emp_glitch;
		uv.x += jitter;
	}
	vec4 src = texture(TEXTURE, uv);
	if (src.a < 0.05) {
		discard;
	}

	vec3 c = src.rgb;
	float sat = max(c.r, max(c.g, c.b)) - min(c.r, min(c.g, c.b));
	vec3 out_rgb = c;

	if (sat < 0.06) {
		// Indexed 5-tone grayscale armor pixel
		float lum = c.r;
		if (lum < 0.20) {
			out_rgb = ramp_0.rgb;
		} else if (lum < 0.40) {
			out_rgb = ramp_1.rgb;
		} else if (lum < 0.62) {
			out_rgb = ramp_2.rgb;
		} else if (lum < 0.84) {
			out_rgb = ramp_3.rgb;
		} else {
			out_rgb = ramp_4.rgb;
		}
	} else if (c.r > 0.75 && c.g > 0.55 && c.b < 0.45) {
		// Accent trim marker (#E6B84C)
		out_rgb = trim_color.rgb;
	} else if (c.b > 0.65 && c.g > 0.65 && c.r < 0.45) {
		// Accent optic marker (#4CE0D2)
		out_rgb = optic_color.rgb;
	}

	out_rgb *= dim_factor;
	if (emp_glitch > 0.01 && fract(sin(floor(uv.y * 32.0) + TIME * 19.0) * 43758.5) > 0.82) {
		out_rgb = mix(out_rgb, vec3(0.435, 1.0, 0.914), emp_glitch * 0.8);
	}
	out_rgb = mix(out_rgb, vec3(1.0), hit_flash);
	COLOR = vec4(out_rgb, src.a);
}
