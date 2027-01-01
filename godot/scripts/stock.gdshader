shader_type canvas_item;

// Fine paper fibres and the falloff of the lamp on the left of the shelf.
float grain(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * vec3(.1031, .1030, .0973));
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

void fragment() {
	vec2 p = floor(FRAGCOORD.xy);
	float fleck = 0.047 * (grain(p) - 0.5) + 0.018 * (grain(floor(p / vec2(5., 2.))) - 0.5);
	float light = 1.07 - 0.15 * SCREEN_UV.x - 0.05 * SCREEN_UV.y;
	COLOR.rgb = COLOR.rgb * light + fleck;
}
