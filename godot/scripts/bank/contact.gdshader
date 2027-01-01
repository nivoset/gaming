shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled;

// Floor and worktop contact for the Compatibility renderer. A soft footprint
// in metres keeps the falloff consistent across different cabinet widths.
uniform vec2 footprint;
uniform float spread;
uniform float opacity;

void fragment() {
	vec2 edge = (abs(UV - 0.5) * (footprint + 2.0 * spread)) - 0.5 * footprint;
	float d = length(max(edge, vec2(0.0)));
	ALBEDO = vec3(0.032, 0.019, 0.012);
	ALPHA = opacity * pow(1.0 - smoothstep(0.0, spread, d), 2.0);
}
