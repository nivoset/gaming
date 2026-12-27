shader_type sky;

// The street sees the winter sky. In the radiance cubemap, directional
// highlights instead follow the hall's tall windows, pendants and dark dado.
// The sky is static, so this is evaluated once rather than per metal fragment.
void sky() {
	vec3 d = EYEDIR;
	if (AT_CUBEMAP_PASS) {
		vec3 hall = mix(vec3(0.15,0.093,0.046), vec3(0.045,0.027,0.014), smoothstep(-0.35,0.0,d.y));
		hall += vec3(0.26,0.19,0.12)*smoothstep(0.08,0.56,d.y);
		vec2 wall = d.xy / max(abs(d.z),0.01);
		if (d.z > 0.0 && abs(wall.x) < 1.58 && wall.y > -0.11 && wall.y < 0.88) {
			vec2 bars = abs(fract(wall*vec2(6.5,3.0))-0.5);
			float panes = 1.0-smoothstep(0.425,0.49,max(bars.x,bars.y));
			hall += vec3(3.8,3.65,3.1)*panes;
		}
		vec2 roof = d.xz / max(d.y,0.01);
		if (d.y > 0.15 && max(abs(roof.x),abs(roof.y)) < 2.5) {
			float bulb = length(fract(roof*vec2(0.88,1.1)+0.5)-0.5);
			hall += vec3(5.2,3.8,2.1)*(1.0-smoothstep(0.055,0.12,bulb));
		}
		COLOR = hall;
	} else {
		COLOR = mix(vec3(0.95,0.82,0.64), vec3(0.19,0.39,0.6), smoothstep(0.0,0.72,d.y));
	}
}
